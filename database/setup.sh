#!/bin/bash
# =====================================================
# 电商平台数据库一键初始化脚本 (Linux/Mac)
# E-Commerce Platform Database Setup Script
# =====================================================

set -e

# 配置
DB_USER="root"
DB_PASS="123456"
DB_NAME="shop"

echo "========================================"
echo "  电商平台数据库初始化"
echo "  E-Commerce Database Setup"
echo "========================================"
echo ""

# 检查 MySQL 是否可用
if ! command -v mysql &> /dev/null; then
    echo "错误: 未找到 mysql 命令，请确保已安装 MySQL 客户端"
    echo "Error: mysql command not found. Please install MySQL client."
    exit 1
fi

# 步骤1: 初始化并导入数据库
if [ -f "database/shop.sql" ]; then
    echo "步骤 1/1: 导入完整数据库脚本 database/shop.sql..."
    mysql -u "$DB_USER" -p"$DB_PASS" --default-character-set=utf8mb4 < "database/shop.sql"
    echo "✓ 完整数据库导入完成"
else
    echo "步骤 1/2: 初始化数据库表结构..."
    mysql -u "$DB_USER" -p"$DB_PASS" --default-character-set=utf8mb4 < database/init_shop.sql
    echo "✓ 表结构创建完成"
fi

echo ""
echo "========================================"
echo "  ✓ 数据库初始化完成！"
echo "  ✓ Database Setup Complete!"
echo "========================================"
echo ""
echo "测试账号:"
echo "  Admin: admin / admin123"
echo "  Users: user1-user8 / 123456"
echo ""
