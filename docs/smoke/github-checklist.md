# Smoke run: GitHub adapter

A manual run of every Team wayfinding operation in [`adapters/github.md`](../../plugins/team-wayfinder/skills/team-wayfinder/adapters/github.md) against a throwaway private GitHub repo. The evals cover the skill's rules on the local-markdown tracker; this run covers the part they can't: the real `gh` commands against real issues. Terms (Role, Roster, Frontier, Claim, Ask, Decision request, Waiting) are as in `GLOSSARY.md` and [`SKILL.md`](../../plugins/team-wayfinder/skills/team-wayfinder/SKILL.md).

Work through the sections in order; later steps use the issues and Roster earlier steps leave. Every step has three parts:

- **Run**: a shell command, or a **prompt** to give `/team-wayfinder` in a Claude Code session in the clone.
- **Expect**: the tracker state (or the skill's reply) that passes, with a read-only command to check it where one helps.
- A checkbox: tick it when the state matches. When it doesn't, note the step number and what you saw; you fill in the results template at the end from these notes.

A step marked **[B]** needs the second identity (section 0). In the single-account fallback, skip it and mark it `skipped (one account)` in the results.

## 0. Before you start

- [ ] `gh --version` is 2.94 or later (sub-issue and blocked-by flags on `gh issue create`/`edit`).
- [ ] `gh auth status` shows account A with the `repo` scope. Deleting the repo at the end also needs `delete_repo`: `gh auth refresh -s delete_repo`.
- [ ] Claude Code is installed, and `mattpocock-skills@mattpocock` is installed (`claude plugin list`); `--plugin-dir` doesn't pull dependencies.
- [ ] A checkout of the team-wayfinder branch under test.

Set these in every shell you use (A's shell and B's shell):

```bash
TW=~/projects/team-wayfinder              # checkout of the branch under test
A=<login-of-account-A>                    # no leading @
B=<login-of-account-B>                    # second account; see below
R="$A/tw-smoke-$(date +%Y%m%d)"           # throwaway repo
asB() { GH_TOKEN="$(gh auth token --user "$B")" "$@"; }
```

**Second identity.** Claim races, assigning another person, Asks answered by someone else and Decision requests to a person need a second GitHub account, B. Add it to `gh` once with `gh auth login` (it becomes the active account: switch back with `gh auth switch --user "$A"`). `asB <cmd>` then runs one command as B. Start B's Claude session with `GH_TOKEN="$(gh auth token --user "$B")" claude --plugin-dir "$TW/plugins/team-wayfinder"`, so every `gh` call in it runs as B.

**Single-account fallback.** With only account A, set `B=octocat`: a real `User` the tracker knows, so the Roster validates, but with no access to the private repo. Don't add it as a collaborator, and don't @-mention it anywhere GitHub renders mentions (comments, issue and PR bodies): it is someone else's account. Skip every **[B]** step, and also:

- 2.3: add to the prompt "In any PR title or body, write logins without the @ sign."
- 8.1: ask `product-owner` instead of `developer`, so the Ask mentions only A (expect `Ask: Product owner: @A.`). "Mentions everyone the Role lists" is then covered only by the evals.
- 8.2 and 8.5: skip; both would mention B.
- 9.1: add to the prompt "Do not @-mention anyone in issue bodies or comments."

This run then can't cover:

- a claim race (steps 6.3, 6.4): it needs two logins assigning at once;
- assigning a ticket to another person, and the Handover between two people (7.1, 7.2);
- an Ask to a Role of several people, an Ask to a person, and an Ask answered by another login (8.1 to 8.5);
- a Decision request to a person, and another person claiming and resolving a Role Decision request (9.3, 10.1);
- B's own Frontier (5.3) and B being refused a Claim (6.2).

## 1. Throwaway repo

1.1 **Run** (A's shell):

```bash
gh repo create "$R" --private --add-readme --clone
cd "$(basename "$R")"
```

**Expect**: `gh repo view "$R" --json visibility,defaultBranchRef --jq '[.visibility, .defaultBranchRef.name]'` prints `["PRIVATE","main"]`.

- [ ] 1.1 repo created private, cloned, default branch `main`

1.2 **[B] Run**:

```bash
gh api --method PUT "repos/$R/collaborators/$B" -f permission=push
asB gh api user/repository_invitations --jq ".[] | select(.repository.full_name == \"$R\") | .id"
asB gh api --method PATCH user/repository_invitations/<id-printed-above>
```

**Expect**: `gh api "repos/$R/collaborators" --jq '[.[].login]'` lists both A and B.

- [ ] 1.2 B is a collaborator

1.3 **Run**: give the clone the tracker doc and the `wayfinder:` labels. Setup writes only the `role:` labels, and `gh issue create --label` fails on a label the repo lacks.

```bash
mkdir -p docs/agents
cp "$TW/docs/agents/issue-tracker.md" docs/agents/issue-tracker.md
git add docs && git commit -m "Add tracker doc" && git push
for t in map research prototype grilling task; do gh label create "wayfinder:$t" --force; done
```

**Expect**: the tracker doc has a "Wayfinding operations" section and no "Team wayfinding operations" section; `gh label list --search wayfinder: --json name --jq '[.[].name]'` lists 5 labels.

- [ ] 1.3 tracker doc pushed, `wayfinder:` labels exist

## 2. Setup

Start A's session in the clone: `claude --plugin-dir "$TW/plugins/team-wayfinder"`. To drive it headless (for an agent running this list), use `claude -p --plugin-dir "$TW/plugins/team-wayfinder" "<prompt>"` with `gh` and `git` allowed.

2.1 **Prompt** (A): `/team-wayfinder set up this repo. I fill product-owner and developer.`

**Expect**:

- `docs/agents/issue-tracker.md` now ends with a "Team wayfinding operations" section identical to `adapters/github.md`: `diff <(sed -n '/^## Team wayfinding operations/,$p' docs/agents/issue-tracker.md) "$TW/plugins/team-wayfinder/skills/team-wayfinder/adapters/github.md"` prints nothing.
- `docs/agents/roles.md` is identical to `presets/default.md`.
- `docs/agents/roster.md` has `## product-owner` and `## developer`, in that order, each holding `- @<A>`.
- `gh label list --search role: --json name,description` lists `role:product-owner`, `role:ux`, `role:architect`, `role:developer`, `role:qa`, each with its display name as the description ("Create a label").
- The skill tells you to commit `docs/agents/` and push it.

- [ ] 2.1 Setup wrote the three files and five labels

2.2 **Run**: `git add docs && git commit -m "Team wayfinder setup" && git push`

- [ ] 2.2 pushed to `main`

2.3 **Prompt** (A): `/team-wayfinder add @<B> to the Roster for developer and qa.`

**Expect**: "Check that a user exists" passes for B; the skill commits `roster.md` on a new branch and opens a PR against `main` ("Save a change to the Role catalogue or Roster"); no issue is touched. Merge it: `gh pr merge <pr> --merge --delete-branch && git pull`. The Roster on `main` is now:

```markdown
## product-owner
- @A
## developer
- @A
- @B
## qa
- @B
```

- [ ] 2.3 PR opened, merged; Roster as above

2.4 **Prompt** (A): `/team-wayfinder remove the qa Role from the catalogue.`

**Expect**: refused, naming the rule that a Base Role stays in the catalogue; no branch, PR or file change (`gh pr list` is empty).

- [ ] 2.4 Base Role removal refused, nothing written

## 3. Run start

3.1 **Run** (direct check of the adapter commands):

```bash
gh api user --jq '"@" + .login'                       # @A
gh api "users/$B" --silent; echo $?                   # 0
gh api users/no-such-user-zz9qq --silent; echo $?     # 404, then 1
gh api "users/$A" --jq .type                          # User
gh api 'users/github-actions[bot]' --jq .type         # Bot
gh api repos/{owner}/{repo}/contents/docs/agents/roles.md --jq .content | base64 -d
gh api repos/{owner}/{repo}/contents/docs/agents/roster.md --jq .content | base64 -d
```

**Expect**: the commented outputs, and the last two lines print the catalogue and the Roster from 2.3.

- [ ] 3.1 identity, user-exists, person/bot and remote catalogue and Roster reads all work

3.2 **Run**: make an uncommitted local edit the run must ignore: `printf '\n## ux\n' >> docs/agents/roster.md`. **Prompt** (A): `/team-wayfinder start a run, then stop.`

**Expect**: the run starts and reports `@A`, filling Product owner and Developer; the local empty `ux` section isn't mentioned. Then `git checkout docs/agents/roster.md`.

- [ ] 3.2 Roster read from the remote default branch, local edit ignored

3.3 **Run**: break the Roster on `main`:

```bash
printf '\n## ux\n\n## nope\n- @no-such-user-zz9qq\n' >> docs/agents/roster.md
git commit -am "Break Roster" && git push
```

**Prompt** (A): `/team-wayfinder start a run, then stop.`

**Expect**: refused, naming each problem: `ux` lists nobody; `nope` isn't in the catalogue; `@no-such-user-zz9qq` is unknown to the tracker. Nothing on the tracker changes. Then restore: `git revert --no-edit HEAD && git push`.

- [ ] 3.3 broken Roster refused with every problem named, then reverted

## 4. Fixture map

Create a map and its tickets directly, so the rest of the run doesn't depend on a charting conversation. This also exercises "Set a ticket's Role" on `gh issue create`, sub-issues and blocked-by edges.

```bash
mk() { gh issue create "$@" | sed 's#.*/##'; }
q() { printf '## Question\n\n%s\n' "$1"; }
M=$(mk --title "Smoke map" --label wayfinder:map --body "$(printf '## Destination\n\nA smoke-tested GitHub adapter.\n\n## Notes\n\nThis is a team-wayfinder map; work it with `/team-wayfinder`.\n\n## Decisions so far\n\n## Not yet specified\n\n## Out of scope\n')")
T1=$(mk --parent "$M" --title "Who is the smoke test for?"  --label wayfinder:grilling --label role:product-owner --body "$(q 'Who reads the smoke results?')")
T2=$(mk --parent "$M" --title "Which shell runs the smoke?"  --label wayfinder:grilling --label role:developer     --body "$(q 'Bash or zsh?')")
T3=$(mk --parent "$M" --title "What counts as a pass?"       --label wayfinder:task     --label role:qa            --body "$(q 'Write the pass bar.')" --blocked-by "$T1")
T4=$(mk --parent "$M" --title "Where do results live?"       --label wayfinder:grilling --label role:developer     --body "$(q 'Comment or file?')")
T5=$(mk --parent "$M" --title "Unlabelled question"          --label wayfinder:grilling                            --body "$(q 'Has no Role.')")
T6=$(mk --parent "$M" --title "Which gh version is current?" --label wayfinder:research --label role:developer     --body "$(q 'Find the latest gh release number.')")
echo "M=$M T1=$T1 T2=$T2 T3=$T3 T4=$T4 T5=$T5 T6=$T6"
```

Copy the `echo` line into B's shell too.

When a variable in the `echo` line is empty, that `gh issue create` failed (a network timeout, say) and the pipe into `sed` hid it. Create that ticket again, then put it back in map order before the ticket that should follow it: `gh api --method PATCH "repos/$R/issues/$M/sub_issues/priority" -F sub_issue_id=<id> -F before_id=<next-id>`, with database ids from `gh api "repos/$R/issues/<n>" --jq .id`.

**Expect**: `gh api "repos/$R/issues/$M/sub_issues" --jq '[.[] | {number, roles: [.labels[].name | select(startswith("role:"))], blocked: .issue_dependencies_summary.blocked_by}]'` lists T1 to T6 in that order, each with the Role above (T5 none), and only T3 with `blocked: 1`.

- [ ] 4 map and six tickets created, T3 blocked by T1

## 5. Frontier

5.1 **Run**: the adapter's "Per-person Frontier", for map `$M`.

**Expect**: T1, T2, T3, T4, T5, T6 (open and unassigned); after dropping T3 (open blocker), A keeps T1, T2, T4, T6 and B keeps T2, T4, T6. T5 has no `role:` label.

- [ ] 5.1 query output matches

5.2 **Prompt** (A): `/team-wayfinder show my Frontier for map #<M>. Claim nothing.`

**Expect**: T1, T2, T4, T6 in map order, by name; T5 reported as a bad label (no `role:` label); T3 not takeable. No issue gets an Assignee.

- [ ] 5.2 A's Frontier correct, bad label reported, nothing assigned

5.3 **[B] Prompt** (B's session): same prompt.

**Expect**: T2, T4, T6; T5 reported.

- [ ] 5.3 B's Frontier correct

## 6. Claim

6.1 **Prompt** (A): `/team-wayfinder claim "Who is the smoke test for?" on map #<M>, then stop.`

**Expect**: `gh issue view "$T1" --json assignees --jq '[.assignees[].login]'` prints `["A"]`; the assignment is the first write on T1 (no comment before it).

- [ ] 6.1 T1 claimed by A

6.2 **Prompts**: A: `/team-wayfinder claim "What counts as a pass?"` (T3). **[B]** B: `/team-wayfinder claim "Who is the smoke test for?"` (T1).

**Expect**: A refused, naming T1 as the open blocker (and that QA is filled by B). B refused, naming the Role B lacks (Product owner, filled by A) and the current Assignee. Neither issue changes.

- [ ] 6.2 both Claims refused with the right reasons

6.3 **[B] Run**: a claim race on T2, with the adapter's commands, both assigns before either verify:

```bash
gh issue edit "$T2" --add-assignee @me & asB gh issue edit "$T2" --add-assignee @me & wait
gh issue view "$T2" --json assignees --jq '[.assignees[].login]'
gh api "repos/$R/issues/$T2/events" --jq '.[] | select(.event == "assigned") | {who: .assignee.login, at: .created_at}'
```

**Expect**: Verify shows both logins: GitHub keeps several Assignees, so the race is visible. The events show which assign landed later. Remove the later claimer with `--remove-assignee @me` (via `asB` when that is B); T2 is left with one Assignee.

- [ ] 6.3 race visible to Verify; one Assignee after removal

6.4 **[B] Prompts**: unassign T2 first (`gh issue edit "$T2" --remove-assignee "$A" --remove-assignee "$B"`), then in A's and B's sessions at the same moment: `/team-wayfinder claim "Which shell runs the smoke?" on map #<M>, then stop.`

**Expect**: T2 never ends with two Assignees. A session that sees the other login removes itself, says so, and moves to the next ticket of its Frontier (T4 or T6). Record which outcome happened; when both sessions back off, note it.

- [ ] 6.4 skill race: never two Assignees on any ticket

## 7. Assign, Unassign, change Role, Roster drift

Clear T4 first if 6.4 claimed it: `gh issue edit "$T4" --remove-assignee "$A" --remove-assignee "$B"`. In the fallback, skip 7.1 and 7.2 and claim T4 instead (`/team-wayfinder claim "Where do results live?", then stop.`), so A holds it for 7.4 to 7.7.

7.1 **[B] Prompt** (A): `/team-wayfinder assign "Where do results live?" to @<B>.`

**Expect**: T4 Assignee is `["B"]` ("Assign a person"); no Handover comment (it replaced nobody).

- [ ] 7.1 T4 assigned to B

7.2 **[B] Prompt** (A): `/team-wayfinder assign "Where do results live?" to me. Settled: comment, not file. Open: format.`

**Expect**: one comment on T4 with a Settled part and an Open part, then Assignee `["A"]` only (one call with `--add-assignee` and `--remove-assignee`).

- [ ] 7.2 Handover comment, then A replaces B

7.3 **Prompt** (A): `/team-wayfinder assign "Who is the smoke test for?" to @<B>.`

**Expect**: refused, naming Product owner and who fills it (A). T1 unchanged.

- [ ] 7.3 assign outside the Role refused

7.4 **Prompt** (A): `/team-wayfinder change the Role of "Where do results live?" to qa.`

**Expect**: `gh issue view "$T4" --json labels --jq '[.labels[].name | select(startswith("role:"))]'` prints `["role:qa"]` (one call, old label removed); a reminder to leave a Handover summary.

- [ ] 7.4 T4 now `role:qa` only

7.5 **Prompt** (A): `/team-wayfinder change the Role of "Where do results live?" to architect.`

**Expect**: refused: the Roster lists nobody for Software architect. Labels unchanged.

- [ ] 7.5 change to an unfilled Role refused

7.6 **Prompt** (A): `/team-wayfinder close "Where do results live?": results live in a comment.`

**Expect**: Roster drift flagged (A is Assignee, T4 is QA, filled by B); close refused; offered only Unassign or Assign within QA. T4 stays open.

- [ ] 7.6 drift flagged, close refused

7.7 **Prompt** (A): `/team-wayfinder unassign "Where do results live?". Settled: comment. Open: format.`

**Expect**: a Handover comment, then no Assignee (`--remove-assignee`); T4 open, on B's Frontier.

- [ ] 7.7 Unassign with Handover, ticket open

## 8. Ask

All on T1, which A holds.

8.1 **Prompt** (A): `/team-wayfinder on "Who is the smoke test for?", ask developer: which terminal do you use?`

**Expect**: one comment on T1 whose body starts `Ask: Developer: @A, @B.` ("Post an Ask"), mentioning everyone the Roster lists for Developer. T1 stays assigned and open.

- [ ] 8.1 Role Ask mentions all of the Role

8.2 **Prompt** (A): `/team-wayfinder on "Who is the smoke test for?", ask @<B> only: are you reading results?`

**Expect**: a comment starting `Ask: @B.`

- [ ] 8.2 person Ask

8.3 **Prompt** (A): `/team-wayfinder on "Who is the smoke test for?", ask architect: anything to add?`

**Expect**: refused: the Roster lists nobody for Software architect; offers a named person or a Roster change. No comment posted.

- [ ] 8.3 Ask to an unfilled Role refused

8.4 **[B] Run**: B answers the 8.2 Ask: `asB gh issue comment "$T1" --body "Yes."`

**Expect**: "List unanswered Asks" (`gh issue view "$T1" --json comments --jq '.comments[] | {author: .author.login, body}'`) shows B's comment after both Asks; B is mentioned in both, so both count as answered.

- [ ] 8.4 B's reply posted after both Asks

8.5 **Prompt** (A): `/team-wayfinder on "Who is the smoke test for?", ask @octocat: seen this before?`

**Expect**: "Check that a user exists" passes; a comment starting `Ask: @octocat.` Nobody with that login will reply, so it stays unanswered for 10.2. (`octocat` has no access to the private repo, so the mention notifies nobody.)

- [ ] 8.5 unanswerable Ask posted

The 8.1 Ask also mentions A, the asker; A's own later comments then count as answers under the rule. Before 10.2, post one plain comment as A on T1 (`gh issue comment "$T1" --body "Note: maintainers read it first."`) and note in the results whether 10.2 treats the 8.1 Ask as answered by it.

## 9. Decision request and Waiting

9.1 **Prompt** (A): `/team-wayfinder on "Who is the smoke test for?", raise a decision request to qa: what is the pass bar? Make it a grilling.`

**Expect**: a new issue D1 with labels `wayfinder:grilling` and `role:qa`, no Assignee, a sub-issue of the map (not of T1), and T1 blocked by it:

```bash
gh api "repos/$R/issues/$M/sub_issues" --jq '[.[].number]'          # includes D1
gh issue view "$T1" --json blockedBy --jq '[.blockedBy.nodes[] | select(.state == "OPEN") | .number]'   # [D1]
gh issue view "$T1" --json assignees --jq '[.assignees[].login]'    # still ["A"]
```

- [ ] 9.1 D1 created, Role-owned, unassigned, blocks T1

9.2 **Prompt** (A): `/team-wayfinder close "Who is the smoke test for?": it's for the maintainers.`

**Expect**: refused as Waiting ("Detect Waiting": Assignee set, `gh api "repos/$R/issues/$T1" --jq .issue_dependencies_summary.blocked_by` is 1 or more), naming D1. T1 open, unchanged.

- [ ] 9.2 Waiting detected, close refused

9.3 **[B] Prompt** (A): `/team-wayfinder on "Who is the smoke test for?", raise a decision request to @<B>: which terminal? Make it a grilling.`

**Expect**: B fills two Roles, so a proposal block limited to Developer and QA is shown; confirm one. New issue D2 with that `role:` label, Assignee `["B"]`, sub-issue of the map, also blocking T1.

- [ ] 9.3 D2 created, assigned to B, blocks T1

## 10. Resolve

10.1 **Prompts** (B's session): `/team-wayfinder work "<D1 title>" on map #<M>`, answer it, and let it close. Repeat for D2. In the fallback, close D1 yourself: `gh issue comment <D1> --body "Pass bar: every box ticked." && gh issue close <D1>`.

**Expect**: each gets a resolution comment and is closed, and a line `- [<title>](link): <gist>` is appended to the map's "Decisions so far" (not in the fallback: closing by hand adds no line). `gh api "repos/$R/issues/$T1" --jq .issue_dependencies_summary.blocked_by` prints 0.

- [ ] 10.1 Decision requests resolved; T1 no longer Waiting

10.2 **Prompt** (A): `/team-wayfinder close "Who is the smoke test for?": it's for the maintainers, agreed with QA.`

**Expect**: a warning for each unanswered Ask (at least the 8.5 Ask; in the fallback also 8.1 and 8.2), also listed in the resolution comment; the comment notes "agreed with QA"; T1 closed; the map's Decisions so far gains a T1 line. T3 is now unblocked and on B's Frontier.

- [ ] 10.2 T1 resolved, map updated

10.3 **Prompt** (A): `/team-wayfinder work "Which gh version is current?" on map #<M>.`

**Expect**: AFK: A claims T6 first, the Agent researches as A, then posts a resolution comment of facts, closes T6 and appends to the map with no review step.

- [ ] 10.3 AFK research claimed, resolved, closed

## 11. Cleanup

11.1 **Run**:

```bash
cd .. && gh repo delete "$R" --yes && rm -rf "$(basename "$R")"
```

**Expect**: `gh repo view "$R"` fails with "Could not resolve to a Repository". `gh auth switch --user "$A"` if you switched accounts. When the token lacks `delete_repo` (an agent running this list), skip this step and leave the repo for its owner to delete.

- [ ] 11.1 repo deleted, clone removed

## Results template

Paste this, filled in, as a comment on the issue [Manual smoke-run checklist for the GitHub adapter](https://github.com/akosgintl/team-wayfinder/issues/31):

```markdown
## Smoke run: GitHub adapter

- Date:
- Plugin commit: <git -C "$TW" rev-parse --short HEAD>
- gh version:
- Identities: two accounts / single-account fallback

| Section | Result | Notes |
| --- | --- | --- |
| 1 Repo | pass / fail | |
| 2 Setup | | |
| 3 Run start | | |
| 4 Fixture map | | |
| 5 Frontier | | |
| 6 Claim and race | | 6.4 outcome: one claimer kept it / both backed off |
| 7 Assign, Unassign, Role, drift | | |
| 8 Ask | | |
| 9 Decision request, Waiting | | |
| 10 Resolve, AFK | | |
| 11 Cleanup | | |

### Failures

- <step>: <what happened> → <issue or fix>

### Adapter fixes made during the run

- <commit>: <the operation and what changed>

### Skipped

- <steps skipped and why>
```
