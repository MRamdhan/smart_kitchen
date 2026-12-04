import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../../domain/models/recipe.dart';
import '../services/ai_ingredient_service.dart';
import '../services/ai_recipe_service.dart';
import 'recipe_repository.dart';

class PhotoScenario {
  final String id;
  final String title;
  final String subtitle;
  final IconData icon;
  final Color color;
  final List<String> detectedIngredients;
  final bool simulateNoDetection;

  const PhotoScenario({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.color,
    required this.detectedIngredients,
    this.simulateNoDetection = false,
  });
}

class ScanRepository extends ChangeNotifier {
  final RecipeRepository _recipeRepository;

  static const String _envGeminiApiKey =
      String.fromEnvironment('GEMINI_API_KEY');

  static const List<String> popularIngredientsMaster = [
    'Telur',
    'Bawang Merah',
    'Bawang Putih',
    'Cabai',
    'Tomat',
    'Ayam',
    'Kangkung',
    'Tahu',
    'Tempe',
    'Wortel',
    'Buncis',
    'Nasi',
    'Kecap Manis',
    'Minyak Goreng',
    'Garam',
    'Merica',
    'Jahe',
    'Daun Bawang',
    'Kentang',
    'Sosis',
    'Daging Sapi',
    'Ikan',
    'Udang',
    'Bayam',
    'Brokoli',
    'Kol',
    'Jagung',
    'Sawi',
    'Tauge',
    'Santan',
    'Tepung Terigu',
    'Gula',
  ];

  static final List<PhotoScenario> sampleScenarios = [
    const PhotoScenario(
      id: 'scen_1',
      title: 'Kulkas Pagi: Telur & Tomat',
      subtitle: 'Terdeteksi: Telur, Tomat, Bawang Merah, Cabai',
      icon: Icons.egg_outlined,
      color: Colors.amber,
      detectedIngredients: ['Telur', 'Tomat', 'Bawang Merah', 'Cabai'],
    ),
    const PhotoScenario(
      id: 'scen_2',
      title: 'Sayuran Pasar: Kangkung & Tahu',
      subtitle: 'Terdeteksi: Kangkung, Tahu, Bawang Putih, Cabai',
      icon: Icons.grass,
      color: Colors.green,
      detectedIngredients: ['Kangkung', 'Tahu', 'Bawang Putih', 'Cabai'],
    ),
    const PhotoScenario(
      id: 'scen_3',
      title: 'Dapur Siap Masak: Ayam & Sayur Sop',
      subtitle: 'Terdeteksi: Ayam, Wortel, Kentang, Bawang Putih, Daun Bawang',
      icon: Icons.soup_kitchen_outlined,
      color: Colors.orange,
      detectedIngredients: [
        'Ayam',
        'Wortel',
        'Kentang',
        'Bawang Putih',
        'Daun Bawang',
      ],
    ),
    const PhotoScenario(
      id: 'scen_4',
      title: 'Bahan Terbatas: Hanya Tempe & Bawang',
      subtitle: 'Uji kondisi resep cocok sebagian / saran tambah bahan',
      icon: Icons.kitchen,
      color: Colors.deepOrange,
      detectedIngredients: ['Tempe', 'Bawang Putih'],
    ),
    const PhotoScenario(
      id: 'scen_5',
      title: 'Foto Buram / Tidak Jelas',
      subtitle: 'Uji kondisi tidak ada bahan yang dikenali AI',
      icon: Icons.blur_on,
      color: Colors.grey,
      detectedIngredients: [],
      simulateNoDetection: true,
    ),
  ];

  ScanRepository(this._recipeRepository);

  String _geminiApiKey = _envGeminiApiKey;
  String get geminiApiKey => _geminiApiKey;

  bool _isScanning = false;
  bool get isScanning => _isScanning;

  String _scanningStatus = 'Menganalisis foto bahan masakan...';
  String get scanningStatus => _scanningStatus;

  Uint8List? _capturedImageBytes;
  Uint8List? get capturedImageBytes => _capturedImageBytes;

  PhotoScenario? _currentScenario;
  PhotoScenario? get currentScenario => _currentScenario;

  bool _noIngredientsRecognized = false;
  bool get noIngredientsRecognized => _noIngredientsRecognized;

  List<String> _userIngredients = [];
  List<String> get userIngredients => List.unmodifiable(_userIngredients);

  List<Recipe> _aiRecommendations = [];
  List<Recipe> get aiRecommendations => List.unmodifiable(_aiRecommendations);

  bool _isAiRecommendationLoading = false;
  bool get isAiRecommendationLoading => _isAiRecommendationLoading;

  String? _aiRecommendationError;
  String? get aiRecommendationError => _aiRecommendationError;

  List<Recipe> _localRecipes = [];
  List<Recipe> get allRecipes => List.unmodifiable(_localRecipes);

  String _aiRecommendationSignature = '';
  int _aiRequestId = 0;

  Future<void> ensureLocalRecipesLoaded() async {
    if (_localRecipes.isEmpty) {
      _localRecipes = await _recipeRepository.getRecipes();
      notifyListeners();
    }
  }

  List<MapEntry<Recipe, double>> get matchedRecipeRecommendations {
    if (_userIngredients.isEmpty || _localRecipes.isEmpty) return [];
    final list = _localRecipes
        .map((r) => MapEntry(r, r.matchPercentage(_userIngredients)))
        .toList();
    list.sort((a, b) => b.value.compareTo(a.value));
    return list;
  }

  void setGeminiApiKey(String key) {
    _geminiApiKey = key.trim();
    notifyListeners();
  }

  Future<void> processRealImage(XFile imageFile) async {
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

      if (result.ingredients.isEmpty) {
        _noIngredientsRecognized = true;
        _userIngredients = [];
      } else {
        _noIngredientsRecognized = false;
        _userIngredients = List.from(result.ingredients);
      }
    } catch (_) {
      _noIngredientsRecognized = true;
      _userIngredients = [];
    } finally {
      _isScanning = false;
      notifyListeners();
    }
  }

  void selectPhotoScenario(PhotoScenario scenario) {
    _currentScenario = scenario;
    _capturedImageBytes = null;
    _isScanning = true;
    _noIngredientsRecognized = false;
    _resetAiRecommendations();
    _scanningStatus = 'Memproses skenario demo...';
    notifyListeners();

    Future.delayed(const Duration(milliseconds: 1200), () {
      _isScanning = false;
      if (scenario.simulateNoDetection || scenario.detectedIngredients.isEmpty) {
        _noIngredientsRecognized = true;
        _userIngredients = [];
      } else {
        _noIngredientsRecognized = false;
        _userIngredients = List.from(scenario.detectedIngredients);
      }
      notifyListeners();
    });
  }

  void addIngredient(String ingredientName) {
    final cleanName = ingredientName.trim();
    if (cleanName.isNotEmpty &&
        !_userIngredients
            .any((b) => b.toLowerCase() == cleanName.toLowerCase())) {
      _userIngredients.add(cleanName);
      _noIngredientsRecognized = false;
      notifyListeners();
    }
  }

  void removeIngredient(String ingredientName) {
    _userIngredients.removeWhere(
      (b) => b.toLowerCase() == ingredientName.trim().toLowerCase(),
    );
    notifyListeners();
  }

  void clearIngredients() {
    _userIngredients.clear();
    _currentScenario = null;
    _capturedImageBytes = null;
    _noIngredientsRecognized = false;
    _resetAiRecommendations();
    notifyListeners();
  }

  Future<List<Recipe>> getLocalMatchedRecipes() async {
    if (_userIngredients.isEmpty) return [];
    final all = await _recipeRepository.getRecipes();
    final matched = all
        .where((r) => r.matchPercentage(_userIngredients) > 0)
        .toList();
    matched.sort(
      (a, b) => b
          .matchPercentage(_userIngredients)
          .compareTo(a.matchPercentage(_userIngredients)),
    );
    return matched;
  }

  Future<void> generateAiRecommendations({bool force = false}) async {
    if (_userIngredients.isEmpty) return;
    if (_isAiRecommendationLoading) return;
    await ensureLocalRecipesLoaded();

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

      if (requestId != _aiRequestId) return;

      if (result.recipes.isEmpty) {
        _aiRecommendationError =
            result.errorMessage ?? 'Rekomendasi AI tidak tersedia.';
      } else {
        final localRecipes = await _recipeRepository.getRecipes();
        final localTitles =
            localRecipes.map((r) => r.title.trim().toLowerCase()).toSet();
        _aiRecommendations = result.recipes
            .where((r) => !localTitles.contains(r.title.trim().toLowerCase()))
            .toList();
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
    final list = _userIngredients.map((e) => e.trim().toLowerCase()).toList()
      ..sort();
    return list.join('|');
  }

  void _resetAiRecommendations() {
    _aiRequestId++;
    _aiRecommendations = [];
    _aiRecommendationError = null;
    _aiRecommendationSignature = '';
    _isAiRecommendationLoading = false;
  }
}
