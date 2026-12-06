# Team wayfinding operations

Every tracker operation `SKILL.md` uses by its quoted name, each listed once: its inputs, what it returns or changes, and why it exists. A tracker doc's "Team wayfinding operations" section implements each one as a `- **<name>**:` bullet under exactly this name, writing each input as `<input>` (e.g. `<ticket>`). The GitHub adapter is `adapters/github.md`; the local-markdown one the evals use is `evals/fixtures/base/docs/agents/issue-tracker.md`. `scripts/check.sh` checks that all three agree.

Inputs:

- `ticket`, `map`, `asking`: a ticket, the map, the ticket raising a Decision request, as the tracker identifies them.
- `person`, `user`, `assignee`: tracker identities, such as `@dana`. A `person` fills Roles; a `user` may be a bot.
- `roles`: the slugs of the Roles a person fills.
- `slug`: a Role's slug, such as `qa`.
- `type`: a ticket type: `research`, `prototype`, `grilling` or `task`.
- `path`: a repo path, such as `docs/agents/roster.md`.
- `file`: `docs/agents/roles.md` or `docs/agents/roster.md`.
- `label`, `description`: a label's name and its description.
- `body`, `question`: a comment's text; a question.
- `mentions`: whom an Ask asks: `<display name>: @a, @b` for a Role, `@<login>` for a person.

## Get the run's tracker identity

Inputs: none
Returns: the run's tracker identity, such as `@alice`.
Intent: know who runs the skill: the person every Claim and comment is made as.

## Check that a user exists

Inputs: user
Returns: whether the tracker knows `user`.
Intent: refuse a Roster entry, an Ask or a Decision request naming someone the tracker doesn't know.

## Check that a user is a person

Inputs: user
Returns: whether `user` is a person rather than a bot.
Intent: only a person claims; an Agent or bot never does.

## Claim, then verify

Inputs: ticket
Changes: four steps, each a fresh read or write. Check returns the ticket's state, its open blockers, its `role:` labels and its Assignees; Assign adds the run's identity as an Assignee; Verify returns the Assignees again; Remove yourself takes the run's identity off.
Intent: one Assignee per ticket without locks, when several runs claim at once.

## Read a file from the default branch on the remote

Inputs: path
Returns: the file's contents on the default branch, or that it is absent there.
Intent: every run loads the same catalogue and Roster, whatever is edited locally.

## Read a ticket's `role:` labels

Inputs: ticket
Returns: the ticket's `role:<slug>` labels.
Intent: know the ticket's Role, and spot a bad label.

## Per-person Frontier

Inputs: map, roles
Returns: the map's Frontier in map order, each ticket with its `role:` labels; and of those, the person's Frontier: each ticket with exactly one `role:` label, its slug in `roles`.
Intent: pick the next ticket for this person, and report the Frontier's bad-label tickets.

## List a Role's open tickets

Inputs: slug
Returns: every open ticket labelled `role:<slug>`, across all maps.
Intent: warn before removing a Role that still owns tickets.

## Save a change to the Role catalogue or Roster

Inputs: file
Changes: puts the edit to `file` on its way to the default branch.
Intent: change the catalogue or Roster between runs, where every run reads them.

## Set a ticket's Role

Inputs: ticket, slug
Changes: the ticket carries exactly one `role:` label, `role:<slug>`, beside its `wayfinder:<type>`.
Intent: give a new ticket its Role, or move a ticket to another Role.

## Assign a person

Inputs: ticket, person
Changes: `person` becomes the ticket's one Assignee, replacing any other; then verified.
Intent: hand a ticket to someone, including in a Handover.

## Unassign

Inputs: ticket, person
Changes: removes `person`, the ticket's Assignee; the ticket stays open.
Intent: give a ticket up without closing it, so it returns to the Frontier.

## Comment on a ticket

Inputs: ticket, body
Changes: adds a comment by the run's identity.
Intent: leave a Handover summary or a resolution on the ticket.

## Create a label

Inputs: label, description
Changes: the tracker has the label with that description; an existing one is kept or updated, never duplicated.
Intent: Setup and a new Role create the `role:<slug>` labels tickets carry.

## Post an Ask

Inputs: ticket, mentions, question
Changes: adds a comment starting `Ask:` that mentions everyone in `mentions`, then the question.
Intent: involve someone outside the Session without blocking the ticket.

## Raise a Decision request

Inputs: map, asking, question, type, slug, assignee
Changes: creates a new child ticket of `map`, titled `question`, with `## Question` and the question as its body, labels `wayfinder:<type>` and `role:<slug>`, and `assignee` as its Assignee (none when the request goes to a Role); then `asking` is blocked by it.
Returns: the new ticket.
Intent: involve someone in a decision the asking ticket must wait for.

## Detect Waiting

Inputs: ticket
Returns: whether the ticket is Waiting (it has an Assignee and an open blocker), and the open tickets blocking it.
Intent: refuse to close a Waiting ticket, naming what it waits for.

## List unanswered Asks

Inputs: ticket
Returns: each Ask on the ticket with no later comment by someone it mentions, other than its own author: who asked, whom it mentions, and the question.
Intent: warn about unanswered Asks before a ticket closes.
