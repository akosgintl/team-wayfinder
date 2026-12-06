# team-wayfinder

`team-wayfinder` plans a large effort as a shared map of decision tickets on your issue tracker, for a team rather than one person. It is a fork of Matt Pocock's [`wayfinder`](https://github.com/mattpocock/skills/blob/v1.3.2/skills/engineering/wayfinder/SKILL.md) skill (v1.3.2), shipped as a Claude Code plugin and run as `/team-wayfinder`. It uses the `grilling`, `domain-modeling`, `research` and `prototype` skills from the upstream `mattpocock-skills` plugin, which is installed with it as a dependency.

Credits and the list of changes from upstream are in [`CREDITS.md`](plugins/team-wayfinder/skills/team-wayfinder/CREDITS.md); the upstream MIT license is in [`plugins/team-wayfinder/LICENSE`](plugins/team-wayfinder/LICENSE).

## Install (Claude Code)

```
/plugin install team-wayfinder --marketplace akosgintl/team-wayfinder
```

Or from the command line:

```
claude plugin marketplace add akosgintl/team-wayfinder
claude plugin install team-wayfinder@team-wayfinder
```

Installing pulls in `mattpocock-skills` from the `mattpocock` marketplace automatically (version `^1.3`). If that marketplace isn't known yet, add it first with `claude plugin marketplace add mattpocock/skills`.

To set up a team repo, register both marketplaces in its `.claude/settings.json`, as this repo does:

```json
{
  "extraKnownMarketplaces": {
    "mattpocock": { "source": { "source": "github", "repo": "mattpocock/skills" } },
    "team-wayfinder": { "source": { "source": "github", "repo": "akosgintl/team-wayfinder" } }
  },
  "enabledPlugins": {
    "mattpocock-skills@mattpocock": true,
    "team-wayfinder@team-wayfinder": true
  }
}
```

Each team member then installs the plugin once (`claude plugin install team-wayfinder@team-wayfinder --scope project`) and runs `/reload-plugins`.

## Codex

Codex has no plugin dependencies, so install by hand:

1. Copy `plugins/team-wayfinder/skills/team-wayfinder/` into your Codex skills folder. Its `agents/openai.yaml` makes it user-invoked only.
2. Copy the upstream skills it calls, `grilling`, `domain-modeling`, `research` and `prototype`, from [mattpocock/skills](https://github.com/mattpocock/skills) (v1.3 or later) into the same folder.

Nothing team-specific is enforced on Codex; it works at a basic level.

## Development

Run `scripts/check.sh` before committing: it checks, in seconds and with no network, that `SKILL.md`, [`operations.md`](plugins/team-wayfinder/skills/team-wayfinder/operations.md) and both tracker adapters agree, that every shell script parses, that no conflict markers are left, and that the plugin validates (its own tests: `scripts/tests/check/run.sh`). `npm run check` runs those, their tests, and the type check and tests of `.sandcastle/`; the pre-commit hook runs the fast part.

Agent workflows in `.github/workflows/` explore, implement and review issues and pull requests when they're labelled. Setting them up (secrets, labels, the optional browser) is in [`docs/agent-workflows.md`](docs/agent-workflows.md).

## Evals

The skill's rules are tested by `claude plugin eval` scenarios in [`evals/`](evals/README.md), at the repo root next to the plugin rather than inside it, because an eval case can't load a plugin directory that contains the case. Run `scripts/vendor-mattpocock-skills.sh` once, then `scripts/run-evals.sh`.

The evals run on the local-markdown tracker. The GitHub adapter is checked by hand with the smoke-run checklist [`docs/smoke/github-checklist.md`](docs/smoke/github-checklist.md), against a throwaway private repo.

## Syncing with upstream

Syncing is manual and done when you choose to:

1. Read the recorded base (`metadata.credits.version` and `commit` in `SKILL.md`).
2. Diff the upstream `skills/engineering/wayfinder/SKILL.md` at that commit against the new upstream version.
3. Port each upstream change that doesn't conflict with the deviations listed in `CREDITS.md`; for one that does, decide by hand.
4. Bump the base version and commit in both `SKILL.md` frontmatter and `CREDITS.md`.
