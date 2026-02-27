#!/bin/bash
# 黄金价格监控系统初始化脚本

set -e

WORKSPACE="/root/.openclaw/workspace"
DATA_DIR="$WORKSPACE/data"
CRON_DIR="$WORKSPACE/cron"

echo "🚀 初始化黄金价格监控系统..."

# 创建必要目录
mkdir -p "$DATA_DIR" "$CRON_DIR"

# 创建价格文件模板（如果用户没有创建）
PRICE_FILE="$DATA_DIR/au9999_price.txt"
if [ ! -f "$PRICE_FILE" ]; then
    echo "1050.00" > "$PRICE_FILE"
    echo "✅ 创建价格文件模板: $PRICE_FILE"
    echo "   ⚠️  请手动更新价格文件中的当前AU9999价格"
else
    echo "✅ 价格文件已存在: $PRICE_FILE"
fi

# 创建历史记录文件
HISTORY_FILE="$DATA_DIR/price_history.txt"
if [ ! -f "$HISTORY_FILE" ]; then
    touch "$HISTORY_FILE"
    echo "✅ 创建历史记录文件: $HISTORY_FILE"
else
    echo "✅ 历史记录文件已存在: $HISTORY_FILE"
fi

# 创建预警日志文件
ALERT_LOG="$DATA_DIR/price_alerts.log"
if [ ! -f "$ALERT_LOG" ]; then
    touch "$ALERT_LOG"
    echo "✅ 创建预警日志文件: $ALERT_LOG"
else
    echo "✅ 预警日志文件已存在: $ALERT_LOG"
fi

# 复制监控脚本到cron目录
SCRIPT_SOURCE="$WORKSPACE/skills/gold-price-monitor/scripts/gold-monitor.sh"
SCRIPT_DEST="$CRON_DIR/gold-monitor.sh"

if [ -f "$SCRIPT_SOURCE" ]; then
    cp "$SCRIPT_SOURCE" "$SCRIPT_DEST"
    chmod +x "$SCRIPT_DEST"
    echo "✅ 安装监控脚本: $SCRIPT_DEST"
else
    echo "❌ 监控脚本源文件不存在: $SCRIPT_SOURCE"
    exit 1
fi

echo ""
echo "📋 初始化完成！下一步："
echo ""
echo "1. 更新价格数据:"
echo "   echo '当前AU9999价格' > $PRICE_FILE"
echo ""
echo "2. 手动测试监控脚本:"
echo "   $SCRIPT_DEST"
echo ""
echo "3. 设置定时任务 (每10分钟检查一次):"
echo "   使用 cron 工具创建定时任务"
echo ""
