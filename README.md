# Dapur Pintar (`smart_kitchen`)

Aplikasi Flutter berarsitektur berlapis (**View, ViewModel, Repository, Service**) bertema **Smart Kitchen** untuk membantu pengguna mengelola menu masakan harian, daftar persiapan dapur, dan tips memasak.

## 1. Nama Aplikasi & Tema

| | |
|---|---|
| **Nama aplikasi** | Dapur Pintar (`smart_kitchen`) |
| **Tema** | Smart Kitchen / Asisten Dapur Harian |

**Alasan memilih tema ini:** Aktivitas memasak sehari-hari sering terhambat karena bingung menentukan menu dan lupa menyiapkan bahan atau bumbu yang dibutuhkan. Tema *smart kitchen* membantu pengguna memantau menu pilihan per waktu makan, mencentang persiapan dapur, serta membaca tips memasak praktis dalam satu aplikasi.

## 2. Pemetaan Model Data

| Jenis data | Model | Lokasi | Keterangan |
|---|---|---|---|
| **Data utama** | `Recipe`, `RecipeStep` | `lib/domain/models/recipe.dart` | Data resep masakan berdasarkan kategori waktu makan (`Sarapan`, `Makan Siang`, `Makan Malam`), seluruh field `final` dan dilengkapi `fromJson()`. |
| **Data aksi** | `KitchenTask` | `lib/domain/models/kitchen_task.dart` | Daftar persiapan/belanja dapur yang dapat dicentang sebagai selesai, seluruh field `final`, dilengkapi `fromJson()` dan `copyWith()`. |
| **Data informasi** | `KitchenTip` | `lib/domain/models/kitchen_tip.dart` | Kumpulan artikel tips dapur untuk fitur buatan sendiri, seluruh field `final` dan dilengkapi `fromJson()`. |

## 3. Penjelasan Singkat Fitur Buatan Sendiri

**Tips Dapur (`lib/ui/kitchen_tips/`)** adalah fitur buatan sendiri (tab ke-4) yang menampilkan daftar informasi dan trik dapur dari `KitchenTipRepository`. Pengguna dapat mencari tips melalui kolom pencarian, memfilter berdasarkan kategori (`Penyimpanan`, `Teknik Masak`, `Efisiensi`, `Penyelamat Rasa`, `Bahan Makanan`), dan membuka detail artikel melalui modal bottom sheet.

Selain itu, aplikasi juga memiliki **fitur nilai tambah Scan Bahan AI (`Foto Bahan`)** pada `lib/ui/scan_flow/` yang memungkinkan pengguna memfoto isi kulkas (atau memilih skenario demo), mendeteksi bahan makanan dengan Google Gemini Vision (`AiIngredientService`), mencocokkan bahan dengan katalog resep, serta menghasilkan rekomendasi resep baru (`AiRecipeService`).

## 4. Arsitektur & Struktur Folder

- **Service (`lib/data/services/`)**:
  - `SmartKitchenService` (`smart_kitchen_service.dart`): Mengembalikan minimal 6 data contoh untuk masing-masing jenis data menggunakan `Future.delayed()`.
  - `AiIngredientService` & `AiRecipeService`: Layanan deteksi bahan dari foto dan rekomendasi resep berbasis Gemini AI.
- **Repository (`lib/data/repositories/`)**: `RecipeRepository` (`ChangeNotifier`), `KitchenTaskRepository` (`ChangeNotifier`), `KitchenTipRepository`, dan `ScanRepository` (`ChangeNotifier`).
- **Dependency Injection (`lib/config/dependencies.dart`)**: Mendaftarkan Service dan Repository menggunakan `MultiProvider` dan diambil dengan `context.read()`.
- **ViewModel & View (`lib/ui/`)**: Setiap halaman memiliki `ViewModel` (`ChangeNotifier`) dengan `isLoading`, `error`, dan `load()`, serta ditampilkan di View menggunakan `ListenableBuilder`.

## 5. Screenshot Setiap Tab

- Tab 1 — Beranda: 
<p align="center"> <img src="screenshots/01_beranda.png" width="50%"> </p>
- Tab 2 — Resep:
<p align="center"> <img src="screenshots/02_resep.png" width="50%"> </p>
- Tab 3 — Checklist:
<p align="center"> <img src="screenshots/03_checklist.png" width="50%"> </p>
- Tab 4 — Tips Dapur:
<p align="center"> <img src="screenshots/04_tips_dapur.png" width="50%"> </p>

## 6. Screenshot Beranda Sebelum & Sesudah Item Dicentang

- Sebelum item dicentang:
<p align="center"> <img src="screenshots/05_checklist_sebelum.png" width="50%"> </p>
- Sesudah item dicentang:
<p align="center"> <img src="screenshots/06_checklist_sesudah.png" width="50%"> </p>

## 7. Hasil `flutter test`

```text
$ flutter test
00:00 +0: loading E:/Dani/Tugas/SEMESTER 5/Pemrograman Perangkat Mobile/Project/smart_kitchen/test/kitchen_tips_view_model_test.dart
00:00 +0: E:/Dani/Tugas/SEMESTER 5/Pemrograman Perangkat Mobile/Project/smart_kitchen/test/kitchen_tips_view_model_test.dart: KitchenTipsViewModel load() mengambil data tips dan mengelola isLoading serta error
00:00 +2: E:/Dani/Tugas/SEMESTER 5/Pemrograman Perangkat Mobile/Project/smart_kitchen/test/widget_test.dart: SmartKitchenApp menampilkan 4 tab NavigationBar, fitur Foto Bahan, dan checklist memperbarui badge
00:06 +3: All tests passed!
```

## Cara Menjalankan

```bash
flutter pub get

# dengan API key Gemini untuk fitur Scan Bahan AI
flutter run --dart-define=GEMINI_API_KEY=API_KEY_ANDA

# atau tanpa API key (fitur scan tetap bisa dicoba lewat mode demo skenario)
flutter run
```
