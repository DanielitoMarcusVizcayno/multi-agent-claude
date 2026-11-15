#!/usr/bin/env bash
# Universal Claude Development Framework installer for macOS and Linux.
#
#   bash install/install.sh              dry run: report only, writes nothing
#   bash install/install.sh --apply      install files that do not already exist
#   bash install/install.sh --target DIR use DIR instead of ~/.claude
#
# Guarantees: never overwrites or deletes an existing file, never touches CLAUDE.md,
# settings.json, hooks, or MCP configuration, and makes no network calls.
# Compatible with bash 3.2 (macOS default) and later.

set -eu

APPLY=0
TARGET="${CLAUDE_CONFIG_DIR:-$HOME/.claude}"

while [ $# -gt 0 ]; do
  case "$1" in
    --apply) APPLY=1 ;;
    --target)
      shift
      [ $# -gt 0 ] || { echo "error: --target needs a directory" >&2; exit 2; }
      TARGET="$1" ;;
    -h|--help)
      sed -n '2,11p' "$0" | sed 's/^# \{0,1\}//'
      exit 0 ;;
    *) echo "error: unknown option: $1" >&2; exit 2 ;;
  esac
  shift
done

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
SRC="$(cd "$SCRIPT_DIR/../framework" && pwd)"
LOG_DIR="$TARGET/ucdf"
LOG="$LOG_DIR/installed-files.txt"

[ -d "$SRC/agents" ] && [ -d "$SRC/skills" ] && [ -f "$SRC/rules/development-framework.md" ] || {
  echo "error: framework source not found at $SRC" >&2
  exit 1
}

hash_file() {
  if command -v sha256sum >/dev/null 2>&1; then
    sha256sum "$1" | awk '{print $1}'
  elif command -v shasum >/dev/null 2>&1; then
    shasum -a 256 "$1" | awk '{print $1}'
  else
    cksum "$1" | awk '{print $1 "-" $2}'
  fi
}

count_files() { # dir, name pattern
  if [ -d "$1" ]; then find "$1" -type f -name "$2" 2>/dev/null | wc -l | tr -d ' '; else echo 0; fi
}

# ------------------------------------------------------------------ discovery
echo "Universal Claude Development Framework installer"
echo "Mode:    $([ "$APPLY" -eq 1 ] && echo apply || echo 'dry run (no files will be written)')"
echo "Source:  $SRC"
echo "Target:  $TARGET"
echo
echo "Existing configuration (read-only inspection):"
if command -v claude >/dev/null 2>&1; then
  echo "  Claude Code:   $(claude --version 2>/dev/null | head -n 1 || echo 'installed, version unknown')"
else
  echo "  Claude Code:   'claude' not found on PATH (version not verified)"
fi
if [ -f "$TARGET/CLAUDE.md" ]; then
  echo "  CLAUDE.md:     present, $(wc -l < "$TARGET/CLAUDE.md" | tr -d ' ') lines (will not be modified)"
else
  echo "  CLAUDE.md:     none"
fi
echo "  Agents:        $(count_files "$TARGET/agents" '*.md') file(s)"
echo "  Skills:        $(count_files "$TARGET/skills" 'SKILL.md') skill(s)"
echo "  Rules:         $(count_files "$TARGET/rules" '*.md') file(s)"
echo "  Commands:      $(count_files "$TARGET/commands" '*.md') file(s)"
if [ -f "$TARGET/settings.json" ]; then
  if grep -q '"hooks"' "$TARGET/settings.json" 2>/dev/null; then
    echo "  settings.json: present, defines hooks (will not be modified)"
  else
    echo "  settings.json: present (will not be modified)"
  fi
else
  echo "  settings.json: none"
fi
echo

# ------------------------------------------------------------------ plan
PLAN="$(mktemp)"
trap 'rm -f "$PLAN"' EXIT

( cd "$SRC" && find agents -type f -name '*.md' | LC_ALL=C sort ) | while IFS= read -r f; do
  printf '%s\t%s\n' "$f" "$f"
done >> "$PLAN"
( cd "$SRC" && find skills -type f | LC_ALL=C sort ) | while IFS= read -r f; do
  printf '%s\t%s\n' "$f" "$f"
done >> "$PLAN"
printf '%s\t%s\n' "rules/development-framework.md" "rules/development-framework.md" >> "$PLAN"
( cd "$SRC" && find docs -type f | LC_ALL=C sort ) | while IFS= read -r f; do
  printf '%s\t%s\n' "$f" "ucdf/$f"
done >> "$PLAN"

NEW=0; SAME=0; CONFLICT=0; INSTALLED=0
CONFLICTS=""

agent_name_taken() { # name, own destination path
  [ -d "$TARGET/agents" ] || return 1
  grep -rlE "^name:[[:space:]]*$1[[:space:]]*$" "$TARGET/agents" 2>/dev/null | grep -vxF "$2" | head -n 1 | grep -q .
}

while IFS="$(printf '\t')" read -r rel dest_rel; do
  src_file="$SRC/$rel"
  dest="$TARGET/$dest_rel"
  status="new"
  if [ -e "$dest" ]; then
    if [ "$(hash_file "$src_file")" = "$(hash_file "$dest")" ]; then status="same"; else status="conflict"; fi
  else
    case "$rel" in
      agents/*)
        name="$(basename "$rel" .md)"
        if agent_name_taken "$name" "$dest"; then status="name-conflict"; fi ;;
    esac
  fi
  case "$status" in
    same) SAME=$((SAME + 1)) ;;
    conflict)
      CONFLICT=$((CONFLICT + 1))
      CONFLICTS="$CONFLICTS
  $dest_rel (a different file already exists; skipped)" ;;
    name-conflict)
      CONFLICT=$((CONFLICT + 1))
      CONFLICTS="$CONFLICTS
  $dest_rel (another agent already uses this name; skipped)" ;;
    new)
      NEW=$((NEW + 1))
      if [ "$APPLY" -eq 1 ]; then
        mkdir -p "$(dirname "$dest")" "$LOG_DIR"
        cp "$src_file" "$dest"
        printf '%s  %s\n' "$(hash_file "$dest")" "$dest_rel" >> "$LOG"
        INSTALLED=$((INSTALLED + 1))
      fi ;;
  esac
done < "$PLAN"

echo "Plan:"
echo "  New files:               $NEW"
echo "  Already installed:       $SAME"
echo "  Skipped (conflicts):     $CONFLICT"
if [ -n "$CONFLICTS" ]; then
  echo
  echo "Conflicts (your existing files were left untouched):$CONFLICTS"
fi
echo
if [ "$APPLY" -eq 1 ]; then
  echo "Installed $INSTALLED file(s). Install log: $LOG"
  echo "Next: restart Claude Code, then run /agents and /doctor to confirm everything loaded."
else
  echo "Dry run complete. Nothing was written. Re-run with --apply to install."
fi
