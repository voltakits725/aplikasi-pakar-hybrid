class UserMockData {
  static const Map<String, String> currentUser = {
    'nama': 'Budi Santoso',
    'panggilan': 'Budi',
    'email': 'budi.santoso@email.com',
    'tanggalLahir': '14 Mei 1999',
    'jenisKelamin': 'Laki-laki',
    'jabatan': 'Staff Operasional',
    'divisi': 'Operasional',
    'inisial': 'BS',
  };

  static const List<String> phqQuestions = [
    'Kurang bersemangat atau kehilangan minat menjalani aktivitas sehari-hari',
    'Merasa murung, sedih, atau cepat lelah secara emosional',
    'Sulit tidur nyenyak atau justru merasa lelah sepanjang hari',
    'Merasa lelah atau kurang bertenaga saat beraktivitas',
    'Kurang nafsu makan atau justru makan berlebihan',
    'Merasa kurang percaya diri atau menganggap diri gagal dalam pekerjaan',
    'Sulit berkonsentrasi saat mengerjakan tugas atau membaca dokumen',
    'Bergerak atau berbicara lebih lambat, atau justru merasa sangat gelisah',
    'Merasa tertekan secara emosional akibat beban kerja yang menumpuk',
    'Merasa kesulitan mengendalikan emosi atau mudah tersinggung di tempat kerja',
  ];

  static const List<Map<String, dynamic>> pssQuestions = [
    {
      'teks': 'Merasa kesal karena sesuatu terjadi di luar dugaanmu',
      'isReverse': false,
    },
    {
      'teks': 'Merasa gugup, gelisah, atau tertekan oleh keadaan',
      'isReverse': false,
    },
    {
      'teks': 'Merasa tidak mampu mengendalikan hal-hal penting dalam hidupmu',
      'isReverse': false,
    },
    {
      'teks': 'Merasa yakin mampu menangani masalah pribadimu dengan baik',
      'isReverse': true,
    },
    {
      'teks': 'Merasa bahwa segala sesuatunya berjalan sesuai keinginanmu',
      'isReverse': true,
    },
    {
      'teks': 'Merasa tidak dapat mengatasi semua tugas yang harus dilakukan',
      'isReverse': false,
    },
    {
      'teks': 'Mampu mengendalikan hal-hal yang mengganggu dalam hidupmu',
      'isReverse': true,
    },
    {
      'teks': 'Merasa bahwa kamu mampu mengendalikan situasi di sekitarmu',
      'isReverse': true,
    },
    {
      'teks': 'Merasa marah karena hal-hal yang terjadi di luar kendalimu',
      'isReverse': false,
    },
    {
      'teks': 'Merasa kesulitan menumpuk begitu tinggi hingga sulit diatasi',
      'isReverse': false,
    },
  ];

  static const List<Map<String, dynamic>> cfSymptoms = [
    {
      'kode': 'G1',
      'kategori': 'Beban & Tenggat Waktu',
      'cfPakar': 1.0,
      'teks': 'Tugas atau tanggung jawab terasa berlebihan',
    },
    {
      'kode': 'G2',
      'kategori': 'Beban & Tenggat Waktu',
      'cfPakar': 1.0,
      'teks': 'Terus-menerus dikejar waktu atau deadline yang ketat',
    },
    {
      'kode': 'G3',
      'kategori': 'Komunikasi & Arahan',
      'cfPakar': 0.8,
      'teks': 'Arahan atau ekspektasi tugas terasa kurang jelas',
    },
    {
      'kode': 'G4',
      'kategori': 'Komunikasi & Arahan',
      'cfPakar': 0.8,
      'teks': 'Umpan balik terhadap hasil kerja tidak sesuai harapan',
    },
    {
      'kode': 'G5',
      'kategori': 'Lingkungan & Jadwal',
      'cfPakar': 0.8,
      'teks': 'Tugas yang dilakukan tidak terjadwal dengan baik',
    },
    {
      'kode': 'G6',
      'kategori': 'Lingkungan & Jadwal',
      'cfPakar': 0.8,
      'teks': 'Lingkungan kerja terasa bising atau banyak gangguan',
    },
  ];

  static const List<Map<String, dynamic>> phqOptions = [
    {'label': 'Tidak Pernah', 'val': 0},
    {'label': 'Beberapa Hari', 'val': 1},
    {'label': 'Lebih dari Separuh Waktu', 'val': 2},
    {'label': 'Hampir Setiap Hari', 'val': 3},
  ];

  static const List<Map<String, dynamic>> pssOptions = [
    {'label': 'Tidak Pernah', 'val': 0},
    {'label': 'Hampir Tidak Pernah', 'val': 1},
    {'label': 'Kadang-kadang', 'val': 2},
    {'label': 'Cukup Sering', 'val': 3},
    {'label': 'Sangat Sering', 'val': 4},
  ];

  static const List<Map<String, dynamic>> cfOptions = [
    {'label': 'Tidak Pernah', 'val': 0.0},
    {'label': 'Jarang', 'val': 0.2},
    {'label': 'Kadang-kadang', 'val': 0.4},
    {'label': 'Cukup Sering', 'val': 0.6},
    {'label': 'Sering', 'val': 0.8},
    {'label': 'Sangat Sering', 'val': 1.0},
  ];

  static const List<Map<String, dynamic>> history = [
    {
      'tanggal': '15 Des 2026',
      'waktu': '21:00',
      'skorSugeno': 75.11,
      'skorBulat': 75,
      'kategori': 'Berat',
      'cfTotal': 96.46,
      'cfBulat': 96,
      'pemicu': 'Beban & Tenggat Waktu',
      'durasiTidur': 5.5,
      'jamKerja': 10.0,
      'detailCf': {
        'Beban & Tenggat Waktu': 92.0,
        'Komunikasi & Arahan': 42.88,
        'Lingkungan & Jadwal': 32.0,
      },
    },
    {
      'tanggal': '08 Des 2026',
      'waktu': '19:45',
      'skorSugeno': 62.40,
      'skorBulat': 62,
      'kategori': 'Sedang',
      'cfTotal': 84.10,
      'cfBulat': 84,
      'pemicu': 'Komunikasi & Arahan',
      'durasiTidur': 6.0,
      'jamKerja': 9.0,
      'detailCf': {
        'Beban & Tenggat Waktu': 52.0,
        'Komunikasi & Arahan': 74.0,
        'Lingkungan & Jadwal': 36.0,
      },
    },
    {
      'tanggal': '01 Des 2026',
      'waktu': '20:10',
      'skorSugeno': 42.50,
      'skorBulat': 42,
      'kategori': 'Ringan',
      'cfTotal': 64.00,
      'cfBulat': 64,
      'pemicu': 'Lingkungan & Jadwal',
      'durasiTidur': 6.5,
      'jamKerja': 8.0,
      'detailCf': {
        'Beban & Tenggat Waktu': 40.0,
        'Komunikasi & Arahan': 28.0,
        'Lingkungan & Jadwal': 58.4,
      },
    },
    {
      'tanggal': '18 Nov 2026',
      'waktu': '18:30',
      'skorSugeno': 18.20,
      'skorBulat': 18,
      'kategori': 'Normal',
      'cfTotal': 20.00,
      'cfBulat': 20,
      'pemicu': 'Lingkungan & Jadwal',
      'durasiTidur': 7.5,
      'jamKerja': 7.5,
      'detailCf': {
        'Beban & Tenggat Waktu': 10.0,
        'Komunikasi & Arahan': 8.0,
        'Lingkungan & Jadwal': 16.0,
      },
    },
  ];

  static const List<Map<String, dynamic>> notifications = [
    {
      'group': 'Hari Ini',
      'judul': 'Waktunya Cek Rutin Mingguan',
      'pesan':
          'Hai Budi, yuk luangkan 2 menit untuk mengecek kondisi pikiranmu minggu ini.',
      'waktu': 'Baru saja',
      'tipe': 'reminder',
      'unread': true,
    },
    {
      'group': 'Hari Ini',
      'judul': 'Tips Tenang untuk Hari Ini',
      'pesan':
          'Coba teknik napas 4-7-8 selama 1 menit untuk meredakan rasa penat.',
      'waktu': '2 jam lalu',
      'tipe': 'tips',
      'unread': true,
    },
    {
      'group': 'Sebelumnya',
      'judul': 'Hasil Cek Berhasil Tersimpan',
      'pesan':
          'Catatan cek kondisimu tanggal 15 Des 2026 sudah masuk ke menu Riwayat.',
      'waktu': '15 Des 2026',
      'tipe': 'history',
      'unread': false,
    },
    {
      'group': 'Sebelumnya',
      'judul': 'Kata Sandi Berhasil Diperbarui',
      'pesan': 'Keamanan akun MindSync milikmu telah diperbarui.',
      'waktu': '10 Des 2026',
      'tipe': 'security',
      'unread': false,
    },
  ];

  static const List<Map<String, String>> tipsArticles = [
    {
      'kategori': 'Kelola Pikiran',
      'judul': 'Cara Mengurai Pikiran Saat Tugas Menumpuk',
      'durasi': '3 menit baca',
      'isi':
          'Mulailah dengan menuliskan seluruh tugas ke dalam daftar, lalu pilih maksimal 3 prioritas utama hari ini. Fokus menyelesaikan satu tugas dalam blok waktu 25 menit diikuti jeda singkat 5 menit.',
    },
    {
      'kategori': 'Tidur Nyenyak',
      'judul': 'Kebiasaan Malam Agar Istirahat Lebih Berkualitas',
      'durasi': '4 menit baca',
      'isi':
          'Hindari layar ponsel 30 menit sebelum tidur, redupkan pencahayaan kamar, dan pertahankan jam tidur yang konsisten agar tubuh mencapai durasi ideal 7–8 jam per malam.',
    },
    {
      'kategori': 'Pernapasan',
      'judul': 'Teknik 5-4-3-2-1 untuk Redakan Rasa Cemas',
      'durasi': '2 menit baca',
      'isi':
          'Amati 5 benda yang terlihat, 4 hal yang bisa disentuh, 3 suara di sekitarmu, 2 aroma yang tercium, dan 1 hal yang kamu syukuri saat ini untuk mengembalikan fokus pikiran.',
    },
  ];

  static const List<Map<String, String>> counselors = [
    {
      'nama': 'Nadia Larasati, M.Psi.',
      'spesialis': 'Psikolog Klinis • Stres & Burnout',
      'status': 'Tersedia Hari Ini',
      'inisial': 'NL',
      'availableToday': 'true',
    },
    {
      'nama': 'Raka Pratama, M.Psi.',
      'spesialis': 'Konselor Kesehatan Mental Kerja',
      'status': 'Tersedia Besok',
      'inisial': 'RP',
      'availableToday': 'false',
    },
  ];

  static const List<Map<String, String>> faqs = [
    {
      'tanya': 'Bagaimana cara kerja cek kondisi di MindSync?',
      'jawab':
          'Kamu cukup menjawab pertanyaan singkat seputar waktu istirahat, suasana hati, tekanan sehari-hari, dan hal yang memicu pikiranmu. MindSync menganalisis hasilnya secara paralel dengan Fuzzy Sugeno dan Certainty Factor.',
    },
    {
      'tanya': 'Apakah hasil cek ini menggantikan diagnosis dokter?',
      'jawab':
          'Tidak. MindSync adalah alat bantu deteksi dini untuk membantu mengenali kondisi stres dan pemicunya, bukan pengganti konsultasi psikolog atau dokter profesional.',
    },
    {
      'tanya': 'Seberapa sering sebaiknya saya melakukan cek?',
      'jawab':
          'Disarankan melakukan cek kondisi rutin setiap 1 hingga 2 minggu sekali, atau kapan pun kamu merasa beban kerja mulai meningkat.',
    },
    {
      'tanya': 'Apa yang perlu dilakukan jika hasil saya Stres Berat?',
      'jawab':
          'Ambil jeda istirahat sejenak, evaluasi prioritas tugas bersama atasan atau HRD, dan manfaatkan layanan konseling melalui menu Ruang Bantuan.',
    },
  ];
}
