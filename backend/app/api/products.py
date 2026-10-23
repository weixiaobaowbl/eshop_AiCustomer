"""
商品管理 API
"""
from fastapi import APIRouter, Depends, HTTPException, status
from sqlalchemy.orm import Session
from sqlalchemy import or_
from app.database import get_db
from app.models.product import Product, Category
from app.api.auth import get_current_user
from app.utils.response import success_response
from pydantic import BaseModel, Field
from typing import Optional, List
from decimal import Decimal

router = APIRouter()


# 依赖注入：检查是否为管理员
def get_current_admin_user(
    current_user: dict = Depends(get_current_user),
    db: Session = Depends(get_db)
):
    """检查当前用户是否为管理员"""
    from app.models.user import User
    user = db.query(User).filter(User.id == current_user["user_id"]).first()
    if not user or user.role != "admin":
        raise HTTPException(
            status_code=status.HTTP_403_FORBIDDEN,
            detail="需要管理员权限"
        )
    return current_user


# 请求/响应模型
class ProductCreate(BaseModel):
    name: str = Field(..., min_length=1, max_length=200)
    description: Optional[str] = None
    price: Decimal = Field(..., gt=0, decimal_places=2)
    stock: int = Field(..., ge=0)
    category_id: Optional[int] = None
    main_image: Optional[str] = None
    status: str = "active"


class ProductUpdate(BaseModel):
    name: Optional[str] = Field(None, min_length=1, max_length=200)
    description: Optional[str] = None
    price: Optional[Decimal] = Field(None, gt=0, decimal_places=2)
    stock: Optional[int] = Field(None, ge=0)
    category_id: Optional[int] = None
    main_image: Optional[str] = None
    status: Optional[str] = None


@router.get("/list")
def get_products(
    page: int = 1,
    pageSize: int = 10,
    category_id: Optional[int] = None,
    search: Optional[str] = None,
    status: Optional[str] = None,
    db: Session = Depends(get_db)
):
    """
    获取商品列表（分页、筛选、搜索）
    """
    query = db.query(Product)

    # 分类筛选
    if category_id:
        query = query.filter(Product.category_id == category_id)

    # 状态筛选
    if status:
        query = query.filter(Product.status == status)
    else:
        # 默认只显示上架商品
        query = query.filter(Product.status == "active")

    # 搜索
    if search:
        query = query.filter(
            or_(
                Product.name.like(f"%{search}%"),
                Product.description.like(f"%{search}%")
            )
        )

    # 计算总数
    total = query.count()

    # 分页
    offset = (page - 1) * pageSize
    products = query.order_by(Product.created_at.desc()).offset(offset).limit(pageSize).all()

    # 构造返回数据
    product_list = []
    for product in products:
        product_list.append({
            "id": product.id,
            "name": product.name,
            "description": product.description,
            "price": float(product.price),
            "stock": product.stock,
            "category_id": product.category_id,
            "main_image": product.main_image,
            "status": product.status,
            "created_at": str(product.created_at)
        })

    return success_response(data={
        "list": product_list,
        "total": total,
        "page": page,
        "pageSize": pageSize
    })


@router.get("/{product_id}")
def get_product(product_id: int, db: Session = Depends(get_db)):
    """
    获取商品详情
    """
    product = db.query(Product).filter(Product.id == product_id).first()
    if not product:
        raise HTTPException(status_code=404, detail="商品不存在")

    return success_response(data={
        "id": product.id,
        "name": product.name,
        "description": product.description,
        "price": float(product.price),
        "stock": product.stock,
        "category_id": product.category_id,
        "main_image": product.main_image,
        "images": product.images,
        "specifications": product.specifications,
        "status": product.status,
        "created_at": str(product.created_at),
        "updated_at": str(product.updated_at)
    })


@router.post("/")
def create_product(
    request: ProductCreate,
    current_user: dict = Depends(get_current_admin_user),
    db: Session = Depends(get_db)
):
    """
    创建商品（管理员）
    """
    # 检查分类是否存在
    if request.category_id:
        category = db.query(Category).filter(Category.id == request.category_id).first()
        if not category:
            raise HTTPException(status_code=400, detail="分类不存在")

    # 创建商品
    new_product = Product(
        name=request.name,
        description=request.description,
        price=request.price,
        stock=request.stock,
        category_id=request.category_id,
        main_image=request.main_image,
        status=request.status
    )

    db.add(new_product)
    db.commit()
    db.refresh(new_product)

    return success_response(data={
        "id": new_product.id,
        "name": new_product.name,
        "price": float(new_product.price),
        "stock": new_product.stock,
        "status": new_product.status
    }, message="创建成功")


@router.put("/{product_id}")
def update_product(
    product_id: int,
    request: ProductUpdate,
    current_user: dict = Depends(get_current_admin_user),
    db: Session = Depends(get_db)
):
    """
    更新商品（管理员）
    """
    product = db.query(Product).filter(Product.id == product_id).first()
    if not product:
        raise HTTPException(status_code=404, detail="商品不存在")

    # 检查分类是否存在
    if request.category_id:
        category = db.query(Category).filter(Category.id == request.category_id).first()
        if not category:
            raise HTTPException(status_code=400, detail="分类不存在")

    # 更新字段
    if request.name is not None:
        product.name = request.name
    if request.description is not None:
        product.description = request.description
    if request.price is not None:
        product.price = request.price
    if request.stock is not None:
        product.stock = request.stock
    if request.category_id is not None:
        product.category_id = request.category_id
    if request.main_image is not None:
        product.main_image = request.main_image
    if request.status is not None:
        product.status = request.status

    db.commit()
    db.refresh(product)

    return success_response(data={
        "id": product.id,
        "name": product.name,
        "price": float(product.price),
        "stock": product.stock,
        "status": product.status
    }, message="更新成功")


@router.delete("/{product_id}")
def delete_product(
    product_id: int,
    current_user: dict = Depends(get_current_admin_user),
    db: Session = Depends(get_db)
):
    """
    删除商品（管理员）
    """
    product = db.query(Product).filter(Product.id == product_id).first()
    if not product:
        raise HTTPException(status_code=404, detail="商品不存在")

    db.delete(product)
    db.commit()

    return success_response(message="删除成功")


@router.get("/categories/all")
def get_categories(db: Session = Depends(get_db)):
    """
    获取所有分类
    """
    categories = db.query(Category).order_by(Category.sort_order).all()

    category_list = []
    for category in categories:
        category_list.append({
            "id": category.id,
            "name": category.name,
            "sort_order": category.sort_order
        })

    return success_response(data=category_list)
