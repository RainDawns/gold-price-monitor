#!/bin/bash
# 黄金价格监控脚本 - Gold Price Monitor
# 监控上海黄金交易所AU9999价格

set -e

# 配置路径
PRICE_FILE="/root/.openclaw/workspace/data/au9999_price.txt"
HISTORY_FILE="/root/.openclaw/workspace/data/price_history.txt"
ALERT_LOG="/root/.openclaw/workspace/data/price_alerts.log"
SESSION_KEY_FILE="/root/.openclaw/workspace/data/session_key.txt"

# 阈值配置
LOW_THRESHOLD=1030
HIGH_THRESHOLD=1130
CHANGE_THRESHOLD=5  # 5%

# 确保数据目录存在
mkdir -p "$(dirname "$PRICE_FILE")"

# 检查价格文件是否存在
if [ ! -f "$PRICE_FILE" ]; then
    echo "$(date '+%Y-%m-%d %H:%M:%S'): 价格文件不存在: $PRICE_FILE" >> "$ALERT_LOG"
    echo "请创建价格文件并写入当前AU9999价格"
    exit 1
fi

# 读取当前价格
CURRENT_PRICE=$(cat "$PRICE_FILE" | tr -d '[:space:]')

# 验证价格格式
if ! [[ "$CURRENT_PRICE" =~ ^[0-9]+(\.[0-9]+)?$ ]]; then
    echo "$(date '+%Y-%m-%d %H:%M:%S'): 价格格式无效: $CURRENT_PRICE" >> "$ALERT_LOG"
    exit 1
fi

# 读取历史价格计算涨跌幅
PREV_PRICE=""
CHANGE=""
CHANGE_ABS=""

if [ -f "$HISTORY_FILE" ]; then
    # 获取30分钟前的记录（约3条记录前，假设每10分钟一次）
    PREV_RECORD=$(tail -4 "$HISTORY_FILE" | head -1)
    if [ -n "$PREV_RECORD" ]; then
        PREV_PRICE=$(echo "$PREV_RECORD" | awk '{print $3}')
        if [ -n "$PREV_PRICE" ] && [ "$PREV_PRICE" != "0" ] 2>/dev/null; then
            # 计算涨跌幅
            CHANGE=$(echo "scale=4; ($CURRENT_PRICE - $PREV_PRICE) / $PREV_PRICE * 100" | bc 2>/dev/null || echo "")
            if [ -n "$CHANGE" ]; then
                CHANGE_ABS=$(echo "scale=4; if($CHANGE<0) -1*$CHANGE else $CHANGE" | bc 2>/dev/null || echo "")
            fi
        fi
    fi
fi

# 记录价格历史
echo "$(date '+%Y-%m-%d %H:%M:%S') $CURRENT_PRICE" >> "$HISTORY_FILE"

# 限制历史记录数量（保留最近1000条）
if [ -f "$HISTORY_FILE" ]; then
    tail -1000 "$HISTORY_FILE" > "$HISTORY_FILE.tmp" && mv "$HISTORY_FILE.tmp" "$HISTORY_FILE"
fi

# 检查预警条件
ALERT_MSG=""
ALERT_TYPE=""

# 低价预警
if (( $(echo "$CURRENT_PRICE <= $LOW_THRESHOLD" | bc -l) )); then
    ALERT_MSG="⚠️ 黄金价格预警: AU9999当前价格 ${CURRENT_PRICE}元/克，低于阈值 ${LOW_THRESHOLD}元"
    ALERT_TYPE="low"
# 高价预警
elif (( $(echo "$CURRENT_PRICE >= $HIGH_THRESHOLD" | bc -l) )); then
    ALERT_MSG="⚠️ 黄金价格预警: AU9999当前价格 ${CURRENT_PRICE}元/克，高于阈值 ${HIGH_THRESHOLD}元"
    ALERT_TYPE="high"
fi

# 涨跌幅预警
if [ -n "$CHANGE_ABS" ] && (( $(echo "$CHANGE_ABS >= $CHANGE_THRESHOLD" | bc -l) )); then
    CHANGE_DIR="上涨"
    if (( $(echo "$CHANGE < 0" | bc -l) )); then
        CHANGE_DIR="下跌"
    fi
    if [ -n "$ALERT_MSG" ]; then
        ALERT_MSG="${ALERT_MSG}
📊 同时触发涨跌幅预警: 30分钟内${CHANGE_DIR} ${CHANGE_ABS}% (从 ${PREV_PRICE} 到 ${CURRENT_PRICE})"
    else
        ALERT_MSG="📊 黄金价格涨跌幅预警: AU9999在30分钟内${CHANGE_DIR} ${CHANGE_ABS}% (从 ${PREV_PRICE} 到 ${CURRENT_PRICE})"
        ALERT_TYPE="change"
    fi
fi

# 输出检查结果
if [ -n "$ALERT_MSG" ]; then
    echo "$(date '+%Y-%m-%d %H:%M:%S'): $ALERT_MSG" | tee -a "$ALERT_LOG"
    
    # 如果有session key，尝试发送消息
    if [ -f "$SESSION_KEY_FILE" ]; then
        SESSION_KEY=$(cat "$SESSION_KEY_FILE" | tr -d '[:space:]')
        if [ -n "$SESSION_KEY" ]; then
            echo "需要发送预警通知到会话: $SESSION_KEY"
            # 这里可以集成OpenClaw的消息发送功能
        fi
    fi
    
    exit 0
else
    echo "$(date '+%Y-%m-%d %H:%M:%S'): 价格检查完成 - 当前价格 ${CURRENT_PRICE}元，无预警"
    exit 0
fi
