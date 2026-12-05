## Team wayfinding operations

Used by `/team-wayfinder`, next to "Wayfinding operations".

- **Session's tracker identity**: `gh api user --jq '"@" + .login'`.
- **Check that a user exists**: `gh api users/<login> --silent` succeeds; a 404 means the tracker doesn't know them.
- **Read the Roster from the default branch on the remote**: `gh api repos/{owner}/{repo}/contents/docs/agents/roster.md --jq .content | base64 -d`. With no `ref`, the API reads the default branch; a 404 means the Roster is missing.
- **Read a ticket's `role:` labels**: `gh issue view <n> --json labels --jq '[.labels[].name | select(startswith("role:"))]'`.
- **Per-person Frontier query**: list the map's open, unassigned sub-issues with their `role:` labels, in map order: `gh api repos/{owner}/{repo}/issues/<map>/sub_issues --paginate --jq '.[] | select(.state == "open" and (.assignees | length) == 0) | {number, title, roles: [.labels[].name | select(startswith("role:"))]}'`. Drop any with an open blocker (see "Frontier query" under "Wayfinding operations"), then keep each ticket with exactly one `role:` label, with a slug in the person's Roles.
