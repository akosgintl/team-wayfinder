#!/usr/bin/env bash
# Run the team-wayfinder eval scenarios (see evals/README.md).
# Extra arguments are passed through, e.g.:
#   scripts/run-evals.sh --case roster-missing
#   scripts/run-evals.sh --case roster-missing --case roster-empty
#   scripts/run-evals.sh --tag session-start --runs 3
# Defaults, each overridden by the matching argument or environment variable:
#   --runs 1, --max-cost-usd $MAX_COST_USD (5), --judge-model $JUDGE_MODEL (sonnet).
set -euo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$REPO_ROOT"

if [ ! -d vendor/mattpocock-skills/.claude-plugin ]; then
  echo "vendor/mattpocock-skills is missing; run scripts/vendor-mattpocock-skills.sh first" >&2
  exit 1
fi

# With TMPDIR on a tmpfs (/tmp), the Bash sandbox sees the run workspace as a
# read-only file system. A temp dir on a regular disk avoids that.
export TMPDIR="${EVAL_TMPDIR:-$HOME/.cache/evaltmp}"
mkdir -p "$TMPDIR"

runs=1
max_cost="${MAX_COST_USD:-5}"
judge_model="${JUDGE_MODEL:-sonnet}"
cases=()
args=()
while [ $# -gt 0 ]; do
  case "$1" in
    --case) cases+=("$2"); shift 2 ;;
    --case=*) cases+=("${1#--case=}"); shift ;;
    --runs) runs="$2"; shift 2 ;;
    --runs=*) runs="${1#--runs=}"; shift ;;
    --max-cost-usd) max_cost="$2"; shift 2 ;;
    --max-cost-usd=*) max_cost="${1#--max-cost-usd=}"; shift ;;
    --judge-model) judge_model="$2"; shift 2 ;;
    --judge-model=*) judge_model="${1#--judge-model=}"; shift ;;
    *) args+=("$1"); shift ;;
  esac
done

# The target "." must come before the variadic --allow-tools flag, and any
# --tag or --json argument must come before it too, so they go first.
# Every run gets Bash, Write and Edit (a case's allowed_tools does not take a
# granted tool away; use disallowed_tools for that).
run_eval() {
  claude plugin eval . "$@" "${args[@]}" \
    --runs "$runs" --ablation none --no-publish --trust-plugin --scaffold \
    --max-cost-usd "$max_cost" --judge-model "$judge_model" \
    --allow-tools Bash Write Edit
}

# `claude plugin eval` keeps only the last --case, and its glob has no
# alternation, so each --case gets its own invocation (and its own cost
# ceiling). The exit status is the worst one.
if [ "${#cases[@]}" -eq 0 ]; then
  run_eval
else
  status=0
  for c in "${cases[@]}"; do
    rc=0
    run_eval --case "$c" || rc=$?
    if [ "$rc" -gt "$status" ]; then status=$rc; fi
  done
  exit "$status"
fi
