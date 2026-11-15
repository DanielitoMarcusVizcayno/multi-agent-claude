#!/usr/bin/env bash
# Round-trip test for install.sh and uninstall.sh against a throwaway target directory.
# Never touches the real ~/.claude. Compatible with bash 3.2 and later.
#
#   bash scripts/test-install.sh

set -eu

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
T="$(mktemp -d)"
trap 'rm -rf "$T"' EXIT
TARGET="$T/claude home"   # the space is deliberate

FAILS=0
check() { # description, condition result (0 = ok)
  if [ "$2" -eq 0 ]; then echo "  ok   $1"; else echo "  FAIL $1"; FAILS=$((FAILS + 1)); fi
}
count() { find "$1" -type f -name "$2" 2>/dev/null | wc -l | tr -d ' '; }

# Pre-existing user configuration that must survive untouched.
mkdir -p "$TARGET/agents" "$TARGET/skills/debugging" "$TARGET/rules"
printf 'my global instructions\n' > "$TARGET/CLAUDE.md"
printf '{"hooks":{}}\n' > "$TARGET/settings.json"
printf -- '---\nname: code-reviewer\ndescription: mine\n---\nmy own reviewer\n' > "$TARGET/agents/my-reviewer.md"
printf -- '---\nname: debugging\ndescription: mine\n---\nmy own skill\n' > "$TARGET/skills/debugging/SKILL.md"
printf 'my rule\n' > "$TARGET/rules/personal.md"
BEFORE="$(cd "$TARGET" && find . -type f | LC_ALL=C sort | xargs cat | cksum)"

echo "1. Dry run writes nothing"
bash "$ROOT/install/install.sh" --target "$TARGET" > "$T/dry.txt"
AFTER="$(cd "$TARGET" && find . -type f | LC_ALL=C sort | xargs cat | cksum)"
[ "$BEFORE" = "$AFTER" ]; check "target unchanged after dry run" $?
[ ! -e "$TARGET/ucdf" ]; check "no install log created" $?
grep -q 'Skipped (conflicts):     2' "$T/dry.txt"; check "two conflicts detected (agent name, skill file)" $?

echo "2. Apply installs only new files"
bash "$ROOT/install/install.sh" --apply --target "$TARGET" > "$T/apply.txt"
[ "$(count "$TARGET/agents" '*.md')" -eq 20 ]; check "19 framework agents + 1 existing agent" $?
[ ! -e "$TARGET/agents/code-reviewer.md" ]; check "agent with a taken name was skipped" $?
[ "$(count "$TARGET/skills" 'SKILL.md')" -eq 30 ]; check "29 framework skills + 1 existing skill" $?
grep -q 'my own skill' "$TARGET/skills/debugging/SKILL.md"; check "existing skill not overwritten" $?
[ -f "$TARGET/rules/development-framework.md" ]; check "orchestration rule installed" $?
[ "$(cat "$TARGET/CLAUDE.md")" = "my global instructions" ]; check "CLAUDE.md untouched" $?
[ "$(cat "$TARGET/settings.json")" = '{"hooks":{}}' ]; check "settings.json untouched" $?
[ ! -e "$TARGET/skills/manifest.json" ]; check "no manifest.json in skills directory" $?
[ "$(wc -l < "$TARGET/ucdf/installed-files.txt" | tr -d ' ')" -eq 51 ]; check "install log lists 51 files" $?

echo "3. Second apply is idempotent"
bash "$ROOT/install/install.sh" --apply --target "$TARGET" > "$T/again.txt"
grep -q 'New files:               0' "$T/again.txt"; check "no new files on second run" $?
[ "$(wc -l < "$TARGET/ucdf/installed-files.txt" | tr -d ' ')" -eq 51 ]; check "install log not duplicated" $?

echo "4. Uninstall keeps edited and pre-existing files"
printf '\nmy local edit\n' >> "$TARGET/agents/qa-engineer.md"
bash "$ROOT/install/uninstall.sh" --target "$TARGET" > "$T/undry.txt"
[ -f "$TARGET/agents/frontend-engineer.md" ]; check "uninstall dry run removes nothing" $?
bash "$ROOT/install/uninstall.sh" --apply --target "$TARGET" > "$T/un.txt"
[ -f "$TARGET/agents/qa-engineer.md" ]; check "edited framework file kept" $?
[ ! -e "$TARGET/agents/frontend-engineer.md" ]; check "unchanged framework agent removed" $?
[ ! -e "$TARGET/skills/code-review" ]; check "framework skill folder removed" $?
[ ! -e "$TARGET/rules/development-framework.md" ]; check "orchestration rule removed" $?
[ -f "$TARGET/agents/my-reviewer.md" ] && [ -f "$TARGET/skills/debugging/SKILL.md" ] && [ -f "$TARGET/rules/personal.md" ]
check "pre-existing agent, skill, and rule kept" $?
[ "$(cat "$TARGET/CLAUDE.md")" = "my global instructions" ]; check "CLAUDE.md still untouched" $?
[ "$(wc -l < "$TARGET/ucdf/installed-files.txt" | tr -d ' ')" -eq 1 ]; check "install log lists only the kept file" $?

echo
if [ "$FAILS" -eq 0 ]; then echo "PASS: installer round trip"; else echo "FAIL: $FAILS check(s) failed"; exit 1; fi
