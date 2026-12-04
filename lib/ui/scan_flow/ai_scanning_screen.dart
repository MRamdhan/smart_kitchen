import 'package:flutter/material.dart';
import '../../data/repositories/scan_repository.dart';
import '../core/app_theme.dart';
import 'detected_ingredients_screen.dart';

class AiScanningScreen extends StatefulWidget {
  final ScanRepository appState;

  const AiScanningScreen({super.key, required this.appState});

  @override
  State<AiScanningScreen> createState() => _AiScanningScreenState();
}

class _AiScanningScreenState extends State<AiScanningScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _animController;
  late Animation<double> _laserAnimation;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1600),
    )..repeat(reverse: true);

    _laserAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animController, curve: Curves.easeInOut),
    );

    widget.appState.addListener(_onStateChanged);
  }

  void _onStateChanged() {
    if (!widget.appState.isScanning && mounted) {
      // Pindah otomatis ke layar daftar bahan terdeteksi
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => DetectedIngredientsScreen(appState: widget.appState),
        ),
      );
    }
  }

  @override
  void dispose() {
    widget.appState.removeListener(_onStateChanged);
    _animController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final imageBytes = widget.appState.capturedImageBytes;
    final scenario = widget.appState.currentScenario;
    final isRealPhoto = imageBytes != null;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text(isRealPhoto ? 'Memindai Foto Kamera' : 'Pemindaian Bahan'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            widget.appState.clearIngredients();
            Navigator.pop(context);
          },
        ),
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 20),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Scanner Visual Display
              if (isRealPhoto)
                // Frame Foto Riil dari Kamera dengan Efek Garis Laser Pemindai
                Stack(
                  alignment: Alignment.center,
                  children: [
                    Container(
                      width: 260,
                      height: 260,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: [
                          BoxShadow(
                            color: AppTheme.primaryGreen.withValues(alpha: 0.25),
                            blurRadius: 20,
                            spreadRadius: 2,
                          ),
                        ],
                        border: Border.all(color: AppTheme.primaryGreen, width: 3),
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(17),
                        child: Image.memory(
                          imageBytes,
                          fit: BoxFit.cover,
                          width: double.infinity,
                          height: double.infinity,
                        ),
                      ),
                    ),

                    // Garis Laser Animasi
                    AnimatedBuilder(
                      animation: _laserAnimation,
                      builder: (context, child) {
                        return Positioned(
                          top: 15 + (_laserAnimation.value * 230),
                          child: Container(
                            width: 250,
                            height: 3,
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                colors: [
                                  Colors.transparent,
                                  AppTheme.primaryGreen,
                                  Colors.greenAccent,
                                  AppTheme.primaryGreen,
                                  Colors.transparent,
                                ],
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.greenAccent.withValues(alpha: 0.8),
                                  blurRadius: 10,
                                  spreadRadius: 2,
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),

                    // Sudut Bidik Pemindai
                    Positioned(
                      top: 6,
                      left: 6,
                      child: Container(
                        width: 24,
                        height: 24,
                        decoration: const BoxDecoration(
                          border: Border(
                            top: BorderSide(color: Colors.white, width: 3),
                            left: BorderSide(color: Colors.white, width: 3),
                          ),
                        ),
                      ),
                    ),
                    Positioned(
                      top: 6,
                      right: 6,
                      child: Container(
                        width: 24,
                        height: 24,
                        decoration: const BoxDecoration(
                          border: Border(
                            top: BorderSide(color: Colors.white, width: 3),
                            right: BorderSide(color: Colors.white, width: 3),
                          ),
                        ),
                      ),
                    ),
                    Positioned(
                      bottom: 6,
                      left: 6,
                      child: Container(
                        width: 24,
                        height: 24,
                        decoration: const BoxDecoration(
                          border: Border(
                            bottom: BorderSide(color: Colors.white, width: 3),
                            left: BorderSide(color: Colors.white, width: 3),
                          ),
                        ),
                      ),
                    ),
                    Positioned(
                      bottom: 6,
                      right: 6,
                      child: Container(
                        width: 24,
                        height: 24,
                        decoration: const BoxDecoration(
                          border: Border(
                            bottom: BorderSide(color: Colors.white, width: 3),
                            right: BorderSide(color: Colors.white, width: 3),
                          ),
                        ),
                      ),
                    ),
                  ],
                )
              else
                // Tampilan Radar untuk Skenario Simulasi
                Stack(
                  alignment: Alignment.center,
                  children: [
                    AnimatedBuilder(
                      animation: _laserAnimation,
                      builder: (context, child) {
                        return Container(
                          width: 170 + (_laserAnimation.value * 30),
                          height: 170 + (_laserAnimation.value * 30),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: AppTheme.primaryGreen.withValues(alpha: 0.1 - (_laserAnimation.value * 0.08)),
                            border: Border.all(
                              color: AppTheme.primaryGreen.withValues(alpha: 0.3),
                              width: 2,
                            ),
                          ),
                        );
                      },
                    ),
                    Container(
                      width: 140,
                      height: 140,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: AppTheme.primaryLight,
                        boxShadow: [
                          BoxShadow(
                            color: AppTheme.primaryGreen.withValues(alpha: 0.2),
                            blurRadius: 20,
                            spreadRadius: 4,
                          ),
                        ],
                      ),
                      child: Icon(
                        scenario?.icon ?? Icons.auto_awesome,
                        size: 64,
                        color: scenario?.color ?? AppTheme.primaryGreen,
                      ),
                    ),
                  ],
                ),

              const SizedBox(height: 32),

              Text(
                isRealPhoto
                    ? 'AI Sedang Menganalisis Foto HP...'
                    : 'AI Sedang Menganalisis Skenario...',
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.textMain,
                ),
                textAlign: TextAlign.center,
              ),

              const SizedBox(height: 10),

              Text(
                widget.appState.scanningStatus,
                style: const TextStyle(
                  fontSize: 14,
                  color: AppTheme.textMuted,
                  fontWeight: FontWeight.w500,
                ),
                textAlign: TextAlign.center,
              ),

              const SizedBox(height: 28),

              const SizedBox(
                width: 180,
                child: LinearProgressIndicator(
                  color: AppTheme.primaryGreen,
                  backgroundColor: Color(0xFFE2E8F0),
                  borderRadius: BorderRadius.all(Radius.circular(8)),
                  minHeight: 6,
                ),
              ),

              const SizedBox(height: 16),

              Text(
                isRealPhoto
                    ? 'Mendeteksi warna, tekstur, dan bentuk bahan pangan...'
                    : (scenario != null ? 'Memindai skenario: "${scenario.title}"' : 'Harap tunggu...'),
                style: const TextStyle(fontSize: 12, color: Colors.grey),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
