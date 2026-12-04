import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_kitchen/app.dart';
import 'package:smart_kitchen/ui/checklist/checklist_screen.dart';

void main() {
  testWidgets(
      'SmartKitchenApp menampilkan 4 tab NavigationBar, fitur Foto Bahan, dan checklist memperbarui badge',
      (WidgetTester tester) async {
    await tester.pumpWidget(const SmartKitchenApp());
    await tester.pumpAndSettle(const Duration(seconds: 1));

    final navBar = find.byType(NavigationBar);
    expect(navBar, findsOneWidget);
    expect(
      find.descendant(of: navBar, matching: find.text('Beranda')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: navBar, matching: find.text('Resep')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: navBar, matching: find.text('Checklist')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: navBar, matching: find.text('Tips Dapur')),
      findsOneWidget,
    );

    // Fitur scan bahan AI tetap tersedia di Beranda dan FAB
    expect(find.text('Foto Bahan Makanan'), findsOneWidget);
    expect(find.text('Foto Bahan'), findsOneWidget);

    // Beranda menggabungkan data utama (Menu Pilihan Hari Ini) dan data aksi
    expect(find.text('Menu Pilihan Hari Ini'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Checklist Dapur Belum Selesai'),
      200,
    );
    expect(find.text('Checklist Dapur Belum Selesai'), findsOneWidget);

    // Pindah ke tab Resep dan pastikan SegmentedButton tampil
    await tester.tap(find.descendant(of: navBar, matching: find.text('Resep')));
    await tester.pumpAndSettle();
    expect(find.byType(SegmentedButton<String>), findsOneWidget);

    // Pindah ke tab Checklist dan centang satu item
    await tester.tap(
      find.descendant(of: navBar, matching: find.text('Checklist')),
    );
    await tester.pumpAndSettle();
    expect(find.text('Perlu Disiapkan (5)'), findsOneWidget);

    await tester.tap(
      find
          .descendant(
            of: find.byType(ChecklistScreen),
            matching: find.byType(CheckboxListTile),
          )
          .first,
    );
    await tester.pumpAndSettle();

    expect(find.text('Perlu Disiapkan (4)'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Selesai (2)'),
      200,
      scrollable: find
          .descendant(
            of: find.byType(ChecklistScreen),
            matching: find.byType(Scrollable),
          )
          .last,
    );
    expect(find.text('Selesai (2)'), findsOneWidget);

    // Cek sub-tab Favorit di dalam halaman Checklist
    await tester.tap(find.text('Favorit'));
    await tester.pumpAndSettle();
    expect(find.text('Belum ada resep favorit'), findsOneWidget);

    // Pindah ke tab Tips Dapur (fitur buatan sendiri)
    await tester.tap(
      find.descendant(of: navBar, matching: find.text('Tips Dapur')),
    );
    await tester.pumpAndSettle();
    expect(find.text('Cari tips dapur...'), findsOneWidget);
  });
}
