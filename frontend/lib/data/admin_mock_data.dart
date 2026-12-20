class AdminMockData {
  static const Map<String, String> adminProfile = {
    'nama': 'Admin MindSync',
    'alias': 'Admin Utama',
    'email': 'admin@mindsync.id',
    'telepon': '0812-3456-7890',
    'jabatan': 'Pengelola Sistem',
    'inisial': 'AD',
  };

  static const Map<String, dynamic> kpiSummary = {
    'periode': 'Des 2026',
    'totalPengguna': 142,
    'totalPengecekan': 328,
    'stresBerat': 12,
    'belumDitangani': 4,
    'pemicuTerbanyak': 'Beban & Tenggat',
    'pemicuPersen': '54% laporan',
    'trenPersen': '+8.4%',
    'sebaran': {
      'Normal': 45,
      'Stres Ringan': 28,
      'Stres Sedang': 18,
      'Stres Berat': 9,
    },
  };

  static const List<Map<String, dynamic>> users = [
    {
      'nama': 'Budi Santoso',
      'email': 'budi.santoso@email.com',
      'role': 'Pengguna',
      'inisial': 'BS',
      'terakhir': 'Stres Berat',
      'kategori': 'Berat',
      'aktif': true,
    },
    {
      'nama': 'Siti Rahma',
      'email': 'siti.rahma@email.com',
      'role': 'Pengguna',
      'inisial': 'SR',
      'terakhir': 'Stres Sedang',
      'kategori': 'Sedang',
      'aktif': true,
    },
    {
      'nama': 'Andi Wijaya',
      'email': 'andi.wijaya@email.com',
      'role': 'Pengguna',
      'inisial': 'AW',
      'terakhir': 'Normal',
      'kategori': 'Normal',
      'aktif': true,
    },
    {
      'nama': 'Admin MindSync',
      'email': 'admin@mindsync.id',
      'role': 'Admin',
      'inisial': 'AM',
      'terakhir': 'Pengelola Sistem',
      'kategori': 'Admin',
      'aktif': true,
    },
  ];

  static const List<Map<String, dynamic>> reports = [
    {
      'nama': 'Budi Santoso',
      'email': 'budi.santoso@email.com',
      'inisial': 'BS',
      'tanggal': '15 Des 2026',
      'waktu': '21:00',
      'skor': 75,
      'skorSugeno': 75.11,
      'kesesuaian': 96,
      'kategori': 'Berat',
      'pemicu': 'Beban & Tenggat',
      'status': 'Belum Ditangani',
      'catatan': '',
      'detailCf': {
        'Beban & Tenggat Waktu': 92.0,
        'Komunikasi & Arahan': 43.0,
        'Lingkungan & Jadwal': 32.0,
      },
    },
    {
      'nama': 'Siti Rahma',
      'email': 'siti.rahma@email.com',
      'inisial': 'SR',
      'tanggal': '14 Des 2026',
      'waktu': '16:20',
      'skor': 62,
      'skorSugeno': 62.30,
      'kesesuaian': 84,
      'kategori': 'Sedang',
      'pemicu': 'Komunikasi & Arahan',
      'status': 'Pendampingan',
      'catatan': 'Sudah dijadwalkan sesi diskusi bersama HRD.',
      'detailCf': {
        'Beban & Tenggat Waktu': 54.0,
        'Komunikasi & Arahan': 74.0,
        'Lingkungan & Jadwal': 36.0,
      },
    },
    {
      'nama': 'Andi Wijaya',
      'email': 'andi.wijaya@email.com',
      'inisial': 'AW',
      'tanggal': '13 Des 2026',
      'waktu': '14:10',
      'skor': 42,
      'skorSugeno': 42.50,
      'kesesuaian': 64,
      'kategori': 'Ringan',
      'pemicu': 'Lingkungan & Jadwal',
      'status': 'Selesai',
      'catatan': 'Panduan manajemen jadwal telah diberikan.',
      'detailCf': {
        'Beban & Tenggat Waktu': 40.0,
        'Komunikasi & Arahan': 28.0,
        'Lingkungan & Jadwal': 58.0,
      },
    },
    {
      'nama': 'Rina Putri',
      'email': 'rina.putri@email.com',
      'inisial': 'RP',
      'tanggal': '12 Des 2026',
      'waktu': '11:05',
      'skor': 18,
      'skorSugeno': 18.20,
      'kesesuaian': 20,
      'kategori': 'Normal',
      'pemicu': 'Tidak ada pemicu dominan',
      'status': 'Selesai',
      'catatan': 'Kondisi stabil dan terkendali.',
      'detailCf': {
        'Beban & Tenggat Waktu': 12.0,
        'Komunikasi & Arahan': 10.0,
        'Lingkungan & Jadwal': 16.0,
      },
    },
  ];

  static const List<Map<String, dynamic>> notifications = [
    {
      'group': 'Hari Ini',
      'kategori': 'Stres Berat',
      'judul': 'Laporan Stres Berat Baru',
      'pesan':
          'Budi Santoso baru saja menyelesaikan cek dengan skor 75 / 100. Perlu tindak lanjut.',
      'waktu': '10 menit lalu',
      'unread': true,
      'isAlert': true,
    },
    {
      'group': 'Hari Ini',
      'kategori': 'Sistem',
      'judul': 'Pengguna Baru Terdaftar',
      'pesan': 'Rina Putri berhasil mendaftar ke aplikasi MindSync.',
      'waktu': '1 jam lalu',
      'unread': true,
      'isAlert': false,
    },
    {
      'group': 'Sebelumnya',
      'kategori': 'Stres Berat',
      'judul': 'Pengingat Tindak Lanjut',
      'pesan':
          'Ada 4 laporan stres berat yang masih berstatus Belum Ditangani.',
      'waktu': '15 Des 2026',
      'unread': false,
      'isAlert': false,
    },
    {
      'group': 'Sebelumnya',
      'kategori': 'Sistem',
      'judul': 'Laporan Ekspor Selesai',
      'pesan':
          'Rekap data laporan stres bulan Desember 2026 siap diunduh.',
      'waktu': '14 Des 2026',
      'unread': false,
      'isAlert': false,
    },
  ];

  static const List<Map<String, String>> loginActivities = [
    {
      'perangkat': 'Android • Aplikasi MindSync',
      'lokasi': 'Tangerang, Indonesia • 15 Des 2026, 20:15 WIB',
      'status': 'Berhasil',
      'tipe': 'mobile',
    },
    {
      'perangkat': 'Chrome • Windows 11',
      'lokasi': 'Tangerang, Indonesia • 14 Des 2026, 14:40 WIB',
      'status': 'Berhasil',
      'tipe': 'desktop',
    },
    {
      'perangkat': 'Perangkat Tidak Dikenal',
      'lokasi': 'Jakarta, Indonesia • 12 Des 2026, 23:10 WIB',
      'status': 'Gagal (Sandi Salah)',
      'tipe': 'unknown',
    },
  ];
}
