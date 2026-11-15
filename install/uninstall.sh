#!/usr/bin/env bash
# Universal Claude Development Framework uninstaller for macOS and Linux.
#
#   bash install/uninstall.sh              dry run: report only, removes nothing
#   bash install/uninstall.sh --apply      remove files recorded in the install log
#   bash install/uninstall.sh --target DIR use DIR instead of ~/.claude
#
# Removes only files listed in the install log, and only when they are unchanged since
# installation. Files you edited are kept and reported. Nothing else is touched.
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
      sed -n '2,10p' "$0" | sed 's/^# \{0,1\}//'
      exit 0 ;;
    *) echo "error: unknown option: $1" >&2; exit 2 ;;
  esac
  shift
done

LOG_DIR="$TARGET/ucdf"
LOG="$LOG_DIR/installed-files.txt"

hash_file() {
  if command -v sha256sum >/dev/null 2>&1; then
    sha256sum "$1" | awk '{print $1}'
  elif command -v shasum >/dev/null 2>&1; then
    shasum -a 256 "$1" | awk '{print $1}'
  else
    cksum "$1" | awk '{print $1 "-" $2}'
  fi
}

echo "Universal Claude Development Framework uninstaller"
echo "Mode:   $([ "$APPLY" -eq 1 ] && echo apply || echo 'dry run (no files will be removed)')"
echo "Target: $TARGET"
echo

if [ ! -f "$LOG" ]; then
  echo "No install log found at $LOG. Nothing to do."
  exit 0
fi

REMOVED=0; MISSING=0; KEPT=0
KEPT_LIST=""
REMAIN="$(mktemp)"
trap 'rm -f "$REMAIN"' EXIT

while IFS= read -r line; do
  [ -n "$line" ] || continue
  recorded="${line%%  *}"
  rel="${line#*  }"
  case "$rel" in
    /*|*..*) echo "  ignoring unsafe log entry: $rel"; continue ;;
  esac
  file="$TARGET/$rel"
  if [ ! -f "$file" ]; then
    MISSING=$((MISSING + 1))
    continue
  fi
  if [ "$(hash_file "$file")" = "$recorded" ]; then
    REMOVED=$((REMOVED + 1))
    if [ "$APPLY" -eq 1 ]; then
      rm -f "$file"
      rmdir "$(dirname "$file")" 2>/dev/null || true
    fi
  else
    KEPT=$((KEPT + 1))
    KEPT_LIST="$KEPT_LIST
  $rel"
    printf '%s\n' "$line" >> "$REMAIN"
  fi
done < "$LOG"

echo "Unchanged framework files $([ "$APPLY" -eq 1 ] && echo removed || echo 'to remove'): $REMOVED"
echo "Already absent:            $MISSING"
echo "Modified since install (kept): $KEPT"
if [ -n "$KEPT_LIST" ]; then
  echo
  echo "Kept because you changed them:$KEPT_LIST"
fi
echo
if [ "$APPLY" -eq 1 ]; then
  if [ -s "$REMAIN" ]; then
    cp "$REMAIN" "$LOG"
    echo "Install log updated to list only the kept files: $LOG"
  else
    rm -f "$LOG"
    rmdir "$LOG_DIR/docs" 2>/dev/null || true
    rmdir "$LOG_DIR" 2>/dev/null || true
    echo "Framework removed."
  fi
else
  echo "Dry run complete. Nothing was removed. Re-run with --apply to uninstall."
fi
