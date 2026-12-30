#!/bin/bash
# uninstall_lvua_agent.sh
# 整合：终止 LVUAAgent / DLP 相关进程 + 删除安装目录
# 来源整合：
#   - 进程列表来自用户截图
#   - 删除步骤来自 https://gist.github.com/sunsheng/12cab399b4bae604428eb94b356e73f7
#
# 注意：
#   1. 需要 root 权限运行
#   2. 删除目录部分主要针对 macOS（使用 chflags）
#   3. 操作不可逆，请谨慎执行

set -e

INSTALL_PATH="/opt/LVUAAgentInstBaseRoot"

PROCESSES=(
  "dvc-daemon-exe"
  "dvc-core-exe"
  "dvc-filemonitorcontroller-exe"
  "dlpservice"
  "dlpcheck"
  "dlpocr"
  "LVS"          # 来自 Gist 的匹配
)

echo "=========================================="
echo " LVUAAgent 卸载脚本"
echo "=========================================="
echo ""

# 检查是否为 root
if [[ $EUID -ne 0 ]]; then
  echo "错误：请使用 sudo 运行此脚本"
  exit 1
fi

# 1. 终止相关进程
echo "[1/3] 终止相关进程..."
for proc in "${PROCESSES[@]}"; do
  echo -n "  正在终止 ${proc} ... "
  if pkill -9 -f "${proc}" 2>/dev/null; then
    echo "成功"
  else
    echo "未找到"
  fi
done

# 额外尝试通过 ps + kill 方式（兼容 Gist 风格）
echo "  补充检查并终止 LVS 相关进程..."
pids=$(ps -ef | grep -i '[L]VS' | awk '{print $2}' || true)
if [[ -n "$pids" ]]; then
  echo "$pids" | xargs kill -9 2>/dev/null || true
  echo "  已处理 LVS 相关进程"
else
  echo "  未发现额外 LVS 进程"
fi

echo ""

# 2. 移除 macOS 系统锁定标志（如果存在 chflags 命令）
echo "[2/3] 处理目录权限..."
if [[ -d "$INSTALL_PATH" ]]; then
  if command -v chflags >/dev/null 2>&1; then
    echo "  检测到 macOS，移除不可变标志..."
    chflags -R noschg "$INSTALL_PATH" 2>/dev/null || true
    echo "  标志已移除"
  else
    echo "  当前系统无 chflags 命令（可能是 Linux），跳过"
  fi
else
  echo "  目录不存在，跳过权限处理"
fi

echo ""

# 3. 删除安装目录
echo "[3/3] 删除安装目录..."
if [[ -d "$INSTALL_PATH" ]]; then
  echo "  正在删除 $INSTALL_PATH ..."
  rm -rf "$INSTALL_PATH"
  if [[ ! -d "$INSTALL_PATH" ]]; then
    echo "  删除成功"
  else
    echo "  警告：目录可能未完全删除，请手动检查"
  fi
else
  echo "  目录已不存在，无需删除"
fi

echo ""
echo "=========================================="
echo " 操作完成"
echo "=========================================="
echo ""
echo "建议后续检查："
echo "  1. ps aux | grep -E 'dvc-|dlp|LVS|LVUA'"
echo "  2. ls -la /opt/ | grep LVUA"
echo ""
echo "如需彻底清理，还可检查："
echo "  - LaunchDaemons / LaunchAgents（macOS）"
echo "  - systemd 服务（Linux）"
echo "  - /Library/LaunchDaemons 等位置"