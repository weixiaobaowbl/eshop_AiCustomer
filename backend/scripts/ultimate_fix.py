#!/usr/bin/env python
# -*- coding: utf-8 -*-
"""
终极数据清理修复脚本
综合两个审计代理的发现，修复所有数据质量问题
"""

import pymysql
import random
from datetime import datetime, timedelta

DB_CONFIG = {
    'host': 'localhost',
    'user': 'root',
    'password': '123456',
    'database': 'shop',
    'charset': 'utf8mb4'
}

def main():
    conn = pymysql.connect(**DB_CONFIG)
    cursor = conn.cursor()

    print("="*60)
    print("  终极数据清理修复")
    print("="*60)

    # ====== 1. 修复商品分类 ======
    print("\n【1】修复商品分类")
    # 书籍 → Books(11)
    cursor.execute("UPDATE products SET category_id = 11 WHERE id IN (12, 13, 14, 15) AND category_id IS NULL")
    print(f"  书籍 → Books: {cursor.rowcount} 条")

    # 瑜伽垫 → Fitness(10)
    cursor.execute("UPDATE products SET category_id = 10 WHERE name = '瑜伽垫' AND category_id != 10")
    print(f"  瑜伽垫 → Fitness: {cursor.rowcount} 条")

    # 登山背包 → Fitness(10)
    cursor.execute("UPDATE products SET category_id = 10 WHERE name = '登山背包' AND category_id != 10")
    print(f"  登山背包 → Fitness: {cursor.rowcount} 条")

    # 智能手环 → Electronics(4)
    cursor.execute("UPDATE products SET category_id = 4 WHERE name = '智能手环' AND category_id != 4")
    print(f"  智能手环 → Electronics: {cursor.rowcount} 条")

    # 跑步鞋 → Fitness(10)
    cursor.execute("UPDATE products SET category_id = 10 WHERE name = '跑步鞋' AND category_id != 10")
    print(f"  跑步鞋 → Fitness: {cursor.rowcount} 条")

    # 有机牛奶 → Food(8)
    cursor.execute("UPDATE products SET category_id = 8 WHERE name = '有机牛奶' AND category_id != 8")
    print(f"  有机牛奶 → Food: {cursor.rowcount} 条")

    # 咖啡机 → Home(12)
    cursor.execute("UPDATE products SET category_id = 12 WHERE name = '咖啡机' AND category_id != 12")
    print(f"  咖啡机 → Home: {cursor.rowcount} 条")

    # ====== 2. 修复订单状态 paid → shipped (已支付=已发货) ======
    print("\n【2】修复订单状态")
    cursor.execute("UPDATE orders SET status = 'shipped' WHERE status = 'paid'")
    print(f"  paid → shipped: {cursor.rowcount} 条")

    # ====== 3. 重新计算订单总金额 ======
    print("\n【3】重新计算订单总金额")
    cursor.execute("""UPDATE orders o SET total_amount = (
       SELECT COALESCE(SUM(oi.subtotal), 0) FROM order_items oi WHERE oi.order_id = o.id
    )""")
    print(f"  已重新计算 {cursor.rowcount} 条订单金额")

    # ====== 4. 补充订单缺失的 payment_method 和 paid_at ======
    print("\n【4】补充订单支付信息")
    methods = ['alipay', 'wechat', 'unionpay', 'credit_card']
    method_weights = [0.4, 0.35, 0.15, 0.1]

    cursor.execute("""SELECT id, status, created_at FROM orders
       WHERE (payment_method IS NULL OR paid_at IS NULL)
       AND status IN ('paid','shipped','delivered','completed')""")
    orders_to_fix = cursor.fetchall()

    fixed = 0
    for oid, status, created_at in orders_to_fix:
        method = random.choices(methods, weights=method_weights)[0]
        base_time = created_at or datetime.now()
        paid_at = base_time + timedelta(hours=random.randint(1, 48))

        cursor.execute("""UPDATE orders SET payment_method = %s, paid_at = %s
           WHERE id = %s""", (method, paid_at, oid))
        fixed += 1
    print(f"  已修复 {fixed} 条订单的支付信息")

    # ====== 5. 修复 payments 状态与 paid_at 不一致 ======
    print("\n【5】修复支付记录 paid_at 不一致")
    # pending + paid_at → 清除 paid_at
    cursor.execute("UPDATE payments SET paid_at = NULL WHERE status = 'pending' AND paid_at IS NOT NULL")
    print(f"  pending清除paid_at: {cursor.rowcount} 条")

    # failed + paid_at → 清除 paid_at
    cursor.execute("UPDATE payments SET paid_at = NULL WHERE status = 'failed' AND paid_at IS NOT NULL")
    print(f"  failed清除paid_at: {cursor.rowcount} 条")

    # 修复订单完成但支付failed的情况
    cursor.execute("""UPDATE payments p JOIN orders o ON p.order_id = o.id
       SET p.status = 'success'
       WHERE o.status IN ('completed','delivered','shipped') AND p.status = 'failed'""")
    print(f"  订单已完成但支付failed→success: {cursor.rowcount} 条")

    # ====== 6. 修复物流与订单状态矛盾 ======
    print("\n【6】修复物流-订单状态矛盾")
    # 订单completed但物流pending → delivered
    cursor.execute("""UPDATE logistics_tracking lt JOIN orders o ON lt.order_id = o.id
       SET lt.status = 'delivered'
       WHERE o.status = 'completed' AND lt.status = 'pending'""")
    print(f"  订单完成物流pending→delivered: {cursor.rowcount} 条")

    # 订单completed但物流in_transit → delivered
    cursor.execute("""UPDATE logistics_tracking lt JOIN orders o ON lt.order_id = o.id
       SET lt.status = 'delivered'
       WHERE o.status = 'completed' AND lt.status = 'in_transit'""")
    print(f"  订单完成物流in_transit→delivered: {cursor.rowcount} 条")

    # ====== 7. 修复对话 message_count ======
    print("\n【7】修复对话消息计数")
    cursor.execute("""UPDATE customer_conversations c SET message_count = (
       SELECT COUNT(*) FROM conversation_messages m WHERE m.conversation_id = c.id
    )""")
    print(f"  已更新 {cursor.rowcount} 条对话的 message_count")

    # ====== 8. 修复 after_sales type ======
    print("\n【8】统一售后类型")
    cursor.execute("UPDATE after_sales SET type = 'return' WHERE type = 'return_refund'")
    print(f"  return_refund → return: {cursor.rowcount} 条")

    # ====== 9. 修复售后处理时间 ======
    print("\n【9】补充售后时间戳")
    cursor.execute("""SELECT id, created_at, status FROM after_sales
       WHERE processed_at IS NULL AND status IN ('processing','approved','rejected','completed')""")
    as_list = cursor.fetchall()
    fixed = 0
    for aid, created_at, status in as_list:
        if created_at:
            processed_at = created_at + timedelta(days=random.randint(1, 5))
            cursor.execute("UPDATE after_sales SET processed_at = %s WHERE id = %s", (processed_at, aid))
            fixed += 1
    print(f"  已修复 {fixed} 条 processed_at")

    # ====== 提交 ======
    conn.commit()
    print("\n" + "="*60)
    print("  OK! 所有修复完成")
    print("="*60)

    # 最终验证
    print("\n最终验证:")

    cursor.execute("SELECT COUNT(*) FROM products WHERE category_id IS NULL")
    print(f"  商品缺分类: {cursor.fetchone()[0]} 条")

    cursor.execute("SELECT COUNT(*) FROM orders WHERE status = 'paid'")
    print(f"  订单status=paid: {cursor.fetchone()[0]} 条")

    cursor.execute("""SELECT COUNT(*) FROM orders o
       WHERE total_amount != (SELECT COALESCE(SUM(oi.subtotal),0) FROM order_items oi WHERE oi.order_id=o.id)""")
    print(f"  订单金额不匹配: {cursor.fetchone()[0]} 条")

    cursor.execute("SELECT COUNT(*) FROM orders WHERE payment_method IS NULL AND status IN ('paid','shipped','delivered','completed')")
    print(f"  订单缺payment_method: {cursor.fetchone()[0]} 条")

    cursor.execute("SELECT COUNT(*) FROM payments WHERE (status='pending' OR status='failed') AND paid_at IS NOT NULL")
    print(f"  支付pending/failed但有paid_at: {cursor.fetchone()[0]} 条")

    cursor.execute("""SELECT COUNT(*) FROM logistics_tracking lt JOIN orders o ON lt.order_id=o.id
       WHERE o.status='completed' AND lt.status IN ('pending','in_transit')""")
    print(f"  物流-订单状态矛盾: {cursor.fetchone()[0]} 条")

    cursor.execute("""SELECT COUNT(*) FROM customer_conversations c
       WHERE message_count != (SELECT COUNT(*) FROM conversation_messages m WHERE m.conversation_id=c.id)""")
    print(f"  对话message_count不匹配: {cursor.fetchone()[0]} 条")

    cursor.execute("SELECT COUNT(*) FROM after_sales WHERE type = 'return_refund'")
    print(f"  售后type=return_refund: {cursor.fetchone()[0]} 条")

    cursor.close()
    conn.close()

if __name__ == '__main__':
    main()
