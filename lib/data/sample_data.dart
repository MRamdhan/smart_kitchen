import 'package:flutter/material.dart';
import '../models/recipe.dart';
import '../models/kitchen_tip.dart';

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

class SampleData {
  static const List<String> availableCategories = [
    'Semua',
    'Sarapan',
    'Makan Siang',
    'Makan Malam',
    'Sayur & Sup',
    'Camilan Sehat',
  ];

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
      detectedIngredients: ['Ayam', 'Wortel', 'Kentang', 'Bawang Putih', 'Daun Bawang'],
    ),
    const PhotoScenario(
      id: 'scen_4',
      title: 'Bahan Terbatas: Hanya Tempe & Bawang',
      subtitle: 'Uji kondisi resep cocok sebagian / saran tambah bahan',
      icon: Icons.kitchen,
      color: Colors.deepOrange,
      detectedIngredients: ['Tempe', 'Bawang Merah', 'Kecap Manis'],
    ),
    const PhotoScenario(
      id: 'scen_5',
      title: 'Foto Buram / Tidak Ada Bahan',
      subtitle: 'Uji kondisi "Tidak ada bahan yang dikenali" & input manual',
      icon: Icons.no_photography_outlined,
      color: Colors.redAccent,
      detectedIngredients: [],
      simulateNoDetection: true,
    ),
  ];

  static List<Recipe> getInitialRecipes() {
    return [
      Recipe(
        id: 'rec_1',
        title: 'Omelet Telur Tomat Sayur',
        description: 'Menu sarapan praktis tinggi protein dengan rasa segar dari tomat dan keharuman bawang.',
        category: 'Sarapan',
        cookingTimeMinutes: 15,
        calories: 220,
        difficulty: 'Mudah',
        imageUrl: 'assets/omelet.png',
        categoryIcon: Icons.wb_sunny_outlined,
        requiredIngredients: ['Telur', 'Tomat', 'Bawang Merah', 'Cabai', 'Daun Bawang'],
        steps: [
          RecipeStep(
            stepNumber: 1,
            title: 'Kocok Telur',
            instruction: 'Pecahkan 2 butir telur ke dalam mangkuk, kocok lepas bersama sedikit garam dan merica.',
          ),
          RecipeStep(
            stepNumber: 2,
            title: 'Potong Bahan Pelengkap',
            instruction: 'Iris tipis tomat segar, bawang merah, cabai, dan daun bawang.',
          ),
          RecipeStep(
            stepNumber: 3,
            title: 'Tumis Bumbu & Campur Telur',
            instruction: 'Panaskan sedikit minyak, tumis bawang dan cabai hingga harum, lalu tuangkan kocokan telur dan potongan tomat.',
          ),
          RecipeStep(
            stepNumber: 4,
            title: 'Masak Hingga Matang',
            instruction: 'Gunakan api sedang, balik perlahan hingga kedua sisi berwarna keemasan. Angkat dan sajikan selagi hangat.',
          ),
        ],
        isFavorite: true,
      ),
      Recipe(
        id: 'rec_2',
        title: 'Tumis Kangkung Bawang Putih & Tahu',
        description: 'Sayuran renyah khas Nusantara dengan aroma gurih bawang putih dan tahu goreng lembut.',
        category: 'Sayur & Sup',
        cookingTimeMinutes: 12,
        calories: 180,
        difficulty: 'Mudah',
        imageUrl: 'assets/kangkung.png',
        categoryIcon: Icons.eco_outlined,
        requiredIngredients: ['Kangkung', 'Tahu', 'Bawang Putih', 'Cabai', 'Bawang Merah'],
        steps: [
          RecipeStep(
            stepNumber: 1,
            title: 'Goreng Tahu',
            instruction: 'Potong tahu berbentuk dadu kecil, goreng setengah matang lalu tiriskan.',
          ),
          RecipeStep(
            stepNumber: 2,
            title: 'Tumis Bumbu Iris',
            instruction: 'Panaskan 2 sdm minyak, tumis irisan bawang putih, bawang merah, dan cabai sampai wangi.',
          ),
          RecipeStep(
            stepNumber: 3,
            title: 'Masukkan Kangkung',
            instruction: 'Masukkan kangkung yang sudah dicuci bersih dengan api besar, aduk cepat selama 2 menit.',
          ),
          RecipeStep(
            stepNumber: 4,
            title: 'Bumbui & Sajikan',
            instruction: 'Masukkan tahu goreng, beri sedikit garam, saus tiram/kecap, aduk rata lalu matikan api agar kangkung tetap renyah.',
          ),
        ],
      ),
      Recipe(
        id: 'rec_3',
        title: 'Sayur Sop Bening Ayam & Sayuran',
        description: 'Sup kuah bening hangat yang kaya nutrisi dengan kaldu ayam, wortel manis, dan kentang empuk.',
        category: 'Sayur & Sup',
        cookingTimeMinutes: 30,
        calories: 250,
        difficulty: 'Sedang',
        imageUrl: 'assets/sop.png',
        categoryIcon: Icons.soup_kitchen_outlined,
        requiredIngredients: ['Ayam', 'Wortel', 'Kentang', 'Bawang Putih', 'Daun Bawang', 'Bawang Merah'],
        steps: [
          RecipeStep(
            stepNumber: 1,
            title: 'Rebus Kaldu Ayam',
            instruction: 'Rebus potongan ayam hingga mengeluarkan buih kaldu yang bersih dan daging empuk.',
          ),
          RecipeStep(
            stepNumber: 2,
            title: 'Tumis Bumbu Halus',
            instruction: 'Haluskan bawang putih dan merica, tumis hingga harum lalu masukkan ke dalam air rebusan kaldu.',
          ),
          RecipeStep(
            stepNumber: 3,
            title: 'Masukkan Sayuran Keras',
            instruction: 'Masukkan potongan kentang dan wortel terlebih dahulu, masak hingga mulai melunak.',
          ),
          RecipeStep(
            stepNumber: 4,
            title: 'Penyelesaian & Taburan',
            instruction: 'Bumbui dengan garam dan kaldu jamur. Terakhir masukkan daun bawang dan seledri, sajikan dengan taburan bawang goreng.',
          ),
        ],
      ),
      Recipe(
        id: 'rec_4',
        title: 'Orek Tempe Manis Gurih',
        description: 'Lauk favorit keluarga dengan balutan bumbu kecap manis karamel dan sensasi pedas gurih.',
        category: 'Makan Siang',
        cookingTimeMinutes: 20,
        calories: 210,
        difficulty: 'Mudah',
        imageUrl: 'assets/orek.png',
        categoryIcon: Icons.lunch_dining_outlined,
        requiredIngredients: ['Tempe', 'Bawang Merah', 'Bawang Putih', 'Cabai', 'Kecap Manis'],
        steps: [
          RecipeStep(
            stepNumber: 1,
            title: 'Goreng Tempe',
            instruction: 'Potong tempe ukuran korek api, goreng hingga kering atau setengah basah sesuai selera.',
          ),
          RecipeStep(
            stepNumber: 2,
            title: 'Tumis Bumbu Rajang',
            instruction: 'Tumis bawang merah, bawang putih, lengkuas, dan cabai hingga layu dan harum.',
          ),
          RecipeStep(
            stepNumber: 3,
            title: 'Bumbui Karamel',
            instruction: 'Kecilkan api, tambahkan kecap manis, sedikit gula merah, garam, dan 3 sdm air hingga mengental.',
          ),
          RecipeStep(
            stepNumber: 4,
            title: 'Aduk Tempe',
            instruction: 'Masukkan tempe goreng, aduk cepat hingga semua permukaan terbalut rata. Angkat.',
          ),
        ],
      ),
      Recipe(
        id: 'rec_5',
        title: 'Nasi Goreng Spesial Telur & Ayam',
        description: 'Menu klasik andalan keluarga dengan aroma wok hei, potongan ayam, dan telur orak-arik.',
        category: 'Makan Malam',
        cookingTimeMinutes: 15,
        calories: 380,
        difficulty: 'Mudah',
        imageUrl: 'assets/nasgor.png',
        categoryIcon: Icons.dinner_dining_outlined,
        requiredIngredients: ['Nasi', 'Telur', 'Ayam', 'Bawang Putih', 'Bawang Merah', 'Kecap Manis', 'Cabai'],
        steps: [
          RecipeStep(
            stepNumber: 1,
            title: 'Orak-Arik Telur',
            instruction: 'Panaskan minyak, orak-arik telur hingga matang berbutir, sisihkan di pinggir wajan.',
          ),
          RecipeStep(
            stepNumber: 2,
            title: 'Tumis Bumbu & Ayam',
            instruction: 'Tumis bawang putih dan merah halus, masukkan suwiran ayam matang hingga harum.',
          ),
          RecipeStep(
            stepNumber: 3,
            title: 'Masukkan Nasi',
            instruction: 'Gunakan nasi dingin, masukkan ke wajan dengan api besar, tekan perlahan agar butirannya terpisah.',
          ),
          RecipeStep(
            stepNumber: 4,
            title: 'Bumbui & Aduk Rata',
            instruction: 'Tuang kecap manis, kecap asin, merica, dan garam. Aduk cepat hingga warna merata dan harum.',
          ),
        ],
      ),
      Recipe(
        id: 'rec_6',
        title: 'Telur Balado Pedas Manis',
        description: 'Telur rebus goreng yang diselimuti sambal balado merah merona dengan cita rasa pedas manis menggugah selera.',
        category: 'Makan Siang',
        cookingTimeMinutes: 20,
        calories: 260,
        difficulty: 'Mudah',
        imageUrl: 'assets/balado.png',
        categoryIcon: Icons.local_fire_department_outlined,
        requiredIngredients: ['Telur', 'Cabai', 'Tomat', 'Bawang Merah', 'Bawang Putih', 'Minyak Goreng'],
        steps: [
          RecipeStep(
            stepNumber: 1,
            title: 'Rebus & Goreng Telur',
            instruction: 'Rebus telur hingga matang, kupas kulitnya lalu goreng sebentar dalam minyak panas hingga berkulit tipis.',
          ),
          RecipeStep(
            stepNumber: 2,
            title: 'Haluskan Bumbu Balado',
            instruction: 'Ulek kasar cabai, tomat, bawang merah, dan bawang putih.',
          ),
          RecipeStep(
            stepNumber: 3,
            title: 'Tumis Sambal',
            instruction: 'Tumis bumbu halus dengan minyak hingga matang harum dan tidak langu, beri garam dan sedikit gula.',
          ),
          RecipeStep(
            stepNumber: 4,
            title: 'Campurkan Telur',
            instruction: 'Masukkan telur goreng ke dalam wajan sambal, aduk hingga rata dan bumbu meresap sempurna.',
          ),
        ],
      ),
      Recipe(
        id: 'rec_7',
        title: 'Ayam Goreng Lengkuas Gurih',
        description: 'Potongan ayam empuk dengan taburan serundeng lengkuas beraroma rempah tradisional yang gurih renyah.',
        category: 'Makan Malam',
        cookingTimeMinutes: 35,
        calories: 320,
        difficulty: 'Sedang',
        imageUrl: 'assets/ayam_lengkuas.png',
        categoryIcon: Icons.dinner_dining_outlined,
        requiredIngredients: ['Ayam', 'Bawang Putih', 'Bawang Merah', 'Jahe', 'Minyak Goreng', 'Garam'],
        steps: [
          RecipeStep(
            stepNumber: 1,
            title: 'Ungkep Ayam',
            instruction: 'Rebus ayam bersama bumbu halus bawang, jahe, lengkuas parut, dan garam dengan sedikit air hingga bumbu meresap dan air menyusut.',
          ),
          RecipeStep(
            stepNumber: 2,
            title: 'Tiriskan Daging & Bumbu',
            instruction: 'Pisahkan ayam ungkep dan remahan bumbu serundeng agar saat digoreng matang merata.',
          ),
          RecipeStep(
            stepNumber: 3,
            title: 'Goreng Ayam',
            instruction: 'Goreng ayam dalam minyak panas hingga kuning keemasan, lalu angkat dan tiriskan.',
          ),
          RecipeStep(
            stepNumber: 4,
            title: 'Goreng Serundeng',
            instruction: 'Goreng sisa bumbu parutan lengkuas hingga renyah garing keemasan, lalu taburkan di atas ayam goreng.',
          ),
        ],
      ),
      Recipe(
        id: 'rec_8',
        title: 'Capcay Goreng Sayuran Segar',
        description: 'Aneka sayuran renyah wortel dan buncis berpadu gurihnya sosis dalam kuah kental lezat.',
        category: 'Sayur & Sup',
        cookingTimeMinutes: 15,
        calories: 190,
        difficulty: 'Mudah',
        imageUrl: 'assets/capcay.png',
        categoryIcon: Icons.eco_outlined,
        requiredIngredients: ['Wortel', 'Buncis', 'Sosis', 'Bawang Putih', 'Bawang Merah', 'Daun Bawang'],
        steps: [
          RecipeStep(
            stepNumber: 1,
            title: 'Potong Sayur & Sosis',
            instruction: 'Potong serong wortel dan buncis, lalu iris bulat sosis dan daun bawang.',
          ),
          RecipeStep(
            stepNumber: 2,
            title: 'Tumis Bumbu & Sosis',
            instruction: 'Tumis cincangan bawang putih dan merah hingga wangi, lalu masukkan irisan sosis.',
          ),
          RecipeStep(
            stepNumber: 3,
            title: 'Masukkan Sayuran',
            instruction: 'Masukkan wortel dan buncis dengan sedikit air, masak sebentar dengan api sedang agar tetap renyah.',
          ),
          RecipeStep(
            stepNumber: 4,
            title: 'Pengentalan & Penyajian',
            instruction: 'Beri sedikit saus tiram, garam, dan larutan maizena. Aduk cepat hingga mengilap dan matang.',
          ),
        ],
      ),
      Recipe(
        id: 'rec_9',
        title: 'Perkedel Kentang Lembut Gurih',
        description: 'Olahan kentang goreng tumbuk berbumbu daun bawang dan bawang goreng dengan balutan telur renyah.',
        category: 'Camilan Sehat',
        cookingTimeMinutes: 25,
        calories: 170,
        difficulty: 'Mudah',
        imageUrl: 'assets/perkedel.png',
        categoryIcon: Icons.bakery_dining_outlined,
        requiredIngredients: ['Kentang', 'Telur', 'Bawang Merah', 'Bawang Putih', 'Daun Bawang', 'Merica'],
        steps: [
          RecipeStep(
            stepNumber: 1,
            title: 'Goreng & Haluskan Kentang',
            instruction: 'Kupas dan potong kentang, goreng hingga matang lalu tumbuk selagi hangat hingga halus.',
          ),
          RecipeStep(
            stepNumber: 2,
            title: 'Bumbui Adonan',
            instruction: 'Campurkan bawang goreng, irisan daun bawang, garam, dan merica ke dalam kentang halus.',
          ),
          RecipeStep(
            stepNumber: 3,
            title: 'Bentuk Bulatan',
            instruction: 'Bentuk adonan menjadi bulatan pipih padat agar tidak pecah saat digoreng.',
          ),
          RecipeStep(
            stepNumber: 4,
            title: 'Celup Telur & Goreng',
            instruction: 'Celupkan bulatan perkedel ke dalam kocokan telur, goreng dengan api sedang hingga kecokelatan.',
          ),
        ],
      ),
      Recipe(
        id: 'rec_10',
        title: 'Tahu Telur Bumbu Kecap Gurih',
        description: 'Paduan tahu dadu berbalut telur dadar krispi disiram kuah kecap bawang gurih manis.',
        category: 'Sarapan',
        cookingTimeMinutes: 12,
        calories: 230,
        difficulty: 'Mudah',
        imageUrl: 'assets/tahu_telur.png',
        categoryIcon: Icons.wb_sunny_outlined,
        requiredIngredients: ['Tahu', 'Telur', 'Bawang Putih', 'Cabai', 'Kecap Manis', 'Minyak Goreng'],
        steps: [
          RecipeStep(
            stepNumber: 1,
            title: 'Campur Tahu & Telur',
            instruction: 'Potong tahu ukuran dadu kecil, campurkan ke dalam kocokan telur bersama sedikit garam.',
          ),
          RecipeStep(
            stepNumber: 2,
            title: 'Goreng Dadar Tahu',
            instruction: 'Goreng dalam wajan dengan minyak panas hingga telur mengembang krispi dan tahu matang.',
          ),
          RecipeStep(
            stepNumber: 3,
            title: 'Racik Saus Kecap',
            instruction: 'Ulek kasar bawang putih dan cabai rawit, lalu tuangkan kecap manis dan sedikit air hangat.',
          ),
          RecipeStep(
            stepNumber: 4,
            title: 'Sajikan',
            instruction: 'Tata dadar tahu telur di piring, siram dengan saus kecap pedas gurih di atasnya.',
          ),
        ],
      ),
      Recipe(
        id: 'rec_11',
        title: 'Sambal Goreng Tempe Tahu Gurih',
        description: 'Menu rumahan praktis perpaduan tempe dan tahu goreng dengan balutan sambal manis pedas nikmat.',
        category: 'Makan Siang',
        cookingTimeMinutes: 18,
        calories: 210,
        difficulty: 'Mudah',
        imageUrl: 'assets/sambal_tempe_tahu.png',
        categoryIcon: Icons.lunch_dining_outlined,
        requiredIngredients: ['Tempe', 'Tahu', 'Cabai', 'Tomat', 'Bawang Merah', 'Bawang Putih', 'Kecap Manis'],
        steps: [
          RecipeStep(
            stepNumber: 1,
            title: 'Goreng Tempe & Tahu',
            instruction: 'Potong dadu tempe dan tahu, goreng setengah matang hingga permukaan agak kering.',
          ),
          RecipeStep(
            stepNumber: 2,
            title: 'Tumis Bumbu Iris',
            instruction: 'Tumis irisan bawang merah, bawang putih, cabai, dan potongan tomat sampai harum matang.',
          ),
          RecipeStep(
            stepNumber: 3,
            title: 'Bumbui & Aduk Rata',
            instruction: 'Masukkan kecap manis, garam, dan sedikit air, lalu masukkan tempe dan tahu goreng.',
          ),
          RecipeStep(
            stepNumber: 4,
            title: 'Matangkan',
            instruction: 'Aduk cepat hingga bumbu meresap dan kuah mengering. Siap disajikan.',
          ),
        ],
      ),
    ];
  }

  static List<KitchenTip> getSampleTips() {
    return const [
      KitchenTip(
        id: 'tip_1',
        title: 'Cara Simpan Sayuran Hijau Tetap Segar 1 Minggu',
        category: 'Penyimpanan Bahan',
        icon: Icons.kitchen_outlined,
        summary: 'Jangan langsung cuci sayuran sebelum masuk kulkas, bungkus dengan tisu kering dalam wadah kedap.',
        content: '''
Sayuran hijau seperti bayam, kangkung, dan sawi sangat sensitif terhadap kelembapan berlebih.

Langkah penyimpanan terbaik:
1. Pisahkan daun yang sudah mulai layu atau kuning.
2. Jangan cuci sayuran jika belum akan dimasak (air sisa cuci mempercepat pembusukan bakteri).
3. Lapisi dasar wadah kedap udara dengan 2 lembar tisu dapur (paper towel).
4. Tata sayur dengan longgar, jangan ditekan terlalu padat.
5. Tutup rapat dan letakkan di laci sayur (*crisper drawer*) kulkas bagian bawah.

Tisu akan menyerap embun alami dan menjaga daun tetap garing hingga 7-10 hari!
''',
      ),
      KitchenTip(
        id: 'tip_2',
        title: 'Trik Menghilangkan Bau Amis pada Daging & Ayam',
        category: 'Persiapan Masak',
        icon: Icons.cleaning_services_outlined,
        summary: 'Manfaatkan bahan alami seperti air jeruk nipis, jahe parut, atau lumuran tepung terigu.',
        content: '''
Daging ayam dan seafood seringkali meninggalkan aroma amis yang mengurangi kenikmatan masakan.

Tips alami yang efektif:
- Jeruk Nipis & Garam: Lumuri potongan ayam dengan perasan 1 buah jeruk nipis dan 1 sdt garam, diamkan 15 menit lalu bilas bersih.
- Parutan Jahe: Jahe mengandung enzim alami pemecah protein yang menetralisir aroma amis seketika.
- Tepung Terigu: Saat membersihkan ati ampela atau cumi, balur dengan sedikit tepung terigu kering lalu remas lembut sebelum dibilas. Tepung akan mengangkat lapisan lendir amis secara tuntas.
''',
      ),
      KitchenTip(
        id: 'tip_3',
        title: 'Minyak Goreng Tidak Cepat Hitam Saat Menggoreng',
        category: 'Trik Menggoreng',
        icon: Icons.local_fire_department_outlined,
        summary: 'Kontrol suhu api dan selalu bersihkan remahan tepung garing yang mengendap di dasar wajan.',
        content: '''
Minyak goreng yang cepat menghitam sering disebabkan oleh remahan sisa gorengan yang terbakar berulang-ulang di dasar wajan.

Cara menjaga kejernihan minyak:
1. Saring remahan setiap kali mengangkat satu sesi gorengan menggunakan saringan halus.
2. Jangan panaskan minyak sampai berasap (smoke point terlampaui membuat minyak cepat rusak dan karsinogenik).
3. Masukkan 1 ruas jari jahe geprek ke dalam minyak hangat untuk membantu menyerap residu aroma gosong.
4. Gunakan minyak maksimal 2-3 kali untuk gorengan non-ikan.
''',
      ),
      KitchenTip(
        id: 'tip_4',
        title: 'Teknik Potong Cepat & Aman untuk Pemula',
        category: 'Teknik Memasak',
        icon: Icons.handyman_outlined,
        summary: 'Posisikan jari tangan membentuk cakar kucing (claw grip) agar pisau tidak mengenai ujung jari.',
        content: '''
Kecepatan memotong bahan masakan akan meningkat drastis saat Anda menguasai teknik memegang yang benar:

1. Pegang pisau di titik tumpu (*pinch grip*): Jepit pangkal mata pisau dengan ibu jari dan telunjuk, sementara 3 jari lainnya memegang gagang.
2. Tangan pemegang bahan (*claw grip*): Tekuk buku-buku jari tangan kiri membentuk cakar kucing. Tempelkan sisi pisau pada ruas jari tengah, bukan ujung kuku.
3. Potong dengan gerakan mengayun dari ujung depan pisau ke belakang, bukan menghantam tegak lurus.
4. Pastikan talenan tidak bergeser dengan meletakkan kain basah tipis di bawah talenan kayu/plastik.
''',
      ),
    ];
  }
}
