#!/usr/bin/env bash
# Tests for scripts/check.sh: runs it against each case in cases/ and compares.
# A case is a directory holding:
#   checks    the check names to run, one per line
#   status    the exit status check.sh must give
#   output    lines check.sh's output must contain, one per line
#   setup.sh  optional: run inside a fresh copy of base/ (a git repo) to make
#             the case's problem
# Usage: scripts/tests/check/run.sh [case...]   (VERBOSE=1 shows each output)
set -euo pipefail

HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CHECK="$(cd "$HERE/../.." && pwd)/check.sh"

cases=("$@")
if [ "${#cases[@]}" -eq 0 ]; then
  for dir in "$HERE"/cases/*/; do cases+=("$(basename "$dir")"); done
fi

failed=0
for name in "${cases[@]}"; do
  case_dir="$HERE/cases/$name"
  work="$(mktemp -d)"
  cp -R "$HERE/base/." "$work"
  (
    cd "$work"
    git init -q
    if [ -f "$case_dir/setup.sh" ]; then bash "$case_dir/setup.sh"; fi
    git add -A
  )
  mapfile -t checks < "$case_dir/checks"
  status=0
  out="$(CHECK_ROOT="$work" "$CHECK" "${checks[@]}" 2>&1)" || status=$?
  want_status="$(cat "$case_dir/status")"
  problems=()
  [ "$status" = "$want_status" ] || problems+=("exit status $status, want $want_status")
  while IFS= read -r line; do
    [ -z "$line" ] && continue
    grep -qF -- "$line" <<<"$out" || problems+=("output lacks: $line")
  done < "$case_dir/output"
  if [ "${#problems[@]}" -eq 0 ]; then
    echo "pass $name"
    if [ -n "${VERBOSE:-}" ]; then sed 's/^/  | /' <<<"$out"; fi
  else
    failed=1
    echo "FAIL $name"
    printf '  %s\n' "${problems[@]}"
    sed 's/^/  | /' <<<"$out"
  fi
  rm -rf "$work"
done
exit "$failed"
