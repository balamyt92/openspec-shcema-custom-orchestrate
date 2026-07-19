# Agent overlay — custom-orchestrate

**Do not edit** generated tool skills named `openspec-*` under `.pi/`, `.cursor/`, `.claude/`, etc. (`openspec update` wipes them).
When `openspec status --json` reports `schemaName: "custom-orchestrate"`, apply these rules **in addition to** the skill steps. Prefer `openspec instructions … --json` over generic skill prose when they conflict.

Canon: `schema.yaml`, `roles.md`, this file, `skill/SKILL.md`.
Agent-agnostic skill discovery: `.agents/skills/custom-orchestrate/` (symlink or copy of `skill/`).

---

## All workflows

1. After selecting a change, read `schemaName` from status JSON.
2. If not `custom-orchestrate`, follow the generated skill only.
3. If `custom-orchestrate`, also follow this overlay and the schema `instruction` from CLI.
4. Roles are runtime-agnostic (`planner`, `architect`, `review-architect`, `implementer`, `code-reviewer`, `orchestrator`). Delegate when tools allow; otherwise act in-role sequentially with clear `ROLE:` labels.

---

## Two different gates

| Gate | Who closes it | Where |
|------|---------------|--------|
| Design acceptance | **User** (chat) | `design.md` → `## Approval` checkbox |
| Block code review | **ROLE: code-reviewer** | `reviews/block-N.md` → `Verdict: Approve` |

Agents must never check design `## Approval` without explicit user confirmation in chat.
Code-reviewer **may** write `Verdict: Approve` on a block review (that is their job).

---

## continue / new

| Next artifact | Overlay |
|---------------|---------|
| `design` | ROLE: architect. Leave `## Approval` unchecked. Present draft to user. Stop for feedback. |
| Design exists, Approval unchecked | Do **not** create `tasks`. Optional: user asks for agent review → ROLE: review-architect → `design-review.md` (side file). |
| User accepts design | Orchestrator may check `## Approval` only after clear chat confirmation. Then unlock `tasks`. |
| `tasks` | ROLE: planner. Refuse if Approval unchecked. Each `## N.` = one apply/review block. |

One schema artifact per continue turn (`design-review.md` is not a schema gate).

---

## propose / ff

- Write proposal → specs → design with Approval **unchecked**.
- Do not invent user Approval.
- Prefer stopping before `tasks` until user approves; if tasks must be written in one shot, only after Approval (or stub with `BLOCKED: awaiting design Approval`).
- Never create `reviews/block-*.md` during propose/ff.

---

## apply

Generated skill says "each pending task". **Override:**

1. Run `openspec instructions apply --change "<name>" --json` and follow that instruction.
2. Work **one** `## N.` block at a time.
3. ROLE: implementer — only that block's checkboxes → mark `[x]`.
4. ROLE: code-reviewer — write/update `reviews/block-N.md` (template: `templates/block-review.md`).
5. `Approve` → next block. `Request changes` → append fix checkboxes in the **same** `## N.` → re-implement → re-review (max 2 cycles, then ask user).
6. Do not start block N+1 without `Verdict: Approve` on block N.
7. When all blocks are Approve-reviewed, suggest `/opsx-verify` then archive.

---

## verify

On top of completeness / correctness / coherence:

- CRITICAL: every completed `## N.` block has `reviews/block-N.md` with `Verdict: Approve` (code-reviewer).
- CRITICAL: open checkboxes still incomplete.
- WARNING: Approve review but open fix checkboxes remain in that block.
- Do **not** require `design-review.md`.
- Design `## Approval` should already be checked before apply; if not, CRITICAL.

---

## archive / sync / explore / onboard

No extra schema rules. Prefer verify green before archive.

---

## Conflict resolution

1. Explicit user instruction for the current turn.
2. This overlay + schema `instruction` when `schemaName` is `custom-orchestrate`.
3. Generated OpenSpec skills.
