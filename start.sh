#!/bin/bash

# ============================================
# 智能客服平台 - 一键启动脚本
# 启动前端 (Vue 3) + 后端 (FastAPI)
# ============================================

# 颜色定义
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
CYAN='\033[0;36m'
NC='\033[0m'

# 获取脚本所在目录（项目根目录）
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$SCRIPT_DIR"

# 配置
BACKEND_DIR="$SCRIPT_DIR/backend"
FRONTEND_DIR="$SCRIPT_DIR/frontend"
PID_DIR="$SCRIPT_DIR/.pids"
LOG_DIR="$SCRIPT_DIR/logs"
BACKEND_PORT=8000
FRONTEND_PORT=5173

# 创建必要目录
mkdir -p "$PID_DIR"
mkdir -p "$LOG_DIR"

# 打印 Banner
echo ""
echo -e "${BLUE}========================================${NC}"
echo -e "${BLUE}   智能客服平台 - 启动脚本${NC}"
echo -e "${BLUE}========================================${NC}"
echo ""

# 检查端口是否被占用
is_port_in_use() {
    local port=$1
    if command -v netstat &>/dev/null; then
        netstat -ano 2>/dev/null | grep -E "[:.]${port}[[:space:]]" | grep -qi "LISTEN"
        return $?
    fi
    return 1
}

# 检查进程是否在运行
is_pid_running() {
    local pid=$1
    [ -n "$pid" ] && kill -0 "$pid" 2>/dev/null
}

# ========================
# 启动后端
# ========================
echo -e "${CYAN}[1/2] 启动后端服务 (FastAPI)...${NC}"

# 检查是否已在运行
backend_started=false
if [ -f "$PID_DIR/backend.pid" ]; then
    backend_pid=$(cat "$PID_DIR/backend.pid")
    if is_pid_running "$backend_pid"; then
        echo -e "${YELLOW}  ⚠ 后端已在运行 (PID: $backend_pid, 端口: $BACKEND_PORT)${NC}"
        backend_started=true
    else
        rm -f "$PID_DIR/backend.pid"
    fi
fi

if [ "$backend_started" = false ]; then
    # 检查端口
    if is_port_in_use $BACKEND_PORT; then
        echo -e "${YELLOW}  ⚠ 端口 $BACKEND_PORT 已被占用，跳过启动后端${NC}"
        echo -e "${YELLOW}    如需重启，请先运行: bash stop.sh${NC}"
    else
        # 检查 .env 文件
        if [ ! -f "$BACKEND_DIR/.env" ]; then
            echo -e "${RED}  ✗ 未找到 backend/.env 文件${NC}"
            echo -e "${YELLOW}  请先复制并配置: cp backend/.env.example backend/.env${NC}"
            exit 1
        fi

        # 检查 uvicorn
        if ! command -v uvicorn &>/dev/null; then
            echo -e "${RED}  ✗ 未找到 uvicorn 命令${NC}"
            echo -e "${YELLOW}  请先安装依赖: cd backend && pip install -r requirements.txt${NC}"
            exit 1
        fi

        # 启动后端（后台运行）
        cd "$BACKEND_DIR"
        nohup uvicorn app.main:app --reload --host 0.0.0.0 --port $BACKEND_PORT \
            > "$LOG_DIR/backend.log" 2>&1 &
        backend_pid=$!
        echo "$backend_pid" > "$PID_DIR/backend.pid"
        cd "$SCRIPT_DIR"

        echo -e "${GREEN}  ✓ 后端启动成功 (PID: $backend_pid)${NC}"
        echo -e "${GREEN}    日志: logs/backend.log${NC}"
    fi
fi

echo ""

# ========================
# 启动前端
# ========================
echo -e "${CYAN}[2/2] 启动前端服务 (Vue 3 + Vite)...${NC}"

# 检查是否已在运行
frontend_started=false
if [ -f "$PID_DIR/frontend.pid" ]; then
    frontend_pid=$(cat "$PID_DIR/frontend.pid")
    if is_pid_running "$frontend_pid"; then
        echo -e "${YELLOW}  ⚠ 前端已在运行 (PID: $frontend_pid, 端口: $FRONTEND_PORT)${NC}"
        frontend_started=true
    else
        rm -f "$PID_DIR/frontend.pid"
    fi
fi

if [ "$frontend_started" = false ]; then
    # 检查端口
    if is_port_in_use $FRONTEND_PORT; then
        echo -e "${YELLOW}  ⚠ 端口 $FRONTEND_PORT 已被占用，跳过启动前端${NC}"
        echo -e "${YELLOW}    如需重启，请先运行: bash stop.sh${NC}"
    else
        # 检查 node
        if ! command -v node &>/dev/null; then
            echo -e "${RED}  ✗ 未找到 node 命令，请先安装 Node.js${NC}"
            exit 1
        fi

        # 检查 node_modules
        if [ ! -d "$FRONTEND_DIR/node_modules" ]; then
            echo -e "${YELLOW}  ⚠ 未找到 node_modules，正在安装依赖...${NC}"
            cd "$FRONTEND_DIR"
            npm install
            cd "$SCRIPT_DIR"
        fi

        # 启动前端（后台运行）
        cd "$FRONTEND_DIR"
        nohup npm run dev > "$LOG_DIR/frontend.log" 2>&1 &
        frontend_pid=$!
        echo "$frontend_pid" > "$PID_DIR/frontend.pid"
        cd "$SCRIPT_DIR"

        echo -e "${GREEN}  ✓ 前端启动成功 (PID: $frontend_pid)${NC}"
        echo -e "${GREEN}    日志: logs/frontend.log${NC}"
    fi
fi

# ========================
# 启动后检查
# ========================
echo ""
echo -e "${BLUE}----------------------------------------${NC}"
echo -e "${BLUE}  等待服务就绪...${NC}"
sleep 3

echo ""
echo -e "${GREEN}========================================${NC}"
echo -e "${GREEN}   启动完成！${NC}"
echo -e "${GREEN}========================================${NC}"
echo ""
echo -e "  ${CYAN}前端地址:${NC} http://localhost:$FRONTEND_PORT"
echo -e "  ${CYAN}后端 API:${NC} http://localhost:$BACKEND_PORT"
echo -e "  ${CYAN}API 文档:${NC} http://localhost:$BACKEND_PORT/docs"
echo ""
echo -e "  ${YELLOW}查看日志:${NC}"
echo -e "    tail -f logs/backend.log    # 后端日志"
echo -e "    tail -f logs/frontend.log   # 前端日志"
echo ""
echo -e "  ${YELLOW}停止服务:${NC} bash stop.sh"
echo ""
