#!/usr/bin/env bash
# Plumbing for /council: start members, send round 2, close and count.
#
#   council.sh start <slug> --question <file> [--agents claude,codex,antigravity]
#                    [--repo <path>] [--base <ref> | --pr <n>] [--no-repo]
#   council.sh cross <run-dir>             send each cross-<letter>.md to its member
#   council.sh close <run-dir> A=<n> ...   record confirmed unique findings, reveal
#                                          who was who, remove the worktree
#   council.sh stats                       totals per agent and mode
#
# --agents takes Orca agent ids, each optionally with a model: codex:gpt-6.3-astra.
# Members get random letters, so whoever reads the reports does not know the vendor.
# Runs are kept in ${COUNCIL_HOME:-~/.council}/<date>-<slug>/.
set -euo pipefail

ORCA="${ORCA_CLI_COMMAND:-orca}"
HOME_DIR="${COUNCIL_HOME:-$HOME/.council}"
TEMPLATES="$(cd "$(dirname "$0")/../templates" && pwd)"

die() { echo "council: $*" >&2; exit 1; }
need() { command -v "$1" >/dev/null 2>&1 || die "$1 is required"; }

# render <template> <report-path> <body-file>
render() {
  local line
  while IFS= read -r line || [ -n "$line" ]; do
    if [ "$line" = "{{BODY}}" ]; then cat "$3"; else printf '%s\n' "${line//\{\{REPORT\}\}/$2}"; fi
  done <"$1"
}

start() {
  local slug="${1:-}"; [ -n "$slug" ] || die "start needs a slug"; shift
  case "$slug" in *[!a-z0-9-]*) die "slug: lowercase letters, digits and dashes only" ;; esac
  local question="" agents="claude,codex,antigravity" repo="" base="" pr="" norepo=0
  while [ $# -gt 0 ]; do
    case "$1" in
      --question) question="$2"; shift 2 ;;
      --agents) agents="$2"; shift 2 ;;
      --repo) repo="$2"; shift 2 ;;
      --base) base="$2"; shift 2 ;;
      --pr) pr="$2"; shift 2 ;;
      --no-repo) norepo=1; shift ;;
      *) die "unknown option: $1" ;;
    esac
  done
  [ -s "$question" ] || die "--question must name a non-empty file"
  [ -z "$base" ] || [ -z "$pr" ] || die "use --base or --pr, not both"

  case "$agents" in *,*) ;; *) die "a council needs at least 2 members" ;; esac

  local dir workspace=current sha="" root=""
  dir="$HOME_DIR/$(date +%Y%m%d-%H%M%S)-$slug"
  mkdir -p "$dir"
  cp "$question" "$dir/question.md"
  if [ -n "$pr" ]; then echo pr; else echo question; fi >"$dir/mode"

  if [ "$norepo" = 0 ]; then
    root=$(git -C "${repo:-.}" rev-parse --path-format=absolute --git-common-dir 2>/dev/null) \
      || die "not in a git repository: pass --repo <path> or --no-repo"
    root=$(dirname "$root")
    if [ -n "$pr" ]; then
      git -C "$root" fetch -q origin "pull/$pr/head"
      sha=$(git -C "$root" rev-parse FETCH_HEAD)
    else
      git -C "$root" fetch -q origin
      sha=$(git -C "$root" rev-parse --verify "${base:-origin/HEAD}^{commit}")
    fi
    # One shared worktree is enough: members only read.
    "$ORCA" worktree create --environment local --repo "path:$root" --name "council-$slug" \
      --base-branch "$sha" --setup skip --json >"$dir/worktree.json" \
      || die "could not create the worktree, see $dir/worktree.json"
    workspace=$(jq -r '.result.worktree.id // empty' "$dir/worktree.json")
    [ -n "$workspace" ] || die "no worktree id in $dir/worktree.json"
    printf '%s\n' "$root" >"$dir/root"
    printf '%s\n' "$sha" >"$dir/sha"
    workspace="id:$workspace"
  fi
  printf '%s\n' "$workspace" >"$dir/workspace"

  local run
  run=$("$ORCA" orchestration run-create --environment local --objective "council: $slug" --json \
    | tee "$dir/run.json" | jq -r '.result.run.id // .result.runId // .result.id // empty')
  [ -n "$run" ] || die "no run id in $dir/run.json"

  local n=0 agent letter model pids=""
  : >"$dir/members.tsv"
  for agent in $(printf '%s\n' "$agents" | tr ',' '\n' | awk 'BEGIN{srand('"$RANDOM"')}{print rand()"\t"$0}' | sort -n | cut -f2); do
    n=$((n + 1)); letter=$(echo ABCDEFGH | cut -c"$n")
    printf '%s\t%s\n' "$letter" "$agent" >>"$dir/members.tsv"
    mkdir -p "$dir/$letter"
    render "$TEMPLATES/round1.md" "$dir/$letter/report.md" "$dir/question.md" >"$dir/$letter/spec.md"
    model="${agent#*:}"; [ "$model" != "$agent" ] || model=""
    "$ORCA" orchestration worker-start --environment local --run "$run" --worktree "$workspace" \
      --agent "${agent%%:*}" ${model:+--model "$model"} --task-title "council $slug $letter" \
      --spec-file "$dir/$letter/spec.md" --json >"$dir/$letter/start.json" 2>"$dir/$letter/start.err" &
    pids="$pids $letter:$!"
  done

  local p failed=0
  echo "run dir: $dir"
  [ -z "$sha" ] || echo "commit:  $sha"
  for p in $pids; do
    letter="${p%%:*}"
    if wait "${p##*:}"; then
      jq -r '.result.dispatchId // empty' "$dir/$letter/start.json" >"$dir/$letter/dispatch"
    fi
    if [ -s "$dir/$letter/dispatch" ]; then echo "member $letter: started"
    else failed=$((failed + 1)); echo "member $letter: FAILED, see $dir/$letter/start.json and start.err"; fi
  done
  [ "$failed" = 0 ] || return 1
}

cross() {
  local dir="${1:-}" letter f failed=0
  [ -f "$dir/members.tsv" ] || die "not a council run: $dir"
  while IFS=$'\t' read -r letter _; do
    f="$dir/cross-$letter.md"
    [ -s "$f" ] || { echo "member $letter: no claims, skipped"; continue; }
    [ -s "$dir/$letter/dispatch" ] || { echo "member $letter: never started, skipped"; continue; }
    render "$TEMPLATES/round2.md" "$dir/$letter/cross-report.md" "$f" >"$dir/$letter/cross-spec.md"
    if "$ORCA" orchestration send --environment local --to "dispatch:$(cat "$dir/$letter/dispatch")" \
      --subject "council round 2 $letter" --body-file "$dir/$letter/cross-spec.md" --json \
      </dev/null >"$dir/$letter/cross.json" 2>"$dir/$letter/cross.err"; then echo "member $letter: sent"
    else failed=1; echo "member $letter: FAILED, see $dir/$letter/cross.json and cross.err"; fi
  done <"$dir/members.tsv"
  return "$failed"
}

close() {
  local dir="${1:-}"; [ -f "$dir/members.tsv" ] || die "not a council run: $dir"; shift
  local letter agent pair count
  for pair in "$@"; do
    case "$pair" in [A-Z]=*[!0-9]* | [A-Z]=) die "expected <letter>=<number>: $pair" ;; [A-Z]=*) ;; *) die "expected <letter>=<number>: $pair" ;; esac
  done
  if [ -f "$dir/closed" ]; then echo "already recorded"; else
    while IFS=$'\t' read -r letter agent; do
      count=-
      for pair in "$@"; do [ "${pair%%=*}" != "$letter" ] || count="${pair#*=}"; done
      printf '%s\t%s\t%s\t%s\n' "$(basename "$dir")" "$(cat "$dir/mode")" "$agent" "$count" >>"$HOME_DIR/log.tsv"
      echo "$letter = $agent, confirmed unique findings: $count"
    done <"$dir/members.tsv"
    touch "$dir/closed"
  fi

  [ -f "$dir/worktree.json" ] || return 0
  local path branch root sha
  path=$(jq -r '.result.worktree.path' "$dir/worktree.json")
  branch=$(jq -r '.result.worktree.branch' "$dir/worktree.json"); branch="${branch#refs/heads/}"
  root=$(cat "$dir/root"); sha=$(cat "$dir/sha")
  # Without --force Orca refuses when a member left changes behind.
  if [ -d "$path" ]; then
    "$ORCA" worktree rm --environment local --worktree "$(cat "$dir/workspace")" --json >"$dir/rm.json" 2>&1 \
      || { echo "worktree kept: $path (see $dir/rm.json)"; return 1; }
  fi
  # Delete the branch only when nobody committed to it.
  if [ "$(git -C "$root" rev-parse -q --verify "refs/heads/$branch" || true)" = "$sha" ]; then
    git -C "$root" branch -q -D "$branch"
  fi
  echo "worktree removed; reports stay in $dir"
}

stats() {
  [ -s "$HOME_DIR/log.tsv" ] || { echo "no closed councils yet"; return 0; }
  awk -F'\t' '{k=$2"\t"$3; runs[k]++; if ($4 != "-") sum[k]+=$4; if ($4+0 > 0) hit[k]++}
    END {print "mode\tagent\truns\truns_with_unique\tunique_findings"; for (k in runs) print k"\t"runs[k]"\t"hit[k]+0"\t"sum[k]+0 | "sort"}' "$HOME_DIR/log.tsv"
}

need jq; need git
cmd="${1:-}"; [ $# -eq 0 ] || shift
case "$cmd" in
  start | cross | close) command -v "$ORCA" >/dev/null 2>&1 || die "Orca CLI not found: $ORCA"; "$cmd" "$@" ;;
  stats) stats ;;
  *) sed -n '2,13p' "$0"; [ "$cmd" = --help ] || [ "$cmd" = -h ] || exit 2 ;;
esac
