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
