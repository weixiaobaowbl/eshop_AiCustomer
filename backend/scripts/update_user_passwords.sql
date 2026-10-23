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
