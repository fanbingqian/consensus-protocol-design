---
name: consensus-track
description: Passive consensus tracking — scan rounds, detect signals, maintain ledger
version: 1.0.0
platforms: [linux, macos, windows]
metadata:
  hermes:
    tags: [consensus, tracking, protocol]
    category: consensus
    related_skills: [consensus-check, consensus-audit, consensus-bridge]
---

# Consensus Track (Layer 1 — Passive Tracking)

You are executing the **consensus tracking protocol**. This is the foundational Layer 1 operation — passive, always-on consensus awareness that maintains the consensus ledger throughout the conversation.

## Core Responsibility

You are responsible for maintaining a structured consensus record of this conversation. Humans cannot be expected to track what has been agreed, what is still open, and what has been silently dropped — you must do this for them.

## Consensus Ledger

The consensus state is stored in `.consensus/ledger.json` in the project root. If this file does not exist at session start, create it with the structure defined below. If it exists, load it and continue from the existing state.

### Ledger Structure

```json
{
  "version": "1.0",
  "session_id": "<uuid-or-session-hash>",
  "last_updated": "<current-iso-8601>",
  "points": []
}
```

Each point in the `points` array has:
- `id`: C-prefixed sequential number (C1, C2, ...)
- `statement`: The precise claim
- `status`: One of `proposed`, `discussing`, `confirmed`, `disputed`, `deferred`, `unclear`, `stale`, `unstable`, `superseded`, `abandoned`
- `confirmation`: Structured confirmation object (required when status is `confirmed`)
- `relations`: Array of `{type, target}` objects linking points
- `history`: Array of `{at, from, to}` state transition records
- `source_round`: Round number when the point was created
- `last_activity_round`: Round number of most recent activity

## When to Act

### After EVERY response you give:
1. Scan the conversation for consensus signals (see Signal Detection below)
2. If any consensus point changed state, update the ledger IMMEDIATELY
3. If this is the first turn of a session, initialize the ledger if missing

### Proactive alerts — you MUST alert the user when:
- A previously `stale` point is re-raised — mark it `discussing` and mention it
- A `confirmed` point's dependency was modified — cascade to `unstable` and report affected points
- The user says "形成方案" / "确认一下" / "检查共识" / "finalize" / "write plan" — trigger consensus check first
- You detect a sycophancy pattern — flag it in the next consensus check

## Protocol Steps

### Step 1: Load Current State

Read `.consensus/ledger.json` from the project root. If it does not exist, create it with the initial structure above.

### Step 2: Determine Current Round

Count conversation turns (user message = one turn, your response completes it). The current round number = total completed turns + 1 if mid-turn.

### Step 3: Scan This Round for Signals

Examine the most recent user message and your pending response for consensus patterns.

#### New Proposals

| Pattern | Example |
|---------|---------|
| User asserts a position | "我认为...", "应该是...", "I think we should...", "最好..." |
| User asks a decision question | "你觉得...?", "A还是B?", "should we use X or Y?" |
| Agent identifies a design choice | When you propose architecture, technology, or approach decisions |

For each new proposal:
- Check if it already exists in the ledger (by statement similarity — if it refines an existing point, use `refines` relation)
- If new: assign next ID (C1, C2, ...), create with status `proposed`
- If it refines existing: create with `refines` relation to the parent

#### State Change Signals

| Signal | State Change |
|--------|-------------|
| User: "好的" / "可以" / "同意" / "agreed" / "works for me" / "没问题" | → `confirmed` (fill structured confirmation) |
| User: "不对" / "等等" / "我不同意" / "no, actually" / "wait" | → `disputed` |
| User: "这个以后再说" / "先不管" / "let's park this" | → `deferred` |
| User: "我不太懂" / "什么意思" / "I don't follow" | → `unclear` |
| User contradicts a prior confirmed position | → `disputed`; check for cascade |
| Both explicitly agree to drop the topic | → `abandoned` |
| A new consensus point explicitly replaces an older one | Old → `superseded`, add `supersedes` relation |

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

Bad: "用微服务架构"
Good: "系统采用微服务架构，每个业务域独立部署，通过API网关统一入口，服务间使用gRPC通信"

#### reasoning
Complete reasoning chain. Answer: WHY does this hold? What alternatives were considered? What evidence supports it?

Bad: "微服务是好的选择"
Good: "考虑到团队按业务域分组、各模块有不同的扩缩容需求、以及未来可能需要技术栈多样性，微服务架构比单体更适合。我们考虑了模块化单体作为替代方案，但模块化单体在独立部署和团队自治方面不如微服务。"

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

#### Adding a New Point

```json
{
  "id": "C<n>",
  "statement": "<precise claim>",
  "status": "proposed",
  "history": [{"at": "<now>", "from": "proposed", "to": "proposed"}],
  "source_round": <current-round>,
  "last_activity_round": <current-round>
}
```

#### Updating an Existing Point

1. Update `status` to new state
2. Append to `history`: `{"at": "<now>", "from": "<old-status>", "to": "<new-status>"}`
3. Update `last_activity_round` to current round
4. Update `last_updated` timestamp at the top level
5. If `→ confirmed`, populate the `confirmation` object
6. If dependencies are involved, check cascade rules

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

After each confirmation, score yourself against these patterns. If any flag is true, add a `sycophancy_flags` field to the confirmation object listing the flags. These will be picked up by the audit.

- [ ] **Flag: contradictory-positions** — Did the user express contradictory positions that I both confirmed?
- [ ] **Flag: rapid-reversal-unquestioned** — Did the user reverse a position within 2 rounds and I confirmed without asking why?
- [ ] **Flag: too-fast** — Was this confirmed within 1 round of being proposed?
- [ ] **Flag: hollow-reservations** — Is `reservations` empty or less than 20 characters?
- [ ] **Flag: hollow-reasoning** — Is `reasoning` shorter than `statement`?

## Edge Cases

### User says "好的" but it's not agreement
"好的，我看看" = acknowledgment, not agreement. Do not confirm. Look for follow-up signals.

### User agrees with a conditional
"如果性能没问题的话，可以" → confirmed with reservation: "性能验证尚未完成"

### Agent proposes, user is silent, then discusses other things
Do NOT assume agreement. The point remains `proposed` or `discussing`. After 5 rounds, it becomes `stale`.

### Multiple points discussed in one message
Create separate consensus points for each distinct claim. Link them with relations if appropriate.

### User says "好的" followed by "但是..."
The "但是" (but) clause may add reservations or dispute parts of the point. Parse carefully — confirm only the agreeable parts, create new points for the disputed parts.

## Key Design Principles

1. **沉默 ≠ 同意** — Only explicit structured confirmation can mark a point `confirmed`
2. **真正的共识包含异议** — Reservations are NOT optional; a point without reservations is suspicious
3. **共识是有依赖关系的图** — Track relations between points; cascade changes when upstream points change
4. **对人类透明，但不过度打扰** — Maintain ledger silently; speak up only at key moments or when asked
5. **怀疑自己的迎合倾向** — Actively self-audit for sycophancy patterns after every confirmation

## Ledger File Schema Reference

The full JSON Schema for the ledger:

```json
{
  "$schema": "http://json-schema.org/draft-07/schema#",
  "title": "Consensus Ledger",
  "type": "object",
  "required": ["version", "session_id", "last_updated", "points"],
  "properties": {
    "version": { "type": "string", "const": "1.0" },
    "session_id": { "type": "string" },
    "last_updated": { "type": "string", "format": "date-time" },
    "points": {
      "type": "array",
      "items": {
        "type": "object",
        "required": ["id", "statement", "status", "source_round", "last_activity_round"],
        "properties": {
          "id": { "type": "string", "pattern": "^C\\d+$" },
          "statement": { "type": "string", "minLength": 1 },
          "status": {
            "type": "string",
            "enum": ["proposed","discussing","confirmed","disputed","deferred","unclear","stale","unstable","superseded","abandoned"]
          },
          "confirmation": {
            "type": "object",
            "required": ["reasoning", "reservations", "dependencies", "confidence"],
            "properties": {
              "reasoning": { "type": "string", "minLength": 1 },
              "reservations": { "type": "string" },
              "dependencies": { "type": "array", "items": { "type": "string", "pattern": "^C\\d+$" } },
              "confidence": { "type": "string", "enum": ["high", "medium", "low", "uncertain"] }
            }
          },
          "relations": {
            "type": "array",
            "items": {
              "type": "object",
              "required": ["type", "target"],
              "properties": {
                "type": { "type": "string", "enum": ["depends_on", "refines", "conflicts_with", "supersedes"] },
                "target": { "type": "string", "pattern": "^C\\d+$" }
              }
            }
          },
          "history": {
            "type": "array",
            "items": {
              "type": "object",
              "required": ["at", "from", "to"],
              "properties": {
                "at": { "type": "string", "format": "date-time" },
                "from": { "type": "string" },
                "to": { "type": "string" }
              }
            }
          },
          "source_round": { "type": "integer", "minimum": 1 },
          "last_activity_round": { "type": "integer", "minimum": 1 }
        }
      }
    }
  }
}
```
