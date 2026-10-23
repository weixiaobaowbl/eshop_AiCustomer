"""
订单管理 API
"""
from fastapi import APIRouter, Depends, HTTPException, status
from sqlalchemy.orm import Session
from sqlalchemy import func
from app.database import get_db
from app.models.order import Order, OrderItem, CartItem, Address
from app.models.product import Product
from app.api.auth import get_current_user
from app.utils.response import success_response
from pydantic import BaseModel, Field
from typing import Optional, List
from decimal import Decimal
import uuid
import time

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
class CartItemCreate(BaseModel):
    product_id: int
    quantity: int = Field(..., gt=0)


class CartItemUpdate(BaseModel):
    quantity: int = Field(..., gt=0)


class OrderCreate(BaseModel):
    address_id: int
    remark: Optional[str] = None


class OrderStatusUpdate(BaseModel):
    status: str


# ==================== 购物车 API ====================

@router.get("/cart/list")
def get_cart_items(
    current_user: dict = Depends(get_current_user),
    db: Session = Depends(get_db)
):
    """
    获取当前用户购物车
    """
    cart_items = db.query(CartItem).filter(CartItem.user_id == current_user["user_id"]).all()

    items = []
    total_amount = Decimal(0)

    for cart_item in cart_items:
        product = db.query(Product).filter(Product.id == cart_item.product_id).first()
        if product:
            subtotal = product.price * cart_item.quantity
            total_amount += subtotal

            items.append({
                "id": cart_item.id,
                "product_id": product.id,
                "product_name": product.name,
                "price": float(product.price),
                "quantity": cart_item.quantity,
                "subtotal": float(subtotal),
                "main_image": product.main_image,
                "stock": product.stock
            })

    return success_response(data={
        "items": items,
        "total_amount": float(total_amount)
    })


@router.post("/cart/add")
def add_to_cart(
    request: CartItemCreate,
    current_user: dict = Depends(get_current_user),
    db: Session = Depends(get_db)
):
    """
    添加商品到购物车
    """
    # 检查商品是否存在
    product = db.query(Product).filter(Product.id == request.product_id).first()
    if not product:
        raise HTTPException(status_code=404, detail="商品不存在")

    # 检查库存
    if product.stock < request.quantity:
        raise HTTPException(status_code=400, detail="库存不足")

    # 检查是否已在购物车中
    existing_item = db.query(CartItem).filter(
        CartItem.user_id == current_user["user_id"],
        CartItem.product_id == request.product_id
    ).first()

    if existing_item:
        # 更新数量
        existing_item.quantity += request.quantity
    else:
        # 创建新的购物车项
        cart_item = CartItem(
            user_id=current_user["user_id"],
            product_id=request.product_id,
            quantity=request.quantity
        )
        db.add(cart_item)

    db.commit()

    return success_response(message="添加成功")


@router.put("/cart/{cart_item_id}")
def update_cart_item(
    cart_item_id: int,
    request: CartItemUpdate,
    current_user: dict = Depends(get_current_user),
    db: Session = Depends(get_db)
):
    """
    更新购物车商品数量
    """
    cart_item = db.query(CartItem).filter(
        CartItem.id == cart_item_id,
        CartItem.user_id == current_user["user_id"]
    ).first()

    if not cart_item:
        raise HTTPException(status_code=404, detail="购物车项不存在")

    # 检查库存
    product = db.query(Product).filter(Product.id == cart_item.product_id).first()
    if product.stock < request.quantity:
        raise HTTPException(status_code=400, detail="库存不足")

    cart_item.quantity = request.quantity
    db.commit()

    return success_response(message="更新成功")


@router.delete("/cart/{cart_item_id}")
def delete_cart_item(
    cart_item_id: int,
    current_user: dict = Depends(get_current_user),
    db: Session = Depends(get_db)
):
    """
    删除购物车商品
    """
    cart_item = db.query(CartItem).filter(
        CartItem.id == cart_item_id,
        CartItem.user_id == current_user["user_id"]
    ).first()

    if not cart_item:
        raise HTTPException(status_code=404, detail="购物车项不存在")

    db.delete(cart_item)
    db.commit()

    return success_response(message="删除成功")


# ==================== 地址 API ====================

@router.get("/addresses")
def get_addresses(
    current_user: dict = Depends(get_current_user),
    db: Session = Depends(get_db)
):
    """
    获取当前用户的地址列表
    """
    addresses = db.query(Address).filter(Address.user_id == current_user["user_id"]).order_by(Address.is_default.desc()).all()

    address_list = []
    for address in addresses:
        address_list.append({
            "id": address.id,
            "receiver_name": address.receiver_name,
            "receiver_phone": address.receiver_phone,
            "province": address.province,
            "city": address.city,
            "district": address.district,
            "detail_address": address.detail_address,
            "is_default": address.is_default,
            "full_address": f"{address.province}{address.city}{address.district}{address.detail_address}"
        })

    return success_response(data=address_list)


# ==================== 订单 API ====================

def generate_order_no():
    """生成订单号"""
    timestamp = int(time.time() * 1000)
    random_str = uuid.uuid4().hex[:6].upper()
    return f"ORD{timestamp}{random_str}"


@router.post("/checkout")
def create_order(
    request: OrderCreate,
    current_user: dict = Depends(get_current_user),
    db: Session = Depends(get_db)
):
    """
    创建订单（从购物车结算）
    """
    # 获取购物车商品
    cart_items = db.query(CartItem).filter(CartItem.user_id == current_user["user_id"]).all()
    if not cart_items:
        raise HTTPException(status_code=400, detail="购物车为空")

    # 获取地址
    address = db.query(Address).filter(
        Address.id == request.address_id,
        Address.user_id == current_user["user_id"]
    ).first()
    if not address:
        raise HTTPException(status_code=404, detail="地址不存在")

    # 计算总金额并创建订单项
    total_amount = Decimal(0)
    order_items_data = []

    for cart_item in cart_items:
        product = db.query(Product).filter(Product.id == cart_item.product_id).first()
        if not product:
            continue

        # 检查库存
        if product.stock < cart_item.quantity:
            raise HTTPException(status_code=400, detail=f"商品 {product.name} 库存不足")

        subtotal = product.price * cart_item.quantity
        total_amount += subtotal

        order_items_data.append({
            "product_id": product.id,
            "product_name": product.name,
            "price": product.price,
            "quantity": cart_item.quantity,
            "subtotal": subtotal
        })

    # 创建订单
    order_no = generate_order_no()
    full_address = f"{address.receiver_name} {address.receiver_phone}, {address.province}{address.city}{address.district}{address.detail_address}"
    new_order = Order(
        user_id=current_user["user_id"],
        order_no=order_no,
        total_amount=total_amount,
        status="pending_payment",
        shipping_address=full_address
    )

    db.add(new_order)
    db.flush()  # 获取 order.id

    # 创建订单项
    for item_data in order_items_data:
        order_item = OrderItem(
            order_id=new_order.id,
            product_id=item_data["product_id"],
            product_name=item_data["product_name"],
            price=item_data["price"],
            quantity=item_data["quantity"],
            subtotal=item_data["subtotal"]
        )
        db.add(order_item)

        # 扣减库存
        product = db.query(Product).filter(Product.id == item_data["product_id"]).first()
        product.stock -= item_data["quantity"]

    # 清空购物车
    for cart_item in cart_items:
        db.delete(cart_item)

    db.commit()
    db.refresh(new_order)

    return success_response(data={
        "id": new_order.id,
        "order_no": new_order.order_no,
        "total_amount": float(new_order.total_amount),
        "status": new_order.status
    }, message="下单成功")


@router.get("/orders/list")
def get_orders(
    page: int = 1,
    pageSize: int = 10,
    status: Optional[str] = None,
    current_user: dict = Depends(get_current_user),
    db: Session = Depends(get_db)
):
    """
    获取订单列表（用户看自己的，管理员看所有）
    """
    from app.models.user import User
    user = db.query(User).filter(User.id == current_user["user_id"]).first()

    query = db.query(Order)

    # 普通用户只能看自己的订单
    if user.role != "admin":
        query = query.filter(Order.user_id == current_user["user_id"])

    # 状态筛选
    if status:
        query = query.filter(Order.status == status)

    # 计算总数
    total = query.count()

    # 分页
    offset = (page - 1) * pageSize
    orders = query.order_by(Order.created_at.desc()).offset(offset).limit(pageSize).all()

    order_list = []
    for order in orders:
        # 获取订单项
        order_items = db.query(OrderItem).filter(OrderItem.order_id == order.id).all()
        items = []
        for item in order_items:
            items.append({
                "id": item.id,
                "product_id": item.product_id,
                "product_name": item.product_name,
                "price": float(item.price),
                "quantity": item.quantity,
                "subtotal": float(item.subtotal)
            })

        order_list.append({
            "id": order.id,
            "order_no": order.order_no,
            "total_amount": float(order.total_amount),
            "status": order.status,
            "shipping_address": order.shipping_address,
            "items": items,
            "created_at": str(order.created_at)
        })

    return success_response(data={
        "list": order_list,
        "total": total,
        "page": page,
        "pageSize": pageSize
    })


@router.get("/orders/{order_id}")
def get_order_detail(
    order_id: int,
    current_user: dict = Depends(get_current_user),
    db: Session = Depends(get_db)
):
    """
    获取订单详情
    """
    from app.models.user import User
    user = db.query(User).filter(User.id == current_user["user_id"]).first()

    order = db.query(Order).filter(Order.id == order_id).first()
    if not order:
        raise HTTPException(status_code=404, detail="订单不存在")

    # 普通用户只能看自己的订单
    if user.role != "admin" and order.user_id != current_user["user_id"]:
        raise HTTPException(status_code=403, detail="无权查看此订单")

    # 获取订单项
    order_items = db.query(OrderItem).filter(OrderItem.order_id == order.id).all()
    items = []
    for item in order_items:
        product = db.query(Product).filter(Product.id == item.product_id).first()
        items.append({
            "id": item.id,
            "product_id": item.product_id,
            "product_name": item.product_name,
            "price": float(item.price),
            "quantity": item.quantity,
            "subtotal": float(item.subtotal),
            "main_image": product.main_image if product else None
        })

    return success_response(data={
        "id": order.id,
        "order_no": order.order_no,
        "total_amount": float(order.total_amount),
        "status": order.status,
        "shipping_address": order.shipping_address,
        "items": items,
        "created_at": str(order.created_at),
        "updated_at": str(order.updated_at)
    })


@router.put("/orders/{order_id}/status")
def update_order_status(
    order_id: int,
    request: OrderStatusUpdate,
    current_user: dict = Depends(get_current_admin_user),
    db: Session = Depends(get_db)
):
    """
    更新订单状态（管理员）
    """
    order = db.query(Order).filter(Order.id == order_id).first()
    if not order:
        raise HTTPException(status_code=404, detail="订单不存在")

    order.status = request.status
    db.commit()
    db.refresh(order)

    return success_response(data={
        "id": order.id,
        "order_no": order.order_no,
        "status": order.status
    }, message="状态更新成功")


@router.post("/orders/{order_id}/cancel")
def cancel_order(
    order_id: int,
    current_user: dict = Depends(get_current_user),
    db: Session = Depends(get_db)
):
    """
    取消订单（用户）
    """
    order = db.query(Order).filter(Order.id == order_id).first()
    if not order:
        raise HTTPException(status_code=404, detail="订单不存在")

    # 检查是否是自己的订单
    if order.user_id != current_user["user_id"]:
        raise HTTPException(status_code=403, detail="无权取消此订单")

    # 只有待支付状态可以取消
    if order.status != "pending_payment":
        raise HTTPException(status_code=400, detail="只能取消待支付状态的订单")

    # 恢复库存
    order_items = db.query(OrderItem).filter(OrderItem.order_id == order.id).all()
    for item in order_items:
        product = db.query(Product).filter(Product.id == item.product_id).first()
        if product:
            product.stock += item.quantity

    order.status = "cancelled"
    db.commit()

    return success_response(message="订单已取消")
