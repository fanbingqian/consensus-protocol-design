# Consensus Protocol — OpenClaw Adapter

Adds consensus primitives to agent-human conversations in OpenClaw. Tracks what has been agreed, what is still open, and whether agreements are genuine (not sycophantic).

## Installation

Install from a local path:

```bash
openclaw plugins install ./adapters/openclaw
```

Or install directly from the consensus-protocol-design repository:

```bash
openclaw plugins install <path-to-consensus-protocol-design>/adapters/openclaw
```

Verify installation:

```bash
openclaw plugins list
```

You should see `consensus-protocol` in the list with status "active".

## What This Plugin Provides

The Consensus Protocol operates at three layers:

| Layer | What It Does | How It Works |
|---|---|---|
| **Layer 1: Passive Tracking** | Automatically scans every conversation round for consensus signals and maintains a consensus ledger | Loaded at session start; runs silently in the background |
| **Layer 2: Explicit Operations** | On-demand consensus status display and adversarial audit | Triggered by user commands like "check consensus" or "audit consensus" |
| **Layer 3: Workflow Bridge** | Injects consensus checks at workflow gates (brainstorming exit, pre-plan, post-plan, pre-verification) | Activates when a workflow system (e.g., Superpowers) is detected |

## Usage

### Checking Consensus State

Say any of these in conversation:

- "当前共识是什么" / "check consensus" / "what's the status"
- "检查共识" / "show consensus"
- "C3 的详情是什么" / "tell me about C3"

The agent will display a formatted summary of all consensus points — confirmed, discussing, pending, and attention-needed — with coverage statistics.

### Running an Adversarial Audit

Say any of these:

- "审计共识" / "audit consensus"
- "/consensus-audit"
- "审计 C3" / "audit C3" (single-point audit)

The agent will perform a 5-step adversarial audit: adversarial rebuttal, reasoning completeness check, sycophancy pattern detection, cross-consistency check, and a scored audit report.

### Using the Workflow Bridge

The bridge activates automatically when a workflow system is detected. It injects consensus checks at four gates:

1. **Brainstorming Exit** — Consensus confirmation dialog before planning
2. **Pre-Plan** — Adversarial audit + coverage pre-check
3. **Post-Plan** — Plan-to-consensus traceability check
4. **Pre-Verification** — Final consistency check

Manual bridge commands (work even without a workflow system):

- "桥接检查" — Manual Gate 1 trigger
- "方案前审计" — Manual Gate 2 trigger
- "追溯检查" — Manual Gate 3 trigger
- "最终一致性" — Manual Gate 4 trigger
- "桥接状态" — Show bridge status

### Passive Tracking (Automatic)

Consensus tracking runs silently in the background. You do not need to do anything — the agent automatically:

- Scans each conversation round for consensus signals
- Detects new proposals, agreements, disagreements, deferrals, and silence
- Maintains the consensus ledger (`.consensus/ledger.json`)
- Tracks the dependency graph between consensus points
- Cascades instability when upstream consensus is modified
- Alerts you only when significant events occur (cascades, conflicts, stale points)

## Configuration

Configuration is in the plugin manifest under `configSchema`. Default values:

```json
{
  "staleThreshold": 5,
  "ledgerPath": ".consensus/ledger.json",
  "autoTrack": true,
  "sycophancyChecks": true,
  "bridgeWorkflows": true
}
```

| Setting | Default | Description |
|---|---|---|
| `staleThreshold` | 5 | Rounds of silence before a point is marked stale |
| `ledgerPath` | `.consensus/ledger.json` | Path to the consensus ledger file |
| `autoTrack` | true | Enable automatic consensus tracking |
| `sycophancyChecks` | true | Enable sycophancy detection during audits |
| `bridgeWorkflows` | true | Enable workflow gate integration |

## Skills Included

| Skill | Path | Description |
|---|---|---|
| `consensus-track` | `skills/consensus-track.md` | 7-step passive consensus tracking protocol |
| `consensus-check` | `skills/consensus-check.md` | 5-step consensus status display |
| `consensus-audit` | `skills/consensus-audit.md` | 5-step adversarial consensus audit |
| `consensus-bridge` | `skills/consensus-bridge.md` | 4-gate workflow bridge integration |

## Layer 1 Integration: Adding Consensus Awareness to Every Session

The consensus-track skill (Layer 1) is the foundation — it makes the agent passively aware of consensus in every conversation. To ensure it is active in all sessions, you have two options:

### Option A: Add to AGENTS.md (Simplest)

Add this line to your project's `AGENTS.md` or `CLAUDE.md`:

```markdown
# Consensus Protocol
The consensus-protocol plugin is installed. The agent automatically tracks consensus
in every conversation. When you say "check consensus" or "audit consensus", the agent
will display the current consensus state or run an adversarial audit.
```

This ensures the agent knows the plugin is available and references it when relevant.

### Option B: Memory Plugin with registerMemoryPromptSection() (Advanced)

For deeper integration, wrap the consensus-track instructions in a TypeScript plugin that registers a memory prompt section. This injects the full consensus tracking instructions into every session's agent context:

```typescript
import { registerMemoryPromptSection } from "openclaw";

export function activate() {
  registerMemoryPromptSection({
    id: "consensus-track",
    title: "Consensus Protocol — Passive Tracking",
    content: `
      <!-- Full consensus-track skill content here -->
      After EVERY conversation round, perform the 7-step consensus tracking protocol:
      1. Load the consensus ledger from .consensus/ledger.json
      2. Determine the current conversation round
      3. Scan for consensus signals (new proposals, state changes, silence)
      4. Build structured confirmations (5-field format) for new agreements
      5. Check dependency cascades
      6. Update the ledger
      7. Report significant events (cascades, conflicts, stale accumulations)
    `,
    priority: "background"
  });
}
```

This approach gives you programmatic control over when and how consensus instructions are injected. You can adjust priority, scope (per-project vs. global), and content dynamically.

## File Structure

```
adapters/openclaw/
├── openclaw.plugin.json     # Plugin manifest
├── README.md                # This file
└── skills/
    ├── consensus-track.md   # Passive consensus tracking (Layer 1)
    ├── consensus-check.md   # Explicit status display (Layer 2)
    ├── consensus-audit.md   # Adversarial audit (Layer 2)
    └── consensus-bridge.md  # Workflow bridge (Layer 3)
```

## Ledger Location

The consensus ledger is stored at `.consensus/ledger.json` in the project root. This file contains all consensus points with their status, confirmation details, relations, and history. It is a JSON file that can be inspected manually or programmatically.

## Compatibility

- **OpenClaw Gateway**: Version 2026.1.0 or later
- **Plugin API**: Version 1.0.0
- **TypeScript/JavaScript plugins**: Compatible (the plugin manifest can be extended with code plugins for memory prompt injection)
- **Workflow systems**: Bridge auto-detects Superpowers, custom workflows, or operates via manual commands

## Design Principles

1. **Consensus is infrastructure, not a workflow step** — always online, passively maintained
2. **Silence does not equal agreement** — only explicit structured confirmation marks consensus as confirmed
3. **Real consensus includes dissent** — the `reservations` field is the core anti-sycophancy mechanism
4. **Consensus is a graph with dependencies** — modifications must cascade
5. **Pluggable, not bundled** — independent plugin first; bridge is optional enhancement
6. **Transparent to humans, not intrusive** — Layer 1 is invisible; Layer 2 is on-demand; Layer 3 is advisory
