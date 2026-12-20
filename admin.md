Tahap 1 — Bersihkan folder admin/ lama & rapikan Fondasi (Models + Auth Admin)
Pastikan semua model ORM, auth, dan require_admin punya 0 error Pyright dan admin bisa login di /docs.

Tahap 2 — Monitoring Riwayat Skrining Karyawan
GET /api/v1/admin/riwayat, GET /api/v1/admin/riwayat/{id}, DELETE /api/v1/admin/riwayat/{id}.

Tahap 3 — Dashboard HRD & Kelola Karyawan/User
GET /api/v1/admin/dashboard, GET /api/v1/admin/karyawan, CRUD /api/v1/admin/users.

Tahap 4 — Basis Pengetahuan Fuzzy
CRUD /variabel-fuzzy, /himpunan-fuzzy, /aturan-fuzzy.

Tahap 5 — Basis Pengetahuan Kuesioner & Gejala CF
CRUD /kuesioner, /gejala-cf.