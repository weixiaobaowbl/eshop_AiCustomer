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

REM 步骤1: 初始化并导入数据库
if exist "database\shop.sql" (
    echo 步骤 1/1: 导入完整数据库脚本 database\shop.sql...
    mysql -u %DB_USER% -p%DB_PASS% --default-character-set=utf8mb4 < "database\shop.sql"
    if errorlevel 1 (
        echo 错误: shop.sql 导入失败
        pause
        exit /b 1
    )
    echo √ 完整数据库导入完成
) else (
    echo 步骤 1/2: 初始化数据库表结构...
    mysql -u %DB_USER% -p%DB_PASS% --default-character-set=utf8mb4 < database\init_shop.sql
    if errorlevel 1 (
        echo 错误: 表结构初始化失败
        pause
        exit /b 1
    )
    echo √ 表结构创建完成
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
