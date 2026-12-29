"""
业务后端安全与核心业务缺陷回归测试：
覆盖 SEC-02、SEC-03、SEC-04、BUG-01、BUG-02、DEP-02
"""
from decimal import Decimal
from pathlib import Path
import pytest
from fastapi.testclient import TestClient
from sqlalchemy import create_engine, text
from sqlalchemy.orm import sessionmaker

from app.config import settings
from app.database import Base, get_db
from app.main import app
from app.models.after_sale import AfterSale
from app.models.order import Order, OrderItem
from app.models.payment import Payment
from app.models.product import Product
from app.models.user import User
from app.utils.security import create_access_token


@pytest.fixture()
def client_and_db(tmp_path: Path):
    db_path = tmp_path / "test_shop.db"
    test_engine = create_engine(f"sqlite:///{db_path}", connect_args={"check_same_thread": False})
    TestingSession = sessionmaker(autocommit=False, autoflush=False, bind=test_engine)
    Base.metadata.create_all(bind=test_engine)

    # 补充原生 SQL 接口查询的扩展表
    with test_engine.begin() as conn:
        conn.execute(text("""
            CREATE TABLE customer_conversations (
                id INTEGER PRIMARY KEY, conversation_no TEXT, user_id INTEGER,
                agent_type TEXT, topic TEXT, status TEXT, satisfaction_rating INTEGER,
                message_count INTEGER, started_at TIMESTAMP, ended_at TIMESTAMP
            )
        """))
        conn.execute(text("""
            CREATE TABLE logistics_tracking (
                id INTEGER PRIMARY KEY, order_id INTEGER, logistics_company TEXT,
                tracking_number TEXT, status TEXT, estimated_delivery DATE, created_at TIMESTAMP
            )
        """))
        conn.execute(text("""
            CREATE TABLE logistics_nodes (
                id INTEGER PRIMARY KEY, logistics_id INTEGER, node_time TIMESTAMP,
                location TEXT, description TEXT, status TEXT
            )
        """))
        conn.execute(text("""
            CREATE TABLE user_browsing_history (
                id INTEGER PRIMARY KEY, user_id INTEGER, product_id INTEGER,
                browsing_type TEXT, source TEXT, duration_seconds INTEGER, created_at TIMESTAMP
            )
        """))
        conn.execute(text("""
            CREATE TABLE user_favorites (
                id INTEGER PRIMARY KEY, user_id INTEGER, product_id INTEGER,
                status TEXT, created_at TIMESTAMP
            )
        """))
        conn.execute(text("""
            CREATE TABLE user_search_history (
                id INTEGER PRIMARY KEY, user_id INTEGER, search_keyword TEXT,
                search_results_count INTEGER, created_at TIMESTAMP
            )
        """))

    db = TestingSession()
    db.add_all([
        User(id=1, username="admin", password_hash="x", role="admin", status="active"),
        User(id=2, username="alice", password_hash="x", role="user", status="active"),
        User(id=3, username="bob", password_hash="x", role="user", status="active"),
        User(id=4, username="banned", password_hash="x", role="user", status="inactive"),
        Product(id=10, name="手机A", price=Decimal("1000.00"), stock=10, status="active"),
        Product(id=11, name="耳机B", price=Decimal("200.00"), stock=10, status="active"),
    ])
    db.commit()
    db.close()

    def override_get_db():
        s = TestingSession()
        try:
            yield s
        finally:
            s.close()

    app.dependency_overrides[get_db] = override_get_db
    with TestClient(app) as c:
        yield c, TestingSession
    app.dependency_overrides.clear()


def _auth_header(user_id: int, username: str) -> dict:
    token = create_access_token({"sub": username, "user_id": user_id})
    return {"Authorization": f"Bearer {token}"}


def test_sec02_and_sec03_access_control(client_and_db):
    client, SessionCls = client_and_db
    admin_h = _auth_header(1, "admin")
    alice_h = _auth_header(2, "alice")
    bob_h = _auth_header(3, "bob")
    banned_h = _auth_header(4, "banned")
    ghost_h = _auth_header(999, "ghost")

    # SEC-03：禁用/删除用户旧 token 立即失效
    assert client.get("/api/orders/orders/list", headers=banned_h).status_code == 403
    assert client.get("/api/orders/orders/list", headers=ghost_h).status_code == 401

    # SEC-02：普通用户不能越权访问运营接口
    for path in [
        "/api/conversations/list",
        "/api/conversations/stats/overview",
        "/api/logistics/list",
        "/api/logistics/stats/overview",
        "/api/user-behavior/browsing/list",
        "/api/user-behavior/favorites/list",
        "/api/user-behavior/search/list",
        "/api/user-behavior/stats/overview",
        "/api/dashboard/statistics",
    ]:
        assert client.get(path, headers=alice_h).status_code == 403
        assert client.get(path, headers=admin_h).status_code == 200

    # 物流按订单查询校验订单归属
    db = SessionCls()
    order = Order(id=100, user_id=2, order_no="ORD100", total_amount=Decimal("1000.00"), status="shipped")
    db.add(order)
    db.execute(text(
        "INSERT INTO logistics_tracking (id, order_id, logistics_company, tracking_number, status) "
        "VALUES (1, 100, '顺丰', 'SF123', 'in_transit')"
    ))
    db.commit()
    db.close()

    assert client.get("/api/logistics/order/100", headers=bob_h).status_code == 403
    assert client.get("/api/logistics/order/100", headers=alice_h).status_code == 200
    assert client.get("/api/logistics/order/100", headers=admin_h).status_code == 200


def test_bug01_cancel_order_blocks_payment_confirm(client_and_db):
    client, SessionCls = client_and_db
    alice_h = _auth_header(2, "alice")

    db = SessionCls()
    order = Order(id=200, user_id=2, order_no="ORD200", total_amount=Decimal("1000.00"), status="pending_payment")
    db.add(order)
    db.add(OrderItem(order_id=200, product_id=10, product_name="手机A", price=Decimal("1000.00"), quantity=2, subtotal=Decimal("2000.00")))
    db.commit()
    db.close()

    # 1. 创建待支付记录
    pay_res = client.post("/api/payments/create", headers=alice_h, json={"order_id": 200, "payment_method": "wechat"})
    assert pay_res.status_code == 200
    payment_id = pay_res.json()["data"]["id"]

    # 2. 取消订单（库存应从 10 回补到 12，且 pending 支付记录应作废）
    cancel_res = client.post("/api/orders/orders/200/cancel", headers=alice_h)
    assert cancel_res.status_code == 200

    # 3. 再次确认支付必须被拒绝
    confirm_res = client.post(f"/api/payments/{payment_id}/confirm", headers=alice_h)
    assert confirm_res.status_code == 400

    db = SessionCls()
    assert db.query(Order).filter(Order.id == 200).first().status == "cancelled"
    assert db.query(Payment).filter(Payment.id == payment_id).first().status == "failed"
    assert db.query(Product).filter(Product.id == 10).first().stock == 12
    db.close()


def test_bug02_after_sale_refund_cap_duplicate_and_partial_status(client_and_db):
    client, SessionCls = client_and_db
    admin_h = _auth_header(1, "admin")
    alice_h = _auth_header(2, "alice")

    db = SessionCls()
    db.add(Order(id=300, user_id=2, order_no="ORD300", total_amount=Decimal("1200.00"), status="delivered"))
    db.add_all([
        OrderItem(id=301, order_id=300, product_id=10, product_name="手机A", price=Decimal("1000.00"), quantity=1, subtotal=Decimal("1000.00")),
        OrderItem(id=302, order_id=300, product_id=11, product_name="耳机B", price=Decimal("200.00"), quantity=1, subtotal=Decimal("200.00")),
    ])
    db.add(Payment(
        id=300, payment_no="PAY300", order_id=300, user_id=2,
        amount=Decimal("1200.00"), payment_method="alipay", status="success", refund_amount=Decimal("0.00"),
    ))
    db.commit()
    db.close()

    # 超额退款必须被拒绝
    over_resp = client.post("/api/after-sales/apply", headers=alice_h, json={
        "order_id": 300, "order_item_id": 302, "type": "return_refund", "reason": "不喜欢", "refund_amount": 500
    })
    assert over_resp.status_code == 400

    # 正常申请部分退款（仅退耳机 200 元）
    part_resp = client.post("/api/after-sales/apply", headers=alice_h, json={
        "order_id": 300, "order_item_id": 302, "type": "return_refund", "reason": "不喜欢", "refund_amount": 200
    })
    assert part_resp.status_code == 200
    as1_id = part_resp.json()["data"]["id"]

    # 整单重复申请应被拒绝（已有商品级售后）
    whole_dup = client.post("/api/after-sales/apply", headers=alice_h, json={
        "order_id": 300, "type": "return_refund", "reason": "重复整单退", "refund_amount": 1000
    })
    assert whole_dup.status_code == 400

    # 审批并完成部分退款：订单状态不应被误改为 refunded，支付状态也不应变为 refunded
    assert client.put(f"/api/after-sales/{as1_id}/process", headers=admin_h, json={"action": "approve"}).status_code == 200
    assert client.put(f"/api/after-sales/{as1_id}/complete", headers=admin_h).status_code == 200

    db = SessionCls()
    assert db.query(Order).filter(Order.id == 300).first().status == "delivered"
    pay = db.query(Payment).filter(Payment.id == 300).first()
    assert pay.status == "success"
    assert float(pay.refund_amount) == 200.0
    db.close()

    # 再退剩余商品（手机 1000 元，留空金额由后端自动计算）
    rest_resp = client.post("/api/after-sales/apply", headers=alice_h, json={
        "order_id": 300, "order_item_id": 301, "type": "return_refund", "reason": "退剩余商品"
    })
    assert rest_resp.status_code == 200
    assert rest_resp.json()["data"]["refund_amount"] == 1000.0
    as2_id = rest_resp.json()["data"]["id"]

    assert client.put(f"/api/after-sales/{as2_id}/process", headers=admin_h, json={"action": "approve"}).status_code == 200
    assert client.put(f"/api/after-sales/{as2_id}/complete", headers=admin_h).status_code == 200

    db = SessionCls()
    assert db.query(Order).filter(Order.id == 300).first().status == "refunded"
    pay = db.query(Payment).filter(Payment.id == 300).first()
    assert pay.status == "refunded"
    assert float(pay.refund_amount) == 1200.0
    db.close()


def test_dep02_cors_uses_settings():
    assert len(settings.cors_origins_list) >= 1
    assert "http://localhost:5173" in settings.cors_origins_list


def test_admin_staff_permission_management(client_and_db):
    client, _ = client_and_db
    admin_h = _auth_header(1, "admin")
    alice_h = _auth_header(2, "alice")

    # 普通用户禁止访问人员权限管理接口
    assert client.get("/api/users/admin/list", headers=alice_h).status_code == 403
    assert client.post(
        "/api/users/admin/create",
        headers=alice_h,
        json={"username": "new_staff", "password": "password123", "nickname": "新员工", "role": "admin"},
    ).status_code == 403

    # 管理员查询列表并新增员工
    list_res = client.get("/api/users/admin/list", headers=admin_h)
    assert list_res.status_code == 200
    assert list_res.json()["data"]["total"] == 4

    create_res = client.post(
        "/api/users/admin/create",
        headers=admin_h,
        json={"username": "staff_test", "password": "password123", "nickname": "测试运营", "role": "user"},
    )
    assert create_res.status_code == 200
    staff_id = create_res.json()["data"]["id"]

    # 授予管理员权限并注销账号
    assert client.put(f"/api/users/admin/{staff_id}/role", headers=admin_h, json={"role": "admin"}).status_code == 200
    assert client.put(f"/api/users/admin/{staff_id}/status", headers=admin_h, json={"status": "inactive"}).status_code == 200

    # 禁止管理员修改自身角色或注销自己
    assert client.put("/api/users/admin/1/role", headers=admin_h, json={"role": "user"}).status_code == 400
    assert client.put("/api/users/admin/1/status", headers=admin_h, json={"status": "inactive"}).status_code == 400

