#!/usr/bin/env bash
# Runs install.sh against a throwaway HOME.
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
T="$(mktemp -d)"
trap 'rm -rf "$T"' EXIT

run () { env -u CLAUDE_CONFIG_DIR -u CODEX_HOME -u XDG_CONFIG_HOME HOME="$T" "$ROOT/install.sh" "$@"; }
fail () { echo "FAIL: $*" >&2; exit 1; }

mkdir -p "$T/.claude/rules/engineering.bak.1" "$T/.codex" "$T/.config/opencode"
touch "$T/.claude/rules/engineering.bak.1/old.md"
echo "keep me" > "$T/.codex/AGENTS.md"

run claude codex opencode antigravity >/dev/null
first="$(cat "$T/.codex/AGENTS.md")"
sleep 1
run claude codex opencode antigravity >/dev/null

[ "$(ls "$T/.claude/rules")" = engineering ] || fail "backup left inside claude rules/"
[ -f "$T/.claude/rules-backup/engineering.bak.1/old.md" ] || fail "stray backup lost"
diff -r -x .DS_Store "$ROOT/rules" "$T/.claude/rules/engineering" || fail "claude copy differs"

[ "$(cat "$T/.codex/AGENTS.md")" = "$first" ] || fail "second install changed AGENTS.md"
grep -qx "keep me" "$T/.codex/AGENTS.md" || fail "user content lost"
[ "$(grep -c 'software-engineering-rules:begin' "$T/.codex/AGENTS.md")" = 1 ] || fail "managed block duplicated"
[ "$(ls "$T/.codex"/AGENTS.md.bak.* | wc -l)" -eq 1 ] || fail "unchanged file was backed up again"
grep -q '^# Personal Conventions' "$T/.config/opencode/AGENTS.md" || fail "always-on rules not inlined"
grep -q '^# OBEY Refactoring' "$T/.config/opencode/AGENTS.md" && fail "conditional rule inlined"
[ "$(wc -c < "$T/.codex/AGENTS.md")" -lt 32768 ] || fail "codex size limit exceeded"

plugin="$T/.gemini/config/plugins/software-engineering-rules"
grep -q '"name"' "$plugin/plugin.json" || fail "plugin manifest missing"
grep -qx 'trigger: always_on' "$plugin/rules/00-index.md" || fail "always_on trigger missing"
grep -q '^globs: ".*\*\*/\*\.ts, \*\*/\*\.tsx' "$plugin/rules/11-refactoring.md" || fail "globs not expanded"
grep '^globs:' "$plugin"/rules/*.md | grep -q '[{}]' && fail "unexpanded braces"
for f in "$plugin"/rules/*.md; do [ "$(wc -c < "$f")" -lt 24000 ] || fail "$f exceeds Antigravity cap"; done

printf '<!-- software-engineering-rules:begin -->\nuser text\n' > "$T/.codex/AGENTS.md"
run codex >/dev/null 2>&1 && fail "unbalanced markers accepted"
grep -qx "user text" "$T/.codex/AGENTS.md" || fail "file with broken markers was modified"

echo "OK"
