## Team wayfinding operations

Used by `/team-wayfinder`, next to "Wayfinding operations".

- **Session's tracker identity**: `gh api user --jq '"@" + .login'`.
- **Check that a user exists**: `gh api users/<login> --silent` succeeds; a 404 means the tracker doesn't know them.
- **Read the Roster from the default branch on the remote**: `gh api repos/{owner}/{repo}/contents/docs/agents/roster.md --jq .content | base64 -d`. With no `ref`, the API reads the default branch; a 404 means the Roster is missing.
- **Read a ticket's `role:` labels**: `gh issue view <n> --json labels --jq '[.labels[].name | select(startswith("role:"))]'`.
- **Per-person Frontier query**: list the map's open, unassigned sub-issues with their `role:` labels, in map order: `gh api repos/{owner}/{repo}/issues/<map>/sub_issues --paginate --jq '.[] | select(.state == "open" and (.assignees | length) == 0) | {number, title, roles: [.labels[].name | select(startswith("role:"))]}'`. Drop any with an open blocker (see "Frontier query" under "Wayfinding operations"), then keep each ticket with exactly one `role:` label, with a slug in the person's Roles.
- **List a Role's open tickets**: `gh issue list --label role:<slug> --state open --json number,title,url`.
- **Save a change to the Role catalogue or Roster**: commit the edit to `docs/agents/roles.md` or `docs/agents/roster.md` on a new branch and open a PR against the default branch; Sessions see it once it is merged. When the change adds a Role, also create its label: `gh label create role:<slug> --description "<display name>"`.
- **Set a ticket's Role**: pass `--label role:<slug>` beside `--label wayfinder:<type>` to `gh issue create`. On an existing issue, `gh issue edit <number> --add-label role:<slug>`, removing any other `role:` label in the same call with `--remove-label role:<old-slug>`, so the issue keeps exactly one.
- **Create a label**: `gh label create "<label>" --description "<description>" --force`. `--force` updates a label that already exists instead of failing.
