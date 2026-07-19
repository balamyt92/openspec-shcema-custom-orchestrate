---
name: custom-orchestrate
description: >
  Overlay for OpenSpec schema custom-orchestrate — user-gated design loop,
  block-based apply with code review. Use when schemaName is custom-orchestrate,
  or when the user mentions custom-orchestrate, block reviews, or design Approval.
---

# custom-orchestrate overlay

Agent-agnostic skill. Canon lives in the schema pack:

`openspec/schemas/custom-orchestrate/`

Generated OpenSpec tool skills (`openspec-*` under `.pi/`, `.cursor/`, `.claude/`, …) stay untouched.

## Before acting

1. Run `openspec status --change "<name>" --json` (or list changes) and read `schemaName`.
2. If `custom-orchestrate`, read and obey (paths relative to the OpenSpec project root):
   - `openspec/schemas/custom-orchestrate/AGENT-OVERLAY.md`
   - `openspec/schemas/custom-orchestrate/roles.md`
   - `openspec instructions <artifact|apply> --change "<name>" --json`
3. Prefer schema/overlay instructions over the generic per-task loop in openspec-apply-change.

## Gates

- **Design:** only the user closes `## Approval` in `design.md`.
- **Block review:** ROLE: code-reviewer writes `Verdict: Approve` in `reviews/block-N.md`.

## Workflow summary

- Design: architect → user (optional review-architect) → Approval
- Tasks: `## N.` = one block
- Apply: one block → implementer → `reviews/block-N.md` → Approve or fix in-block
- Verify: tasks complete + every block has code-reviewer Approve

## Do not

- Edit generated `openspec-*` tool skills (wiped by `openspec update`)
- Check design Approval without explicit user confirmation
- Start the next block before the current block is Approve-reviewed
- Create `reviews/block-*.md` during propose/ff

## Install / discovery

- Pack canon: `openspec/schemas/custom-orchestrate/skill/SKILL.md`
- Agent-agnostic install target: `.agents/skills/custom-orchestrate/`
- Deploy to another OpenSpec project: `openspec/schemas/custom-orchestrate/install.sh <target-root>`
