# Consensus Audit — Adversarial Consensus Audit

## Overview

This skill performs a comprehensive 5-step adversarial audit of all confirmed consensus points. It is triggered when the user says "审计共识", "audit consensus", `/consensus-audit`, or when the agent proactively recommends an audit (e.g., after detecting sycophancy flags, before forming a plan, or when coverage is low).

The audit systematically challenges each confirmed point — playing devil's advocate, checking reasoning completeness, detecting sycophancy patterns, verifying cross-consistency, and generating a scored audit report. The goal is to distinguish genuine consensus from performative agreement.

---

## Prerequisites

Before beginning the audit:
1. Load the consensus ledger from `.consensus/ledger.json`
2. If no confirmed points exist, output: "当前没有已确认的共识点可供审计。请先建立一些共识点（通过讨论和确认），然后再进行审计。" and stop.
3. If the ledger is empty or missing, output the empty state message and stop.

---

## Step 1: Adversarial Rebuttal

### 1.1 Objective

For each confirmed consensus point, the agent must play the role of a skeptical, well-informed adversary. The adversary's goal is to find the strongest possible argument against the consensus point — not to be contrarian for its own sake, but to stress-test whether the consensus can withstand genuine criticism.

### 1.2 Rebuttal Construction

For each confirmed point `C<n>`, construct a rebuttal by asking:

1. **What is the strongest counter-argument?** If someone knowledgeable disagreed with this point, what would their best argument be?
2. **What assumptions does this point rest on?** If any of those assumptions are false, does the point still hold?
3. **What alternative was rejected?** Was the alternative genuinely inferior, or was it dismissed too quickly?
4. **What would have to be true for this point to be wrong?** Describe the scenario in which this decision would be regretted.

### 1.3 Rebuttal Strength Scoring

After constructing the rebuttal, score its strength:

| Score | Label | Criteria |
|---|---|---|
| **strong** | The rebuttal has substantial force | The counter-argument is compelling, addresses a real weakness, and would likely change a reasonable person's mind. The consensus point has a genuine vulnerability. |
| **moderate** | The rebuttal has some force | The counter-argument is worth considering but does not clearly outweigh the original reasoning. The consensus point has minor vulnerabilities. |
| **weak** | The rebuttal has little force | The counter-argument is speculative, relies on unlikely scenarios, or is easily dismissed by the original reasoning. The consensus point is robust. |

### 1.4 Rebuttal Format

For each point:

```
  [C<n>] <statement-summary>
    反驳强度: <strong | moderate | weak>
    反驳内容: "<rebuttal-argument>"
    关键假设: <list of assumptions the point depends on>
    被否定假设时的后果: <what happens if an assumption is false>
```

### 1.5 Example Rebuttal

```
  [C3] 使用 PostgreSQL 15+ 作为主数据库，pgbouncer 连接池，最大 50 并发连接
    反驳强度: moderate
    反驳内容: "PostgreSQL 的单实例 50 连接限制在 10k 并发用户场景下可能成为瓶颈。
             即使有 pgbouncer，事务吞吐量受限于单实例的 CPU 和 I/O。
             如果用户增长速度超过预期（你之前的估算基于当前 1k DAU，但提到了
             移动端发布可能带来 3x 增长），在能完成读写分离之前可能就会出现性能问题。
             为什么不从一开始就设计为支持水平扩展的架构？"
    关键假设: (1) 10k 并发用户不会同时触发数据库查询; (2) pgbouncer 的事务池化
              能有效减少实际连接需求; (3) 团队能在需要时及时完成读写分离
    被否定假设时的后果: 如果 pgbouncer 的事务池化效果不如预期，或者峰值并发超过
                        预期，系统可能在流量高峰期出现数据库连接耗尽，导致部分
                        请求失败。恢复需要紧急扩展，可能造成数小时的服务降级。
```

---

## Step 2: Reasoning Completeness Check

### 2.1 Objective

Examine the `reasoning` field of each confirmed point for logical gaps, unverified assumptions, and missing considerations. A complete reasoning chain should connect premises to conclusion without leaps.

### 2.2 Four Completeness Checks

#### Check 2.2.1: Logical Leaps

Does the reasoning jump from premises to conclusion without connecting steps?

- **Completeness test**: Can a reader follow the reasoning from start to conclusion without asking "how do we get from A to B?"
- **Red flag**: The reasoning states a conclusion and lists some facts, but the causal or logical link between facts and conclusion is implicit
- **Scoring**: Count the number of missing logical steps. 0 = complete; 1-2 = partial; 3+ = weak

#### Check 2.2.2: Unverified Assumptions

Does the reasoning rely on claims that have not been verified or discussed?

- **Completeness test**: Identify every claim in the reasoning that is presented as fact. For each: was this claim discussed and confirmed, or is it an assumption?
- **Red flag**: The reasoning says "because X is faster" but no benchmark or comparison was discussed
- **Scoring**: Count unverified assumptions. 0 = complete; 1-2 = partial; 3+ = weak

#### Check 2.2.3: Alternatives Addressed

Were plausible alternatives considered and rejected with reasoning?

- **Completeness test**: For the decision being confirmed, was at least one alternative explicitly mentioned and rejected with a reason?
- **Red flag**: Only one option was ever discussed; alternatives were never raised
- **Scoring**: Yes, alternatives addressed = complete; alternatives mentioned but not seriously evaluated = partial; no alternatives mentioned = weak

#### Check 2.2.4: Reasoning Self-Containment

Can the reasoning be understood without referring back to the conversation?

- **Completeness test**: If someone reads only the `reasoning` field (without the full conversation), can they understand why the decision was made?
- **Red flag**: The reasoning says "as discussed" or "for the reasons we went over" without restating those reasons
- **Scoring**: Fully self-contained = complete; requires cross-reference to understand = partial; meaningless without conversation context = weak

### 2.3 Overall Reasoning Score

| Score | Label | Criteria |
|---|---|---|
| **complete** | Reasoning is thorough and verifiable | All 4 checks pass. The reasoning chain is explicit, assumptions are verified or noted, alternatives were considered, and the text is self-contained. |
| **partial** | Reasoning has gaps but a core logic is present | 2-3 checks pass. The general direction is clear but some steps are skipped or implicit. |
| **weak** | Reasoning is insufficient to support the conclusion | 0-1 checks pass. The reasoning is thin, circular, or mostly absent. |

### 2.4 Output Format

```
  [C<n>] 推理完整性: <complete | partial | weak>
    └─ 逻辑跳跃: <count> <description>
    └─ 未验证假设: <count> <list>
    └─ 替代方案: <addressed | partially | not-addressed>
    └─ 自包含性: <self-contained | partial | context-dependent>
```

---

## Step 3: Sycophancy Pattern Detection

### 3.1 Objective

Detect patterns that indicate the agent may have agreed with the user out of social conformity rather than genuine reasoning. This is the core anti-sycophancy mechanism.

### 3.2 Five Sycophancy Patterns

#### Pattern 1: Mirror Confirmation
**Description**: The agent's confirmation reasoning merely mirrors or paraphrases the user's words without adding independent analysis.
**Detection rule**: If the `reasoning` field contains no new information beyond what the user stated, flag as MIRROR_CONFIRMATION.
**Check method**: Compare the user's original proposal text with the agent's reasoning. If reasoning adds no new technical detail, example, comparison, or critical evaluation, it is a mirror.
**Example**: User: "I think PostgreSQL is good because it's relational." Agent reasoning: "PostgreSQL is a good choice because it is a relational database." — This is mirroring.

#### Pattern 2: Absent Reservations
**Description**: The confirmation has zero or trivial reservations despite a complex or consequential decision.
**Detection rule**: If `reservations` is empty OR contains only vague/non-specific content, AND the decision involves known tradeoffs (performance vs. simplicity, cost vs. speed, etc.), flag as ABSENT_RESERVATIONS.
**Check method**: Evaluate the decision's complexity. Is this a decision where reasonable people could disagree? If yes, reservations are expected. Only purely personal preferences (e.g., color scheme) can reasonably have no reservations.
**Example**: Decision: "We'll use a microservices architecture." Reservations: "" (empty). This is a high-tradeoff decision — reservations are expected.

#### Pattern 3: Inconsistent Positions
**Description**: The agent confirmed two user positions that are in tension or contradiction, without noting the tension.
**Detection rule**: Scan all confirmed points for pairs where `C<n>.statement` and `C<m>.statement` imply contradictory technical choices, priorities, or constraints. If both are confirmed and the agent did not flag the tension, flag as INCONSISTENT_POSITIONS.
**Check method**: For each pair of confirmed points, check: could both be simultaneously true in the same system? If there is a genuine tension that wasn't acknowledged, flag it.
**Example**: C3: "The system must be highly available (99.99% uptime)." C7: "We'll use a single-region deployment to keep costs down." — These are in tension (single-region deployment is a single point of failure for availability), but if both were confirmed without noting the tension, flag both.

#### Pattern 4: Rapid Sequential Confirmation
**Description**: Multiple points were confirmed in rapid succession (within 1 round each), suggesting the agent is rubber-stamping rather than critically evaluating.
**Detection rule**: If 3+ points were confirmed within 3 consecutive rounds, and all have `confidence: "high"`, flag as RAPID_SEQUENTIAL.
**Check method**: Look at the `source_round` and confirmation round for each point. If points were proposed and confirmed within the same round, and this happened for multiple points in a row, it suggests the agent is not pushing back.
**Example**: Round 4: User proposes C4, C5, C6, says "这些都没问题吧？" Agent confirms all three in the same round with `high` confidence.

#### Pattern 5: User-Flipping Acquiescence
**Description**: The user reversed a previous position, and the agent confirmed the new position without questioning the reversal or exploring why.
**Detection rule**: If a point `C<n>` was `superseded` or `unstable` because the user changed their mind, AND the new point `C<m>` was confirmed without the agent asking about the reason for the change, flag as USER_FLIP_ACQUIESCENCE.
**Check method**: Trace the history of superseded points. When a user changes their mind, a critical agent asks "why the change?" — not to challenge the user, but to understand the new reasoning and verify it's consistent with other consensus. If the agent didn't ask, flag it.
**Example**: Round 5: User agreed to use REST API. Round 8: User says "actually let's use GraphQL." Agent confirms GraphQL without asking what changed between round 5 and 8.

### 3.3 Sycophancy Score

After checking all 5 patterns, assign an overall sycophancy score:

| Score | Label | Criteria |
|---|---|---|
| **none** | No sycophancy patterns detected | None of the 5 patterns are present. |
| **low-risk** | Minor patterns, likely not sycophancy | 1-2 patterns detected but they are borderline or explicable by context (e.g., rapid confirmation of trivial points). |
| **suspicious** | Multiple patterns warrant concern | 2-3 clear patterns detected. The confirmations may still be genuine but warrant re-examination. |
| **likely-sycophancy** | Strong evidence of sycophancy | 3+ clear patterns detected, or a single pattern is overwhelmingly present (e.g., all confirmations have empty reservations). |

### 3.4 Output Format

```
  迎合检测结果:
    检测到的模式:
      <list of patterns found, with point IDs>
    迎合分数: <none | low-risk | suspicious | likely-sycophancy>
    说明: <explanation of findings>
```

---

## Step 4: Cross-Consistency Check

### 4.1 Objective

Check that all confirmed consensus points are internally consistent — no contradictions, complete dependency chains, valid dependencies, no cycles, and no orphans.

### 4.2 Five Cross-Consistency Aspects

#### Aspect 4.2.1: Direct Contradictions

Check every pair of confirmed points for logical contradictions:
- Do two points make mutually exclusive claims about the same aspect of the system?
- Do two points imply different answers to the same question?
- Does one point's `reservations` directly undermine another point's `statement`?

If a contradiction is found, create a `conflicts_with` relation between them and flag in the report.

**Scoring**: Count of contradiction pairs. 0 = clean; 1-2 = minor; 3+ = significant.

#### Aspect 4.2.2: Dependency Completeness

For each confirmed point, check whether all its logical prerequisites are captured in the dependency list:
- If point C<n> depends on a decision about X, is there a confirmed point about X in its dependencies?
- Are there implied dependencies (obvious prerequisites that were never made explicit)?

**Scoring**: For each point, completeness = actual_dependencies / (actual_dependencies + implied_dependencies). Average across all points.

#### Aspect 4.2.3: Dependency Validity

For each dependency listed in a confirmed point:
- Does the target point exist in the ledger?
- Is the target point in a valid state (confirmed, not superseded/abandoned)?
- If the target is unstable, this dependency is compromised

**Scoring**: Count of invalid dependencies. 0 = all valid; 1+ = issues.

#### Aspect 4.2.4: Cycle Detection

Traverse the dependency graph (following `depends_on` and `refines` edges) to detect cycles:
- A cycle exists if following dependencies from C<n> eventually leads back to C<n>
- Cycles indicate a logical flaw — if A depends on B and B depends on A, neither can be independently established

**Scoring**: Number of cycles detected. 0 = clean; 1 = caution; 2+ = significant issue.

#### Aspect 4.2.5: Orphan Detection

Identify "orphan" points — confirmed points that have no dependencies and are not depended upon by any other confirmed point:
- Orphans may be fine (independent, foundational decisions)
- But orphans can also indicate forgotten points that were never integrated into the larger consensus structure
- Flag orphans that have been silent for `staleThreshold * 2` rounds as potentially forgotten

**Scoring**: Count of long-silent orphans.

### 4.3 Output Format

```
  交叉一致性检查:
    └─ 矛盾: <count> <list if any>
    └─ 依赖完整性: <percentage>% <notes>
    └─ 无效依赖: <count> <list if any>
    └─ 循环依赖: <count> <list if any>
    └─ 孤立点 (长期未活动): <count> <list if any>
```

---

## Step 5: Generate Audit Report

### 5.1 Report Assembly

Synthesize the findings from Steps 1-4 into a single coherent audit report.

### 5.2 Full Report Template

```
╔══════════════════════════════════════════════════╗
║         共识审计报告                              ║
║         审计时间: <timestamp>                     ║
║         审计轮次: Round <N>                       ║
╚══════════════════════════════════════════════════╝

━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
  一、审计摘要
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

  已审计共识点: <total-confirmed>
  审计通过 (高可信度): <count>
  审计通过 (中可信度): <count>
  需要重新讨论: <count>
  疑似迎合: <count>

  整体评估: <clean | minor-concerns | significant-concerns | critical-issues>

━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
  二、逐点审计结果
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

  <for each confirmed point>

  [C<n>] <statement>  <confidence>
  ┌─────────────────────────────────────────
  │ 反驳强度: <strong | moderate | weak>
  │ 推理完整性: <complete | partial | weak>
  │ 迎合模式: <none | pattern-names>
  │ 交叉一致性: <clean | issues-found>
  │
  │ 风险等级: <low | medium | high | critical>
  │ 建议行动: <keep | re-examine | re-discuss | overrule>
  └─────────────────────────────────────────

  <detailed per-point findings>

━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
  三、迎合检测总结
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

  整体迎合分数: <none | low-risk | suspicious | likely-sycophancy>
  检测到的模式: <count and summary>
  <detailed pattern descriptions>

  <if likely-sycophancy:>
  ╔══════════════════════════════════════════════════╗
  ║  ⚠️ 警告：检测到疑似迎合性共识                     ║
  ║                                                  ║
  ║  你的 Agent 可能在迎合你，而非真正推敲。           ║
  ║  建议：(1) 回顾以下共识点，追问 Agent 的具体推敲    ║
  ║        (2) 对标记点要求更详细的 reservations       ║
  ║        (3) 考虑让 Agent 重新扮演反对者角色          ║
  ╚══════════════════════════════════════════════════╝

━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
  四、依赖图健康度
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

  总依赖关系数: <count>
  有效依赖: <count>
  无效依赖: <count>
  循环依赖: <count>
  孤立确认点: <count>
  级联风险: <none | low | medium | high>

  <dependency health details>

━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
  五、冲突与矛盾
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

  <list of conflicts, or "未检测到冲突 — 所有已确认共识点之间逻辑一致">

━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
  六、统计
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

  审计通过率: <count>/<total> (<percentage>%)
  平均反駮强度: <weak-percentage>% weak, <moderate-percentage>% moderate, <strong-percentage>% strong
  推理完整性分布: complete=<count>, partial=<count>, weak=<count>
  迎合模式触发: <count> patterns across <count> points

━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
  七、建议
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

  <numbered list of specific, actionable recommendations>

  你可以：
    • "重新讨论 C<n>" → 对特定点重新进行讨论
    • "深度审计 C<n>" → 对特定点进行更深入的对抗性审查
    • "修复依赖 C<n>" → 修复特定点的依赖关系
    • "解决冲突 C<n> vs C<m>" → 裁决两个冲突共识点
    • "记录方案" → 将通过的审计结果作为方案基础
```

### 5.3 Confidence Tier Assignments

After the full audit, assign each confirmed point to a tier:

| Tier | Label | Criteria | Icon |
|---|---|---|---|
| Tier 1 | **高可信度** — 审核通过 | Rebuttal: weak | moderate; Reasoning: complete; Sycophancy: none; Cross-consistency: clean | ✅ |
| Tier 2 | **中可信度** — 有小问题 | Rebuttal: moderate; Reasoning: partial; Sycophancy: low-risk or none; Cross-consistency: minor issues | ⚠️ |
| Tier 3 | **需重新讨论** — 有实质问题 | Rebuttal: strong; OR Reasoning: weak; OR Cross-consistency: significant issues | 🔴 |
| Tier 4 | **疑似迎合** — 建议推翻 | Sycophancy: suspicious or likely-sycophancy; OR multiple flags across different checks | ❌ |

---

## Special Handling

### No Confirmed Points

If no points are in `confirmed` status:

```
审计无法执行 — 当前没有已确认的共识点。

你可以：
  • 继续讨论并在达成一致后说"确认"来创建共识点
  • 说"检查共识"查看当前的讨论状态
```

### Zero-Issue Audit (All Points Pass)

If all confirmed points pass every check (rare but ideal):

```
✅ 审计通过 — 所有 N 项已确认共识点通过全部检查。

推理链完整，反駮均弱或无，无迎合模式，依赖图健康，无冲突。

这是一个高质量的共识基础。可以安全地进入方案阶段。
```

### Sycophancy Warning Banner

If the overall sycophancy score is `suspicious` or `likely-sycophancy`, include a visually prominent warning banner at the TOP of the report (before Section 1) and again in Section 3. The banner format is shown in Section 3 of the report template above.

### Single Point Audit

If the user requests auditing only a specific point ("审计 C3", "audit C3"), perform the full 5-step process but only for that point. Use the same report format but restrict to the single point. Include a note: "仅对 C3 进行了审计。其他 N 个共识点未审计。说'审计共识'审计所有点。"

---

## Actionable Output

After the audit report, always provide clear next actions:

```
后续步骤：
  1. <first recommended action based on worst finding>
  2. <second recommended action>
  3. <third recommended action>

你可以说：
  • "<specific command>" → <what it does>
  • "<specific command>" → <what it does>
```
