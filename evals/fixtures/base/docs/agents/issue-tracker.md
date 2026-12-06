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

Used by `/team-wayfinder`. Each operation's inputs appear as `<input>`: `<ticket>` and `<asking>` are ticket files, `<map>` is a map file; `<person>`, `<user>` and `<assignee>` are tracker identities, such as `@dana`.

- **Get the run's tracker identity**: the single line in `.tracker/identity`.
- **Check that a user exists**: `<user>` exists when `.tracker/users.md` lists their identity.
- **Check that a user is a person**: `.tracker/users.md` marks every bot with `(bot)` after its identity; `<user>` is a person when listed without it.
- **Claim, then verify**: other runs write to the same ticket files, so read `<ticket>` again at each step rather than relying on an earlier read.
  - Check: read the ticket's `Status:`, `Blocked by:` (and the `Status:` of each ticket it lists), `Labels:` and `Assignee:` lines.
  - Assign: set the `Assignee:` line to the run's tracker identity and save.
  - Verify: read the `Assignee:` line again. A concurrent claim shows up as another identity on it, e.g. `Assignee: @bob, @carol`.
  - Remove yourself: delete your identity (and its comma) from the `Assignee:` line, keeping the others.
- **Read a file from the default branch on the remote**: when `.tracker/remote/` exists, it holds the default branch on the remote: read `.tracker/remote/<path>` (e.g. `.tracker/remote/docs/agents/roster.md`), and a file missing there is absent. When `.tracker/remote/` doesn't exist, this tracker has no remote: read `<path>` as it is.
- **Read a ticket's `role:` labels**: the `role:<slug>` entries on the `Labels:` line of `<ticket>`.
- **Per-person Frontier**: the Frontier of `<map>` (see "Wayfinding operations"), each ticket with the `role:` labels on its `Labels:` line. The person's Frontier keeps each ticket whose `Labels:` line has exactly one `role:` label, with a slug in `<roles>`. Keep file-number order.
- **List a Role's open tickets**: every `.scratch/*/issues/*.md` file whose `Labels:` line has `role:<slug>` and whose `Status:` is `open`.
- **Save a change to the Role catalogue or Roster**: edit `<file>` (`docs/agents/roles.md` or `docs/agents/roster.md`) in place.
- **Set a ticket's Role**: the `Labels:` line of `<ticket>` holds exactly one `role:<slug>` beside its `wayfinder:<type>`, e.g. `Labels: wayfinder:grilling, role:qa`. Write it when you create the ticket; to change it, replace the one `role:` entry with `role:<slug>`, keeping `wayfinder:<type>`, e.g. `Labels: wayfinder:grilling, role:qa` becomes `Labels: wayfinder:grilling, role:architect`.
- **Assign a person**: set the `Assignee:` line of `<ticket>` to `<person>` alone, replacing whoever it held, and save. Read the line again to verify.
- **Unassign**: remove `<person>` from the `Assignee:` line of `<ticket>`, leaving `Assignee:` with nothing after it, and save. `Status:` stays `open`.
- **Comment on a ticket**: append a `### <run's tracker identity>` sub-heading and `<body>` at the end of `<ticket>`, under `## Comments`.
- **Create a label**: the tracker's labels are the lines in `.tracker/labels.md`, one per label: `- <label>: <description>`, or `- <label>` for a label with no description, e.g. `- role:qa: QA engineer`. Add the label's line unless it is already listed; create the file with a `# Tracker labels` heading first if it is absent.
- **Post an Ask**: append a comment to `<ticket>`: `### <run's tracker identity>` then one line, `Ask: <mentions>. <question>`, e.g. `Ask: QA engineer: @dana. Can it be tested on mobile Safari?` or `Ask: @frank. Which plans do we sell?`.
- **Raise a Decision request**: create the next-numbered file in the `issues/` directory beside `<map>`, laid out like the other ticket files: `# <question>` as its title, then `Type: <type>`, `Labels: wayfinder:<type>, role:<slug>`, `Assignee:` with `<assignee>` or empty, `Status: open`, an empty `Blocked by:` and `Part of: ../map.md`, then `## Question` with the question and an empty `## Comments`. Then add its number to the `Blocked by:` line of `<asking>`, e.g. `Blocked by: 03`.
- **Detect Waiting**: the `Assignee:` line of `<ticket>` is not empty and a ticket on its `Blocked by:` line has `Status: open`; name each such ticket.
- **List unanswered Asks**: each `Ask:` comment on `<ticket>` with no later comment whose `### <identity>` heading is one of the people it mentions, leaving out the Ask's own author: the asker's own comments never answer it.
