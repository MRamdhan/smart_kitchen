import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

enum DetectionSource {
  gemini,
  localManual,
  scenario,
}

class IngredientDetectionResult {
  final List<String> ingredients;
  final DetectionSource source;
  final String? errorMessage;
  final String? note;

  const IngredientDetectionResult({
    required this.ingredients,
    required this.source,
    this.errorMessage,
    this.note,
  });
}

class AiIngredientService {
  // Model-model Gemini yang terbukti responsif dan mendukung multimodal vision
  // gemini-3-flash-preview terbukti paling cepat (~1.7s)
  static const List<String> _preferredModels = [
    'gemini-3-flash-preview',
    'gemini-3.6-flash',
    'gemini-3.8-flash',
    'gemini-2.5-flash',
  ];

  /// Deteksi bahan makanan dari gambar mentah (Uint8List).
  static Future<IngredientDetectionResult> detectIngredients(
    Uint8List imageBytes, {
    required String apiKey,
  }) async {
    final cleanKey = apiKey.trim();

    if (cleanKey.isEmpty) {
      return const IngredientDetectionResult(
        ingredients: [],
        source: DetectionSource.localManual,
        errorMessage: 'API Key Gemini belum diatur.',
        note: 'Silakan atur Gemini API Key untuk deteksi otomatis.',
      );
    }

    if (imageBytes.isEmpty) {
      return const IngredientDetectionResult(
        ingredients: [],
        source: DetectionSource.localManual,
        errorMessage: 'File foto kosong atau tidak terbaca.',
        note: 'Foto tidak memiliki data yang valid.',
      );
    }

    // Coba memanggil endpoint Gemini
    String lastError = '';
    for (final modelName in _preferredModels) {
      try {
        final result = await _callGeminiVision(imageBytes, cleanKey, modelName);
        if (result != null && result.ingredients.isNotEmpty) {
          return result;
        }
      } catch (e) {
        lastError = e.toString();
        debugPrint('Gemini vision error with model $modelName: $e');
      }
    }

    // Jika model berhasil mengembalikan teks tapi tidak ada bahan yang cocok
    return IngredientDetectionResult(
      ingredients: [],
      source: DetectionSource.localManual,
      errorMessage: lastError,
      note: lastError.isNotEmpty
          ? 'Koneksi AI mengalami kendala ($lastError). Anda dapat memilih bahan manual di bawah.'
          : 'AI tidak mendeteksi bahan makanan pada foto ini. Silakan input bahan secara manual.',
    );
  }

  /// Panggil REST API Gemini generateContent dengan gambar Base64
  static Future<IngredientDetectionResult?> _callGeminiVision(
    Uint8List imageBytes,
    String apiKey,
    String modelName,
  ) async {
    final url = Uri.parse(
      'https://generativelanguage.googleapis.com/v1beta/models/$modelName:generateContent?key=$apiKey',
    );

    // Tentukan mime type dari header byte gambar
    String mimeType = 'image/jpeg';
    if (imageBytes.length >= 4) {
      if (imageBytes[0] == 0x89 && imageBytes[1] == 0x50 && imageBytes[2] == 0x4E && imageBytes[3] == 0x47) {
        mimeType = 'image/png';
      } else if (imageBytes[0] == 0x52 && imageBytes[1] == 0x49 && imageBytes[2] == 0x46 && imageBytes[3] == 0x46) {
        mimeType = 'image/webp';
      }
    }

    final base64Image = base64Encode(imageBytes);

    const promptText = '''
TUGAS: Analisis foto ini dengan teliti, lalu sebutkan SEMUA bahan makanan yang benar-benar terlihat di dalam foto. Jangan hanya menyebut bahan yang paling dominan, paling besar, atau yang berada di tengah.

PANDUAN MENJAWAB:
- Periksa seluruh area foto, termasuk bahan yang ada di pinggir, di belakang, atau sebagian tertutup bahan lain.
- Jika terlihat nasi, telur, bawang merah, bawang putih, dan ayam sekaligus, maka SEMUA bahan itu harus disebutkan (5 bahan).
- Gunakan nama bahan dalam Bahasa Indonesia standar dan sesingkat mungkin. Contoh: "Bawang Merah", bukan "bawang merah yang sudah diiris".
- Tulis nama bahan yang sama hanya satu kali.
- Jangan menambahkan bahan yang tidak terlihat di foto.
- Jika sama sekali BUKAN bahan makanan (foto dinding, gelap total, atau benda non-makanan), kembalikan daftar bahan yang kosong.
''';

    final requestBody = {
      'contents': [
        {
          'parts': [
            {'text': promptText},
            {
              'inline_data': {
                'mime_type': mimeType,
                'data': base64Image,
              }
            }
          ]
        }
      ],
      'generationConfig': {
        'temperature': 0.1,
        // Model Gemini 3 memakai sebagian token untuk "thinking". Batas yang
        // terlalu kecil (150) membuat jawaban terpotong sehingga hanya bahan
        // pertama yang sempat tertulis. Beri ruang yang cukup.
        'maxOutputTokens': 2048,
        'responseMimeType': 'application/json',
        'responseSchema': {
          'type': 'OBJECT',
          'properties': {
            'ingredients': {
              'type': 'ARRAY',
              'items': {'type': 'STRING'},
            },
          },
          'required': ['ingredients'],
        },
      }
    };

    final response = await http
        .post(
          url,
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode(requestBody),
        )
        .timeout(const Duration(seconds: 30));

    if (response.statusCode != 200) {
      debugPrint('Gemini HTTP ${response.statusCode} on $modelName: ${response.body}');
      throw Exception('HTTP ${response.statusCode}');
    }

    final data = jsonDecode(response.body) as Map<String, dynamic>;
    final candidates = data['candidates'] as List<dynamic>?;
    if (candidates == null || candidates.isEmpty) {
      return null;
    }

    final content = candidates[0]['content'] as Map<String, dynamic>?;
    final parts = content?['parts'] as List<dynamic>?;
    if (parts == null || parts.isEmpty) {
      return null;
    }

    // Gabungkan SEMUA bagian teks, tetapi lewati bagian "thought" karena
    // isinya adalah proses berpikir model, bukan daftar bahan.
    final buffer = StringBuffer();
    for (final part in parts) {
      if (part is Map<String, dynamic>) {
        if (part['thought'] == true) continue;
        final partText = part['text'];
        if (partText is String && partText.trim().isNotEmpty) {
          buffer.write(partText);
        }
      }
    }

    final text = buffer.toString().trim();
    debugPrint(
      'Gemini Raw Response from $modelName: $text '
      '(finishReason=${candidates[0]['finishReason']})',
    );

    if (text.isEmpty || text.toUpperCase().contains('TIDAK_ADA_BAHAN')) {
      return const IngredientDetectionResult(
        ingredients: [],
        source: DetectionSource.gemini,
        note: 'Tidak ada bahan makanan yang terdeteksi pada foto.',
      );
    }

    // Normalisasi dan ekstraksi pintar nama bahan
    final detectedList = _extractIngredients(text);

    return IngredientDetectionResult(
      ingredients: detectedList,
      source: DetectionSource.gemini,
      note: detectedList.isEmpty
          ? 'Tidak ada bahan makanan yang terdeteksi pada foto.'
          : null,
    );
  }

  /// Mengambil daftar bahan dari jawaban AI (JSON terstruktur) dengan
  /// cadangan ekstraksi kata kunci bila format JSON tidak terbaca.
  static List<String> _extractIngredients(String text) {
    final fromJson = _parseJsonIngredients(text);
    if (fromJson != null) {
      return fromJson;
    }
    return _smartExtractIngredients(text);
  }

  /// Membaca balasan JSON Gemini, baik berupa objek {"ingredients": [...]}
  /// maupun array string biasa. Mengembalikan null bila bukan JSON.
  static List<String>? _parseJsonIngredients(String text) {
    var raw = text.trim();

    // Buang pembungkus markdown bila ada.
    if (raw.startsWith('```')) {
      raw = raw.replaceFirst(RegExp(r'^```[a-zA-Z]*\s*'), '');
      if (raw.endsWith('```')) {
        raw = raw.substring(0, raw.length - 3);
      }
      raw = raw.trim();
    }

    dynamic decoded;
    try {
      decoded = jsonDecode(raw);
    } catch (_) {
      final start = raw.indexOf('{');
      final end = raw.lastIndexOf('}');
      if (start != -1 && end > start) {
        try {
          decoded = jsonDecode(raw.substring(start, end + 1));
        } catch (_) {
          decoded = null;
        }
      }
      if (decoded == null) {
        final arrStart = raw.indexOf('[');
        final arrEnd = raw.lastIndexOf(']');
        if (arrStart != -1 && arrEnd > arrStart) {
          try {
            decoded = jsonDecode(raw.substring(arrStart, arrEnd + 1));
          } catch (_) {
            decoded = null;
          }
        }
      }
    }

    if (decoded is! Map<String, dynamic> && decoded is! List<dynamic>) {
      return null;
    }

    List<dynamic>? items;
    if (decoded is List<dynamic>) {
      items = decoded;
    } else if (decoded is Map<String, dynamic>) {
      final value = decoded['ingredients'] ??
          decoded['bahan'] ??
          decoded['items'] ??
          decoded['result'];
      if (value is List<dynamic>) {
        items = value;
      }
    }

    if (items == null) {
      return null;
    }

    final result = <String>[];
    final seen = <String>{};
    for (final item in items) {
      for (final name in _normalizeIngredient(item.toString())) {
        if (seen.add(name.toLowerCase())) {
          result.add(name);
        }
      }
    }
    return result;
  }

  /// Mengubah satu nama bahan mentah dari AI menjadi nama standar.
  /// Contoh: "bawang merah (iris)" -> "Bawang Merah".
  static List<String> _normalizeIngredient(String raw) {
    var cleaned = raw.toLowerCase();
    cleaned = cleaned.replaceAll(RegExp(r'\([^)]*\)'), ' ');
    cleaned = cleaned.replaceAll(RegExp(r'^[\-\*\d\.\)\s]+'), ' ');
    cleaned = cleaned.replaceAll(RegExp(r'[^a-z\s&/]'), ' ');
    cleaned = cleaned.replaceAll(RegExp(r'\s+'), ' ').trim();

    if (cleaned.isEmpty) return const [];

    // Pisahkan bila AI menggabungkan beberapa bahan: "Garam dan Gula".
    final segments = cleaned
        .split(RegExp(r'\s+(?:dan|serta|atau)\s+|[&/]'))
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty);

    final result = <String>[];
    for (final segment in segments) {
      final known = _matchKnownIngredients(segment);
      if (known.isNotEmpty) {
        result.addAll(known);
        continue;
      }
      if (segment.length < 2 || segment.length > 40) continue;
      if (segment.contains('tidak') || segment.contains('bukan')) continue;
      result.add(_capitalizeWords(segment));
    }
    return result;
  }

  /// Ekstraksi cerdas untuk memetakan teks AI ke daftar bahan makanan standar
  static List<String> _smartExtractIngredients(String text) {
    final known = _matchKnownIngredients(text.toLowerCase());
    if (known.isNotEmpty) {
      return known;
    }

    // Jika tidak ada kata kunci yang cocok, gunakan parsing koma standar.
    final rawItems = text
        .replaceAll('\n', ',')
        .split(',')
        .map((e) => e.replaceAll(RegExp(r'^[-\*\d\.\s]+'), '').trim())
        .where((e) => e.isNotEmpty && e.length > 1 && !e.toLowerCase().contains('tidak'));

    final result = <String>[];
    final seen = <String>{};
    for (final item in rawItems) {
      for (final name in _normalizeIngredient(item)) {
        if (seen.add(name.toLowerCase())) {
          result.add(name);
        }
      }
    }
    return result;
  }

  /// Mencocokkan teks ke nama bahan baku standar yang dipakai aplikasi.
  static List<String> _matchKnownIngredients(String textLower) {
    final found = <String>{};

    // 1. Pengecekan kata kunci spesifik (menangani variasi teks AI seperti "telur ayam", "sebutir telur", dll)
    if (RegExp(r'\btelur\b').hasMatch(textLower)) {
      found.add('Telur');
    }
    if (RegExp(r'(?<!telur\s)\bayam\b|\bdaging ayam\b').hasMatch(textLower)) {
      found.add('Ayam');
    }
    if (RegExp(r'\btomat\b').hasMatch(textLower)) {
      found.add('Tomat');
    }
    if (RegExp(r'\bbawang merah\b').hasMatch(textLower)) {
      found.add('Bawang Merah');
    }
    if (RegExp(r'\bbawang putih\b').hasMatch(textLower)) {
      found.add('Bawang Putih');
    } else if (RegExp(r'\bbawang\b').hasMatch(textLower) && !found.contains('Bawang Merah')) {
      found.add('Bawang Merah');
    }
    if (RegExp(r'\b(cabai|cabe|lombok)\b').hasMatch(textLower)) {
      found.add('Cabai');
    }
    if (RegExp(r'\b(tempe|tempeh)\b').hasMatch(textLower)) {
      found.add('Tempe');
    }
    if (RegExp(r'\btahu\b').hasMatch(textLower)) {
      found.add('Tahu');
    }
    if (RegExp(r'\bkentang\b').hasMatch(textLower)) {
      found.add('Kentang');
    }
    if (RegExp(r'\bwortel\b').hasMatch(textLower)) {
      found.add('Wortel');
    }
    if (RegExp(r'\bkangkung\b').hasMatch(textLower)) {
      found.add('Kangkung');
    }
    if (RegExp(r'\bbuncis\b').hasMatch(textLower)) {
      found.add('Buncis');
    }
    if (RegExp(r'\b(sosis|sosis sapi|sosis ayam)\b').hasMatch(textLower)) {
      found.add('Sosis');
    }
    if (RegExp(r'\bdaun bawang\b').hasMatch(textLower)) {
      found.add('Daun Bawang');
    }
    if (RegExp(r'\b(nasi|beras)\b').hasMatch(textLower)) {
      found.add('Nasi');
    }
    if (RegExp(r'\bkecap\b').hasMatch(textLower)) {
      found.add('Kecap Manis');
    }
    if (RegExp(r'\bminyak\b').hasMatch(textLower)) {
      found.add('Minyak Goreng');
    }
    if (RegExp(r'\bgaram\b').hasMatch(textLower)) {
      found.add('Garam');
    }
    if (RegExp(r'\b(merica|lada)\b').hasMatch(textLower)) {
      found.add('Merica');
    }
    if (RegExp(r'\bjahe\b').hasMatch(textLower)) {
      found.add('Jahe');
    }
    if (RegExp(r'\b(daging|daging sapi|sapi)\b').hasMatch(textLower) && !RegExp(r'\bsosis sapi\b').hasMatch(textLower)) {
      found.add('Daging Sapi');
    }
    if (RegExp(r'\bikan\b').hasMatch(textLower)) {
      found.add('Ikan');
    }
    if (RegExp(r'\budang\b').hasMatch(textLower)) {
      found.add('Udang');
    }
    if (RegExp(r'\bbayam\b').hasMatch(textLower)) {
      found.add('Bayam');
    }
    if (RegExp(r'\bsawi\b').hasMatch(textLower)) {
      found.add('Sawi');
    }
    if (RegExp(r'\bjagung\b').hasMatch(textLower)) {
      found.add('Jagung');
    }
    if (RegExp(r'\b(tauge|toge)\b').hasMatch(textLower)) {
      found.add('Tauge');
    }

    return found.toList();
  }

  static String _capitalizeWords(String input) {
    if (input.isEmpty) return input;
    return input.split(' ').map((word) {
      if (word.isEmpty) return '';
      return word[0].toUpperCase() + word.substring(1).toLowerCase();
    }).join(' ');
  }
}
