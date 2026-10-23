-- =====================================================
-- 电商平台数据库初始化脚本
-- E-Commerce Platform Database Initialization Script
-- =====================================================
-- 用途：在新环境中快速搭建完整的电商数据库
-- Usage: Quick setup of complete e-commerce database in new environments
-- =====================================================

-- 创建数据库
CREATE DATABASE IF NOT EXISTS shop DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;

USE shop;

SET NAMES utf8mb4;
SET FOREIGN_KEY_CHECKS = 0;

-- =====================================================
-- 1. 核心表结构 (Core Tables)
-- =====================================================

-- 1.1 用户表
DROP TABLE IF EXISTS users;
CREATE TABLE users (
    id INT PRIMARY KEY AUTO_INCREMENT,
    username VARCHAR(50) NOT NULL UNIQUE COMMENT '用户名',
    password_hash VARCHAR(255) NOT NULL COMMENT '密码哈希',
    email VARCHAR(100) DEFAULT NULL COMMENT '邮箱',
    phone VARCHAR(20) DEFAULT NULL COMMENT '手机号',
    nickname VARCHAR(100) DEFAULT NULL COMMENT '昵称',
    avatar VARCHAR(500) DEFAULT NULL COMMENT '头像URL',
    role VARCHAR(20) DEFAULT 'user' COMMENT '角色: admin/user',
    status VARCHAR(20) DEFAULT 'active' COMMENT '状态: active/inactive',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    INDEX idx_username (username),
    INDEX idx_email (email),
    INDEX idx_phone (phone)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='用户表';

-- 1.2 分类表
DROP TABLE IF EXISTS categories;
CREATE TABLE categories (
    id INT PRIMARY KEY AUTO_INCREMENT,
    name VARCHAR(50) NOT NULL COMMENT '分类名称',
    sort_order INT DEFAULT 0 COMMENT '排序',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    INDEX idx_sort_order (sort_order)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='商品分类表';

-- 1.3 商品表
DROP TABLE IF EXISTS products;
CREATE TABLE products (
    id INT PRIMARY KEY AUTO_INCREMENT,
    name VARCHAR(200) NOT NULL COMMENT '商品名称',
    description TEXT DEFAULT NULL COMMENT '商品描述',
    price DECIMAL(10, 2) NOT NULL COMMENT '价格',
    stock INT DEFAULT 0 COMMENT '库存',
    category_id INT DEFAULT NULL COMMENT '分类ID',
    main_image VARCHAR(500) DEFAULT NULL COMMENT '主图URL',
    images JSON DEFAULT NULL COMMENT '商品图片列表',
    specifications JSON DEFAULT NULL COMMENT '商品规格',
    status VARCHAR(20) DEFAULT 'active' COMMENT '状态: active/inactive',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (category_id) REFERENCES categories(id),
    INDEX idx_category_id (category_id),
    INDEX idx_status (status),
    INDEX idx_price (price)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='商品表';

-- 1.4 地址表
DROP TABLE IF EXISTS addresses;
CREATE TABLE addresses (
    id INT PRIMARY KEY AUTO_INCREMENT,
    user_id INT NOT NULL COMMENT '用户ID',
    receiver_name VARCHAR(100) NOT NULL COMMENT '收货人姓名',
    receiver_phone VARCHAR(20) NOT NULL COMMENT '收货人电话',
    province VARCHAR(50) DEFAULT NULL COMMENT '省',
    city VARCHAR(50) DEFAULT NULL COMMENT '市',
    district VARCHAR(100) DEFAULT NULL COMMENT '区',
    detail_address VARCHAR(200) DEFAULT NULL COMMENT '详细地址',
    is_default INT DEFAULT 0 COMMENT '是否默认地址: 0否 1是',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
    INDEX idx_user_id (user_id),
    INDEX idx_is_default (is_default)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='用户地址表';

-- 1.5 购物车项表
DROP TABLE IF EXISTS cart_items;
CREATE TABLE cart_items (
    id INT PRIMARY KEY AUTO_INCREMENT,
    user_id INT NOT NULL COMMENT '用户ID',
    product_id INT NOT NULL COMMENT '商品ID',
    quantity INT DEFAULT 1 COMMENT '数量',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
    FOREIGN KEY (product_id) REFERENCES products(id) ON DELETE CASCADE,
    INDEX idx_user_id (user_id),
    INDEX idx_product_id (product_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='购物车项表';

-- 1.6 订单表
DROP TABLE IF EXISTS orders;
CREATE TABLE orders (
    id INT PRIMARY KEY AUTO_INCREMENT,
    user_id INT NOT NULL COMMENT '用户ID',
    order_no VARCHAR(50) NOT NULL UNIQUE COMMENT '订单号',
    total_amount DECIMAL(10, 2) NOT NULL COMMENT '订单总金额',
    status VARCHAR(30) DEFAULT 'pending_payment' COMMENT '状态: pending_payment/paid/shipped/delivered/completed/cancelled',
    shipping_address TEXT DEFAULT NULL COMMENT '收货地址',
    payment_method VARCHAR(30) DEFAULT NULL COMMENT '支付方式',
    paid_at TIMESTAMP NULL COMMENT '支付时间',
    shipped_at TIMESTAMP NULL COMMENT '发货时间',
    delivered_at TIMESTAMP NULL COMMENT '送达时间',
    completed_at TIMESTAMP NULL COMMENT '完成时间',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(id),
    INDEX idx_user_id (user_id),
    INDEX idx_order_no (order_no),
    INDEX idx_status (status),
    INDEX idx_created_at (created_at)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='订单表';

-- 1.7 订单项表
DROP TABLE IF EXISTS order_items;
CREATE TABLE order_items (
    id INT PRIMARY KEY AUTO_INCREMENT,
    order_id INT NOT NULL COMMENT '订单ID',
    product_id INT NOT NULL COMMENT '商品ID',
    product_name VARCHAR(200) NOT NULL COMMENT '商品名称',
    price DECIMAL(10, 2) NOT NULL COMMENT '单价',
    quantity INT NOT NULL COMMENT '数量',
    subtotal DECIMAL(10, 2) NOT NULL COMMENT '小计',
    FOREIGN KEY (order_id) REFERENCES orders(id) ON DELETE CASCADE,
    FOREIGN KEY (product_id) REFERENCES products(id),
    INDEX idx_order_id (order_id),
    INDEX idx_product_id (product_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='订单项表';

-- =====================================================
-- 2. 扩展表结构 (Extended Tables)
-- =====================================================

-- 2.1 支付记录表
DROP TABLE IF EXISTS payments;
CREATE TABLE payments (
    id INT PRIMARY KEY AUTO_INCREMENT,
    payment_no VARCHAR(64) NOT NULL UNIQUE COMMENT '支付流水号',
    order_id INT NOT NULL COMMENT '关联订单ID',
    user_id INT NOT NULL COMMENT '支付用户ID',
    amount DECIMAL(10, 2) NOT NULL COMMENT '支付金额',
    payment_method VARCHAR(30) NOT NULL COMMENT '支付方式: wechat/alipay/bank_card',
    status VARCHAR(20) NOT NULL DEFAULT 'pending' COMMENT '支付状态: pending/success/failed/refunded',
    transaction_id VARCHAR(128) DEFAULT NULL COMMENT '模拟第三方交易号',
    paid_at TIMESTAMP NULL COMMENT '支付成功时间',
    refund_amount DECIMAL(10, 2) DEFAULT 0.00 COMMENT '已退款金额',
    remark VARCHAR(500) DEFAULT NULL COMMENT '备注',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (order_id) REFERENCES orders(id),
    FOREIGN KEY (user_id) REFERENCES users(id),
    INDEX idx_order_id (order_id),
    INDEX idx_user_id (user_id),
    INDEX idx_status (status)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='支付记录表';

-- 2.2 售后记录表
DROP TABLE IF EXISTS after_sales;
CREATE TABLE after_sales (
    id INT PRIMARY KEY AUTO_INCREMENT,
    after_sale_no VARCHAR(64) NOT NULL UNIQUE COMMENT '售后单号',
    order_id INT NOT NULL COMMENT '关联订单ID',
    order_item_id INT DEFAULT NULL COMMENT '关联订单项ID',
    user_id INT NOT NULL COMMENT '申请用户ID',
    type VARCHAR(30) NOT NULL COMMENT '售后类型: return_refund/exchange',
    reason VARCHAR(200) NOT NULL COMMENT '售后原因',
    description TEXT DEFAULT NULL COMMENT '详细描述',
    images JSON DEFAULT NULL COMMENT '凭证图片URL列表',
    refund_amount DECIMAL(10, 2) DEFAULT 0.00 COMMENT '退款金额',
    status VARCHAR(30) NOT NULL DEFAULT 'pending' COMMENT '状态',
    admin_remark VARCHAR(500) DEFAULT NULL COMMENT '管理员处理备注',
    applied_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP COMMENT '申请时间',
    processed_at TIMESTAMP NULL COMMENT '处理时间',
    completed_at TIMESTAMP NULL COMMENT '完成时间',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (order_id) REFERENCES orders(id),
    FOREIGN KEY (user_id) REFERENCES users(id),
    INDEX idx_order_id (order_id),
    INDEX idx_user_id (user_id),
    INDEX idx_type (type),
    INDEX idx_status (status)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='售后记录表';

-- 2.3 客服对话表
DROP TABLE IF EXISTS customer_conversations;
CREATE TABLE customer_conversations (
    id INT AUTO_INCREMENT PRIMARY KEY,
    conversation_no VARCHAR(50) NOT NULL COMMENT '对话编号',
    user_id INT NOT NULL COMMENT '用户ID',
    agent_type VARCHAR(20) NOT NULL COMMENT 'Agent类型：presales/aftersales/techsupport',
    topic VARCHAR(100) NOT NULL COMMENT '对话主题',
    status ENUM('active', 'closed', 'transferred') DEFAULT 'active' COMMENT '对话状态',
    satisfaction_rating TINYINT COMMENT '满意度评分：1-5',
    message_count INT DEFAULT 0 COMMENT '消息数量',
    started_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '开始时间',
    ended_at TIMESTAMP NULL COMMENT '结束时间',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    INDEX idx_user_id (user_id),
    INDEX idx_agent_type (agent_type),
    INDEX idx_started_at (started_at),
    INDEX idx_status (status),
    UNIQUE KEY uk_conversation_no (conversation_no)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='客服对话记录表';

-- 2.4 对话消息表
DROP TABLE IF EXISTS conversation_messages;
CREATE TABLE conversation_messages (
    id INT AUTO_INCREMENT PRIMARY KEY,
    conversation_id INT NOT NULL COMMENT '对话ID',
    sender_type ENUM('customer', 'agent', 'system') NOT NULL COMMENT '发送者类型',
    sender_name VARCHAR(50) NOT NULL COMMENT '发送者名称',
    message_content TEXT NOT NULL COMMENT '消息内容',
    message_type ENUM('text', 'image', 'file', 'system') DEFAULT 'text' COMMENT '消息类型',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (conversation_id) REFERENCES customer_conversations(id) ON DELETE CASCADE,
    INDEX idx_conversation_id (conversation_id),
    INDEX idx_sender_type (sender_type),
    INDEX idx_created_at (created_at)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='对话消息表';

-- 2.5 物流跟踪表
DROP TABLE IF EXISTS logistics_tracking;
CREATE TABLE logistics_tracking (
    id INT AUTO_INCREMENT PRIMARY KEY,
    order_id INT NOT NULL COMMENT '订单ID',
    logistics_company VARCHAR(50) NOT NULL COMMENT '物流公司',
    tracking_number VARCHAR(100) NOT NULL COMMENT '物流单号',
    status ENUM('pending', 'in_transit', 'delivered', 'exception') DEFAULT 'pending' COMMENT '物流状态',
    estimated_delivery DATE COMMENT '预计送达日期',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (order_id) REFERENCES orders(id) ON DELETE CASCADE,
    INDEX idx_order_id (order_id),
    INDEX idx_tracking_number (tracking_number),
    INDEX idx_status (status),
    INDEX idx_created_at (created_at),
    UNIQUE KEY uk_order_id (order_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='物流跟踪信息表';

-- 2.6 物流节点表
DROP TABLE IF EXISTS logistics_nodes;
CREATE TABLE logistics_nodes (
    id INT AUTO_INCREMENT PRIMARY KEY,
    logistics_id INT NOT NULL COMMENT '物流ID',
    node_time TIMESTAMP NOT NULL COMMENT '节点时间',
    location VARCHAR(200) COMMENT '位置',
    description VARCHAR(500) NOT NULL COMMENT '描述',
    status ENUM('created', 'picked_up', 'in_transit', 'out_for_delivery', 'delivered', 'exception') NOT NULL COMMENT '节点状态',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (logistics_id) REFERENCES logistics_tracking(id) ON DELETE CASCADE,
    INDEX idx_logistics_id (logistics_id),
    INDEX idx_node_time (node_time),
    INDEX idx_status (status)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='物流节点表';

-- 2.7 用户行为表
DROP TABLE IF EXISTS user_browsing_history;
DROP TABLE IF EXISTS user_favorites;
DROP TABLE IF EXISTS user_search_history;

CREATE TABLE user_browsing_history (
    id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT NOT NULL COMMENT '用户ID',
    product_id INT NOT NULL COMMENT '商品ID',
    browsing_type ENUM('product_detail', 'category', 'search_result', 'recommendation') DEFAULT 'product_detail' COMMENT '浏览类型',
    source VARCHAR(100) COMMENT '来源页面',
    duration_seconds INT DEFAULT 0 COMMENT '浏览时长（秒）',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
    FOREIGN KEY (product_id) REFERENCES products(id) ON DELETE CASCADE,
    INDEX idx_user_id (user_id),
    INDEX idx_product_id (product_id),
    INDEX idx_created_at (created_at),
    INDEX idx_browsing_type (browsing_type)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='用户浏览记录表';

CREATE TABLE user_favorites (
    id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT NOT NULL COMMENT '用户ID',
    product_id INT NOT NULL COMMENT '商品ID',
    status ENUM('active', 'cancelled') DEFAULT 'active' COMMENT '状态',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
    FOREIGN KEY (product_id) REFERENCES products(id) ON DELETE CASCADE,
    INDEX idx_user_id (user_id),
    INDEX idx_product_id (product_id),
    INDEX idx_status (status),
    UNIQUE KEY uk_user_product (user_id, product_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='用户收藏表';

CREATE TABLE user_search_history (
    id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT NOT NULL COMMENT '用户ID',
    search_keyword VARCHAR(200) NOT NULL COMMENT '搜索关键词',
    search_results_count INT DEFAULT 0 COMMENT '搜索结果数量',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
    INDEX idx_user_id (user_id),
    INDEX idx_search_keyword (search_keyword),
    INDEX idx_created_at (created_at)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='用户搜索历史表';

SET FOREIGN_KEY_CHECKS = 1;

SELECT '数据库表结构创建完成' AS message;

-- =====================================================
-- 3. 初始化数据 (Initial Data)
-- =====================================================

-- 3.1 插入管理员用户
-- 密码: admin123
INSERT INTO users (username, password_hash, nickname, email, phone, role, status) VALUES
('admin', '$2b$12$030eJaAEmpQJ9B7LXunIF2W5N2Mx/7LUbfqnWCfqb4fZrGrBa', '管理员', 'admin@eshop.com', '13800000000', 'admin', 'active');

-- 3.2 插入测试用户
-- 密码均为: 123456
INSERT INTO users (username, password_hash, nickname, email, phone, role, status) VALUES
('user1', '$2b$12$LQpK3xQZJqHv5y5X5Z5X5O', '用户一', 'user1@example.com', '13900000001', 'user', 'active'),
('user2', '$2b$12$LQpK3xQZJqHv5y5X5Z5X5P', '用户二', 'user2@example.com', '13900000002', 'user', 'active'),
('user3', '$2b$12$LQpK3xQZJqHv5y5X5Z5X5Q', '用户三', 'user3@example.com', '13900000003', 'user', 'active'),
('user4', '$2b$12$LQpK3xQZJqHv5y5X5Z5X5R', '用户四', 'user4@example.com', '13900000004', 'user', 'active'),
('user5', '$2b$12$LQpK3xQZJqHv5y5X5Z5X5S', '用户五', 'user5@example.com', '13900000005', 'user', 'active'),
('user6', '$2b$12$LQpK3xQZJqHv5y5X5Z5X5T', '用户六', 'user6@example.com', '13900000006', 'user', 'active'),
('user7', '$2b$12$LQpK3xQZJqHv5y5X5Z5X5U', '用户七', 'user7@example.com', '13900000007', 'user', 'active'),
('user8', '$2b$12$LQpK3xQZJqHv5y5X5Z5X5V', '用户八', 'user8@example.com', '13900000008', 'user', 'active');

SELECT '用户数据插入完成' AS message;

-- =====================================================
-- 数据库初始化完成
-- Database Initialization Complete
-- =====================================================

SELECT '电商平台数据库初始化成功！' AS message;
SELECT 'E-Commerce Platform Database Initialized Successfully!' AS message;

-- 显示表统计
SELECT TABLE_NAME, TABLE_ROWS, TABLE_COMMENT
FROM information_schema.TABLES
WHERE TABLE_SCHEMA = 'shop'
ORDER BY TABLE_NAME;
