## Team wayfinding operations

Used by `/team-wayfinder`, next to "Wayfinding operations".

- **Session's tracker identity**: `gh api user --jq '"@" + .login'`.
- **Check that a user exists**: `gh api users/<login> --silent` succeeds; a 404 means the tracker doesn't know them.
- **Read the Roster from the default branch on the remote**: `gh api repos/{owner}/{repo}/contents/docs/agents/roster.md --jq .content | base64 -d`. With no `ref`, the API reads the default branch; a 404 means the Roster is missing.
- **Create a label**: `gh label create "<label>" --description "<description>" --force`. `--force` updates a label that already exists instead of failing.
