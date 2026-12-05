## Team wayfinding operations

Used by `/team-wayfinder`, next to "Wayfinding operations".

- **Session's tracker identity**: `gh api user --jq '"@" + .login'`.
- **Check that a user exists**: `gh api users/<login> --silent` succeeds; a 404 means the tracker doesn't know them.
- **Read the Roster from the default branch on the remote**: `gh api repos/{owner}/{repo}/contents/docs/agents/roster.md --jq .content | base64 -d`. With no `ref`, the API reads the default branch; a 404 means the Roster is missing.
- **List a Role's open tickets**: `gh issue list --label role:<slug> --state open --json number,title,url`.
- **Save a change to the Role catalogue or Roster**: commit the edit to `docs/agents/roles.md` or `docs/agents/roster.md` on a new branch and open a PR against the default branch; Sessions see it once it is merged. When the change adds a Role, also create its label: `gh label create role:<slug> --description "<display name>"`.
