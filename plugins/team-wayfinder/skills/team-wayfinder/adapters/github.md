## Team wayfinding operations

Used by `/team-wayfinder`, next to "Wayfinding operations".

- **Session's tracker identity**: `gh api user --jq '"@" + .login'`.
- **Check that a user exists**: `gh api users/<login> --silent` succeeds; a 404 means the tracker doesn't know them.
- **Check that a user is a person**: `gh api users/<login> --jq .type` prints `User`; `Bot` is not a person. When `gh api user` fails (for example under a GitHub App token), the session runs as no person.
- **Claim, then verify**: run each read fresh; another session may have written since.
  - Check: `gh issue view <n> --json state,assignees,labels` for state, Assignees and `role:` labels, and the blockers as in "Wayfinding operations".
  - Assign: `gh issue edit <n> --add-assignee @me`.
  - Verify: `gh issue view <n> --json assignees --jq '[.assignees[].login]'`; GitHub allows several Assignees, so a concurrent claim shows up as another login.
  - Remove yourself: `gh issue edit <n> --remove-assignee @me`.
- **Read the Roster from the default branch on the remote**: `gh api repos/{owner}/{repo}/contents/docs/agents/roster.md --jq .content | base64 -d`. With no `ref`, the API reads the default branch; a 404 means the Roster is missing.
- **Read a ticket's `role:` labels**: `gh issue view <n> --json labels --jq '[.labels[].name | select(startswith("role:"))]'`.
- **Per-person Frontier query**: list the map's open, unassigned sub-issues with their `role:` labels, in map order: `gh api repos/{owner}/{repo}/issues/<map>/sub_issues --paginate --jq '.[] | select(.state == "open" and (.assignees | length) == 0) | {number, title, roles: [.labels[].name | select(startswith("role:"))]}'`. Drop any with an open blocker (see "Frontier query" under "Wayfinding operations"), then keep each ticket with exactly one `role:` label, with a slug in the person's Roles.
- **List a Role's open tickets**: `gh issue list --label role:<slug> --state open --limit 1000 --json number,title,url`. Without `--limit`, `gh` stops at 30.
- **Save a change to the Role catalogue or Roster**: commit the edit to `docs/agents/roles.md` or `docs/agents/roster.md` on a new branch and open a PR against the default branch; Sessions see it once it is merged. When the change adds a Role, also create its label: `gh label create role:<slug> --description "<display name>"`.
- **Set a ticket's Role**: pass `--label role:<slug>` beside `--label wayfinder:<type>` to `gh issue create`. On an existing issue, `gh issue edit <number> --add-label role:<slug>`, removing any other `role:` label in the same call with `--remove-label role:<old-slug>`, so the issue keeps exactly one.
- **Assign a person**: `gh issue edit <n> --add-assignee <login>`, with `--remove-assignee <old-login>` in the same call for each Assignee it replaces, so the issue keeps one. Verify as in "Claim, then verify".
- **Unassign**: `gh issue edit <n> --remove-assignee <login>`. The issue stays open.
- **Comment on a ticket**: `gh issue comment <n> --body-file -`, with the comment on stdin.
- **Change a ticket's Role**: `gh issue edit <n> --remove-label role:<old-slug> --add-label role:<new-slug>`, in one call so the issue keeps exactly one `role:` label.
- **Create a label**: `gh label create "<label>" --description "<description>" --force`. `--force` updates a label that already exists instead of failing.
- **Post an Ask**: `gh issue comment <n> --body "Ask: <mentions>. <question>"`, where `<mentions>` is `<display name>: @a, @b` for a Role or `@<login>` for a person.
- **Raise a Decision request**: `gh issue create --title "<question>" --body "## Question ..." --label wayfinder:<type> --label role:<slug>`, adding `--assignee <login>` when it goes to a person. Make it a sub-issue of the map, then give the asking ticket the native blocked-by edge, both as in "Wayfinding operations" (e.g. `gh issue edit <asking> --add-blocked-by <request>`).
- **Detect Waiting**: the ticket has an Assignee (`gh issue view <n> --json assignees`) and at least one open blocker (see "Count open blockers" in "Wayfinding operations").
- **List unanswered Asks**: `gh issue view <n> --json comments --jq '.comments[] | {author: .author.login, body}'`; each comment whose body starts with `Ask:` and has no later comment by any login it mentions.
