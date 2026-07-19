# Schema: custom-orchestrate

Role-orchestrated OpenSpec workflow — portable pack for any OpenSpec project.

```
proposal → specs → design↺(user [+optional review-architect]) → tasks
                                                              → apply(block↺)
                                                              → verify → archive
```

## Artifacts (schema-tracked)

| Artifact | Notes |
|----------|-------|
| proposal, specs | ROLE: planner |
| design | ROLE: architect; user gate via `## Approval` |
| tasks | Each `## N.` = one apply/review block |

## Side files (not schema gates)

| File | When |
|------|------|
| `design-review.md` | User asked for review-architect (template: `templates/design-review.md`) |
| `reviews/block-N.md` | During apply after each block (template: `templates/block-review.md`); Verdict from code-reviewer |

## Pack layout

```text
custom-orchestrate/
├── schema.yaml
├── templates/
├── roles.md
├── AGENT-OVERLAY.md
├── skill/SKILL.md      ← canon (agent-agnostic)
├── install.sh          ← deploy into another OpenSpec repo
└── README.md
```

## Activate in this repo

`openspec/config.yaml`:

```yaml
schema: custom-orchestrate
```

Skill discovery (this repo):

- **Canon:** `skill/SKILL.md`
- **Agent-agnostic:** `.agents/skills/custom-orchestrate` → symlink to `skill/`
- **Optional tool mirrors (symlinks):** `.cursor/skills/…`, `.pi/skills/…` — same canon, for harness discovery only

## Install into another OpenSpec project

Target must already have OpenSpec (`openspec/` present).

```bash
# from this pack (or after cloning this repo)
./openspec/schemas/custom-orchestrate/install.sh /path/to/other-project

# overwrite previous install + also drop skill into Cursor/Pi dirs
./openspec/schemas/custom-orchestrate/install.sh /path/to/other-project \
  --force --tools agents,cursor,pi
```

What `install.sh` does:

1. Copies this pack → `<target>/openspec/schemas/custom-orchestrate/`
2. Sets `schema: custom-orchestrate` in `<target>/openspec/config.yaml`
3. Installs skill → `<target>/.agents/skills/custom-orchestrate/`
4. Optionally mirrors skill into tool-specific dirs (`--tools`)
5. Runs `openspec schema validate custom-orchestrate` when CLI is available

Then in the target:

```bash
openspec new change my-feature
openspec status --change my-feature
```

## Agent overlay

Generated `openspec-*` tool skills are **not** patched.

| File | Role |
|------|------|
| `AGENT-OVERLAY.md` | Binding rules when `schemaName` is `custom-orchestrate` |
| `roles.md` | Role contracts |
| `skill/SKILL.md` | Thin skill → overlay + roles |
| `.agents/skills/custom-orchestrate/` | Agent-agnostic discovery path |
| `openspec/config.yaml` | Default schema + context/rules injected into instructions |

See `roles.md` for ROLE handoffs.
