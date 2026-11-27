#!/usr/bin/env bash
# Install engineering rules into the user-level config of agent CLIs.
# Usage: ./install.sh [claude] [codex] [opencode] [antigravity]   (no argument: every detected agent)
set -euo pipefail

SRC="$(cd "$(dirname "$0")" && pwd)/rules/engineering"
NAME="software-engineering-rules"
STAMP="$(date +%Y%m%d%H%M%S)"
AGENTS="claude codex opencode antigravity"

CLAUDE_DIR="${CLAUDE_CONFIG_DIR:-$HOME/.claude}"
CODEX_DIR="${CODEX_HOME:-$HOME/.codex}"
OPENCODE_DIR="${XDG_CONFIG_HOME:-$HOME/.config}/opencode"
GEMINI_DIR="$HOME/.gemini"

BEGIN="<!-- $NAME:begin -->"
END="<!-- $NAME:end -->"

has () { command -v "$1" >/dev/null 2>&1; }

detected () {
  case $1 in
    claude)      has claude || [ -d "$CLAUDE_DIR" ] ;;
    codex)       has codex || [ -d "$CODEX_DIR" ] ;;
    opencode)    has opencode || [ -d "$OPENCODE_DIR" ] ;;
    antigravity) has agy || has antigravity || [ -d "$GEMINI_DIR/antigravity-cli" ] || [ -d "$GEMINI_DIR/antigravity" ] ;;
  esac
}

frontmatter_paths () {
  awk 'NR == 1 { if ($0 != "---") exit; next } $0 == "---" { exit } /^ *- "/ { sub(/^ *- "/, ""); sub(/" *$/, ""); print }' "$1"
}

body () {
  awk 'NR == 1 && $0 == "---" { fm = 1; next } fm { if ($0 == "---") fm = 0; next } { print }' "$1"
}

expand_braces () {
  case $1 in *[!A-Za-z0-9_./*{},-]*) echo "unsupported glob: $1" >&2; return 1 ;; esac
  (set -f; eval "printf '%s\n' $1")
}

strip_block () {
  awk -v b="$BEGIN" -v e="$END" '
    $0 == b { if (skip) exit 1; skip = 1; next }
    $0 == e { if (!skip) exit 1; skip = 0; next }
    !skip
    END { if (skip) exit 1 }' "$1"
}

new_stage () {
  local stage
  stage="$(mktemp -d)"
  chmod 755 "$stage"
  echo "$stage"
}

replace_dir () { # staged dest backup-root
  if [ -d "$2" ]; then
    if diff -rq "$1" "$2" >/dev/null; then rm -rf "$1"; return; fi
    mkdir -p "$3"
    mv "$2" "$3/$(basename "$2").$STAMP"
    echo "  previous version moved to $3/$(basename "$2").$STAMP"
  fi
  mkdir -p "$(dirname "$2")"
  mv "$1" "$2"
}

install_claude () {
  local backups="$CLAUDE_DIR/rules-backup" old stage
  # Claude Code loads rules/ recursively, so a backup left inside it is loaded as live rules.
  for old in "$CLAUDE_DIR"/rules/engineering.bak.*; do
    [ -d "$old" ] || continue
    mkdir -p "$backups"
    mv "$old" "$backups/"
    echo "  moved stray backup $old out of rules/"
  done
  stage="$(new_stage)"
  cp "$SRC"/*.md "$stage"/
  replace_dir "$stage" "$CLAUDE_DIR/rules/engineering" "$backups"
  echo "claude: $CLAUDE_DIR/rules/engineering"
}

# For agents without path-scoped global rules: always-on rules go inline, the rest are read on demand.
install_agents_md () { # agent config-dir instructions-file
  local rules="$2/engineering-rules" file=$3 kept="" stage tmp f paths

  if [ -f "$file" ]; then
    kept="$(strip_block "$file")" || { echo "$1: unbalanced $NAME markers in $file, fix it by hand" >&2; return 1; }
  fi

  stage="$(new_stage)"
  cp "$SRC"/*.md "$stage"/
  replace_dir "$stage" "$rules" "$2/rules-backup"

  tmp="$(mktemp)"
  {
    [ -z "$kept" ] || printf '%s\n\n' "$kept"
    printf '%s\n\n' "$BEGIN"
    for f in "$rules"/*.md; do
      [ -n "$(frontmatter_paths "$f")" ] || { body "$f"; echo; }
    done
    printf '## Conditional rules\n\n'
    printf 'Before reading or editing a file that matches a pattern below, read the listed rule file in full (once per session) and follow it.\n\n'
    for f in "$rules"/*.md; do
      paths="$(frontmatter_paths "$f")"
      [ -n "$paths" ] || continue
      printf -- '- `%s`: %s\n' "$f" "$(printf '%s\n' "$paths" | sed 's/.*/`&`/' | paste -sd ' ' -)"
    done
    printf '\n%s\n' "$END"
  } > "$tmp"

  if ! cmp -s "$tmp" "$file"; then
    if [ -f "$file" ]; then cp "$file" "$file.bak.$STAMP"; fi
    cat "$tmp" > "$file"
  fi
  rm "$tmp"
  echo "$1: $file (rule files in $rules)"
}

install_codex () {
  local file="$CODEX_DIR/AGENTS.md"
  # Codex reads only the override file when it is non-empty.
  if [ -s "$CODEX_DIR/AGENTS.override.md" ]; then file="$CODEX_DIR/AGENTS.override.md"; fi
  install_agents_md codex "$CODEX_DIR" "$file"
  if [ "$(wc -c < "$file")" -gt 32768 ]; then
    echo "  warning: $file exceeds Codex's default project_doc_max_bytes (32 KiB)"
  fi
}

install_opencode () {
  local file="$OPENCODE_DIR/AGENTS.md"
  if [ ! -f "$file" ] && [ -f "$HOME/.claude/CLAUDE.md" ]; then
    echo "  warning: OpenCode stops reading ~/.claude/CLAUDE.md once $file exists"
  fi
  install_agents_md opencode "$OPENCODE_DIR" "$file"
}

install_antigravity () {
  local dest="$GEMINI_DIR/config/plugins/$NAME" stage f paths globs p
  stage="$(new_stage)"
  mkdir "$stage/rules"
  printf '{\n  "name": "%s"\n}\n' "$NAME" > "$stage/plugin.json"
  for f in "$SRC"/*.md; do
    paths="$(frontmatter_paths "$f")"
    {
      if [ -z "$paths" ]; then
        printf -- '---\ntrigger: always_on\n---\n\n'
      else
        globs="$(printf '%s\n' "$paths" | while IFS= read -r p; do expand_braces "$p"; done | paste -sd , - | sed 's/,/, /g')"
        printf -- '---\ntrigger: glob\nglobs: "%s"\n---\n' "$globs"
      fi
      body "$f"
    } > "$stage/rules/$(basename "$f")"
  done
  replace_dir "$stage" "$dest" "$GEMINI_DIR/config/plugins-backup"
  echo "antigravity: $dest"
}

targets="$*"
if [ -z "$targets" ]; then
  for agent in $AGENTS; do
    if detected "$agent"; then targets="$targets $agent"; fi
  done
fi
[ -n "$targets" ] || { echo "No agent CLI detected. Pass one or more of: $AGENTS" >&2; exit 1; }

for agent in $targets; do
  case " $AGENTS " in
    *" $agent "*) ;;
    *) echo "Unknown agent: $agent (expected: $AGENTS)" >&2; exit 1 ;;
  esac
done

for agent in $targets; do "install_$agent"; done
