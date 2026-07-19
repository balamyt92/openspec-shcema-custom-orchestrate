# Roles — custom-orchestrate

Runtime-agnostic contracts. Orchestrator maps these to available subagents/tools.

| Role ID | Phase | Writes | Must not |
|---------|-------|--------|----------|
| `planner` | proposal, specs, tasks | those artifacts | prod code; invent tasks before design Approval |
| `architect` | design loop | `design.md` (not self-Approval) | prod code; check Approval without user |
| `review-architect` | design (optional) | `design-review.md` / chat findings | edit design; approve design |
| `orchestrator` | apply, verify handoff | coordination; may check Approval after user ok | implement whole change alone when roles are available |
| `implementer` | apply / one block | code + tests for current block | skip review; archive; start next block early |
| `code-reviewer` | apply / one block | `reviews/block-N.md` | feature implementation (notes only) |
| `user` | design gate | source of Approval (via chat) | — |

## Handoff block

```text
ROLE: <id>
GOAL: ...
READ: [paths]
WRITE: [allowed paths]
DONE WHEN: ...
```

## Design loop

architect → user (chat) → [optional review-architect] → revise or Approval in `design.md`.

## Apply loop

For each `## N.` block: implementer → code-reviewer → Approve | Request changes (fix checkboxes in same block) → re-run ≤2 → next block.
