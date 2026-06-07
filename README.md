# Consensus Protocol

**Protocol-level consensus primitives for AI-Agent conversations.**  
Establish, verify, and maintain structured consensus between humans and AI agents.

> Cross-platform: Claude Code · Hermes Agent · Codex CLI · OpenClaw

---

## English

### What is Consensus Protocol?

In conversations between humans and AI agents, there is **no native consensus mechanism**. Agreement is treated as a natural byproduct of dialogue — but dialogue protocols themselves provide no guarantees about whether consensus was actually reached, recorded, or maintained.

The Consensus Protocol solves this by introducing **consensus primitives** into the agent's conversation layer, enabling:

1. **Establish consensus** — Structured confirmation format that makes agreements explicit and traceable
2. **Verify consensus** — Adversarial audits that distinguish genuine consensus from sycophantic agreement
3. **Maintain consensus** — Dependency graphs with cascading invalidation when upstream decisions change
4. **Repair consensus** — Conflict detection with nearest stable ancestor recovery

### The 3-Layer Model

| Layer | Mechanism | Trigger |
|-------|-----------|---------|
| **Layer 1 — Passive Awareness** | Session-injected consensus tracking instructions | Automatic on every conversation |
| **Layer 2 — Explicit Operations** | `check consensus` / `audit consensus` | User command or agent-initiated |
| **Layer 3 — Workflow Gating** | Injected into brainstorming/planning/verification gates | Optional, at workflow milestones |

### 10 Consensus States

| Status | Meaning |
|--------|---------|
| `proposed` | A point has been raised for discussion |
| `discussing` | Under active discussion |
| `confirmed` | Structured consensus reached |
| `disputed` | Explicit disagreement |
| `deferred` | Explicitly postponed (both parties agree) |
| `unclear` | One party cannot understand |
| `stale` | Silence timeout (5 rounds without mention) |
| `unstable` | An upstream dependency was modified |
| `superseded` | Replaced by a newer consensus point |
| `abandoned` | Explicitly declared no longer relevant |

### Anti-Sycophancy Design

The structured confirmation format requires **all 5 fields** to be filled:

1. **Statement** — Precise, verifiable claim
2. **Reasoning** — Complete reasoning chain (must be longer than the statement)
3. **Reservations** — Known risks and edge cases (anti-sycophancy field — **cannot be empty**)
4. **Dependencies** — Links to other consensus points this depends on
5. **Confidence** — `high` | `medium` | `low` | `uncertain`

> **Key principle:** Silence ≠ Agreement. Only explicit structured confirmation marks a point as `confirmed`.

### Design Principles

1. Consensus is infrastructure, not a workflow step — always on, passively maintained
2. Silence ≠ Silence ≠ Agreement — only explicit structured confirmation marks `confirmed`
3. Real consensus includes dissent — reservations are not optional
4. Consensus is a dependency graph — corrections must cascade
5. Pluggable, not bundled — independent of any specific workflow system
6. Transparent to humans, but not intrusive — Layer 1 operates silently, Layer 2 on demand

---

## 中文

### 什么是共识协议？

在 AI Agent 与人的对话中，**不存在原生的共识机制**。共识被当作对话的自然副产品，但对话协议本身不保证共识的建立、验证和维护。

共识协议通过在 Agent 对话层引入**共识原语（Consensus Primitives）**来解决这个问题：

1. **建立共识** — 结构化确认格式，使共识显式、可追溯
2. **验证共识** — 对抗性审计，区分真共识与迎合性同意
3. **维护共识** — 依赖图 + 级联失效，确保修正传播
4. **修复共识** — 冲突检测 + 最近稳定祖先定位

### 三层共识模型

| 层 | 机制 | 触发方式 |
|----|------|---------|
| **第 1 层 — 被动感知** | Session/hook 注入共识感知指令 | 每次会话自动生效 |
| **第 2 层 — 显式操作** | `检查共识` / `审计共识` | 用户命令或 Agent 主动触发 |
| **第 3 层 — 工作流桥接** | 注入到 brainstorming/planning/verification 门控 | 可选，在工作流关键节点触发 |

### 10 种共识状态

| 状态 | 含义 |
|------|------|
| `proposed` | 讨论点被提出 |
| `discussing` | 正在讨论中 |
| `confirmed` | 达成结构化共识 |
| `disputed` | 明确存在分歧 |
| `deferred` | 明确搁置 |
| `unclear` | 一方无法理解 |
| `stale` | 沉默超时（5 轮未提及） |
| `unstable` | 依赖的上游共识被修改 |
| `superseded` | 被新共识替代 |
| `abandoned` | 明确废弃 |

### 反迎合设计

结构化确认格式要求填写**全部 5 个字段**：

1. **statement** — 精确、可验证的主张
2. **reasoning** — 完整推理链（必须比 statement 长）
3. **reservations** — 已知风险和边界条件（反迎合关键字段——**不可为空**）
4. **dependencies** — 依赖的其他共识点 ID
5. **confidence** — `high` | `medium` | `low` | `uncertain`

> **核心理念：沉默 ≠ 同意。** 只有显式的结构化确认才能将共识标记为 `confirmed`。

### 设计原则

1. 共识是基础设施，不是工作流步骤 — 始终在线，被动维护
2. 沉默 ≠ 同意 — 只有显式的结构化确认才能标记为 confirmed
3. 真正的共识包含异议 — reservations 字段不可为空
4. 共识是有依赖关系的图 — 修正必须级联传播
5. 可插拔，不可捆绑 — 独立于任何特定工作流系统
6. 对人类透明，但不过度打扰 — Layer 1 无感知，Layer 2 按需交互

---

## Project Structure

```
consensus-protocol-design/
├── core/                              ← Platform-agnostic core protocol
│   ├── consensus-awareness.md          ← Layer 1: passive awareness instructions
│   └── consensus-ledger.schema.json    ← JSON Schema for the consensus ledger
│
├── adapters/                           ← Platform adapters
│   ├── claude-code/                    ← Claude Code (hooks + skills)
│   ├── hermes/                         ← Hermes Agent (plugin + skills)
│   ├── codex/                          ← Codex CLI (plugin + hooks + skills)
│   └── openclaw/                       ← OpenClaw (plugin + skills)
│
├── docs/                               ← Integration docs
│   └── superpowers/                    ← Superpowers workflow bridge plans
│
├── 2026-06-04-consensus-protocol-design.md  ← Full design document
└── README.md                          ← This file
```

## Installation

### Claude Code
```bash
claude plugins install adapters/claude-code/
```

### Hermes Agent
```powershell
.\adapters\hermes\install.ps1
```

### Codex CLI
```bash
codex plugins install adapters/codex/
```

### OpenClaw
```bash
openclaw plugins install adapters/openclaw/
```

## Usage

Once installed, the consensus protocol activates automatically. The consensus ledger is stored at `.consensus/ledger.json` in your project root.

### Universal Commands

| Command | Function |
|---------|----------|
| `当前共识是什么` / `check consensus` | Show consensus summary |
| `审计共识` / `audit consensus` | Run adversarial audit |
| `共识桥接` / `consensus bridge` | Trigger workflow gating check |

## License

MIT
