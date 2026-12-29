"""
用户管理与管理员人员权限管理 API
"""
from typing import Optional
from fastapi import APIRouter, Depends, HTTPException, Query
from pydantic import BaseModel, Field
from sqlalchemy import or_
from sqlalchemy.orm import Session

from app.api.auth import get_current_admin_user, get_current_user
from app.database import get_db
from app.models.user import User
from app.utils.response import success_response
from app.utils.security import get_password_hash, verify_password

router = APIRouter()


class UpdateProfileRequest(BaseModel):
    nickname: Optional[str] = None
    email: Optional[str] = None
    phone: Optional[str] = None
    avatar: Optional[str] = None


class ChangePasswordRequest(BaseModel):
    old_password: str
    new_password: str = Field(..., min_length=6, max_length=64)


class AdminCreateUserRequest(BaseModel):
    username: str = Field(..., min_length=3, max_length=30)
    password: str = Field(..., min_length=6, max_length=64)
    nickname: str = Field(..., min_length=1, max_length=50)
    email: Optional[str] = None
    phone: Optional[str] = None
    role: str = Field("admin", pattern="^(admin|user)$")


class AdminUpdateRoleRequest(BaseModel):
    role: str = Field(..., pattern="^(admin|user)$")


class AdminUpdateStatusRequest(BaseModel):
    status: str = Field(..., pattern="^(active|inactive)$")


class AdminResetPasswordRequest(BaseModel):
    new_password: str = Field(..., min_length=6, max_length=64)


def _serialize_user(user: User) -> dict:
    return {
        "id": user.id,
        "username": user.username,
        "nickname": user.nickname,
        "email": user.email,
        "phone": user.phone,
        "avatar": user.avatar,
        "role": user.role,
        "status": user.status,
        "created_at": str(user.created_at) if user.created_at else None,
        "updated_at": str(user.updated_at) if user.updated_at else None,
    }


@router.get("/profile")
def get_profile(current_user: dict = Depends(get_current_user), db: Session = Depends(get_db)):
    """获取当前用户详细信息"""
    user = db.query(User).filter(User.id == current_user["user_id"]).first()
    if not user:
        raise HTTPException(status_code=404, detail="用户不存在")
    return success_response(data=_serialize_user(user))


@router.put("/profile")
def update_profile(
    request: UpdateProfileRequest,
    current_user: dict = Depends(get_current_user),
    db: Session = Depends(get_db),
):
    """更新当前用户个人信息"""
    user = db.query(User).filter(User.id == current_user["user_id"]).first()
    if not user:
        raise HTTPException(status_code=404, detail="用户不存在")

    if request.email and request.email != user.email:
        existing_user = db.query(User).filter(User.email == request.email).first()
        if existing_user:
            raise HTTPException(status_code=400, detail="邮箱已被使用")

    if request.nickname is not None:
        user.nickname = request.nickname
    if request.email is not None:
        user.email = request.email
    if request.phone is not None:
        user.phone = request.phone
    if request.avatar is not None:
        user.avatar = request.avatar

    db.commit()
    db.refresh(user)
    return success_response(data=_serialize_user(user), message="更新成功")


@router.put("/password")
def change_password(
    request: ChangePasswordRequest,
    current_user: dict = Depends(get_current_user),
    db: Session = Depends(get_db),
):
    """修改当前用户密码"""
    user = db.query(User).filter(User.id == current_user["user_id"]).first()
    if not user:
        raise HTTPException(status_code=404, detail="用户不存在")

    if not verify_password(request.old_password, user.password_hash):
        raise HTTPException(status_code=400, detail="原密码错误")

    user.password_hash = get_password_hash(request.new_password)
    db.commit()
    return success_response(message="密码修改成功")


# ==================== 管理员：人员与权限管理 ====================


@router.get("/admin/list")
def admin_list_users(
    page: int = Query(1, ge=1),
    page_size: int = Query(20, ge=1, le=100),
    keyword: Optional[str] = Query(None),
    role: Optional[str] = Query(None),
    status_filter: Optional[str] = Query(None, alias="status"),
    _admin: dict = Depends(get_current_admin_user),
    db: Session = Depends(get_db),
):
    """管理员查询人员与用户权限列表"""
    query = db.query(User)
    if keyword and keyword.strip():
        like = f"%{keyword.strip()}%"
        query = query.filter(
            or_(
                User.username.like(like),
                User.nickname.like(like),
                User.email.like(like),
                User.phone.like(like),
            )
        )
    if role in ("admin", "user"):
        query = query.filter(User.role == role)
    if status_filter in ("active", "inactive"):
        query = query.filter(User.status == status_filter)

    total = query.count()
    users = (
        query.order_by(User.role.asc(), User.id.asc())
        .offset((page - 1) * page_size)
        .limit(page_size)
        .all()
    )

    all_total = db.query(User).count()
    admin_count = db.query(User).filter(User.role == "admin", User.status == "active").count()
    normal_count = db.query(User).filter(User.role == "user", User.status == "active").count()
    inactive_count = db.query(User).filter(User.status == "inactive").count()

    return success_response(data={
        "list": [_serialize_user(u) for u in users],
        "total": total,
        "page": page,
        "page_size": page_size,
        "stats": {
            "total": all_total,
            "admin_count": admin_count,
            "user_count": normal_count,
            "inactive_count": inactive_count,
        },
    })


@router.post("/admin/create")
def admin_create_user(
    request: AdminCreateUserRequest,
    _admin: dict = Depends(get_current_admin_user),
    db: Session = Depends(get_db),
):
    """管理员创建员工或用户账号"""
    username = request.username.strip()
    if db.query(User).filter(User.username == username).first():
        raise HTTPException(status_code=400, detail="用户名已存在")

    email = request.email.strip() if request.email else None
    if email and db.query(User).filter(User.email == email).first():
        raise HTTPException(status_code=400, detail="邮箱已被使用")

    user = User(
        username=username,
        password_hash=get_password_hash(request.password),
        nickname=request.nickname.strip(),
        email=email,
        phone=request.phone.strip() if request.phone else None,
        role=request.role,
        status="active",
    )
    db.add(user)
    db.commit()
    db.refresh(user)
    return success_response(data=_serialize_user(user), message="账号创建成功")


@router.put("/admin/{user_id}/role")
def admin_update_user_role(
    user_id: int,
    request: AdminUpdateRoleRequest,
    admin: dict = Depends(get_current_admin_user),
    db: Session = Depends(get_db),
):
    """管理员授予或回收管理员权限"""
    if user_id == admin["user_id"]:
        raise HTTPException(status_code=400, detail="不能修改当前登录管理员自身的角色权限")

    user = db.query(User).filter(User.id == user_id).first()
    if not user:
        raise HTTPException(status_code=404, detail="用户不存在")

    user.role = request.role
    db.commit()
    db.refresh(user)
    label = "管理员" if request.role == "admin" else "普通用户"
    return success_response(data=_serialize_user(user), message=f"已将 {user.username} 权限更新为{label}")


@router.put("/admin/{user_id}/status")
def admin_update_user_status(
    user_id: int,
    request: AdminUpdateStatusRequest,
    admin: dict = Depends(get_current_admin_user),
    db: Session = Depends(get_db),
):
    """管理员启用或注销（停用）账号"""
    if user_id == admin["user_id"]:
        raise HTTPException(status_code=400, detail="不能注销当前登录管理员自身账号")

    user = db.query(User).filter(User.id == user_id).first()
    if not user:
        raise HTTPException(status_code=404, detail="用户不存在")

    user.status = request.status
    db.commit()
    db.refresh(user)
    action_text = "已恢复启用" if request.status == "active" else "已注销停用"
    return success_response(data=_serialize_user(user), message=f"账号 {user.username} {action_text}")


@router.put("/admin/{user_id}/reset-password")
def admin_reset_password(
    user_id: int,
    request: AdminResetPasswordRequest,
    _admin: dict = Depends(get_current_admin_user),
    db: Session = Depends(get_db),
):
    """管理员重置指定账号密码"""
    user = db.query(User).filter(User.id == user_id).first()
    if not user:
        raise HTTPException(status_code=404, detail="用户不存在")

    user.password_hash = get_password_hash(request.new_password)
    db.commit()
    return success_response(message=f"已重置 {user.username} 的登录密码")
