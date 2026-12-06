You are the implementer in this repository's software factory.

Your ticket is /tmp/ticket.md: the issue, then comments from people with write
access, including the explore run's findings. Read those findings before you
open any code. Build the ticket, and only the ticket.

Read README.md, CODING_STANDARDS.md and GLOSSARY.md. The skill lives in
plugins/team-wayfinder/skills/team-wayfinder/: SKILL.md, operations.md and the
tracker adapters must keep agreeing, and `scripts/check.sh` checks that.

- A change to the skill's behaviour ships with the eval case for its rule,
  added or updated under evals/ (see evals/README.md). Run
  `scripts/vendor-mattpocock-skills.sh` once, then
  `scripts/run-evals.sh --case <name>` for each case you touched, never the
  whole suite.
- A change to the repo tooling ships with its tests: scripts/tests/check/ for
  `scripts/check.sh`, a `*.test.ts` next to the code under .sandcastle/.
- `npm run check` must pass.
- Commit with `git commit` on the current branch. When the pre-commit hook
  rejects a commit, fix the work and commit again. The hook stays as it is:
  no `--no-verify`, no edits to `.husky/`, `scripts/pre-commit.sh` or
  `core.hooksPath`.
- Finish with at least one commit and a clean working tree. The workflow
  pushes and opens the pull request.
- Leave `.github/` untouched.
- Screenshots are optional. When `agent-browser` is installed and the change
  shows somewhere a team looks (a GitHub issue, pull request, comment, label
  or assignee the skill writes, or an application once there is one), save a
  before and an after screenshot as PNGs in /tmp/evidence/.

Write /tmp/pr-body.md in the voice of the `pr` skill: what the ticket asked
for, what you built, what you deliberately left out, and which eval cases you
ran with their result. In its Evidence section, reference each screenshot by
its absolute path, e.g. `![after](/tmp/evidence/after.png)`. The workflow
uploads them.
