#!/usr/bin/env python
# -*- coding: utf-8 -*-
"""
数据库脏数据清理脚本
清理测试数据、修复分类错误、修复跨表一致性
"""

import pymysql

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
    print("  开始清理脏数据...")
    print("="*60)

    # ====== 1. 删除测试/脏数据商品 ======
    print("\n【1】删除测试/脏数据商品")

    # 查看要删除的商品
    cursor.execute("""SELECT id, name, category_id, price FROM products
       WHERE name IN ('已更新商品', '测试商品')""")
    dirty = cursor.fetchall()
    if dirty:
        print(f"  找到 {len(dirty)} 条脏数据:")
        for r in dirty:
            print(f"    ID {r[0]}: {r[1]}")

    # 先清理引用这些商品的订单项
    cursor.execute("""SELECT id FROM products WHERE name IN ('已更新商品', '测试商品')""")
    dirty_ids = [r[0] for r in cursor.fetchall()]
    if dirty_ids:
        cursor.execute(f"""DELETE FROM order_items
           WHERE product_id IN ({','.join(map(str, dirty_ids))})""")
        print(f"  已删除 {cursor.rowcount} 条关联订单项")

        # 删除脏数据商品
        cursor.execute(f"""DELETE FROM products
           WHERE id IN ({','.join(map(str, dirty_ids))})""")
        print(f"  已删除 {cursor.rowcount} 条脏数据商品")
    else:
        print("  无脏数据")

    # ====== 2. 修复商品分类错误 ======
    print("\n【2】修复商品分类错误")

    # 获取正确的分类ID
    cursor.execute("SELECT id, name FROM categories")
    cat_map = {name: cid for cid, name in cursor.fetchall()}
    print(f"  分类映射: {cat_map}")

    # 修复 ID 16: "跑步鞋" 从 Food 改为 Fitness
    fitness_id = cat_map.get('Fitness')
    if fitness_id:
        cursor.execute("SELECT id, name, category_id FROM products WHERE id = 16")
        prod = cursor.fetchone()
        if prod:
            print(f"  修复前: ID {prod[0]} '{prod[1]}' category_id={prod[2]}")
            cursor.execute("UPDATE products SET category_id = %s WHERE id = 16", (fitness_id,))
            cursor.execute("SELECT id, name, category_id FROM products WHERE id = 16")
            prod = cursor.fetchone()
            print(f"  修复后: ID {prod[0]} '{prod[1]}' category_id={prod[2]}")
            print(f"  OK - 已修复")

    # 检查其他分类错误
    print("\n  检查其他分类错误...")
    cursor.execute("""SELECT p.id, p.name, c.name as cat_name
       FROM products p JOIN categories c ON p.category_id = c.id""")
    issues = []
    for pid, pname, cname in cursor.fetchall():
        pname = str(pname)
        # 食品类不应该包含非食品关键词
        if cname == 'Food' and any(k in pname for k in ['手机','电脑','鞋','衣','书']):
            issues.append((pid, pname, cname))
        if cname == 'Snacks' and any(k in pname for k in ['手机','电脑','鞋','衣','书']):
            issues.append((pid, pname, cname))

    if issues:
        print(f"  发现 {len(issues)} 个其他分类问题:")
        for pid, pname, cname in issues:
            print(f"    ID {pid}: '{pname}' in {cname}")
    else:
        print("  无其他分类问题")

    # ====== 3. 修复订单-支付状态不一致 ======
    print("\n【3】修复订单-支付状态不一致")

    # 查找不一致的记录
    cursor.execute("""SELECT o.id, o.status as os, p.id as pay_id, p.status as ps
       FROM orders o
       JOIN payments p ON o.id = p.order_id
       WHERE (o.status IN ('paid','shipped','delivered','completed') AND p.status = 'pending')
       OR (o.status = 'pending_payment' AND p.status = 'success')
       OR (o.status = 'cancelled' AND p.status = 'success')""")

    inconsistent = cursor.fetchall()
    if inconsistent:
        print(f"  发现 {len(inconsistent)} 条不一致:")
        for oid, os, pid, ps in inconsistent:
            print(f"    Order {oid} (status={os}) -> Payment {pid} (status={ps})")

        # 修复：根据订单状态更新支付状态
        for oid, os, pid, ps in inconsistent:
            if os in ('paid', 'shipped', 'delivered', 'completed'):
                # 订单已支付/已完成，支付应该是 success
                cursor.execute("UPDATE payments SET status = 'success' WHERE id = %s", (pid,))
                print(f"    修复: Payment {pid} status -> success")
            elif os == 'pending_payment':
                # 订单待支付，支付应该是 pending
                cursor.execute("UPDATE payments SET status = 'pending' WHERE id = %s", (pid,))
                print(f"    修复: Payment {pid} status -> pending")
            elif os == 'cancelled':
                # 订单已取消，支付应该是 failed 或 refunded
                cursor.execute("UPDATE payments SET status = 'failed' WHERE id = %s", (pid,))
                print(f"    修复: Payment {pid} status -> failed")

        print(f"  OK - 已修复 {len(inconsistent)} 条")
    else:
        print("  无不一致记录")

    # ====== 提交 ======
    conn.commit()
    print("\n" + "="*60)
    print("  OK! 数据清理完成")
    print("="*60)

    # 清理后统计
    print("\n清理后数据统计:")
    tables = ['products', 'orders', 'payments']
    for t in tables:
        cursor.execute(f"SELECT COUNT(*) FROM {t}")
        print(f"  {t}: {cursor.fetchone()[0]}")

    # 再次验证
    print("\n验证:")
    cursor.execute("SELECT COUNT(*) FROM products WHERE name IN ('已更新商品', '测试商品')")
    dirty_count = cursor.fetchone()[0]
    print(f"  脏数据商品: {dirty_count} 条")

    cursor.execute("SELECT id, name, category_id FROM products WHERE id = 16")
    prod = cursor.fetchone()
    if prod:
        print(f"  ID 16 分类: {prod[2]}")

    cursor.execute("""SELECT COUNT(*) FROM orders o
       JOIN payments p ON o.id = p.order_id
       WHERE (o.status IN ('paid','shipped','delivered','completed') AND p.status = 'pending')""")
    incon_count = cursor.fetchone()[0]
    print(f"  订单-支付不一致: {incon_count} 条")

    cursor.close()
    conn.close()

if __name__ == '__main__':
    main()
