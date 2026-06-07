# Consensus Bridge — Workflow Gate Integration

## Overview

This skill bridges the Consensus Protocol with workflow systems. It injects consensus checks at key workflow transition points (gates) to ensure that consensus is maintained across the full lifecycle of a project — from brainstorming through planning to verification.

The bridge is designed to be workflow-system-agnostic. It detects the presence of a workflow system (Superpowers, custom workflows, or any agent skill system with defined stages) and injects consensus checks at the appropriate gates. If no workflow system is detected, the bridge is a no-op.

---

## Prerequisites

### Workflow System Detection

The bridge activates only when a workflow system is detected in the current conversation context. Detection is based on:

1. **Superpowers**: The presence of `brainstorming`, `writing-plans`, `executing-plans`, `verification-before-completion`, or `finishing-a-development-branch` skills in the available skill list.
2. **Custom workflows**: Any skill or instruction set that defines sequential stages (brainstorm → plan → execute → verify) with explicit gate transitions.
3. **Manual activation**: The user explicitly invokes a bridge command (see "Manual Invocation" section).

**If no workflow system is detected**: The bridge remains inactive. This is intentional — the Consensus Protocol works independently; the bridge is an optional enhancement. No error or warning is produced.

### Required Consensus Components

The bridge requires that the consensus tracking skills are loaded and the consensus ledger exists. If the bridge is triggered but consensus tracking is not active:

```
检测到工作流系统，但共识协议跟踪未激活。

共识桥接需要共识跟踪 (consensus-track) 处于活动状态。
请确保共识协议插件已加载。
```

---

## Gate Architecture

The bridge defines four gates that map to standard workflow stages. Each gate has a trigger condition, an action, and an injected prompt.

### Gate 1: Brainstorming Exit → Consensus Confirmation Dialog

**Stage**: Brainstorming completion — the user has finished exploring ideas and is about to move to planning.

**Trigger**: The user signals they are done brainstorming. Detection patterns:
- "形成方案", "写方案", "create a plan", "let's plan", "write spec"
- "讨论得差不多了", "I think we've discussed enough", "let's move on"
- The `brainstorming` skill signals completion
- The user invokes a planning skill (`/writing-plans`, `writing-plans`)

**Action**: Before allowing the transition to planning, present a consensus confirmation dialog.

**Injected Prompt**:

```
在进入方案阶段之前，以下是本次头脑风暴中识别到的所有共识点：

<insert consensus summary from consensus-check, focused on proposed + discussing points>

请确认：
  A. 以上共识点准确反映了我们讨论的结果
  B. 是否有遗漏的共识点需要添加？
  C. 是否有需要修正或删除的共识点？

你可以：
  • 说"确认"来接受以上所有共识点
  • 说"修改 C<n>：<新内容>"来修正特定共识点
  • 说"添加共识点：<主张>"来补充遗漏
  • 说"这不是共识"来移除某个点
  • "继续讨论"回到头脑风暴补充讨论
```

**After user confirmation**: Mark all confirmed points as `confirmed` in the ledger (create structured confirmations as needed) and proceed to planning.

**If the user says "skip" or "先跳过"**: Proceed to planning without confirming. Note: "用户选择跳过共识确认，在方案中可能存在未解决的共识点。"

---

### Gate 2: Pre-Plan → Adversarial Audit + Coverage Pre-Check

**Stage**: Before writing the plan — the user is about to create a detailed implementation plan.

**Trigger**: The plan-writing process is about to begin. Detection patterns:
- The `writing-plans` skill activates
- "开始写方案", "draft the plan", "create the implementation plan"
- Immediately after Gate 1 confirmation (if brainstorming was used)

**Action**: Run an adversarial audit on all confirmed points AND check that upcoming plan scope is covered by consensus.

**Injected Prompt**:

```
在编写方案之前，执行共识审计和覆盖率预检：

━━━━━━━━ 共识审计结果 ━━━━━━━━
<insert audit summary — Tier 1/2/3/4 breakdown>

━━━━━━━━ 覆盖率预检 ━━━━━━━━

基于即将编写的方案，以下主题可能需要共识支撑：
  <list of topics the plan is expected to cover>

已有共识覆盖: <covered-count>/<total-topics> (<percentage>%)

⚠️ 以下主题缺少共识支撑:
  <list of uncovered topics>

建议行动:
  A. 先解决所有 Tier 3/4 审计问题，再开始写方案
  B. 将缺少共识的主题标记为 deferred（写入方案附录作为"未决假设"）
  C. 先写方案，同时标注哪些决策基于共识、哪些是假设（风险自负）

你的选择？(A / B / C)
```

**Option A (Recommended for critical projects)**: Return to discussion to resolve audit issues and fill coverage gaps before writing the plan.

**Option B (Pragmatic)**: Mark uncovered topics as deferred, note them in the plan appendix as "Unresolved assumptions." The plan proceeds but includes a consensus debt section.

**Option C (Risk-tolerant)**: Proceed with the plan immediately. Each decision in the plan should be annotated:
- `[共识 C<n>]` for decisions backed by consensus
- `[假设]` for decisions not backed by consensus (these become consensus debt)

---

### Gate 3: Post-Plan → Plan-to-Consensus Traceability Check

**Stage**: After the plan is written — verify that every significant decision in the plan is traceable to a consensus point.

**Trigger**: The plan document has been produced. Detection patterns:
- The `writing-plans` skill completes
- "方案写好了", "the plan is done", "here's the plan"
- A plan document file is created (e.g., `plan.md`, `implementation-plan.md`)

**Action**: Parse the plan document, extract all decisions, and cross-reference with the consensus ledger.

**Injected Prompt**:

```
━━━━━━ 方案 → 共识追溯检查 ━━━━━━

从方案中识别到 <N> 个关键决策：

✅ 有共识支撑 (K 项):
  <decision> → [C<n>] <statement-summary>
  <decision> → [C<m>] <statement-summary>
  ...

⚠️ 缺少共识支撑 (M 项) — 这些决策在共识账本中没有对应记录:
  <decision> — 来源: <plan-location>
  <decision> — 来源: <plan-location>
  ...

❌ 与共识矛盾 (J 项) — 这些决策与已确认的共识不一致:
  <decision> → 与 [C<x>] 矛盾: <explanation>
  ...

建议:
  对于"缺少共识支撑"的决策 → 追溯讨论，补录共识点，或标记为假设
  对于"与共识矛盾"的决策 → 修正方案或发起共识重审

你可以：
  • "补录共识点 <decision> → <主张>" 来为缺少共识的决策创建共识点
  • "重审 C<n>" 来重新讨论矛盾的共识点
  • "接受假设" 来接受缺少共识的决策为未决假设
  • "修正方案" 来修改方案以对齐共识
```

---

### Gate 4: Before Verification → Final Consistency Check

**Stage**: Before verifying the implementation against the plan — ensure that consensus hasn't drifted during execution.

**Trigger**: Verification is about to begin. Detection patterns:
- The `verification-before-completion` or `verify` skill activates
- "验证", "verify", "check implementation", "let's verify"
- "完成", "done", "finished implementation"

**Action**: Perform a final consistency check — compare the current consensus ledger state with what was known at plan time.

**Injected Prompt**:

```
━━━━━━ 最终一致性检查 ━━━━━━

共识账本状态 (当前 vs 方案时):

方案时的共识点: <plan-time-count> 个确认点
当前共识点: <current-count> 个确认点

自方案以来的变更:
  <list of points added, modified, or superseded since plan time>

⚠️ 需要关注:
  <list of issues — new conflicts, newly unstable points, cascades triggered during execution>

如果共识在执行期间发生了漂移，验证结果可能不再反映原始意图。

建议:
  1. 检查上述变更是否需要回溯到方案中
  2. 确认验证标准与当前共识一致（而非仅与方案一致）
  3. 如果漂移显著，考虑先更新方案再进行验证

你可以：
  • "忽略漂移" → 以当前实现为准继续验证
  • "更新方案" → 将共识变更反映到方案中
  • "重新对齐" → 讨论漂移并重新建立共识
```

---

## Manual Invocation Commands

The bridge can also be triggered manually at any time, even without a workflow system:

| Command | Equivalent To | Description |
|---|---|---|
| "桥接检查" | Manual Gate 1 trigger | Show all discussion points and ask for confirmation |
| "方案前审计" | Manual Gate 2 trigger | Run adversarial audit + coverage pre-check |
| "追溯检查" | Manual Gate 3 trigger | Cross-reference a specified document with consensus ledger |
| "最终一致性" | Manual Gate 4 trigger | Final consistency check between current consensus and a reference point |
| "桥接状态" | Bridge status | Show which gates have been passed and their results |

These commands work regardless of whether a workflow system is detected. They are entry points to the bridge's capabilities on demand.

---

## Bridge Configuration Notes

### Non-Invasive Design

The bridge follows an **advise-don't-block** principle:
- It presents consensus information and recommendations at gates
- It does NOT prevent the user from proceeding
- The user always has the option to skip, defer, or override
- The bridge records when a check was skipped so the decision is auditable

### Gate Skipping

If the user chooses to skip a gate check:
1. Record in the ledger metadata: `"gate_<N>_skipped": true, "gate_<N>_skipped_at": "<timestamp>"`
2. Do not nag — the user made a conscious choice to skip
3. At the next gate, mention: "Gate <N-1> was skipped. Some consensus checks were not performed."
4. Do not retroactively re-trigger skipped gates

### Conversation Scope

Bridge gate states are per-conversation, not persistent across sessions. Each new conversation starts with all gates open. A ledger from a previous session may contain historical gate records, but these are informational only.

### Interaction with Other Plugins

The bridge does not modify or interfere with other plugins' behavior. It only injects prompts and recommendations. Other plugins are free to operate normally — the bridge is an advisor, not a controller.

---

## Future Extension Points

The bridge architecture is designed to be extended for additional workflow systems and gate types:

### Additional Gates

New gates can be added for workflow systems with different stage definitions:
- **Gate 5: Pre-Commit** — Before committing code, verify that changes align with consensus
- **Gate 6: Pre-Release** — Before release, verify all consensus points are either fulfilled or explicitly waived
- **Gate 7: Retrospective** — Post-project, compare final consensus state with initial state to learn what changed

### Additional Workflow Systems

To integrate with a new workflow system, define:
1. Detection rules: how to identify the workflow system is active
2. Gate mappings: how the workflow system's stages map to the 4 standard gates
3. Trigger patterns: what user messages or system events signal gate transitions

### Custom Gate Actions

The gate actions (injected prompts) can be customized via the plugin configuration or by extending this skill with workflow-specific variants.

### Integration Depth

Future versions may support deeper integration:
- Direct API calls to workflow skills (rather than prompt injection)
- Automatic gate progression (the bridge advances workflow stages after consensus checks pass)
- Bidirectional data flow (workflow systems can write to the consensus ledger directly)
