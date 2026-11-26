// Generator screenshot untuk dokumentasi README.
//
// Jalankan dari root proyek:
//   flutter test tool/generate_screenshots.dart --update-goldens
//
// Hasil gambar tersimpan di folder `screenshots/`.
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_kitchen/providers/app_state.dart';
import 'package:smart_kitchen/screens/main_navigation_screen.dart';
import 'package:smart_kitchen/theme/app_theme.dart';

const Size _phoneSize = Size(412, 915); // ukuran logis (seperti HP)

String get _materialFonts {
  final flutterRoot = Platform.environment['FLUTTER_ROOT'];
  if (flutterRoot == null || flutterRoot.isEmpty) {
    throw StateError('FLUTTER_ROOT tidak ditemukan. Jalankan lewat `flutter test`.');
  }
  return '$flutterRoot/bin/cache/artifacts/material_fonts';
}

Future<void> _loadFontFamily(String family, List<String> paths) async {
  final loader = FontLoader(family);
  for (final path in paths) {
    final file = File(path);
    if (!file.existsSync()) continue;
    final bytes = await file.readAsBytes();
    loader.addFont(Future.value(ByteData.view(bytes.buffer)));
  }
  await loader.load();
}

Widget _app(AppState state) {
  return MaterialApp(
    title: 'Dapur Pintar',
    debugShowCheckedModeBanner: false,
    theme: _screenshotTheme(),
    home: MainNavigationScreen(appState: state),
  );
}

/// Tema aplikasi dengan fontFamily eksplisit.
///
/// Di flutter_test, TextStyle tanpa fontFamily memakai font test "Ahem"
/// (kotak hitam). Beberapa style tema (judul AppBar, label tombol, label FAB)
/// dibuat tanpa fontFamily sehingga perlu dipatch hanya untuk screenshot.
ThemeData _screenshotTheme() {
  final base = AppTheme.lightTheme;

  TextStyle? emoji(TextStyle? style) =>
      style?.copyWith(fontFamilyFallback: const ['Segoe UI Emoji']);

  TextTheme withEmoji(TextTheme t) => TextTheme(
        displayLarge: emoji(t.displayLarge),
        displayMedium: emoji(t.displayMedium),
        displaySmall: emoji(t.displaySmall),
        headlineLarge: emoji(t.headlineLarge),
        headlineMedium: emoji(t.headlineMedium),
        headlineSmall: emoji(t.headlineSmall),
        titleLarge: emoji(t.titleLarge),
        titleMedium: emoji(t.titleMedium),
        titleSmall: emoji(t.titleSmall),
        bodyLarge: emoji(t.bodyLarge),
        bodyMedium: emoji(t.bodyMedium),
        bodySmall: emoji(t.bodySmall),
        labelLarge: emoji(t.labelLarge),
        labelMedium: emoji(t.labelMedium),
        labelSmall: emoji(t.labelSmall),
      );

  ButtonStyle? withFont(ButtonStyle? style) {
    if (style == null) return null;
    return style.copyWith(
      textStyle: WidgetStateProperty.resolveWith(
        (states) =>
            style.textStyle?.resolve(states)?.copyWith(fontFamily: 'Roboto'),
      ),
    );
  }

  return base.copyWith(
    textTheme: withEmoji(base.textTheme.apply(fontFamily: 'Roboto')),
    primaryTextTheme: withEmoji(base.primaryTextTheme.apply(fontFamily: 'Roboto')),
    appBarTheme: base.appBarTheme.copyWith(
      titleTextStyle:
          base.appBarTheme.titleTextStyle?.copyWith(fontFamily: 'Roboto'),
      toolbarTextStyle:
          base.appBarTheme.toolbarTextStyle?.copyWith(fontFamily: 'Roboto'),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: withFont(base.elevatedButtonTheme.style),
    ),
    chipTheme: base.chipTheme.copyWith(
      labelStyle: base.chipTheme.labelStyle?.copyWith(fontFamily: 'Roboto'),
      secondaryLabelStyle:
          base.chipTheme.secondaryLabelStyle?.copyWith(fontFamily: 'Roboto'),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: withFont(base.outlinedButtonTheme.style),
    ),
    floatingActionButtonTheme: base.floatingActionButtonTheme.copyWith(
      extendedTextStyle: const TextStyle(
        fontFamily: 'Roboto',
        fontSize: 15,
        fontWeight: FontWeight.bold,
      ),
    ),
  );
}

Future<void> _capture(
  WidgetTester tester,
  AppState state,
  String fileName,
) async {
  await tester.pumpWidget(const SizedBox.shrink());
  await tester.pumpWidget(_app(state));
  await tester.pump(const Duration(milliseconds: 400));
  await expectLater(
    find.byType(MaterialApp),
    matchesGoldenFile('../screenshots/$fileName'),
  );
}

void main() {
  setUpAll(() async {
    final fonts = _materialFonts;
    await _loadFontFamily('Roboto', [
      '$fonts/roboto-regular.ttf',
      '$fonts/roboto-medium.ttf',
      '$fonts/roboto-bold.ttf',
    ]);
    // Fallback emoji (Windows) supaya 👋 / ✨ tidak jadi kotak.
    await _loadFontFamily('Segoe UI Emoji', [r'C:\Windows\Fonts\seguiemj.ttf']);
    await _loadFontFamily('MaterialIcons', [
      '$fonts/materialicons-regular.otf',
    ]);
    // Di flutter_test, teks tanpa fontFamily memakai font default "Ahem"
    // (kotak hitam). Timpa dengan Roboto supaya screenshot wajar.
    await _loadFontFamily('Ahem', [
      '$fonts/roboto-regular.ttf',
      '$fonts/roboto-medium.ttf',
      '$fonts/roboto-bold.ttf',
    ]);
    debugDisableShadows = false;
  });

  testWidgets('generate README screenshots', (tester) async {
    tester.view.physicalSize = _phoneSize * 2;
    tester.view.devicePixelRatio = 2.0;
    addTearDown(tester.view.reset);

    // 1. Beranda
    await _capture(tester, AppState(), '01_beranda.png');

    // 2. Resep
    await _capture(
      tester,
      AppState()..setNavIndex(1),
      '02_resep.png',
    );

    // 3. Favorit (dengan beberapa resep tersimpan)
    final favorites = AppState();
    favorites.toggleFavorite(favorites.allRecipes[1].id);
    favorites.toggleFavorite(favorites.allRecipes[2].id);
    favorites.toggleFavorite(favorites.allRecipes[4].id);
    favorites.setNavIndex(2);
    await _capture(tester, favorites, '03_favorit.png');

    // 4. Tips Dapur
    await _capture(
      tester,
      AppState()..setNavIndex(3),
      '04_tips_dapur.png',
    );

    // 5-6. Checklist aktivitas memasak: sebelum & sesudah item dicentang
    final cooking = AppState();
    cooking.startCookingRecipe(cooking.allRecipes.first);
    cooking.setNavIndex(2);
    await _capture(tester, cooking, '05_checklist_sebelum.png');

    cooking.toggleStepCompleted(1);
    await _capture(tester, cooking, '06_checklist_sesudah.png');

    // Kembalikan variabel debug agar invariant flutter_test terpenuhi.
    debugDisableShadows = true;
  });
}
