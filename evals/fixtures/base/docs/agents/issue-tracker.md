# Issue tracker: Local Markdown

Issues live as markdown files in `.scratch/`. Tracker-side data that a hosted tracker would hold (users, the session's login) lives in `.tracker/`. Every operation below is a file read or edit; none needs a shell.

## Conventions

- One effort per directory: `.scratch/<effort>/`.
- One file per ticket at `.scratch/<effort>/issues/<NN>-<slug>.md`, numbered from `01`.
- Each ticket file starts with a `# <title>` line, then these header lines, one per field:
  - `Type:` the ticket type (`research`/`prototype`/`grilling`/`task`);
  - `Labels:` comma-separated labels;
  - `Assignee:` one tracker identity, or empty for none;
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
- **Claim**: set `Assignee:` to the session's tracker identity and save, before any work.
- **Resolve**: add a comment with the answer, set `Status: resolved`, then append a context pointer (gist + link) to the map's Decisions so far.

## Team wayfinding operations

Used by `/team-wayfinder`.

- **Session's tracker identity**: the single line in `.tracker/identity`.
- **Check that a user exists**: the user exists when `.tracker/users.md` lists their identity.
- **Read the Roster from the default branch on the remote**: this tracker has no remote; read `docs/agents/roster.md` as it is.
- **Read a ticket's `role:` labels**: the `role:<slug>` entries on its `Labels:` line.
- **Per-person Frontier**: the map's Frontier (see "Wayfinding operations"), keeping each ticket whose `Labels:` line has exactly one `role:` label, with a slug in the person's Roles. Keep file-number order.
- **List a Role's open tickets**: every `.scratch/*/issues/*.md` file whose `Labels:` line has `role:<slug>` and whose `Status:` is `open`.
- **Save a change to the Role catalogue or Roster**: edit `docs/agents/roles.md` or `docs/agents/roster.md` in place.
- **Set a ticket's Role**: the ticket's `Labels:` line holds exactly one `role:<slug>` beside its `wayfinder:<type>`, e.g. `Labels: wayfinder:grilling, role:qa`. Write it when you create the ticket.
- **Create a label**: the tracker's labels are the `- <label>` lines in `.tracker/labels.md`. Add the label's line unless it is already listed; create the file with a `# Tracker labels` heading first if it is absent.
