#!/bin/bash
# 黄金价格更新脚本
# 用法: ./update-price.sh <价格>

set -e

WORKSPACE="/root/.openclaw/workspace"
DATA_DIR="$WORKSPACE/data"
PRICE_FILE="$DATA_DIR/au9999_price.txt"

# 检查参数
if [ $# -ne 1 ]; then
    echo "用法: $0 <黄金价格>"
    echo "示例: $0 1050.50"
    exit 1
fi

NEW_PRICE="$1"

# 验证价格格式
if ! [[ "$NEW_PRICE" =~ ^[0-9]+(\.[0-9]+)?$ ]]; then
    echo "错误: 价格格式无效 '$NEW_PRICE'"
    echo "请使用数字格式，如: 1050.50"
    exit 1
fi

# 创建数据目录（如果不存在）
mkdir -p "$DATA_DIR"

# 备份旧价格（如果存在）
if [ -f "$PRICE_FILE" ]; then
    OLD_PRICE=$(cat "$PRICE_FILE" | tr -d '[:space:]')
    if [ -n "$OLD_PRICE" ]; then
        echo "旧价格: $OLD_PRICE 元/克"
        
        # 计算涨跌幅
        if command -v bc &> /dev/null; then
            CHANGE=$(echo "scale=4; ($NEW_PRICE - $OLD_PRICE) / $OLD_PRICE * 100" | bc)
            echo "涨跌幅: $CHANGE%"
        fi
    fi
fi

# 写入新价格
echo "$NEW_PRICE" > "$PRICE_FILE"
echo ""
echo "✅ 价格已更新: $NEW_PRICE 元/克"
echo "📁 价格文件: $PRICE_FILE"
echo ""

# 提示手动触发检查
echo "💡 提示: 运行以下命令立即检查是否触发预警:"
echo "   /root/.openclaw/workspace/cron/gold-monitor.sh"
echo ""
