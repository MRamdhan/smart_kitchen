class SmartKitchenService {
  Future<List<Map<String, dynamic>>> fetchRecipes() async {
    await Future.delayed(const Duration(milliseconds: 300));
    return const [
      {
        'id': 'rec_1',
        'title': 'Omelet Telur Tomat Sayur',
        'description':
            'Sarapan cepat tinggi protein dengan potongan tomat segar dan daun bawang.',
        'category': 'Sarapan',
        'cookingTimeMinutes': 10,
        'calories': 240,
        'difficulty': 'Mudah',
        'isTodayRecommended': true,
        'requiredIngredients': [
          'Telur',
          'Tomat',
          'Bawang Merah',
          'Daun Bawang',
          'Garam',
        ],
        'steps': [
          {
            'stepNumber': 1,
            'title': 'Kocok Telur & Bumbu',
            'instruction':
                'Pecahkan 2 butir telur ke mangkuk, tambahkan garam lalu kocok lepas.',
          },
          {
            'stepNumber': 2,
            'title': 'Campur Sayuran',
            'instruction':
                'Masukkan irisan tomat, bawang merah, dan daun bawang ke kocokan telur.',
          },
          {
            'stepNumber': 3,
            'title': 'Masak Hingga Matang',
            'instruction':
                'Tuang ke teflon panas dengan sedikit minyak, masak hingga kedua sisi keemasan.',
          },
        ],
      },
      {
        'id': 'rec_2',
        'title': 'Nasi Goreng Kampung Sederhana',
        'description':
            'Menu sarapan atau makan malam praktis dengan aroma bawang putih dan kecap manis.',
        'category': 'Sarapan',
        'cookingTimeMinutes': 15,
        'calories': 420,
        'difficulty': 'Mudah',
        'isTodayRecommended': false,
        'requiredIngredients': [
          'Nasi',
          'Telur',
          'Bawang Merah',
          'Bawang Putih',
          'Kecap Manis',
        ],
        'steps': [
          {
            'stepNumber': 1,
            'title': 'Tumis Bumbu Halus',
            'instruction':
                'Tumis bawang merah dan bawang putih hingga harum.',
          },
          {
            'stepNumber': 2,
            'title': 'Orak-Arik Telur',
            'instruction': 'Masukkan telur lalu orak-arik sampai setengah matang.',
          },
          {
            'stepNumber': 3,
            'title': 'Aduk Nasi & Kecap',
            'instruction':
                'Masukkan nasi putih dan kecap manis, aduk rata dengan api besar.',
          },
        ],
      },
      {
        'id': 'rec_3',
        'title': 'Tumis Kangkung Terasi Bawang',
        'description':
            'Tumisan sayur hijau segar untuk makan siang yang gurih dan renyah.',
        'category': 'Makan Siang',
        'cookingTimeMinutes': 12,
        'calories': 160,
        'difficulty': 'Mudah',
        'isTodayRecommended': true,
        'requiredIngredients': [
          'Kangkung',
          'Bawang Putih',
          'Bawang Merah',
          'Cabai',
          'Garam',
        ],
        'steps': [
          {
            'stepNumber': 1,
            'title': 'Siangi Kangkung',
            'instruction': 'Petik daun dan batang muda kangkung, cuci bersih.',
          },
          {
            'stepNumber': 2,
            'title': 'Tumis Bumbu',
            'instruction': 'Tumis irisan bawang putih, bawang merah, dan cabai.',
          },
          {
            'stepNumber': 3,
            'title': 'Masak Cepat',
            'instruction':
                'Masukkan kangkung dengan api besar agar warna tetap hijau segar.',
          },
        ],
      },
      {
        'id': 'rec_4',
        'title': 'Sop Ayam Wortel Kentang',
        'description':
            'Sup hangat bergizi lengkap dengan potongan ayam, wortel, dan kentang empuk.',
        'category': 'Makan Siang',
        'cookingTimeMinutes': 30,
        'calories': 350,
        'difficulty': 'Sedang',
        'isTodayRecommended': true,
        'requiredIngredients': [
          'Ayam',
          'Wortel',
          'Kentang',
          'Bawang Putih',
          'Daun Bawang',
        ],
        'steps': [
          {
            'stepNumber': 1,
            'title': 'Rebus Kaldu Ayam',
            'instruction': 'Rebus potongan ayam hingga mendidih dan keluar kaldunya.',
          },
          {
            'stepNumber': 2,
            'title': 'Masukkan Sayuran',
            'instruction': 'Tambahkan wortel dan kentang potong dadu.',
          },
          {
            'stepNumber': 3,
            'title': 'Bumbui & Sajikan',
            'instruction': 'Masukkan bawang putih tumis, garam, merica, dan daun bawang.',
          },
        ],
      },
      {
        'id': 'rec_5',
        'title': 'Tahu Tempe Bacem Kecap',
        'description':
            'Lauk makan malam klasik manis gurih yang cocok disimpan di kulkas.',
        'category': 'Makan Malam',
        'cookingTimeMinutes': 25,
        'calories': 290,
        'difficulty': 'Sedang',
        'isTodayRecommended': false,
        'requiredIngredients': [
          'Tahu',
          'Tempe',
          'Bawang Putih',
          'Kecap Manis',
          'Gula',
        ],
        'steps': [
          {
            'stepNumber': 1,
            'title': 'Ungkep Bumbu',
            'instruction': 'Rebus tahu dan tempe bersama bumbu halus dan kecap manis.',
          },
          {
            'stepNumber': 2,
            'title': 'Goreng Sebentar',
            'instruction': 'Goreng sebentar hingga permukaan kecokelatan.',
          },
        ],
      },
      {
        'id': 'rec_6',
        'title': 'Capcay Sayur Kuah Sehat',
        'description':
            'Tumis aneka sayuran segar rendah kalori untuk makan malam ringan.',
        'category': 'Makan Malam',
        'cookingTimeMinutes': 18,
        'calories': 210,
        'difficulty': 'Mudah',
        'isTodayRecommended': false,
        'requiredIngredients': [
          'Brokoli',
          'Wortel',
          'Sawi',
          'Bawang Putih',
          'Garam',
        ],
        'steps': [
          {
            'stepNumber': 1,
            'title': 'Potong Sayuran',
            'instruction': 'Potong brokoli, wortel, dan sawi dengan ukuran seragam.',
          },
          {
            'stepNumber': 2,
            'title': 'Tumis & Beri Kuah',
            'instruction':
                'Tumis bawang putih, masukkan sayuran dan sedikit air hingga matang.',
          },
        ],
      },
    ];
  }

  Future<List<Map<String, dynamic>>> fetchKitchenTasks() async {
    await Future.delayed(const Duration(milliseconds: 300));
    return const [
      {
        'id': 'task_1',
        'title': 'Beli Telur Ayam & Tomat Segar',
        'category': 'Belanja',
        'isDone': false,
      },
      {
        'id': 'task_2',
        'title': 'Cuci & Potong Sayuran untuk Makan Siang',
        'category': 'Persiapan',
        'isDone': false,
      },
      {
        'id': 'task_3',
        'title': 'Haluskan Bawang Merah & Bawang Putih',
        'category': 'Bumbu',
        'isDone': false,
      },
      {
        'id': 'task_4',
        'title': 'Cek Stok Kecap Manis & Minyak Goreng',
        'category': 'Stok Dapur',
        'isDone': false,
      },
      {
        'id': 'task_5',
        'title': 'Marinasi Ayam untuk Sop Makan Siang',
        'category': 'Persiapan',
        'isDone': true,
      },
      {
        'id': 'task_6',
        'title': 'Bersihkan Rak Sayur Kulkas',
        'category': 'Kebersihan',
        'isDone': false,
      },
    ];
  }

  Future<List<Map<String, dynamic>>> fetchKitchenTips() async {
    await Future.delayed(const Duration(milliseconds: 300));
    return const [
      {
        'id': 'tip_1',
        'title': 'Cara Menyimpan Sayuran Hijau Agar Tetap Segar',
        'category': 'Penyimpanan',
        'summary':
            'Bungkus sayuran dengan tisu dapur kering sebelum dimasukkan ke wadah tertutup.',
        'content':
            'Kelembapan berlebih membuat daun cepat busuk. Lapisi wadah penyimpanan dengan tisu dapur untuk menyerap uap air agar kangkung, bayam, dan sawi tahan hingga 5-7 hari di kulkas.',
        'readTime': '2 menit',
      },
      {
        'id': 'tip_2',
        'title': 'Trik Menggoreng Tanpa Cipratan Minyak',
        'category': 'Teknik Masak',
        'summary':
            'Pastikan bahan kering dan taburkan sedikit garam ke minyak sebelum menggoreng.',
        'content':
            'Air adalah penyebab utama minyak meletup. Tiriskan bahan dengan baik, lalu taburkan sejumput garam atau tepung tipis ke wajan sebelum memasukkan tahu, tempe, atau ikan.',
        'readTime': '2 menit',
      },
      {
        'id': 'tip_3',
        'title': 'Menjaga Warna Sayur Tetap Hijau Cerah',
        'category': 'Teknik Masak',
        'summary':
            'Gunakan api besar dalam waktu singkat atau rendam air es setelah direbus.',
        'content':
            'Memasak brokoli atau kangkung terlalu lama merusak klorofil. Masak sebentar dengan api besar, atau celupkan ke air es segera setelah diangkat dari rebusan.',
        'readTime': '3 menit',
      },
      {
        'id': 'tip_4',
        'title': 'Menghemat Waktu dengan Meal Prep Bumbu Dasar',
        'category': 'Efisiensi',
        'summary':
            'Siapkan stok bumbu dasar putih dan merah untuk seminggu sekaligus.',
        'content':
            'Haluskan bawang merah, bawang putih, dan kemiri lalu tumis hingga matang dan tanak. Simpan di toples kaca dalam kulkas untuk mempercepat proses masak harian.',
        'readTime': '3 menit',
      },
      {
        'id': 'tip_5',
        'title': 'Mengatasi Masakan yang Terlalu Asin',
        'category': 'Penyelamat Rasa',
        'summary':
            'Tambahkan potongan kentang mentah atau sedikit perasan jeruk nipis.',
        'content':
            'Jika sup terlalu asin, masukkan beberapa potong kentang kupas selama 10 menit agar menyerap kelebihan garam, lalu angkat kembali sebelum disajikan.',
        'readTime': '2 menit',
      },
      {
        'id': 'tip_6',
        'title': 'Cara Memilih Telur yang Masih Segar',
        'category': 'Bahan Makanan',
        'summary':
            'Uji dengan segelas air: telur segar akan tenggelam mendatar di dasar.',
        'content':
            'Telur segar memiliki kantong udara kecil sehingga tenggelam mendatar. Jika telur mengapung ke permukaan air, sebaiknya tidak digunakan lagi.',
        'readTime': '1 menit',
      },
    ];
  }
}
