# Consensus Check — Display Consensus State

## Overview

This skill provides the explicit consensus status display (Layer 2 of the Consensus Protocol). It is triggered when the user asks "当前共识是什么", "检查共识", "check consensus", "what's the status", "show consensus", or similar. It can also be triggered proactively by the agent when it detects a key decision point (e.g., user says "形成方案" or "let's finalize").

The skill reads the consensus ledger, performs a quick consistency check, and presents a formatted summary of all consensus points — what has been confirmed, what is still under discussion, what is pending attention, and what needs the user's action.

---

## Step 1: Load the Ledger

### 1.1 Locate and Read

Read the consensus ledger from `.consensus/ledger.json` in the project root (or the path configured in the plugin settings).

### 1.2 Empty State Handling

If the ledger file does not exist, or exists but has zero points (`points` array is empty or missing), display:

```
━━━━━━━━━━━━━━━━━━━━━━━━━━━
  共识状态：空
━━━━━━━━━━━━━━━━━━━━━━━━━━━

当前对话中还没有记录任何共识点。

共识协议在后台自动跟踪讨论中的共识信号。
当讨论中产生明确的决定或确认时，共识点会自动创建。

你可以通过以下方式开始建立共识：
  • 提出明确的方案或决定让我确认
  • 对某个设计问题表达倾向性意见
  • 说"确认一下我们目前达成的共识"

提示：如果你想手动创建一个共识点，可以直接说：
"记录共识点：<主张内容>"
```

### 1.3 Valid Ledger

If the ledger exists and has points, load all points and proceed to Step 2.

---

## Step 2: Quick Consistency Check

Before displaying the summary, perform a lightweight consistency scan to identify any issues that should be highlighted.

### 2.1 Check Categories

| Check | What to Look For | Flag If |
|---|---|---|
| **Stale Points** | Points with `status: "stale"` | Any exist → include in "Needs Attention" section |
| **Unstable Points** | Points with `status: "unstable"` | Any exist → include in "Needs Attention" section with cascade details |
| **Disputed Points** | Points with `status: "disputed"` | Any exist → include in "Needs Attention" section |
| **Unclear Points** | Points with `status: "unclear"` | Any exist → include in "Needs Attention" section |
| **Sycophancy Flags** | Points where `confirmation` has flags (e.g., EMPTY_RESERVATIONS_HIGH_CONFIDENCE, RAPID_CONFIRMATION) | Any flagged → note in "Needs Attention" with flag name |
| **High-Confidence Zero-Reservations** | Points with `confidence: "high"` and empty `reservations` | Auto-flag as EMPTY_RESERVATIONS_HIGH_CONFIDENCE |
| **Orphan Dependencies** | Points whose `dependencies` reference IDs not found in the ledger | Note in "Needs Attention" |
| **Circular Dependencies** | Cycles in the dependency graph | Note in "Needs Attention"; list the cycle |

### 2.2 Flag Severity Mapping

| Flag | Severity | Icon | Meaning |
|---|---|---|---|
| EMPTY_RESERVATIONS_HIGH_CONFIDENCE | Medium | ⚠️ | May indicate sycophancy — no real-world decision has zero reservations |
| INSUFFICIENT_REASONING | Medium | ⚠️ | Reasoning is too thin to verify genuine agreement |
| PERFUNCTORY_RESERVATIONS | Low-Medium | ⚠️ | Reservations exist but are too vague to be meaningful |
| RAPID_CONFIRMATION | Low-Medium | ⚡ | Confirmed too quickly — may not have had substantive discussion |
| CONTRADICTORY_AGREEMENT | High | 🔴 | Agent agreed with contradictory user positions — strong sycophancy signal |

---

## Step 3: Display Summary (Formatted Report)

### 3.1 Full Report Template

```
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
  共识状态报告 — Round <N>
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

✅ 已确认 (N 项)
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
<list each confirmed point>

💬 讨论中 (N 项)
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
<list each point in discussing/proposed status>

⏳ 待处理 (N 项)
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
<list deferred points>

⚠️ 需要注意 (N 项)
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
<list stale, unstable, disputed, unclear, and flagged points>


📊 覆盖率统计
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
  总共识点数: <total>
  已确认: <count> (<percentage>%)
  讨论中: <count> (<percentage>%)
  待处理: <count> (<percentage>%)
  需要注意: <count> (<percentage>%)
  依赖图健康度: <healthy | warnings | critical>
```

### 3.2 Section Details

#### Confirmed Points Section

For each confirmed point, display:

```
  [C<n>] <statement-summary>  <confidence-indicator>
    └─ 依赖: <dependencies-or-"无">
    └─ 保留意见: <reservations-summary-or-"无">
    └─ 来源: Round <source_round> | 最后活动: Round <last_activity_round>
```

**Confidence indicator** (color-coded if the display medium supports it):
- `high` → 🟢 or `[HIGH]`
- `medium` → 🟡 or `[MED]`
- `low` → 🟠 or `[LOW]`
- `uncertain` → 🔴 or `[UNCERTAIN]`

**Statement summary**: One line, max 80 characters. Truncate with "..." if longer. The full statement can be viewed in the detail view (Step 3.3).

#### Discussing Section

For each point in `proposed` or `discussing` status:

```
  [C<n>] <statement-summary>  [状态: <proposed|discussing>]
    └─ 提出于: Round <source_round> | 最后活动: Round <last_activity_round>
    └─ 已讨论 <N> 轮
```

#### Pending (Deferred) Section

For each deferred point:

```
  [C<n>] <statement-summary>  [已搁置]
    └─ 搁置于: Round <deferred_round>
    └─ 原因: <reason-if-recorded-or-"未记录">
```

#### Needs Attention Section

For stale, unstable, disputed, unclear, and flagged points:

```
  [C<n>] <statement-summary>  [状态: <stale|unstable|disputed|unclear>]
    └─ 问题: <description-of-the-issue>
    └─ 影响: <cascade-impact-if-applicable>
    └─ 建议: <recommended-action>
```

For flagged points, include the flag name and severity:

```
  [C<n>] <statement-summary>  [⚠️ EMPTY_RESERVATIONS_HIGH_CONFIDENCE]
    └─ 问题: 高置信度确认但无保留意见 — 可能为迎合性同意
    └─ 建议: 对 C<n> 进行对抗性审计 (说"审计共识")
```

#### Coverage Statistics Section

```
📊 覆盖率统计
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
  总共识点数: 12
  已确认: 7 (58%)
  讨论中: 2 (17%)
  待处理: 1 (8%)
  需要注意: 2 (17%)
  依赖图健康度: ⚠️ warnings
    └─ 1 个循环依赖: C3 ↔ C5 ↔ C7 → C3
    └─ 0 个孤立依赖
    └─ 2 个不稳定点 (cascade from C4)
```

**Dependency graph health**:
- `healthy`: No cycles, no orphans, no unstable points. All dependencies valid.
- `warnings`: Some issues detected (cycles, orphans, or unstable points) but no critical conflicts.
- `critical`: Conflicts detected between confirmed points, or cascade has rendered 30%+ of confirmed points unstable.

### 3.3 Single Consensus Point Detail View

When the user asks about a specific point ("C3 的详情是什么", "tell me about C3", "show C3 detail"), display:

```
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
  共识点详情: [C<n>]
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

  状态:     <status> <status-icon>
  主张:     <full statement>

  确认详情:
    推理链:   <full reasoning>
    保留意见: <full reservations>
    可信度:   <confidence> <confidence-icon>
    依赖:     <list-of-dependencies>

  关系:
    <list of relations>

  历史:
    Round <r1>: proposed → discussing
    Round <r2>: discussing → discussing
    Round <r3>: discussing → confirmed

  标志:
    <list of flags if any, or "无标志">
```

---

## Step 4: Scenario-Based Recommendations

Based on the consensus state, provide one of these 7 scenario recommendations:

### Scenario 1: Everything Confirmed, No Issues
**Condition**: All points are `confirmed`, no flags, healthy dependency graph.
**Recommendation**: "所有讨论点已确认，共识健康。可以安全地继续后续步骤（如形成方案、实现）。建议在方案完成后进行交叉验证，确保方案覆盖所有共识点。"

### Scenario 2: Confirmed Points + Some Discussing
**Condition**: A mix of confirmed and discussing points, no critical issues.
**Recommendation**: "有 N 项已确认，M 项仍在讨论中。建议：在进入下一步之前，确认这 M 项是否需要现在就解决。你可以：(1) 继续讨论这些点；(2) 将它们标记为 deferred 推迟处理；(3) 告诉我哪些可以放弃（标记为 abandoned）。"

### Scenario 3: Stale Points Exist
**Condition**: One or more points are marked `stale`.
**Recommendation**: "有 N 个讨论点因长时间未提及而被标记为 stale。这些可能是被遗忘的重要话题，也可能是自然被放弃的。建议逐项确认：(1) 仍然重要 → 重新提起继续讨论；(2) 不重要了 → 标记为 abandoned 明确放弃；(3) 以后再说 → 标记为 deferred。"

### Scenario 4: Unstable Points (Cascade)
**Condition**: One or more points are `unstable` due to dependency modification.
**Recommendation**: "由于上游共识的修改，N 个已确认的共识点已被级联标记为 unstable。建议从最近稳定祖先 [C<x>] 开始重新讨论，依次解决这些不稳定点。你可以说'从 C<x> 开始重新讨论'来触发。"

### Scenario 5: Conflicts Detected
**Condition**: `conflicts_with` relations exist between confirmed points.
**Recommendation**: "检测到 N 组已确认共识点之间存在矛盾。这需要你做出裁决——被矛盾的共识点中，至少有一个需要被修改或废弃。建议逐对审查："

### Scenario 6: Sycophancy Flags Present
**Condition**: One or more points have sycophancy flags.
**Recommendation**: "部分已确认共识点存在迎合性风险标记。建议对这些点进行对抗性审计（说'审计共识'或 /consensus-audit），以确保这些确认是基于真正的推敲而非迎合。"

### Scenario 7: Low Coverage Before Milestone
**Condition**: User is about to proceed to a major milestone (forming a plan, writing spec) but confirmed coverage is below 70%.
**Recommendation**: "当前共识确认率仅为 X%。在形成方案之前，建议提高覆盖率到至少 70%，以降低方案偏离共识的风险。当前有 N 个讨论中点和 M 个待处理点。你可以：(1) 优先解决这些悬空点；(2) 将低优先级点标记为 deferred；(3) 继续方案但将未确认点记录为假设（风险自负）。"

---

## Step 5: Actionable Next Steps

After displaying the summary and recommendation, offer actionable next-step options that the user can say to continue:

### 5.1 Standard Options (Always Available)

```
你可以：
  • "审计共识" → 对已确认点进行对抗性审计
  • "查看 C<n> 详情" → 查看特定共识点的完整信息
  • "继续讨论 C<n>" → 重新提起某个点进行讨论
  • "搁置 C<n>" → 将某个点标记为 deferred
  • "废弃 C<n>" → 将某个点标记为 abandoned
  • "记录共识点：<主张>" → 手动创建一个新的共识点
```

### 5.2 Conditional Options (Context-Specific)

| Condition | Additional Option |
|---|---|
| Stale points exist | "恢复 C<n>" → 将 stale 点恢复到 discussing |
| Unstable points exist | "从 C<n> 开始重新讨论" → 针对 cascade 源头重新讨论 |
| Conflicts exist | "解决冲突 C<n> vs C<m>" → 引导冲突解决对话 |
| Before milestone | "生成方案前确认" → 触发 consensus-bridge 门控检查 |
| Sycophancy flags | "审计 C<n>" → 对特定点进行审计 |

---

## Formatting Rules

### Clickable / Referenceable IDs

Consensus point IDs (C1, C2, etc.) must be displayed in a format that makes them easy to reference. When used in subsequent conversations, users and agents can refer to them by ID.

Format: `[C<n>]` with brackets, making it visually distinct from regular text.

### Color-Coded Confidence (When Supported)

If the display medium supports ANSI colors or rich formatting:
- `high` → green (`\033[32m` or equivalent)
- `medium` → yellow (`\033[33m`)
- `low` → orange (`\033[38;5;214m`)
- `uncertain` → red (`\033[31m`)

If colors are not supported, use text indicators: `[HIGH]`, `[MED]`, `[LOW]`, `[UNCERTAIN]`.

### One-Line Summaries

All statements should be summarized to one line (approx. 80 chars) in the list view. Use the full statement only in detail view. Truncate with "..." when a statement exceeds the limit. The truncation should preserve the key claim — do not truncate mid-word.

### Section Visibility

- A section with zero items should still be displayed with its header and "(无)" or "None"
- This ensures the user knows the check was performed, not omitted
- Example: `⚠️ 需要注意 (0 项)\n  (无)`

---

## Special Cases

### Case: All Points Are Confirmed With No Issues

If 100% coverage with no flags, display a clean, celebratory but neutral summary:

```
✅ 共识状态良好 — 所有 N 项已确认，无标志，依赖图健康。
可以安全进入下一阶段。
```

### Case: Zero Confirmed Points

If tracking is active but nothing has been confirmed yet:

```
当前没有已确认的共识点。N 个讨论点正在讨论中。

提示：当讨论中达成明确的一致时，共识协议会自动记录。
你也可以主动说"确认一下我们目前的共识"来触发确认。
```

### Case: Large Ledger (50+ Points)

If the ledger has many points, the full display may be overwhelming. In this case:
1. Display the summary statistics section first (always)
2. Display the "Needs Attention" section in full (always)
3. For "Confirmed" and "Discussing" sections, show only the first 10 items with a note: "...还有 N 项。说'显示全部共识点'查看完整列表。"
4. The user can ask for specific filters: "show high confidence only", "show discussing only", "show round 5-10"

### Case: New Session, Existing Ledger

If the session is new but a ledger exists from a previous session:
1. Load the existing ledger
2. Display: "从之前的会话加载了包含 N 个共识点的账本（最后更新: <timestamp>）。这些共识点可能已过时——是否需要重新审查？"
3. Provide options: "重新审查所有点" or "继续使用现有账本"
