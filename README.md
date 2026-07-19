# custom-orchestrate

Portable [OpenSpec](https://github.com/Fission-AI/OpenSpec) **workflow schema** for role-orchestrated changes:

```text
proposal → specs → design ↺ (user [+optional review-architect]) → tasks
                                                              → apply (block ↺)
                                                              → verify → archive
```

This repository distributes **only** the schema pack — not an application codebase.

| Gate | Who closes it | Where |
|------|---------------|--------|
| Design | **User** | `design.md` → `## Approval` |
| Code (per block) | **code-reviewer** | `reviews/block-N.md` → `Verdict: Approve` |

## Requirements

- OpenSpec CLI (`openspec --version`, 1.6+ recommended)
- Target project already initialized (`openspec/` exists — run `openspec init` if not)

## Quick install

Into an existing OpenSpec project:

```bash
# clone this repo (or use a local checkout)
git clone git@github.com:balamyt92/openspec-shcema-custom-orchestrate.git
cd openspec-shcema-custom-orchestrate

# install pack into another project
./schemas/custom-orchestrate/install.sh /path/to/your-project

# reinstall + also drop skill into Cursor / Pi skill dirs
./schemas/custom-orchestrate/install.sh /path/to/your-project \
  --force --tools agents,cursor,pi
```

What `install.sh` does:

1. Copies `schemas/custom-orchestrate/` → `<target>/openspec/schemas/custom-orchestrate/`
2. Sets `schema: custom-orchestrate` in `<target>/openspec/config.yaml`
3. Installs the thin skill → `<target>/.agents/skills/custom-orchestrate/`
4. Optionally mirrors the skill into tool-specific dirs (`--tools`)
5. Runs `openspec schema validate custom-orchestrate` when the CLI is available

Then in the target project:

```bash
openspec new change my-feature
openspec status --change my-feature
```

## Repository layout

```text
.
├── README.md                          ← this file
├── config.yaml                        ← sample config (generic)
├── .gitignore                         ← ignores project specs/changes
└── schemas/custom-orchestrate/
    ├── schema.yaml                    ← artifact graph + apply protocol
    ├── templates/                     ← proposal, spec, design, tasks, reviews
    ├── roles.md                       ← role contracts
    ├── AGENT-OVERLAY.md               ← rules for agents when schema is active
    ├── skill/SKILL.md                 ← agent-agnostic thin skill (canon)
    ├── install.sh                     ← deploy into another OpenSpec repo
    └── README.md                      ← pack details
```

**Not published:** `specs/`, `changes/` — those belong to consumer projects and are gitignored here.

## Workflow (short)

1. **Plan** — proposal + specs (`ROLE: planner`)
2. **Design loop** — `ROLE: architect` drafts `design.md`; user approves (optional `review-architect`)
3. **Tasks** — each `## N.` heading is one apply/review **block**
4. **Apply** — one block at a time: implementer → `reviews/block-N.md` → Approve or fix in-block
5. **Verify** → **archive**

Canon for agents: `schemas/custom-orchestrate/AGENT-OVERLAY.md` and `roles.md`.

## After install — customize

Edit the target project's `openspec/config.yaml`:

- Keep `schema: custom-orchestrate`
- Replace `context:` with your stack, conventions, and domain notes
- Adjust `rules:` if needed

Do **not** patch generated OpenSpec tool skills (`openspec-*` under `.pi/`, `.cursor/`, …) — `openspec update` overwrites them. Use the pack skill + overlay instead.

## Validate

```bash
openspec schema validate custom-orchestrate
openspec schema which custom-orchestrate
# Source: project
# Path: …/openspec/schemas/custom-orchestrate
```

## License / upstream

Schema built for OpenSpec’s experimental custom schemas (`openspec schema fork` / project-local `openspec/schemas/`). See [OpenSpec customization docs](https://github.com/Fission-AI/OpenSpec).
