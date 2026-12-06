#!/usr/bin/env bash
# Fast repo checks: no network, no eval spend. Run before committing.
#   scripts/check.sh               run every check
#   scripts/check.sh operations    run the named checks only
# CHECK_ROOT points it at another tree (the tests in scripts/tests/check/ do).
# Each check is a function check_<name> (dashes in <name> become underscores)
# that calls `problem` once per problem found; to add a check, write the
# function, add its name to CHECKS, and add a red case to scripts/tests/check/.
set -uo pipefail

ROOT="${CHECK_ROOT:-$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)}"
CHECKS=(operations syntax conflict-markers plugin)

problems=0
current=""
problem() {
  echo "FAIL $current: $*"
  problems=$((problems + 1))
}

# --- operations: SKILL.md, operations.md and every adapter agree -----------

SKILL_DIR=plugins/team-wayfinder/skills/team-wayfinder
SKILL_MD="$SKILL_DIR/SKILL.md"
OPERATIONS_MD="$SKILL_DIR/operations.md"
FIXTURE_ADAPTER=evals/fixtures/base/docs/agents/issue-tracker.md
# Double-quoted, capitalised phrases in SKILL.md that are not tracker
# operations: section names and terms. Every other one must be listed.
NOT_OPERATIONS=(
  "Wayfinding operations"
  "Team wayfinding operations"
  "Answers for"
  "Blocked"
  "Fog of war"
  "Out of scope"
)

# Operation names in operations.md: one `## <name>` heading each.
listed_operations() {
  sed -n 's/^## //p' "$ROOT/$OPERATIONS_MD"
}

# The input names on an operation's `Inputs:` line ("none" gives none).
operation_inputs() {
  awk -v name="$1" '
    /^## / { here = (substr($0, 4) == name); next }
    here && /^Inputs:/ {
      sub(/^Inputs:[ \t]*/, "")
      if ($0 == "none") exit
      n = split($0, parts, /,[ \t]*/)
      for (i = 1; i <= n; i++) print parts[i]
      exit
    }' "$ROOT/$OPERATIONS_MD"
}

# Capitalised double-quoted phrases in SKILL.md's body, outside code blocks.
skill_quoted_names() {
  awk '
    NR == 1 && /^---$/ { front = 1; next }
    front { if (/^---$/) front = 0; next }
    /^```/ { code = !code; next }
    !code' "$ROOT/$SKILL_MD" | grep -o '"[A-Z][^"]*"' | sed 's/^"//; s/"$//' | sort -u
}

# Lines of an adapter's "Team wayfinding operations" section, which ends at
# the next `#` or `##` heading.
team_section() {
  awk '
    /^## Team wayfinding operations[ \t]*$/ { here = 1; next }
    /^##? / { here = 0 }
    here' "$1"
}

# Operation names an adapter implements: its top-level `- **<name>**` bullets.
adapter_operations() {
  team_section "$1" | sed -n 's/^- \*\*\(.*\)\*\*.*/\1/p'
}

# An operation's text in an adapter: its bullet and the indented lines under it.
adapter_operation_text() {
  team_section "$1" | awk -v name="$2" '
    /^- / { here = (index($0, "- **" name "**") == 1) }
    here'
}

contains() {
  local needle="$1" item
  shift
  for item in "$@"; do [ "$item" = "$needle" ] && return 0; done
  return 1
}

check_operations() {
  local file
  for file in "$SKILL_MD" "$OPERATIONS_MD" "$FIXTURE_ADAPTER"; do
    if [ ! -f "$ROOT/$file" ]; then problem "$file is missing"; return; fi
  done
  local listed=() name
  mapfile -t listed < <(listed_operations)

  while IFS= read -r name; do
    contains "$name" "${NOT_OPERATIONS[@]}" && continue
    contains "$name" "${listed[@]}" ||
      problem "SKILL.md quotes \"$name\", which operations.md does not list (list it, or add it to NOT_OPERATIONS in scripts/check.sh if it is no operation)"
  done < <(skill_quoted_names)

  local adapters=("$FIXTURE_ADAPTER") adapter implemented text input
  for file in "$ROOT/$SKILL_DIR"/adapters/*.md; do
    [ -f "$file" ] && adapters+=("${file#"$ROOT/"}")
  done
  for adapter in "${adapters[@]}"; do
    mapfile -t implemented < <(adapter_operations "$ROOT/$adapter")
    for name in "${listed[@]}"; do
      if ! contains "$name" "${implemented[@]}"; then
        problem "$adapter does not implement \"$name\" (add a bullet starting \"- **$name**:\" under \"## Team wayfinding operations\")"
        continue
      fi
      text="$(adapter_operation_text "$ROOT/$adapter" "$name")"
      while IFS= read -r input; do
        [ -z "$input" ] && continue
        grep -qF -- "<$input>" <<<"$text" ||
          problem "$adapter: \"$name\" does not mention its input <$input>"
      done < <(operation_inputs "$name")
    done
    for name in "${implemented[@]}"; do
      contains "$name" "${listed[@]}" ||
        problem "$adapter implements \"$name\", which operations.md does not list"
    done
  done
}

# --- syntax: every shell script parses ------------------------------------

check_syntax() {
  local file err
  while IFS= read -r file; do
    err="$(bash -n "$ROOT/$file" 2>&1)" || problem "$file: ${err##*: }"
  done < <(cd "$ROOT" && find scripts evals -name '*.sh' -not -path 'evals/results/*' 2>/dev/null | sort)
}

# --- conflict-markers: no merge leftovers in tracked files -----------------

check_conflict_markers() {
  local hit
  while IFS= read -r hit; do
    problem "$hit: leftover conflict marker"
  done < <(git -C "$ROOT" grep -nE -e '^(<{7}|>{7})( |$)' | cut -d: -f1,2)
}

# --- plugin: the plugin manifest validates ---------------------------------

check_plugin() {
  local out
  if ! command -v claude >/dev/null; then
    problem "claude CLI not found; cannot run claude plugin validate"
    return
  fi
  out="$(cd "$ROOT" && claude plugin validate plugins/team-wayfinder 2>&1)" || {
    problem "claude plugin validate plugins/team-wayfinder failed:"
    sed 's/^/    /' <<<"$out" | grep -iE 'error|✘|invalid|fail' | head -20
  }
}

names=("$@")
[ "${#names[@]}" -eq 0 ] && names=("${CHECKS[@]}")
failed=0
for name in "${names[@]}"; do
  fn="check_${name//-/_}"
  if ! declare -F "$fn" >/dev/null; then
    echo "FAIL: no check named '$name' (checks: ${CHECKS[*]})"
    failed=1
    continue
  fi
  current="$name"
  problems=0
  "$fn"
  if [ "$problems" -eq 0 ]; then
    echo "ok $name"
  else
    failed=1
  fi
done
exit "$failed"
