# Consensus Protocol — Codex CLI Adapter

> Adds consensus primitives to agent-human conversations in OpenAI Codex CLI.
> Tracks agreements, detects sycophancy, maintains dependency graphs.

## What This Plugin Provides

| Layer | Mechanism | Trigger |
|-------|-----------|---------|
| **Layer 1 — Passive Awareness** | SessionStart hook injects consensus tracking instructions | Every session, automatically |
| **Layer 2 — Explicit Operations** | `/consensus-check` and `/consensus-audit` skills | User command or agent-initiated at key moments |
| **Layer 3 — Workflow Bridge** | `/consensus-bridge` skill | Auto-triggered at workflow gates (if a workflow system is installed) |

## Installation

### Option A: Manual Copy

Copy the entire `adapters/codex/` directory to the Codex plugins folder:

```bash
# Windows (PowerShell)
Copy-Item -Recurse "adapters/codex/*" "$env:USERPROFILE\.codex\plugins\consensus-protocol\"

# macOS / Linux
cp -r adapters/codex/* ~/.codex/plugins/consensus-protocol/
```

### Option B: Via `/plugins` Command

From within Codex CLI:
```
/plugins install consensus-protocol
```

Then provide the path to the plugin directory when prompted.

### Option C: Project-Local Plugin

Copy `.codex-plugin/plugin.json` and the `hooks/` and `skills/` directories into your project root:
```
your-project/
├── .codex-plugin/
│   └── plugin.json
├── hooks/
│   ├── hooks.json
│   └── session-start.md
└── skills/
    ├── consensus-track.md
    ├── consensus-check.md
    ├── consensus-audit.md
    └── consensus-bridge.md
```

## Usage

### Automatic (Layer 1)

Nothing to do. The SessionStart hook ensures consensus is tracked in every conversation. The ledger is automatically created at `.consensus/ledger.json` in the project root.

### On Demand (Layer 2)

| Command | What It Does |
|---------|-------------|
| `/consensus-check` or "当前共识是什么" | Displays a summary of all consensus points with status, coverage, and recommendations |
| `/consensus-audit` or "审计共识" | Runs the 5-step adversarial audit on all confirmed points — detects sycophancy, logical gaps, and inconsistencies |
| `/consensus-track` | Forces a re-scan of the conversation and updates the ledger (normally automatic) |

The agent will also proactively suggest these at key moments:
- Before writing plans
- After long discussions with many confirmations
- When dependency cascades are triggered
- When sycophancy patterns are detected

### With a Workflow System (Layer 3)

If a workflow system (such as Superpowers) is also installed, consensus checks are automatically injected at:
- **Brainstorming exit** — consensus confirmation dialog
- **Before plan writing** — adversarial audit + coverage pre-check
- **After plan completion** — plan-to-consensus traceability check
- **Before verification** — implementation-consensus consistency check

Manual bridge invocation:
- `/consensus-bridge brainstorm`
- `/consensus-bridge pre-plan`
- `/consensus-bridge post-plan`
- `/consensus-bridge verify`

## Trust and Permission

### First Run

On first installation, Codex CLI will prompt you to review the hooks. The plugin uses one hook:
- **SessionStart** — injects consensus awareness instructions at session start. This is read-only instruction injection; it does not execute commands or access files at hook time.

### Project-Level Hooks

If you install this plugin at the project level (Option C), the hooks.json in the project's root will be detected by Codex CLI's hook system. The first time you open a session in that project, you will be asked to confirm the hooks. Review `hooks/hooks.json` to verify it only declares a SessionStart hook.

### Data Privacy

The consensus ledger (`.consensus/ledger.json`) is written to your project directory. It contains:
- Summaries of discussion points from your conversation
- Confidence assessments of agreements
- No conversation transcripts or personal data

You can delete `.consensus/ledger.json` at any time to reset consensus state for a project.

## The Consensus Ledger

The ledger is a JSON file at `.consensus/ledger.json` in your project root. It tracks:

- **10 consensus states**: `proposed`, `discussing`, `confirmed`, `disputed`, `deferred`, `unclear`, `stale`, `unstable`, `superseded`, `abandoned`
- **Structured confirmations**: 5 required fields per confirmed point (statement, reasoning, reservations, dependencies, confidence)
- **Dependency graph**: 4 relation types (`depends_on`, `refines`, `conflicts_with`, `supersedes`)
- **State history**: Full transition log for every consensus point
- **Sycophancy flags**: 5 detection patterns applied to every confirmation

## Files

| File | Purpose |
|------|---------|
| `.codex-plugin/plugin.json` | Codex plugin manifest — declares hooks and skills |
| `hooks/hooks.json` | SessionStart hook configuration |
| `hooks/session-start.md` | Layer 1 injection prompt — comprehensive consensus awareness instructions |
| `skills/consensus-track.md` | 7-step passive tracking protocol |
| `skills/consensus-check.md` | Status display with summary, recommendations, and actions |
| `skills/consensus-audit.md` | 5-step adversarial audit for sycophancy and consistency |
| `skills/consensus-bridge.md` | Workflow gate integration (brainstorming, planning, verification) |
| `README.md` | This file |

## Design Principles

1. **Silence is not consent** — Only explicit structured confirmation marks a point as `confirmed`. Silence for 5 rounds = `stale`.
2. **True consensus contains dissent** — The `reservations` field is mandatory. A consensus point without reservations is suspicious by construction.
3. **Consensus is a dependency graph** — Track relationships; cascade changes. When upstream consensus is modified, downstream points become `unstable`.
4. **Transparent, not disruptive** — Layer 1 operates silently. Layer 2 speaks only at key moments or when asked.
5. **Distrust your own sycophancy** — Actively self-audit for agreement patterns that feel too easy.
