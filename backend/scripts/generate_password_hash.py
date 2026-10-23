"""
生成用户密码哈希 - 直接使用 bcrypt
"""
import bcrypt

# 生成密码哈希
passwords = {
    "admin": "admin123",
    "zhangsan": "password123",
    "lisi": "password123",
    "wangwu": "password123"
}

print("=" * 60)
print("用户密码哈希")
print("=" * 60)

for username, password in passwords.items():
    # 将密码转换为字节
    password_bytes = password.encode('utf-8')
    # 生成盐值
    salt = bcrypt.gensalt()
    # 生成哈希
    hashed = bcrypt.hashpw(password_bytes, salt)
    hashed_str = hashed.decode('utf-8')

    print(f"\n用户名：{username}")
    print(f"密码：{password}")
    print(f"哈希：{hashed_str}")

print("\n" + "=" * 60)
print("SQL 更新语句：")
print("=" * 60)

for username, password in passwords.items():
    password_bytes = password.encode('utf-8')
    salt = bcrypt.gensalt()
    hashed = bcrypt.hashpw(password_bytes, salt)
    hashed_str = hashed.decode('utf-8')

    print(f"\nUPDATE users SET password_hash = '{hashed_str}' WHERE username = '{username}';")

print("\n" + "=" * 60)
print("验证密码示例：")
print("=" * 60)

# 验证示例
test_password = "admin123"
test_hash = bcrypt.hashpw(test_password.encode('utf-8'), bcrypt.gensalt()).decode('utf-8')
is_valid = bcrypt.checkpw(test_password.encode('utf-8'), test_hash.encode('utf-8'))
print(f"\n密码：{test_password}")
print(f"哈希：{test_hash}")
print(f"验证结果：{is_valid}")
