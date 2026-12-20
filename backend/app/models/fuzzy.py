from decimal import Decimal

from sqlalchemy import (
    Boolean,
    DECIMAL,
    Enum,
    ForeignKey,
    Integer,
    String,
    Text,
    UniqueConstraint,
)
from sqlalchemy.orm import Mapped, mapped_column

from app.database import Base


class VariabelFuzzy(Base):
    __tablename__ = "variabel_fuzzy"

    id: Mapped[int] = mapped_column(Integer, primary_key=True, autoincrement=True)
    kode_variabel: Mapped[str] = mapped_column(String(20), unique=True, nullable=False)
    nama_variabel: Mapped[str] = mapped_column(String(100), nullable=False)
    satuan: Mapped[str] = mapped_column(String(30), nullable=False)
    semesta_min: Mapped[Decimal] = mapped_column(DECIMAL(6, 2), nullable=False)
    semesta_max: Mapped[Decimal] = mapped_column(DECIMAL(6, 2), nullable=False)
    sumber_rujukan: Mapped[str | None] = mapped_column(String(150), nullable=True)


class HimpunanFuzzy(Base):
    __tablename__ = "himpunan_fuzzy"
    __table_args__ = (
        UniqueConstraint("variabel_id", "nama_himpunan", name="uq_variabel_himpunan"),
    )

    id: Mapped[int] = mapped_column(Integer, primary_key=True, autoincrement=True)
    variabel_id: Mapped[int] = mapped_column(
        Integer, ForeignKey("variabel_fuzzy.id", ondelete="CASCADE"), nullable=False
    )
    nama_himpunan: Mapped[str] = mapped_column(String(30), nullable=False)
    bentuk_kurva: Mapped[str] = mapped_column(
        Enum("bahu_kiri", "segitiga", "trapesium", "bahu_kanan"),
        nullable=False,
    )
    titik_a: Mapped[Decimal] = mapped_column(DECIMAL(6, 2), nullable=False)
    titik_b: Mapped[Decimal] = mapped_column(DECIMAL(6, 2), nullable=False)
    titik_c: Mapped[Decimal] = mapped_column(DECIMAL(6, 2), nullable=False)
    titik_d: Mapped[Decimal | None] = mapped_column(DECIMAL(6, 2), nullable=True)


class AturanFuzzy(Base):
    __tablename__ = "aturan_fuzzy"

    id: Mapped[int] = mapped_column(Integer, primary_key=True, autoincrement=True)
    kode_aturan: Mapped[str] = mapped_column(String(10), unique=True, nullable=False)
    phq_himpunan_id: Mapped[int] = mapped_column(
        Integer, ForeignKey("himpunan_fuzzy.id"), nullable=False
    )
    tidur_himpunan_id: Mapped[int] = mapped_column(
        Integer, ForeignKey("himpunan_fuzzy.id"), nullable=False
    )
    pss10_himpunan_id: Mapped[int] = mapped_column(
        Integer, ForeignKey("himpunan_fuzzy.id"), nullable=False
    )
    kerja_himpunan_id: Mapped[int] = mapped_column(
        Integer, ForeignKey("himpunan_fuzzy.id"), nullable=False
    )
    kategori_output: Mapped[str] = mapped_column(
        Enum("Normal", "Ringan", "Sedang", "Berat"),
        nullable=False,
    )
    nilai_singleton: Mapped[Decimal] = mapped_column(DECIMAL(5, 2), nullable=False)


class KuesionerSugeno(Base):
    __tablename__ = "kuesioner_sugeno"
    __table_args__ = (
        UniqueConstraint("variabel_id", "nomor_urut", name="uq_variabel_nomor"),
    )

    id: Mapped[int] = mapped_column(Integer, primary_key=True, autoincrement=True)
    variabel_id: Mapped[int] = mapped_column(
        Integer, ForeignKey("variabel_fuzzy.id", ondelete="CASCADE"), nullable=False
    )
    nomor_urut: Mapped[int] = mapped_column(Integer, nullable=False)
    pertanyaan: Mapped[str] = mapped_column(Text, nullable=False)
    skor_min: Mapped[int] = mapped_column(Integer, default=0, nullable=False)
    skor_max: Mapped[int] = mapped_column(Integer, nullable=False)
    is_reverse: Mapped[bool] = mapped_column(Boolean, default=False, nullable=False)
