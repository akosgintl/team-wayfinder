#!/usr/bin/env bash
# Run the team-wayfinder eval scenarios (see evals/README.md).
#
#   scripts/run-evals.sh                              # every group, one invocation per group
#   scripts/run-evals.sh --group claim --group setup  # only these groups
#   scripts/run-evals.sh --case roster-missing        # one invocation per --case
#   scripts/run-evals.sh --tag session-start          # one invocation for the tag(s)
#   scripts/run-evals.sh --confirm [--base main]      # changed cases, --runs 3, all runs must pass
#
# Each invocation of `claude plugin eval` gets its own cost ceiling, so a group
# or case that hits it can't starve the rest. Every mode ends with one summary:
# a table, then every case that didn't finish and every grader that was skipped
# or errored. The exit status is non-zero if any case failed or didn't finish,
# any grader was skipped or errored, or any invocation errored.
#
# Defaults, each overridden by the matching argument or environment variable:
#   --runs 1 (3 with --confirm), --max-cost-usd $MAX_COST_USD (5),
#   --judge-model $JUDGE_MODEL (sonnet), --base main.
# Other arguments (e.g. --keep-temp) are passed through to `claude plugin eval`.
set -euo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$REPO_ROOT"

die() { echo "run-evals: $*" >&2; exit 2; }

runs=""
max_cost="${MAX_COST_USD:-5}"
judge_model="${JUDGE_MODEL:-sonnet}"
confirm=0
base=main
cases=()
tags=()
groups=()
args=()
while [ $# -gt 0 ]; do
  case "$1" in
    --case) cases+=("$2"); shift 2 ;;
    --case=*) cases+=("${1#--case=}"); shift ;;
    --tag) tags+=("$2"); shift 2 ;;
    --tag=*) tags+=("${1#--tag=}"); shift ;;
    --group) groups+=("$2"); shift 2 ;;
    --group=*) groups+=("${1#--group=}"); shift ;;
    --confirm) confirm=1; shift ;;
    --base) base="$2"; shift 2 ;;
    --base=*) base="${1#--base=}"; shift ;;
    --runs) runs="$2"; shift 2 ;;
    --runs=*) runs="${1#--runs=}"; shift ;;
    --max-cost-usd) max_cost="$2"; shift 2 ;;
    --max-cost-usd=*) max_cost="${1#--max-cost-usd=}"; shift ;;
    --judge-model) judge_model="$2"; shift 2 ;;
    --judge-model=*) judge_model="${1#--judge-model=}"; shift ;;
    --json|--json=*) die "--json is set per invocation by this script; results are listed in the summary" ;;
    *) args+=("$1"); shift ;;
  esac
done

selections=0
[ "${#cases[@]}" -gt 0 ] && selections=$((selections + 1))
[ "${#tags[@]}" -gt 0 ] && selections=$((selections + 1))
[ "${#groups[@]}" -gt 0 ] && selections=$((selections + 1))
[ "$confirm" -eq 1 ] && selections=$((selections + 1))
[ "$selections" -le 1 ] || die "use only one of --case, --tag, --group and --confirm"
if [ -z "$runs" ]; then
  if [ "$confirm" -eq 1 ]; then runs=3; else runs=1; fi
fi

# Every eval group: a directory under evals/ that holds cases.
all_groups=()
for d in evals/*/; do
  g="$(basename "$d")"
  case "$g" in _lib|fixtures|results) continue ;; esac
  compgen -G "evals/$g/*/case.yaml" >/dev/null && all_groups+=("$g")
done

# Case dirs of a group, one per line, e.g. evals/claim/blocked.
group_cases() {
  local f
  for f in evals/"$1"/*/case.yaml; do dirname "$f"; done
}

# Case dirs whose name matches a `claude plugin eval --case` glob.
cases_matching() {
  local f
  for f in evals/*/*/case.yaml; do
    # shellcheck disable=SC2053  # the glob is the point
    [[ "$(basename "$(dirname "$f")")" == $1 ]] && dirname "$f"
  done
  return 0
}

# Case dirs carrying any of the given tags (`tags: [a, b]` in case.yaml).
cases_tagged() {
  local f t line
  for f in evals/*/*/case.yaml; do
    line="$(sed -n 's/^tags: *\[\(.*\)\].*/\1/p' "$f" | tr -d ' "'"'")"
    for t in "$@"; do
      if [[ ",$line," == *",$t,"* ]]; then dirname "$f"; break; fi
    done
  done
}

# --confirm: work out which cases changed relative to the base ref.
if [ "$confirm" -eq 1 ]; then
  git rev-parse --verify --quiet "$base^{commit}" >/dev/null || die "unknown base ref: $base"
  fork_point="$(git merge-base "$base" HEAD)"
  # Committed and uncommitted changes since the fork point, plus new files.
  mapfile -t changed < <({ git diff --name-only "$fork_point"; git ls-files --others --exclude-standard; } | sort -u)
  widening=()
  for p in "${changed[@]}"; do
    case "$p" in
      evals/_lib/*|evals/fixtures/*|plugins/team-wayfinder/*|scripts/run-evals.sh) widening+=("$p") ;;
    esac
  done
  if [ "${#widening[@]}" -gt 0 ]; then
    echo "Confirming every case: shared files changed since $base:"
    printf '  %s\n' "${widening[@]:0:10}"
    [ "${#widening[@]}" -le 10 ] || echo "  ... and $(( ${#widening[@]} - 10 )) more"
    for g in "${all_groups[@]}"; do mapfile -t -O "${#cases[@]}" cases < <(group_cases "$g" | xargs -n1 basename); done
  else
    declare -A seen=()
    for p in "${changed[@]}"; do
      [[ "$p" =~ ^evals/([^/]+)/([^/]+)/ ]] || continue
      dir="evals/${BASH_REMATCH[1]}/${BASH_REMATCH[2]}"
      [ -z "${seen[$dir]:-}" ] || continue
      seen[$dir]=1
      if [ -f "$dir/case.yaml" ]; then
        cases+=("${BASH_REMATCH[2]}")
      elif [ "${BASH_REMATCH[1]}" != fixtures ] && [ "${BASH_REMATCH[1]}" != _lib ]; then
        echo "Skipping $dir: changed, but it has no case.yaml (removed?)"
      fi
    done
    if [ "${#cases[@]}" -eq 0 ]; then
      echo "No eval cases changed since $base; nothing to confirm."
      exit 0
    fi
    echo "Confirming the cases changed since $base: ${cases[*]}"
  fi
fi

if [ ! -d vendor/mattpocock-skills/.claude-plugin ]; then
  echo "vendor/mattpocock-skills is missing; run scripts/vendor-mattpocock-skills.sh first" >&2
  exit 1
fi

# With TMPDIR on a tmpfs (/tmp), the Bash sandbox sees the run workspace as a
# read-only file system. A temp dir on a regular disk avoids that.
export TMPDIR="${EVAL_TMPDIR:-$HOME/.cache/evaltmp}"
mkdir -p "$TMPDIR"

out_dir="evals/results/run-evals-$(date -u +%Y-%m-%dT%H-%M-%SZ)"
mkdir -p "$out_dir"
manifest="$out_dir/manifest.tsv"
: > "$manifest"

# The target "." must come before the variadic --allow-tools flag, and any
# --tag, --case or --json argument must come before it too, so they go first.
# Every run gets Bash, Write and Edit (a case's allowed_tools does not take a
# granted tool away; use disallowed_tools for that).
run_eval() {
  claude plugin eval . "$@" "${args[@]}" \
    --runs "$runs" --ablation none --no-publish --trust-plugin --scaffold \
    --max-cost-usd "$max_cost" --judge-model "$judge_model" \
    --allow-tools Bash Write Edit
}

# One invocation: label, the case dirs it should report, then its selection
# arguments. Records the outcome in the manifest for the summary.
invoke() {
  local label="$1" expected="$2"; shift 2
  local json="$out_dir/$label.json" rc=0
  echo
  echo "=== $label: $(wc -w <<<"$expected") case(s), $runs run(s) each, ceiling \$$max_cost ==="
  run_eval --json "$json" "$@" || rc=$?
  printf '%s\t%s\t%s\t%s\n' "$label" "$rc" "$json" "$expected" >> "$manifest"
}

if [ "${#cases[@]}" -gt 0 ]; then
  # `claude plugin eval` keeps only the last --case, and its glob has no
  # alternation, so each --case gets its own invocation.
  unit=case
  for c in "${cases[@]}"; do
    invoke "$c" "$(cases_matching "$c" | xargs)" --case "$c"
  done
elif [ "${#tags[@]}" -gt 0 ]; then
  unit=tag
  tag_args=()
  for t in "${tags[@]}"; do tag_args+=(--tag "$t"); done
  label="$(IFS=+; echo "${tags[*]}")"
  invoke "$label" "$(cases_tagged "${tags[@]}" | xargs)" "${tag_args[@]}"
else
  # A group runs by its tag; every case in evals/<group>/ is expected to carry
  # it, and the summary lists any that didn't run.
  unit=group
  [ "${#groups[@]}" -gt 0 ] || groups=("${all_groups[@]}")
  for g in "${groups[@]}"; do
    [ -d "evals/$g" ] && compgen -G "evals/$g/*/case.yaml" >/dev/null || die "no eval group evals/$g"
  done
  for g in "${groups[@]}"; do
    invoke "$g" "$(group_cases "$g" | xargs)" --tag "$g"
  done
fi

echo
python3 - "$manifest" "$unit" "$runs" "$confirm" <<'PY'
import json, os, sys

manifest, unit, runs_expected, confirm = sys.argv[1], sys.argv[2], int(sys.argv[3]), sys.argv[4] == "1"

rows = []          # (label, passed, total, cost)
unfinished = []    # "case: reason"
graders_bad = []   # "case run N: grader (explanation)"
failed = []        # "case: k/n runs passed; failing graders"
invocation_errors = []
tallies = []       # (case, runs passed, runs expected, cost)

# A grader the cost ceiling skipped shows up as passed: false with the
# explanation "skipped: cost ceiling", so it would otherwise read as a failure.
def grader_problem(g):
    expl = (g.get("explanation") or "").strip()
    if g.get("error") or expl.lower().startswith("error"):
        return "errored (%s)" % (g.get("error") or expl)
    if g.get("skipped") or g.get("scored") is False or expl.lower().startswith("skipped"):
        return "did not run (%s)" % (expl or "skipped")
    return None

for line in open(manifest):
    label, rc, path, expected = line.rstrip("\n").split("\t")
    rc = int(rc)
    expected = expected.split()
    data = None
    if os.path.exists(path):
        try:
            data = json.load(open(path))
        except ValueError as e:
            invocation_errors.append("%s: unreadable %s (%s)" % (label, path, e))
    else:
        invocation_errors.append("%s: exited %d without writing %s" % (label, rc, path))
    results = {c["dir"]: c for c in (data or {}).get("cases", [])}
    if data and data.get("partial"):
        invocation_errors.append("%s: run reported as partial" % label)

    cost = (data or {}).get("costUsd") or 0.0
    passed = 0
    clean = True
    for d in sorted(set(expected) | set(results)):
        c = results.get(d)
        if c is None:
            unfinished.append("%s: no result" % d)
            tallies.append((d, 0, runs_expected, 0.0))
            clean = False
            continue
        runs = c.get("arms", {}).get("with", [])
        want = max(c.get("runsPerCase") or 0, runs_expected)
        ok_runs = 0
        failed_runs = 0
        case_cost = 0.0
        failing = set()
        for i, r in enumerate(runs, 1):
            case_cost += (r.get("costUsd") or 0) + (r.get("judgeCostUsd") or 0)
            cost += r.get("judgeCostUsd") or 0
            problems = [(g["name"], grader_problem(g)) for g in r.get("graders", [])]
            problems = [(n, p) for n, p in problems if p]
            for n, p in problems:
                graders_bad.append("%s run %d: %s %s" % (d, i, n, p))
            if r.get("skippedPaidGraders") and not problems:
                graders_bad.append("%s run %d: paid graders skipped" % (d, i))
            if r.get("error"):
                unfinished.append("%s run %d: %s" % (d, i, r["error"]))
                continue
            # A grader that didn't run is neither a pass nor a failure.
            really_failed = {g["name"] for g in r.get("graders", [])
                             if not g.get("passed") and not grader_problem(g)}
            failing |= really_failed
            if really_failed or (not r.get("passed") and not problems):
                failed_runs += 1
            elif not problems and not r.get("skippedPaidGraders"):
                ok_runs += 1
        if len(runs) < want:
            unfinished.append("%s: %d of %d runs finished" % (d, len(runs), want))
        tallies.append((d, ok_runs, want, case_cost))
        if ok_runs == want:
            passed += 1
        else:
            clean = False
        if failed_runs:
            failed.append("%s: %d/%d runs failed%s" % (
                d, failed_runs, want, "; failing: " + ", ".join(sorted(failing)) if failing else ""))
    if rc != 0 and clean and data is not None and not data.get("partial"):
        invocation_errors.append("%s: exited %d although every case passed" % (label, rc))
    rows.append((label, passed, len(set(expected) | set(results)), cost))

def section(title, items):
    if items:
        print("\n%s:" % title)
        for i in items:
            print("  " + i)

print("=== Summary ===")
if confirm:
    w = max([len(t[0]) for t in tallies] + [4])
    print("%-*s  %-6s  %s" % (w, "case", "runs", "cost"))
    for d, ok, want, c in tallies:
        print("%-*s  %-6s  $%.2f" % (w, d, "%d/%d" % (ok, want), c))
tp, tt, tc = sum(r[1] for r in rows), sum(r[2] for r in rows), sum(r[3] for r in rows)
if confirm:
    print("\n%d/%d cases passed every run; cost $%.2f" % (tp, tt, tc))
else:
    w = max([len(r[0]) for r in rows] + [len(unit), 5])
    print("%-*s  %-7s  %s" % (w, unit, "passed", "cost"))
    for label, p, t, c in rows:
        print("%-*s  %-7s  $%.2f" % (w, label, "%d/%d" % (p, t), c))
    print("%-*s  %-7s  $%.2f" % (w, "total", "%d/%d" % (tp, tt), tc))
if runs_expected > 1:
    print("(a case passes only if all %d of its runs passed)" % runs_expected)

section("Failed", failed)
section("Did not finish", unfinished)
section("Graders skipped or errored", graders_bad)
section("Invocation errors", invocation_errors)

bad = failed or unfinished or graders_bad or invocation_errors
print("\nResult: %s" % ("FAIL" if bad else "PASS"), end="")
print(" (incomplete: some cases or graders did not run)" if (unfinished or graders_bad or invocation_errors) else "")
print("Results: %s" % os.path.dirname(manifest))
sys.exit(1 if bad else 0)
PY
