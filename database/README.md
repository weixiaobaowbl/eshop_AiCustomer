# 数据库初始化指南

## 快速开始

### 方式一：一键初始化（推荐）

**Windows:**
```bash
bash database/setup.bat
```

**Linux/Mac:**
```bash
bash database/setup.sh
```

### 方式二：手动执行

```bash
# 步骤1: 初始化表结构和基础数据
mysql -u root -p123456 < database/init_shop.sql

# 步骤2: 导入示例数据
mysql -u root -p123456 shop < database/sample_data.sql
```

## 文件说明

| 文件 | 用途 |
|------|------|
| `init_shop.sql` | 创建数据库、所有表结构、初始用户（admin + user1-8） |
| `sample_data.sql` | 示例数据（更多用户、支付、售后、对话、物流、用户行为等） |
| `setup.sh` | 一键初始化脚本（Linux/Mac） |
| `setup.bat` | 一键初始化脚本（Windows） |

## 测试账号

| 用户名 | 密码 | 角色 |
|--------|------|------|
| admin | admin123 | 管理员 |
| user1 - user8 | 123456 | 普通用户 |
| user9 - user30 | 123456 | 普通用户（需导入 sample_data.sql） |

## 数据库表结构

### 核心表
- `users` - 用户表
- `categories` - 商品分类表
- `products` - 商品表
- `addresses` - 用户地址表
- `cart_items` - 购物车项表
- `orders` - 订单表
- `order_items` - 订单项表

### 扩展表
- `payments` - 支付记录表
- `after_sales` - 售后记录表
- `customer_conversations` - 客服对话表
- `conversation_messages` - 对话消息表
- `logistics_tracking` - 物流跟踪表
- `logistics_nodes` - 物流节点表
- `user_browsing_history` - 用户浏览记录表
- `user_favorites` - 用户收藏表
- `user_search_history` - 用户搜索历史表

## 常见问题

**Q: 如何重置数据库？**
```bash
mysql -u root -p -e "DROP DATABASE IF EXISTS shop;"
mysql -u root -p < database/init_shop.sql
mysql -u root -p shop < database/sample_data.sql
```

**Q: 只需要表结构，不需要示例数据？**
```bash
mysql -u root -p < database/init_shop.sql
```

**Q: 密码哈希不正确？**

重新执行 `database/sample_data.sql` 中的密码更新部分。
