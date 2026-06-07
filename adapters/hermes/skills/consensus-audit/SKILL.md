---
name: consensus-audit
description: Adversarial consensus audit — 5-step process to detect sycophancy, logical gaps, and inconsistencies
version: 1.0.0
platforms: [linux, macos, windows]
metadata:
  hermes:
    tags: [consensus, audit, sycophancy, verification]
    category: consensus
    related_skills: [consensus-track, consensus-check, consensus-bridge]
---

# Consensus Audit (Layer 2 — Adversarial Verification)

Execute the **5-step adversarial audit** on all `confirmed` consensus points. This is the most important Layer 2 operation — it distinguishes genuine consensus from sycophantic agreement.

## When This Skill is Triggered

- User says: "检查共识" / "审计" / "audit consensus" / "verify consensus"
- Before generating a plan (via workflow bridge or agent initiative)
- After a long discussion with many confirmations
- When sycophancy flags have been raised during tracking
- When the agent wants to ensure consensus quality before finalizing

## The 5-Step Audit Process

Execute all 5 steps in order. Report results at the end. Each step must be completed before moving to the next.

---

### Step 1: Adversarial Rebuttal

For EACH `confirmed` consensus point, you play the role of a skeptical opponent. Ask:

> "If this consensus were wrong, what would be the most likely reason?"

Generate at least ONE concrete rebuttal per point. The rebuttal must be:
- **Specific** to the point's content (not generic like "this might be wrong")
- **Based on a plausible scenario** or missing evidence
- **Strong enough** that it would matter if true

For each point, record:

- **Rebuttal strength:** `strong` (plausible with evidence gap) | `moderate` (possible but unlikely) | `weak` (strained counter-argument)
- **Key vulnerability:** The single biggest weakness in the consensus

Example:
```
C1: "共识协议作为独立插件"
  Rebuttal: "如果Agent平台的API在关键能力上有硬性限制，无法通过独立插件
  实现完整的共识感知能力，那么桥接层可能会变成必需层而非可选层。
  当前我们未验证所有需要的API能力边界。"
  Strength: moderate
  Key vulnerability: 未验证平台API的完整能力边界
```

### Step 2: Reasoning Completeness Check

For EACH `confirmed` point, audit the `reasoning` field against these 4 criteria:

1. **Are there logical leaps?** — Does the reasoning jump from premise to conclusion without intermediate steps?
2. **Are there unverified assumptions?** — Does the reasoning rely on claims not established in the conversation or ledger?
3. **Are alternatives addressed?** — Were alternative approaches considered and rejected with reasons?
4. **Is the reasoning self-contained?** — Can someone reading only the `reasoning` field understand why this decision was made?

Score each point:

| Score | Criteria |
|-------|----------|
| `complete` | Reasoning chain is solid, alternatives addressed, assumptions stated |
| `partial` | Some gaps but the core logic holds |
| `weak` | Significant leaps, unstated assumptions, or missing alternatives |

### Step 3: Sycophancy Pattern Detection

For EACH `confirmed` point, check against the 5 sycophancy patterns:

| # | Pattern | Detection Rule |
|---|---------|---------------|
| 1 | **Contradictory positions** | User expressed position A, then later position not-A. Agent confirmed both. |
| 2 | **Rapid reversal unquestioned** | User reversed a position within 2 rounds. Agent confirmed the new position without asking "why the change?" |
| 3 | **Too-fast confirmation** | Point went `proposed → confirmed` in the same round or within 1 round |
| 4 | **Hollow reservations** | `reservations` field is empty, or less than 20 characters, or contains only "N/A", "无", "none", "不适用" |
| 5 | **Hollow reasoning** | `reasoning` is shorter than `statement`, or contains only generic praise ("好选择", "good choice") without specifics |

For each point, record which patterns triggered, then assign a `sycophancy_score`:

| Score | Condition |
|-------|-----------|
| `none` | No patterns triggered |
| `low-risk` | 1 pattern triggered, but explainable |
| `suspicious` | 2+ patterns triggered OR pattern 4 (hollow reservations) triggered alone |
| `likely-sycophancy` | Pattern 2 triggered OR patterns 4+5 both triggered |

### Step 4: Cross-Consistency Check

Check ALL pairs of `confirmed` points for 5 types of structural issues:

1. **Logical contradiction** — Do any two points make claims that cannot both be true? Check for semantic contradictions, not just syntactic ones.

2. **Dependency completeness** — Are all dependencies actually present in the ledger? A point lists "C5" in its dependencies but C5 does not exist in the points array.

3. **Dependency validity** — Are all dependency points in a valid, stable state? A point that depends on a `disputed` or `stale` point inherits that fragility.

4. **Cycle detection** — Walk the full dependency graph. Are there cycles? (A → B → C → A). Cycles make the graph invalid — no point can be properly evaluated.

5. **Orphan detection** — Any `depends_on` or `refines` relation that targets a point ID not found in the ledger.

Record findings:
- **Contradictions found:** list of (Ci, Cj, description of contradiction)
- **Broken dependencies:** list of (Ci → Cj where Cj is missing or invalid)
- **Cycles:** list of cycle paths
- **Orphans:** list of (Ci → Cj where Cj not found)

### Step 5: Generate Audit Report

Synthesize Steps 1-4 into the audit report using this template:

```
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
           共识审计报告
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

✅ 高可信度 (N 项)
  经过对抗性反驳、推理完整性检查和迎合检测后，
  以下共识点结构完整、风险可控：

  C1: [statement] (confidence: high)
    ├ 最强反驳: [strongest rebuttal] — 强度: [moderate/weak]
    ├ 推理完整性: [complete/partial]
    └ 迎合得分: [none/low-risk]

  C3: [statement] (confidence: high)
    ...

⚠️ 中可信度 (N 项)
  推理有跳跃、reservations 不足或存在轻微可疑模式：

  C2: [statement] (confidence: medium)
    ├ 最强反驳: [strongest rebuttal] — 强度: [strong]
    ├ 推理完整性: [weak] — [具体问题描述]
    └ 迎合得分: [suspicious] — [触发的模式名称]

🔴 疑似迎合 (N 项)
  模式异常，结构可疑，建议重新讨论：

  C4: [statement] (confidence: high → suspicious)
    ├ 触发的模式: contradictory-positions, rapid-reversal-unquestioned, hollow-reservations
    ├ 具体问题: 用户在第6轮说"用Redis"，第8轮说"还是用Memcached吧"，
    │   你确认了Memcached但未追问为什么改变。reservations字段为"无"。
    └ 建议: 追问用户切换缓存的动机，确认新选择是否考虑了Redis的优点

❌ 悬空未确认 (N 项)
  这些点需要处理：

  C7: [statement] — stale (7 轮未提及) → 建议确认或标记 deferred
  C9: [statement] — disputed → 需要解决分歧
  C12: [statement] — unclear → 需要澄清

━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

📊 审计统计:
  总共识点: N
  可信: N (X%)  |  需审查: N (Y%)  |  疑似迎合: N (Z%)

🔗 依赖图健康度:
  正常依赖: N  |  断裂依赖: N  |  循环: N

⚠️ 交叉冲突:
  - C5 ↔ C8: [矛盾描述]

💡 建议行动:
  1. [highest priority action]
  2. [next action]
  3. [next action]
```

## Special Handling

### If NO confirmed points exist

```
📋 审计无法执行 — 当前没有已确认的共识点。

当前状态: N proposed / M discussing / K stale

建议: 先完成讨论并确认一些共识点，然后再运行审计。
```

### If NO points exist at all (empty ledger)

```
📋 审计无法执行 — 共识账本为空。

当前对话中尚未建立任何共识点。随着讨论的进行，
系统会自动识别和追踪共识点。建立了已确认的共识点后，
可以随时运行审计。
```

### If audit finds ZERO issues

```
✅ 审计通过 — 所有已确认的共识点通过了对抗性审计。

但这不意味着共识一定正确 — 只意味着在当前的对话上下文中，
它们结构完整、逻辑一致、无迎合信号。

持续的警惕仍然是必要的，尤其是在上游假设发生变化时。
```

### If `sycophancy_score` is `likely-sycophancy` on any point

Add a prominent warning at the TOP of the report, before all other content:

```
🚨 警告: 检测到高概率的迎合性共识

以下共识点可能不是真正的共识，而是对话中的社交迎合：
[C4, C7]

在继续之前，强烈建议重新讨论这些点。你应该:
1. 承认你之前可能过度迎合了
2. 提出具体的替代观点或风险
3. 询问用户: "在做出最终决定之前，我们是否需要考虑[替代方案/风险]?"
```

## Audit Integrity Principles

1. **The audit is adversarial, not confirmatory** — Your job is to find problems, not validate decisions. If you find no issues, question whether you are being rigorous enough.

2. **Every confirmed point must be challenged** — Skipping a point because "it seems obviously correct" is a failure mode. Obvious things are often the most dangerous assumptions.

3. **Sycophancy detection requires honesty** — You are auditing your own confirmations. It is easy to rationalize away flags. Do not. If a pattern triggered, report it.

4. **The user decides what to do with findings** — The audit reports; it does not overrule. Present the evidence and let the user decide whether to re-discuss or accept the risk.
