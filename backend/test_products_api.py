"""
商品管理 API 测试
"""
import requests
import json

BASE_URL = "http://localhost:8000/api"

def login_admin():
    """登录管理员获取 token"""
    response = requests.post(f"{BASE_URL}/auth/login", json={
        "username": "admin",
        "password": "admin123"
    })
    assert response.status_code == 200
    return response.json()["data"]["token"]

def test_get_products():
    """测试获取商品列表"""
    print("测试 1: 获取商品列表")
    response = requests.get(f"{BASE_URL}/products/list")
    print(f"状态码: {response.status_code}")
    print(f"响应: {json.dumps(response.json(), ensure_ascii=False, indent=2)}")
    assert response.status_code == 200
    data = response.json()["data"]
    assert "list" in data
    assert "total" in data
    print("[OK] 通过\n")

def test_get_products_with_pagination():
    """测试分页获取商品"""
    print("测试 2: 分页获取商品")
    response = requests.get(f"{BASE_URL}/products/list", params={
        "page": 1,
        "pageSize": 2
    })
    print(f"状态码: {response.status_code}")
    data = response.json()["data"]
    print(f"总数: {data['total']}, 当前页数量: {len(data['list'])}")
    assert response.status_code == 200
    assert len(data["list"]) <= 2
    print("[OK] 通过\n")

def test_get_product_detail():
    """测试获取商品详情"""
    print("测试 3: 获取商品详情")
    # 先获取商品列表
    list_response = requests.get(f"{BASE_URL}/products/list")
    products = list_response.json()["data"]["list"]
    if len(products) == 0:
        print("跳过：没有商品")
        return

    product_id = products[0]["id"]
    response = requests.get(f"{BASE_URL}/products/{product_id}")
    print(f"状态码: {response.status_code}")
    print(f"商品名称: {response.json()['data']['name']}")
    assert response.status_code == 200
    print("[OK] 通过\n")

def test_get_categories():
    """测试获取分类列表"""
    print("测试 4: 获取分类列表")
    response = requests.get(f"{BASE_URL}/products/categories/all")
    print(f"状态码: {response.status_code}")
    print(f"响应: {json.dumps(response.json(), ensure_ascii=False, indent=2)}")
    assert response.status_code == 200
    print("[OK] 通过\n")

def test_create_product():
    """测试创建商品（管理员）"""
    print("测试 5: 创建商品（管理员）")
    token = login_admin()
    headers = {"Authorization": f"Bearer {token}"}

    response = requests.post(f"{BASE_URL}/products/", headers=headers, json={
        "name": "测试商品",
        "description": "这是一个测试商品",
        "price": 99.99,
        "stock": 100,
        "category_id": 1,
        "status": "active"
    })
    print(f"状态码: {response.status_code}")
    print(f"响应: {json.dumps(response.json(), ensure_ascii=False, indent=2)}")
    assert response.status_code == 200
    print("[OK] 通过\n")
    return response.json()["data"]["id"]

def test_update_product():
    """测试更新商品（管理员）"""
    print("测试 6: 更新商品（管理员）")
    token = login_admin()
    headers = {"Authorization": f"Bearer {token}"}

    # 先创建一个商品
    create_response = requests.post(f"{BASE_URL}/products/", headers=headers, json={
        "name": "待更新商品",
        "price": 50.0,
        "stock": 50,
        "status": "active"
    })
    product_id = create_response.json()["data"]["id"]

    # 更新商品
    response = requests.put(f"{BASE_URL}/products/{product_id}", headers=headers, json={
        "name": "已更新商品",
        "price": 75.0
    })
    print(f"状态码: {response.status_code}")
    print(f"响应: {json.dumps(response.json(), ensure_ascii=False, indent=2)}")
    assert response.status_code == 200
    assert response.json()["data"]["name"] == "已更新商品"
    print("[OK] 通过\n")

def test_delete_product():
    """测试删除商品（管理员）"""
    print("测试 7: 删除商品（管理员）")
    token = login_admin()
    headers = {"Authorization": f"Bearer {token}"}

    # 先创建一个商品
    create_response = requests.post(f"{BASE_URL}/products/", headers=headers, json={
        "name": "待删除商品",
        "price": 30.0,
        "stock": 30,
        "status": "active"
    })
    product_id = create_response.json()["data"]["id"]

    # 删除商品
    response = requests.delete(f"{BASE_URL}/products/{product_id}", headers=headers)
    print(f"状态码: {response.status_code}")
    print(f"响应: {response.json()}")
    assert response.status_code == 200
    print("[OK] 通过\n")

def test_permission():
    """测试权限控制"""
    print("测试 8: 权限测试 - 普通用户无法创建商品")
    # 登录普通用户
    login_response = requests.post(f"{BASE_URL}/auth/login", json={
        "username": "zhangsan",
        "password": "password123"
    })
    token = login_response.json()["data"]["token"]
    headers = {"Authorization": f"Bearer {token}"}

    # 尝试创建商品
    response = requests.post(f"{BASE_URL}/products/", headers=headers, json={
        "name": "非法商品",
        "price": 10.0,
        "stock": 10,
        "status": "active"
    })
    print(f"状态码: {response.status_code}")
    assert response.status_code == 403
    print("[OK] 通过\n")

if __name__ == "__main__":
    print("=" * 50)
    print("商品管理 API 测试")
    print("=" * 50 + "\n")

    test_get_products()
    test_get_products_with_pagination()
    test_get_product_detail()
    test_get_categories()
    test_create_product()
    test_update_product()
    test_delete_product()
    test_permission()

    print("=" * 50)
    print("所有测试通过！")
    print("=" * 50)
