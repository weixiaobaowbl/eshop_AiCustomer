"""
电商数据库真实 Schema 描述与数据分析预设问题
与 database/init_shop.sql 中的 shop 库表结构保持一致，供 Text-to-SQL 引擎使用
"""

SCHEMA_DESCRIPTIONS = """
数据库为电商平台业务库 `shop`（兼容 MySQL 与 SQLite 标准 SQL），核心表如下：

1. categories (商品分类表)
   - id: 分类ID (主键)
   - name: 分类名称（如 迷你隐藏式记录仪、流媒体后视镜记录仪、网约车多镜头记录仪、车载原装配件）
   - sort_order: 排序

2. products (商品表)
   - id: 商品ID (主键)
   - name: 商品名称
   - description: 商品描述
   - price: 价格 (DECIMAL)
   - stock: 库存 (INT)
   - category_id: 分类ID (外键 -> categories.id)
   - status: 状态 ('active'=上架, 'inactive'=下架)
   - created_at: 创建时间

3. users (用户表，禁止查询 password_hash 字段！)
   - id: 用户ID (主键)
   - username: 用户名
   - nickname: 昵称
   - role: 角色 ('admin', 'user')
   - status: 状态 ('active', 'inactive')
   - created_at: 注册时间

4. orders (订单表)
   - id: 订单ID (主键)
   - user_id: 用户ID (外键 -> users.id)
   - order_no: 订单号
   - total_amount: 订单总金额 (DECIMAL)
   - status: 订单状态 ('pending_payment'=待支付, 'paid'=已支付, 'shipped'=已发货, 'delivered'=已送达, 'completed'=已完成, 'cancelled'=已取消, 'refunded'=已退款)
   - shipping_address: 收货地址
   - payment_method: 支付方式 ('wechat', 'alipay', 'bank_card')
   - paid_at, shipped_at, delivered_at, completed_at, created_at: 时间戳

5. order_items (订单明细表)
   - id: 明细ID (主键)
   - order_id: 订单ID (外键 -> orders.id)
   - product_id: 商品ID (外键 -> products.id)
   - product_name: 商品名称
   - price: 成交单价
   - quantity: 购买数量
   - subtotal: 小计金额

6. payments (支付记录表)
   - id: 支付ID (主键)
   - payment_no: 支付流水号
   - order_id: 订单ID (外键 -> orders.id)
   - user_id: 用户ID
   - amount: 支付金额
   - payment_method: 支付方式 ('wechat', 'alipay', 'bank_card')
   - status: 支付状态 ('pending', 'success', 'failed', 'refunded')
   - paid_at: 支付时间
   - refund_amount: 已退款金额
   - created_at: 创建时间

7. after_sales (售后记录表)
   - id: 售后ID (主键)
   - after_sale_no: 售后单号
   - order_id: 订单ID
   - order_item_id: 订单项ID（可空）
   - user_id: 用户ID
   - type: 售后类型 ('return_refund'=退货退款, 'exchange'=换货)
   - reason: 售后原因
   - refund_amount: 退款金额
   - status: 状态 ('pending', 'processing', 'approved', 'rejected', 'completed', 'cancelled')
   - applied_at, completed_at, created_at: 时间戳

8. addresses (用户收货地址表)
   - id, user_id, province (省份), city (城市), district (区), is_default

9. logistics_tracking (物流跟踪表)
   - id, order_id, logistics_company (物流公司), tracking_number, status ('pending', 'in_transit', 'delivered', 'exception'), estimated_delivery, created_at

10. customer_conversations (客服对话表)
    - id, conversation_no, user_id, agent_type ('presales', 'aftersales', 'techsupport'), topic, status, satisfaction_rating (1-5), message_count, started_at, ended_at

11. user_browsing_history (用户浏览记录表)
    - id, user_id, product_id, browsing_type, source, duration_seconds, created_at

12. user_favorites (用户收藏表)
    - id, user_id, product_id, status ('active', 'cancelled'), created_at

13. user_search_history (用户搜索历史表)
    - id, user_id, search_keyword, search_results_count, created_at

常用 SQL 示例：
- 销售额最高的 10 个商品：
  SELECT oi.product_name AS product_name, SUM(oi.quantity) AS total_quantity, ROUND(SUM(oi.subtotal), 2) AS total_sales
  FROM order_items oi JOIN orders o ON oi.order_id = o.id
  WHERE o.status NOT IN ('cancelled', 'pending_payment')
  GROUP BY oi.product_id, oi.product_name ORDER BY total_sales DESC LIMIT 10
- 每日销售趋势：
  SELECT DATE(created_at) AS order_date, COUNT(*) AS order_count, ROUND(SUM(total_amount), 2) AS total_sales
  FROM orders WHERE status NOT IN ('cancelled', 'pending_payment')
  GROUP BY DATE(created_at) ORDER BY order_date ASC LIMIT 90
- 价格与销量相关性：
  SELECT p.name AS product_name, p.price AS price, COALESCE(SUM(oi.quantity), 0) AS total_quantity, ROUND(COALESCE(SUM(oi.subtotal), 0), 2) AS total_sales
  FROM products p LEFT JOIN order_items oi ON p.id = oi.product_id
  GROUP BY p.id, p.name, p.price LIMIT 100
"""

ANALYSIS_PRESETS = [
    "销售额最高的 10 个商品有哪些？",
    "分析近期每日订单销售额变化趋势",
    "各商品分类的销售额占比分布",
    "不同支付方式的交易金额和笔数对比",
    "商品价格和销量之间是否存在相关性？",
    "各订单状态的订单数量分布",
    "售后申请原因及退款金额统计",
    "用户热门搜索关键词 TOP 10",
]

SCHEMA_SUMMARY = [
    {"table": "orders", "label": "订单表", "key_fields": "order_no, total_amount, status, payment_method, created_at"},
    {"table": "order_items", "label": "订单明细表", "key_fields": "order_id, product_id, product_name, price, quantity, subtotal"},
    {"table": "products", "label": "商品表", "key_fields": "name, price, stock, category_id, status"},
    {"table": "categories", "label": "商品分类表", "key_fields": "name, sort_order"},
    {"table": "payments", "label": "支付记录表", "key_fields": "amount, payment_method, status, refund_amount, paid_at"},
    {"table": "after_sales", "label": "售后记录表", "key_fields": "type, reason, refund_amount, status, applied_at"},
    {"table": "users", "label": "用户表", "key_fields": "username, role, status, created_at"},
    {"table": "logistics_tracking", "label": "物流跟踪表", "key_fields": "logistics_company, status, estimated_delivery"},
    {"table": "customer_conversations", "label": "客服对话表", "key_fields": "agent_type, satisfaction_rating, message_count"},
    {"table": "user_browsing_history", "label": "用户浏览表", "key_fields": "product_id, browsing_type, duration_seconds"},
    {"table": "user_search_history", "label": "用户搜索表", "key_fields": "search_keyword, search_results_count"},
]
