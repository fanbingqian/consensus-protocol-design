# Consensus Check

Display the current state of all consensus points in the conversation. This is the explicit Layer 2 operation — the user asks for consensus status and you display it.

## When This Skill is Triggered

- User says: "当前共识是什么" / "检查共识" / "共识状态" / "check consensus" / "what's the consensus" / "show consensus"
- Agent proactively triggers before writing plans or finalizing decisions
- Bridge triggers at workflow gates (Layer 3, if Superpowers is installed)

## What To Do

### Step 1: Load the Ledger

Read `.consensus/ledger.json` from the project root.

If the file does not exist or has no points:
```
📋 共识状态: 空

当前对话中尚未建立任何共识点。

你可以：
- 继续讨论，共识追踪会自动识别讨论点
- 明确表达你的立场来创建共识点
```

### Step 2: Run Quick Consistency Check

Before displaying, do a fast scan for obvious issues:
- Any `stale` points the user should be reminded about
- Any `unstable` points from recent cascade
- Any `disputed` or `unclear` points still unresolved
- Any sycophancy flags on confirmed points
- Any broken dependencies (dependency references a non-existent point)
- Any confirmed points with suspiciously empty reservations

### Step 3: Display Consensus Summary

Use this format. The template title and structure are mandatory; the contents under each section vary by state:

```
━━━━━━━━━━━━━━━━━━━━━━━━━━━
  共识状态报告
━━━━━━━━━━━━━━━━━━━━━━━━━━━

✅ 已确认 (N 项)
  C1: [statement summary] (confidence: high)
    └ 依赖: C0
    └ 保留意见: [brief reservations summary — 1 line max]
  C2: [statement summary] (confidence: medium)
    └ 依赖: C1
    └ 保留意见: [brief reservations summary]
  ...

💬 讨论中 (N 项)
  C3: [statement summary] — 当前状态: discussing (第 X 轮)
  ...

⚠️ 待确认 (N 项)
  C4: [statement summary] — proposed，等待你的确认
  ...

🔴 需关注 (N 项)
  C5: [statement summary] — unstable (依赖的 C2 已被修改)
  C6: [statement summary] — disputed ("等等，这个应该...")
  C7: [statement summary] — stale (已沉默 7 轮)
  C8: [statement summary] — unclear (你说看不懂这个说明)
  C9: [statement summary] — deferred (在第 4 轮搁置)
  ...

📊 覆盖率: [confirmed_count]/[total_points] 共识点已确认 ([percentage]%)

💡 建议: [actionable recommendation based on state — see Step 4]
```

#### Categories and their contents:

- **已确认 (Confirmed)**: Points with status `confirmed`. Show: statement summary (1 line), confidence level, dependencies (if any), reservations summary (1 line).
- **讨论中 (Discussing)**: Points with status `discussing`. Show: statement summary, current round.
- **待确认 (Pending)**: Points with status `proposed` that are not yet `discussing` or `confirmed`. Show: statement summary.
- **需关注 (Needs Attention)**: All points with status `unstable`, `disputed`, `stale`, `unclear`, or `deferred`. Show: statement summary and reason for concern.

If a category has zero items, omit it entirely (do not show "0 项").

### Step 4: Generate Recommendation

Based on the state, generate an appropriate recommendation. Always provide one — do not just dump data.

| Situation | Recommendation |
|-----------|---------------|
| `stale` points exist | "有 N 项因沉默而悬空 — 这些是需要确认还是标记为 deferred?" |
| `unstable` points exist | "有 N 项共识因上游变更而失效 — 建议从最近的稳定祖先重新讨论" |
| `disputed` points exist | "有 N 项存在分歧 — 需要在继续之前解决" |
| `unclear` points exist | "有 N 项需要澄清 — 你还想看哪些细节?" |
| >20% unconfirmed before plan | "还有 N 项未确认 — 建议在生成方案前处理，或标记为 deferred" |
| All confirmed, no issues | "所有共识点已确认，可以安全进入方案阶段" |
| Sycophancy flags found | "⚠️ 检测到 N 项共识存在迎合信号 — 建议运行 /consensus-audit" |

### Step 5: Offer Actions

End the report with actionable options. Always include these four categories:

```
你可以：
1. 输入共识点 ID 查看详细信息（如 "C3详情"）
2. 操作共识点："确认 C4" / "搁置 C7" / "重新讨论 C5" / "废弃 C9"
3. "运行审计" — 对抗性检查所有已确认共识
4. 忽略，继续讨论
```

## Displaying a Single Consensus Point

If the user asks about a specific point (e.g., "C3的详细内容" / "show C3"):

```
━━━━━━━━━━━━━━━━━━━━━━━━━━━
  C3: [full statement text]
━━━━━━━━━━━━━━━━━━━━━━━━━━━

状态: confirmed → [proposed (2) → discussing (3) → confirmed (5)]

推理:
[full reasoning text]

保留意见:
[full reservations text]

依赖: C1, C2
被依赖: C5, C6

关系:
  depends_on → C1
  refines → C2

历史:
  第 2 轮: proposed → discussing
  第 3 轮: discussing → proposed   [user questioned it]
  第 5 轮: discussing → confirmed

最后活动: 第 5 轮
来源轮次: 第 2 轮

[If sycophancy flags exist:]
⚠️ 迎合标记: too-fast, hollow-reservations
```

If sycophancy flags are present, ALSO show them in this detail view with a brief explanation of what triggered each flag.

## Formatting Rules

1. **Statement summaries are 1 line** — Use a concise version of the statement for the summary. Full details are shown on drill-down.
2. **Confidence is color-coded** — `high` = ✅, `medium` = ⚠️, `low`/`uncertain` = 🔴.
3. **Always provide a recommendation** — The summary should be actionable, not just a data dump.
4. **Be honest about sycophancy flags** — If you flagged your own confirmations, surface that transparently. Admitting potential sycophancy builds more trust than hiding it.
5. **Show "被依赖" in detail view** — List all points that list this point as a dependency. This helps users understand the impact of modifying this point.
6. **Count non-terminal points in coverage** — Coverage percentage = confirmed / (total - abandoned - superseded). Abandoned and superseded are excluded from the denominator because they are resolved.
