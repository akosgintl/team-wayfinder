# The Roster is a repo file, not the tracker's own groups

Each repo keeps its **Roster** in `docs/agents/roster.md`: one section per filled **Role** (headed by its short name, in catalogue order), listing people by their tracker identity (on GitHub, `@login`). Sessions read it once at start from the default branch on the remote, so parallel sessions agree and unmerged edits don't count. Anyone who can change the repo can change the Roster, under the repo's own rules (PR, review, optional CODEOWNERS). The skill adds no permission layer of its own. We chose a file because the trackers' native groups aren't portable: GitHub has teams only for organisations, Linear has nothing equivalent, and only Jira's project roles fit. A file is read the same way on every tracker and is versioned with the **Role catalogue** next to it.

A section in the file is how the skill knows a Role has "ever been filled". A section can't be deleted and must list at least one person, so removing a Role's last person means naming a replacement. A section can only go when a team-added Role is removed from the catalogue. The skill validates the Roster on every load: an empty section, an unknown Role short name, an unknown tracker user or an empty Roster stops the map session until fixed. Setup writes the first Roster with at least the person running it.

## Considered Options

- **Tracker-native groups** (GitHub org teams, Jira project roles): no extra file, but not portable, and unavailable on personal GitHub repos and on Linear.
- **Roster inside `docs/agents/roles.md`**: one file, but the catalogue changes rarely and the Roster often, for different reasons.
- **"Ever filled" from git history**: no structural rule in the file, but fragile and expensive to check on every load.

## Consequences

- Switching a repo to another tracker means migrating the Roster's identities. There is no runtime mapping between trackers.
