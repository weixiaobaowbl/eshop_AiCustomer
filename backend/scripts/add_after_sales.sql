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
