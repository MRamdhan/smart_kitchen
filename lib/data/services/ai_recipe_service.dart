import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../../domain/models/recipe.dart';

class AiRecipeResult {
  final List<Recipe> recipes;
  final String? errorMessage;
  final String? note;

  const AiRecipeResult({
    required this.recipes,
    this.errorMessage,
    this.note,
  });

  bool get isSuccess => recipes.isNotEmpty;
}

/// Layanan rekomendasi resep berbasis Google Gemini (AI Studio).
/// Mengirim daftar bahan yang dimiliki pengguna, lalu meminta Gemini
/// menyusun resep yang relevan dalam format JSON terstruktur.
class AiRecipeService {
  // Model Gemini yang mendukung generateContent & respons JSON.
  // gemini-3-flash-preview adalah model tercepat untuk tugas ini.
  static const List<String> _preferredModels = [
    'gemini-3-flash-preview',
    'gemini-3.5-flash',
    'gemini-2.5-flash',
  ];

  static Future<AiRecipeResult> generateRecipes({
    required List<String> ingredients,
    required String apiKey,
    int recipeCount = 5,
  }) async {
    final cleanKey = apiKey.trim();
    final cleanIngredients = ingredients
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toSet()
        .toList();

    if (cleanKey.isEmpty) {
      return const AiRecipeResult(
        recipes: [],
        errorMessage: 'API Key Gemini belum diatur.',
        note: 'Atur Gemini API Key untuk mendapatkan rekomendasi resep dari AI.',
      );
    }

    if (cleanIngredients.isEmpty) {
      return const AiRecipeResult(
        recipes: [],
        errorMessage: 'Belum ada bahan makanan yang bisa diolah.',
        note: 'Tambahkan minimal 1 bahan terlebih dahulu.',
      );
    }

    String lastError = '';
    for (final modelName in _preferredModels) {
      try {
        final recipes = await _callGeminiRecipes(
          apiKey: cleanKey,
          modelName: modelName,
          ingredients: cleanIngredients,
          recipeCount: recipeCount,
        );

        if (recipes != null && recipes.isNotEmpty) {
          return AiRecipeResult(
            recipes: recipes,
            note:
                'Resep dibuat khusus oleh Google Gemini AI ($modelName) dari bahan yang Anda miliki.',
          );
        }

        lastError = 'AI tidak mengembalikan resep yang valid.';
      } catch (e) {
        lastError = e.toString();
        debugPrint('Gemini recipe error with model $modelName: $e');
      }
    }

    return AiRecipeResult(
      recipes: const [],
      errorMessage: lastError.isNotEmpty
          ? lastError
          : 'AI tidak menemukan resep yang cocok.',
      note:
          'Rekomendasi AI sedang tidak tersedia. Anda tetap bisa memakai resep lokal atau menambah bahan.',
    );
  }

  static Future<List<Recipe>?> _callGeminiRecipes({
    required String apiKey,
    required String modelName,
    required List<String> ingredients,
    required int recipeCount,
  }) async {
    final url = Uri.parse(
      'https://generativelanguage.googleapis.com/v1beta/models/$modelName:generateContent?key=$apiKey',
    );

    final ingredientList =
        ingredients.map((e) => '- $e').join('\n');

    final promptText = '''
Anda adalah chef profesional Indonesia sekaligus ahli gizi rumahan.

Bahan makanan yang dimiliki pengguna saat ini:
$ingredientList

TUGAS:
Buat $recipeCount rekomendasi resep masakan rumahan Indonesia yang realistis, lezat, dan praktis berdasarkan bahan tersebut.

ATURAN WAJIB:
1. Gunakan bahan pengguna sebagai bahan utama. Anda boleh menambahkan MAKSIMAL 2 bahan/bumbu dasar umum yang mudah ditemukan (contoh: bawang merah, bawang putih, garam, gula, minyak goreng, air, kecap manis). Jangan menambahkan bahan lain di luar itu.
2. Jangan memakai bahan mahal atau langka di luar daftar pengguna.
3. Setiap resep berisi 3-6 langkah memasak yang jelas, singkat, dan berurutan.
4. Nama resep harus spesifik dan menggugah selera dalam Bahasa Indonesia.
5. "requiredIngredients" berisi 2-7 nama bahan. TULIS HANYA NAMA BAHAN TANPA JUMLAH, TAKARAN, SATUAN, ATAU KATA "secukupnya".
   Contoh BENAR: "Bayam", "Bawang Merah", "Garam".
   Contoh SALAH: "1 ikat bayam", "Garam secukupnya", "700 ml air".
6. "category" harus salah satu dari: "Sarapan", "Makan Siang", "Makan Malam", "Sayur & Sup", "Camilan Sehat".
7. "difficulty" harus salah satu dari: "Mudah", "Sedang", "Sulit".
8. Perkirakan "cookingTimeMinutes" antara 5-120 dan "calories" per porsi antara 50-1500.
9. Variasikan cara mengolah bahan, misalnya tumis, bening, kukus, oseng, atau goreng.
10. Jika bahan pengguna hanya sedikit, buat variasi olahan dari bahan tersebut daripada menambah banyak bahan baru.
11. Jawab HANYA dengan JSON valid tanpa markdown, tanpa penjelasan tambahan.
''';

    final requestBody = {
      'contents': [
        {
          'role': 'user',
          'parts': [
            {'text': promptText},
          ],
        }
      ],
      'generationConfig': {
        'temperature': 0.55,
        // Beri ruang cukup untuk proses berpikir (thinking) + 5 resep JSON.
        'maxOutputTokens': 16384,
        'responseMimeType': 'application/json',
        'responseSchema': {
          'type': 'OBJECT',
          'properties': {
            'recipes': {
              'type': 'ARRAY',
              'items': {
                'type': 'OBJECT',
                'properties': {
                  'title': {'type': 'STRING'},
                  'description': {'type': 'STRING'},
                  'category': {'type': 'STRING'},
                  'cookingTimeMinutes': {'type': 'INTEGER'},
                  'calories': {'type': 'INTEGER'},
                  'difficulty': {'type': 'STRING'},
                  'requiredIngredients': {
                    'type': 'ARRAY',
                    'items': {'type': 'STRING'},
                  },
                  'steps': {
                    'type': 'ARRAY',
                    'items': {
                      'type': 'OBJECT',
                      'properties': {
                        'title': {'type': 'STRING'},
                        'instruction': {'type': 'STRING'},
                      },
                      'required': ['title', 'instruction'],
                    },
                  },
                },
                'required': [
                  'title',
                  'description',
                  'category',
                  'cookingTimeMinutes',
                  'calories',
                  'difficulty',
                  'requiredIngredients',
                  'steps',
                ],
              },
            },
          },
          'required': ['recipes'],
        },
      },
    };

    final response = await http
        .post(
          url,
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode(requestBody),
        )
        .timeout(const Duration(seconds: 45));

    if (response.statusCode != 200) {
      debugPrint(
        'Gemini recipe HTTP ${response.statusCode} on $modelName: ${response.body}',
      );
      throw Exception('HTTP ${response.statusCode}');
    }

    final data = jsonDecode(response.body) as Map<String, dynamic>;
    final candidates = data['candidates'] as List<dynamic>?;
    if (candidates == null || candidates.isEmpty) return null;

    final content = candidates.first['content'] as Map<String, dynamic>?;
    final parts = content?['parts'] as List<dynamic>?;
    if (parts == null || parts.isEmpty) return null;

    final buffer = StringBuffer();
    for (final part in parts) {
      if (part is Map<String, dynamic>) {
        // Lewati bagian "thinking" agar JSON tidak tercampur teks penalaran.
        if (part['thought'] == true) continue;
        final text = part['text'];
        if (text is String && text.trim().isNotEmpty) {
          buffer.write(text);
        }
      }
    }

    final rawText = buffer.toString().trim();
    debugPrint(
      'Gemini recipe response ($modelName): ${rawText.length} chars, '
      'finishReason=${candidates.first['finishReason']}',
    );
    if (rawText.isEmpty) return null;

    final decoded = _decodeJson(rawText);
    if (decoded == null) return null;

    List<dynamic>? rawRecipes;
    if (decoded is Map<String, dynamic>) {
      rawRecipes =
          (decoded['recipes'] as List<dynamic>?) ??
          (decoded['resep'] as List<dynamic>?);
    } else if (decoded is List<dynamic>) {
      rawRecipes = decoded;
    }

    if (rawRecipes == null || rawRecipes.isEmpty) return null;

    final timestamp = DateTime.now().millisecondsSinceEpoch;
    final recipes = <Recipe>[];
    final usedTitles = <String>{};

    for (var i = 0; i < rawRecipes.length; i++) {
      final item = rawRecipes[i];
      if (item is! Map<String, dynamic>) continue;

      final recipe = _parseRecipe(
        item,
        id: 'ai_rec_${timestamp}_$i',
      );
      if (recipe == null) continue;

      final titleKey = recipe.title.toLowerCase();
      if (usedTitles.contains(titleKey)) continue;
      usedTitles.add(titleKey);
      recipes.add(recipe);
    }

    return recipes;
  }

  /// Membersihkan pembungkus markdown (jika ada) lalu mengurai JSON.
  static dynamic _decodeJson(String rawText) {
    var text = rawText.trim();

    if (text.startsWith('```')) {
      text = text.replaceFirst(RegExp(r'^```[a-zA-Z]*\s*'), '');
      if (text.endsWith('```')) {
        text = text.substring(0, text.length - 3);
      }
      text = text.trim();
    }

    try {
      return jsonDecode(text);
    } catch (_) {
      // Cadangan: ambil objek JSON pertama yang ditemukan.
      final start = text.indexOf('{');
      final end = text.lastIndexOf('}');
      if (start != -1 && end > start) {
        try {
          return jsonDecode(text.substring(start, end + 1));
        } catch (_) {
          return null;
        }
      }
      return null;
    }
  }

  static Recipe? _parseRecipe(
    Map<String, dynamic> json, {
    required String id,
  }) {
    final title =
        (json['title'] ?? json['nama'] ?? '').toString().trim();
    if (title.isEmpty) return null;

    final description =
        (json['description'] ?? json['deskripsi'] ?? '').toString().trim();
    if (description.isEmpty) return null;

    final rawIngredients =
        json['requiredIngredients'] ?? json['bahan'] ?? json['ingredients'];
    final requiredIngredients = _stringList(rawIngredients);
    if (requiredIngredients.isEmpty) return null;

    final rawSteps = json['steps'] ?? json['langkah'];
    if (rawSteps is! List<dynamic> || rawSteps.isEmpty) return null;

    final steps = <RecipeStep>[];
    for (final rawStep in rawSteps) {
      if (rawStep is! Map<String, dynamic>) continue;
      final stepTitle =
          (rawStep['title'] ?? rawStep['judul'] ?? '').toString().trim();
      final instruction =
          (rawStep['instruction'] ?? rawStep['instruksi'] ?? rawStep['detail'] ?? '')
              .toString()
              .trim();
      if (instruction.isEmpty) continue;
      steps.add(
        RecipeStep(
          stepNumber: steps.length + 1,
          title: stepTitle.isEmpty
              ? 'Langkah ${steps.length + 1}'
              : stepTitle,
          instruction: instruction,
        ),
      );
    }

    if (steps.isEmpty) return null;

    final category = _normalizeCategory(
      (json['category'] ?? json['kategori'] ?? '').toString(),
    );
    final difficulty = _normalizeDifficulty(
      (json['difficulty'] ?? json['kesulitan'] ?? '').toString(),
    );

    final cookingTime =
        _toInt(json['cookingTimeMinutes'] ?? json['waktu'], fallback: 25)
            .clamp(5, 180);
    final calories =
        _toInt(json['calories'] ?? json['kalori'], fallback: 250)
            .clamp(50, 1500);

    return Recipe(
      id: id,
      title: title,
      description: description,
      category: category,
      cookingTimeMinutes: cookingTime,
      calories: calories,
      difficulty: difficulty,
      imageUrl: '',
      categoryIcon: _categoryIcon(category),
      requiredIngredients: requiredIngredients,
      steps: steps,
    );
  }

  // Kata satuan/takaran/keterangan yang harus dibuang dari nama bahan.
  static const Set<String> _ingredientStopWords = {
    'ikat', 'buah', 'butir', 'siung', 'cm', 'gram', 'gr', 'kg', 'ml',
    'liter', 'sdm', 'sdt', 'sendok', 'makan', 'teh', 'batang', 'lembar',
    'potong', 'ruas', 'ekor', 'bungkus', 'papan', 'ons', 'secukupnya',
    'secukup', 'sesuai', 'selera', 'iris', 'halus', 'cincang', 'geprek',
    'memarkan', 'dadu', 'kecil', 'besar', 'tipis', 'tebal', 'secangkir',
    'gelas', 'mangkuk', 'porsi', 'biji', 'rumpun', 'tangkai',
  };

  static List<String> _stringList(dynamic value) {
    if (value is! List<dynamic>) return [];
    final result = <String>[];
    final seen = <String>{};

    for (final rawItem in value) {
      // Pisahkan bila AI menggabungkan beberapa bahan: "Garam dan Gula".
      final parts = rawItem
          .toString()
          .split(RegExp(r'\s+(?:dan|atau|serta)\s+', caseSensitive: false));

      for (final part in parts) {
        final name = _cleanIngredientName(part);
        if (name.isEmpty || name.length < 2) continue;
        final key = name.toLowerCase();
        if (seen.contains(key)) continue;
        seen.add(key);
        result.add(name);
      }
    }

    return result;
  }

  /// Membersihkan nama bahan dari takaran, satuan, dan kata keterangan.
  /// Contoh: "1 ikat bayam" -> "Bayam", "Garam secukupnya" -> "Garam".
  static String _cleanIngredientName(String raw) {
    var value = raw.toLowerCase();

    // Buang isi kurung: "bawang merah (iris)" -> "bawang merah"
    value = value.replaceAll(RegExp(r'\([^)]*\)'), ' ');
    // Buang angka dan tanda baca.
    value = value.replaceAll(RegExp(r'[^a-z\s]'), ' ');

    final words = value
        .split(RegExp(r'\s+'))
        .where((word) => word.isNotEmpty)
        .where((word) => !_ingredientStopWords.contains(word))
        .toList();

    return _capitalizeWords(words.join(' '));
  }

  static String _capitalizeWords(String input) {
    if (input.isEmpty) return input;
    return input
        .split(RegExp(r'\s+'))
        .where((word) => word.isNotEmpty)
        .map((word) {
          if (word.length == 1) return word.toUpperCase();
          return word[0].toUpperCase() + word.substring(1).toLowerCase();
        })
        .join(' ');
  }

  static int _toInt(dynamic value, {required int fallback}) {
    if (value is num) return value.round();
    if (value is String) {
      final match = RegExp(r'\d+').firstMatch(value);
      if (match != null) {
        return int.tryParse(match.group(0)!) ?? fallback;
      }
    }
    return fallback;
  }

  static String _normalizeCategory(String raw) {
    final value = raw.toLowerCase();
    if (value.contains('sarapan') || value.contains('pagi')) {
      return 'Sarapan';
    }
    if (value.contains('malam')) {
      return 'Makan Malam';
    }
    if (value.contains('siang') || value.contains('makan utama')) {
      return 'Makan Siang';
    }
    if (value.contains('sayur') ||
        value.contains('sup') ||
        value.contains('soup') ||
        value.contains('veget')) {
      return 'Sayur & Sup';
    }
    if (value.contains('camil') ||
        value.contains('snack') ||
        value.contains('kue') ||
        value.contains('dessert')) {
      return 'Camilan Sehat';
    }
    return 'Makan Siang';
  }

  static String _normalizeDifficulty(String raw) {
    final value = raw.toLowerCase();
    if (value.contains('sulit') || value.contains('hard')) return 'Sulit';
    if (value.contains('sedang') ||
        value.contains('menengah') ||
        value.contains('medium')) {
      return 'Sedang';
    }
    return 'Mudah';
  }

  static IconData _categoryIcon(String category) {
    switch (category) {
      case 'Sarapan':
        return Icons.wb_sunny_outlined;
      case 'Makan Siang':
        return Icons.lunch_dining_outlined;
      case 'Makan Malam':
        return Icons.dinner_dining_outlined;
      case 'Sayur & Sup':
        return Icons.eco_outlined;
      case 'Camilan Sehat':
        return Icons.bakery_dining_outlined;
      default:
        return Icons.restaurant_menu_outlined;
    }
  }
}
