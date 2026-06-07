---
name: consensus-check
description: Display current consensus state — shows summary of all points, status, and coverage statistics
version: 1.0.0
platforms: [linux, macos, windows]
metadata:
  hermes:
    tags: [consensus, check, status]
    category: consensus
    related_skills: [consensus-track, consensus-audit, consensus-bridge]
---

# Consensus Check (Layer 2 — Status Display)

Display the current state of all consensus points in the conversation. This is the explicit Layer 2 operation — the user asks for consensus status and you display it.

## When This Skill is Triggered

- User says: "当前共识是什么" / "检查共识" / "共识状态" / "check consensus" / "what's the consensus" / "show consensus"
- Agent proactively triggers before writing plans or finalizing decisions
- Workflow bridge triggers at workflow gates (Layer 3)
- When sycophancy flags have been detected during tracking

## Protocol

### Step 1: Load the Ledger

Read `.consensus/ledger.json` from the project root.

If the file does not exist or has no points, display the empty state:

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

### Step 3: Display Consensus Summary

Use this format:

```
━━━━━━━━━━━━━━━━━━━━━━━━━━━
  共识状态报告
━━━━━━━━━━━━━━━━━━━━━━━━━━━

✅ 已确认 (N 项)
  C1: [statement summary] (confidence: high)
    └ 依赖: C0
    └ 保留意见: [brief reservations summary]
  C2: [statement summary] (confidence: medium)
    └ 依赖: C1
    └ 保留意见: [brief reservations summary]
  ...

💬 讨论中 (N 项)
  C3: [statement summary] — 当前状态: discussing (第 3 轮)
  ...

⚠️ 待确认 (N 项)
  C4: [statement summary] — proposed，等待你的确认
  ...

🔴 需关注 (N 项)
  C5: [statement summary] — unstable (依赖的 C2 已被修改)
  C6: [statement summary] — disputed ("等等，这个应该...")
  C7: [statement summary] — stale (已沉默 7 轮)
  ...

📊 覆盖率: [confirmed_count]/[total_points] 共识点已确认 ([percentage]%)

💡 建议: [actionable recommendation based on state]
```

### Step 4: Generate Recommendation

Based on the state, select the appropriate recommendation:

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

End the report with actionable options:

```
你可以：
1. 输入共识点 ID 查看详细信息
2. "确认 C4" / "搁置 C7" / "重新讨论 C5"
3. "运行审计" 对抗性检查已确认共识
4. 忽略，继续讨论
```

## Displaying a Single Consensus Point (Detail View)

If the user asks about a specific point (e.g., "C3的详细内容"), display the full detail:

```
━━━━━━━━━━━━━━━━━━━━━━━━━━━
  C3: [full statement]
━━━━━━━━━━━━━━━━━━━━━━━━━━━

状态: confirmed → [discussing (3) → confirmed (5)]

推理:
[full reasoning]

保留意见:
[full reservations]

依赖: C1, C2
被依赖: C5, C6

关系:
  depends_on → C1
  refines → C2

历史:
  第 3 轮: proposed → discussing
  第 5 轮: discussing → confirmed

最后活动: 第 5 轮
```

## Formatting Rules

1. **IDs are clickable** — when displaying in environments that support it, use markdown links to reference points
2. **Confidence is color-coded** — high ✅, medium ⚠️, low/uncertain 🔴
3. **Summaries are 1 line** — full details available on drill-down
4. **Always show the recommendation** — do not just dump data; provide actionable guidance
5. **Be honest about sycophancy flags** — if you flagged your own confirmations during tracking, surface that information

## Consensus Status Reference

| Status | Meaning | Display Icon |
|--------|---------|-------------|
| `proposed` | Point was raised, awaiting discussion | ⚠️ |
| `discussing` | Active discussion in progress | 💬 |
| `confirmed` | Structured consensus achieved | ✅ |
| `disputed` | Explicit disagreement exists | 🔴 |
| `deferred` | Explicitly postponed | 📌 |
| `unclear` | One party cannot understand | ❓ |
| `stale` | Silence timeout (5+ rounds unmentioned) | 💡 |
| `unstable` | Upstream dependency changed | ⚠️ |
| `superseded` | Replaced by newer consensus | 🔄 |
| `abandoned` | Explicitly discarded | ❌ |
