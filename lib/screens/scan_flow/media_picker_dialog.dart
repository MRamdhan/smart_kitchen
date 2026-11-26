import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../../providers/app_state.dart';
import '../../data/sample_data.dart';
import '../../theme/app_theme.dart';
import 'ai_scanning_screen.dart';

class MediaPickerDialog extends StatelessWidget {
  final AppState appState;

  const MediaPickerDialog({super.key, required this.appState});

  static Future<void> show(BuildContext context, AppState appState) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => MediaPickerDialog(appState: appState),
    );
  }

  Future<void> _pickImage(BuildContext context, ImageSource source) async {
    try {
      final picker = ImagePicker();
      final XFile? image = await picker.pickImage(
        source: source,
        maxWidth: 800,
        maxHeight: 800,
        imageQuality: 70,
      );

      if (!context.mounted) return;

      if (image == null) {
        _onCancel(context);
        return;
      }

      Navigator.pop(context); // Tutup dialog
      // Buka layar pemindaian
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => AiScanningScreen(appState: appState),
        ),
      );
      // Proses foto nyata dari kamera / galeri
      appState.processRealImage(image);
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Tidak dapat mengakses kamera/galeri: $e'),
            backgroundColor: Colors.redAccent,
          ),
        );
      }
    }
  }

  void _onSelectScenario(BuildContext context, PhotoScenario scenario) {
    Navigator.pop(context); // Tutup dialog
    appState.selectPhotoScenario(scenario);
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => AiScanningScreen(appState: appState),
      ),
    );
  }

  void _onCancel(BuildContext context) {
    Navigator.pop(context); // Tutup dialog
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Pengambilan foto dibatalkan. Kembali ke Beranda.'),
        duration: Duration(seconds: 2),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _showApiKeyDialog(BuildContext context) {
    final controller = TextEditingController(text: appState.geminiApiKey);
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: const Row(
          children: [
            Icon(Icons.auto_awesome, color: AppTheme.primaryGreen),
            SizedBox(width: 8),
            Text('Konfigurasi Gemini AI', style: TextStyle(fontSize: 16)),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Masukkan API Key Google Gemini (opsional). Jika diisi, kamera akan mengenali bahan makanan secara real-time via AI Vision.',
              style: TextStyle(fontSize: 12, color: AppTheme.textMuted),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: controller,
              decoration: InputDecoration(
                hintText: 'Contoh: AIzaSy...',
                labelText: 'Gemini API Key',
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                suffixIcon: IconButton(
                  icon: const Icon(Icons.clear, size: 18),
                  onPressed: () => controller.clear(),
                ),
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Catatan: Jika dikosongkan, aplikasi akan tetap berfungsi normal menggunakan mode deteksi cerdas offline.',
              style: TextStyle(fontSize: 11, fontStyle: FontStyle.italic, color: Colors.grey),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () {
              appState.setGeminiApiKey(controller.text);
              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(controller.text.trim().isNotEmpty
                      ? 'Gemini API Key berhasil disimpan!'
                      : 'Menggunakan mode deteksi cerdas offline.'),
                  duration: const Duration(seconds: 2),
                ),
              );
            },
            child: const Text('Simpan'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final hasGeminiKey = appState.geminiApiKey.isNotEmpty;

    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Drag handle
          Center(
            child: Container(
              width: 40,
              height: 4,
              margin: const EdgeInsets.only(bottom: 16),
              decoration: BoxDecoration(
                color: Colors.grey.shade300,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Ambil Foto Bahan Makanan',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.textMain,
                ),
              ),
              Row(
                children: [
                  IconButton(
                    icon: Icon(
                      hasGeminiKey ? Icons.key : Icons.key_outlined,
                      color: hasGeminiKey ? AppTheme.primaryGreen : Colors.grey,
                      size: 20,
                    ),
                    tooltip: 'Atur Gemini API Key',
                    onPressed: () => _showApiKeyDialog(context),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => _onCancel(context),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 6),
          const Text(
            'Ambil foto bahan makanan langsung dari kamera ponsel atau pilih dari galeri untuk mendapatkan rekomendasi menu otomatis.',
            style: TextStyle(color: AppTheme.textMuted, fontSize: 13),
          ),

          // Status Badge AI Mode
          Container(
            margin: const EdgeInsets.symmetric(vertical: 12),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: hasGeminiKey
                  ? AppTheme.primaryLight.withValues(alpha: 0.6)
                  : const Color(0xFFF1F5F9),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: hasGeminiKey
                    ? AppTheme.primaryGreen.withValues(alpha: 0.3)
                    : Colors.grey.shade300,
              ),
            ),
            child: Row(
              children: [
                Icon(
                  hasGeminiKey ? Icons.auto_awesome : Icons.memory,
                  size: 16,
                  color: hasGeminiKey ? AppTheme.primaryDark : Colors.grey.shade700,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    hasGeminiKey
                        ? 'Mode: Google Gemini Multimodal Vision AI aktif'
                        : 'Mode: Pengenal Cerdas Bawaan (Ketuk ikon kunci untuk Gemini AI)',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: hasGeminiKey ? AppTheme.primaryDark : Colors.grey.shade700,
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Tombol Kamera & Galeri Cepat (FITUR NYATA DARI HP)
          Row(
            children: [
              Expanded(
                child: InkWell(
                  onTap: () => _pickImage(context, ImageSource.camera),
                  borderRadius: BorderRadius.circular(16),
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 18),
                    decoration: BoxDecoration(
                      color: AppTheme.primaryLight,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: AppTheme.primaryGreen.withValues(alpha: 0.3)),
                    ),
                    child: const Column(
                      children: [
                        Icon(Icons.camera_alt, color: AppTheme.primaryGreen, size: 32),
                        SizedBox(height: 8),
                        Text(
                          'Buka Kamera HP',
                          style: TextStyle(
                            color: AppTheme.primaryDark,
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                          ),
                        ),
                        SizedBox(height: 4),
                        Text(
                          'Ambil foto langsung',
                          style: TextStyle(color: AppTheme.textMuted, fontSize: 11),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: InkWell(
                  onTap: () => _pickImage(context, ImageSource.gallery),
                  borderRadius: BorderRadius.circular(16),
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 18),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFEF3C7),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: AppTheme.warmOrange.withValues(alpha: 0.3)),
                    ),
                    child: const Column(
                      children: [
                        Icon(Icons.photo_library, color: AppTheme.warmOrange, size: 32),
                        SizedBox(height: 8),
                        Text(
                          'Buka Galeri HP',
                          style: TextStyle(
                            color: Color(0xFF92400E),
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                          ),
                        ),
                        SizedBox(height: 4),
                        Text(
                          'Pilih dari album foto',
                          style: TextStyle(color: Color(0xFFB45309), fontSize: 11),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 16),
          const Divider(),
          const SizedBox(height: 8),

          // Pilihan Simulasi Preset (Tetap disediakan untuk pengujian tanpa kamera)
          ExpansionTile(
            tilePadding: EdgeInsets.zero,
            leading: const Icon(Icons.science_outlined, color: Colors.blueGrey, size: 20),
            title: const Text(
              'Opsi Tambahan: Uji Skenario Simulasi',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: Colors.blueGrey,
              ),
            ),
            subtitle: const Text(
              'Untuk menguji berbagai kondisi aplikasi tanpa memotret',
              style: TextStyle(fontSize: 11, color: Colors.grey),
            ),
            children: [
              ConstrainedBox(
                constraints: const BoxConstraints(maxHeight: 220),
                child: ListView.separated(
                  shrinkWrap: true,
                  itemCount: SampleData.sampleScenarios.length,
                  separatorBuilder: (context, index) => const SizedBox(height: 6),
                  itemBuilder: (context, index) {
                    final scenario = SampleData.sampleScenarios[index];
                    return ListTile(
                      dense: true,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                        side: BorderSide(color: Colors.grey.shade200),
                      ),
                      tileColor: const Color(0xFFF8FAFC),
                      leading: CircleAvatar(
                        radius: 16,
                        backgroundColor: scenario.color.withValues(alpha: 0.15),
                        child: Icon(scenario.icon, color: scenario.color, size: 18),
                      ),
                      title: Text(
                        scenario.title,
                        style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 12),
                      ),
                      subtitle: Text(
                        scenario.subtitle,
                        style: TextStyle(fontSize: 10, color: Colors.grey.shade600),
                      ),
                      trailing: const Icon(Icons.arrow_forward_ios, size: 12, color: Colors.grey),
                      onTap: () => _onSelectScenario(context, scenario),
                    );
                  },
                ),
              ),
            ],
          ),

          const SizedBox(height: 12),
          // Tombol Batal
          SizedBox(
            width: double.infinity,
            child: OutlinedButton(
              onPressed: () => _onCancel(context),
              style: OutlinedButton.styleFrom(
                foregroundColor: Colors.grey.shade700,
                side: BorderSide(color: Colors.grey.shade300),
              ),
              child: const Text('Batal (Kembali ke Beranda)'),
            ),
          ),
          const SizedBox(height: 8),
        ],
      ),
    );
  }
}
