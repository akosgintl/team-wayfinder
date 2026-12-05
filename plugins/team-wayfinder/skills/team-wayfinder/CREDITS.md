# Credits

`team-wayfinder` is a fork of [Matt Pocock](https://github.com/mattpocock)'s [`wayfinder`](https://github.com/mattpocock/skills/blob/v1.3.2/skills/engineering/wayfinder/SKILL.md) skill from [mattpocock/skills](https://github.com/mattpocock/skills), used under the MIT license (see `LICENSE` at the plugin root). Only the orchestrator `SKILL.md` is forked. The building blocks it calls (`grilling`, `domain-modeling`, `research`, `prototype`) come unchanged from the `mattpocock-skills` plugin, which this plugin depends on.

## Base

- Upstream skill: `wayfinder`
- Version: 1.3.2
- Commit: [`d1478fcb140db0b93c0c8df17bcfd311844749d0`](https://github.com/mattpocock/skills/tree/d1478fcb140db0b93c0c8df17bcfd311844749d0)

When syncing with upstream, bump the version and commit here and in the `metadata.credits` frontmatter of `SKILL.md`.

## Changes from upstream

Each deliberate change from the base, with the decision ticket behind it.

- Frontmatter `name` is `team-wayfinder` instead of `wayfinder`, so the skill runs as `/team-wayfinder` beside upstream `/wayfinder`, and `metadata.credits` records the base. ([Packaging](https://github.com/akosgintl/team-wayfinder/issues/7))
- A new **Session start** step runs before either mode: it loads the Role catalogue (`docs/agents/roles.md`, or the default Preset in `presets/default.md` when absent), gets the session's tracker identity, reads the Roster once from the default branch on the remote, and refuses the Session, naming the reason, when the Roster is missing, empty, has an empty section, uses a slug not in the catalogue or names an unknown tracker user. The tracker doc is named as `docs/agents/issue-tracker.md`, and its new "Team wayfinding operations" section (GitHub text in `adapters/github.md`) holds the Role operations. ([Where the Roster lives](https://github.com/akosgintl/team-wayfinder/issues/16), [Role catalogue: fixed or configurable](https://github.com/akosgintl/team-wayfinder/issues/3), [Default Preset: Base Role descriptions](https://github.com/akosgintl/team-wayfinder/issues/17))
- The Frontier is per person: instead of taking the first ticket of the whole frontier, a Session takes the first ticket whose `role:` label is a Role the person running it fills according to the Roster (any of them, if they fill several), in map order. A ticket with no `role:` label, several, or an unknown one is reported and kept off every Frontier, without stopping the Session. "Team wayfinding operations" gains reading a ticket's `role:` labels and the per-person Frontier query. ([Claiming a Role-owned ticket](https://github.com/akosgintl/team-wayfinder/issues/8), [Ticket–Role–person cardinality](https://github.com/akosgintl/team-wayfinder/issues/2))
- A new **Change the Role catalogue or Roster** step, outside any Session, enforces their rules: it refuses removing a Base Role or changing its slug, warns about a team-added Role's open tickets before removing it and removes its Roster section with it, and refuses removing a Role's last person unless a replacement is named. "Team wayfinding operations" gains "List a Role's open tickets" and "Save a change to the Role catalogue or Roster". ([Role catalogue: fixed or configurable](https://github.com/akosgintl/team-wayfinder/issues/3), [Where the Roster lives](https://github.com/akosgintl/team-wayfinder/issues/16))
- A new **Setup** mode readies a repo for its first Session: it copies the GitHub "Team wayfinding operations" from `adapters/github.md` into the tracker doc, chooses a Preset (each file in `presets/` is one; only `default` exists so far), writes `docs/agents/roles.md` from it and a first `docs/agents/roster.md` listing the person running setup in the Roles they pick, and creates one `role:<slug>` label per Role through a new "Create a label" operation. ([Role catalogue: fixed or configurable](https://github.com/akosgintl/team-wayfinder/issues/3), [Where the Roster lives](https://github.com/akosgintl/team-wayfinder/issues/16), [Default Preset: Base Role descriptions](https://github.com/akosgintl/team-wayfinder/issues/17))
