from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware

from app.routers import auth
from app.routers.admin import profile as admin_profile
from app.routers.admin import riwayat as admin_riwayat
from app.routers.admin import karyawan as admin_karyawan  
from app.routers.admin import fuzzy as admin_fuzzy  
from app.routers.admin import kuesioner_cf as admin_kuesioner_cf

from app.routers.karyawan import skrining as karyawan_skrining 
from app.routers.karyawan import profile as karyawan_profile

app = FastAPI(
    title="Sistem Pakar Hybrid Stres Karyawan API",
    version="1.0.0",
)

app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

# Daftarkan router
app.include_router(auth.router)
app.include_router(admin_profile.router)
app.include_router(admin_riwayat.router)
app.include_router(admin_karyawan.router)
app.include_router(admin_fuzzy.router)  
app.include_router(admin_kuesioner_cf.router) 

app.include_router(karyawan_skrining.router)  
app.include_router(karyawan_profile.router)  


@app.get("/health", tags=["Health"])
def health_check():
    return {"status": "ok"}