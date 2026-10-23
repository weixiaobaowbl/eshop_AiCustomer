-- 添加支付记录示例数据
USE shop;

-- 为已支付的订单自动生成支付记录
-- 支付方式分布: 微信50%, 支付宝35%, 银行卡15%

-- 先清理已有的支付记录（开发环境用）
DELETE FROM payments;

-- 为状态为 paid/shipped/delivered/completed 的订单生成支付记录
INSERT INTO payments (payment_no, order_id, user_id, amount, payment_method, status, transaction_id, paid_at, created_at)
SELECT
    CONCAT('PAY', UNIX_TIMESTAMP(o.created_at) * 1000 + o.id, LPAD(o.id, 6, '0')) AS payment_no,
    o.id AS order_id,
    o.user_id,
    o.total_amount AS amount,
    CASE
        WHEN o.id % 20 < 10 THEN 'wechat'      -- 50% 微信支付
        WHEN o.id % 20 < 17 THEN 'alipay'       -- 35% 支付宝
        ELSE 'bank_card'                         -- 15% 银行卡
    END AS payment_method,
    'success' AS status,
    CASE
        WHEN o.id % 20 < 10 THEN CONCAT('WX', LPAD(FLOOR(RAND() * 9999999999999999), 16, '0'))
        WHEN o.id % 20 < 17 THEN CONCAT('ZFB', LPAD(FLOOR(RAND() * 9999999999999999), 16, '0'))
        ELSE CONCAT('BK', LPAD(FLOOR(RAND() * 9999999999999999), 16, '0'))
    END AS transaction_id,
    DATE_ADD(o.created_at, INTERVAL FLOOR(5 + RAND() * 115) MINUTE) AS paid_at,
    o.created_at
FROM orders o
WHERE o.status IN ('paid', 'shipped', 'delivered', 'completed')
ORDER BY o.id;

-- 为几个待支付订单创建待支付状态的支付记录
INSERT INTO payments (payment_no, order_id, user_id, amount, payment_method, status, transaction_id, created_at)
SELECT
    CONCAT('PAY', UNIX_TIMESTAMP(o.created_at) * 1000 + o.id, LPAD(o.id, 6, '0')) AS payment_no,
    o.id AS order_id,
    o.user_id,
    o.total_amount AS amount,
    'wechat' AS payment_method,
    'pending' AS status,
    CONCAT('WX', LPAD(FLOOR(RAND() * 9999999999999999), 16, '0')) AS transaction_id,
    o.created_at
FROM orders o
WHERE o.status = 'pending_payment'
LIMIT 3;

-- 验证插入结果
SELECT
    COUNT(*) AS total_payments,
    SUM(CASE WHEN status = 'success' THEN 1 ELSE 0 END) AS success_count,
    SUM(CASE WHEN status = 'pending' THEN 1 ELSE 0 END) AS pending_count,
    SUM(CASE WHEN payment_method = 'wechat' THEN 1 ELSE 0 END) AS wechat_count,
    SUM(CASE WHEN payment_method = 'alipay' THEN 1 ELSE 0 END) AS alipay_count,
    SUM(CASE WHEN payment_method = 'bank_card' THEN 1 ELSE 0 END) AS bank_card_count,
    SUM(amount) AS total_amount
FROM payments;
