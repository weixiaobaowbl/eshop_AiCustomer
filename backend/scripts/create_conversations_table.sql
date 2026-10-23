-- 创建客服对话记录表
USE shop;
SET NAMES utf8mb4;

-- 删除已有表（如果存在）
DROP TABLE IF EXISTS customer_conversations;

-- 创建对话表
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

-- 创建对话消息表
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

SELECT '客服对话表创建成功' AS message;
