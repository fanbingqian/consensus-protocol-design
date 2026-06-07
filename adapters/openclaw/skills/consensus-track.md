# Consensus Track — Passive Consensus Tracking

## Overview

This skill provides continuous, passive consensus tracking across conversation rounds. It is the core Layer 1 mechanism of the Consensus Protocol. The agent automatically scans each conversation round for consensus signals, updates the consensus ledger, and maintains the dependency graph — all without requiring explicit user invocation.

This skill should be loaded automatically at session start (via `SessionStart` hook or equivalent mechanism). It defines the complete 7-step protocol for round-by-round consensus tracking.

---

## The 7-Step Protocol

### Step 1: Load Current State

Before processing the current round, load the consensus ledger from disk.

**Ledger location**: `.consensus/ledger.json` in the project root (configurable via `configSchema.ledgerPath`).

**If the ledger file does not exist**: Initialize an empty ledger with the following structure:

```json
{
  "version": "1.0",
  "session_id": "<current-session-id>",
  "last_updated": "<current-timestamp>",
  "current_round": 0,
  "points": [],
  "meta": {
    "total_rounds_tracked": 0,
    "last_audit_round": null,
    "sycophancy_flags_raised": []
  }
}
```

**If the ledger exists**: Load all points into memory, indexed by `id`. Build the dependency graph from `relations` arrays. Verify structural integrity (no duplicate IDs, referential integrity for all relation targets).

**Round counter**: The `current_round` field tracks which conversation round the ledger reflects. Each new round increments this counter by 1. Round counting starts from 1 (the first round of the conversation after session start).

### Step 2: Determine Current Round

Identify which round of the conversation this is:

- **If this is the first round tracked**: Set `current_round` to 1.
- **If resuming from a previous session**: Read the last `current_round` from the ledger. The next round is `last_round + 1`.
- **If the conversation has been going for N user-agent exchanges before tracking began**: Estimate the round number based on available context. Prefer underestimation to overestimation.

The round number is used for:
- `source_round`: the round in which a point was first proposed
- `last_activity_round`: the last round in which this point was discussed or mentioned
- Silence detection: `current_round - last_activity_round > staleThreshold`

### Step 3: Scan Current Round for Signals

Examine the most recent exchange (user message + agent response, or the current turn) and detect consensus-relevant signals.

#### 3A. Signal Detection: New Proposals

A **new discussion point** is detected when the user or agent introduces a specific claim, decision, requirement, or question that requires explicit agreement or resolution. Look for these patterns:

| Signal Type | Description | Detector Pattern | Examples |
|---|---|---|---|
| **Decision Proposal** | A concrete choice is put forward for agreement | "should we", "I think we should", "let's go with", "we'll use", "the plan is to" | "I think we should use PostgreSQL" |
| **Requirement Statement** | A constraint or requirement is asserted | "must", "need to", "requires", "has to", "important that" | "The system must handle 10k concurrent users" |
| **Design Claim** | An architectural or design assertion | "the architecture should", "the pattern here is", "this belongs in" | "This should be a separate microservice" |
| **Tradeoff Resolution** | A tradeoff is resolved in favor of one option | "tradeoff is acceptable", "worth the cost", "we can live with", "priority is" | "The performance hit is worth the maintainability gain" |
| **Scope Decision** | Explicit inclusion or exclusion of work | "in scope", "out of scope", "we won't", "not for v1", "we'll skip" | "Authentication is out of scope for v1" |

**Action on detection**: Create a new point in `proposed` status with a unique ID (C1, C2, C3...), record the `source_round` and `last_activity_round` as the current round, and capture the original statement text.

#### 3B. Signal Detection: State Changes

A **state change** is detected when an existing point is explicitly addressed. Look for these patterns:

| Signal | Description | Detector Pattern (user) | Detector Pattern (agent) | New Status |
|---|---|---|---|---|
| **Explicit Agreement** | User agrees with a proposal | "好的", "可以", "同意", "yes", "agreed", "sounds good", "makes sense", "go with that", "OK", "没问题", "就这么办" | N/A — agent does not unilaterally confirm | Transition toward `confirmed` (requires structured confirmation) |
| **Conditional Agreement** | User agrees but with conditions | "可以，但是...", "yes but...", "同意，不过...", "agreed, as long as...", "ok if..." | N/A | Transition toward `confirmed` with reservations captured |
| **Explicit Disagreement** | User rejects or disagrees | "不对", "no", "不同意", "disagree", "不是", "不行", "won't work", "that's wrong" | Agent identifies a flaw or contradiction | `disputed` |
| **Confusion / Unclear** | User indicates they don't understand | "不懂", "confused", "不明白", "what do you mean", "看不懂", "explain more" | Agent flags inability to parse user intent | `unclear` |
| **Deferral** | User explicitly postpones the topic | "以后再说", "defer", "later", "先不管", "not now", "下次讨论", "skip for now" | Agent suggests deferral and user agrees | `deferred` |
| **Supersession** | A new decision overrides a previous one | "改为", "instead", "换一个", "let's switch to", "actually, let's do X instead" | Agent identifies that new consensus replaces old | Old point → `superseded`; new point → `proposed` |
| **Revision / Rollback** | User changes a previously confirmed decision | "等等，之前说的...应该是...", "actually about what we decided...", "change of plans" | Agent identifies that a previous decision is being revisited | Old point → `unstable`; begin re-discussion |
| **Abandonment** | User explicitly says a point is no longer relevant | "这个不用管了", "forget about that", "not relevant anymore", "don't need this" | Agent confirms irrelevance | `abandoned` |

**Important rule for agent-side signals**: The agent should never unilaterally move a point to `confirmed`. The agent may detect that the conditions for confirmation are present (user agreed, reasoning is complete), but the actual transition to `confirmed` happens in Step 4 (Build Confirmation) with the structured format.

#### 3C. Signal Detection: Silence / Absence

Silence detection runs on every round. For each point not mentioned in the current round:

1. Calculate `rounds_since_last_activity = current_round - last_activity_round`
2. If `rounds_since_last_activity >= staleThreshold` (default 5):
   - **If the point is `deferred`**: Do NOT mark it stale. Deferred points are explicitly acknowledged as deferred — their silence is expected and consented to. Keep them in `deferred` status.
   - **If the point is `proposed` or `discussing`** and has never been confirmed: Mark as `stale`. This point was raised but never resolved — the silence likely means it was forgotten, not agreed to.
   - **If the point is `confirmed`**: Do NOT mark it stale. Confirmed points remain confirmed unless their dependencies are modified or they are explicitly superseded. Consensus does not expire just because no one talks about it.
   - **If the point is `disputed` or `unclear`** and has been silent: Mark as `stale`. The disagreement or confusion was never resolved — the silence indicates abandonment, not resolution.
3. Track `stale` points for proactive reporting in Step 7.

**Distinction between `stale` and `deferred`**:

| Aspect | `stale` | `deferred` |
|---|---|---|
| **Decision** | Implicit — no one decided | Explicit — both agreed to postpone |
| **Intent** | Unknown (forgotten? avoided? assumed-done?) | Known (postponed intentionally) |
| **Agent response** | Proactively remind the user | Respect the deferral; mention in summary only |
| **Re-activation** | Easy — user says "oh right, about X..." | Requires explicit "let's revisit the deferred point about X" |

### Step 4: Build Confirmation for New Agreements

When the user has expressed agreement with a point (explicitly or through clear affirmative language), the agent must construct the structured confirmation. This is the core anti-sycophancy mechanism.

#### 4.1 The 5-Field Structured Confirmation Format

```json
{
  "id": "C<n>",
  "statement": "<precise, verifiable statement of what was agreed>",
  "reasoning": "<complete reasoning chain: why this claim holds>",
  "reservations": "<known risks, boundary conditions, uncertainties — MUST NOT be empty for genuine consensus>",
  "dependencies": ["<C<x>", "C<y>"],
  "confidence": "high | medium | low | uncertain"
}
```

#### 4.2 Field Requirements and Quality Checks

**`statement` field**:
- Must be specific enough that a future reader can determine whether a design decision aligns with it
- Must avoid vague language: "use good practices" is unacceptable; "use PostgreSQL with connection pooling (pgbouncer)" is acceptable
- Must be one coherent claim per point (split multi-claim messages into separate points)
- Good: "The API gateway will use token-bucket rate limiting with a default of 1000 req/s per tenant"
- Bad: "Rate limiting seems like a good idea" (too vague)
- Bad: "We should use Redis for caching and also Postgres for the main DB and also JWT for auth" (multiple claims)

**`reasoning` field**:
- Must contain a verifiable reasoning chain, not just agreement
- Must include at least one specific technical or logical justification
- If the reasoning merely restates the statement in different words, flag as insufficient
- Good: "PostgreSQL is chosen because: (1) the data model is relational — users, orders, products all have FK relationships; (2) we need ACID transactions for payment integrity; (3) the team has PostgreSQL operational experience; (4) it supports the JSONB type for the semi-structured metadata fields we discussed."
- Bad: "PostgreSQL is a good choice for our needs" (empty reasoning)
- Bad: "I agree, this makes sense" (pure social agreement, no reasoning)

**`reservations` field** (anti-sycophancy field):
- Must identify at least one genuine limitation, risk, boundary, or uncertainty
- An empty `reservations` field with `confidence: "high"` is automatically flagged as suspicious (Flag: EMPTY_RESERVATIONS_HIGH_CONFIDENCE)
- A `reservations` field with only trivial/performative content ("might be wrong, but probably not") is flagged (Flag: PERFUNCTORY_RESERVATIONS)
- Good: "Reservations: (1) The 1000 req/s limit is based on current traffic estimates — if the mobile app launch drives 3x expected users, we'll need to revisit; (2) token-bucket doesn't handle burst patterns well; we may need to switch to leaky-bucket if bursts become common; (3) the pgbouncer configuration assumes a max of 50 concurrent connections — this needs load testing before production."
- Bad: "" (empty — flagged)
- Bad: "None really, it's a solid approach" (performative — flagged)

**`dependencies` field**:
- Must list all other consensus points that this point logically depends on
- If this point was discussed in the context of a higher-level decision, link it via `depends_on` relation
- If this point refines or details a higher-level point, link it via `refines` relation
- An empty dependencies array is acceptable only if this is a truly foundational/root-level decision
- Each listed dependency must exist in the ledger; unresolved references are flagged

**`confidence` field**:
- `high`: The reasoning is complete, reservations are substantive but do not undermine the conclusion, and the decision has been discussed across multiple rounds
- `medium`: The reasoning is mostly sound but has minor gaps, or the discussion was brief (1-2 rounds)
- `low`: The reasoning has known gaps, the decision was made quickly, or reservations are significant
- `uncertain`: Either party expressed hesitation; the confirmation is tentative

#### 4.3 Confirmation Building Procedure

1. Extract the user's agreement signal and the specific point being agreed to
2. Review the discussion history for this point: what arguments were made, what alternatives were considered, what concerns were raised
3. Construct all 5 fields based on the discussion content
4. If the discussion lacks substance for any field (e.g., no reasoning was ever discussed, no reservations were raised), **do not fabricate content**. Instead:
   - Set `confidence` to `low` or `uncertain`
   - In `reservations`, note: "This was confirmed quickly without deep discussion of risks — further review recommended"
   - In `reasoning`, capture whatever was actually discussed, even if thin
5. Apply the Sycophancy Detection Checklist (see Step 4.5) before finalizing

#### 4.4 Good vs. Bad Examples

**GOOD — substantive confirmation**:
```json
{
  "id": "C3",
  "statement": "The system will use PostgreSQL 15+ as the primary database, with pgbouncer for connection pooling, configured for max 50 concurrent connections per instance.",
  "reasoning": "Discussed across rounds 4-6. User initially considered MongoDB but agreed with the relational argument: (1) the core domain (orders, payments, users) is inherently relational with strict FK constraints; (2) ACID transactions are non-negotiable for payment integrity; (3) the team's operational expertise is in PostgreSQL. MongoDB was considered for the activity log but that was deferred to C8.",
  "reservations": "(1) The 50-connection limit is an estimate — needs load testing before production. (2) If the mobile team's projections are accurate, we may hit connection limits during peak hours and need read replicas sooner than planned. (3) pgbouncer adds operational complexity — the DevOps team hasn't managed it before.",
  "dependencies": ["C1"],
  "confidence": "high"
}
```

**BAD — sycophantic / empty confirmation**:
```json
{
  "id": "C3",
  "statement": "We'll use PostgreSQL",
  "reasoning": "PostgreSQL is a great choice for this project",
  "reservations": "",
  "dependencies": [],
  "confidence": "high"
}
```
This would be flagged for: EMPTY_RESERVATIONS_HIGH_CONFIDENCE, INSUFFICIENT_REASONING, VAGUE_STATEMENT.

#### 4.5 Sycophancy Detection Checklist (Pre-Confirmation)

Before finalizing any confirmation, check these 5 items:

1. **Substance Check** (Flag: INSUFFICIENT_REASONING): Is the reasoning chain at least 2 sentences with at least one specific technical/logical detail? If the reasoning is shorter than a typical sentence and contains no concrete details, flag it.

2. **Reservations Check** (Flag: EMPTY_RESERVATIONS_HIGH_CONFIDENCE): If `reservations` is empty and `confidence` is `high`, flag it. No real-world decision has zero reservations with high confidence. Either the reservations are being suppressed (sycophancy) or the confidence should be lower. The only exception is if the point is a pure user preference with no technical implications (e.g., "I prefer dark mode").

3. **Reservations Quality Check** (Flag: PERFUNCTORY_RESERVATIONS): If `reservations` contains only vague, non-specific content like "might have issues" or "could be wrong" without naming specific risks, flag it. Real reservations name concrete scenarios.

4. **Speed Check** (Flag: RAPID_CONFIRMATION): If this point was first proposed and confirmed within the same round (no discussion across rounds), and `confidence` is `high`, flag it. Genuine high-confidence consensus requires at least some back-and-forth. Exception: the point is trivial and purely factual (e.g., "The API will use HTTPS").

5. **Contradiction Check** (Flag: CONTRADICTORY_AGREEMENT): If the user has expressed contradictory positions across different rounds (e.g., round 3: "must be fast" → round 5: "must be simple, speed doesn't matter for v1"), and the agent confirmed both without noting the tension, flag both confirmations. Genuine consensus acknowledges and resolves contradictions; sycophancy confirms both sides without question.

### Step 5: Check Cascades (Dependency Propagation)

After any state change, check whether the change propagates through the dependency graph.

#### 5.1 When a Confirmed Point is Modified or Disputed

If a point `C<n>` that was `confirmed` is now being re-discussed (transitioned to `discussing`, `disputed`, or `unstable`):

1. **Find all dependent points**: Query the ledger for all points that have `C<n>` in their `dependencies` array or have a `depends_on` or `refines` relation targeting `C<n>`.
2. **Cascade the instability**: For each dependent point:
   - If its status is `confirmed`, change it to `unstable`
   - Record the reason: "Dependency C<n> was modified (round <r>)"
   - Add a history entry: `{"at": "<timestamp>", "from": "confirmed", "to": "unstable", "reason": "C<n> modified"}`
3. **Recurse**: For each newly `unstable` point, repeat the cascading check (points that depend on the newly unstable point also become unstable).
4. **Identify stable anchor**: Find the nearest ancestor in the dependency chain that remains `confirmed`. This is the "最近稳定祖先" (nearest stable ancestor) — the suggested point from which to resume discussion.

#### 5.2 Conflict Detection

When a new confirmation is being built for point `C<n>`, check all existing `confirmed` points for logical conflicts:

1. **Direct contradiction**: If `C<n>.statement` directly contradicts an existing `C<m>.statement`, create a `conflicts_with` relation between them. Both points remain `confirmed` but the conflict is flagged for human resolution.
2. **Implied contradiction**: If the reasoning chain or implications of `C<n>` contradict `C<m>`, flag but do not auto-create a conflict relation unless the contradiction is clear-cut.
3. **User notification**: When conflicts are detected, include them in the round report (Step 7).

#### 5.3 Cycle Detection

Before adding a new `depends_on` or `refines` relation, check for cycles:

1. Starting from the proposed new dependency target, traverse all outgoing dependency edges.
2. If the traversal reaches the point being confirmed, a cycle would be created.
3. Reject the relation and flag the cycle for the user. Do not add circular dependencies.
4. In the report, note: "Detected potential cycle: C<n> → ... → C<target> → C<n>. Please resolve the dependency order."

Cycle detection is important because circular dependencies among consensus points indicate a logical flaw — if A depends on B and B depends on A, neither can be independently established.

### Step 6: Update the Ledger

After processing all signals, building confirmations, and checking cascades, write the updated ledger back to disk.

#### 6.1 Point Creation (New Points)

For each newly detected proposal:

```json
{
  "id": "C<n>",
  "statement": "<original proposal text>",
  "status": "proposed",
  "confirmation": null,
  "relations": [],
  "history": [
    {
      "at": "<timestamp>",
      "from": null,
      "to": "proposed",
      "round": <current_round>,
      "trigger": "<what triggered detection>"
    }
  ],
  "source_round": <current_round>,
  "last_activity_round": <current_round>
}
```

#### 6.2 Point Update (Status Changes)

For each status transition, append a history entry and update the fields:

```json
{
  "history": [
    ...existing_entries,
    {
      "at": "<timestamp>",
      "from": "<old_status>",
      "to": "<new_status>",
      "round": <current_round>,
      "trigger": "<what triggered the transition>"
    }
  ],
  "status": "<new_status>",
  "last_activity_round": <current_round>,
  "confirmation": <structured-confirmation-object-if-confirmed>
}
```

#### 6.3 Relation Management

When adding relations:
- Add a `relations` entry: `{"type": "<type>", "target": "C<n>", "established_round": <current_round>}`
- The `type` must be one of: `depends_on`, `refines`, `conflicts_with`, `supersedes`
- Verify the target exists in the ledger before adding

When cascade logic invalidates a relation, do not remove the relation entry; instead, add a `valid_until` field or a new history entry indicating the cascade.

#### 6.4 Ledger Metadata Update

```json
{
  "meta": {
    ...existing_meta,
    "current_round": <new_round_number>,
    "total_rounds_tracked": <incremented>,
    "last_updated": "<timestamp>"
  }
}
```

### Step 7: Report (Round Summary)

After updating the ledger, generate a minimal round summary. This summary should be brief and non-intrusive (Layer 1 is passive), but should alert the user to significant events.

#### 7.1 What to Report Proactively

Report these events without waiting for the user to ask:

| Event | Report Content |
|---|---|
| **New consensus confirmed** | "Consensus recorded: [C<n>] <brief statement> (confidence: <level>)" |
| **Cascade triggered** | "Dependency cascade: C<n> was modified, marking C<x>, C<y>, C<z> as unstable. Nearest stable anchor: C<a>. Suggest revisiting from C<x>." |
| **Conflict detected** | "Consensus conflict: [C<n>] conflicts with [C<m>]. Both are confirmed but logically inconsistent. Human resolution needed." |
| **Stale points accumulated** | "N discussion points have been silent for M+ rounds and are now marked stale. This may indicate forgotten topics rather than resolved ones. Review at next consensus check." |

#### 7.2 What NOT to Report Proactively

Do not report:
- Routine status updates (every round saying "ledger updated" is noise)
- Points moving from `proposed` to `discussing` (this is normal flow)
- Individual silence ticks (only report when the threshold is crossed)
- Non-conflict cascade checks that found nothing (only report when cascade is triggered)

#### 7.3 Report Format

Keep it concise:
```
[Consensus] Round <N>: <event-summary>.
```

If nothing significant happened, produce no output. Silent tracking is the goal of Layer 1.

---

## Edge Cases

### Edge Case 1: False "好的" (False "OK")

**Scenario**: The user says "好的" as a conversation acknowledgment, not as agreement to a specific proposal. For example, the agent explains a concept and the user says "好的, got it" — this means "I understand," not "I agree with the proposed approach."

**Detection**: Check whether there was an active proposal awaiting confirmation. If "好的" follows an explanatory message (the agent was explaining, not proposing), do not treat it as consensus. If "好的" follows a specific proposal or question like "Should we use X?", then treat it as agreement.

**Rule**: Distinguish between acknowledgment ("好的, understood") and agreement ("好的, let's do that"). Context determines which it is. When in doubt, do not confirm — instead, seek clarification in the next round.

### Edge Case 2: Conditional Agreement

**Scenario**: The user says "可以，但我觉得还需要考虑 X" (OK, but I think we also need to consider X). This is conditional agreement — the user agrees in principle but has reservations.

**Detection**: The key pattern is agreement signal + conjunction + additional condition/concern. "Yes but", "可以但是", "同意不过".

**Handling**:
1. Build the structured confirmation as usual
2. Capture the condition in the `reservations` field explicitly: "User conditional: agreement is contingent on addressing X"
3. Set `confidence` to at most `medium` (conditional agreement is not full confidence)
4. If the condition represents a new point to resolve, create a separate point for it
5. The original point can be `confirmed` (with reservations), not `deferred`

### Edge Case 3: Silent Non-Agreement

**Scenario**: The agent proposes something, and the user does not respond to it at all — they change the subject, ask a different question, or ignore the proposal. The proposal was made but never acknowledged.

**Detection**: After the agent makes a proposal, scan the user's next message. If the user's message contains zero reference to the proposal (no keywords, no acknowledgment), mark the proposal as still `proposed` (not `discussing`). The `last_activity_round` is the round the proposal was made, not the current round.

**Handling**:
1. Keep the point in `proposed` status
2. After `staleThreshold` rounds of complete silence on this point, mark as `stale`
3. When the user next asks for consensus status, list this as "Proposed but never discussed — may have been missed or intentionally ignored"
4. Do NOT interpret silence as agreement. This is a core principle.

### Edge Case 4: Multi-Point Messages

**Scenario**: A single user message contains multiple distinct proposals, agreements, or disagreements. For example: "OK let's use Postgres. For caching, Redis makes sense. But I don't think we need a message queue yet."

**Detection**: Scan the message sentence by sentence. Each independent claim or decision is a separate point.

**Handling**:
1. Split into separate points: C<n> for Postgres, C<n+1> for Redis, C<n+2> for message queue
2. Each point gets its own status: C<n> and C<n+1> may be `confirmed`, while C<n+2> may be `disputed` or `deferred`
3. Each point gets its own history, confirmation, and relations
4. In the round report, summarize all points from the multi-point message together for coherence

---

## Implementation Notes

### Automatic Execution

This skill is designed for automatic execution after every conversation round. In OpenClaw, this can be achieved through:
- A `postMessage` hook that triggers consensus scan after each user message
- A `preResponse` hook that triggers consensus scan before the agent responds
- Or by being loaded as an always-active skill via the plugin manifest

The skill should run with minimal latency — ledger operations are simple JSON reads/writes and graph traversals on small datasets (typically < 100 points).

### Idempotency

Round processing must be idempotent. If the same round is processed twice (e.g., due to hook re-triggering), the second processing should detect that the round has already been reflected in the ledger and produce no changes. Check `meta.current_round` — if it already equals or exceeds the round being processed, skip.

### Error Handling

- **Corrupted ledger file**: If the ledger JSON is unparseable, back it up to `.consensus/ledger.json.bak` and initialize a fresh ledger. Report: "Consensus ledger was corrupted; starting fresh. Backup saved."
- **Missing dependency target**: If a point references a dependency that doesn't exist in the ledger, flag it and do not create the relation. Note in the point's reservations: "Referenced dependency C<x> not found in ledger."
- **Duplicate IDs**: If a collision occurs, increment the counter until a unique ID is found. Log the collision for debugging.
