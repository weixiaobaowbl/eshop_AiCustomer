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
