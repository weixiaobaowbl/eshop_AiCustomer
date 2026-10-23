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
