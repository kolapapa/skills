#!/usr/bin/env bash
# Link every skill in this repo into the folders your agents read. Safe to rerun.
#
#   ./install.sh                 ~/.agents/skills, plus ~/.claude/skills when
#                                Claude Code is present
#   ./install.sh --dir <folder>  also link into this folder (repeatable)
#   ./install.sh --check         only report, change nothing
#
# A different skill of the same name is moved to <folder>-backup-<time>/ first.
set -euo pipefail

ROOT="$(cd "$(dirname "$0")" && pwd)"
CHECK=0
DIRS=("$HOME/.agents/skills")
[ ! -d "$HOME/.claude" ] || DIRS+=("$HOME/.claude/skills")
while [ $# -gt 0 ]; do
  case "$1" in
    --check) CHECK=1; shift ;;
    --dir) [ -n "${2:-}" ] || { echo "--dir needs a folder" >&2; exit 2; }; DIRS+=("${2%/}"); shift 2 ;;
    *) sed -n '2,9p' "$0"; exit 2 ;;
  esac
done

for dest in "${DIRS[@]}"; do
  echo "$dest"
  [ "$CHECK" = 1 ] || mkdir -p "$dest"
  backup="$dest-backup-$(date +%Y%m%d-%H%M%S)"
  for file in "$ROOT"/skills/*/SKILL.md; do
    dir=$(dirname "$file"); name=$(basename "$dir"); target="$dest/$name"
    if [ -e "$target" ] && [ "$(cd "$target" && pwd -P)" = "$(cd "$dir" && pwd -P)" ]; then echo "  ok       $name"; continue; fi
    if [ "$CHECK" = 1 ]; then
      if [ -e "$target" ] || [ -L "$target" ]; then echo "  other    $name (not from this repo)"; else echo "  missing  $name"; fi
      continue
    fi
    if [ -e "$target" ] || [ -L "$target" ]; then
      mkdir -p "$backup"; mv "$target" "$backup/"; echo "  backup   $name -> $backup/"
    fi
    ln -s "$dir" "$target"; echo "  linked   $name"
  done
done
echo "Each skill's requirements are in README.md. Start a new agent session to load them."
