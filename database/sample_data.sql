-- 添加更多用户数据
USE shop;
SET NAMES utf8mb4;

-- 添加22个新用户（user9 - user30）
INSERT INTO users (username, password_hash, nickname, email, phone, role, status) VALUES
('user9', '$2b$12$LQpK3xQZJqHv5y5X5Z5X5O', '小明', 'user9@example.com', '13900000009', 'user', 'active'),
('user10', '$2b$12$LQpK3xQZJqHv5y5X5Z5X5P', '小红', 'user10@example.com', '13900000010', 'user', 'active'),
('user11', '$2b$12$LQpK3xQZJqHv5y5X5Z5X5Q', '小华', 'user11@example.com', '13900000011', 'user', 'active'),
('user12', '$2b$12$LQpK3xQZJqHv5y5X5Z5X5R', '小李', 'user12@example.com', '13900000012', 'user', 'active'),
('user13', '$2b$12$LQpK3xQZJqHv5y5X5Z5X5S', '小王', 'user13@example.com', '13900000013', 'user', 'active'),
('user14', '$2b$12$LQpK3xQZJqHv5y5X5Z5X5T', '小张', 'user14@example.com', '13900000014', 'user', 'active'),
('user15', '$2b$12$LQpK3xQZJqHv5y5X5Z5X5U', '小刘', 'user15@example.com', '13900000015', 'user', 'active'),
('user16', '$2b$12$LQpK3xQZJqHv5y5X5Z5X5V', '小陈', 'user16@example.com', '13900000016', 'user', 'active'),
('user17', '$2b$12$LQpK3xQZJqHv5y5X5Z5X5W', '杨光', 'user17@example.com', '13900000017', 'user', 'active'),
('user18', '$2b$12$LQpK3xQZJqHv5y5X5Z5X5X', '黄丽', 'user18@example.com', '13900000018', 'user', 'active'),
('user19', '$2b$12$LQpK3xQZJqHv5y5X5Z5X5Y', '周强', 'user19@example.com', '13900000019', 'user', 'active'),
('user20', '$2b$12$LQpK3xQZJqHv5y5X5Z5X5Z', '吴敏', 'user20@example.com', '13900000020', 'user', 'active'),
('user21', '$2b$12$LQpK3xQZJqHv5y5X5Z5X6A', '徐静', 'user21@example.com', '13900000021', 'user', 'active'),
('user22', '$2b$12$LQpK3xQZJqHv5y5X5Z5X6B', '孙涛', 'user22@example.com', '13900000022', 'user', 'active'),
('user23', '$2b$12$LQpK3xQZJqHv5y5X5Z5X6C', '马超', 'user23@example.com', '13900000023', 'user', 'active'),
('user24', '$2b$12$LQpK3xQZJqHv5y5X5Z5X6D', '朱婷', 'user24@example.com', '13900000024', 'user', 'active'),
('user25', '$2b$12$LQpK3xQZJqHv5y5X5Z5X6E', '胡杰', 'user25@example.com', '13900000025', 'user', 'active'),
('user26', '$2b$12$LQpK3xQZJqHv5y5X5Z5X6F', '郭芳', 'user26@example.com', '13900000026', 'user', 'active'),
('user27', '$2b$12$LQpK3xQZJqHv5y5X5Z5X6G', '林峰', 'user27@example.com', '13900000027', 'user', 'active'),
('user28', '$2b$12$LQpK3xQZJqHv5y5X5Z5X6H', '何雪', 'user28@example.com', '13900000028', 'user', 'active'),
('user29', '$2b$12$LQpK3xQZJqHv5y5X5Z5X6I', '高远', 'user29@example.com', '13900000029', 'user', 'active'),
('user30', '$2b$12$LQpK3xQZJqHv5y5X5Z5X6J', '罗敏', 'user30@example.com', '13900000030', 'user', 'active');

SELECT '用户数据添加完成' AS message;
SELECT COUNT(*) AS total_users FROM users;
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
-- 添加售后记录示例数据
USE shop;
SET NAMES utf8mb4;

-- 清理已有数据
DELETE FROM after_sales;

-- 手动插入18条示例售后记录，覆盖各种类型和状态
INSERT INTO after_sales (after_sale_no, order_id, order_item_id, user_id, type, reason, description, images, refund_amount, status, admin_remark, applied_at, processed_at, completed_at) VALUES
-- completed (40% = ~7条)
('AS20261001001', 3, NULL, 4, 'return_refund', '质量问题', '收到商品发现有瑕疵，外壳有划痕', NULL, 299.00, 'completed', '审核通过，已安排退货退款', '2026-10-01 10:00:00', '2026-10-01 14:00:00', '2026-10-03 10:00:00'),
('AS20261002001', 5, NULL, 1, 'return_refund', '尺寸不合适', '衣服尺寸和预期不一样', '["https://placeholder.com/size1.jpg"]', 199.00, 'completed', '已同意退货', '2026-10-02 09:00:00', '2026-10-02 11:00:00', '2026-10-04 09:00:00'),
('AS20261003001', 7, NULL, 2, 'exchange', '发错商品', '收到的颜色和下单的不一致', NULL, 0.00, 'completed', '已安排换货', '2026-10-03 14:00:00', '2026-10-03 16:00:00', '2026-10-05 14:00:00'),
('AS20261004001', 10, NULL, 3, 'return_refund', '与描述不符', '实物和图片差距较大', '["https://placeholder.com/desc1.jpg","https://placeholder.com/desc2.jpg"]', 599.00, 'completed', '情况属实，同意退款', '2026-10-05 08:00:00', '2026-10-05 10:00:00', '2026-10-07 08:00:00'),
('AS20261006001', 11, NULL, 5, 'return_refund', '改变主意', '购买后不想要了', NULL, 129.00, 'completed', '已处理退款', '2026-10-06 11:00:00', '2026-10-06 15:00:00', '2026-10-08 11:00:00'),
('AS20261008001', 15, NULL, 4, 'exchange', '质量问题', '商品使用两天就出现故障', NULL, 0.00, 'completed', '已换新发出', '2026-10-08 16:00:00', '2026-10-08 18:00:00', '2026-10-10 16:00:00'),
('AS20261010001', 18, NULL, 6, 'return_refund', '商品损坏', '快递运输过程中造成损坏', '["https://placeholder.com/damage1.jpg"]', 449.00, 'completed', '物流责任，已退款', '2026-10-10 09:00:00', '2026-10-10 11:00:00', '2026-10-12 09:00:00'),

-- pending (20% = ~4条)
('AS20261015001', 20, NULL, 2, 'return_refund', '质量问题', '商品有异味，怀疑材质问题', NULL, 89.00, 'pending', NULL, '2026-10-15 10:00:00', NULL, NULL),
('AS20261016001', 22, NULL, 7, 'exchange', '尺寸不合适', '鞋子偏小一码，希望换大码', NULL, 0.00, 'pending', NULL, '2026-10-16 14:00:00', NULL, NULL),
('AS20261018001', 25, NULL, 3, 'return_refund', '与描述不符', '功能缺少说明书中提到的几项', '["https://placeholder.com/mismatch1.jpg"]', 359.00, 'pending', NULL, '2026-10-18 08:30:00', NULL, NULL),
('AS20261019001', 28, NULL, 8, 'return_refund', '改变主意', '买重复了，家里已有一个', NULL, 79.00, 'pending', NULL, '2026-10-19 15:00:00', NULL, NULL),

-- processing (15% = ~3条)
('AS20261012001', 30, NULL, 5, 'return_refund', '商品损坏', '开箱即发现屏幕碎裂', '["https://placeholder.com/broken1.jpg","https://placeholder.com/broken2.jpg"]', 1299.00, 'processing', '正在核实情况', '2026-10-12 11:00:00', '2026-10-12 14:00:00', NULL),
('AS20261013001', 32, NULL, 1, 'exchange', '质量问题', '按键不灵敏', NULL, 0.00, 'processing', '已收到退货，检测中', '2026-10-13 09:00:00', '2026-10-13 16:00:00', NULL),
('AS20261014001', 33, NULL, 4, 'return_refund', '发错商品', '收到的型号不对', NULL, 259.00, 'processing', '已确认发错，安排退款', '2026-10-14 10:00:00', '2026-10-14 15:00:00', NULL),

-- approved (10% = ~2条)
('AS20261009001', 35, NULL, 6, 'return_refund', '质量问题', '充电器无法正常工作', NULL, 49.00, 'approved', '同意退货退款，请寄回商品', '2026-10-09 13:00:00', '2026-10-09 17:00:00', NULL),
('AS20261011001', 37, NULL, 2, 'exchange', '尺寸不合适', '裤子腰围偏大', NULL, 0.00, 'approved', '已批准换货', '2026-10-11 10:00:00', '2026-10-11 14:00:00', NULL),

-- rejected (10% = ~2条)
('AS20261007001', 12, NULL, 7, 'return_refund', '改变主意', '用了一段时间不想要了', NULL, 199.00, 'rejected', '商品已使用超过7天，不符合退货条件', '2026-10-07 09:00:00', '2026-10-07 15:00:00', NULL),
('AS20261017001', 24, NULL, 3, 'return_refund', '质量问题', '声称有质量问题但检测正常', NULL, 899.00, 'rejected', '经检测商品无质量问题，不予通过', '2026-10-17 11:00:00', '2026-10-17 16:00:00', NULL);

-- 验证
SELECT
    COUNT(*) AS total,
    SUM(CASE WHEN type = 'return_refund' THEN 1 ELSE 0 END) AS return_refund,
    SUM(CASE WHEN type = 'exchange' THEN 1 ELSE 0 END) AS exchange,
    SUM(CASE WHEN status = 'completed' THEN 1 ELSE 0 END) AS completed,
    SUM(CASE WHEN status = 'pending' THEN 1 ELSE 0 END) AS pending,
    SUM(CASE WHEN status = 'processing' THEN 1 ELSE 0 END) AS processing,
    SUM(CASE WHEN status = 'approved' THEN 1 ELSE 0 END) AS approved,
    SUM(CASE WHEN status = 'rejected' THEN 1 ELSE 0 END) AS rejected,
    SUM(refund_amount) AS total_refund
FROM after_sales;
-- 添加客服对话示例数据
USE shop;
SET NAMES utf8mb4;

-- 清理已有数据
DELETE FROM conversation_messages;
DELETE FROM customer_conversations;

-- 插入对话记录（50条）
INSERT INTO customer_conversations (conversation_no, user_id, agent_type, topic, status, satisfaction_rating, message_count, started_at, ended_at) VALUES
-- 售前咨询 (presales) - 20条
('CONV20261001001', 2, 'presales', 'iPhone 15 Pro 咨询', 'closed', 5, 8, '2026-10-01 09:00:00', '2026-10-01 09:15:00'),
('CONV20261001002', 3, 'presales', '笔记本电脑推荐', 'closed', 4, 12, '2026-10-01 10:30:00', '2026-10-01 10:55:00'),
('CONV20261002001', 4, 'presales', '耳机降噪效果', 'closed', 5, 6, '2026-10-02 14:00:00', '2026-10-02 14:10:00'),
('CONV20261003001', 5, 'presales', '服装尺码咨询', 'closed', 4, 10, '2026-10-03 11:00:00', '2026-10-03 11:20:00'),
('CONV20261004001', 6, 'presales', '智能家居产品对比', 'closed', 5, 14, '2026-10-04 15:00:00', '2026-10-04 15:30:00'),
('CONV20261005001', 7, 'presales', '食品保质期', 'closed', 5, 4, '2026-10-05 09:30:00', '2026-10-05 09:40:00'),
('CONV20261006001', 8, 'presales', '美妆产品咨询', 'closed', 4, 8, '2026-10-06 16:00:00', '2026-10-06 16:20:00'),
('CONV20261007001', 2, 'presales', '运动鞋选购', 'closed', 5, 10, '2026-10-07 10:00:00', '2026-10-07 10:25:00'),
('CONV20261008001', 3, 'presales', '平板电脑对比', 'closed', 4, 12, '2026-10-08 13:00:00', '2026-10-08 13:30:00'),
('CONV20261009001', 4, 'presales', '羽绒服保暖性', 'closed', 5, 6, '2026-10-09 11:30:00', '2026-10-09 11:45:00'),
('CONV20261010001', 5, 'presales', '咖啡机功能', 'closed', 4, 10, '2026-10-10 14:00:00', '2026-10-10 14:25:00'),
('CONV20261011001', 6, 'presales', '护肤品使用', 'closed', 5, 8, '2026-10-11 09:00:00', '2026-10-11 09:20:00'),
('CONV20261012001', 7, 'presales', '牛排品质', 'closed', 5, 6, '2026-10-12 15:30:00', '2026-10-12 15:45:00'),
('CONV20261013001', 8, 'presales', '手表功能', 'closed', 4, 10, '2026-10-13 10:00:00', '2026-10-13 10:25:00'),
('CONV20261014001', 2, 'presales', '瑜伽垫材质', 'closed', 5, 6, '2026-10-14 16:00:00', '2026-10-14 16:15:00'),
('CONV20261015001', 3, 'presales', '坚果礼盒', 'closed', 5, 4, '2026-10-15 11:00:00', '2026-10-15 11:10:00'),
('CONV20261016001', 4, 'presales', '口红颜色', 'closed', 4, 8, '2026-10-16 14:30:00', '2026-10-16 14:50:00'),
('CONV20261017001', 5, 'presales', '游戏主机', 'closed', 5, 12, '2026-10-17 09:30:00', '2026-10-17 10:00:00'),
('CONV20261018001', 6, 'presales', '空气净化器', 'closed', 5, 10, '2026-10-18 13:00:00', '2026-10-18 13:25:00'),
('CONV20261019001', 7, 'presales', '真丝衬衫保养', 'closed', 4, 8, '2026-10-19 15:00:00', '2026-10-19 15:20:00'),

-- 售后处理 (aftersales) - 20条
('CONV20261001003', 4, 'aftersales', '申请退货', 'closed', 5, 10, '2026-10-01 10:00:00', '2026-10-01 10:30:00'),
('CONV20261002002', 5, 'aftersales', '退款查询', 'closed', 4, 6, '2026-10-02 11:00:00', '2026-10-02 11:15:00'),
('CONV20261003002', 6, 'aftersales', '商品质量问题', 'closed', 5, 12, '2026-10-03 14:00:00', '2026-10-03 14:35:00'),
('CONV20261004002', 7, 'aftersales', '换货申请', 'closed', 4, 8, '2026-10-04 09:30:00', '2026-10-04 09:50:00'),
('CONV20261005002', 8, 'aftersales', '物流损坏', 'closed', 5, 14, '2026-10-05 16:00:00', '2026-10-05 16:40:00'),
('CONV20261006002', 2, 'aftersales', '少件问题', 'closed', 4, 10, '2026-10-06 10:00:00', '2026-10-06 10:30:00'),
('CONV20261007002', 3, 'aftersales', '尺码不合适', 'closed', 5, 8, '2026-10-07 13:00:00', '2026-10-07 13:25:00'),
('CONV20261008002', 4, 'aftersales', '保修咨询', 'closed', 5, 6, '2026-10-08 11:00:00', '2026-10-08 11:15:00'),
('CONV20261009002', 5, 'aftersales', '退货被拒', 'closed', 3, 16, '2026-10-09 14:30:00', '2026-10-09 15:10:00'),
('CONV20261010002', 6, 'aftersales', '退款未到账', 'closed', 4, 10, '2026-10-10 09:00:00', '2026-10-10 09:30:00'),
('CONV20261011002', 7, 'aftersales', '商品描述不符', 'closed', 5, 12, '2026-10-11 15:00:00', '2026-10-11 15:35:00'),
('CONV20261012002', 8, 'aftersales', '换货缺货', 'closed', 4, 8, '2026-10-12 10:30:00', '2026-10-12 10:50:00'),
('CONV20261013002', 2, 'aftersales', '投诉处理', 'closed', 3, 18, '2026-10-13 13:00:00', '2026-10-13 13:50:00'),
('CONV20261014002', 3, 'aftersales', '快递延迟', 'closed', 4, 10, '2026-10-14 16:30:00', '2026-10-14 16:55:00'),
('CONV20261015002', 4, 'aftersales', '发票问题', 'closed', 5, 6, '2026-10-15 09:30:00', '2026-10-15 09:45:00'),
('CONV20261016002', 5, 'aftersales', '会员权益', 'closed', 5, 8, '2026-10-16 11:00:00', '2026-10-16 11:20:00'),
('CONV20261017002', 6, 'aftersales', '售后时效', 'closed', 4, 10, '2026-10-17 14:00:00', '2026-10-17 14:25:00'),
('CONV20261018002', 7, 'aftersales', '补偿申请', 'closed', 3, 14, '2026-10-18 10:00:00', '2026-10-18 10:35:00'),
('CONV20261019002', 8, 'aftersales', '退换货政策', 'closed', 5, 8, '2026-10-19 13:30:00', '2026-10-19 13:50:00'),
('CONV20261020001', 2, 'aftersales', '质量问题举证', 'closed', 5, 12, '2026-10-20 15:00:00', '2026-10-20 15:30:00'),

-- 技术支持 (techsupport) - 15条
('CONV20261001004', 5, 'techsupport', '耳机无法连接', 'closed', 5, 12, '2026-10-01 11:00:00', '2026-10-01 11:30:00'),
('CONV20261002003', 6, 'techsupport', '手机发热', 'closed', 4, 10, '2026-10-02 14:00:00', '2026-10-02 14:25:00'),
('CONV20261003003', 7, 'techsupport', '笔记本无法开机', 'closed', 5, 14, '2026-10-03 09:00:00', '2026-10-03 09:40:00'),
('CONV20261004003', 8, 'techsupport', '扫地机器人故障', 'closed', 4, 16, '2026-10-04 15:30:00', '2026-10-04 16:10:00'),
('CONV20261005003', 2, 'techsupport', '手表心率不准', 'closed', 5, 8, '2026-10-05 10:00:00', '2026-10-05 10:20:00'),
('CONV20261006003', 3, 'techsupport', '平板屏幕闪烁', 'closed', 4, 12, '2026-10-06 13:30:00', '2026-10-06 14:00:00'),
('CONV20261007003', 4, 'techsupport', '充电问题', 'closed', 5, 10, '2026-10-07 16:00:00', '2026-10-07 16:25:00'),
('CONV20261008003', 5, 'techsupport', '摄像头模糊', 'closed', 4, 8, '2026-10-08 10:00:00', '2026-10-08 10:20:00'),
('CONV20261009003', 6, 'techsupport', '空气净化器噪音', 'closed', 5, 10, '2026-10-09 13:00:00', '2026-10-09 13:25:00'),
('CONV20261010003', 7, 'techsupport', '键盘失灵', 'closed', 4, 14, '2026-10-10 15:00:00', '2026-10-10 15:35:00'),
('CONV20261011003', 8, 'techsupport', '信号差', 'closed', 5, 10, '2026-10-11 09:30:00', '2026-10-11 09:55:00'),
('CONV20261012003', 2, 'techsupport', '降噪效果差', 'closed', 5, 8, '2026-10-12 14:00:00', '2026-10-12 14:20:00'),
('CONV20261013003', 3, 'techsupport', '电池续航短', 'closed', 4, 12, '2026-10-13 16:00:00', '2026-10-13 16:30:00'),
('CONV20261014003', 4, 'techsupport', '设备死机', 'closed', 5, 14, '2026-10-14 10:30:00', '2026-10-14 11:05:00'),
('CONV20261015003', 5, 'techsupport', '通知无法接收', 'closed', 4, 10, '2026-10-15 13:00:00', '2026-10-15 13:25:00');

-- 验证对话记录
SELECT
    COUNT(*) AS total_conversations,
    SUM(CASE WHEN agent_type = 'presales' THEN 1 ELSE 0 END) AS presales,
    SUM(CASE WHEN agent_type = 'aftersales' THEN 1 ELSE 0 END) AS aftersales,
    SUM(CASE WHEN agent_type = 'techsupport' THEN 1 ELSE 0 END) AS techsupport,
    AVG(satisfaction_rating) AS avg_rating
FROM customer_conversations;
-- 添加对话消息示例数据
USE shop;
SET NAMES utf8mb4;

-- 为部分对话添加详细消息记录（示例：前10条对话，每条6-14条消息）

-- 对话 1: iPhone 15 Pro 售前咨询 (8条消息)
INSERT INTO conversation_messages (conversation_id, sender_type, sender_name, message_content, message_type) VALUES
(1, 'customer', '用户2', '你好，我想咨询一下 iPhone 15 Pro', 'text'),
(1, 'agent', '售前客服', '您好！很高兴为您服务。请问您想了解 iPhone 15 Pro 的哪些方面呢？', 'text'),
(1, 'customer', '用户2', '主要是想了解 A17 Pro 芯片相比上一代有什么提升', 'text'),
(1, 'agent', '售前客服', 'A17 Pro 是业界首款 3nm 制程芯片，主要提升包括：CPU 性能提升约 10%，GPU 性能提升约 20% 并支持硬件级光线追踪，Neural Engine 翻倍，能效比也更好。', 'text'),
(1, 'customer', '用户2', '那钛金属机身耐用吗？容易刮花吗？', 'text'),
(1, 'agent', '售前客服', '钛金属比不锈钢更轻、强度更高，耐腐蚀性好。日常使用无需担心，但建议避免与钥匙等硬物混放。可以搭配保护壳进一步保护。', 'text'),
(1, 'customer', '用户2', '好的，续航怎么样？', 'text'),
(1, 'agent', '售前客服', 'iPhone 15 Pro 视频播放最长 23 小时，Pro Max 可达 29 小时。重度使用一天，Pro 可能需要中途充电，Pro Max 基本够用。还有其他问题吗？', 'text'),

-- 对话 2: 笔记本电脑推荐 (12条消息)
(2, 'customer', '用户3', '你好，我想买一台笔记本电脑，主要用于编程和视频剪辑', 'text'),
(2, 'agent', '售前客服', '您好！请问您的预算大概是多少？对便携性有要求吗？', 'text'),
(2, 'customer', '用户3', '预算 15000-20000，经常需要带出去', 'text'),
(2, 'agent', '售前客服', '好的，我推荐您考虑 MacBook Pro 14 M3 Pro 版本。性能强劲，续航长达 22 小时，重量 1.6kg 左右，非常适合移动办公。', 'text'),
(2, 'customer', '用户3', 'MacBook 和 Dell XPS 15 相比呢？', 'text'),
(2, 'agent', '售前客服', 'Dell XPS 15 优势在于可运行原生 Windows，兼容性更好，有 OLED 屏幕选项，可升级内存和存储。MacBook 优势是续航更长、触控板更好、生态集成。', 'text'),
(2, 'customer', '用户3', '我主要用 Windows 环境开发，是不是 Dell 更合适？', 'text'),
(2, 'agent', '售前客服', '如果您主要使用 Windows 和某些特定的 Windows 开发工具，Dell XPS 15 确实更合适。不过 MacBook 也可以通过虚拟机运行 Windows，只是不如原生流畅。', 'text'),
(2, 'customer', '用户3', '内存和存储应该选多大？', 'text'),
(2, 'agent', '售前客服', '编程和视频剪辑建议至少 32GB 内存，存储建议 1TB 起步。如果项目较大，可以考虑 2TB。', 'text'),
(2, 'customer', '用户3', '好的，我考虑一下 Dell XPS 15，谢谢', 'text'),
(2, 'agent', '售前客服', '不客气！Dell XPS 15 i9+32GB+1TB 配置非常适合您的需求。如果还有其他问题，随时联系我们。祝您购物愉快！', 'text'),

-- 对话 3: 耳机降噪效果咨询 (6条消息)
(3, 'customer', '用户4', '你好，Sony WH-1000XM5 和 AirPods Pro 2 哪个降噪更好？', 'text'),
(3, 'agent', '售前客服', '您好！两款都是顶级降噪耳机。Sony WH-1000XM5 在主动降噪深度和续航上略胜一筹；AirPods Pro 2 在苹果生态集成、空间音频和通透模式自然度方面更优。', 'text'),
(3, 'customer', '用户4', '我用的是 iPhone，应该选哪个？', 'text'),
(3, 'agent', '售前客服', '如果您使用 iPhone，推荐 AirPods Pro 2，生态集成更好，空间音频体验出色，通透模式也更自然。', 'text'),
(3, 'customer', '用户4', '续航怎么样？', 'text'),
(3, 'agent', '售前客服', 'AirPods Pro 2 单次续航约 6 小时（开启降噪），充电盒可提供额外 30 小时。Sony WH-1000XM5 续航可达 30 小时。如果追求长续航，Sony 更优。', 'text'),
(3, 'customer', '用户4', '好的，我选 AirPods Pro 2，谢谢', 'text'),
(3, 'agent', '售前客服', '好的选择！AirPods Pro 2 和 iPhone 配合非常完美。如果还有其他问题，随时联系我们。', 'text'),

-- 对话 21: 申请退货售后 (10条消息)
(21, 'customer', '用户4', '你好，我想申请退货', 'text'),
(21, 'agent', '售后客服', '您好！请问您的订单号是多少？退货原因是什么？', 'text'),
(21, 'customer', '用户4', '订单号 ORD20261001003，收到商品发现有瑕疵', 'text'),
(21, 'agent', '售后客服', '非常抱歉给您带来不便。请您提供商品瑕疵部位的照片，我会尽快为您处理。', 'text'),
(21, 'customer', '用户4', '好的，照片已上传', 'text'),
(21, 'agent', '售后客服', '已收到照片，确认是质量问题。我们为您办理退货退款，退货运费由我们承担。您可以选择上门取件或自行寄回后报销运费。', 'text'),
(21, 'customer', '用户4', '我想选择上门取件', 'text'),
(21, 'agent', '售后客服', '好的，我已为您预约明天上午上门取件。取件后 1-3 个工作日处理退款，退回到您的原支付账户。', 'text'),
(21, 'customer', '用户4', '好的，谢谢', 'text'),
(21, 'agent', '售后客服', '不客气，非常抱歉给您带来不便。如有其他问题，随时联系我们。祝您生活愉快！', 'text'),

-- 对话 31: 耳机无法连接技术支持 (12条消息)
(31, 'customer', '用户5', '你好，我的 AirPods Pro 2 突然无法连接了', 'text'),
(31, 'agent', '技术支持', '您好！请问是单侧耳机还是两侧都无法连接？', 'text'),
(31, 'customer', '用户5', '右侧耳机无法连接', 'text'),
(31, 'agent', '技术支持', '了解。请您先将两只耳机都放入充电盒，然后长按充电盒背面按钮 10 秒，直到指示灯闪烁白色。', 'text'),
(31, 'customer', '用户5', '好的，已经重置了', 'text'),
(31, 'agent', '技术支持', '现在请在手机蓝牙设置中，找到 AirPods，点击"忽略此设备"，然后重新配对。', 'text'),
(31, 'customer', '用户5', '重新配对后还是不行', 'text'),
(31, 'agent', '技术支持', '请检查一下右侧耳机的充电触点是否清洁？可以用干棉签轻轻擦拭。', 'text'),
(31, 'customer', '用户5', '擦拭了，还是一样', 'text'),
(31, 'agent', '技术支持', '好的，这可能是右侧耳机硬件故障。请问您的耳机购买多久了？还在保修期内吗？', 'text'),
(31, 'customer', '用户5', '买了 3 个月，应该还在保修期', 'text'),
(31, 'agent', '技术支持', '是的，1 年保修期内。我为您申请换货服务，会有客服联系您安排寄回和换新事宜。给您带来不便，非常抱歉！', 'text');

-- 验证消息记录
SELECT
    COUNT(*) AS total_messages,
    COUNT(DISTINCT conversation_id) AS conversations_with_messages,
    AVG(msg_count) AS avg_messages_per_conversation
FROM (
    SELECT conversation_id, COUNT(*) AS msg_count
    FROM conversation_messages
    GROUP BY conversation_id
) AS msg_stats;
-- 添加物流跟踪示例数据（使用实际存在的订单ID）
USE shop;
SET NAMES utf8mb4;

-- 清空已有数据
DELETE FROM logistics_nodes;
DELETE FROM logistics_tracking;

-- 插入物流记录（使用实际存在的订单）
INSERT INTO logistics_tracking (order_id, logistics_company, tracking_number, status, estimated_delivery) VALUES
-- 已送达订单 (delivered) - 8条
(11, '顺丰速运', 'SF1234567890', 'delivered', '2026-10-07'),
(16, '圆通速递', 'YT9876543210', 'delivered', '2026-10-09'),
(20, '中通快递', 'ZT1234567890', 'delivered', '2026-10-11'),
(24, '韵达快递', 'YD9876543210', 'delivered', '2026-10-13'),
(28, '顺丰速运', 'SF1234567891', 'delivered', '2026-10-15'),
(32, '圆通速递', 'YT9876543211', 'delivered', '2026-10-17'),

-- 已发货订单 (shipped) - 9条
(2, '顺丰速运', 'SF1234567892', 'in_transit', '2026-10-24'),
(8, '圆通速递', 'YT9876543212', 'in_transit', '2026-10-25'),
(13, '中通快递', 'ZT1234567891', 'in_transit', '2026-10-24'),
(18, '韵达快递', 'YD9876543211', 'in_transit', '2026-10-25'),
(22, '顺丰速运', 'SF1234567893', 'in_transit', '2026-10-24'),
(26, '圆通速递', 'YT9876543213', 'in_transit', '2026-10-25'),
(30, '中通快递', 'ZT1234567892', 'in_transit', '2026-10-24'),
(34, '韵达快递', 'YD9876543212', 'in_transit', '2026-10-25'),

-- 已完成订单 (completed) - 6条
(3, '顺丰速运', 'SF1234567894', 'delivered', '2026-10-04'),
(7, '圆通速递', 'YT9876543214', 'delivered', '2026-10-08'),
(12, '中通快递', 'ZT1234567893', 'delivered', '2026-10-13'),
(17, '韵达快递', 'YD9876543213', 'delivered', '2026-10-18'),
(21, '顺丰速运', 'SF1234567895', 'delivered', '2026-10-20'),
(25, '圆通速递', 'YT9876543215', 'delivered', '2026-10-22'),
(29, '中通快递', 'ZT1234567894', 'delivered', '2026-10-24'),
(33, '韵达快递', 'YD9876543214', 'delivered', '2026-10-26');

-- 为部分订单添加物流节点
-- 订单 3 - 已完成
INSERT INTO logistics_nodes (logistics_id, node_time, location, description, status) VALUES
(15, '2026-10-02 10:00:00', '上海', '商家已发货', 'created'),
(15, '2026-10-02 14:00:00', '上海转运中心', '快件已揽收', 'picked_up'),
(15, '2026-10-03 08:00:00', '杭州转运中心', '快件已到达杭州', 'in_transit'),
(15, '2026-10-03 16:00:00', '杭州西湖区营业部', '快件正在派送中', 'out_for_delivery'),
(15, '2026-10-03 18:30:00', '杭州', '已签收，感谢使用顺丰速运', 'delivered'),

-- 订单 11 - 已送达
(1, '2026-10-05 09:00:00', '北京', '商家已发货', 'created'),
(1, '2026-10-05 13:00:00', '北京转运中心', '快件已揽收', 'picked_up'),
(1, '2026-10-06 07:00:00', '上海转运中心', '快件已到达上海', 'in_transit'),
(1, '2026-10-06 15:00:00', '上海浦东新区营业部', '快件正在派送中', 'out_for_delivery'),
(1, '2026-10-06 17:45:00', '上海', '已签收，感谢使用顺丰速运', 'delivered'),

-- 订单 2 - 运输中
(7, '2026-10-22 10:00:00', '成都', '商家已发货', 'created'),
(7, '2026-10-22 14:00:00', '成都转运中心', '快件已揽收', 'picked_up'),
(7, '2026-10-23 08:00:00', '重庆转运中心', '快件已到达重庆', 'in_transit'),

-- 订单 30 - 运输中
(13, '2026-10-22 11:00:00', '武汉', '商家已发货', 'created'),
(13, '2026-10-22 15:00:00', '武汉转运中心', '快件已揽收', 'picked_up'),
(13, '2026-10-23 09:00:00', '长沙转运中心', '快件已到达长沙', 'in_transit');

-- 验证物流数据
SELECT
    COUNT(*) AS total_logistics,
    SUM(CASE WHEN status = 'delivered' THEN 1 ELSE 0 END) AS delivered,
    SUM(CASE WHEN status = 'in_transit' THEN 1 ELSE 0 END) AS in_transit,
    COUNT(DISTINCT logistics_id) AS unique_logistics
FROM logistics_tracking;

SELECT
    COUNT(*) AS total_nodes,
    COUNT(DISTINCT logistics_id) AS logistics_with_nodes
FROM logistics_nodes;
-- 添加用户行为示例数据
USE shop;
SET NAMES utf8mb4;

-- 1. 添加浏览记录（100条）
INSERT INTO user_browsing_history (user_id, product_id, browsing_type, source, duration_seconds, created_at) VALUES
-- 用户 2 的浏览记录
(2, 1, 'product_detail', 'search_result', 120, '2026-10-01 10:00:00'),
(2, 10, 'product_detail', 'recommendation', 85, '2026-10-01 10:30:00'),
(2, 13, 'product_detail', 'category', 150, '2026-10-02 14:00:00'),
(2, 16, 'product_detail', 'search_result', 90, '2026-10-03 11:00:00'),
(2, 20, 'product_detail', 'recommendation', 60, '2026-10-04 15:00:00'),
(2, 21, 'product_detail', 'category', 110, '2026-10-05 09:30:00'),
(2, 28, 'product_detail', 'search_result', 75, '2026-10-06 16:00:00'),
(2, 36, 'product_detail', 'recommendation', 130, '2026-10-07 10:00:00'),
(2, 41, 'product_detail', 'category', 95, '2026-10-08 13:00:00'),
(2, 45, 'product_detail', 'search_result', 80, '2026-10-09 11:30:00'),

-- 用户 3 的浏览记录
(3, 1, 'product_detail', 'search_result', 140, '2026-10-01 11:00:00'),
(3, 2, 'product_detail', 'recommendation', 100, '2026-10-01 14:00:00'),
(3, 10, 'product_detail', 'category', 120, '2026-10-02 09:00:00'),
(3, 11, 'product_detail', 'search_result', 90, '2026-10-02 15:00:00'),
(3, 13, 'product_detail', 'recommendation', 160, '2026-10-03 10:00:00'),
(3, 14, 'product_detail', 'category', 85, '2026-10-03 16:00:00'),
(3, 16, 'product_detail', 'search_result', 110, '2026-10-04 11:00:00'),
(3, 20, 'product_detail', 'recommendation', 75, '2026-10-04 14:00:00'),
(3, 22, 'product_detail', 'category', 95, '2026-10-05 10:00:00'),
(3, 28, 'product_detail', 'search_result', 130, '2026-10-05 15:00:00'),

-- 用户 4 的浏览记录
(4, 3, 'product_detail', 'category', 100, '2026-10-01 09:00:00'),
(4, 15, 'product_detail', 'search_result', 140, '2026-10-01 13:00:00'),
(4, 16, 'product_detail', 'recommendation', 90, '2026-10-02 10:00:00'),
(4, 17, 'product_detail', 'category', 120, '2026-10-02 16:00:00'),
(4, 20, 'product_detail', 'search_result', 80, '2026-10-03 09:00:00'),
(4, 21, 'product_detail', 'recommendation', 110, '2026-10-03 14:00:00'),
(4, 28, 'product_detail', 'category', 70, '2026-10-04 10:00:00'),
(4, 30, 'product_detail', 'search_result', 150, '2026-10-04 15:00:00'),
(4, 36, 'product_detail', 'recommendation', 100, '2026-10-05 11:00:00'),
(4, 37, 'product_detail', 'category', 85, '2026-10-05 16:00:00'),

-- 用户 5 的浏览记录
(5, 1, 'product_detail', 'search_result', 160, '2026-10-01 10:30:00'),
(5, 10, 'product_detail', 'recommendation', 120, '2026-10-01 15:00:00'),
(5, 13, 'product_detail', 'category', 140, '2026-10-02 11:00:00'),
(5, 14, 'product_detail', 'search_result', 100, '2026-10-02 16:00:00'),
(5, 16, 'product_detail', 'recommendation', 90, '2026-10-03 10:30:00'),
(5, 20, 'product_detail', 'category', 130, '2026-10-03 15:00:00'),
(5, 21, 'product_detail', 'search_result', 80, '2026-10-04 11:30:00'),
(5, 28, 'product_detail', 'recommendation', 110, '2026-10-04 16:00:00'),
(5, 36, 'product_detail', 'category', 95, '2026-10-05 10:30:00'),
(5, 40, 'product_detail', 'search_result', 150, '2026-10-05 15:00:00'),

-- 用户 6 的浏览记录
(6, 2, 'product_detail', 'category', 120, '2026-10-01 09:30:00'),
(6, 11, 'product_detail', 'search_result', 140, '2026-10-01 14:00:00'),
(6, 12, 'product_detail', 'recommendation', 100, '2026-10-02 10:30:00'),
(6, 16, 'product_detail', 'category', 90, '2026-10-02 15:00:00'),
(6, 20, 'product_detail', 'search_result', 130, '2026-10-03 09:30:00'),
(6, 22, 'product_detail', 'recommendation', 110, '2026-10-03 14:00:00'),
(6, 28, 'product_detail', 'category', 85, '2026-10-04 10:30:00'),
(6, 30, 'product_detail', 'search_result', 160, '2026-10-04 15:00:00'),
(6, 36, 'product_detail', 'recommendation', 100, '2026-10-05 11:30:00'),
(6, 38, 'product_detail', 'category', 95, '2026-10-05 16:00:00'),

-- 用户 7 的浏览记录
(7, 1, 'product_detail', 'search_result', 180, '2026-10-01 11:30:00'),
(7, 10, 'product_detail', 'recommendation', 140, '2026-10-01 16:00:00'),
(7, 16, 'product_detail', 'category', 120, '2026-10-02 12:00:00'),
(7, 20, 'product_detail', 'search_result', 100, '2026-10-02 16:00:00'),
(7, 28, 'product_detail', 'recommendation', 90, '2026-10-03 11:30:00'),
(7, 36, 'product_detail', 'category', 130, '2026-10-03 16:00:00'),
(7, 37, 'product_detail', 'search_result', 110, '2026-10-04 12:00:00'),
(7, 38, 'product_detail', 'recommendation', 85, '2026-10-04 16:00:00'),
(7, 40, 'product_detail', 'category', 150, '2026-10-05 12:00:00'),
(7, 41, 'product_detail', 'search_result', 100, '2026-10-05 16:00:00'),

-- 用户 8 的浏览记录
(8, 2, 'product_detail', 'category', 140, '2026-10-01 10:00:00'),
(8, 11, 'product_detail', 'search_result', 160, '2026-10-01 15:00:00'),
(8, 13, 'product_detail', 'recommendation', 120, '2026-10-02 11:30:00'),
(8, 14, 'product_detail', 'category', 100, '2026-10-02 16:00:00'),
(8, 16, 'product_detail', 'search_result', 90, '2026-10-03 10:00:00'),
(8, 20, 'product_detail', 'recommendation', 130, '2026-10-03 15:00:00'),
(8, 22, 'product_detail', 'category', 110, '2026-10-04 11:30:00'),
(8, 28, 'product_detail', 'search_result', 85, '2026-10-04 16:00:00'),
(8, 36, 'product_detail', 'recommendation', 150, '2026-10-05 10:00:00'),
(8, 40, 'product_detail', 'category', 100, '2026-10-05 15:00:00');

-- 2. 添加收藏记录（40条）
INSERT INTO user_favorites (user_id, product_id, status, created_at) VALUES
-- 用户 2 的收藏
(2, 1, 'active', '2026-10-01 10:30:00'),
(2, 10, 'active', '2026-10-01 11:00:00'),
(2, 16, 'active', '2026-10-02 14:30:00'),
(2, 20, 'active', '2026-10-03 11:30:00'),
(2, 36, 'active', '2026-10-04 15:30:00'),

-- 用户 3 的收藏
(3, 1, 'active', '2026-10-01 11:30:00'),
(3, 2, 'active', '2026-10-01 14:30:00'),
(3, 13, 'active', '2026-10-02 09:30:00'),
(3, 14, 'active', '2026-10-02 15:30:00'),
(3, 20, 'active', '2026-10-03 10:30:00'),
(3, 22, 'active', '2026-10-03 16:30:00'),

-- 用户 4 的收藏
(4, 3, 'active', '2026-10-01 09:30:00'),
(4, 15, 'active', '2026-10-01 13:30:00'),
(4, 17, 'active', '2026-10-02 10:30:00'),
(4, 21, 'active', '2026-10-02 16:30:00'),
(4, 30, 'active', '2026-10-03 15:30:00'),
(4, 37, 'active', '2026-10-04 15:30:00'),

-- 用户 5 的收藏
(5, 1, 'active', '2026-10-01 11:00:00'),
(5, 13, 'active', '2026-10-02 11:30:00'),
(5, 16, 'active', '2026-10-03 11:00:00'),
(5, 21, 'active', '2026-10-03 15:30:00'),
(5, 36, 'active', '2026-10-04 16:30:00'),
(5, 40, 'active', '2026-10-05 15:30:00'),

-- 用户 6 的收藏
(6, 2, 'active', '2026-10-01 10:00:00'),
(6, 11, 'active', '2026-10-01 14:30:00'),
(6, 16, 'active', '2026-10-02 15:30:00'),
(6, 22, 'active', '2026-10-03 14:30:00'),
(6, 30, 'active', '2026-10-04 15:30:00'),
(6, 38, 'active', '2026-10-05 16:30:00'),

-- 用户 7 的收藏
(7, 1, 'active', '2026-10-01 12:00:00'),
(7, 10, 'active', '2026-10-01 16:30:00'),
(7, 16, 'active', '2026-10-02 12:30:00'),
(7, 28, 'active', '2026-10-03 12:00:00'),
(7, 37, 'active', '2026-10-04 12:30:00'),
(7, 41, 'active', '2026-10-05 16:30:00'),

-- 用户 8 的收藏
(8, 2, 'active', '2026-10-01 10:30:00'),
(8, 13, 'active', '2026-10-02 12:00:00'),
(8, 16, 'active', '2026-10-03 10:30:00'),
(8, 22, 'active', '2026-10-04 12:00:00'),
(8, 36, 'active', '2026-10-05 15:30:00'),
(8, 40, 'active', '2026-10-05 15:30:00');

-- 3. 添加搜索历史（60条）
INSERT INTO user_search_history (user_id, search_keyword, search_results_count, created_at) VALUES
-- 用户 2 的搜索
(2, 'iPhone 15 Pro', 5, '2026-10-01 10:00:00'),
(2, '笔记本电脑', 12, '2026-10-02 14:00:00'),
(2, '降噪耳机', 8, '2026-10-03 11:00:00'),
(2, '运动鞋', 15, '2026-10-04 15:00:00'),
(2, '平板电脑', 6, '2026-10-05 09:30:00'),
(2, '蓝牙耳机', 10, '2026-10-06 16:00:00'),
(2, '智能家居', 8, '2026-10-07 10:00:00'),
(2, '咖啡机', 5, '2026-10-08 13:00:00'),

-- 用户 3 的搜索
(3, 'MacBook Pro', 4, '2026-10-01 11:00:00'),
(3, '游戏笔记本', 10, '2026-10-02 09:00:00'),
(3, 'Samsung Galaxy', 6, '2026-10-02 15:00:00'),
(3, 'Apple Watch', 5, '2026-10-03 10:00:00'),
(3, '戴尔笔记本', 7, '2026-10-03 16:00:00'),
(3, '华为手机', 8, '2026-10-04 11:00:00'),
(3, 'iPad Pro', 4, '2026-10-04 15:00:00'),
(3, '蓝牙耳机', 10, '2026-10-05 10:00:00'),

-- 用户 4 的搜索
(4, 'iPad Air', 3, '2026-10-01 09:00:00'),
(4, 'iPhone 15', 6, '2026-10-01 13:00:00'),
(4, '索尼耳机', 5, '2026-10-02 10:00:00'),
(4, 'AirPods', 4, '2026-10-02 16:00:00'),
(4, '女士连衣裙', 12, '2026-10-03 09:00:00'),
(4, '夏季新款', 15, '2026-10-03 14:00:00'),
(4, '坚果礼盒', 8, '2026-10-04 10:00:00'),
(4, '空气净化器', 6, '2026-10-04 15:00:00'),
(4, '扫地机器人', 5, '2026-10-05 11:00:00'),

-- 用户 5 的搜索
(5, 'iPhone 15 Pro Max', 3, '2026-10-01 10:30:00'),
(5, 'MacBook', 8, '2026-10-01 15:00:00'),
(5, '游戏主机', 6, '2026-10-02 11:00:00'),
(5, 'Nintendo Switch', 4, '2026-10-02 16:00:00'),
(5, '降噪耳机', 8, '2026-10-03 10:30:00'),
(5, '羽绒服', 10, '2026-10-03 15:00:00'),
(5, '电动牙刷', 7, '2026-10-04 11:30:00'),
(5, '咖啡机', 5, '2026-10-04 16:00:00'),
(5, '无叶风扇', 4, '2026-10-05 10:30:00'),

-- 用户 6 的搜索
(6, 'Dell XPS', 5, '2026-10-01 09:30:00'),
(6, '三星手机', 7, '2026-10-01 14:00:00'),
(6, '华为 Mate', 6, '2026-10-02 10:30:00'),
(6, '索尼耳机', 5, '2026-10-02 15:00:00'),
(6, '运动鞋', 15, '2026-10-03 09:30:00'),
(6, '跑步鞋', 12, '2026-10-03 14:00:00'),
(6, '进口蓝莓', 4, '2026-10-04 10:30:00'),
(6, '有机牛奶', 6, '2026-10-04 15:00:00'),
(6, '扫地机器人', 5, '2026-10-05 11:30:00'),

-- 用户 7 的搜索
(7, 'iPhone 15', 6, '2026-10-01 11:30:00'),
(7, '苹果手机', 8, '2026-10-01 16:00:00'),
(7, '降噪耳机', 8, '2026-10-02 12:00:00'),
(7, '运动鞋', 15, '2026-10-02 16:00:00'),
(7, '进口牛排', 5, '2026-10-03 11:30:00'),
(7, '三文鱼', 4, '2026-10-03 16:00:00'),
(7, '空气净化器', 6, '2026-10-04 12:00:00'),
(7, '电动牙刷', 7, '2026-10-04 16:00:00'),
(7, '咖啡机', 5, '2026-10-05 12:00:00'),
(7, '深度学习', 3, '2026-10-05 16:00:00'),

-- 用户 8 的搜索
(8, 'Samsung Galaxy S24', 4, '2026-10-01 10:00:00'),
(8, '戴尔笔记本', 7, '2026-10-01 15:00:00'),
(8, 'MacBook Pro', 4, '2026-10-02 11:30:00'),
(8, '索尼耳机', 5, '2026-10-02 16:00:00'),
(8, '连衣裙', 18, '2026-10-03 10:00:00'),
(8, '牛仔裤', 14, '2026-10-03 15:00:00'),
(8, '坚果礼盒', 8, '2026-10-04 11:30:00'),
(8, '扫地机器人', 5, '2026-10-04 16:00:00'),
(8, '无叶风扇', 4, '2026-10-05 10:00:00'),
(8, '瑜伽垫', 6, '2026-10-05 15:00:00');

-- 验证数据
SELECT '浏览记录' AS table_name, COUNT(*) AS total FROM user_browsing_history
UNION ALL
SELECT '收藏记录', COUNT(*) FROM user_favorites
UNION ALL
SELECT '搜索历史', COUNT(*) FROM user_search_history;
-- 更新用户密码为 bcrypt 哈希
USE shop;

-- 更新 admin 用户密码 (admin123)
UPDATE users SET password_hash = '$2b$12$030eJaAEmpQmMMWJ9B7LXunIF2W5N2Mx/7LUbfqnWCfqb4fZrGrBa' WHERE username = 'admin';

-- 更新 zhangsan 用户密码 (password123)
UPDATE users SET password_hash = '$2b$12$h9WeEt6RbhhpecTYXqWhA.Q/IPeI7PcutmOVcqbhHu7.i.TcvtIZm' WHERE username = 'zhangsan';

-- 更新 lisi 用户密码 (password123)
UPDATE users SET password_hash = '$2b$12$8Ny1b7FpbhLv0Cbo.Nut8.l7A9/7MEjXY8HxP0pkwCSCjkGOKQn2u' WHERE username = 'lisi';

-- 更新 wangwu 用户密码 (password123)
UPDATE users SET password_hash = '$2b$12$ZpdaWL0FzFwhE6vqYyXd0epwv6Go9GkKBwIyFhaEg.LELtKg6rBYi' WHERE username = 'wangwu';

-- 验证更新
SELECT id, username, nickname, role, LEFT(password_hash, 30) as password_hash_preview FROM users;
