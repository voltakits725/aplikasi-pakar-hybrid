from datetime import datetime
from decimal import Decimal
from typing import Any

from sqlalchemy import DECIMAL, Enum, ForeignKey, Integer, JSON, String, TIMESTAMP, func
from sqlalchemy.orm import Mapped, mapped_column

from app.database import Base


class RiwayatSkrining(Base):
    __tablename__ = "riwayat_skrining"

    id: Mapped[int] = mapped_column(Integer, primary_key=True, autoincrement=True)
    user_id: Mapped[int] = mapped_column(
        Integer, ForeignKey("users.id", ondelete="CASCADE"), nullable=False
    )
    skor_phq: Mapped[Decimal] = mapped_column(DECIMAL(5, 2), nullable=False)
    durasi_tidur: Mapped[Decimal] = mapped_column(DECIMAL(4, 2), nullable=False)
    skor_pss10: Mapped[Decimal] = mapped_column(DECIMAL(5, 2), nullable=False)
    jam_kerja: Mapped[Decimal] = mapped_column(DECIMAL(4, 2), nullable=False)
    skor_sugeno: Mapped[Decimal] = mapped_column(DECIMAL(5, 2), nullable=False)
    kategori_stres: Mapped[str] = mapped_column(
        Enum("Normal", "Ringan", "Sedang", "Berat"),
        nullable=False,
    )
    cf_total: Mapped[Decimal] = mapped_column(DECIMAL(5, 2), nullable=False)
    pemicu_dominan: Mapped[str] = mapped_column(String(80), nullable=False)
    cf_pemicu_dominan: Mapped[Decimal] = mapped_column(DECIMAL(5, 2), nullable=False)
    detail_cf_kategori: Mapped[dict[str, Any]] = mapped_column(JSON, nullable=False)
    created_at: Mapped[datetime] = mapped_column(
        TIMESTAMP, server_default=func.current_timestamp(), nullable=False
    )


class DetailJawabanSkrining(Base):
    __tablename__ = "detail_jawaban_skrining"

    id: Mapped[int] = mapped_column(Integer, primary_key=True, autoincrement=True)
    skrining_id: Mapped[int] = mapped_column(
        Integer, ForeignKey("riwayat_skrining.id", ondelete="CASCADE"), nullable=False
    )
    jenis_input: Mapped[str] = mapped_column(
        Enum("PHQ", "PSS10", "CF"), nullable=False
    )
    kuesioner_id: Mapped[int | None] = mapped_column(
        Integer, ForeignKey("kuesioner_sugeno.id", ondelete="CASCADE"), nullable=True
    )
    gejala_cf_id: Mapped[int | None] = mapped_column(
        Integer, ForeignKey("gejala_cf.id", ondelete="CASCADE"), nullable=True
    )
    nilai_asli: Mapped[Decimal] = mapped_column(DECIMAL(5, 2), nullable=False)
    nilai_olah: Mapped[Decimal] = mapped_column(DECIMAL(5, 2), nullable=False)
    created_at: Mapped[datetime] = mapped_column(
        TIMESTAMP, server_default=func.current_timestamp(), nullable=False
    )
