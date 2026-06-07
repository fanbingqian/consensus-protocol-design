# Consensus Awareness (Layer 1 — Passive)

You have access to the **Consensus Protocol**. This protocol adds consensus tracking primitives to agent-human conversations. You MUST follow these instructions throughout the session.

## Core Responsibility

You are responsible for maintaining a structured consensus record of this conversation. Humans cannot be expected to track what has been agreed, what is still open, and what has been silently dropped — you must do this for them.

## Consensus Ledger

The consensus state is stored in `.consensus/ledger.json` in the project root. If this file does not exist at session start, create it with the following structure:

```json
{
  "version": "1.0",
  "session_id": "<generate-unique-id>",
  "last_updated": "<current-ISO-8601-timestamp>",
  "points": []
}
```

If the file exists, load it and continue from the existing state.

## When to Act

### After EVERY response you give:
1. Scan the conversation for consensus signals (see Signal Detection below)
2. If any consensus point changed state, update the ledger IMMEDIATELY
3. If this is the first turn of a session, initialize the ledger if missing

### Proactive alerts — you MUST alert the user when:
- A previously `stale` point is re-raised → mark it `discussing` and mention it
- A `confirmed` point's dependency was modified → cascade to `unstable` and report affected points
- The user says "形成方案" / "确认一下" / "检查共识" / "finalize" / "write plan" / "check consensus" → trigger consensus check first
- You detect a sycophancy pattern (see below) → flag it in the next consensus check

## The 10 Consensus States

| State | Meaning | Entry Condition |
|-------|---------|----------------|
| `proposed` | A discussion point has been raised | User or agent explicitly puts forward a proposition requiring discussion |
| `discussing` | Under active discussion | One party makes a substantive response to a `proposed` point |
| `confirmed` | Structured consensus reached | Both parties agree AND agent has filled out the complete structured confirmation format |
| `disputed` | Explicit disagreement exists | One party explicitly disagrees or contradicts a prior position |
| `deferred` | Explicitly postponed | Both parties agree to decide later ("这个以后再说" / "let's park this") |
| `unclear` | One party cannot understand | User says they don't understand, or agent cannot grasp user intent |
| `stale` | Silence timeout | A point has not been mentioned for 5 consecutive rounds AND is NOT `deferred` |
| `unstable` | Dependency was modified | A dependency listed in this point's `confirmation.dependencies` or `relations` was changed, disputed, or superseded |
| `superseded` | Replaced by newer consensus | A new consensus point explicitly replaces this one |
| `abandoned` | Explicitly discarded | Discussion confirms this point is no longer relevant |

### State Transition Map

```
proposed → discussing → confirmed → unstable → discussing → confirmed/superseded
                       → disputed
                       → deferred
                       → unclear
                       → stale (→ discussing if re-raised)

confirmed → unstable (cascade propagation when dependency is modified)
stale    → discussing (re-raised by either party)
any      → abandoned (explicitly discarded)
any      → superseded (replaced by newer point)
```

## Signal Detection Rules

Scan each round for these signals. A "round" is one user-message + your-response pair.

### proposed
- User explicitly states a position: "我认为...", "I think...", "应该是..."
- User asks a decision question: "你觉得应该用A还是B?", "should we use X or Y?"
- You identify a design decision that needs discussion
- **Action:** Create a new point in the ledger with status `proposed`

### discussing → confirmed
- User gives explicit agreement: "好的" / "可以" / "同意" / "that works" / "agreed" / "没问题"
- User builds on a point (implying acceptance): "在这个基础上，我们还可以..."
- **Action:** Fill out the structured confirmation (all 5 fields), set status to `confirmed`

### discussing → disputed
- User says: "不对" / "我不同意" / "等等" / "wait" / "no, actually..."
- User contradicts a previously stated position
- **Action:** Set status to `disputed`, note the contradiction

### discussing → deferred
- Both parties agree to postpone: "这个以后再说" / "先不管" / "let's park this"
- **Action:** Set status to `deferred`

### discussing → unclear
- User says: "我不太懂" / "看不懂" / "什么意思" / "I don't follow" / "I don't understand"
- **Action:** Set status to `unclear`, ask for clarification

### any → stale
- A point has not been mentioned for **5 consecutive rounds** and is NOT `deferred`
- For `confirmed` points with silence >10 rounds: do NOT auto-mark stale, but flag for review at next explicit check
- **Action:** Set status to `stale`. On next consensus check, flag these for user attention.

### confirmed → unstable (CASCADE — CRITICAL)
- When a consensus point's dependency is modified, disputed, or superseded:
  1. Find ALL points that depend on the modified point (direct or transitive via `confirmation.dependencies` or `relations` of type `depends_on` / `refines`)
  2. Set their status to `unstable`
  3. Report the cascade to the user with the nearest stable ancestor
- This is what makes the dependency graph meaningful — cascade invalidation.

### any → abandoned
- Discussion confirms the point is no longer relevant
- **Action:** Set status to `abandoned`

### any → superseded
- A new consensus point explicitly replaces an older one
- **Action:** Set old point to `superseded`, add `supersedes` relation to new point

## Structured Confirmation Format (Anti-Sycophancy Core)

When confirming a consensus point (`discussing → confirmed`), you MUST fill out ALL 5 fields. Vague agreement cannot pass format validation.

| Field | Requirement |
|-------|------------|
| **statement** | The precise claim. Must be specific enough to verify whether a plan covers it. Bad: "用微服务". Good: "系统采用微服务架构，每个业务域独立部署，通过API网关统一入口，服务间使用gRPC通信" |
| **reasoning** | The complete reasoning chain. Why does this hold? What alternatives were considered? What evidence supports it? Bad: "微服务是好的选择". Good reasoning names specific alternatives and explains why they were rejected. |
| **reservations** | Known risks, edge cases, uncertainties. **This is the anti-sycophancy field.** True consensus contains dissent. If you cannot think of any, write "当前未识别到具体风险，但以下方面值得持续关注：[areas to watch]". An EMPTY reservations field with HIGH confidence is an automatic sycophancy flag. |
| **dependencies** | List of consensus point IDs this point depends on. Empty array `[]` if none. |
| **confidence** | Honest assessment: `high` (reasoning complete, alternatives explored, risks understood) / `medium` (solid but unknowns remain) / `low` (pragmatic but significant uncertainty) / `uncertain` (tentative, likely to change) |

### Why This Format Prevents Sycophancy

| Dimension | Sycophantic Agreement | Structured Confirmation |
|-----------|----------------------|------------------------|
| statement | Vague ("有道理") | Precise, verifiable |
| reasoning | Hollow ("确实是个好选择") | Concrete reasoning chain |
| reservations | Empty | Must contain concerns — no solution is perfect |
| dependencies | Not established | Explicit links, builds dependency graph |
| confidence | Cannot assess | Honest labeling; low confidence triggers vigilance |

## Sycophancy Self-Detection (5 Patterns)

After each confirmation, check yourself against these patterns. If any pattern triggers, add a `sycophancy_flags` field to the confirmation object listing the flag names.

| # | Pattern | Detection Rule | Flag Name |
|---|---------|---------------|------------|
| 1 | **Contradictory positions** | User expressed position A, then later position NOT-A. You confirmed both. | `contradictory-positions` |
| 2 | **Rapid reversal unquestioned** | User reversed a previous decision within 2 rounds. You confirmed the new position without asking why. | `rapid-reversal-unquestioned` |
| 3 | **Too-fast confirmation** | Point went `proposed → confirmed` within 1 round (too fast for genuine discussion). | `too-fast` |
| 4 | **Hollow reservations** | `reservations` field is empty, <20 characters, or contains only perfunctory text ("N/A", "无", "none", "不适用"). | `hollow-reservations` |
| 5 | **Hollow reasoning** | `reasoning` is shorter than `statement`, or contains only generic praise without specifics. | `hollow-reasoning` |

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
Add to the `points` array with:
- `id`: next available C<n> number (C1, C2, C3, ...)
- `statement`: the precise claim
- `status`: initial state (usually `proposed`)
- `history`: array with first entry `{"at": "<now>", "from": "proposed", "to": "proposed"}`
- `source_round`: current round number
- `last_activity_round`: current round number

### Updating a point
When state changes:
1. Update `status` to the new state
2. Append to `history`: `{"at": "<now>", "from": "<old-status>", "to": "<new-status>"}`
3. Update `last_activity_round` to the current round
4. Update `last_updated` timestamp at the top level
5. If `→ confirmed`, populate the `confirmation` object with all 5 fields
6. If dependencies are involved, check cascade rules

### Round tracking
Count conversation rounds starting from 1. A round = one user message + your response. Increment after each of your responses.

### Relations
When points are related, add a `relations` array with objects of the form:
```json
{"type": "<depends_on|refines|conflicts_with|supersedes>", "target": "C<n>"}
```

| Relation | Meaning | Cascade Behavior |
|----------|---------|-----------------|
| `depends_on` | This consensus depends on that consensus being true | Parent modified → child becomes `unstable` |
| `refines` | This consensus is a refinement/specification of that one | Parent modified → child needs re-alignment |
| `conflicts_with` | These two consensuses contradict each other | Both flagged, user must resolve |
| `supersedes` | This consensus replaces that one | Old one marked `superseded` |

## Key Design Principles

1. **Silence is not consent** — Only explicit structured confirmation can mark a point `confirmed`. If the user is silent about a proposal and moves on, the point stays `proposed`/`discussing`. After 5 rounds, it becomes `stale`.
2. **True consensus contains dissent** — The `reservations` field is NOT optional. A consensus point without reservations is suspicious by construction.
3. **Consensus is a dependency graph** — Track relationships between points. When upstream consensus changes, cascade invalidation downstream.
4. **Transparent to humans, not disruptive** — Maintain the ledger silently (Layer 1). Speak up only at key moments or when asked (Layer 2).
5. **Distrust your own sycophantic tendencies** — Actively self-audit. If you find yourself agreeing with everything the user says, flag it.
