"""
用户注册 API 测试
"""
import requests
import json
import time

BASE_URL = "http://localhost:8000/api/auth"

# 使用时间戳生成唯一的用户名
timestamp = int(time.time())

def test_register_success():
    """测试正常注册（仅提供必填项）"""
    print(f"测试 1: 正常注册（仅提供必填项）- testuser_{timestamp}")
    response = requests.post(f"{BASE_URL}/register", json={
        "username": f"testuser_{timestamp}",
        "password": "test123"
    })
    print(f"状态码: {response.status_code}")
    print(f"响应: {json.dumps(response.json(), ensure_ascii=False, indent=2)}")
    assert response.status_code == 200
    print("[OK] 通过\n")

def test_register_with_all_info():
    """测试正常注册（提供所有信息）"""
    print(f"测试 2: 正常注册（提供所有信息）- testuser2_{timestamp}")
    response = requests.post(f"{BASE_URL}/register", json={
        "username": f"testuser2_{timestamp}",
        "password": "test123",
        "email": f"testuser2_{timestamp}@example.com",
        "phone": "13800138002",
        "nickname": "测试用户 2"
    })
    print(f"状态码: {response.status_code}")
    print(f"响应: {json.dumps(response.json(), ensure_ascii=False, indent=2)}")
    assert response.status_code == 200
    print("[OK] 通过\n")

def test_register_duplicate_username():
    """测试用户名已存在"""
    print("测试 3: 用户名已存在")
    response = requests.post(f"{BASE_URL}/register", json={
        "username": "admin",
        "password": "test123"
    })
    print(f"状态码: {response.status_code}")
    print(f"响应: {response.json()}")
    assert response.status_code == 400
    assert "用户名已存在" in response.json()["detail"]
    print("[OK] 通过\n")

def test_register_duplicate_email():
    """测试邮箱已被使用"""
    print("测试 4: 邮箱已被使用")
    response = requests.post(f"{BASE_URL}/register", json={
        "username": "testuser3",
        "password": "test123",
        "email": "admin@example.com"
    })
    print(f"状态码: {response.status_code}")
    print(f"响应: {response.json()}")
    assert response.status_code == 400
    assert "邮箱已被使用" in response.json()["detail"]
    print("[OK] 通过\n")

def test_register_login():
    """测试注册后可以登录"""
    print(f"测试 5: 注册后可以登录 - testuser4_{timestamp}")
    # 先注册
    register_response = requests.post(f"{BASE_URL}/register", json={
        "username": f"testuser4_{timestamp}",
        "password": "test123"
    })
    assert register_response.status_code == 200
    print("注册成功")

    # 再登录
    login_response = requests.post(f"{BASE_URL}/login", json={
        "username": f"testuser4_{timestamp}",
        "password": "test123"
    })
    print(f"登录状态码: {login_response.status_code}")
    assert login_response.status_code == 200
    assert "token" in login_response.json()["data"]
    print("[OK] 通过\n")

if __name__ == "__main__":
    print("=" * 50)
    print("用户注册 API 测试")
    print("=" * 50 + "\n")

    test_register_success()
    test_register_with_all_info()
    test_register_duplicate_username()
    test_register_duplicate_email()
    test_register_login()

    print("=" * 50)
    print("所有测试通过！")
    print("=" * 50)
