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

# 步骤1: 初始化表结构
echo "步骤 1/2: 初始化数据库表结构..."
echo "Step 1/2: Initializing database schema..."
mysql -u "$DB_USER" -p"$DB_PASS" < database/init_shop.sql
echo "✓ 表结构创建完成"
echo ""

# 步骤2: 导入示例数据
echo "步骤 2/2: 导入示例数据..."
echo "Step 2/2: Importing sample data..."

if [ -f "database/sample_data.sql" ]; then
    echo "  导入 sample_data.sql..."
    mysql -u "$DB_USER" -p"$DB_PASS" "$DB_NAME" < "database/sample_data.sql"
else
    echo "  跳过示例数据 (文件不存在)"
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
