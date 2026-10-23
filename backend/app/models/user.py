"""
用户数据模型
"""
from sqlalchemy import Column, Integer, String, TIMESTAMP
from sqlalchemy.sql import func
from app.database import Base


class User(Base):
    """用户表模型"""
    __tablename__ = "users"

    id = Column(Integer, primary_key=True, index=True, autoincrement=True)
    username = Column(String(50), unique=True, nullable=False, index=True)
    password_hash = Column(String(255), nullable=False)
    email = Column(String(100), index=True)
    phone = Column(String(20), index=True)
    nickname = Column(String(100))
    avatar = Column(String(500))
    role = Column(String(20), default="user")
    status = Column(String(20), default="active")
    created_at = Column(TIMESTAMP, server_default=func.now())
    updated_at = Column(TIMESTAMP, server_default=func.now(), onupdate=func.now())


class UserCreate:
    """用户创建模型"""
    def __init__(self, username: str, password: str, email: str = None, phone: str = None):
        self.username = username
        self.password = password
        self.email = email
        self.phone = phone


class UserResponse:
    """用户响应模型"""
    def __init__(self, id: int, username: str, nickname: str = None,
                 email: str = None, phone: str = None, role: str = None, avatar: str = None):
        self.id = id
        self.username = username
        self.nickname = nickname
        self.email = email
        self.phone = phone
        self.role = role
        self.avatar = avatar

    def to_dict(self):
        return {
            "id": self.id,
            "username": self.username,
            "nickname": self.nickname,
            "email": self.email,
            "phone": self.phone,
            "role": self.role,
            "avatar": self.avatar
        }
