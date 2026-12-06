## Team wayfinding operations

Used by `/team-wayfinder`, next to "Wayfinding operations". Each operation's inputs appear as `<input>`: `<ticket>`, `<map>` and `<asking>` are issue numbers; `<person>`, `<user>` and `<assignee>` are tracker identities, `@<login>`. Commands take the login without its `@`.

- **Get the run's tracker identity**: `gh api user --jq '"@" + .login'`.
- **Check that a user exists**: `gh api users/<user> --silent` succeeds; a 404 means the tracker doesn't know `<user>`.
- **Check that a user is a person**: `gh api users/<user> --jq .type` prints `User`; `Bot` is not a person. When `gh api user` fails (for example under a GitHub App token), the run has no person.
- **Claim, then verify**: run each read fresh; another run may have written since.
  - Check: `gh issue view <ticket> --json state,assignees,labels` for state, Assignees and `role:` labels, and the blockers as in "Wayfinding operations".
  - Assign: `gh issue edit <ticket> --add-assignee @me`.
  - Verify: `gh issue view <ticket> --json assignees --jq '[.assignees[].login]'`; GitHub allows several Assignees, so a concurrent claim shows up as another login.
  - Remove yourself: `gh issue edit <ticket> --remove-assignee @me`.
- **Read a file from the default branch on the remote** (the Role catalogue `docs/agents/roles.md`, the Roster `docs/agents/roster.md`): `gh api repos/{owner}/{repo}/contents/<path> --jq .content | base64 -d`. With no `ref`, the API reads the default branch; a 404 means the file is absent there.
- **Read a ticket's `role:` labels**: `gh issue view <ticket> --json labels --jq '[.labels[].name | select(startswith("role:"))]'`.
- **Per-person Frontier**: list the map's open, unassigned sub-issues with their `role:` labels, in map order: `gh api repos/{owner}/{repo}/issues/<map>/sub_issues --paginate --jq '.[] | select(.state == "open" and (.assignees | length) == 0) | {number, title, roles: [.labels[].name | select(startswith("role:"))]}'`. Drop any with an open blocker (see "Frontier query" under "Wayfinding operations"): the rest is the Frontier. The person's Frontier is each of those with exactly one `role:` label, its slug in `<roles>`.
- **List a Role's open tickets**: `gh issue list --label role:<slug> --state open --limit 1000 --json number,title,url`. Without `--limit`, `gh` stops at 30.
- **Save a change to the Role catalogue or Roster**: commit the edit to `<file>` on a new branch and open a PR against the default branch; runs see it once it is merged.
- **Set a ticket's Role**: on a new issue, pass `--label role:<slug>` beside `--label wayfinder:<type>` to `gh issue create`. On an existing issue `<ticket>`, `gh issue edit <ticket> --remove-label role:<old-slug> --add-label role:<slug>`, in one call so the issue keeps exactly one `role:` label.
- **Assign a person**: `gh issue edit <ticket> --add-assignee <person>`, with `--remove-assignee <old-login>` in the same call for each Assignee it replaces, so the issue keeps one. Verify as in "Claim, then verify".
- **Unassign**: `gh issue edit <ticket> --remove-assignee <person>`. The issue stays open.
- **Comment on a ticket**: `gh issue comment <ticket> --body-file -`, with `<body>` on stdin.
- **Create a label**: `gh label create "<label>" --description "<description>" --force`. `--force` updates a label that already exists instead of failing.
- **Post an Ask**: `gh issue comment <ticket> --body "Ask: <mentions>. <question>"`.
- **Raise a Decision request**: `gh issue create --title "<question>" --body "## Question ..." --label wayfinder:<type> --label role:<slug>`, adding `--assignee <assignee>` when it goes to a person. Make the new issue `<request>` a sub-issue of `<map>`, then give `<asking>` the native blocked-by edge, both as in "Wayfinding operations" (e.g. `gh issue edit <asking> --add-blocked-by <request>`).
- **Detect Waiting**: `<ticket>` has an Assignee (`gh issue view <ticket> --json assignees`) and at least one open blocker (see "Count open blockers" in "Wayfinding operations"); name each open blocker.
- **List unanswered Asks**: `gh issue view <ticket> --json comments --jq '.comments[] | {author: .author.login, body}'`; each comment whose body starts with `Ask:` and has no later comment by a login it mentions, leaving out the Ask's own author: the asker's own comments never answer it.
