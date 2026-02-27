---
name: gold-price-monitor
description: 黄金价格监控与预警系统，用于监控上海黄金交易所AU9999价格。当用户询问关于黄金价格监控、积存金监控、AU9999监控、设置价格预警等需求时使用此skill。支持设置价格阈值监控、涨跌幅监控，以及通过飞书等渠道发送预警通知。
---

# Gold Price Monitor - 黄金价格监控

## 功能概述

本skill提供完整的黄金价格监控能力，包括：

1. **价格监控** - 定时检查上海黄金交易所AU9999价格
2. **预警触发** - 基于价格阈值或涨跌幅触发预警
3. **通知发送** - 通过飞书等渠道发送预警消息

## 使用方式

### 1. 初始化监控系统

当用户需要设置监控时，执行以下步骤：

```bash
# 1. 创建cron任务目录
mkdir -p /root/.openclaw/workspace/cron

# 2. 创建监控脚本
cat > /root/.openclaw/workspace/cron/gold-monitor.sh << 'EOF'
#!/bin/bash
# 黄金价格监控脚本

PRICE_FILE="/root/.openclaw/workspace/data/au9999_price.txt"
ALERT_LOG="/root/.openclaw/workspace/data/price_alerts.log"

# 阈值设置
LOW_THRESHOLD=1030
HIGH_THRESHOLD=1130
CHANGE_THRESHOLD=5  # 5%

# 读取当前价格
if [ ! -f "$PRICE_FILE" ]; then
    echo "$(date): 价格文件不存在" >> "$ALERT_LOG"
    exit 1
fi

CURRENT_PRICE=$(cat "$PRICE_FILE" | tr -d '[:space:]')
if ! [[ "$CURRENT_PRICE" =~ ^[0-9]+(\.[0-9]+)?$ ]]; then
    echo "$(date): 价格格式无效: $CURRENT_PRICE" >> "$ALERT_LOG"
    exit 1
fi

# 读取历史价格（用于计算涨跌幅）
HISTORY_FILE="/root/.openclaw/workspace/data/price_history.txt"
if [ -f "$HISTORY_FILE" ]; then
    PREV_PRICE=$(tail -1 "$HISTORY_FILE" | awk '{print $2}')
    if [ -n "$PREV_PRICE" ] && [ "$PREV_PRICE" != "0" ]; then
        CHANGE=$(echo "scale=4; ($CURRENT_PRICE - $PREV_PRICE) / $PREV_PRICE * 100" | bc)
        CHANGE_ABS=$(echo "scale=4; if($CHANGE<0) -1*$CHANGE else $CHANGE" | bc)
    fi
fi

# 记录价格历史
echo "$(date '+%Y-%m-%d %H:%M:%S') $CURRENT_PRICE" >> "$HISTORY_FILE"

# 检查预警条件
ALERT_MSG=""
ALERT_TYPE=""

if (( $(echo "$CURRENT_PRICE <= $LOW_THRESHOLD" | bc -l) )); then
    ALERT_MSG="⚠️ 黄金价格预警: AU9999当前价格 ${CURRENT_PRICE}元/克，低于阈值 ${LOW_THRESHOLD}元"
    ALERT_TYPE="low"
elif (( $(echo "$CURRENT_PRICE >= $HIGH_THRESHOLD" | bc -l) )); then
    ALERT_MSG="⚠️ 黄金价格预警: AU9999当前价格 ${CURRENT_PRICE}元/克，高于阈值 ${HIGH_THRESHOLD}元"
    ALERT_TYPE="high"
fi

# 检查涨跌幅（30分钟内）
if [ -n "$CHANGE_ABS" ] && (( $(echo "$CHANGE_ABS >= $CHANGE_THRESHOLD" | bc -l) )); then
    CHANGE_DIR="上涨"
    if (( $(echo "$CHANGE < 0" | bc -l) )); then
        CHANGE_DIR="下跌"
    fi
    ALERT_MSG="${ALERT_MSG}\n📊 涨跌幅预警: 30分钟内${CHANGE_DIR} ${CHANGE_ABS}% (从 ${PREV_PRICE} 到 ${CURRENT_PRICE})"
fi

# 发送预警（如果有）
if [ -n "$ALERT_MSG" ]; then
    # 使用OpenClaw的消息发送功能
    echo "$(date): $ALERT_MSG" >> "$ALERT_LOG"
    
    # 这里可以调用飞书或其他通知渠道
    # 实际发送通过OpenClaw的message工具完成
fi
EOF

chmod +x /root/.openclaw/workspace/cron/gold-monitor.sh
```

### 2. 设置Cron定时任务

使用 `cron` 工具创建定时监控：

```json
{
  "name": "gold-price-monitor",
  "schedule": {
    "kind": "every",
    "everyMs": 600000  // 10分钟
  },
  "payload": {
    "kind": "systemEvent",
    "text": "执行黄金价格监控检查"
  },
  "sessionTarget": "main"
}
```

### 3. 更新价格数据

用户需要手动更新价格文件：

```bash
echo "1050.50" > /root/.openclaw/workspace/data/au9999_price.txt
```

### 4. 手动触发检查

可随时手动执行检查脚本：

```bash
/root/.openclaw/workspace/cron/gold-monitor.sh
```

## 文件结构

```
/root/.openclaw/workspace/
├── cron/
│   └── gold-monitor.sh          # 监控脚本
├── data/
│   ├── au9999_price.txt         # 当前价格（手动更新）
│   ├── price_history.txt        # 价格历史
│   └── price_alerts.log         # 预警日志
└── skills/
    └── gold-price-monitor/      # 本skill
        └── SKILL.md
```

## 配置参数

| 参数 | 默认值 | 说明 |
|------|--------|------|
| LOW_THRESHOLD | 1030 | 低价预警阈值（元/克） |
| HIGH_THRESHOLD | 1130 | 高价预警阈值（元/克） |
| CHANGE_THRESHOLD | 5 | 涨跌幅预警阈值（%） |
| 检查间隔 | 10分钟 | Cron任务执行间隔 |

## 预警条件

1. **低价预警**: 当前价格 ≤ 1030元/克
2. **高价预警**: 当前价格 ≥ 1130元/克
3. **涨跌幅预警**: 30分钟内涨跌幅度 ≥ 5%

## 通知方式

预警通过以下方式发送：
- 飞书消息（通过OpenClaw的message工具）
- 日志文件记录

## 常见问题

**Q: 如何更新黄金价格？**
A: 手动编辑 `/root/.openclaw/workspace/data/au9999_price.txt` 文件，写入当前价格。

**Q: 如何修改预警阈值？**
A: 编辑监控脚本中的 `LOW_THRESHOLD`、`HIGH_THRESHOLD`、`CHANGE_THRESHOLD` 变量。

**Q: 如何调整检查频率？**
A: 使用 `cron` 工具更新定时任务的 `everyMs` 参数。

**Q: 如何查看历史记录？**
A: 查看 `/root/.openclaw/workspace/data/price_history.txt` 和 `price_alerts.log`。
