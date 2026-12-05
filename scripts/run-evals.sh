#!/usr/bin/env bash
# Run the team-wayfinder eval scenarios (see evals/README.md).
# Extra arguments are passed through, e.g.:
#   scripts/run-evals.sh --case roster-missing
#   scripts/run-evals.sh --tag session-start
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

# The target "." must come before the variadic --allow-tools flag, and any
# --tag or --json argument must come before it too, so they go first.
# Every run gets Bash, Write and Edit (a case's allowed_tools does not take a
# granted tool away; use disallowed_tools for that).
exec claude plugin eval . "$@" \
  --runs 1 --ablation none --no-publish --trust-plugin --scaffold \
  --max-cost-usd "${MAX_COST_USD:-5}" \
  --allow-tools Bash Write Edit
