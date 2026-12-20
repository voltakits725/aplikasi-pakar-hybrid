from decimal import Decimal

from sqlalchemy import DECIMAL, Integer, String, Text
from sqlalchemy.orm import Mapped, mapped_column

from app.database import Base


class GejalaCF(Base):
    __tablename__ = "gejala_cf"

    id: Mapped[int] = mapped_column(Integer, primary_key=True, autoincrement=True)
    kode_gejala: Mapped[str] = mapped_column(String(10), unique=True, nullable=False)
    kategori_pemicu: Mapped[str] = mapped_column(String(80), nullable=False)
    nama_gejala: Mapped[str] = mapped_column(Text, nullable=False)
    cf_pakar: Mapped[Decimal] = mapped_column(DECIMAL(4, 2), nullable=False)
