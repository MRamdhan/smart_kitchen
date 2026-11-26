# Dapur Pintar `smart_kitchen`

Aplikasi Flutter bertema **Smart Kitchen** (asisten dapur pintar) yang membantu pengguna mengubah bahan makanan yang ada di kulkas menjadi rekomendasi resep, lengkap dengan panduan langkah memasak.

## 1. Nama Aplikasi & Tema

| | |
|---|---|
| **Nama aplikasi** | Dapur Pintar (`smart_kitchen`) |
| **Tema** | Smart Kitchen / Asisten Dapur Berbasis AI |
| **Warna utama** | Emerald green `#059669` + amber `#F59E0B`, Material 3 |

**Alasan memilih tema ini:** Memasak sehari-hari sering terhambat karena bingung mengolah bahan yang sudah ada di kulkas, sehingga banyak bahan terbuang. Tema *smart kitchen* memungkinkan aplikasi memberi solusi langsung lewat kamera: cukup foto isi kulkas, lalu AI mengenali bahan dan menyusun resep yang relevan. Selain itu, tema ini terasa dekat dengan kehidupan mahasiswa sehari-hari sehingga alur aplikasinya mudah dipahami dan didemonstrasikan.

## 2. Pemetaan Model Data

| Jenis data | Model / kelas | Lokasi | Peran dalam aplikasi |
|---|---|---|---|
| **Data utama** | `Recipe`, `RecipeStep`, `Ingredient`, `KitchenTip` | `lib/models/recipe.dart`, `lib/models/kitchen_tip.dart` | Model inti yang merepresentasikan objek nyata aplikasi: resep (judul, kategori, bahan, langkah, status masak, favorit) dan artikel tips dapur. Data awalnya dimuat dari `SampleData` (`lib/data/sample_data.dart`). |
| **Data aksi** | `AppState extends ChangeNotifier` | `lib/providers/app_state.dart` | Menampung seluruh aksi pengguna dan menjadi satu-satunya sumber perubahan state: `setNavIndex`, `addIngredient`, `removeIngredient`, `processRealImage`, `generateAiRecommendations`, `toggleFavorite`, `startCookingRecipe`, `toggleStepCompleted`, `completeActiveCooking`. |
| | `IngredientDetectionResult`, `AiRecipeResult` | `lib/services/ai_ingredient_service.dart`, `lib/services/ai_recipe_service.dart` | Model hasil eksekusi aksi pemanggilan API Gemini (daftar bahan terdeteksi / daftar resep AI), dipakai `AppState` untuk memperbarui tampilan. |
| **Data informasi** | Getter turunan & fungsi hitung pada `AppState` dan `Recipe` | `lib/providers/app_state.dart`, `lib/models/recipe.dart` | Data olahan yang siap ditampilkan ke UI: `filteredCatalogRecipes`, `matchedRecipeRecommendations` (beserta skor %), `favoriteRecipes`, `alternativeRecipes`, `hasMatchingRecipes`, `matchPercentage()`, `getMissingIngredients()`, serta status `CookingStatus`. |

Singkatnya: **data utama** = objek resep & tips, **data aksi** = `AppState` + hasil service AI, **data informasi** = data turunan yang dihitung dari keduanya untuk kebutuhan tampilan.

## 3. Fitur Buatan Sendiri

1. **Deteksi bahan dari foto (Gemini Vision)** — foto dari kamera/galeri dianalisis AI untuk mengenali bahan makanan, lengkap dengan input bahan manual jika hasil kurang lengkap.
2. **Mode demo skenario offline** — 5 skenario foto (kulkas pagi, sayuran pasar, dapur siap masak, bahan terbatas, foto buram) agar alur scan tetap bisa didemokan tanpa kamera/API key.
3. **Rekomendasi resep AI dari bahan** — Gemini menyusun resep baru berformat JSON (judul, bahan, langkah, kalori, tingkat kesulitan), lalu hasilnya dideduplikasi terhadap katalog lokal.
4. **Algoritma pencocokan bahan yang toleran** — "Bayam" tetap cocok dengan "Bayam Segar", tetapi "Bayam" tidak dianggap sama dengan "Ayam". Menghasilkan **skor kecocokan (%)** dan daftar **bahan yang masih kurang**.
5. **Checklist aktivitas memasak** — resep yang sedang dimasak muncul di tab Favorit; setiap langkah bisa dicentang (dengan coret otomatis) dan diakhiri tombol *Tandai Selesai Memasak*.
6. **Katalog resep dengan pencarian & filter kategori** — pencarian berdasarkan judul/bahan dan filter kategori (Sarapan, Makan Siang, Makan Malam, Sayur & Sup, Camilan Sehat).
7. **Favorit tersimpan** — resep dari katalog maupun hasil AI dapat disimpan, dengan badge jumlah favorit pada navigasi bawah.
8. **Tips dapur** — artikel tips dengan filter kategori dan detail berupa bottom sheet.
9. **Pengelolaan API key yang aman** — key tidak ditulis di source code; diisi lewat `--dart-define=GEMINI_API_KEY=...` atau melalui dialog *Konfigurasi Gemini AI* di aplikasi.

## 4. Screenshot Setiap Tab

### Tab 1 — Beranda
Menampilkan sapaan, banner utama *Foto Bahan Makanan*, pintasan modul, rekomendasi resep hari ini, dan tips cepat.

![Beranda](screenshots/01_beranda.png)

### Tab 2 — Resep
Katalog resep dengan kolom pencarian dan filter kategori.

![Resep](screenshots/02_resep.png)

### Tab 3 — Favorit
Daftar resep yang disimpan pengguna beserta jumlahnya.

![Favorit](screenshots/03_favorit.png)

### Tab 4 — Tips Dapur
Kumpulan tips & trik dapur dengan filter kategori dan ringkasan artikel.

![Tips Dapur](screenshots/04_tips_dapur.png)

## 5. Screenshot Beranda Sebelum & Sesudah Item Dicentang

Beranda Dapur Pintar tidak memiliki daftar centang, sehingga item yang bisa dicentang ada pada **Checklist Langkah Memasak** di tab **Favorit → Aktivitas Memasak**. Contoh di bawah menggunakan resep *Omelet Telur Tomat Sayur*; **Langkah 1: Kocok Telur** awalnya belum dicentang, lalu dicentang.

| Sebelum item dicentang | Sesudah item dicentang |
|---|---|
| ![Checklist sebelum](screenshots/05_checklist_sebelum.png) | ![Checklist sesudah](screenshots/06_checklist_sesudah.png) |

Perubahan yang terlihat: kotak centang terisi, judul langkah menjadi abu-abu dan tercoret, serta deskripsi langkah ikut memudar — menandakan progres memasak tersimpan di `AppState.toggleStepCompleted()`.

## 6. Hasil `flutter test`

```text
$ flutter test

00:00 +0: loading test/widget_test.dart
00:00 +0: AppState and recipe matching algorithm test
00:00 +1: Egg ingredient recommendation matching test
00:00 +2: All tests passed!
```

Dua pengujian pada `test/widget_test.dart` memverifikasi:
1. Data resep awal termuat dan algoritma pencocokan bahan menghasilkan resep dengan skor kecocokan > 50% untuk bahan *Telur, Tomat, Bawang Merah*.
2. Semua resep berbahan *Telur* memiliki skor kecocokan > 0.

## Cara Menjalankan

```bash
flutter pub get

# dengan API key Gemini (disarankan)
flutter run --dart-define=GEMINI_API_KEY=API_KEY_ANDA

# atau tanpa key: fitur scan tetap bisa dicoba lewat mode demo skenario
flutter run
```

API key juga dapat diisi langsung dari aplikasi melalui ikon ⚙️ **Atur Gemini API Key** pada dialog *Foto Bahan*.

> Screenshot di atas dihasilkan ulang secara otomatis dengan:
> `flutter test tool/generate_screenshots.dart --update-goldens`
