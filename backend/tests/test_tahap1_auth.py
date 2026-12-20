import pytest
from fastapi.testclient import TestClient
from sqlalchemy import create_engine
from sqlalchemy.orm import sessionmaker
from sqlalchemy.pool import StaticPool

from app.auth_helper import hash_password
from app.database import Base, get_db
from app.main import app
from app.models.user import User


@pytest.fixture()
def client():
    engine = create_engine(
        "sqlite:///:memory:",
        connect_args={"check_same_thread": False},
        poolclass=StaticPool,
    )
    TestingSession = sessionmaker(autocommit=False, autoflush=False, bind=engine)
    Base.metadata.create_all(bind=engine)
    db = TestingSession()

    db.add_all(
        [
            User(
                id=1,
                nama="Admin HRD",
                email="admin@perusahaan.co.id",
                password_hash=hash_password("admin123"),
                jabatan="HR Manager",
                divisi="Human Resources",
                role="admin",
            ),
            User(
                id=2,
                nama="Budi Santoso",
                email="budi.santoso@perusahaan.co.id",
                password_hash=hash_password("budi123"),
                jabatan="Staff Operasional",
                divisi="Operasional",
                role="karyawan",
            ),
        ]
    )
    db.commit()

    def override_get_db():
        yield db

    app.dependency_overrides[get_db] = override_get_db
    with TestClient(app) as c:
        yield c
    app.dependency_overrides.clear()
    db.close()
    Base.metadata.drop_all(bind=engine)


def test_health_and_register(client: TestClient):
    res = client.get("/health")
    assert res.status_code == 200
    assert res.json() == {"status": "ok"}

    reg = client.post(
        "/api/v1/auth/register",
        json={
            "nama": "Ani Wijaya",
            "email": "ani@perusahaan.co.id",
            "password": "password123",
            "jabatan": "Analyst",
            "divisi": "Finance",
        },
    )
    assert reg.status_code == 201
    assert reg.json()["role"] == "karyawan"


def test_login_dan_cek_akses_admin(client: TestClient):
    # Tanpa login -> 401
    assert client.get("/api/v1/admin/me").status_code == 401

    # Login karyawan (Budi) -> ditolak masuk endpoint admin (403)
    res_budi = client.post(
        "/api/v1/auth/login",
        json={"email": "budi.santoso@perusahaan.co.id", "password": "budi123"},
    )
    assert res_budi.status_code == 200
    token_budi = res_budi.json()["access_token"]
    assert (
        client.get("/api/v1/admin/me", headers={"Authorization": f"Bearer {token_budi}"}).status_code
        == 403
    )

    # Login admin via /token -> boleh masuk /api/v1/admin/me (200)
    res_admin = client.post(
        "/api/v1/auth/token",
        data={"username": "admin@perusahaan.co.id", "password": "admin123"},
    )
    assert res_admin.status_code == 200
    token_admin = res_admin.json()["access_token"]

    me = client.get("/api/v1/admin/me", headers={"Authorization": f"Bearer {token_admin}"})
    assert me.status_code == 200
    assert me.json()["role"] == "admin"
