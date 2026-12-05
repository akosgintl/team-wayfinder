## Team wayfinding operations

Used by `/team-wayfinder`, next to "Wayfinding operations".

- **Session's tracker identity**: `gh api user --jq '"@" + .login'`.
- **Check that a user exists**: `gh api users/<login> --silent` succeeds; a 404 means the tracker doesn't know them.
- **Read the Roster from the default branch on the remote**: `gh api repos/{owner}/{repo}/contents/docs/agents/roster.md --jq .content | base64 -d`. With no `ref`, the API reads the default branch; a 404 means the Roster is missing.
- **Set a ticket's Role**: pass `--label role:<slug>` beside `--label wayfinder:<type>` to `gh issue create`. On an existing issue, `gh issue edit <number> --add-label role:<slug>`, removing any other `role:` label in the same call with `--remove-label role:<old-slug>`, so the issue keeps exactly one.
