backend/
├── app/
│   ├── main.py                  # Init FastAPI, CORS, register router
│   ├── dependencies.py          # get_db, get_current_user, require_admin
│   ├── core/
│   │   ├── config.py            # Konfigurasi .env (DB, JWT secret, expire)
│   │   ├── database.py          # SQLAlchemy engine & SessionLocal
│   │   └── security.py          # Hash/verify bcrypt & encode/decode JWT
│   ├── models/                  # ORM mapping 1:1 ke 8 tabel MySQL
│   │   ├── user.py
│   │   ├── fuzzy.py             # variabel_fuzzy, himpunan_fuzzy, aturan_fuzzy, kuesioner_sugeno
│   │   ├── cf.py                # gejala_cf
│   │   └── skrining.py          # riwayat_skrining, detail_jawaban_skrining
│   ├── schemas/                 # Pydantic Request & Response JSON untuk Flutter
│   │   ├── auth.py
│   │   ├── skrining.py
│   │   └── admin.py
│   ├── services/                # Core Logic & Inference Engine
│   │   ├── fuzzy_sugeno.py      # Fuzzifikasi (4 bentuk kurva), 36 rule MIN, Defuzzifikasi WA
│   │   ├── certainty_factor.py  # CF gejala, CF combine kategori, CF total, pemicu dominan
│   │   └── skrining_service.py  # Orkestrasi: reverse scoring -> Sugeno + CF -> save DB atomic
│   └── routers/
│       ├── auth.py              # Login, register, profile
│       ├── skrining.py          # Ambil form kuesioner, submit skrining, riwayat user
│       └── admin.py             # Rekap HRD & CRUD basis pengetahuan (khusus role=admin)
├── tests/
│   └── test_hybrid_engine.py    # Unit test studi kasus Budi
├── .env.example
└── requirements.txt