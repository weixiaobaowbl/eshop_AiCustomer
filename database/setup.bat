@echo off
chcp 65001 >nul
REM =====================================================
REM 电商平台数据库一键初始化脚本 (Windows)
REM E-Commerce Platform Database Setup Script
REM =====================================================

setlocal enabledelayedexpansion

REM 配置
set DB_USER=root
set DB_PASS=123456
set DB_NAME=shop

echo ========================================
echo   电商平台数据库初始化
echo   E-Commerce Database Setup
echo ========================================
echo.

REM 检查 MySQL 是否可用
where mysql >nul 2>nul
if errorlevel 1 (
    echo 错误: 未找到 mysql 命令，请确保已安装 MySQL 客户端并添加到 PATH
    echo Error: mysql command not found. Please install MySQL client and add to PATH.
    pause
    exit /b 1
)

REM 步骤1: 初始化表结构
echo 步骤 1/2: 初始化数据库表结构...
echo Step 1/2: Initializing database schema...
mysql -u %DB_USER% -p%DB_PASS% < database\init_shop.sql
if errorlevel 1 (
    echo 错误: 表结构初始化失败
    echo Error: Schema initialization failed
    pause
    exit /b 1
)
echo √ 表结构创建完成
echo.

REM 步骤2: 导入示例数据
echo 步骤 2/2: 导入示例数据...
echo Step 2/2: Importing sample data...

if exist "database\sample_data.sql" (
    echo   导入 sample_data.sql...
    mysql -u %DB_USER% -p%DB_PASS% %DB_NAME% < "database\sample_data.sql"
) else (
    echo   跳过示例数据 (文件不存在^)
)

echo.
echo ========================================
echo   √ 数据库初始化完成！
echo   √ Database Setup Complete!
echo ========================================
echo.
echo 测试账号:
echo   Admin: admin / admin123
echo   Users: user1-user8 / 123456
echo.
pause
exit /b 0
