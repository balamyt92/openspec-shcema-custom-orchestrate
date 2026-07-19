#!/usr/bin/env bash
# Install custom-orchestrate into an existing OpenSpec project.
#
# Usage:
#   ./install.sh <target-project-root>
#   ./install.sh <target-project-root> --force
#   ./install.sh <target-project-root> --tools cursor,pi,claude
#
# What it does:
#   1. Copies this schema pack → <target>/openspec/schemas/custom-orchestrate/
#   2. Sets schema: custom-orchestrate in <target>/openspec/config.yaml
#   3. Installs the thin skill → <target>/.agents/skills/custom-orchestrate/
#   4. Optionally also copies the skill into tool-specific skills dirs
#
# Requires: target already has openspec/ (run `openspec init` first if not).

set -euo pipefail

usage() {
  cat <<'EOF'
Usage: install.sh <target-project-root> [--force] [--tools list]

  --force          Overwrite an existing custom-orchestrate schema in the target
  --tools LIST     Also install skill into tool dirs (comma-separated).
                   Supported: agents,cursor,pi,claude,codex,opencode,github-copilot
                   Default: agents (.agents/skills)

Examples:
  ./install.sh ~/work/other-app
  ./install.sh ~/work/other-app --force --tools agents,cursor,pi
EOF
}

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PACK_DIR="$SCRIPT_DIR"

TARGET=""
FORCE=0
TOOLS="agents"

while [[ $# -gt 0 ]]; do
  case "$1" in
    -h|--help)
      usage
      exit 0
      ;;
    --force)
      FORCE=1
      shift
      ;;
    --tools)
      TOOLS="${2:-}"
      shift 2
      ;;
    --tools=*)
      TOOLS="${1#*=}"
      shift
      ;;
    -*)
      echo "Unknown option: $1" >&2
      usage >&2
      exit 2
      ;;
    *)
      if [[ -n "$TARGET" ]]; then
        echo "Unexpected argument: $1" >&2
        usage >&2
        exit 2
      fi
      TARGET="$1"
      shift
      ;;
  esac
done

if [[ -z "$TARGET" ]]; then
  usage >&2
  exit 2
fi

TARGET="$(cd "$TARGET" && pwd)"
OPENSPEC_DIR="$TARGET/openspec"
DEST_SCHEMA="$OPENSPEC_DIR/schemas/custom-orchestrate"
CONFIG="$OPENSPEC_DIR/config.yaml"

if [[ ! -d "$OPENSPEC_DIR" ]]; then
  echo "Error: $OPENSPEC_DIR not found." >&2
  echo "Initialize OpenSpec in the target first: openspec init \"$TARGET\"" >&2
  exit 1
fi

if [[ -e "$DEST_SCHEMA" && "$FORCE" -ne 1 ]]; then
  echo "Error: $DEST_SCHEMA already exists. Re-run with --force to overwrite." >&2
  exit 1
fi

echo "==> Installing schema pack → $DEST_SCHEMA"
mkdir -p "$OPENSPEC_DIR/schemas"
rm -rf "$DEST_SCHEMA"
mkdir -p "$DEST_SCHEMA"

# Copy pack contents; exclude VCS noise. Keep install.sh so target can re-export.
shopt -s dotglob nullglob
for item in "$PACK_DIR"/*; do
  name="$(basename "$item")"
  case "$name" in
    .git|.DS_Store) continue ;;
  esac
  cp -a "$item" "$DEST_SCHEMA/"
done
shopt -u dotglob nullglob

# --- config.yaml ---
echo "==> Updating $CONFIG"
mkdir -p "$OPENSPEC_DIR"
MARKER="custom-orchestrate (installed via install.sh)"

if [[ ! -f "$CONFIG" ]]; then
  cat >"$CONFIG" <<EOF
schema: custom-orchestrate

context: |
  Schema: custom-orchestrate — see openspec/schemas/custom-orchestrate/.
  When schemaName is custom-orchestrate, follow AGENT-OVERLAY.md and roles.md
  (skill: .agents/skills/custom-orchestrate/SKILL.md).
  Design gate: user checks ## Approval in design.md (agents must not self-approve).
  Apply: one ## N. block → implementer → reviews/block-N.md (code-reviewer Verdict).
  Do not edit generated openspec-* tool skills.

# $MARKER
EOF
else
  # Set / replace top-level schema key (first occurrence of bare "schema:")
  if grep -qE '^schema:' "$CONFIG"; then
    tmp="$(mktemp)"
    # shellcheck disable=SC2016
    awk '
      BEGIN { done=0 }
      /^schema:/ && !done { print "schema: custom-orchestrate"; done=1; next }
      { print }
    ' "$CONFIG" >"$tmp"
    mv "$tmp" "$CONFIG"
  else
    tmp="$(mktemp)"
    { echo "schema: custom-orchestrate"; echo; cat "$CONFIG"; } >"$tmp"
    mv "$tmp" "$CONFIG"
  fi

  if ! grep -qF "$MARKER" "$CONFIG"; then
    cat >>"$CONFIG" <<EOF

# $MARKER — ensure agents see overlay paths:
# openspec/schemas/custom-orchestrate/{AGENT-OVERLAY.md,roles.md,skill/SKILL.md}
EOF
  fi
fi

# --- skill install helpers ---
install_skill_copy() {
  local dest_parent="$1"
  local dest="$dest_parent/custom-orchestrate"
  mkdir -p "$dest_parent"
  rm -rf "$dest"
  mkdir -p "$dest"
  cp -a "$DEST_SCHEMA/skill/." "$dest/"
  echo "    skill → $dest"
}

IFS=',' read -r -a TOOL_LIST <<<"$TOOLS"
echo "==> Installing skill (tools: ${TOOLS})"
for tool in "${TOOL_LIST[@]}"; do
  tool="$(echo "$tool" | tr '[:upper:]' '[:lower:]' | xargs)"
  [[ -z "$tool" ]] && continue
  case "$tool" in
    agents|.agents)
      install_skill_copy "$TARGET/.agents/skills"
      ;;
    cursor)
      install_skill_copy "$TARGET/.cursor/skills"
      ;;
    pi)
      install_skill_copy "$TARGET/.pi/skills"
      ;;
    claude)
      install_skill_copy "$TARGET/.claude/skills"
      ;;
    codex)
      install_skill_copy "$TARGET/.codex/skills"
      ;;
    opencode)
      install_skill_copy "$TARGET/.opencode/skills"
      ;;
    github-copilot|copilot)
      install_skill_copy "$TARGET/.github/skills"
      ;;
    *)
      echo "Warning: unknown tool '$tool' — skipped" >&2
      ;;
  esac
done

echo "==> Validating schema (if openspec CLI is available)"
if command -v openspec >/dev/null 2>&1; then
  (
    cd "$TARGET"
    openspec schema validate custom-orchestrate
    openspec schema which custom-orchestrate
  )
else
  echo "    openspec not on PATH — skipped validate"
fi

cat <<EOF

Done.

Target:  $TARGET
Schema:  $DEST_SCHEMA
Config:  $CONFIG (schema: custom-orchestrate)
Skill:   .agents/skills/custom-orchestrate/ (and any --tools you passed)

Next in the target project:
  openspec new change <name>          # uses custom-orchestrate by default
  openspec status --change <name>
EOF
