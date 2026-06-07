---
name: consensus-bridge
description: Bridge between Consensus Protocol and Superpowers workflow — injects consensus checks at key workflow gates
---

# Consensus Bridge (Superpowers Integration)

This skill bridges the Consensus Protocol Plugin with the Superpowers workflow system. It maps consensus operations to Superpowers workflow gates.

## Prerequisites

This skill is ONLY active when BOTH plugins are installed:
- Consensus Protocol Plugin
- Superpowers Plugin

If Superpowers is not installed, this skill is a no-op — the consensus plugin works independently.

## Workflow Gate Mappings

When Superpowers workflows reach the following gates, inject the corresponding consensus check:

### Gate 1: Brainstorming → Exit

**Trigger:** User is about to exit brainstorming mode (brainstorming skill is concluding)

**Consensus Action:** Consensus Confirmation Dialog

**What happens:**
1. Scan the brainstorming conversation for all identified consensus points
2. Display a summary: "在头脑风暴中，我识别到以下共识点：..."
3. Ask the user to confirm, correct, or add to the list
4. Update the ledger with user-confirmed points

**Prompt to inject:**
```
💡 在结束头脑风暴之前，让我确认以下理解是否准确：

[列出识别的共识点]

这些理解是否正确？有需要修正或补充的吗？
```

### Gate 2: Writing-Plans → Before Writing

**Trigger:** User says "形成方案" / "写方案" / "write plan" / "create implementation plan"

**Consensus Action:** Adversarial Audit + Coverage Pre-Check

**What happens:**
1. Run consensus audit (all 5 steps) on all confirmed points
2. Check: are there enough confirmed points to write a plan?
3. Report: coverage percentage, items that need resolution before plan writing

**Prompt to inject:**
```
在写方案之前，检查当前共识状态...

[审计摘要]

⚠️ 有 N 项需要在生成方案前处理。
  是否:
  A) 先处理这些悬空项
  B) 将它们标记为 deferred，在方案附录中记录
  C) 忽略，直接开始写方案
```

### Gate 3: Writing-Plans → After Plan Complete

**Trigger:** Plan document has been written

**Consensus Action:** Plan-to-Consensus Traceability Check

**What happens:**
1. For each confirmed consensus point, check: does the plan address it?
2. For each plan decision, check: does it reference a consensus point?
3. Report: which consensus points are NOT covered by the plan, which plan decisions lack consensus backing

**Prompt to inject:**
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

### Gate 4: Verification → Before Verification

**Trigger:** User is about to verify implementation against plan

**Consensus Action:** Final Consistency Check

**What happens:**
1. Compare implementation against consensus points
2. Flag any implementation decisions that contradict consensus
3. Flag any consensus points not reflected in the implementation

**Prompt to inject:**
```
🔍 最终一致性核对:

实现与共识的一致性:
  ✅ C1 (独立插件): 实现为独立插件 ✓
  ✅ C3 (结构化确认): 包含5字段确认格式 ✓
  ⚠️ C8 (级联失效): 实现了直接依赖检测，但传递性级联未完全实现

建议: [具体建议]
```

## Manual Invocation

Users can also invoke the bridge explicitly:

- `/consensus-bridge brainstorm` — Run brainstorming exit consensus check
- `/consensus-bridge pre-plan` — Run pre-plan audit + coverage check
- `/consensus-bridge post-plan <plan-file>` — Run plan-to-consensus traceability
- `/consensus-bridge verify` — Run implementation-consistency check

## Bridge Configuration

The bridge is designed to be non-invasive:
- If Superpowers is not installed, bridge calls silently no-op
- If consensus ledger is empty, bridge reports "no consensus data yet" and proceeds
- Bridge never blocks workflow progression — it advises, the user decides

## Future Extension Points

This bridge pattern is not limited to Superpowers. The same gate-mapping approach can be used with:
- Other workflow orchestration frameworks
- CI/CD pipelines (consensus gate before deployment)
- Code review workflows (consensus gate before merge)
- Any agent orchestration system with defined workflow stages

To add a new bridge target:
1. Identify the workflow's decision gates
2. Map each gate to the appropriate consensus operation (check/audit/trace)
3. Create a bridge skill that injects the consensus prompt at the gate
4. Follow the same pattern: advise, don't block; surface, don't enforce
