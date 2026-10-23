-- 支付记录表
CREATE TABLE IF NOT EXISTS payments (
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
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
