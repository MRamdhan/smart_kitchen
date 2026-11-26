import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../models/recipe.dart';
import '../models/kitchen_tip.dart';
import '../data/sample_data.dart';
import '../services/ai_ingredient_service.dart';
import '../services/ai_recipe_service.dart';

class AppState extends ChangeNotifier {
  // 1. Navigation State
  int _currentNavIndex = 0;
  int get currentNavIndex => _currentNavIndex;

  void setNavIndex(int index) {
    _currentNavIndex = index;
    notifyListeners();
  }

  // 2. Data Lists
  late List<Recipe> _recipes;
  late List<KitchenTip> _tips;
  
  List<Recipe> get allRecipes => _recipes;
  List<KitchenTip> get allTips => _tips;

  // Selected Category filter for Recipe tab
  String _selectedRecipeCategory = 'Semua';
  String get selectedRecipeCategory => _selectedRecipeCategory;

  void selectRecipeCategory(String category) {
    _selectedRecipeCategory = category;
    notifyListeners();
  }

  List<Recipe> get filteredCatalogRecipes {
    if (_selectedRecipeCategory == 'Semua') {
      return _recipes;
    }
    return _recipes.where((r) => r.category == _selectedRecipeCategory).toList();
  }

  // 3. Photo & AI Recognition State
  PhotoScenario? _currentScenario;
  PhotoScenario? get currentScenario => _currentScenario;

  // Kamera Riil & Gambar yang diambil pengguna
  XFile? _capturedImage;
  XFile? get capturedImage => _capturedImage;

  Uint8List? _capturedImageBytes;
  Uint8List? get capturedImageBytes => _capturedImageBytes;

  String? _detectionSourceNote;
  String? get detectionSourceNote => _detectionSourceNote;

  // Jangan pernah menaruh API key langsung di source code.
  // Isi lewat build flag: flutter run --dart-define=GEMINI_API_KEY=xxx
  // atau masukkan lewat dialog di aplikasi (setGeminiApiKey).
  String _geminiApiKey = const String.fromEnvironment('GEMINI_API_KEY');
  String get geminiApiKey => _geminiApiKey;

  String _scanningStatus = 'Memproses foto kamera...';
  String get scanningStatus => _scanningStatus;

  bool _isScanning = false;
  bool get isScanning => _isScanning;

  // Bahan makanan yang terdeteksi / sedang diedit pengguna
  List<String> _userIngredients = [];
  List<String> get userIngredients => List.unmodifiable(_userIngredients);

  // Status apakah hasil deteksi foto kosong (kondisi: tidak ada bahan yang dikenali)
  bool _noIngredientsRecognized = false;
  bool get noIngredientsRecognized => _noIngredientsRecognized;

  // 3b. Rekomendasi resep dari Gemini AI (bahan foto -> resep baru)
  List<Recipe> _aiRecommendations = [];
  List<Recipe> get aiRecommendations => List.unmodifiable(_aiRecommendations);

  String? _aiRecommendationNote;
  String? get aiRecommendationNote => _aiRecommendationNote;

  String? _aiRecommendationError;
  String? get aiRecommendationError => _aiRecommendationError;

  bool _isAiRecommendationLoading = false;
  bool get isAiRecommendationLoading => _isAiRecommendationLoading;

  // Kunci daftar bahan terakhir yang sudah diproses AI, agar tidak
  // memanggil API berulang kali untuk bahan yang sama.
  String _aiRecommendationSignature = '';

  // Mencegah hasil request lama menimpa hasil yang lebih baru.
  int _aiRequestId = 0;

  // Resep AI yang disimpan ke favorit tetap ada walau rekomendasi direset.
  final List<Recipe> _savedAiRecipes = [];

  // 4. Cooking Activity State
  Recipe? _activeCookingRecipe;
  Recipe? get activeCookingRecipe => _activeCookingRecipe;

  AppState() {
    _recipes = SampleData.getInitialRecipes();
    _tips = SampleData.getSampleTips();
  }

  void setGeminiApiKey(String key) {
    _geminiApiKey = key.trim();
    notifyListeners();
  }

  // Action: Pengguna mengambil foto dari kamera atau memilih dari galeri HP
  Future<void> processRealImage(XFile imageFile) async {
    _capturedImage = imageFile;
    _currentScenario = null;
    _isScanning = true;
    _noIngredientsRecognized = false;
    _resetAiRecommendations();
    _scanningStatus = 'Menganalisis foto bahan masakan...';
    notifyListeners();

    try {
      final bytes = await imageFile.readAsBytes();
      _capturedImageBytes = bytes;

      _scanningStatus = _geminiApiKey.isNotEmpty
          ? 'Memindai dengan Google Gemini Vision AI...'
          : 'Menganalisis komposisi & warna bahan pangan...';
      notifyListeners();

      final result = await AiIngredientService.detectIngredients(
        bytes,
        apiKey: _geminiApiKey,
      );

      _detectionSourceNote = result.note;
      if (result.ingredients.isEmpty) {
        _noIngredientsRecognized = true;
        _userIngredients = [];
      } else {
        _noIngredientsRecognized = false;
        _userIngredients = List.from(result.ingredients);
      }
    } catch (e) {
      _noIngredientsRecognized = true;
      _userIngredients = [];
      _detectionSourceNote = 'Gagal memproses gambar: $e';
    } finally {
      _isScanning = false;
      notifyListeners();
    }
  }

  // Action: Pengguna memilih foto / skenario foto simulasi
  void selectPhotoScenario(PhotoScenario scenario) {
    _currentScenario = scenario;
    _capturedImage = null;
    _capturedImageBytes = null;
    _detectionSourceNote = 'Mode Demo Skenario';
    _isScanning = true;
    _noIngredientsRecognized = false;
    _resetAiRecommendations();
    _scanningStatus = 'Memproses skenario demo...';
    notifyListeners();

    // Simulasi jeda pemrosesan AI (1.5 detik)
    Future.delayed(const Duration(milliseconds: 1500), () {
      _isScanning = false;
      if (scenario.simulateNoDetection || scenario.detectedIngredients.isEmpty) {
        // Kondisi: Tidak ada bahan yang dikenali
        _noIngredientsRecognized = true;
        _userIngredients = [];
      } else {
        _noIngredientsRecognized = false;
        _userIngredients = List.from(scenario.detectedIngredients);
      }
      notifyListeners();
    });
  }

  // Action: Pengguna mengedit daftar bahan (tambah bahan baru)
  void addIngredient(String ingredientName) {
    final cleanName = ingredientName.trim();
    if (cleanName.isNotEmpty &&
        !_userIngredients.any((b) => b.toLowerCase() == cleanName.toLowerCase())) {
      _userIngredients.add(cleanName);
      _noIngredientsRecognized = false;
      notifyListeners();
    }
  }

  // Action: Pengguna menghapus bahan terdeteksi
  void removeIngredient(String ingredientName) {
    _userIngredients.removeWhere(
      (b) => b.toLowerCase() == ingredientName.trim().toLowerCase(),
    );
    notifyListeners();
  }

  // Action: Reset daftar bahan
  void clearIngredients() {
    _userIngredients.clear();
    _currentScenario = null;
    _capturedImage = null;
    _capturedImageBytes = null;
    _detectionSourceNote = null;
    _noIngredientsRecognized = false;
    _resetAiRecommendations();
    notifyListeners();
  }

  // Action: Minta Gemini AI menyusun resep dari bahan yang dimiliki.
  Future<void> generateAiRecommendations({bool force = false}) async {
    if (_userIngredients.isEmpty) return;
    if (_isAiRecommendationLoading) return;

    final signature = _ingredientSignature;
    if (!force &&
        signature == _aiRecommendationSignature &&
        _aiRecommendations.isNotEmpty) {
      return;
    }

    final requestId = ++_aiRequestId;
    _isAiRecommendationLoading = true;
    _aiRecommendationError = null;
    notifyListeners();

    try {
      final result = await AiRecipeService.generateRecipes(
        ingredients: _userIngredients,
        apiKey: _geminiApiKey,
      );

      // Abaikan hasil bila pengguna sudah memulai pemindaian/reset baru.
      if (requestId != _aiRequestId) return;

      _aiRecommendationNote = result.note;
      if (result.recipes.isEmpty) {
        _aiRecommendationError =
            result.errorMessage ?? 'Rekomendasi AI tidak tersedia.';
      } else {
        _aiRecommendations = _withoutLocalDuplicates(result.recipes);
        _aiRecommendationSignature = signature;
        _aiRecommendationError = _aiRecommendations.isEmpty
            ? 'AI hanya mengembalikan resep yang sudah ada di katalog lokal.'
            : null;
      }
    } catch (e) {
      if (requestId != _aiRequestId) return;
      _aiRecommendationError = 'Gagal menghubungi Gemini AI: $e';
    } finally {
      if (requestId == _aiRequestId) {
        _isAiRecommendationLoading = false;
        notifyListeners();
      }
    }
  }

  String get _ingredientSignature {
    final list = _userIngredients
        .map((e) => e.trim().toLowerCase())
        .toList()
      ..sort();
    return list.join('|');
  }

  List<Recipe> _withoutLocalDuplicates(List<Recipe> recipes) {
    final localTitles =
        _recipes.map((r) => r.title.trim().toLowerCase()).toSet();
    return recipes
        .where((r) => !localTitles.contains(r.title.trim().toLowerCase()))
        .toList();
  }

  void _resetAiRecommendations() {
    _aiRequestId++;
    _aiRecommendations = [];
    _aiRecommendationNote = null;
    _aiRecommendationError = null;
    _aiRecommendationSignature = '';
    _isAiRecommendationLoading = false;
  }

  // 5. Matching Recipe Algorithm
  // Menghitung rekomendasi berdasarkan bahan yang dimiliki pengguna
  List<MapEntry<Recipe, double>> get matchedRecipeRecommendations {
    if (_userIngredients.isEmpty) return [];

    final list = _recipes.map((recipe) {
      final percentage = recipe.matchPercentage(_userIngredients);
      return MapEntry(recipe, percentage);
    }).toList();

    // Urutkan dari persentase kecocokan tertinggi
    list.sort((a, b) => b.value.compareTo(a.value));
    return list;
  }

  // Cek apakah ada resep yang cocok (> 0%)
  bool get hasMatchingRecipes {
    return matchedRecipeRecommendations.any((entry) => entry.value > 0);
  }

  // Mengambil resep alternatif jika tidak ada yang cocok sempurna (100%)
  List<Recipe> get alternativeRecipes {
    // Resep rekomendasi populer yang membutuhkan bahan paling sedikit untuk ditambah
    return _recipes.take(3).toList();
  }

  // 6. Favorites Management
  List<Recipe> get favoriteRecipes => [
        ..._recipes.where((r) => r.isFavorite),
        ..._savedAiRecipes.where((r) => r.isFavorite),
      ];

  bool toggleFavorite(String recipeId) {
    final index = _recipes.indexWhere((r) => r.id == recipeId);
    if (index != -1) {
      _recipes[index].isFavorite = !_recipes[index].isFavorite;
      notifyListeners();
      return _recipes[index].isFavorite;
    }

    // Resep hasil AI juga bisa disimpan ke favorit.
    final aiIndex = _aiRecommendations.indexWhere((r) => r.id == recipeId);
    if (aiIndex != -1) {
      final recipe = _aiRecommendations[aiIndex];
      recipe.isFavorite = !recipe.isFavorite;
      _savedAiRecipes.removeWhere((r) => r.id == recipe.id);
      if (recipe.isFavorite) {
        _savedAiRecipes.add(recipe);
      }
      notifyListeners();
      return recipe.isFavorite;
    }

    // Resep AI yang dibuka kembali dari halaman Favorit.
    final savedIndex = _savedAiRecipes.indexWhere((r) => r.id == recipeId);
    if (savedIndex != -1) {
      final recipe = _savedAiRecipes[savedIndex];
      recipe.isFavorite = !recipe.isFavorite;
      if (!recipe.isFavorite) {
        _savedAiRecipes.removeAt(savedIndex);
      }
      notifyListeners();
      return recipe.isFavorite;
    }

    return false;
  }

  // 7. Cooking Checklist Management
  void startCookingRecipe(Recipe recipe) {
    _activeCookingRecipe = recipe;
    recipe.cookingStatus = CookingStatus.inProgress;
    for (var step in recipe.steps) {
      step.isCompleted = false;
    }
    notifyListeners();
  }

  void toggleStepCompleted(int stepNumber) {
    if (_activeCookingRecipe == null) return;
    final stepIndex = _activeCookingRecipe!.steps.indexWhere((s) => s.stepNumber == stepNumber);
    if (stepIndex != -1) {
      _activeCookingRecipe!.steps[stepIndex].isCompleted =
          !_activeCookingRecipe!.steps[stepIndex].isCompleted;
      notifyListeners();
    }
  }

  void completeActiveCooking() {
    if (_activeCookingRecipe != null) {
      _activeCookingRecipe!.cookingStatus = CookingStatus.completed;
      for (var step in _activeCookingRecipe!.steps) {
        step.isCompleted = true;
      }
      notifyListeners();
    }
  }

  void cancelActiveCooking() {
    if (_activeCookingRecipe != null) {
      _activeCookingRecipe!.cookingStatus = CookingStatus.notStarted;
      _activeCookingRecipe = null;
      notifyListeners();
    }
  }
}
