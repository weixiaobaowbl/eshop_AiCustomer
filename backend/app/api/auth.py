"""
认证相关 API
"""
from fastapi import APIRouter, Depends, HTTPException, status
from fastapi.security import OAuth2PasswordBearer
from sqlalchemy.orm import Session
from app.database import get_db
from app.models.user import User
from app.utils.security import verify_password, create_access_token, decode_access_token, get_password_hash
from app.utils.response import success_response, error_response
from pydantic import BaseModel
from typing import Optional

router = APIRouter()

# OAuth2 密码模式
oauth2_scheme = OAuth2PasswordBearer(tokenUrl="/api/auth/login")


# 依赖注入：获取当前用户（实时校验数据库状态）
def get_current_user(
    token: str = Depends(oauth2_scheme),
    db: Session = Depends(get_db)
) -> dict:
    """获取当前登录用户并校验账号存在且处于启用状态"""
    payload = decode_access_token(token)
    if payload is None or "user_id" not in payload:
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail="无效的 token",
            headers={"WWW-Authenticate": "Bearer"},
        )

    user = db.query(User).filter(User.id == payload["user_id"]).first()
    if not user:
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail="用户不存在或已被删除",
            headers={"WWW-Authenticate": "Bearer"},
        )
    if user.status != "active":
        raise HTTPException(
            status_code=status.HTTP_403_FORBIDDEN,
            detail="用户已被禁用",
        )

    return {
        "sub": user.username,
        "user_id": user.id,
        "username": user.username,
        "role": user.role,
    }


def get_current_admin_user(current_user: dict = Depends(get_current_user)) -> dict:
    """校验当前用户具备管理员权限"""
    if current_user.get("role") != "admin":
        raise HTTPException(
            status_code=status.HTTP_403_FORBIDDEN,
            detail="需要管理员权限",
        )
    return current_user


# 请求模型
class LoginRequest(BaseModel):
    username: str
    password: str


class RegisterRequest(BaseModel):
    username: str
    password: str
    email: Optional[str] = None
    phone: Optional[str] = None
    nickname: Optional[str] = None


class UserResponse(BaseModel):
    id: int
    username: str
    nickname: Optional[str] = None
    email: Optional[str] = None
    phone: Optional[str] = None
    role: str
    avatar: Optional[str] = None


class LoginResponse(BaseModel):
    token: str
    user: UserResponse


@router.post("/login")
def login(request: LoginRequest, db: Session = Depends(get_db)):
    """
    用户登录
    Args:
        request: 登录请求，包含用户名和密码
        db: 数据库会话
    Returns:
        dict: 包含 token 和用户信息
    """
    # 1. 查询用户
    user = db.query(User).filter(User.username == request.username).first()

    # 2. 验证用户存在且密码正确
    if not user or not verify_password(request.password, user.password_hash):
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail="用户名或密码错误",
            headers={"WWW-Authenticate": "Bearer"},
        )

    # 3. 检查用户状态
    if user.status != "active":
        raise HTTPException(
            status_code=status.HTTP_403_FORBIDDEN,
            detail="用户已被禁用"
        )

    # 4. 生成 token
    access_token = create_access_token(data={"sub": user.username, "user_id": user.id})

    # 5. 构造返回数据
    user_data = UserResponse(
        id=user.id,
        username=user.username,
        nickname=user.nickname,
        email=user.email,
        phone=user.phone,
        role=user.role,
        avatar=user.avatar
    )

    login_data = LoginResponse(
        token=access_token,
        user=user_data
    )

    return success_response(data=login_data.model_dump(), message="登录成功")


@router.post("/register")
def register(request: RegisterRequest, db: Session = Depends(get_db)):
    """
    用户注册
    Args:
        request: 注册请求，包含用户名、密码等信息
        db: 数据库会话
    Returns:
        dict: 注册成功的用户信息
    """
    # 1. 检查用户名是否已存在
    existing_user = db.query(User).filter(User.username == request.username).first()
    if existing_user:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail="用户名已存在"
        )

    # 2. 检查邮箱是否已被使用（如果提供了邮箱）
    if request.email:
        existing_email = db.query(User).filter(User.email == request.email).first()
        if existing_email:
            raise HTTPException(
                status_code=status.HTTP_400_BAD_REQUEST,
                detail="邮箱已被使用"
            )

    # 3. 创建新用户
    password_hash = get_password_hash(request.password)
    new_user = User(
        username=request.username,
        password_hash=password_hash,
        email=request.email,
        phone=request.phone,
        nickname=request.nickname or f"用户{request.username}",
        role="user",
        status="active"
    )

    # 4. 保存到数据库
    db.add(new_user)
    db.commit()
    db.refresh(new_user)

    # 5. 构造返回数据
    user_data = UserResponse(
        id=new_user.id,
        username=new_user.username,
        nickname=new_user.nickname,
        email=new_user.email,
        phone=new_user.phone,
        role=new_user.role,
        avatar=new_user.avatar
    )

    return success_response(data=user_data.model_dump(), message="注册成功")


@router.get("/info")
def get_user_info(current_user: dict = Depends(get_current_user), db: Session = Depends(get_db)):
    """
    获取当前用户信息
    Args:
        current_user: 当前用户信息（从 token 中解析）
        db: 数据库会话
    Returns:
        dict: 用户信息
    """
    user = db.query(User).filter(User.id == current_user["user_id"]).first()

    if not user:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="用户不存在"
        )

    user_data = UserResponse(
        id=user.id,
        username=user.username,
        nickname=user.nickname,
        email=user.email,
        phone=user.phone,
        role=user.role,
        avatar=user.avatar
    )

    return success_response(data=user_data.model_dump(), message="获取成功")
