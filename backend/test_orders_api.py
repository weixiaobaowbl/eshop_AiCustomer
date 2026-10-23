"""
订单管理 API 测试
"""
import requests
import json

BASE_URL = "http://localhost:8000/api"

def login_user(username, password):
    """登录用户获取 token"""
    response = requests.post(f"{BASE_URL}/auth/login", json={
        "username": username,
        "password": password
    })
    assert response.status_code == 200
    return response.json()["data"]["token"]

def test_add_to_cart():
    """测试添加商品到购物车"""
    print("测试 1: 添加商品到购物车")
    token = login_user("zhangsan", "password123")
    headers = {"Authorization": f"Bearer {token}"}

    response = requests.post(f"{BASE_URL}/orders/cart/add", headers=headers, json={
        "product_id": 1,
        "quantity": 2
    })
    print(f"状态码: {response.status_code}")
    print(f"响应: {response.json()}")
    assert response.status_code == 200
    print("[OK] 通过\n")

def test_get_cart():
    """测试获取购物车"""
    print("测试 2: 获取购物车")
    token = login_user("zhangsan", "password123")
    headers = {"Authorization": f"Bearer {token}"}

    response = requests.get(f"{BASE_URL}/orders/cart/list", headers=headers)
    print(f"状态码: {response.status_code}")
    data = response.json()["data"]
    print(f"购物车商品数量: {len(data['items'])}, 总金额: {data['total_amount']}")
    assert response.status_code == 200
    assert "items" in data
    assert "total_amount" in data
    print("[OK] 通过\n")

def test_update_cart():
    """测试更新购物车商品数量"""
    print("测试 3: 更新购物车商品数量")
    token = login_user("zhangsan", "password123")
    headers = {"Authorization": f"Bearer {token}"}

    # 先获取购物车
    cart_response = requests.get(f"{BASE_URL}/orders/cart/list", headers=headers)
    cart_items = cart_response.json()["data"]["items"]
    if len(cart_items) == 0:
        print("跳过：购物车为空")
        return

    cart_item_id = cart_items[0]["id"]
    response = requests.put(f"{BASE_URL}/orders/cart/{cart_item_id}", headers=headers, json={
        "quantity": 3
    })
    print(f"状态码: {response.status_code}")
    assert response.status_code == 200
    print("[OK] 通过\n")

def test_get_addresses():
    """测试获取地址列表"""
    print("测试 4: 获取地址列表")
    token = login_user("zhangsan", "password123")
    headers = {"Authorization": f"Bearer {token}"}

    response = requests.get(f"{BASE_URL}/orders/addresses", headers=headers)
    print(f"状态码: {response.status_code}")
    data = response.json()["data"]
    print(f"地址数量: {len(data)}")
    assert response.status_code == 200
    print("[OK] 通过\n")
    return data[0]["id"] if data else None

def test_create_order(address_id):
    """测试创建订单"""
    print("测试 5: 创建订单")
    token = login_user("zhangsan", "password123")
    headers = {"Authorization": f"Bearer {token}"}

    if not address_id:
        print("跳过：没有可用地址")
        return None

    response = requests.post(f"{BASE_URL}/orders/checkout", headers=headers, json={
        "address_id": address_id,
        "remark": "测试订单"
    })
    print(f"状态码: {response.status_code}")
    data = response.json()["data"]
    print(f"订单号: {data.get('order_no')}, 总金额: {data.get('total_amount')}")
    assert response.status_code == 200
    print("[OK] 通过\n")
    return data.get("id")

def test_get_orders():
    """测试获取订单列表"""
    print("测试 6: 获取订单列表")
    token = login_user("zhangsan", "password123")
    headers = {"Authorization": f"Bearer {token}"}

    response = requests.get(f"{BASE_URL}/orders/orders/list", headers=headers, params={
        "page": 1,
        "pageSize": 10
    })
    print(f"状态码: {response.status_code}")
    data = response.json()["data"]
    print(f"订单总数: {data['total']}, 当前页数量: {len(data['list'])}")
    assert response.status_code == 200
    print("[OK] 通过\n")
    return data["list"][0]["id"] if data["list"] else None

def test_get_order_detail(order_id):
    """测试获取订单详情"""
    print("测试 7: 获取订单详情")
    if not order_id:
        print("跳过：没有订单")
        return

    token = login_user("zhangsan", "password123")
    headers = {"Authorization": f"Bearer {token}"}

    response = requests.get(f"{BASE_URL}/orders/orders/{order_id}", headers=headers)
    print(f"状态码: {response.status_code}")
    data = response.json()["data"]
    print(f"订单号: {data['order_no']}, 状态: {data['status']}, 商品数量: {len(data['items'])}")
    assert response.status_code == 200
    print("[OK] 通过\n")

def test_cancel_order(order_id):
    """测试取消订单"""
    print("测试 8: 取消订单")
    if not order_id:
        print("跳过：没有订单")
        return

    token = login_user("zhangsan", "password123")
    headers = {"Authorization": f"Bearer {token}"}

    response = requests.post(f"{BASE_URL}/orders/orders/{order_id}/cancel", headers=headers)
    print(f"状态码: {response.status_code}")
    print(f"响应: {response.json()}")
    assert response.status_code == 200
    print("[OK] 通过\n")

def test_admin_update_status(order_id):
    """测试管理员更新订单状态"""
    print("测试 9: 管理员更新订单状态")
    if not order_id:
        print("跳过：没有订单")
        return

    token = login_user("admin", "admin123")
    headers = {"Authorization": f"Bearer {token}"}

    response = requests.put(f"{BASE_URL}/orders/orders/{order_id}/status", headers=headers, json={
        "status": "paid"
    })
    print(f"状态码: {response.status_code}")
    data = response.json()["data"]
    print(f"订单状态: {data['status']}")
    assert response.status_code == 200
    print("[OK] 通过\n")

if __name__ == "__main__":
    print("=" * 50)
    print("订单管理 API 测试")
    print("=" * 50 + "\n")

    test_add_to_cart()
    test_get_cart()
    test_update_cart()
    address_id = test_get_addresses()
    order_id = test_create_order(address_id)
    test_get_orders()
    test_get_order_detail(order_id)
    test_cancel_order(order_id)
    test_admin_update_status(order_id)

    print("=" * 50)
    print("所有测试通过！")
    print("=" * 50)
