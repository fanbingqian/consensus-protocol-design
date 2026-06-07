# Consensus Protocol — Hermes Agent Adapter

在 Hermes Agent 对话中建立、验证和维护共识。

## Overview

共识协议插件为 Hermes Agent 与人的对话引入共识原语（Consensus Primitives），通过结构化确认、依赖图级联失效和对抗性审计，使共识从隐式变为显式、可追溯的质量保证机制。

### Three-Layer Architecture

| Layer | Mechanism | Trigger |
|-------|-----------|---------|
| **Layer 1 — Passive Tracking** | `consensus-track` skill | Agent self-invokes after key turns |
| **Layer 2 — Explicit Operations** | `consensus-check` and `consensus-audit` skills | User command or agent-initiated |
| **Layer 3 — Workflow Bridge** | `consensus-bridge` skill | Manual or auto-triggered at workflow gates |

## Installation

Run the installation script from PowerShell:

```powershell
.\install.ps1
```

This copies:
- Skills to `~/.hermes/skills/consensus/`
- Plugin to `~/.hermes/plugins/consensus-protocol/`

Hermes will auto-discover both on next session start.

## Usage

### Automatic (Layer 1)

The `consensus-track` skill contains the complete passive tracking protocol. The agent invokes it as needed to scan conversation rounds, detect consensus signals, and maintain the ledger. No user action required — the agent maintains the ledger transparently.

The consensus ledger is stored at `.consensus/ledger.json` in the project root.

### On Demand (Layer 2)

Trigger these skills via Hermes's skill invocation mechanism:

| Invocation | What It Does |
|-----------|-------------|
| `consensus-check` | Displays a formatted summary of all consensus points with actionable recommendations |
| `consensus-audit` | Runs the 5-step adversarial audit: rebuttal, reasoning check, sycophancy detection, cross-consistency, and report generation |

Or use natural language:
- "当前共识是什么" / "check consensus" — shows consensus summary
- "审计共识" / "audit consensus" — runs adversarial audit

### Workflow Integration (Layer 3)

The bridge can be invoked at specific workflow gates:

| Gate | Command |
|------|---------|
| Brainstorming exit | `consensus-bridge brainstorm` |
| Before writing plan | `consensus-bridge pre-plan` |
| After plan complete | `consensus-bridge post-plan` |
| Before verification | `consensus-bridge verify` |

## Consensus States

| Status | Meaning |
|--------|---------|
| `proposed` | Point was raised |
| `discussing` | Active discussion |
| `confirmed` | Structured consensus achieved |
| `disputed` | Explicit disagreement |
| `deferred` | Explicitly postponed |
| `unclear` | One party cannot understand |
| `stale` | Silent for 5+ rounds |
| `unstable` | Upstream dependency changed |
| `superseded` | Replaced by newer consensus |
| `abandoned` | Explicitly discarded |

## Key Design Principles

1. **Silence does not equal agreement** — Only structured confirmation marks `confirmed`
2. **Real consensus includes dissent** — Reservations are mandatory; empty reservations are flagged
3. **Consensus is a dependency graph** — Track relations between points; cascade changes
4. **Transparent but not intrusive** — Maintain silently; speak at key moments
5. **Suspect your own tendency to sycophant** — Active self-audit after every confirmation

## Files

```
adapters/hermes/
├── README.md
├── plugin.yaml
├── __init__.py
├── install.ps1
└── skills/
    ├── consensus/
    │   └── DESCRIPTION.md
    ├── consensus-track/
    │   └── SKILL.md
    ├── consensus-check/
    │   └── SKILL.md
    ├── consensus-audit/
    │   └── SKILL.md
    └── consensus-bridge/
        └── SKILL.md
```

After installation (`install.ps1`):

```
~/.hermes/
├── skills/
│   └── consensus/
│       ├── DESCRIPTION.md
│       ├── consensus-track/
│       │   └── SKILL.md
│       ├── consensus-check/
│       │   └── SKILL.md
│       ├── consensus-audit/
│       │   └── SKILL.md
│       └── consensus-bridge/
│           └── SKILL.md
└── plugins/
    └── consensus-protocol/
        ├── plugin.yaml
        └── __init__.py
```

## Dependencies

- Hermes Agent 1.0.0 or later
- No external Python packages required
- No other plugins required (consensus-bridge works independently; workflow integration is optional)

## Related

- Core protocol design: `consensus-protocol-design/core/consensus-awareness.md`
- Ledger schema: `consensus-protocol-design/core/consensus-ledger.schema.json`
- Full design document: `consensus-protocol-design/2026-06-04-consensus-protocol-design.md`
