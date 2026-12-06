# Issue tracker: Local Markdown

Issues live as markdown files in `.scratch/`. Tracker-side data that a hosted tracker would hold (users, the run's login, the remote) lives in `.tracker/`. Every operation below is a file read or edit; none needs a shell.

## Conventions

- One effort per directory: `.scratch/<effort>/`.
- One file per ticket at `.scratch/<effort>/issues/<NN>-<slug>.md`, numbered from `01`.
- Each ticket file starts with a `# <title>` line, then these header lines, one per field:
  - `Type:` the ticket type (`research`/`prototype`/`grilling`/`task`);
  - `Labels:` comma-separated labels;
  - `Assignee:` comma-separated tracker identities, or empty for none (like a hosted tracker, the line can hold several);
  - `Status:` `open` or `resolved` (closed);
  - `Blocked by:` comma-separated ticket numbers, or empty;
  - `Part of:` the map file.
- Comments append to the bottom of the file under the `## Comments` heading, one `### <identity>` sub-heading per comment.

## Wayfinding operations

Used by `/wayfinder`. The **map** is a file with one **child** file per ticket.

- **Map**: `.scratch/<effort>/map.md` (the Notes / Decisions-so-far / Fog body), with a `Labels: wayfinder:map` line.
- **Child ticket**: a file in `.scratch/<effort>/issues/` whose `Part of:` line names the map. Its `Labels:` line carries `wayfinder:<type>`.
- **Blocking**: the `Blocked by:` line. A ticket is unblocked when every ticket it lists is `resolved`.
- **Frontier**: the map's files that are `open`, unblocked and have an empty `Assignee:`, in file-number order.
- **Claim**: set `Assignee:` to the run's tracker identity and save, before any work.
- **Resolve**: add a comment with the answer, set `Status: resolved`, then append a context pointer (gist + link) to the map's Decisions so far.

## Team wayfinding operations

Used by `/team-wayfinder`.

- **Get the run's tracker identity**: the single line in `.tracker/identity`.
- **Check that a user exists**: the user exists when `.tracker/users.md` lists their identity.
- **Check that a user is a person**: `.tracker/users.md` marks every bot with `(bot)` after its identity; any other listed user is a person.
- **Claim, then verify**: other runs write to the same ticket files, so read the file again at each step rather than relying on an earlier read.
  - Check: read the ticket's `Status:`, `Blocked by:` (and the `Status:` of each ticket it lists), `Labels:` and `Assignee:` lines.
  - Assign: set the `Assignee:` line to the run's tracker identity and save.
  - Verify: read the `Assignee:` line again. A concurrent claim shows up as another identity on it, e.g. `Assignee: @bob, @carol`.
  - Remove yourself: delete your identity (and its comma) from the `Assignee:` line, keeping the others.
- **Read a file from the default branch on the remote**: when `.tracker/remote/` exists, it holds the default branch on the remote: read `.tracker/remote/<path>` (e.g. `.tracker/remote/docs/agents/roster.md`), and a file missing there is absent. When `.tracker/remote/` doesn't exist, this tracker has no remote: read `<path>` as it is.
- **Read a ticket's `role:` labels**: the `role:<slug>` entries on its `Labels:` line.
- **Per-person Frontier**: the map's Frontier (see "Wayfinding operations"), keeping each ticket whose `Labels:` line has exactly one `role:` label, with a slug in the person's Roles. Keep file-number order.
- **List a Role's open tickets**: every `.scratch/*/issues/*.md` file whose `Labels:` line has `role:<slug>` and whose `Status:` is `open`.
- **Save a change to the Role catalogue or Roster**: edit `docs/agents/roles.md` or `docs/agents/roster.md` in place.
- **Set a ticket's Role**: the ticket's `Labels:` line holds exactly one `role:<slug>` beside its `wayfinder:<type>`, e.g. `Labels: wayfinder:grilling, role:qa`. Write it when you create the ticket; to change it, replace the one `role:<slug>` with `role:<new-slug>`, keeping `wayfinder:<type>`, e.g. `Labels: wayfinder:grilling, role:qa` becomes `Labels: wayfinder:grilling, role:architect`.
- **Assign a person**: set the `Assignee:` line to that person's identity alone, replacing whoever it held, and save. Read the line again to verify.
- **Unassign**: empty the `Assignee:` line (leave `Assignee:` with nothing after it) and save. `Status:` stays `open`.
- **Comment on a ticket**: append a `### <run's tracker identity>` sub-heading and the comment text at the end of the file, under `## Comments`.
- **Create a label**: the tracker's labels are the lines in `.tracker/labels.md`, one per label: `- <label>: <description>`, or `- <label>` for a label with no description, e.g. `- role:qa: QA engineer`. Add the label's line unless it is already listed; create the file with a `# Tracker labels` heading first if it is absent.
- **Post an Ask**: append a comment to the asking ticket, `### <run's tracker identity>` then one line starting `Ask:`, the people mentioned, then the question, e.g. `Ask: QA engineer: @dana. Can it be tested on mobile Safari?` or `Ask: @frank. Which plans do we sell?`.
- **Raise a Decision request**: create the next-numbered file in the map's `issues/` directory, with `Part of: ../map.md`, its `Type:` and `Labels:` (`wayfinder:<type>` and its `role:<slug>`), `Assignee:` the named person or empty, `Status: open` and an empty `Blocked by:`. Then add its number to the asking ticket's `Blocked by:` line, e.g. `Blocked by: 03`.
- **Detect Waiting**: the ticket's `Assignee:` line is not empty and a ticket on its `Blocked by:` line has `Status: open`.
- **List unanswered Asks**: each `Ask:` comment on the ticket with no later comment whose `### <identity>` heading is one of the people it mentions, leaving out the Ask's own author: the asker's own comments never answer it.
