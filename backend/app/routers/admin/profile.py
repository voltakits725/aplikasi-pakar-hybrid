from fastapi import APIRouter, Depends

from app.auth_helper import require_admin
from app.models.user import User
from app.schemas.auth import UserResponse

router = APIRouter(
    prefix="/api/v1/admin",
    tags=["Admin - Auth"],
    dependencies=[Depends(require_admin)],
)


@router.get("/me", response_model=UserResponse)
def get_admin_me(current_admin: User = Depends(require_admin)):
    """Cek profil admin yang sedang login (hanya bisa diakses role admin)."""
    return current_admin
