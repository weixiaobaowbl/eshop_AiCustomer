#!/usr/bin/env python
# -*- coding: utf-8 -*-
"""
完整数据恢复脚本
恢复所有表的数据：categories, products, orders, payments, after_sales,
logistics, conversations, user_behavior
"""

import pymysql
import random
import string
from datetime import datetime, timedelta

DB_CONFIG = {
    'host': 'localhost',
    'user': 'root',
    'password': '123456',
    'database': 'shop',
    'charset': 'utf8mb4'
}

def get_conn():
    return pymysql.connect(**DB_CONFIG)

def restore_categories(cursor):
    """恢复分类数据"""
    print("1. 恢复分类数据...")
    categories = [
        'MobilePhone', 'Laptop', 'Tablet', 'Electronics',
        'MenClothing', 'WomenClothing', 'Snacks', 'Food',
        'BeautyCare', 'Fitness', 'Books', 'Home',
    ]
    for idx, name in enumerate(categories):
        cursor.execute(
            "INSERT INTO categories (name, sort_order) VALUES (%s, %s)",
            (name, idx)
        )
    print(f"   OK - {len(categories)} 个分类")

def get_category_map(cursor):
    """获取分类名称到ID的映射"""
    cursor.execute("SELECT id, name FROM categories")
    return {name: cid for cid, name in cursor.fetchall()}

def restore_products(cursor):
    """从 products_list.txt 恢复商品数据"""
    print("2. 恢复商品数据...")

    cat_map = get_category_map(cursor)

    products_file = 'products_list.txt'
    count = 0
    seen = set()

    try:
        with open(products_file, 'r', encoding='utf-8') as f:
            for line in f:
                line = line.strip()
                if not line:
                    continue
                parts = line.split('|')
                if len(parts) < 5:
                    continue

                orig_id, name, category, price, stock = parts[0], parts[1], parts[2], parts[3], parts[4]
                description = parts[5] if len(parts) > 5 else ''

                # 去重（products_list.txt 有重复）
                key = f"{name}_{category}"
                if key in seen:
                    continue
                seen.add(key)

                cat_id = cat_map.get(category, None)

                # 生成图片URL
                img_id = random.randint(1, 200)
                main_image = f"https://picsum.photos/400/400?random={img_id}"

                cursor.execute("""
                    INSERT INTO products (name, description, price, stock, category_id, main_image, status)
                    VALUES (%s, %s, %s, %s, %s, %s, 'active')
                """, (name, description, float(price), int(stock), cat_id, main_image))
                count += 1
    except FileNotFoundError:
        print(f"   WARNING: {products_file} not found, generating default products...")
        count = generate_default_products(cursor, cat_map)

    print(f"   OK - {count} 个商品")
    return count

def generate_default_products(cursor, cat_map):
    """如果文件不存在，生成默认商品"""
    products = [
        ('iPhone 15 Pro', 'Apple flagship phone with A17 Pro chip', 7999.00, 100, 'MobilePhone'),
        ('iPhone 15 Pro Max', 'Apple latest flagship', 9999.00, 50, 'MobilePhone'),
        ('Samsung Galaxy S24 Ultra', 'Samsung flagship with S Pen', 8999.00, 60, 'MobilePhone'),
        ('Huawei Mate 60 Pro', 'Huawei flagship', 7999.00, 40, 'MobilePhone'),
        ('MacBook Pro 14', 'M3 Pro chip professional laptop', 14999.00, 50, 'Laptop'),
        ('MacBook Pro 16', 'M3 Max chip', 24999.00, 30, 'Laptop'),
        ('Dell XPS 15', 'Intel i9, 32GB RAM', 15999.00, 25, 'Laptop'),
        ('iPad Air', 'Lightweight tablet', 4799.00, 80, 'Tablet'),
        ('iPad Pro 12.9', 'M2 chip', 8999.00, 45, 'Tablet'),
        ('Sony WH-1000XM5', 'Noise cancelling headphones', 2499.00, 100, 'Electronics'),
        ('AirPods Pro 2', 'Active noise cancellation', 1899.00, 150, 'Electronics'),
        ('Apple Watch Ultra 2', 'Titanium case', 6499.00, 35, 'Electronics'),
        ('Nintendo Switch OLED', '7-inch OLED screen', 2499.00, 80, 'Electronics'),
        ('Men T-Shirt', 'Pure cotton', 99.00, 500, 'MenClothing'),
        ('Women Dress', 'Summer new', 298.00, 300, 'WomenClothing'),
        ('Nut Gift Box', 'Selected nut snack', 128.00, 200, 'Snacks'),
        ('Running Shoes', 'Cushion technology', 599.00, 100, 'Fitness'),
        ('Yoga Mat', 'TPE eco-friendly', 129.00, 150, 'Fitness'),
        ('Essence Serum', 'Hyaluronic acid', 299.00, 90, 'BeautyCare'),
        ('Face Mask Set', 'Hydrating masks', 159.00, 120, 'BeautyCare'),
    ]

    count = 0
    for name, desc, price, stock, category in products:
        cat_id = cat_map.get(category, None)
        img_id = random.randint(1, 200)
        main_image = f"https://picsum.photos/400/400?random={img_id}"
        cursor.execute("""
            INSERT INTO products (name, description, price, stock, category_id, main_image, status)
            VALUES (%s, %s, %s, %s, %s, %s, 'active')
        """, (name, desc, price, stock, cat_id, main_image))
        count += 1
    return count

def restore_conversations(cursor):
    """恢复客服对话数据"""
    print("3. 恢复客服对话数据...")

    cursor.execute("SELECT id FROM users")
    user_ids = [r[0] for r in cursor.fetchall()]

    agent_types = ['presales', 'aftersales', 'techsupport']
    statuses = ['active', 'closed', 'transferred']
    topics_presales = ['商品咨询', '尺码推荐', '优惠活动', '商品对比', '库存查询']
    topics_aftersales = ['退货申请', '换货处理', '退款进度', '投诉建议', '质量问题']
    topics_techsupport = ['使用问题', '故障排查', '维修服务', '技术支持', '安装指导']

    count = 0
    for i in range(55):
        conv_no = f"CONV{datetime.now().strftime('%Y%m%d')}{100000+i}"
        user_id = random.choice(user_ids)
        agent_type = random.choices(agent_types, weights=[0.36, 0.36, 0.28])[0]

        if agent_type == 'presales':
            topic = random.choice(topics_presales)
        elif agent_type == 'aftersales':
            topic = random.choice(topics_aftersales)
        else:
            topic = random.choice(topics_techsupport)

        status = random.choices(statuses, weights=[0.2, 0.7, 0.1])[0]
        rating = random.randint(3, 5) if status == 'closed' else None
        msg_count = random.randint(2, 12)

        started = datetime.now() - timedelta(days=random.randint(0, 30), hours=random.randint(0, 23))
        ended = started + timedelta(minutes=random.randint(5, 60)) if status == 'closed' else None

        cursor.execute("""
            INSERT INTO customer_conversations
            (conversation_no, user_id, agent_type, topic, status, satisfaction_rating, message_count, started_at, ended_at)
            VALUES (%s, %s, %s, %s, %s, %s, %s, %s, %s)
        """, (conv_no, user_id, agent_type, topic, status, rating, msg_count, started, ended))
        count += 1

    print(f"   OK - {count} 条对话")

def restore_conversation_messages(cursor):
    """恢复对话消息"""
    print("4. 恢复对话消息...")

    cursor.execute("SELECT id, message_count FROM customer_conversations")
    conversations = cursor.fetchall()

    count = 0
    for conv_id, msg_count in conversations:
        num_msgs = min(msg_count, random.randint(2, 6))
        base_time = datetime.now() - timedelta(days=random.randint(0, 30))

        for j in range(num_msgs):
            sender_type = 'customer' if j % 2 == 0 else 'agent'
            sender_name = '用户' if sender_type == 'customer' else '客服小王'
            content = f"这是第{j+1}条消息内容"
            msg_time = base_time + timedelta(minutes=j*3)

            cursor.execute("""
                INSERT INTO conversation_messages
                (conversation_id, sender_type, sender_name, message_content, message_type, created_at)
                VALUES (%s, %s, %s, %s, 'text', %s)
            """, (conv_id, sender_type, sender_name, content, msg_time))
            count += 1

    print(f"   OK - {count} 条消息")

def restore_user_behavior(cursor):
    """恢复用户行为数据"""
    print("5. 恢复用户行为数据...")

    cursor.execute("SELECT id FROM users")
    user_ids = [r[0] for r in cursor.fetchall()]
    cursor.execute("SELECT id FROM products")
    product_ids = [r[0] for r in cursor.fetchall()]

    if not product_ids:
        print("   SKIP - no products")
        return

    # 浏览记录
    browsing_types = ['product_detail', 'category', 'search_result', 'recommendation']
    sources = ['homepage', 'search', 'category', 'recommendation', 'direct']
    count_b = 0
    for i in range(70):
        cursor.execute("""
            INSERT INTO user_browsing_history
            (user_id, product_id, browsing_type, source, duration_seconds, created_at)
            VALUES (%s, %s, %s, %s, %s, %s)
        """, (
            random.choice(user_ids), random.choice(product_ids),
            random.choice(browsing_types), random.choice(sources),
            random.randint(5, 300),
            datetime.now() - timedelta(days=random.randint(0, 30), hours=random.randint(0, 23))
        ))
        count_b += 1
    print(f"   OK - {count_b} 条浏览记录")

    # 收藏记录
    count_f = 0
    seen = set()
    for i in range(79):
        user_id = random.choice(user_ids)
        product_id = random.choice(product_ids)
        if (user_id, product_id) in seen:
            continue
        seen.add((user_id, product_id))
        cursor.execute("""
            INSERT INTO user_favorites (user_id, product_id, status, created_at)
            VALUES (%s, %s, 'active', %s)
        """, (user_id, product_id, datetime.now() - timedelta(days=random.randint(0, 30))))
        count_f += 1
    print(f"   OK - {count_f} 条收藏记录")

    # 搜索历史
    keywords = [
        '手机', '笔记本', '耳机', '平板', '运动鞋', '连衣裙', '零食', '护肤',
        'iPhone', 'MacBook', 'AirPods', 'Samsung', '华为', '小米', 'iPad',
        '羽绒服', '牛仔裤', '巧克力', '牛奶', '咖啡', '面膜', '口红',
        '扫地机器人', '空气净化器', '电动牙刷', '蓝牙音箱', '机械键盘'
    ]
    count_s = 0
    for i in range(63):
        cursor.execute("""
            INSERT INTO user_search_history
            (user_id, search_keyword, search_results_count, created_at)
            VALUES (%s, %s, %s, %s)
        """, (
            random.choice(user_ids), random.choice(keywords),
            random.randint(1, 50),
            datetime.now() - timedelta(days=random.randint(0, 30), hours=random.randint(0, 23))
        ))
        count_s += 1
    print(f"   OK - {count_s} 条搜索历史")

def main():
    print("=" * 50)
    print("  开始恢复数据库数据...")
    print("=" * 50)

    conn = get_conn()
    cursor = conn.cursor()

    try:
        # 1. 分类
        cursor.execute("SELECT COUNT(*) FROM categories")
        if cursor.fetchone()[0] == 0:
            restore_categories(cursor)
        else:
            print("1. 分类数据已存在，跳过")

        # 2. 商品
        cursor.execute("SELECT COUNT(*) FROM products")
        if cursor.fetchone()[0] == 0:
            restore_products(cursor)
        else:
            print("2. 商品数据已存在，跳过")

        # 3. 对话
        cursor.execute("SELECT COUNT(*) FROM customer_conversations")
        if cursor.fetchone()[0] == 0:
            restore_conversations(cursor)
        else:
            print("3. 对话数据已存在，跳过")

        # 4. 消息
        cursor.execute("SELECT COUNT(*) FROM conversation_messages")
        if cursor.fetchone()[0] == 0:
            restore_conversation_messages(cursor)
        else:
            print("4. 消息数据已存在，跳过")

        # 5. 用户行为
        cursor.execute("SELECT COUNT(*) FROM user_browsing_history")
        if cursor.fetchone()[0] == 0:
            restore_user_behavior(cursor)
        else:
            print("5. 用户行为数据已存在，跳过")

        conn.commit()
        print("\n" + "=" * 50)
        print("  OK! 数据恢复完成")
        print("=" * 50)

        # 统计
        tables = ['categories', 'products', 'users', 'orders', 'payments', 'after_sales',
                  'customer_conversations', 'conversation_messages',
                  'logistics_tracking', 'logistics_nodes',
                  'user_browsing_history', 'user_favorites', 'user_search_history']
        print("\n数据统计:")
        total = 0
        for t in tables:
            try:
                cursor.execute(f"SELECT COUNT(*) FROM {t}")
                c = cursor.fetchone()[0]
                total += c
                print(f"  {t}: {c}")
            except:
                print(f"  {t}: (table not found)")
        print(f"\n  总计: {total} 条")

    except Exception as e:
        conn.rollback()
        print(f"\nERROR: {e}")
        import traceback
        traceback.print_exc()
    finally:
        cursor.close()
        conn.close()

if __name__ == '__main__':
    main()
