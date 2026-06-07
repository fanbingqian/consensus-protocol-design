---
name: consensus-bridge
description: Bridge consensus checks into workflow gates — brainstorming exit, pre/post-plan, verification
version: 1.0.0
platforms: [linux, macos, windows]
metadata:
  hermes:
    tags: [consensus, bridge, workflow, integration]
    category: consensus
    related_skills: [consensus-track, consensus-check, consensus-audit]
---

# Consensus Bridge (Layer 3 — Workflow Integration)

This skill bridges the Consensus Protocol with Hermes's workflow capabilities. It maps consensus operations to key workflow decision points (gates).

## How It Works

The bridge is a mapping layer: at specific workflow moments, it triggers the appropriate consensus operation. It does not enforce any behavior — it advises, the user decides. The bridge never blocks workflow progression.

If consensus tracking is not active (no ledger present), bridge calls report "no consensus data yet" and proceed normally.

## Workflow Gate Mappings

### Gate 1: Brainstorming Exit

**Trigger:** User is concluding a brainstorming session or idea exploration phase.

**Consensus Action:** Consensus Confirmation Dialog

**What happens:**
1. Scan the brainstorming conversation for all identified consensus points
2. Display a summary: "在头脑风暴中，我识别到以下共识点：..."
3. Ask the user to confirm, correct, or add to the list
4. Update the ledger with user-confirmed points

**Prompt to present:**
```
💡 在结束头脑风暴之前，让我确认以下理解是否准确：

[列出识别的共识点]

这些理解是否正确？有需要修正或补充的吗？
```

### Gate 2: Pre-Plan (Before Writing Plan)

**Trigger:** User says "形成方案" / "写方案" / "write plan" / "create implementation plan" / "design the architecture"

**Consensus Action:** Adversarial Audit + Coverage Pre-Check

**What happens:**
1. Run consensus audit (all 5 steps) on all confirmed points
2. Check: are there enough confirmed points to write a plan?
3. Report: coverage percentage, items that need resolution before plan writing

**Prompt to present:**
```
在写方案之前，检查当前共识状态...

[审计摘要]

⚠️ 有 N 项需要在生成方案前处理。
  是否:
  A) 先处理这些悬空项
  B) 将它们标记为 deferred，在方案附录中记录
  C) 忽略，直接开始写方案
```

### Gate 3: Post-Plan Traceability

**Trigger:** A plan document has been written and the user is about to move to implementation.

**Consensus Action:** Plan-to-Consensus Traceability Check

**What happens:**
1. For each confirmed consensus point, check: does the plan address it?
2. For each plan decision, check: does it reference a consensus point?
3. Report: which consensus points are NOT covered by the plan, which plan decisions lack consensus backing

**Prompt to present:**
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

建议: [actionable recommendation]
```

### Gate 4: Verification Consistency

**Trigger:** User is about to verify an implementation against the plan or requirements.

**Consensus Action:** Final Consistency Check

**What happens:**
1. Compare implementation against consensus points
2. Flag any implementation decisions that contradict consensus
3. Flag any consensus points not reflected in the implementation

**Prompt to present:**
```
🔍 最终一致性核对:

实现与共识的一致性:
  ✅ C1 (独立插件): 实现为独立插件 ✓
  ✅ C3 (结构化确认): 包含5字段确认格式 ✓
  ⚠️ C8 (级联失效): 实现了直接依赖检测，但传递性级联未完全实现

建议: [具体建议]
```

## Manual Invocation

Users can invoke the bridge explicitly for specific gates:

| Command | Action |
|---------|--------|
| `consensus-bridge brainstorm` | Run brainstorming exit consensus check |
| `consensus-bridge pre-plan` | Run pre-plan audit and coverage check |
| `consensus-bridge post-plan` | Run plan-to-consensus traceability |
| `consensus-bridge verify` | Run implementation-consistency check |

## Extension Points

This bridge pattern can be extended to other workflow systems:

1. **Identify the workflow's decision gates** — Where does the workflow pause for human decision?
2. **Map each gate to a consensus operation** — Check (summary), audit (verification), or trace (coverage)
3. **Create a bridge invocation** — Inject the consensus prompt at the gate
4. **Follow the same principle: advise, don't block; surface, don't enforce**

Potential future integrations:
- CI/CD pipelines (consensus gate before deployment)
- Code review workflows (consensus gate before merge)
- Release management (consensus checklist before version bump)
- Any structured decision-making process with defined stages

## Bridge Design Principles

1. **Non-invasive** — The bridge adds information to workflow gates; it does not modify the workflow itself
2. **Advisory only** — The bridge never blocks progress; it presents findings and lets the user decide
3. **Degrades gracefully** — If consensus data is unavailable, the bridge reports that and proceeds
4. **Independent** — Each gate check is self-contained; bridge calls have no side effects
