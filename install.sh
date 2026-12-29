#!/usr/bin/env bash
# Link every skill in this repo into ~/.claude/skills. Safe to rerun.
#
#   ./install.sh          link the skills; a different skill of the same name is
#                         moved to .backup-<time>/ first, never deleted
#   ./install.sh --check  only report, change nothing
set -euo pipefail

ROOT="$(cd "$(dirname "$0")" && pwd)"
DEST="${CLAUDE_SKILLS_DIR:-$HOME/.claude/skills}"
CHECK=0
case "${1:-}" in
  "") ;;
  --check) CHECK=1 ;;
  *) sed -n '2,6p' "$0"; exit 2 ;;
esac

backup="$DEST/.backup-$(date +%Y%m%d-%H%M%S)"
[ "$CHECK" = 1 ] || mkdir -p "$DEST"
for file in "$ROOT"/skills/*/SKILL.md; do
  dir=$(dirname "$file"); name=$(basename "$dir"); target="$DEST/$name"
  if [ "$(readlink "$target" 2>/dev/null || true)" = "$dir" ]; then echo "ok       $name"; continue; fi
  if [ "$CHECK" = 1 ]; then
    if [ -e "$target" ] || [ -L "$target" ]; then echo "other    $name (not from this repo)"; else echo "missing  $name"; fi
    continue
  fi
  if [ -e "$target" ] || [ -L "$target" ]; then
    mkdir -p "$backup"; mv "$target" "$backup/"; echo "backup   $name -> $backup/"
  fi
  ln -s "$dir" "$target"; echo "linked   $name"
done
for tool in git jq gh orca; do
  command -v "$tool" >/dev/null 2>&1 || echo "note     $tool not found; see the Needs column in README.md"
done
