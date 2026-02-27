# Gold Price Monitor - 黄金价格监控 Skill

[![OpenClaw Skill](https://img.shields.io/badge/OpenClaw-Skill-blue)](https://openclaw.ai)
[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](https://opensource.org/licenses/MIT)

这是一个用于 [OpenClaw](https://openclaw.ai) 的 AI Agent Skill，用于监控上海黄金交易所 AU9999 黄金价格，支持价格阈值预警和涨跌幅监控。

## 功能特性

- 📊 **价格监控** - 定时检查上海黄金交易所 AU9999 价格
- 🔔 **智能预警** - 基于价格阈值或涨跌幅触发预警
- 📱 **通知推送** - 支持飞书等多渠道通知
- 🕐 **定时任务** - 可配置监控频率（默认10分钟）
- 📝 **历史记录** - 自动记录价格变化和预警日志

## 安装使用

### 1. 克隆到 OpenClaw Workspace

```bash
cd ~/.openclaw/workspace/skills
git clone https://github.com/yourusername/gold-price-monitor.git
```

### 2. 初始化监控脚本

```bash
cd gold-price-monitor
chmod +x scripts/*.sh
./scripts/setup-monitor.sh
```

### 3. 配置 Cron 定时任务

使用 OpenClaw 的 cron 工具创建定时任务：

```json
{
  "name": "gold-price-monitor",
  "schedule": {
    "kind": "every",
    "everyMs": 600000
  },
  "payload": {
    "kind": "systemEvent",
    "text": "执行黄金价格监控检查"
  },
  "sessionTarget": "main"
}
```

### 4. 更新价格数据

手动更新当前黄金价格：

```bash
./scripts/update-price.sh 1050.50
```

## 配置参数

| 参数 | 默认值 | 说明 |
|------|--------|------|
| `LOW_THRESHOLD` | 1030 | 低价预警阈值（元/克） |
| `HIGH_THRESHOLD` | 1130 | 高价预警阈值（元/克） |
| `CHANGE_THRESHOLD` | 5 | 涨跌幅预警阈值（%） |
| `CHECK_INTERVAL` | 600000 | 检查间隔（毫秒，默认10分钟） |

## 文件结构

```
gold-price-monitor/
├── README.md                 # 项目说明
├── LICENSE                   # 开源协议
├── SKILL.md                  # OpenClaw Skill 定义
├── config.yaml              # 配置文件（可选）
├── scripts/                   # 脚本目录
│   ├── setup-monitor.sh     # 初始化脚本
│   ├── gold-monitor.sh      # 监控主脚本
│   └── update-price.sh      # 价格更新脚本
├── references/              # 参考文档
│   └── thresholds.md        # 阈值配置说明
└── data/                    # 数据目录（运行后生成）
    ├── au9999_price.txt     # 当前价格
    ├── price_history.txt    # 价格历史
    └── price_alerts.log     # 预警日志
```

## 预警条件

1. **低价预警**: 当前价格 ≤ 1030元/克
2. **高价预警**: 当前价格 ≥ 1130元/克  
3. **涨跌幅预警**: 30分钟内涨跌幅度 ≥ 5%

## 通知方式

预警通过以下方式发送：
- 飞书消息（通过 OpenClaw 的 message 工具）
- 日志文件记录

## 常见问题

**Q: 如何修改预警阈值？**  
A: 编辑 `scripts/gold-monitor.sh` 中的 `LOW_THRESHOLD`、`HIGH_THRESHOLD`、`CHANGE_THRESHOLD` 变量。

**Q: 如何调整检查频率？**  
A: 使用 OpenClaw 的 `cron` 工具更新定时任务的 `everyMs` 参数。

**Q: 如何查看历史记录？**  
A: 查看 `data/price_history.txt` 和 `data/price_alerts.log` 文件。

## 技术栈

- **Shell** - 监控脚本
- **OpenClaw** - AI Agent 框架
- **Cron** - 定时任务调度

## 许可证

[MIT](LICENSE) © 2024

## 相关链接

- [OpenClaw 官网](https://openclaw.ai)
- [OpenClaw 文档](https://docs.openclaw.ai)
- [上海黄金交易所](https://www.sge.com.cn)

---

**注意**: 本 Skill 仅供学习和技术交流使用，黄金价格数据仅供参考，不构成投资建议。