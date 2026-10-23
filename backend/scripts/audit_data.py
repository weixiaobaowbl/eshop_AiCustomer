#!/usr/bin/env python
# -*- coding: utf-8 -*-
"""数据库脏数据审查脚本"""

import pymysql

conn = pymysql.connect(host='localhost', user='root', password='123456', database='shop', charset='utf8mb4')
c = conn.cursor()

print('='*60)
print('  数据库脏数据审查报告')
print('='*60)

issues_summary = []

# ====== 1. USERS ======
print('\n【1】users 表')
c.execute('SELECT COUNT(*) FROM users')
print(f'  总数: {c.fetchone()[0]}')

c.execute('SELECT id, username, email, phone, role, status FROM users')
rows = c.fetchall()
issues = []
for r in rows:
    uid, uname, email, phone, role, status = r
    if role not in ('admin', 'user'):
        issues.append(f'  ID {uid}: 非法role={role}')
    if status not in ('active', 'inactive', 'banned'):
        issues.append(f'  ID {uid}: 非法status={status}')
    if email and '@' not in str(email):
        issues.append(f'  ID {uid}: 邮箱格式非法={email}')
    if uname in ('test', 'xxx', 'aaa', ''):
        issues.append(f'  ID {uid}: 测试数据 username={uname}')
if issues:
    for i in issues: print(i)
    issues_summary.append(('users', len(issues)))
else:
    print('  OK - 无问题')

# ====== 2. CATEGORIES ======
print('\n【2】categories 表')
c.execute('SELECT * FROM categories')
cats = c.fetchall()
print(f'  总数: {len(cats)}')
cat_names = [r[1] for r in cats]
print(f'  分类名: {cat_names}')

# ====== 3. PRODUCTS ======
print('\n【3】products 表')
c.execute('SELECT COUNT(*) FROM products')
print(f'  总数: {c.fetchone()[0]}')

# 测试/占位数据
c.execute("""SELECT id, name, category_id, price, stock FROM products
   WHERE name IN ('已更新商品', '测试商品')
   OR name LIKE '%test%' OR name LIKE '%xxx%'
   OR price <= 0 OR stock < 0""")
bad = c.fetchall()
if bad:
    print(f'  脏数据 ({len(bad)} 条):')
    for r in bad:
        print(f'    ID {r[0]}: name={r[1]}, cat_id={r[2]}, price={r[3]}, stock={r[4]}')
    issues_summary.append(('products-脏数据', len(bad)))

# 分类匹配检查
c.execute("""SELECT p.id, p.name, p.category_id, c.name as cat_name
   FROM products p LEFT JOIN categories c ON p.category_id = c.id
   WHERE p.category_id IS NOT NULL""")
cat_issues = []
for r in c.fetchall():
    pid, pname, cat_id, cat_name = r
    if cat_name is None:
        cat_issues.append(f'    ID {pid}: category_id={cat_id} 不存在')
    pname_str = str(pname)
    # 检查分类是否合理
    if cat_name == 'Snacks' and any(k in pname_str for k in ['手机','电脑','耳机','iPhone','Samsung','iPad','鞋','衣服','书','MacBook','笔记本']):
        cat_issues.append(f'    ID {pid}: "{pname}" 分类为 Snacks 不合理')
    if cat_name == 'Food' and any(k in pname_str for k in ['手机','电脑','耳机','iPhone','Samsung','iPad','鞋','衣服','书','MacBook','笔记本']):
        cat_issues.append(f'    ID {pid}: "{pname}" 分类为 Food 不合理')
    if cat_name == 'MenClothing' and any(k in pname_str for k in ['书','iPhone','手机','MacBook','iPad','耳机','电脑']):
        cat_issues.append(f'    ID {pid}: "{pname}" 分类为 MenClothing 不合理')
    if cat_name == 'WomenClothing' and any(k in pname_str for k in ['书','iPhone','手机','MacBook','iPad','耳机','电脑']):
        cat_issues.append(f'    ID {pid}: "{pname}" 分类为 WomenClothing 不合理')
    if cat_name == 'MobilePhone' and any(k in pname_str for k in ['书','鞋','衣','食','MacBook','iPad','笔记本']):
        cat_issues.append(f'    ID {pid}: "{pname}" 分类为 MobilePhone 不合理')
    if cat_name == 'Laptop' and any(k in pname_str for k in ['书','鞋','衣','食','iPhone','手机']):
        cat_issues.append(f'    ID {pid}: "{pname}" 分类为 Laptop 不合理')
    if cat_name == 'Tablet' and any(k in pname_str for k in ['书','鞋','衣','食','iPhone','手机','MacBook']):
        cat_issues.append(f'    ID {pid}: "{pname}" 分类为 Tablet 不合理')
    if cat_name == 'BeautyCare' and any(k in pname_str for k in ['书','鞋','衣','食','手机','电脑','iPhone']):
        cat_issues.append(f'    ID {pid}: "{pname}" 分类为 BeautyCare 不合理')
    if cat_name == 'Fitness' and any(k in pname_str for k in ['书','iPhone','手机','MacBook','iPad','巧克力','牛奶','牛排']):
        cat_issues.append(f'    ID {pid}: "{pname}" 分类为 Fitness 不合理')

if cat_issues:
    print(f'  分类匹配问题 ({len(cat_issues)} 条):')
    for i in cat_issues: print(i)
    issues_summary.append(('products-分类错误', len(cat_issues)))

# 重复数据
c.execute('SELECT name, COUNT(*) as cnt FROM products GROUP BY name HAVING cnt > 1')
dups = c.fetchall()
if dups:
    print(f'  重复商品名 ({len(dups)} 组):')
    for r in dups:
        print(f'    "{r[0]}" x{r[1]}')
    issues_summary.append(('products-重复', len(dups)))

# ====== 4. ORDERS ======
print('\n【4】orders 表')
c.execute('SELECT COUNT(*) FROM orders')
print(f'  总数: {c.fetchone()[0]}')

valid_order_status = ('pending_payment','paid','shipped','delivered','completed','cancelled')
c.execute("""SELECT id, order_no, user_id, status, total_amount FROM orders
   WHERE status NOT IN ('pending_payment','paid','shipped','delivered','completed','cancelled')
   OR total_amount < 0""")
bad_orders = c.fetchall()
if bad_orders:
    print(f'  非法订单 ({len(bad_orders)} 条):')
    for r in bad_orders: print(f'    ID {r[0]}: status={r[3]}, amount={r[4]}')
    issues_summary.append(('orders-非法', len(bad_orders)))

# 孤儿订单
c.execute('SELECT o.id, o.user_id FROM orders o LEFT JOIN users u ON o.user_id=u.id WHERE u.id IS NULL')
orphans = c.fetchall()
if orphans:
    print(f'  孤儿订单 (user不存在): {len(orphans)} 条')
    issues_summary.append(('orders-孤儿', len(orphans)))

# order_no 重复
c.execute('SELECT order_no, COUNT(*) FROM orders GROUP BY order_no HAVING COUNT(*)>1')
dup_orders = c.fetchall()
if dup_orders:
    print(f'  重复订单号: {len(dup_orders)} 组')
    for r in dup_orders: print(f'    {r[0]} x{r[1]}')
    issues_summary.append(('orders-重复号', len(dup_orders)))

# ====== 5. ORDER_ITEMS ======
print('\n【5】order_items 表')
c.execute('SELECT COUNT(*) FROM order_items')
print(f'  总数: {c.fetchone()[0]}')

c.execute('SELECT oi.id, oi.order_id FROM order_items oi LEFT JOIN orders o ON oi.order_id=o.id WHERE o.id IS NULL')
oi_orphan = c.fetchall()
if oi_orphan:
    print(f'  孤儿订单项 (order不存在): {len(oi_orphan)} 条')
    issues_summary.append(('order_items-孤儿order', len(oi_orphan)))
c.execute('SELECT oi.id, oi.product_id FROM order_items oi LEFT JOIN products p ON oi.product_id=p.id WHERE p.id IS NULL')
oi_prod = c.fetchall()
if oi_prod:
    print(f'  孤儿订单项 (product不存在): {len(oi_prod)} 条')
    issues_summary.append(('order_items-孤儿product', len(oi_prod)))

# ====== 6. PAYMENTS ======
print('\n【6】payments 表')
c.execute('SELECT COUNT(*) FROM payments')
print(f'  总数: {c.fetchone()[0]}')

c.execute("""SELECT id, order_id, status, amount, payment_method FROM payments
   WHERE status NOT IN ('pending','success','failed','refunded')
   OR payment_method NOT IN ('alipay','wechat','unionpay','credit_card')
   OR amount < 0""")
bad_pay = c.fetchall()
if bad_pay:
    print(f'  非法支付 ({len(bad_pay)} 条):')
    for r in bad_pay: print(f'    ID {r[0]}: status={r[2]}, method={r[4]}, amount={r[3]}')
    issues_summary.append(('payments-非法', len(bad_pay)))

c.execute('SELECT p.id, p.order_id FROM payments p LEFT JOIN orders o ON p.order_id=o.id WHERE o.id IS NULL')
pay_orphan = c.fetchall()
if pay_orphan:
    print(f'  孤儿支付 (order不存在): {len(pay_orphan)} 条')
    issues_summary.append(('payments-孤儿', len(pay_orphan)))

# ====== 7. AFTER_SALES ======
print('\n【7】after_sales 表')
c.execute('SELECT COUNT(*) FROM after_sales')
print(f'  总数: {c.fetchone()[0]}')

c.execute("""SELECT id, order_id, status, type FROM after_sales
   WHERE status NOT IN ('pending','processing','approved','rejected','completed','cancelled')
   OR type NOT IN ('return','refund','exchange','repair','return_refund')""")
bad_as = c.fetchall()
if bad_as:
    print(f'  非法售后 ({len(bad_as)} 条):')
    for r in bad_as: print(f'    ID {r[0]}: type={r[3]}, status={r[2]}')
    issues_summary.append(('after_sales-非法', len(bad_as)))

# ====== 8. CONVERSATIONS ======
print('\n【8】customer_conversations 表')
c.execute('SELECT COUNT(*) FROM customer_conversations')
print(f'  总数: {c.fetchone()[0]}')

c.execute("""SELECT id, agent_type, status FROM customer_conversations
   WHERE agent_type NOT IN ('presales','aftersales','techsupport')
   OR status NOT IN ('active','closed','transferred')""")
bad_conv = c.fetchall()
if bad_conv:
    print(f'  非法对话 ({len(bad_conv)} 条):')
    for r in bad_conv: print(f'    ID {r[0]}: agent={r[1]}, status={r[2]}')
    issues_summary.append(('conversations-非法', len(bad_conv)))

# ====== 9. LOGISTICS ======
print('\n【9】logistics_tracking 表')
c.execute('SELECT COUNT(*) FROM logistics_tracking')
print(f'  总数: {c.fetchone()[0]}')

c.execute("""SELECT id, status, logistics_company FROM logistics_tracking
   WHERE status NOT IN ('pending','in_transit','delivered')""")
bad_log = c.fetchall()
if bad_log:
    print(f'  非法物流 ({len(bad_log)} 条):')
    for r in bad_log: print(f'    ID {r[0]}: status={r[1]}')
    issues_summary.append(('logistics-非法', len(bad_log)))

c.execute('SELECT lt.id, lt.order_id FROM logistics_tracking lt LEFT JOIN orders o ON lt.order_id=o.id WHERE o.id IS NULL')
log_orphan = c.fetchall()
if log_orphan:
    print(f'  孤儿物流 (order不存在): {len(log_orphan)} 条')
    issues_summary.append(('logistics-孤儿', len(log_orphan)))

# ====== 10. LOGISTICS NODES ======
print('\n【10】logistics_nodes 表')
c.execute('SELECT COUNT(*) FROM logistics_nodes')
print(f'  总数: {c.fetchone()[0]}')

c.execute("""SELECT id, status FROM logistics_nodes
   WHERE status NOT IN ('created','picked_up','in_transit','out_for_delivery','delivered','exception')""")
bad_ln = c.fetchall()
if bad_ln:
    print(f'  非法节点 ({len(bad_ln)} 条):')
    for r in bad_ln: print(f'    ID {r[0]}: status={r[1]}')
    issues_summary.append(('logistics_nodes-非法', len(bad_ln)))

c.execute('SELECT ln.id, ln.logistics_id FROM logistics_nodes ln LEFT JOIN logistics_tracking lt ON ln.logistics_id=lt.id WHERE lt.id IS NULL')
ln_orphan = c.fetchall()
if ln_orphan:
    print(f'  孤儿节点 (logistics不存在): {len(ln_orphan)} 条')
    issues_summary.append(('logistics_nodes-孤儿', len(ln_orphan)))

# ====== 11. BROWSING ======
print('\n【11】user_browsing_history 表')
c.execute('SELECT COUNT(*) FROM user_browsing_history')
print(f'  总数: {c.fetchone()[0]}')

c.execute("""SELECT id, browsing_type FROM user_browsing_history
   WHERE browsing_type NOT IN ('product_detail','category','search_result','recommendation')""")
bad_bh = c.fetchall()
if bad_bh:
    print(f'  非法浏览类型: {len(bad_bh)} 条')
    issues_summary.append(('browsing-非法', len(bad_bh)))

# ====== 12. FAVORITES ======
print('\n【12】user_favorites 表')
c.execute('SELECT COUNT(*) FROM user_favorites')
print(f'  总数: {c.fetchone()[0]}')

c.execute('SELECT uf.id, uf.product_id FROM user_favorites uf LEFT JOIN products p ON uf.product_id=p.id WHERE p.id IS NULL')
fav_orphan = c.fetchall()
if fav_orphan:
    print(f'  孤儿收藏 (product不存在): {len(fav_orphan)} 条')
    issues_summary.append(('favorites-孤儿', len(fav_orphan)))

c.execute('SELECT user_id, product_id, COUNT(*) FROM user_favorites GROUP BY user_id, product_id HAVING COUNT(*)>1')
fav_dup = c.fetchall()
if fav_dup:
    print(f'  重复收藏: {len(fav_dup)} 组')
    issues_summary.append(('favorites-重复', len(fav_dup)))

# ====== 13. SEARCH ======
print('\n【13】user_search_history 表')
c.execute('SELECT COUNT(*) FROM user_search_history')
print(f'  总数: {c.fetchone()[0]}')

# ====== 14. CONVERSATION MESSAGES ======
print('\n【14】conversation_messages 表')
c.execute('SELECT COUNT(*) FROM conversation_messages')
print(f'  总数: {c.fetchone()[0]}')

c.execute('SELECT cm.id, cm.conversation_id FROM conversation_messages cm LEFT JOIN customer_conversations cc ON cm.conversation_id=cc.id WHERE cc.id IS NULL')
msg_orphan = c.fetchall()
if msg_orphan:
    print(f'  孤儿消息 (conversation不存在): {len(msg_orphan)} 条')
    issues_summary.append(('messages-孤儿', len(msg_orphan)))

# ====== 15. CROSS TABLE ======
print('\n【15】跨表一致性检查')

# 订单-支付
c.execute("""SELECT o.id, o.status as os, p.status as ps
   FROM orders o LEFT JOIN payments p ON o.id=p.order_id
   WHERE (o.status IN ('paid','shipped','delivered','completed') AND p.status = 'pending')
   OR (o.status = 'pending_payment' AND p.status = 'success')
   OR (o.status = 'cancelled' AND p.status = 'success')""")
incon1 = c.fetchall()
if incon1:
    print(f'  订单-支付状态不一致: {len(incon1)} 条')
    for r in incon1[:5]:
        print(f'    Order {r[0]}: order={r[1]}, payment={r[2]}')
    issues_summary.append(('跨表-订单支付不一致', len(incon1)))

# 订单-售后
c.execute("""SELECT a.id, a.order_id, o.status as os, a.status as as_
   FROM after_sales a JOIN orders o ON a.order_id=o.id
   WHERE a.status='completed' AND o.status IN ('pending_payment','cancelled')""")
incon2 = c.fetchall()
if incon2:
    print(f'  售后-订单状态不一致: {len(incon2)} 条')
    issues_summary.append(('跨表-售后订单不一致', len(incon2)))

# ====== SUMMARY ======
print('\n' + '='*60)
print('  审查汇总')
print('='*60)
if issues_summary:
    for name, cnt in issues_summary:
        print(f'  {name}: {cnt} 条问题')
    print(f'\n  共发现 {len(issues_summary)} 类问题')
else:
    print('  未发现任何问题！数据质量良好。')

c.close()
conn.close()
