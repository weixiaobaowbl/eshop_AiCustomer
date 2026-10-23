"""
测试用户登录 API
运行方式：python test_auth_api.py
"""
import requests
import json

BASE_URL = "http://localhost:8000/api"

def test_login():
    """测试登录接口"""
    print("=" * 60)
    print("测试用户登录 API")
    print("=" * 60)

    # 测试用例 1: 正确的用户名和密码
    print("\n[测试 1] 正确的用户名和密码")
    response = requests.post(
        f"{BASE_URL}/auth/login",
        json={
            "username": "admin",
            "password": "admin123"
        }
    )
    print(f"状态码：{response.status_code}")
    print(f"响应：{json.dumps(response.json(), indent=2, ensure_ascii=False)}")

    # 测试用例 2: 错误的密码
    print("\n[测试 2] 错误的密码")
    response = requests.post(
        f"{BASE_URL}/auth/login",
        json={
            "username": "admin",
            "password": "wrongpassword"
        }
    )
    print(f"状态码：{response.status_code}")
    print(f"响应：{json.dumps(response.json(), indent=2, ensure_ascii=False)}")

    # 测试用例 3: 不存在的用户
    print("\n[测试 3] 不存在的用户")
    response = requests.post(
        f"{BASE_URL}/auth/login",
        json={
            "username": "nonexistent",
            "password": "password123"
        }
    )
    print(f"状态码：{response.status_code}")
    print(f"响应：{json.dumps(response.json(), indent=2, ensure_ascii=False)}")

    # 测试用例 4: 缺少参数
    print("\n[测试 4] 缺少参数")
    response = requests.post(
        f"{BASE_URL}/auth/login",
        json={
            "username": "admin"
        }
    )
    print(f"状态码：{response.status_code}")
    print(f"响应：{json.dumps(response.json(), indent=2, ensure_ascii=False)}")

    # 测试用例 5: 测试其他用户
    print("\n[测试 5] 测试 zhangsan 用户")
    response = requests.post(
        f"{BASE_URL}/auth/login",
        json={
            "username": "zhangsan",
            "password": "password123"
        }
    )
    print(f"状态码：{response.status_code}")
    print(f"响应：{json.dumps(response.json(), indent=2, ensure_ascii=False)}")

    print("\n" + "=" * 60)
    print("测试完成")
    print("=" * 60)


if __name__ == "__main__":
    try:
        test_login()
    except requests.exceptions.ConnectionError:
        print("\n错误：无法连接到后端服务")
        print("请确保后端服务已启动：uvicorn app.main:app --reload")
    except Exception as e:
        print(f"\n错误：{str(e)}")
