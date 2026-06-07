# Consensus Bridge (Workflow Integration)

This skill bridges the Consensus Protocol with workflow systems. It maps consensus operations to workflow gates. The primary target is Superpowers, but the pattern is general-purpose and can be adapted to any workflow framework.

## Prerequisites

This skill is ONLY active when both are available:
- Consensus Protocol Plugin
- A workflow system with defined gates (e.g., Superpowers Plugin)

If no workflow system is detected, this skill is a no-op — the consensus plugin works independently.

## Workflow Gate Mappings

When a workflow reaches the following gates, inject the corresponding consensus check:

---

### Gate 1: Brainstorming → Exit

**Trigger:** User is about to exit brainstorming mode (brainstorming phase is concluding)

**Consensus Action:** Consensus Confirmation Dialog

**What happens:**
1. Scan the brainstorming conversation for all identified consensus points
2. Display a summary: "在头脑风暴中，我识别到以下共识点：..."
3. Ask the user to confirm, correct, or add to the list
4. Update the ledger with user-confirmed points

**Injected prompt format:**
```
💡 在结束头脑风暴之前，让我确认以下理解是否准确：

[列出识别的共识点，每条一行，包含简要陈述]

这些理解是否正确？有需要修正或补充的吗？
```

---

### Gate 2: Writing-Plans → Before Writing

**Trigger:** User says "形成方案" / "写方案" / "write plan" / "create implementation plan"

**Consensus Action:** Adversarial Audit + Coverage Pre-Check

**What happens:**
1. Run consensus audit (all 5 steps) on all confirmed points
2. Check: are there enough confirmed points to write a plan? (coverage < 50% = warning)
3. Report: coverage percentage, items that need resolution before plan writing

**Injected prompt format:**
```
在写方案之前，检查当前共识状态...

[审计摘要 — condensed version of audit report]

⚠️ 有 N 项需要在生成方案前处理。
  是否:
  A) 先处理这些悬空项
  B) 将它们标记为 deferred，在方案附录中记录
  C) 忽略，直接开始写方案
```

---

### Gate 3: Writing-Plans → After Plan Complete

**Trigger:** Plan document has been written / writing-plans skill is concluding

**Consensus Action:** Plan-to-Consensus Traceability Check

**What happens:**
1. For each confirmed consensus point, check: does the plan address it? Map consensus IDs to plan sections.
2. For each plan decision, check: does it reference a consensus point? Identify decisions without backing.
3. Report: which consensus points are NOT covered by the plan, which plan decisions lack consensus backing

**Injected prompt format:**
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
  [If none:] 所有方案决策均有共识支撑 ✓

💡 建议: [actionable recommendation — add coverage for uncovered points, or confirm that the new decisions are intentional additions]
```

---

### Gate 4: Verification → Before Verification

**Trigger:** User is about to verify implementation against plan

**Consensus Action:** Final Implementation-Consensus Consistency Check

**What happens:**
1. Compare implementation against consensus points
2. Flag any implementation decisions that contradict consensus
3. Flag any consensus points not reflected in the implementation

**Injected prompt format:**
```
🔍 最终一致性核对:

实现与共识的一致性:
  ✅ C1 (独立插件): 实现为独立插件 ✓
  ✅ C3 (结构化确认): 包含5字段确认格式 ✓
  ⚠️ C8 (级联失效): 实现了直接依赖检测，但传递性级联未完全实现

建议: [具体建议 — which gaps to address, what priority]
```

---

## Manual Invocation

Users can invoke the bridge explicitly with sub-commands:

- `/consensus-bridge brainstorm` — Run brainstorming exit consensus confirmation
- `/consensus-bridge pre-plan` — Run pre-plan audit + coverage check
- `/consensus-bridge post-plan` — Run plan-to-consensus traceability
- `/consensus-bridge verify` — Run implementation-consensus consistency check

## Bridge Configuration

The bridge follows these design principles:

1. **Non-blocking** — The bridge advises, never blocks. The user always has the final say on whether to proceed despite consensus gaps.
2. **Graceful degradation** — If the consensus ledger is empty, the bridge reports "no consensus data yet" and continues. If the workflow system is not installed, the bridge no-ops silently.
3. **Presence detection** — The bridge detects whether a workflow system is available. If not, manual invocation still works for users who want to run consensus checks at specific points.
4. **Stateless** — The bridge does not maintain its own state. All state is in the consensus ledger. The bridge only reads and prompts.

## Future Extension Points

This gate-mapping pattern is not limited to any specific workflow system. The same approach can be used with:

- **CI/CD pipelines** — Consensus gate before deployment: "are all deployment-related consensus points confirmed?"
- **Code review workflows** — Consensus gate before merge: "does the implementation match the reviewed consensus?"
- **Release management** — Consensus gate before release: "are all release criteria consensus points covered?"
- **Any agent orchestration system** — Any system with defined workflow stages can have consensus injected at decision gates

### Adding a New Bridge Target

1. Identify the workflow's decision gates (points where proceeding has consequences)
2. Map each gate to the appropriate consensus operation: `check` (status display), `audit` (adversarial validation), or `trace` (coverage mapping)
3. Create a gate handler that injects the consensus prompt at the right moment
4. Follow the bridge pattern: advise, don't block; surface, don't enforce; make the consensus state visible, but let the human decide
