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
