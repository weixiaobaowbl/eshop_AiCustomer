#!/bin/bash

# ============================================
# 智能客服平台 - 一键停止脚本
# 停止前端 (Vue 3) + 后端 (FastAPI)
# ============================================

# 颜色定义
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
CYAN='\033[0;36m'
NC='\033[0m'

# 获取脚本所在目录
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$SCRIPT_DIR"

# 配置
PID_DIR="$SCRIPT_DIR/.pids"
BACKEND_PORT=8000
FRONTEND_PORT=5173

# 打印 Banner
echo ""
echo -e "${BLUE}========================================${NC}"
echo -e "${BLUE}   智能客服平台 - 停止脚本${NC}"
echo -e "${BLUE}========================================${NC}"
echo ""

# 检查进程是否在运行
is_pid_running() {
    local pid=$1
    [ -n "$pid" ] && kill -0 "$pid" 2>/dev/null
}

# 通过端口查找 PID（兜底方案）
find_pid_by_port() {
    local port=$1
    local pid=""
    if command -v netstat &>/dev/null; then
        pid=$(netstat -ano 2>/dev/null | grep -E "[:.]${port}[[:space:]]" | grep -i "LISTEN" | awk '{print $5}' | head -1)
    fi
    echo "$pid"
}

# 杀进程及其子进程
kill_process_tree() {
    local pid=$1
    local name=$2

    if ! is_pid_running "$pid"; then
        echo -e "${YELLOW}  ⚠ $name 进程 (PID: $pid) 已不存在${NC}"
        return 1
    fi

    # 先杀子进程（递归查找）
    local children=$(ps --ppid "$pid" -o pid= 2>/dev/null | tr -d ' ')
    if [ -n "$children" ]; then
        for child in $children; do
            # 递归杀子进程的子进程
            local grandchildren=$(ps --ppid "$child" -o pid= 2>/dev/null | tr -d ' ')
            if [ -n "$grandchildren" ]; then
                for grandchild in $grandchildren; do
                    kill -9 "$grandchild" 2>/dev/null
                done
            fi
            kill -9 "$child" 2>/dev/null
        done
        sleep 0.5
    fi

    # 杀主进程
    kill -9 "$pid" 2>/dev/null

    # 等待进程退出（最多 3 秒）
    local count=0
    while is_pid_running "$pid" && [ $count -lt 6 ]; do
        sleep 0.5
        count=$((count + 1))
    done

    if is_pid_running "$pid"; then
        echo -e "${RED}  ✗ $name 停止失败 (PID: $pid)${NC}"
        return 1
    else
        echo -e "${GREEN}  ✓ $name 已停止 (PID: $pid)${NC}"
        return 0
    fi
}

# ========================
# 停止后端
# ========================
echo -e "${CYAN}[1/2] 停止后端服务 (FastAPI)...${NC}"

backend_stopped=false
if [ -f "$PID_DIR/backend.pid" ]; then
    backend_pid=$(cat "$PID_DIR/backend.pid")
    if kill_process_tree "$backend_pid" "后端"; then
        backend_stopped=true
    fi
    rm -f "$PID_DIR/backend.pid"
else
    echo -e "${YELLOW}  ⚠ 未找到后端 PID 文件${NC}"
fi

# 兜底：检查端口是否还在占用（总是执行）
port_pid=$(find_pid_by_port $BACKEND_PORT)
if [ -n "$port_pid" ]; then
    echo -e "${YELLOW}  ⚠ 端口 $BACKEND_PORT 仍被占用 (PID: $port_pid)，强制停止...${NC}"
    taskkill //PID $port_pid //F 2>/dev/null
    kill -9 "$port_pid" 2>/dev/null
    sleep 1

    # 再次检查
    port_pid=$(find_pid_by_port $BACKEND_PORT)
    if [ -n "$port_pid" ]; then
        echo -e "${RED}  ✗ 后端停止失败，端口 $BACKEND_PORT 仍被占用 (PID: $port_pid)${NC}"
        echo -e "${YELLOW}    请手动停止: taskkill //PID $port_pid //F${NC}"
    else
        echo -e "${GREEN}  ✓ 后端端口 $BACKEND_PORT 已释放${NC}"
    fi
else
    echo -e "${GREEN}  ✓ 后端端口 $BACKEND_PORT 已释放${NC}"
fi

echo ""

# ========================
# 停止前端
# ========================
echo -e "${CYAN}[2/2] 停止前端服务 (Vue 3 + Vite)...${NC}"

frontend_stopped=false
if [ -f "$PID_DIR/frontend.pid" ]; then
    frontend_pid=$(cat "$PID_DIR/frontend.pid")
    if kill_process_tree "$frontend_pid" "前端"; then
        frontend_stopped=true
    fi
    rm -f "$PID_DIR/frontend.pid"
else
    echo -e "${YELLOW}  ⚠ 未找到前端 PID 文件${NC}"
fi

# 兜底：检查端口（总是执行）
port_pid=$(find_pid_by_port $FRONTEND_PORT)
if [ -n "$port_pid" ]; then
    echo -e "${YELLOW}  ⚠ 端口 $FRONTEND_PORT 仍被占用 (PID: $port_pid)，强制停止...${NC}"
    taskkill //PID $port_pid //F 2>/dev/null
    kill -9 "$port_pid" 2>/dev/null
    sleep 1

    # 再次检查
    port_pid=$(find_pid_by_port $FRONTEND_PORT)
    if [ -n "$port_pid" ]; then
        echo -e "${RED}  ✗ 前端停止失败，端口 $FRONTEND_PORT 仍被占用 (PID: $port_pid)${NC}"
        echo -e "${YELLOW}    请手动停止: taskkill //PID $port_pid //F${NC}"
    else
        echo -e "${GREEN}  ✓ 前端端口 $FRONTEND_PORT 已释放${NC}"
    fi
else
    echo -e "${GREEN}  ✓ 前端端口 $FRONTEND_PORT 已释放${NC}"
fi

# ========================
# 清理
# ========================
rm -f "$PID_DIR/backend.pid" "$PID_DIR/frontend.pid"

echo ""
echo -e "${GREEN}========================================${NC}"
echo -e "${GREEN}   所有服务已停止${NC}"
echo -e "${GREEN}========================================${NC}"
echo ""
echo -e "  ${YELLOW}重新启动:${NC} bash start.sh"
echo ""
