# Consensus Protocol Plugin

> 在 Agent 与人的对话中建立、验证和维护共识

## 问题

在 Agent 与人的对话中，不存在原生的共识机制。共识被当作对话的自然副产品，但对话协议本身不保证共识的建立、验证和维护。

常见症状：
- 讨论点分散，有些被解决，有些被跳过
- 长对话后遗忘哪些已确认、哪些悬空
- Agent 的同意可能是社会性迎合，而非真实共识
- 沉默被误读为同意
- 上游共识被推翻时，下游共识未被级联重审

## 解决方案

共识协议插件在对话协议层面引入**共识原语**：

1. **结构化确认格式** — 使共识显式、可追溯，通过必须填写的 `reservations`（保留意见）字段防止迎合
2. **依赖图 + 级联失效** — 当上游共识被修改时，自动标记所有下游共识为待重审
3. **对抗性审计** — Agent 扮演反对者，主动寻找共识中的逻辑漏洞和迎合模式
4. **自动感知** — SessionStart hook 始终在线，无需手动触发

## 安装

将 `consensus-plugin/` 目录安装为 Claude Code 插件。

## 使用

### 自动化（第 1 层）
插件安装后自动生效。共识账本文件位于项目根目录的 `.consensus/ledger.json`。

### 手动命令（第 2 层）
- `当前共识是什么` / `check consensus` — 查看共识状态摘要
- `检查共识` / `audit consensus` — 运行对抗性审计
- Agent 会在关键节点（形成方案前、检测到冲突时）主动提示

### Superpowers 集成（第 3 层）
如果同时安装了 Superpowers 插件，共识检查会自动注入到工作流门控点。

## 共识状态

| 状态 | 含义 |
|------|------|
| `proposed` | 讨论点被提出 |
| `discussing` | 正在讨论中 |
| `confirmed` | 达成结构化共识 |
| `disputed` | 明确存在分歧 |
| `deferred` | 明确搁置 |
| `unclear` | 一方无法理解 |
| `stale` | 沉默超时（连续 5 轮未提及） |
| `unstable` | 依赖的上游共识被修改 |
| `superseded` | 被新共识替代 |
| `abandoned` | 明确废弃 |

## 文件结构

```
consensus-plugin/
├── CLAUDE.md
├── README.md
├── hooks/
│   ├── hooks.json
│   └── session-start.md
├── skills/
│   ├── consensus-track/SKILL.md
│   ├── consensus-check/SKILL.md
│   ├── consensus-audit/SKILL.md
│   └── consensus-bridge/SKILL.md
└── schemas/
    └── consensus-ledger.schema.json
```
