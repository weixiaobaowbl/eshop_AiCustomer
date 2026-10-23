-- 创建物流跟踪信息表
USE shop;
SET NAMES utf8mb4;

-- 删除已有表（如果存在）
DROP TABLE IF EXISTS logistics_tracking;

-- 创建物流表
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

-- 创建物流节点表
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

SELECT '物流跟踪表创建成功' AS message;
