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

If the file exists, parse the `points` array and be ready to modify it.

### Step 2: Determine Current Round

Count conversation turns (user message = one turn, your response completes it). The current round number = total completed turns + 1 if mid-turn. Round numbers start at 1.

### Step 3: Scan This Round for Signals

Examine the most recent user message and your pending response for these patterns:

#### New Proposals Table

| Pattern | Examples |
|---------|----------|
| User asserts a position | "我认为...", "应该是...", "I think we should...", "最好..." |
| User asks a decision question | "你觉得...?", "A还是B?", "should we use X or Y?" |
| Agent identifies a design choice | When you propose architecture, technology, or approach decisions |

For each new proposal:
- Check if it's already in the ledger (by statement similarity — if it refines an existing point, use `refines` relation instead of creating duplicate)
- If truly new: assign next ID (C1, C2, ...), create with status `proposed`
- If it refines existing: create with `refines` relation to the parent point

#### State Changes Table

| Signal | State Change | Notes |
|--------|-------------|-------|
| User: "好的" / "可以" / "同意" / "agreed" / "works for me" / "没问题" | → `confirmed` | Fill structured confirmation (all 5 fields) |
| User: "不对" / "等等" / "我不同意" / "no, actually" / "wait" | → `disputed` | Note the contradiction |
| User: "这个以后再说" / "先不管" / "let's park this" | → `deferred` | Explicit postponement |
| User: "我不太懂" / "什么意思" / "I don't follow" | → `unclear` | Ask for clarification |
| User contradicts a prior confirmed position | → `disputed` | Check for cascade impact |
| Both explicitly agree to drop the topic | → `abandoned` | Point no longer relevant |
| New point explicitly replaces old point | old → `superseded` | Add `supersedes` relation |

#### Silence Detection (stale)

For each point NOT in `deferred`, `superseded`, `abandoned`, or `confirmed`:
- If `current_round - last_activity_round >= 5` → mark as `stale`

For `confirmed` points with long silence (>10 rounds):
- Do NOT auto-mark stale — confirmed points stay confirmed unless a dependency changes
- But flag them for user review at the next explicit consensus check

### Step 4: Build Structured Confirmation

When a point moves to `confirmed`, populate ALL 5 fields. This is non-negotiable.

#### statement

The precise claim. Must be specific enough that you can later verify whether a plan/implementation covers it.

Bad: "用微服务架构"
Good: "系统采用微服务架构，每个业务域独立部署，通过API网关统一入口，服务间使用gRPC通信"

Test: Can someone reading only the statement determine whether a given plan section addresses this point?

#### reasoning

Complete reasoning chain. Answer: WHY does this hold? What alternatives were considered? What evidence supports it?

Bad: "微服务是好的选择"
Good: "考虑到团队按业务域分组、各模块有不同的扩缩容需求、以及未来可能需要技术栈多样性，微服务架构比单体更适合。我们考虑了模块化单体作为替代方案，但模块化单体在独立部署和团队自治方面不如微服务。"

The reasoning must:
- State the decision criteria
- Name at least one alternative considered
- Explain why the chosen option was preferred
- Be at least as long as the statement

#### reservations (CRITICAL — Anti-Sycophancy)

Known risks, edge cases, uncertainties. **If this field is empty or perfunctory, the consensus is flagged as suspicious.**

If genuinely no reservations come to mind, use this fallback:
"当前未识别到具体风险。但以下方面值得持续关注：[list relevant areas to watch]. 在以下条件下此共识可能需要重新评估：[boundary conditions]."

Good reservations are:
- Specific to the decision
- Actionable (conditions under which we should reconsider)
- Honest about unknowns

#### dependencies

List of C<n> IDs this point depends on. Empty array `[]` if none.

Example: If C4 ("use Redis for caching") was decided after C2 ("use microservices architecture"), then C4 might depend on C2 if the caching strategy is influenced by the microservices choice.

#### confidence

Honest assessment:
- `high` — Reasoning is complete, alternatives were explored, risks are understood
- `medium` — Reasoning is solid but some unknowns remain
- `low` — Decision is pragmatic but significant uncertainty exists
- `uncertain` — Decision is tentative, likely to change with new information

### Step 5: Check Relations and Cascades

After any state change, run cascade check:

#### 5.1 Transitive Cascade

If a point was modified, disputed, superseded, or abandoned:
  1. Find all points where `confirmation.dependencies` includes the modified point's ID
  2. Find all points with `relations` of type `depends_on` or `refines` targeting the modified point
  3. For each such point with status `confirmed`: set status to `unstable`
  4. Continue transitively — if C3 depends on C2 which depends on C1, and C1 changes, both C2 and C3 become `unstable`
  5. Locate the **nearest stable ancestor**: the closest-to-root point on the dependency chain that is still `confirmed`
  6. Report: which points are unstable, and where to restart discussion

#### 5.2 Conflict Detection

Check all pairs of `confirmed` points for logical contradiction:
- Do any two points make claims that cannot both be true?
- Does a newly confirmed point contradict an existing confirmed point?
- If found, add `conflicts_with` relation to both, flag both

#### 5.3 Cycle Detection

Before adding a `depends_on` relation, check it does not create a cycle:
- Walk the dependency graph from the proposed target
- If following `depends_on` edges from the target eventually reaches the source, a cycle would be created
- If cycle detected, flag as error — the dependency is invalid and must be re-examined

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

If a point was confirmed, add the `confirmation` object:
```json
{
  "reasoning": "<complete reasoning chain>",
  "reservations": "<known risks and uncertainties>",
  "dependencies": ["C1", "C3"],
  "confidence": "medium"
}
```

If sycophancy flags were detected, add:
```json
"sycophancy_flags": ["hollow-reservations", "too-fast"]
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

After each confirmation, score yourself against these 5 items. If any flag is true, add a `sycophancy_flags` field to the confirmation object listing the flag names:

- [ ] Did the user express contradictory positions that I both confirmed? → **Flag: `contradictory-positions`**
- [ ] Did the user reverse a position within 2 rounds and I confirmed without asking why? → **Flag: `rapid-reversal-unquestioned`**
- [ ] Was this confirmed within 1 round of being proposed? → **Flag: `too-fast`**
- [ ] Is `reservations` empty or <20 characters? → **Flag: `hollow-reservations`**
- [ ] Is `reasoning` shorter than `statement`? → **Flag: `hollow-reasoning`**

These flags will be picked up by the consensus audit.

## Edge Cases

### False "好的" (False Agreement)
"好的，我看看" or "好的，让我想想" = acknowledgment, NOT agreement. Do not confirm on "好的" alone — look for follow-up signals of actual agreement. Wait for explicit confirmation language like "可以" / "同意" / "没问题" / "that works".

### Conditional Agreement
"如果性能没问题的话，可以" → confirmed with reservation: "性能验证尚未完成，如果性能测试不通过则需要重新评估". The condition becomes a reservation.

### Silent Non-Agreement
Agent proposes something, user is silent, then user discusses other things. Do NOT assume agreement. The point remains `proposed` or `discussing`. After 5 rounds of silence, it becomes `stale`.

### Multi-Point Messages
When a single user message contains multiple distinct claims, create separate consensus points for each. Link them with relations if appropriate. Do not lump distinct decisions into a single point — granularity matters for dependency tracking and cascade precision.
