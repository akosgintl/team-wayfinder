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
