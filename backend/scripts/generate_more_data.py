#!/usr/bin/env python
# -*- coding: utf-8 -*-
"""
生成更多模拟数据用于Agent分析
目标：每个表50-150条记录
"""

import pymysql
import random
from datetime import datetime, timedelta
import string

# 数据库连接配置
DB_CONFIG = {
    'host': 'localhost',
    'user': 'root',
    'password': '123456',
    'database': 'shop',
    'charset': 'utf8mb4'
}

def get_connection():
    return pymysql.connect(**DB_CONFIG)

def generate_orders(cursor, count=63):
    """生成订单数据"""
    print(f"正在生成 {count} 条订单数据...")

    # 获取用户和商品
    cursor.execute("SELECT id FROM users WHERE role='user'")
    user_ids = [row[0] for row in cursor.fetchall()]

    cursor.execute("SELECT id, price FROM products")
    products = [(row[0], float(row[1])) for row in cursor.fetchall()]

    statuses = ['pending_payment', 'paid', 'shipped', 'delivered', 'completed', 'cancelled']
    status_weights = [0.05, 0.15, 0.2, 0.25, 0.3, 0.05]

    addresses = [
        '北京市朝阳区建国路100号',
        '上海市浦东新区陆家嘴环路1000号',
        '广州市天河区天河路385号',
        '深圳市南山区科技园南区',
        '杭州市西湖区文三路478号',
        '成都市武侯区天府大道北段1700号',
        '武汉市洪山区珞喻路1037号',
        '南京市鼓楼区中山路321号',
        '西安市雁塔区小寨东路126号',
        '重庆市渝中区解放碑民生路235号'
    ]

    orders = []
    for i in range(count):
        order_no = f"ORD{datetime.now().strftime('%Y%m%d')}{random.randint(100000, 999999)}"
        user_id = random.choice(user_ids)
        total_amount = round(random.uniform(50, 5000), 2)
        status = random.choices(statuses, weights=status_weights)[0]
        shipping_address = random.choice(addresses)

        # 生成时间（最近30天）
        days_ago = random.randint(0, 30)
        created_at = datetime.now() - timedelta(days=days_ago, hours=random.randint(0, 23), minutes=random.randint(0, 59))

        cursor.execute("""
            INSERT INTO orders (order_no, user_id, total_amount, status, shipping_address, created_at)
            VALUES (%s, %s, %s, %s, %s, %s)
        """, (order_no, user_id, total_amount, status, shipping_address, created_at))

        order_id = cursor.lastrowid

        # 生成订单商品（1-3个商品）
        num_items = random.randint(1, 3)
        selected_products = random.sample(products, num_items)

        for product_id, price in selected_products:
            quantity = random.randint(1, 3)
            item_price = round(price * random.uniform(0.8, 1.2), 2)  # 价格有些波动
            subtotal = round(item_price * quantity, 2)

            cursor.execute("""
                INSERT INTO order_items (order_id, product_id, product_name, quantity, price, subtotal)
                SELECT %s, %s, name, %s, %s, %s FROM products WHERE id = %s
            """, (order_id, product_id, quantity, item_price, subtotal, product_id))

        orders.append(order_id)

    print(f"OK - 已生成 {count} 条订单")
    return orders

def generate_payments(cursor, order_ids, count=63):
    """生成支付数据"""
    print(f"正在生成 {count} 条支付数据...")

    payment_methods = ['alipay', 'wechat', 'unionpay', 'credit_card']
    method_weights = [0.4, 0.35, 0.15, 0.1]
    statuses = ['pending', 'success', 'failed', 'refunded']
    status_weights = [0.1, 0.7, 0.1, 0.1]

    for i in range(count):
        # 获取一个订单
        cursor.execute("""
            SELECT id, user_id, total_amount, status
            FROM orders
            WHERE id NOT IN (SELECT order_id FROM payments)
            ORDER BY RAND() LIMIT 1
        """)
        order = cursor.fetchone()

        if not order:
            break

        order_id, user_id, amount, order_status = order

        payment_no = f"PAY{datetime.now().strftime('%Y%m%d')}{random.randint(100000, 999999)}"
        payment_method = random.choices(payment_methods, weights=method_weights)[0]

        # 支付状态根据订单状态调整
        if order_status == 'pending_payment':
            payment_status = 'pending'
        elif order_status == 'cancelled':
            payment_status = random.choice(['pending', 'failed'])
        else:
            payment_status = random.choices(statuses, weights=status_weights)[0]

        transaction_id = ''.join(random.choices(string.ascii_uppercase + string.digits, k=20))
        paid_at = datetime.now() - timedelta(days=random.randint(0, 30), hours=random.randint(0, 23))

        cursor.execute("""
            INSERT INTO payments (payment_no, order_id, user_id, amount, payment_method, status, transaction_id, paid_at)
            VALUES (%s, %s, %s, %s, %s, %s, %s, %s)
        """, (payment_no, order_id, user_id, amount, payment_method, payment_status, transaction_id, paid_at))

    print(f"OK 已生成支付数据")

def generate_after_sales(cursor, count=51):
    """生成售后数据"""
    print(f"正在生成 {count} 条售后数据...")

    types = ['return_refund', 'exchange', 'repair']
    type_weights = [0.5, 0.3, 0.2]

    reasons = [
        '商品质量问题',
        '与描述不符',
        '尺寸不合适',
        '收到商品破损',
        '发错商品',
        '不想要了',
        '其他原因'
    ]

    statuses = ['pending', 'processing', 'approved', 'rejected', 'completed']
    status_weights = [0.2, 0.15, 0.15, 0.1, 0.4]

    for i in range(count):
        after_sale_no = f"AFT{datetime.now().strftime('%Y%m%d')}{random.randint(100000, 999999)}"

        # 获取已完成的订单
        cursor.execute("""
            SELECT id, user_id, total_amount
            FROM orders
            WHERE status IN ('paid', 'shipped', 'delivered', 'completed')
            ORDER BY RAND() LIMIT 1
        """)
        order = cursor.fetchone()

        if not order:
            continue

        order_id, user_id, amount = order
        amount = float(amount)  # Convert Decimal to float

        after_sale_type = random.choices(types, weights=type_weights)[0]
        reason = random.choice(reasons)
        description = f"用户反馈：{reason}，订单号：{order_id}"

        refund_amount = round(amount * random.uniform(0.5, 1.0), 2) if after_sale_type == 'return_refund' else 0

        status = random.choices(statuses, weights=status_weights)[0]

        created_at = datetime.now() - timedelta(days=random.randint(0, 30), hours=random.randint(0, 23))

        cursor.execute("""
            INSERT INTO after_sales (after_sale_no, order_id, user_id, type, reason, description, refund_amount, status, created_at)
            VALUES (%s, %s, %s, %s, %s, %s, %s, %s, %s)
        """, (after_sale_no, order_id, user_id, after_sale_type, reason, description, refund_amount, status, created_at))

    print(f"OK 已生成售后数据")

def generate_logistics(cursor, count=48):
    """生成物流数据"""
    print(f"正在生成 {count} 条物流数据...")

    companies = ['顺丰速运', '圆通速递', '中通快递', '韵达快递', '申通快递']
    company_weights = [0.3, 0.25, 0.2, 0.15, 0.1]

    statuses = ['pending', 'in_transit', 'delivered']
    status_weights = [0.1, 0.3, 0.6]

    for i in range(count):
        # 获取已发货的订单
        cursor.execute("""
            SELECT id, user_id
            FROM orders
            WHERE status IN ('shipped', 'delivered', 'completed')
            AND id NOT IN (SELECT order_id FROM logistics_tracking)
            ORDER BY RAND() LIMIT 1
        """)
        order = cursor.fetchone()

        if not order:
            continue

        order_id, user_id = order

        company = random.choices(companies, weights=company_weights)[0]
        tracking_no = ''.join(random.choices(string.digits, k=12))
        status = random.choices(statuses, weights=status_weights)[0]

        estimated_delivery = datetime.now() + timedelta(days=random.randint(1, 7))

        cursor.execute("""
            INSERT INTO logistics_tracking (order_id, logistics_company, tracking_number, status, estimated_delivery)
            VALUES (%s, %s, %s, %s, %s)
        """, (order_id, company, tracking_no, status, estimated_delivery))

        logistics_id = cursor.lastrowid

        # 生成物流节点（3-6个）
        num_nodes = random.randint(3, 6)
        generate_logistics_nodes(cursor, logistics_id, num_nodes, status)

    print(f"OK 已生成物流数据")

def generate_logistics_nodes(cursor, logistics_id, count, final_status):
    """生成物流节点数据"""
    cities = ['上海', '北京', '广州', '深圳', '杭州', '成都', '武汉', '南京', '西安', '重庆']

    node_templates = [
        ('已发货', 'created'),
        ('已揽收', 'picked_up'),
        ('运输中', 'in_transit'),
        ('派件中', 'out_for_delivery'),
        ('已签收', 'delivered')
    ]

    base_time = datetime.now() - timedelta(days=random.randint(1, 5))

    for i in range(count):
        if i < len(node_templates):
            description, status = node_templates[i]
        else:
            description, status = '运输中', 'in_transit'

        location = f"{random.choice(cities)}转运中心"
        node_time = base_time + timedelta(hours=i * random.randint(4, 12))

        cursor.execute("""
            INSERT INTO logistics_nodes (logistics_id, description, status, location, node_time)
            VALUES (%s, %s, %s, %s, %s)
        """, (logistics_id, description, status, location, node_time))

def generate_user_favorites(cursor, count=39):
    """生成用户收藏数据"""
    print(f"正在生成 {count} 条收藏数据...")

    cursor.execute("SELECT id FROM users WHERE role='user'")
    user_ids = [row[0] for row in cursor.fetchall()]

    cursor.execute("SELECT id FROM products")
    product_ids = [row[0] for row in cursor.fetchall()]

    for i in range(count):
        user_id = random.choice(user_ids)
        product_id = random.choice(product_ids)

        # 避免重复
        cursor.execute("""
            SELECT id FROM user_favorites
            WHERE user_id = %s AND product_id = %s
        """, (user_id, product_id))

        if cursor.fetchone():
            continue

        created_at = datetime.now() - timedelta(days=random.randint(0, 30), hours=random.randint(0, 23))

        cursor.execute("""
            INSERT INTO user_favorites (user_id, product_id, created_at)
            VALUES (%s, %s, %s)
        """, (user_id, product_id, created_at))

    print(f"OK 已生成收藏数据")

def main():
    """主函数"""
    print("=" * 60)
    print("开始生成模拟数据...")
    print("=" * 60)

    conn = get_connection()
    cursor = conn.cursor()

    try:
        # 生成订单数据
        order_ids = generate_orders(cursor, count=63)

        # 生成支付数据
        generate_payments(cursor, order_ids, count=63)

        # 生成售后数据
        generate_after_sales(cursor, count=51)

        # 生成物流数据
        generate_logistics(cursor, count=48)

        # 生成用户收藏数据
        generate_user_favorites(cursor, count=39)

        # 提交事务
        conn.commit()

        print("\n" + "=" * 60)
        print("OK 所有数据生成完成！")
        print("=" * 60)

        # 显示统计
        print("\n数据统计：")
        cursor.execute("SELECT COUNT(*) FROM orders")
        print(f"  订单：{cursor.fetchone()[0]} 条")

        cursor.execute("SELECT COUNT(*) FROM payments")
        print(f"  支付：{cursor.fetchone()[0]} 条")

        cursor.execute("SELECT COUNT(*) FROM after_sales")
        print(f"  售后：{cursor.fetchone()[0]} 条")

        cursor.execute("SELECT COUNT(*) FROM logistics_tracking")
        print(f"  物流：{cursor.fetchone()[0]} 条")

        cursor.execute("SELECT COUNT(*) FROM logistics_nodes")
        print(f"  物流节点：{cursor.fetchone()[0]} 条")

        cursor.execute("SELECT COUNT(*) FROM user_favorites")
        print(f"  收藏：{cursor.fetchone()[0]} 条")

    except Exception as e:
        conn.rollback()
        print(f"\nERROR 生成数据时出错：{e}")
        import traceback
        traceback.print_exc()
    finally:
        cursor.close()
        conn.close()

if __name__ == '__main__':
    main()
