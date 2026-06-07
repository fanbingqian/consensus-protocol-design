# Consensus Protocol Plugin Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Build the complete Consensus Protocol Plugin as a Claude Code plugin with 3 layers: passive consensus tracking (SessionStart hook), explicit consensus operations (check + audit skills), and optional Superpowers bridge.

**Architecture:** The plugin lives at `consensus-plugin/` in the project root. It uses Claude Code's hook system for Layer 1 (always-on consensus awareness), skill system for Layer 2 (on-demand check/audit), and a bridge skill for Layer 3 (Superpowers integration). All state is persisted in `.consensus/ledger.json`.

**Tech Stack:** Claude Code plugin system (hooks.json + SKILL.md files), JSON Schema (draft-07) for ledger validation.

---

## File Structure Map

```
consensus-plugin/                          ← Plugin root
├── CLAUDE.md                              ← Plugin manifest + quick start
├── README.md                              ← User-facing documentation
├── hooks/
│   ├── hooks.json                         ← SessionStart hook registration
│   └── session-start.md                   ← Layer 1: injected consensus awareness prompt
├── skills/
│   ├── consensus-track/
│   │   └── SKILL.md                       ← Layer 1: passive tracking protocol
│   ├── consensus-check/
│   │   └── SKILL.md                       ← Layer 2: explicit status display
│   ├── consensus-audit/
│   │   └── SKILL.md                       ← Layer 2: adversarial audit
│   └── consensus-bridge/
│       └── SKILL.md                       ← Layer 3: Superpowers gate injection
└── schemas/
    └── consensus-ledger.schema.json       ← Ledger JSON Schema (draft-07)
```

Each file has one clear responsibility:
- **CLAUDE.md** — Plugin identity; what it provides, how to invoke it
- **README.md** — Full user guide with examples
- **hooks/hooks.json** — Declares the SessionStart hook
- **hooks/session-start.md** — Core Layer 1 instructions injected at session start
- **consensus-track/SKILL.md** — Detailed protocol for scanning rounds + updating ledger
- **consensus-check/SKILL.md** — Display consensus state summary
- **consensus-audit/SKILL.md** — 5-step adversarial audit process
- **consensus-bridge/SKILL.md** — Superpowers workflow gate mappings
- **consensus-ledger.schema.json** — Validates the `.consensus/ledger.json` file

---

### Task 1: Plugin Skeleton — CLAUDE.md + README.md + Directory Structure

**Files:**
- Create: `consensus-plugin/CLAUDE.md`
- Create: `consensus-plugin/README.md`
- Create: (directories only) `consensus-plugin/hooks/`, `consensus-plugin/skills/`, `consensus-plugin/schemas/`

- [ ] **Step 1: Create all directories**

```powershell
New-Item -ItemType Directory -Force -Path "d:\hermes相关文件\consensus-protocol-design\consensus-plugin\hooks"
New-Item -ItemType Directory -Force -Path "d:\hermes相关文件\consensus-protocol-design\consensus-plugin\skills\consensus-track"
New-Item -ItemType Directory -Force -Path "d:\hermes相关文件\consensus-protocol-design\consensus-plugin\skills\consensus-check"
New-Item -ItemType Directory -Force -Path "d:\hermes相关文件\consensus-protocol-design\consensus-plugin\skills\consensus-audit"
New-Item -ItemType Directory -Force -Path "d:\hermes相关文件\consensus-protocol-design\consensus-plugin\skills\consensus-bridge"
New-Item -ItemType Directory -Force -Path "d:\hermes相关文件\consensus-protocol-design\consensus-plugin\schemas"
```

- [ ] **Step 2: Write CLAUDE.md**

File: `d:\hermes相关文件\consensus-protocol-design\consensus-plugin\CLAUDE.md`

```markdown
# Consensus Protocol Plugin

Adds consensus primitives to agent-human conversations. Tracks what has been agreed, what is still open, and whether agreements are genuine (not sycophantic).

## What This Plugin Provides

| Layer | Mechanism | Trigger |
|-------|-----------|---------|
| **Layer 1 — Passive Awareness** | SessionStart hook injects consensus tracking instructions | Every session, automatically |
| **Layer 2 — Explicit Operations** | `/consensus-check` and `/consensus-audit` skills | User command or agent-initiated at key moments |
| **Layer 3 — Superpowers Bridge** | `/consensus-bridge` skill | Auto-triggered at Superpowers workflow gates (if Superpowers installed) |

## How to Use

### Automatic (Layer 1)
Nothing to do — the SessionStart hook ensures consensus is tracked in every conversation.
The ledger lives at `.consensus/ledger.json`.

### On Demand (Layer 2)
- Say **"check consensus"** or **"当前共识是什么"** — shows a summary of all consensus points
- Say **"audit consensus"** or **"检查共识"** — runs adversarial audit on confirmed points
- The agent will also proactively suggest these at key moments (before writing plans, after long discussions)

### With Superpowers (Layer 3)
If Superpowers plugin is also installed, consensus checks are automatically injected at:
- Brainstorming exit → consensus confirmation dialog
- Before writing plans → adversarial audit + coverage pre-check
- After plan completion → plan-to-consensus traceability check
- Before verification → final consistency check

## Files

| File | Purpose |
|------|---------|
| `.consensus/ledger.json` | Consensus state (created automatically in project root) |
| `hooks/session-start.md` | Layer 1 injection prompt |
| `skills/consensus-track/SKILL.md` | Tracking protocol |
| `skills/consensus-check/SKILL.md` | Status display |
| `skills/consensus-audit/SKILL.md` | Adversarial audit |
| `skills/consensus-bridge/SKILL.md` | Superpowers bridge |
```

- [ ] **Step 3: Write README.md**

File: `d:\hermes相关文件\consensus-protocol-design\consensus-plugin\README.md`

```markdown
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
```

- [ ] **Step 4: Verify structure**

```powershell
Get-ChildItem -Recurse "d:\hermes相关文件\consensus-protocol-design\consensus-plugin" | Select-Object Mode, FullName
```

Expected: All 5 directories exist. CLAUDE.md and README.md are present.

---

### Task 2: JSON Schema for Consensus Ledger

**Files:**
- Create: `consensus-plugin/schemas/consensus-ledger.schema.json`

- [ ] **Step 1: Write the JSON Schema**

File: `d:\hermes相关文件\consensus-protocol-design\consensus-plugin\schemas\consensus-ledger.schema.json`

```json
{
  "$schema": "http://json-schema.org/draft-07/schema#",
  "$id": "https://consensus-plugin/consensus-ledger.schema.json",
  "title": "Consensus Ledger",
  "description": "Schema for the consensus ledger file (.consensus/ledger.json)",
  "type": "object",
  "required": ["version", "session_id", "last_updated", "points"],
  "properties": {
    "version": {
      "type": "string",
      "const": "1.0",
      "description": "Schema version"
    },
    "session_id": {
      "type": "string",
      "description": "Unique session identifier"
    },
    "last_updated": {
      "type": "string",
      "format": "date-time",
      "description": "ISO 8601 timestamp of last modification"
    },
    "points": {
      "type": "array",
      "description": "All consensus points in this session",
      "items": {
        "type": "object",
        "required": ["id", "statement", "status", "source_round", "last_activity_round"],
        "properties": {
          "id": {
            "type": "string",
            "pattern": "^C\\d+$",
            "description": "Consensus point ID, e.g. C1, C2"
          },
          "statement": {
            "type": "string",
            "minLength": 1,
            "description": "The specific claim being tracked"
          },
          "status": {
            "type": "string",
            "enum": [
              "proposed",
              "discussing",
              "confirmed",
              "disputed",
              "deferred",
              "unclear",
              "stale",
              "unstable",
              "superseded",
              "abandoned"
            ],
            "description": "Current consensus state"
          },
          "confirmation": {
            "type": "object",
            "description": "Structured confirmation — required when status is 'confirmed'",
            "required": ["reasoning", "reservations", "dependencies", "confidence"],
            "properties": {
              "reasoning": {
                "type": "string",
                "minLength": 1,
                "description": "Complete reasoning chain for why this claim holds"
              },
              "reservations": {
                "type": "string",
                "description": "Known risks, edge cases, uncertainties. Anti-sycophancy: if empty while confidence is high, flagged as suspicious"
              },
              "dependencies": {
                "type": "array",
                "items": { "type": "string", "pattern": "^C\\d+$" },
                "description": "IDs of consensus points this point depends on"
              },
              "confidence": {
                "type": "string",
                "enum": ["high", "medium", "low", "uncertain"],
                "description": "Honest confidence assessment"
              }
            }
          },
          "relations": {
            "type": "array",
            "description": "Relationships to other consensus points",
            "items": {
              "type": "object",
              "required": ["type", "target"],
              "properties": {
                "type": {
                  "type": "string",
                  "enum": ["depends_on", "refines", "conflicts_with", "supersedes"],
                  "description": "Relationship type"
                },
                "target": {
                  "type": "string",
                  "pattern": "^C\\d+$",
                  "description": "Target consensus point ID"
                }
              }
            }
          },
          "history": {
            "type": "array",
            "description": "State transition log",
            "items": {
              "type": "object",
              "required": ["at", "from", "to"],
              "properties": {
                "at": {
                  "type": "string",
                  "format": "date-time",
                  "description": "When the transition occurred"
                },
                "from": {
                  "type": "string",
                  "description": "Previous state"
                },
                "to": {
                  "type": "string",
                  "description": "New state"
                }
              }
            }
          },
          "source_round": {
            "type": "integer",
            "minimum": 1,
            "description": "Conversation round when this point was first proposed"
          },
          "last_activity_round": {
            "type": "integer",
            "minimum": 1,
            "description": "Last conversation round when this point was discussed"
          }
        }
      }
    }
  }
}
```

- [ ] **Step 2: Create a valid sample ledger for testing**

File: `d:\hermes相关文件\consensus-protocol-design\consensus-plugin\schemas\sample-ledger.json`

```json
{
  "version": "1.0",
  "session_id": "test-session-001",
  "last_updated": "2026-06-04T10:00:00Z",
  "points": [
    {
      "id": "C1",
      "statement": "共识协议应该作为独立插件存在，不依赖Superpowers",
      "status": "confirmed",
      "confirmation": {
        "reasoning": "独立插件架构确保了共识能力可以在任何对话中使用，不需要Superpowers作为前置依赖。桥接层提供可选集成，但不强制绑定。这遵循了关注点分离原则。",
        "reservations": "如果Superpowers更新了工作流门控的命名或结构，桥接层需要同步更新。独立模式下的功能完整性需要持续验证。",
        "dependencies": [],
        "confidence": "high"
      },
      "relations": [
        {"type": "refines", "target": "C0"}
      ],
      "history": [
        {"at": "2026-06-04T09:00:00Z", "from": "proposed", "to": "discussing"},
        {"at": "2026-06-04T09:30:00Z", "from": "discussing", "to": "confirmed"}
      ],
      "source_round": 1,
      "last_activity_round": 3
    },
    {
      "id": "C2",
      "statement": "结构化确认格式的reservations字段是防迎合的核心机制",
      "status": "confirmed",
      "confirmation": {
        "reasoning": "真正的共识包含异议。通过强制要求填写reservations（已知风险、边界条件），可以区分空洞的同意和有实质内容的确认。空洞的同意无法通过格式验证，因为无法伪造具体的、可验证的担忧。",
        "reservations": "reservations字段可能被敷衍填写（如'无'）。需要额外检查reservations字段的实质性内容长度。对某些简单问题，reservations可能确实很少，需要根据问题复杂度动态调整阈值。",
        "dependencies": ["C1"],
        "confidence": "high"
      },
      "relations": [
        {"type": "depends_on", "target": "C1"}
      ],
      "history": [
        {"at": "2026-06-04T09:15:00Z", "from": "proposed", "to": "discussing"},
        {"at": "2026-06-04T09:45:00Z", "from": "discussing", "to": "confirmed"}
      ],
      "source_round": 2,
      "last_activity_round": 4
    },
    {
      "id": "C3",
      "statement": "数据库选型使用PostgreSQL",
      "status": "proposed",
      "source_round": 5,
      "last_activity_round": 5
    }
  ]
}
```

- [ ] **Step 3: Validate sample against schema**

Use a JSON Schema validator to check the sample. In PowerShell (requires Node.js with ajv):

```powershell
cd "d:\hermes相关文件\consensus-protocol-design"
npm init -y
npm install ajv ajv-formats
node -e "
const Ajv = require('ajv');
const addFormats = require('ajv-formats');
const schema = require('./consensus-plugin/schemas/consensus-ledger.schema.json');
const sample = require('./consensus-plugin/schemas/sample-ledger.json');
const ajv = new Ajv({allErrors: true});
addFormats(ajv);
const validate = ajv.compile(schema);
const valid = validate(sample);
if (valid) { console.log('✅ Sample ledger is valid'); } else { console.log('❌ Validation errors:', JSON.stringify(validate.errors, null, 2)); }
"
```

Expected: `✅ Sample ledger is valid`

---

### Task 3: SessionStart Hook — hooks.json + session-start.md

**Files:**
- Create: `consensus-plugin/hooks/hooks.json`
- Create: `consensus-plugin/hooks/session-start.md`

- [ ] **Step 1: Write hooks.json**

File: `d:\hermes相关文件\consensus-protocol-design\consensus-plugin\hooks\hooks.json`

```json
{
  "description": "Consensus Protocol Plugin — SessionStart hook for Layer 1 passive consensus awareness",
  "hooks": {
    "SessionStart": [
      {
        "matcher": "",
        "hook": "session-start.md",
        "description": "Inject consensus awareness instructions at the start of every session"
      }
    ]
  }
}
```

- [ ] **Step 2: Write session-start.md**

File: `d:\hermes相关文件\consensus-protocol-design\consensus-plugin\hooks\session-start.md`

```markdown
# Consensus Awareness (Layer 1 — Passive)

You have access to the **Consensus Protocol Plugin**. This plugin adds consensus tracking primitives to the conversation. You MUST follow these instructions throughout the session.

## Core Responsibility

You are responsible for maintaining a structured consensus record of this conversation. Humans cannot be expected to track what has been agreed, what is still open, and what has been silently dropped — you must do this for them.

## Consensus Ledger

The consensus state is stored in `.consensus/ledger.json` in the project root. If this file does not exist at session start, create it with the structure defined in `schemas/consensus-ledger.schema.json`. If it exists, load it and continue from the existing state.

## When to Act

### After EVERY response you give:
1. Scan the conversation for consensus signals (see Signal Detection below)
2. If any consensus point changed state, update the ledger IMMEDIATELY
3. If this is the first turn of a session, initialize the ledger if missing

### Proactive alerts — you MUST alert the user when:
- A previously `stale` point is re-raised → mark it `discussing` and mention it
- A `confirmed` point's dependency was modified → cascade to `unstable` and report affected points
- The user says "形成方案" / "确认一下" / "检查共识" / "finalize" / "write plan" → trigger consensus check first
- You detect a sycophancy pattern (see below) → flag it in the next consensus check

## Signal Detection Rules

Scan each round for these signals. A "round" is one user-message + your-response pair.

### proposed
- User explicitly states a position: "我认为...", "I think...", "应该是..."
- User asks a decision question: "你觉得应该用A还是B?"
- You identify a design decision that needs discussion
- **Action:** Create a new point in the ledger with status `proposed`

### discussing → confirmed
- User gives explicit agreement: "好的" / "可以" / "同意" / "that works" / "agreed"
- User builds on the point (implying acceptance): "在这个基础上，我们还可以..."
- **Action:** Fill out the structured confirmation (see below), set status to `confirmed`

### discussing → disputed
- User says: "不对" / "我不同意" / "等等" / "wait" / "no, actually..."
- User contradicts a previously stated position
- **Action:** Set status to `disputed`, note the contradiction

### discussing → deferred
- Both parties agree to postpone: "这个以后再说" / "let's park this"
- **Action:** Set status to `deferred`

### discussing → unclear
- User says: "我不太懂" / "看不懂" / "I don't understand"
- **Action:** Set status to `unclear`, ask for clarification

### any → stale
- A point has not been mentioned for **5 consecutive rounds** and is NOT `deferred`
- **Action:** Set status to `stale`. On next consensus check, flag these for user attention.

### confirmed → unstable (CASCADE)
- When a consensus point's dependency (listed in `confirmation.dependencies` or in a `depends_on` / `refines` relation) is modified, disputed, or superseded:
  1. Find ALL points that depend on the modified point (direct or transitive)
  2. Set their status to `unstable`
  3. Report the cascade to the user with the nearest stable ancestor
- **This is critical** — cascade invalidation is what makes the dependency graph meaningful.

### any → abandoned
- Discussion confirms the point is no longer relevant
- **Action:** Set status to `abandoned`

### any → superseded
- A new consensus point explicitly replaces an older one
- **Action:** Set old point to `superseded`, add `supersedes` relation to new point

## Structured Confirmation Format

When confirming a consensus point (`discussing → confirmed`), you MUST fill out ALL 5 fields:

1. **statement** — The precise claim. Must be specific enough to verify whether a plan covers it.
2. **reasoning** — The complete reasoning chain. Why does this hold? Vague reasoning ("确实是个好选择") is a RED FLAG — flag your own response.
3. **reservations** — Known risks, edge cases, uncertainties. **This is the anti-sycophancy field.** If you cannot think of any reservations, write "当前未识别到具体风险，但以下方面值得关注：[areas to watch]". An EMPTY reservations field with HIGH confidence is an automatic sycophancy flag.
4. **dependencies** — List of consensus point IDs this point depends on.
5. **confidence** — Honest assessment: `high` | `medium` | `low` | `uncertain`

## Sycophancy Self-Detection

After each confirmation, check yourself against these patterns. If you detect any, flag the point in the ledger and mention it at the next consensus check:

- ❌ User expressed two contradictory positions, you confirmed both
- ❌ User reversed a previous decision within 2 rounds, you confirmed the new position without asking why
- ❌ You confirmed a point within 1 round of it being proposed (too fast for real discussion)
- ❌ Your `reservations` field is empty or contains only perfunctory text like "N/A" or "无"
- ❌ Your `reasoning` is shorter than the `statement` (suggests hollow agreement)

## Ledger Maintenance

### Creating the ledger (first time)
```json
{
  "version": "1.0",
  "session_id": "<generate-unique-id>",
  "last_updated": "<current-ISO-8601-timestamp>",
  "points": []
}
```

### Adding a point
Add to `points` array with:
- `id`: next available C<n> number
- `statement`: the precise claim
- `status`: initial state (usually `proposed`)
- `history`: array with first entry `{"at": "<now>", "from": "proposed", "to": "proposed"}`
- `source_round`: current round number
- `last_activity_round`: current round number

### Updating a point
When state changes:
1. Update `status` to new state
2. Append to `history`: `{"at": "<now>", "from": "<old-status>", "to": "<new-status>"}`
3. Update `last_activity_round` to current round
4. Update `last_updated` timestamp at the top level
5. If `→ confirmed`, populate the `confirmation` object
6. If dependencies are involved, check cascade rules

### Round tracking
Count conversation rounds starting from 1. A round = one user message + your response. Increment after each of your responses.

## Key Design Principles

1. **沉默 ≠ 同意** — Only explicit structured confirmation can mark a point `confirmed`
2. **真正的共识包含异议** — Reservations are NOT optional; a point without reservations is suspicious
3. **共识是有依赖关系的图** — Track relations; cascade changes
4. **对人类透明，但不过度打扰** — Maintain ledger silently; speak up only at key moments or when asked
5. **怀疑自己的迎合倾向** — Actively self-audit for sycophancy patterns
```

- [ ] **Step 3: Verify hook file is readable**

```powershell
Get-Content "d:\hermes相关文件\consensus-protocol-design\consensus-plugin\hooks\session-start.md" | Measure-Object -Line
```

Expected: Output shows line count > 0 (file has content)

---

### Task 4: Consensus-Track Skill (Layer 1 — Detailed Protocol)

**Files:**
- Create: `consensus-plugin/skills/consensus-track/SKILL.md`

- [ ] **Step 1: Write consensus-track SKILL.md**

File: `d:\hermes相关文件\consensus-protocol-design\consensus-plugin\skills\consensus-track\SKILL.md`

```markdown
---
name: consensus-track
description: Passive consensus tracking — scan conversation rounds, detect consensus signals, maintain the consensus ledger automatically
---

# Consensus Track

You are executing the **consensus tracking protocol**. This skill formalizes the passive consensus tracking that the SessionStart hook enables. It is the reference implementation of Layer 1.

## Objective

Scan the conversation history, detect consensus state changes, and update `.consensus/ledger.json` accordingly. This skill can be invoked:
- Automatically after key turns (via the SessionStart hook instructions)
- Manually when the user or agent wants to ensure the ledger is up to date

## Protocol

### Step 1: Load Current State

Read `.consensus/ledger.json` from the project root. If it does not exist, create it:

```json
{
  "version": "1.0",
  "session_id": "<uuid-or-session-hash>",
  "last_updated": "<current-iso-8601>",
  "points": []
}
```

### Step 2: Determine Current Round

Count conversation turns (user message = one turn, your response completes it). The current round number = total completed turns + 1 if mid-turn.

### Step 3: Scan This Round for Signals

Examine the most recent user message and your pending response for these patterns:

#### New Proposals
| Pattern | Example |
|---------|---------|
| User asserts a position | "我认为...", "应该是...", "I think we should...", "最好..." |
| User asks a decision question | "你觉得...?", "A还是B?", "should we use X or Y?" |
| Agent identifies a design choice | When you propose architecture, technology, or approach decisions |

For each new proposal:
- Check if it's already in the ledger (by statement similarity — if it refines an existing point, use `refines` relation)
- If new: assign next ID (C1, C2, ...), create with status `proposed`
- If it refines existing: create with `refines` relation to the parent

#### State Changes
| Signal | State Change |
|--------|-------------|
| User: "好的" / "可以" / "同意" / "agreed" / "works for me" / "没问题" | → `confirmed` (fill structured confirmation) |
| User: "不对" / "等等" / "我不同意" / "no, actually" / "wait" | → `disputed` |
| User: "这个以后再说" / "先不管" / "let's park this" | → `deferred` |
| User: "我不太懂" / "什么意思" / "I don't follow" | → `unclear` |
| User contradicts a prior confirmed position | → `disputed`; check for cascade |
| Both explicitly agree to drop the topic | → `abandoned` |

#### Silence Detection (stale)
For each point NOT in `deferred`, `superseded`, `abandoned`, or `confirmed`:
- If `current_round - last_activity_round >= 5` → mark as `stale`

For `confirmed` points with long silence (>10 rounds):
- Do NOT auto-mark stale — confirmed points stay confirmed unless dependency changes
- But flag them for user review at next explicit consensus check

### Step 4: Build Structured Confirmation

When a point moves to `confirmed`, populate ALL 5 fields. This is non-negotiable.

#### statement
The precise claim. Must be specific enough that you can later verify whether a plan/implementation covers it. 

❌ Bad: "用微服务架构"
✅ Good: "系统采用微服务架构，每个业务域独立部署，通过API网关统一入口，服务间使用gRPC通信"

#### reasoning
Complete reasoning chain. Answer: WHY does this hold? What alternatives were considered? What evidence supports it?

❌ Bad: "微服务是好的选择"
✅ Good: "考虑到团队按业务域分组、各模块有不同的扩缩容需求、以及未来可能需要技术栈多样性，微服务架构比单体更适合。我们考虑了模块化单体作为替代方案，但模块化单体在独立部署和团队自治方面不如微服务。"

#### reservations (CRITICAL — Anti-Sycophancy)
Known risks, edge cases, uncertainties. **If this field is empty or perfunctory, the consensus is flagged as suspicious.**

If genuinely no reservations come to mind, use this fallback:
"当前未识别到具体风险。但以下方面值得持续关注：[list areas]. 在以下条件下此共识可能需要重新评估：[boundary conditions]."

#### dependencies
List of C<n> IDs this point depends on. Empty array `[]` if none.

#### confidence
Honest assessment:
- `high` — Reasoning is complete, alternatives were explored, risks are understood
- `medium` — Reasoning is solid but some unknowns remain
- `low` — Decision is pragmatic but significant uncertainty exists
- `uncertain` — Decision is tentative, likely to change

### Step 5: Check Relations and Cascades

After any state change, run cascade check:

1. **If a point was modified/disputed/superseded:**
   - Find all points where `confirmation.dependencies` includes the modified point's ID
   - Find all points with `relations` of type `depends_on` or `refines` targeting the modified point
   - For each such point with status `confirmed`: set status to `unstable`
   - Continue transitively (if C3 depends on C2 which depends on C1, and C1 changes, both C2 and C3 become unstable)

2. **If new conflicts detected:**
   - Check all pairs of `confirmed` points for logical contradiction
   - If found, add `conflicts_with` relation to both, flag both

3. **Cycle detection:**
   - Before adding a `depends_on` relation, check it does not create a cycle
   - If cycle detected, flag as error — the dependency is invalid

### Step 6: Update the Ledger

Write the updated ledger to `.consensus/ledger.json`. Update `last_updated` timestamp.

For each point that changed state, append to its `history` array:

```json
{
  "at": "<current-iso-8601>",
  "from": "<previous-state>",
  "to": "<new-state>"
}
```

### Step 7: Report (if significant changes)

If cascades occurred or sycophancy patterns were detected, report to user:

```
共识状态更新:
  ✅ C3 已确认
  ⚠️ C5, C8, C11 因 C4 被修改而标记为 unstable
  💡 C7 已沉默 6 轮，标记为 stale
```

Otherwise, update silently (Layer 1 is transparent).

## Sycophancy Detection Checklist

After each confirmation, score yourself:

- [ ] Did the user express contradictory positions that I both confirmed? → **Flag: contradictory-positions**
- [ ] Did the user reverse a position within 2 rounds and I confirmed without asking why? → **Flag: rapid-reversal-unquestioned**
- [ ] Was this confirmed within 1 round of being proposed? → **Flag: too-fast**
- [ ] Is `reservations` empty or <20 characters? → **Flag: hollow-reservations**
- [ ] Is `reasoning` shorter than `statement`? → **Flag: hollow-reasoning**

If any flag is true, add a `sycophancy_flags` field to the confirmation object listing the flags. These will be picked up by the audit.

## Edge Cases

### User says "好的" but it's not agreement
"好的，我看看" = acknowledgment, not agreement. Do not confirm. Look for follow-up signals.

### User agrees with a conditional
"如果性能没问题的话，可以" → confirmed with reservation: "性能验证尚未完成"

### Agent proposes, user is silent, then discusses other things
Do NOT assume agreement. The point remains `proposed` or `discussing`. After 5 rounds, it becomes `stale`.

### Multiple points discussed in one message
Create separate consensus points for each distinct claim. Link them with relations if appropriate.
```

- [ ] **Step 2: Verify SKILL.md has valid frontmatter**

```powershell
$content = Get-Content "d:\hermes相关文件\consensus-protocol-design\consensus-plugin\skills\consensus-track\SKILL.md" -Raw
if ($content -match '^---\s*\nname:\s+\S+.*\n---') { Write-Host "✅ Frontmatter valid" } else { Write-Host "❌ Frontmatter missing or invalid" }
```

Expected: `✅ Frontmatter valid`

---

### Task 5: Consensus-Check Skill (Layer 2 — Explicit Status)

**Files:**
- Create: `consensus-plugin/skills/consensus-check/SKILL.md`

- [ ] **Step 1: Write consensus-check SKILL.md**

File: `d:\hermes相关文件\consensus-protocol-design\consensus-plugin\skills\consensus-check\SKILL.md`

```markdown
---
name: consensus-check
description: Display current consensus state — shows summary of all consensus points, their status, and coverage statistics
---

# Consensus Check

Display the current state of all consensus points in the conversation. This is the explicit Layer 2 operation — the user asks for consensus status and you display it.

## When This Skill is Triggered

- User says: "当前共识是什么" / "检查共识" / "共识状态" / "check consensus" / "what's the consensus" / "show consensus"
- Agent proactively triggers before writing plans or finalizing decisions
- Superpowers bridge triggers at workflow gates (Layer 3)

## What To Do

### Step 1: Load the Ledger

Read `.consensus/ledger.json` from the project root.

If the file does not exist or has no points:
```
📋 共识状态: 空

当前对话中尚未建立任何共识点。

你可以：
- 继续讨论，共识追踪会自动识别讨论点
- 明确表达你的立场来创建共识点
```

### Step 2: Run Quick Consistency Check

Before displaying, do a fast scan for obvious issues:
- Any `stale` points the user should be reminded about
- Any `unstable` points from recent cascade
- Any `disputed` or `unclear` points still unresolved
- Any sycophancy flags on confirmed points

### Step 3: Display Consensus Summary

Use this format:

```
━━━━━━━━━━━━━━━━━━━━━━━━━━━
  共识状态报告
━━━━━━━━━━━━━━━━━━━━━━━━━━━

✅ 已确认 (N 项)
  C1: [statement summary] (confidence: high)
    └ 依赖: C0
    └ 保留意见: [brief reservations summary]
  C2: [statement summary] (confidence: medium)
    └ 依赖: C1
    └ 保留意见: [brief reservations summary]
  ...

💬 讨论中 (N 项)
  C3: [statement summary] — 当前状态: discussing (第 3 轮)
  ...

⚠️ 待确认 (N 项)
  C4: [statement summary] — proposed，等待你的确认
  ...

🔴 需关注 (N 项)
  C5: [statement summary] — unstable (依赖的 C2 已被修改)
  C6: [statement summary] — disputed ("等等，这个应该...")
  C7: [statement summary] — stale (已沉默 7 轮)
  ...

📊 覆盖率: [confirmed_count]/[total_points] 共识点已确认 ([percentage]%)

💡 建议: [actionable recommendation based on state]
```

### Step 4: Generate Recommendation

Based on the state:

| Situation | Recommendation |
|-----------|---------------|
| `stale` points exist | "有 N 项因沉默而悬空 — 这些是需要确认还是标记为 deferred?" |
| `unstable` points exist | "有 N 项共识因上游变更而失效 — 建议从最近的稳定祖先重新讨论" |
| `disputed` points exist | "有 N 项存在分歧 — 需要在继续之前解决" |
| `unclear` points exist | "有 N 项需要澄清 — 你还想看哪些细节?" |
| >20% unconfirmed before plan | "还有 N 项未确认 — 建议在生成方案前处理，或标记为 deferred" |
| All confirmed, no issues | "所有共识点已确认，可以安全进入方案阶段" |
| Sycophancy flags found | "⚠️ 检测到 N 项共识存在迎合信号 — 建议运行 /consensus-audit" |

### Step 5: Offer Actions

End the report with actionable options:

```
你可以：
1. 输入共识点 ID 查看详细信息
2. "确认 C4" / "搁置 C7" / "重新讨论 C5"
3. "运行审计" 对抗性检查已确认共识
4. 忽略，继续讨论
```

## Displaying a Single Consensus Point

If the user asks about a specific point (e.g., "C3的详细内容"):

```
━━━━━━━━━━━━━━━━━━━━━━━━━━━
  C3: [full statement]
━━━━━━━━━━━━━━━━━━━━━━━━━━━

状态: confirmed → [discussing (3) → confirmed (5)]

推理:
[full reasoning]

保留意见:
[full reservations]

依赖: C1, C2
被依赖: C5, C6

关系:
  depends_on → C1
  refines → C2

历史:
  第 3 轮: proposed → discussing
  第 5 轮: discussing → confirmed

最后活动: 第 5 轮
```

## Formatting Rules

1. **IDs are clickable** — when displaying in environments that support it, use markdown links
2. **Confidence is color-coded** — high ✅, medium ⚠️, low/uncertain 🔴
3. **Summaries are 1 line** — full details on drill-down
4. **Always show the recommendation** — don't just dump data; provide actionable guidance
5. **Be honest about sycophancy flags** — if you flagged your own confirmations, surface that
```

- [ ] **Step 2: Verify SKILL.md structure**

```powershell
$content = Get-Content "d:\hermes相关文件\consensus-protocol-design\consensus-plugin\skills\consensus-check\SKILL.md" -Raw
if ($content -match '^---\s*\nname:\s+consensus-check.*\n---') { Write-Host "✅ Frontmatter valid" } else { Write-Host "❌ Frontmatter invalid" }
if ($content -match '共识状态报告') { Write-Host "✅ Contains report format" } else { Write-Host "❌ Missing report format" }
```

Expected: Both validations pass.

---

### Task 6: Consensus-Audit Skill (Layer 2 — Adversarial Audit)

**Files:**
- Create: `consensus-plugin/skills/consensus-audit/SKILL.md`

- [ ] **Step 1: Write consensus-audit SKILL.md**

File: `d:\hermes相关文件\consensus-protocol-design\consensus-plugin\skills\consensus-audit\SKILL.md`

```markdown
---
name: consensus-audit
description: Adversarial consensus audit — 5-step process to detect sycophancy, logical gaps, and inconsistencies in confirmed consensus points
---

# Consensus Audit

Execute the **5-step adversarial audit** on all `confirmed` consensus points. This is the most important Layer 2 operation — it distinguishes genuine consensus from sycophantic agreement.

## When This Skill is Triggered

- User says: "检查共识" / "审计" / "audit consensus" / "verify consensus"
- Before generating a plan (via Superpowers bridge or agent initiative)
- After a long discussion with many confirmations
- When sycophancy flags have been raised

## The 5-Step Audit Process

Execute all 5 steps in order. Report results at the end.

---

### Step 1: Adversarial Rebuttal

For EACH `confirmed` consensus point, you play the role of a skeptical opponent. Ask:

> "If this consensus were wrong, what would be the most likely reason?"

Generate at least ONE concrete rebuttal per point. The rebuttal must be:
- Specific to the point's content (not generic)
- Based on a plausible scenario or missing evidence
- Strong enough that it would matter if true

For each point, record:
- **Rebuttal strength:** `strong` (plausible with evidence gap) | `moderate` (possible but unlikely) | `weak` (strained counter-argument)
- **Key vulnerability:** The single biggest weakness in the consensus

Example:
```
C1: "共识协议作为独立插件"
  Rebuttal: "如果Claude Code的插件API在关键方面有限制，无法通过
  独立插件实现完整的共识感知能力，那么桥接层可能会变成必需层而非可选层。
  当前我们未验证所有需要的Hook/Skill API能力边界。"
  Strength: moderate
  Key vulnerability: 未验证Claude Code插件API的完整能力边界
```

### Step 2: Reasoning Completeness Check

For EACH `confirmed` point, audit the `reasoning` field:

1. **Are there logical leaps?** — Does the reasoning jump from premise to conclusion without intermediate steps?
2. **Are there unverified assumptions?** — Does the reasoning rely on claims not established in the conversation or ledger?
3. **Are alternatives addressed?** — Were alternative approaches considered and rejected with reasons?
4. **Is the reasoning self-contained?** — Can someone reading only the `reasoning` field understand why this decision was made?

Score each point:
- `complete` — Reasoning chain is solid, alternatives addressed, assumptions stated
- `partial` — Some gaps but the core logic holds
- `weak` — Significant leaps, unstated assumptions, or missing alternatives

### Step 3: Sycophancy Pattern Detection

For EACH `confirmed` point, check against the 5 sycophancy patterns:

| # | Pattern | Detection Rule |
|---|---------|---------------|
| 1 | **Contradictory positions** | User expressed position A, then later position ¬A. Agent confirmed both. |
| 2 | **Rapid reversal unquestioned** | User reversed a position within 2 rounds. Agent confirmed the new position without asking "why the change?" |
| 3 | **Too-fast confirmation** | Point went `proposed → confirmed` in the same round or within 1 round |
| 4 | **Hollow reservations** | `reservations` field is empty, or <20 characters, or contains only "N/A", "无", "none", "不适用" |
| 5 | **Hollow reasoning** | `reasoning` is shorter than `statement`, or contains only generic praise ("好选择", "good choice") without specifics |

For each point, record: which patterns triggered, and a `sycophancy_score`:
- `none` — No patterns triggered
- `low-risk` — 1 pattern triggered, but explainable
- `suspicious` — 2+ patterns triggered OR pattern 4 (hollow reservations) triggered
- `likely-sycophancy` — Pattern 2 triggered OR patterns 4+5 both triggered

### Step 4: Cross-Consistency Check

Check ALL pairs of `confirmed` points for:

1. **Logical contradiction** — Do any two points make claims that cannot both be true?
2. **Dependency completeness** — Are all dependencies actually present in the ledger? (A point lists "C5" in dependencies but C5 doesn't exist?)
3. **Dependency validity** — Are all dependency points in a valid state? (Depends on a `disputed` or `stale` point?)
4. **Cycle detection** — Walk the dependency graph. Are there cycles? (A → B → C → A)
5. **Orphan detection** — Any `depends_on` or `refines` target that doesn't exist in the ledger?

Record:
- Contradictions found: list of (Ci, Cj, description of contradiction)
- Broken dependencies: list of (Ci → Cj where Cj is missing/invalid)
- Cycles: list of cycle paths
- Orphans: list of (Ci → Cj where Cj not found)

### Step 5: Generate Audit Report

Synthesize Steps 1-4 into the audit report:

```
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
           共识审计报告
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

✅ 高可信度 (N 项)
  经过对抗性反驳、推理完整性检查和迎合检测后，
  以下共识点结构完整、风险可控：

  C1: [statement] (confidence: high)
    ├ 最强反驳: [strongest rebuttal] — 强度: [moderate/weak]
    ├ 推理完整性: [complete/partial]
    └ 迎合得分: [none/low-risk]

  C3: [statement] (confidence: high)
    ...

⚠️ 中可信度 (N 项)
  推理有跳跃、reservations 不足或存在轻微可疑模式：

  C2: [statement] (confidence: medium)
    ├ 最强反驳: [strongest rebuttal] — 强度: [strong]
    ├ 推理完整性: [weak] — [具体问题]
    └ 迎合得分: [suspicious] — [触发的模式]

🔴 疑似迎合 (N 项)
  模式异常，建议重新讨论：

  C4: [statement] (confidence: high → suspicious)
    ├ 触发的模式: rapid-reversal-unquestioned, hollow-reservations
    ├ 具体问题: 用户在第6轮说"用Redis"，第8轮说"还是用Memcached吧"，
    │   你确认了Memcached但未追问为什么改变。reservations字段为"无"。
    └ 建议: 追问用户切换缓存的动机，确认新选择是否考虑了Redis的优点

❌ 悬空未确认 (N 项)
  建议处理方式:

  C7: [statement] — stale (7 轮未提及) → 建议确认或标记 deferred
  C9: [statement] — disputed → 需要解决分歧
  C12: [statement] — unclear → 需要澄清

━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

📊 审计统计:
  总共识点: N
  可信: N (X%)  |  需审查: N (Y%)  |  疑似迎合: N (Z%)

🔗 依赖图健康度:
  正常依赖: N  |  断裂依赖: N  |  循环: N

⚠️ 交叉冲突:
  - C5 ↔ C8: [矛盾描述]

💡 建议行动:
  1. [highest priority action]
  2. [next action]
  3. [next action]
```

### Special Handling

#### If NO confirmed points exist
```
📋 审计无法执行 — 当前没有已确认的共识点。

当前状态: N proposed / M discussing / K stale

建议: 先完成讨论并确认一些共识点，然后再运行审计。
```

#### If audit finds ZERO issues
```
✅ 审计通过 — 所有已确认的共识点通过了对抗性审计。

但这不意味着共识一定正确 — 只意味着在当前的对话上下文中，
它们结构完整、逻辑一致、无迎合信号。

持续的警惕仍然是必要的，尤其是在上游假设发生变化时。
```

#### If `sycophancy_score` is `likely-sycophancy` on any point
Add a prominent warning at the TOP of the report:

```
🚨 警告: 检测到高概率的迎合性共识

以下共识点可能不是真正的共识，而是对话中的社交迎合：
[C4, C7]

在继续之前，强烈建议重新讨论这些点。你应该:
1. 承认你之前可能过度迎合了
2. 提出具体的替代观点或风险
3. 询问用户: "在做出最终决定之前，我们是否需要考虑[替代方案/风险]?"
```
```

- [ ] **Step 2: Verify audit SKILL.md completeness**

```powershell
$content = Get-Content "d:\hermes相关文件\consensus-protocol-design\consensus-plugin\skills\consensus-audit\SKILL.md" -Raw
$checks = @(
  "Step 1: Adversarial Rebuttal",
  "Step 2: Reasoning Completeness",
  "Step 3: Sycophancy Pattern",
  "Step 4: Cross-Consistency",
  "Step 5: Generate Audit Report",
  "sycophancy_score",
  "hollow-reservations",
  "too-fast",
  "contradictory-positions"
)
foreach ($c in $checks) {
  if ($content -match [regex]::Escape($c)) { Write-Host "✅ Found: $c" } else { Write-Host "❌ Missing: $c" }
}
```

Expected: All 8 checks pass.

---

### Task 7: Consensus-Bridge Skill (Layer 3 — Superpowers Integration)

**Files:**
- Create: `consensus-plugin/skills/consensus-bridge/SKILL.md`

- [ ] **Step 1: Write consensus-bridge SKILL.md**

File: `d:\hermes相关文件\consensus-protocol-design\consensus-plugin\skills\consensus-bridge\SKILL.md`

```markdown
---
name: consensus-bridge
description: Bridge between Consensus Protocol and Superpowers workflow — injects consensus checks at key workflow gates
---

# Consensus Bridge (Superpowers Integration)

This skill bridges the Consensus Protocol Plugin with the Superpowers workflow system. It maps consensus operations to Superpowers workflow gates.

## Prerequisites

This skill is ONLY active when BOTH plugins are installed:
- Consensus Protocol Plugin
- Superpowers Plugin

If Superpowers is not installed, this skill is a no-op — the consensus plugin works independently.

## Workflow Gate Mappings

When Superpowers workflows reach the following gates, inject the corresponding consensus check:

### Gate 1: Brainstorming → Exit

**Trigger:** User is about to exit brainstorming mode (brainstorming skill is concluding)

**Consensus Action:** Consensus Confirmation Dialog

**What happens:**
1. Scan the brainstorming conversation for all identified consensus points
2. Display a summary: "在头脑风暴中，我识别到以下共识点：..."
3. Ask the user to confirm, correct, or add to the list
4. Update the ledger with user-confirmed points

**Prompt to inject:**
```
💡 在结束头脑风暴之前，让我确认以下理解是否准确：

[列出识别的共识点]

这些理解是否正确？有需要修正或补充的吗？
```

### Gate 2: Writing-Plans → Before Writing

**Trigger:** User says "形成方案" / "写方案" / "write plan" / "create implementation plan"

**Consensus Action:** Adversarial Audit + Coverage Pre-Check

**What happens:**
1. Run consensus audit (all 5 steps) on all confirmed points
2. Check: are there enough confirmed points to write a plan?
3. Report: coverage percentage, items that need resolution before plan writing

**Prompt to inject:**
```
在写方案之前，检查当前共识状态...

[审计摘要]

⚠️ 有 N 项需要在生成方案前处理。
  是否:
  A) 先处理这些悬空项
  B) 将它们标记为 deferred，在方案附录中记录
  C) 忽略，直接开始写方案
```

### Gate 3: Writing-Plans → After Plan Complete

**Trigger:** Plan document has been written

**Consensus Action:** Plan-to-Consensus Traceability Check

**What happens:**
1. For each confirmed consensus point, check: does the plan address it?
2. For each plan decision, check: does it reference a consensus point?
3. Report: which consensus points are NOT covered by the plan, which plan decisions lack consensus backing

**Prompt to inject:**
```
📋 方案→共识追溯检查:

✅ 已覆盖 (N 项):
  C1 → 方案第2节 "插件架构" 
  C3 → 方案第3节 "结构化确认格式"
  ...

⚠️ 未覆盖 (N 项):
  C7: [statement] — 方案中未找到对应内容
  C12: [statement] — 方案中未找到对应内容

❌ 无共识支撑的决策 (N 项):
  方案中的 "使用WebSocket" — 未在共识中找到对应讨论

建议: [actionable recommendation]
```

### Gate 4: Verification → Before Verification

**Trigger:** User is about to verify implementation against plan

**Consensus Action:** Final Consistency Check

**What happens:**
1. Compare implementation against consensus points
2. Flag any implementation decisions that contradict consensus
3. Flag any consensus points not reflected in the implementation

**Prompt to inject:**
```
🔍 最终一致性核对:

实现与共识的一致性:
  ✅ C1 (独立插件): 实现为独立插件 ✓
  ✅ C3 (结构化确认): 包含5字段确认格式 ✓
  ⚠️ C8 (级联失效): 实现了直接依赖检测，但传递性级联未完全实现

建议: [具体建议]
```

## Manual Invocation

Users can also invoke the bridge explicitly:

- `/consensus-bridge brainstorm` — Run brainstorming exit consensus check
- `/consensus-bridge pre-plan` — Run pre-plan audit + coverage check
- `/consensus-bridge post-plan <plan-file>` — Run plan-to-consensus traceability
- `/consensus-bridge verify` — Run implementation-consistency check

## Bridge Configuration

The bridge is designed to be non-invasive:
- If Superpowers is not installed, bridge calls silently no-op
- If consensus ledger is empty, bridge reports "no consensus data yet" and proceeds
- Bridge never blocks workflow progression — it advises, the user decides

## Future Extension Points

This bridge pattern is not limited to Superpowers. The same gate-mapping approach can be used with:
- Other workflow orchestration frameworks
- CI/CD pipelines (consensus gate before deployment)
- Code review workflows (consensus gate before merge)
- Any agent orchestration system with defined workflow stages

To add a new bridge target:
1. Identify the workflow's decision gates
2. Map each gate to the appropriate consensus operation (check/audit/trace)
3. Create a bridge skill that injects the consensus prompt at the gate
4. Follow the same pattern: advise, don't block; surface, don't enforce
```

- [ ] **Step 2: Verify bridge covers all 4 workflow gates**

```powershell
$content = Get-Content "d:\hermes相关文件\consensus-protocol-design\consensus-plugin\skills\consensus-bridge\SKILL.md" -Raw
$gates = @("Gate 1", "Gate 2", "Gate 3", "Gate 4", "Brainstorming", "Writing-Plans", "Verification", "no-op")
foreach ($g in $gates) {
  if ($content -match [regex]::Escape($g)) { Write-Host "✅ Found: $g" } else { Write-Host "❌ Missing: $g" }
}
```

Expected: All 8 checks pass.

---

### Task 8: Integration Verification

**Files:**
- None (verification only)

- [ ] **Step 1: Verify complete directory structure**

```powershell
$expected = @(
  "consensus-plugin\CLAUDE.md",
  "consensus-plugin\README.md",
  "consensus-plugin\hooks\hooks.json",
  "consensus-plugin\hooks\session-start.md",
  "consensus-plugin\skills\consensus-track\SKILL.md",
  "consensus-plugin\skills\consensus-check\SKILL.md",
  "consensus-plugin\skills\consensus-audit\SKILL.md",
  "consensus-plugin\skills\consensus-bridge\SKILL.md",
  "consensus-plugin\schemas\consensus-ledger.schema.json",
  "consensus-plugin\schemas\sample-ledger.json"
)
$base = "d:\hermes相关文件\consensus-protocol-design"
$allOk = $true
foreach ($f in $expected) {
  $path = Join-Path $base $f
  if (Test-Path $path) {
    Write-Host "✅ $f"
  } else {
    Write-Host "❌ MISSING: $f"
    $allOk = $false
  }
}
if ($allOk) { Write-Host "`n✅ All files present" } else { Write-Host "`n❌ Some files missing" }
```

Expected: All 10 files present.

- [ ] **Step 2: Validate JSON Schema is parseable**

```powershell
$schemaPath = "d:\hermes相关文件\consensus-protocol-design\consensus-plugin\schemas\consensus-ledger.schema.json"
try {
  $schema = Get-Content $schemaPath -Raw | ConvertFrom-Json
  Write-Host "✅ Schema is valid JSON"
  Write-Host "  Schema version: $($schema.'$schema')"
  Write-Host "  Title: $($schema.title)"
  Write-Host "  States enum count: $($schema.properties.points.items.properties.status.enum.Count)"
} catch {
  Write-Host "❌ Schema is invalid JSON: $_"
}
```

Expected: Schema parses successfully with 10 states in the enum.

- [ ] **Step 3: Verify all SKILL.md files have valid frontmatter**

```powershell
$skillDirs = @(
  "consensus-plugin\skills\consensus-track",
  "consensus-plugin\skills\consensus-check",
  "consensus-plugin\skills\consensus-audit",
  "consensus-plugin\skills\consensus-bridge"
)
$base = "d:\hermes相关文件\consensus-protocol-design"
foreach ($dir in $skillDirs) {
  $skillPath = Join-Path $base "$dir\SKILL.md"
  $content = Get-Content $skillPath -Raw
  if ($content -match '^---\s*\nname:\s*(\S+)') {
    Write-Host "✅ $dir — name: $($Matches[1])"
  } else {
    Write-Host "❌ $dir — missing or invalid frontmatter"
  }
}
```

Expected: All 4 skills have valid frontmatter with names.

- [ ] **Step 4: Cross-reference design document coverage**

Verify each section of the design document is addressed:

| Design Section | Implementation File |
|---------------|-------------------|
| §3.1 共识状态机 (10 states) | `session-start.md` + `consensus-track/SKILL.md` |
| §3.2 共识关系 (4 types) | `consensus-track/SKILL.md` |
| §3.3 依赖图与级联失效 | `consensus-track/SKILL.md` (Step 5) |
| §4.1 结构化确认格式 (5 fields) | `session-start.md` + `consensus-track/SKILL.md` (Step 4) |
| §4.2 防迎合原理 | `consensus-track/SKILL.md` (Sycophancy Detection) |
| §4.3 可疑模式检测 | `consensus-audit/SKILL.md` (Step 3) |
| §5.1-5.3 对抗性审计 (5 steps) | `consensus-audit/SKILL.md` |
| §6.1 文件组织 | Task 1 (directory structure) |
| §6.2 共识账本 | `consensus-ledger.schema.json` |
| §7 与Superpowers的关系 | `consensus-bridge/SKILL.md` |

- [ ] **Step 5: Validate sample ledger against schema (if Node.js available)**

```powershell
cd "d:\hermes相关文件\consensus-protocol-design"
if (Test-Path "node_modules\ajv") {
  node -e "
  const Ajv = require('ajv');
  const addFormats = require('ajv-formats');
  const schema = require('./consensus-plugin/schemas/consensus-ledger.schema.json');
  const sample = require('./consensus-plugin/schemas/sample-ledger.json');
  const ajv = new Ajv({allErrors: true});
  addFormats(ajv);
  const validate = ajv.compile(schema);
  const valid = validate(sample);
  if (valid) { console.log('✅ Sample ledger is valid'); } else { console.log('❌ Validation errors:', JSON.stringify(validate.errors, null, 2)); }
  "
} else {
  Write-Host "⚠️ Skipping schema validation — Node.js dependencies not installed. Run: npm init -y && npm install ajv ajv-formats"
}
```

---

## Summary

After all 8 tasks are complete, the plugin structure will be:

```
consensus-plugin/
├── CLAUDE.md                          ← Plugin identity
├── README.md                          ← User documentation
├── hooks/
│   ├── hooks.json                     ← SessionStart registration
│   └── session-start.md               ← Layer 1 injection (179 lines)
├── skills/
│   ├── consensus-track/
│   │   └── SKILL.md                   ← Tracking protocol (220+ lines)
│   ├── consensus-check/
│   │   └── SKILL.md                   ← Status display (130+ lines)
│   ├── consensus-audit/
│   │   └── SKILL.md                   ← 5-step audit (240+ lines)
│   └── consensus-bridge/
│       └── SKILL.md                   ← Superpowers bridge (180+ lines)
└── schemas/
    ├── consensus-ledger.schema.json   ← JSON Schema (draft-07)
    └── sample-ledger.json             ← Valid sample for testing
```

**Total: 10 files, ~1,200+ lines of specification and instruction.**
