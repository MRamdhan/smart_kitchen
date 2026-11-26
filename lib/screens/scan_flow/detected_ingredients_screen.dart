import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../../providers/app_state.dart';
import '../../data/sample_data.dart';
import '../../theme/app_theme.dart';
import 'ai_scanning_screen.dart';
import 'recipe_recommendation_screen.dart';

class DetectedIngredientsScreen extends StatefulWidget {
  final AppState appState;

  const DetectedIngredientsScreen({super.key, required this.appState});

  @override
  State<DetectedIngredientsScreen> createState() => _DetectedIngredientsScreenState();
}

class _DetectedIngredientsScreenState extends State<DetectedIngredientsScreen> {
  final TextEditingController _ingredientInputController = TextEditingController();

  @override
  void dispose() {
    _ingredientInputController.dispose();
    super.dispose();
  }

  Future<void> _retakePhoto(ImageSource source) async {
    try {
      final picker = ImagePicker();
      final XFile? image = await picker.pickImage(
        source: source,
        maxWidth: 800,
        maxHeight: 800,
        imageQuality: 70,
      );

      if (!mounted) return;
      if (image != null) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) => AiScanningScreen(appState: widget.appState),
          ),
        );
        widget.appState.processRealImage(image);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Gagal mengambil foto: $e'),
            backgroundColor: Colors.redAccent,
          ),
        );
      }
    }
  }

  void _showAddIngredientDialog() {
    _ingredientInputController.clear();
    showDialog(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              title: const Row(
                children: [
                  Icon(Icons.add_circle_outline, color: AppTheme.primaryGreen),
                  SizedBox(width: 8),
                  Text('Input Bahan Manual', style: TextStyle(fontSize: 18)),
                ],
              ),
              content: SizedBox(
                width: double.maxFinite,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Ketik nama bahan atau pilih dari rekomendasi populer:',
                      style: TextStyle(fontSize: 13, color: AppTheme.textMuted),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _ingredientInputController,
                      decoration: InputDecoration(
                        hintText: 'Contoh: Telur, Bawang, Bayam...',
                        prefixIcon: const Icon(Icons.search),
                        suffixIcon: IconButton(
                          icon: const Icon(Icons.add, color: AppTheme.primaryGreen),
                          onPressed: () {
                            if (_ingredientInputController.text.trim().isNotEmpty) {
                              widget.appState.addIngredient(_ingredientInputController.text.trim());
                              _ingredientInputController.clear();
                              Navigator.pop(ctx);
                              setState(() {});
                            }
                          },
                        ),
                      ),
                      onSubmitted: (val) {
                        if (val.trim().isNotEmpty) {
                          widget.appState.addIngredient(val.trim());
                          Navigator.pop(ctx);
                          setState(() {});
                        }
                      },
                    ),
                    const SizedBox(height: 14),
                    const Text(
                      'Bahan Populer Cepat:',
                      style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: SampleData.popularIngredientsMaster.take(12).map((ing) {
                        final alreadyAdded = widget.appState.userIngredients
                            .any((b) => b.toLowerCase() == ing.toLowerCase());
                        return ActionChip(
                          avatar: Icon(
                            alreadyAdded ? Icons.check : Icons.add,
                            size: 16,
                            color: alreadyAdded ? Colors.grey : AppTheme.primaryGreen,
                          ),
                          label: Text(
                            ing,
                            style: TextStyle(
                              fontSize: 12,
                              color: alreadyAdded ? Colors.grey : AppTheme.textMain,
                            ),
                          ),
                          onPressed: alreadyAdded
                              ? null
                              : () {
                                  widget.appState.addIngredient(ing);
                                  Navigator.pop(ctx);
                                  setState(() {});
                                },
                        );
                      }).toList(),
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(ctx),
                  child: const Text('Tutup'),
                ),
                ElevatedButton(
                  onPressed: () {
                    if (_ingredientInputController.text.trim().isNotEmpty) {
                      widget.appState.addIngredient(_ingredientInputController.text.trim());
                    }
                    Navigator.pop(ctx);
                    setState(() {});
                  },
                  child: const Text('Tambahkan'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  void _proceedToMatching() {
    if (widget.appState.userIngredients.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Tambahkan minimal 1 bahan makanan untuk mencari resep.'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => RecipeRecommendationScreen(appState: widget.appState),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ingredients = widget.appState.userIngredients;
    final isNoneRecognized = widget.appState.noIngredientsRecognized && ingredients.isEmpty;
    final imageBytes = widget.appState.capturedImageBytes;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Daftar Bahan Terdeteksi'),
        actions: [
          IconButton(
            tooltip: 'Tambah Bahan Manual',
            icon: const Icon(Icons.add_circle, color: AppTheme.primaryGreen),
            onPressed: _showAddIngredientDialog,
          ),
        ],
      ),
      body: isNoneRecognized
          // KONDISI: Jika tidak ada bahan yang dikenali
          ? Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(28.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    if (imageBytes != null)
                      Container(
                        width: 140,
                        height: 140,
                        margin: const EdgeInsets.only(bottom: 20),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: Colors.redAccent.withValues(alpha: 0.5)),
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(15),
                          child: Image.memory(imageBytes, fit: BoxFit.cover),
                        ),
                      )
                    else
                      Container(
                        width: 90,
                        height: 90,
                        decoration: const BoxDecoration(
                          color: Color(0xFFFEE2E2),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.search_off_rounded,
                          size: 48,
                          color: Colors.redAccent,
                        ),
                      ),
                    const SizedBox(height: 16),
                    const Text(
                      'Tidak Ada Bahan yang Dikenali',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: AppTheme.textMain,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 10),
                    const Text(
                      'Foto mungkin terlalu gelap, buram, atau bahan tidak terlihat jelas. Anda dapat memotret ulang atau memasukkan bahan secara manual!',
                      style: TextStyle(fontSize: 14, color: AppTheme.textMuted),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 24),
                    ElevatedButton.icon(
                      icon: const Icon(Icons.camera_alt, size: 20),
                      label: const Text('Foto Ulang dengan Kamera'),
                      onPressed: () => _retakePhoto(ImageSource.camera),
                    ),
                    const SizedBox(height: 10),
                    OutlinedButton.icon(
                      icon: const Icon(Icons.edit_note, size: 20),
                      label: const Text('Input Bahan Manual'),
                      onPressed: _showAddIngredientDialog,
                    ),
                    const SizedBox(height: 20),
                    const Divider(),
                    const SizedBox(height: 10),
                    const Text(
                      'Pilih Cepat Bahan Anda:',
                      style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppTheme.textMain),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      alignment: WrapAlignment.center,
                      children: ['Telur', 'Ayam', 'Tomat', 'Cabai', 'Bawang Merah', 'Tempe', 'Tahu', 'Kentang'].map((item) {
                        return ActionChip(
                          avatar: const Icon(Icons.add, size: 14, color: AppTheme.primaryGreen),
                          label: Text(item, style: const TextStyle(fontSize: 11)),
                          onPressed: () {
                            widget.appState.addIngredient(item);
                            setState(() {});
                          },
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 14),
                    TextButton.icon(
                      icon: const Icon(Icons.arrow_back),
                      label: const Text('Kembali ke Beranda'),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ],
                ),
              ),
            )
          // TAMPILKAN HASIL DETEKSI FOTO & DAFTAR BAHAN
          : Column(
              children: [
                // Info Card Foto Kamera
                if (imageBytes != null)
                  Container(
                    margin: const EdgeInsets.fromLTRB(16, 12, 16, 4),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF0FDF4),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: AppTheme.primaryGreen.withValues(alpha: 0.3)),
                    ),
                    child: Row(
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(10),
                          child: Image.memory(
                            imageBytes,
                            width: 60,
                            height: 60,
                            fit: BoxFit.cover,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Row(
                            children: [
                              const Icon(Icons.check_circle, size: 18, color: AppTheme.primaryGreen),
                              const SizedBox(width: 6),
                              Text(
                                '${ingredients.length} Bahan Terdeteksi',
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 14,
                                  color: AppTheme.primaryDark,
                                ),
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.flip_camera_ios, size: 20, color: AppTheme.primaryGreen),
                          tooltip: 'Foto Ulang',
                          onPressed: () => _retakePhoto(ImageSource.camera),
                        ),
                      ],
                    ),
                  ),

                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.all(16),
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Bahan yang Anda Miliki:',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: AppTheme.textMain,
                            ),
                          ),
                          TextButton.icon(
                            icon: const Icon(Icons.add, size: 18),
                            label: const Text('Tambah Bahan'),
                            onPressed: _showAddIngredientDialog,
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),

                      // Daftar Bahan (Chips dengan tombol hapus)
                      Wrap(
                        spacing: 8,
                        runSpacing: 10,
                        children: ingredients.map((ingredient) {
                          return Chip(
                            backgroundColor: Colors.white,
                            side: const BorderSide(color: AppTheme.primaryGreen),
                            avatar: const CircleAvatar(
                              backgroundColor: AppTheme.primaryLight,
                              child: Icon(Icons.eco, size: 14, color: AppTheme.primaryGreen),
                            ),
                            label: Text(
                              ingredient,
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                                color: AppTheme.textMain,
                              ),
                            ),
                            deleteIcon: const Icon(Icons.cancel, size: 18, color: Colors.redAccent),
                            onDeleted: () {
                              widget.appState.removeIngredient(ingredient);
                              setState(() {});
                            },
                          );
                        }).toList(),
                      ),

                      const SizedBox(height: 24),

                      // Tambah bumbu dapur cepat
                      const Text(
                        'Punya Bumbu Pelengkap Ini di Dapur?',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                          color: AppTheme.textMain,
                        ),
                      ),
                      const SizedBox(height: 6),
                      const Text(
                        'Ketuk untuk langsung menambahkan ke daftar bahan Anda:',
                        style: TextStyle(fontSize: 11, color: AppTheme.textMuted),
                      ),
                      const SizedBox(height: 8),

                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: [
                          'Minyak Goreng',
                          'Garam',
                          'Kecap Manis',
                          'Cabai',
                          'Bawang Putih',
                          'Bawang Merah',
                          'Merica',
                        ].map((staple) {
                          final already = ingredients
                              .any((b) => b.toLowerCase() == staple.toLowerCase());
                          return ActionChip(
                            avatar: Icon(
                              already ? Icons.check : Icons.add,
                              size: 14,
                              color: already ? Colors.grey : AppTheme.primaryGreen,
                            ),
                            label: Text(
                              staple,
                              style: TextStyle(
                                fontSize: 11,
                                color: already ? Colors.grey : AppTheme.textMain,
                              ),
                            ),
                            onPressed: already
                                ? null
                                : () {
                                    widget.appState.addIngredient(staple);
                                    setState(() {});
                                  },
                          );
                        }).toList(),
                      ),

                      const SizedBox(height: 24),
                      const Divider(),
                      const SizedBox(height: 12),

                      // Info card
                      Card(
                        color: const Color(0xFFF8FAFC),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        child: Padding(
                          padding: const EdgeInsets.all(14.0),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Icon(Icons.lightbulb_outline, color: AppTheme.warmOrange, size: 22),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text(
                                      'Rekomendasi Pintar',
                                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      'Aplikasi akan menghitung persentase kecocokan resep berdasarkan bahan yang terdeteksi di atas dan menyajikan menu yang siap dimasak.',
                                      style: TextStyle(fontSize: 11, color: Colors.grey.shade700),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                // Tombol Aksi Bawah
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.06),
                        offset: const Offset(0, -3),
                        blurRadius: 10,
                      ),
                    ],
                  ),
                  child: SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      icon: const Icon(Icons.restaurant_menu),
                      label: Text('Lihat Rekomendasi Makanan (${ingredients.length} Bahan)'),
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                      ),
                      onPressed: _proceedToMatching,
                    ),
                  ),
                ),
              ],
            ),
    );
  }
}
