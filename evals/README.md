# team-wayfinder evals

Scenario evals for `/team-wayfinder`, run with `claude plugin eval`. Each scenario covers one rule: it sets up a fixture repo, invokes the skill once, and checks only what a team would see: the tracker files afterwards, or a refusal that names its reason.

## Run

One-time setup, and again when the upstream version changes:

```bash
scripts/vendor-mattpocock-skills.sh        # fills the gitignored vendor/mattpocock-skills (tag v1.3.2)
```

Then, from anywhere in the repo:

```bash
scripts/run-evals.sh --case roster-missing  # one scenario, while iterating
scripts/run-evals.sh --tag session-start    # cases with this tag, in one invocation
scripts/run-evals.sh --group claim          # one group (repeat --group for more)
scripts/run-evals.sh                        # every group, once before committing
scripts/run-evals.sh --confirm              # the cases you changed, 3 runs each, before merging
```

`scripts/run-evals.sh` runs `claude plugin eval .` with one run per case, no baseline arm, scaffolds on, Bash/Write/Edit granted, a cost ceiling (`MAX_COST_USD`, default 5) and a sonnet judge for `llm` graders (`JUDGE_MODEL`). `--runs`, `--max-cost-usd` and `--judge-model` override these defaults; other arguments (e.g. `--keep-temp`) pass through. It sets `TMPDIR` to `~/.cache/evaltmp` (override with `EVAL_TMPDIR`): with `TMPDIR` on a tmpfs such as `/tmp`, the Bash sandbox sees the run workspace as read-only.

The cost ceiling applies per `claude plugin eval` invocation. Once a run crosses it, the rest of that invocation goes ungraded: its `llm` judges come back as `skipped: cost ceiling`, and the tool's own output can still say "nothing was skipped". So the script splits the work into invocations, each with its own ceiling:

- a full run, or `--group`: one invocation per group (`evals/<group>/`, run by its tag, which every case in the folder carries);
- `--case`: one invocation per `--case` (`claude plugin eval` keeps only the last one);
- `--tag`: one invocation for all the tags given.

Every mode ends with one summary: passed/total and cost per group (or case, or tag) and in total, then every case that failed, every case that didn't finish and every grader that was skipped or errored. The exit status is non-zero if any of those lists is non-empty or an invocation errored, so a partial run reads as a failure. Results land in `evals/results/` (gitignored): `run-evals-<time>/` holds each invocation's `--json` output, and each invocation also writes its own `<time>/report.html`; add `--keep-temp` to keep a run's workspace and `out/trace.jsonl`.

### Confirm before merging

Run `scripts/run-evals.sh --confirm` before merging any change to the skill or the evals. One run per case overstates the suite's reliability (one full run gave 50/50, the next 48/50), so `--confirm` runs each changed case 3 times (`--runs` overrides) and passes only when every run of every case passed. It prints each case's run tally.

A case counts as changed when any file under its case directory changed since it forked from `main` (`--base <ref>` overrides), committed or not. A change to `evals/_lib/`, `evals/fixtures/`, `plugins/team-wayfinder/` or `scripts/run-evals.sh` widens it to every case, and the output names the files that did. With no case changed it says so and exits 0 without spending.

A case that fails and then passes on a rerun counts as unexplained until its trace has been read (`--keep-temp`); don't call it a flaky judge without that.

## Layout

```
evals/
  _lib/fixture.sh          # scaffold helpers every case sources
  fixtures/base/           # the shared fixture repo
  <group>/<case>/
    case.yaml              # prompt, plugins, graders
    scaffold.sh            # builds the workspace from the base fixture
    overrides/             # optional: files copied over the base fixture
```

Cases sit exactly two levels below `evals/`, so the relative paths in `case.yaml` and `scaffold.sh` are the same for every case. Directories without a `case.yaml` (`_lib`, `fixtures`) are not cases.

Why the plugin isn't loaded on its own: an eval run has no installed plugins, and a plugin whose dependency is unmet doesn't load. Every case therefore lists both `plugins/team-wayfinder` and the vendored `mattpocock-skills` in `plugins:`. The vendored copy exists for evals only; the shipped plugin still gets `mattpocock-skills` as a dependency.

## The fixture

`fixtures/base/` is a small repo with the local-markdown tracker:

- `docs/agents/roles.md`: the default Preset plus a team-added `scrum-master`.
- `docs/agents/roster.md`: product-owner @alice; architect @carol; developer @bob, @carol; qa @dana; scrum-master @erin. `ux` is unfilled.
- `docs/agents/issue-tracker.md`: the local-markdown adapter. Its "Team wayfinding operations" section is the fixture's version of each Role operation; it uses files only (Read/Write/Edit/Glob/Grep).
- `docs/checkout/payments.md`: a project doc the research cases read (Stripe and PayPal are the payment providers).
- `.tracker/identity`: the run's tracker identity (`@alice`).
- `.tracker/users.md`: the tracker's users (@alice, @bob, @carol, @dana, @erin, @frank). Anyone else is unknown.
- `.tracker/remote/`: the default branch on the remote. Absent from the base fixture, so the catalogue and Roster are read from the working tree; a case that needs an unmerged local edit creates it in its scaffold (see `session-start/catalogue-from-remote`).
- `.tracker/labels.md`: the tracker's labels. Absent from the base fixture; the "Create a label" operation creates it.
- `.scratch/team-map/`: the map "Checkout redesign" with ticket 01 (`role:product-owner`, unblocked) and ticket 02 (`role:qa`, blocked by 01).

Ticket files have one header line per field (`Type:`, `Labels:`, `Assignee:`, `Status:`, `Blocked by:`, `Part of:`) and comments under `## Comments`, so graders can check state with one-line regexes.

## Add a scenario

1. Pick the group (one directory per area, e.g. `session-start`, `claim`) and create `evals/<group>/<case>/`.
2. Write `scaffold.sh` and make it executable:

   ```bash
   #!/usr/bin/env bash
   source "$(dirname "${BASH_SOURCE[0]}")/../../_lib/fixture.sh"
   use_base_fixture          # base fixture, then this case's overrides/
   set_identity @carol       # optional: who runs the skill
   set_assignee .scratch/team-map/issues/01-who-is-checkout-for.md @alice  # optional; fails if the file has no Assignee: line
   rm docs/agents/roles.md   # optional: any other change, in plain shell
   ```

   Put whole replacement files in `overrides/` (same paths as in the base fixture). A file several cases share byte for byte belongs in the base fixture, unless adding it there would change another case's outcome (an extra ticket changes every Frontier, so shared ticket files stay in each case's `overrides/`). Do any git setup here too: the agent can't write `.git` in the workspace. To stand in for another session writing at the same moment, start a detached watcher that edits a ticket file when the agent's write lands (see `claim/race-lost/scaffold.sh`).
3. Write `case.yaml`; copy an existing case and change `name`, `description`, `tags`, the prompt and the graders. Keep the `plugins:` line as it is.
4. Grade external behaviour only:
   - tracker state with `regex` graders on files (`target: {source: file, path: ...}`), e.g. `^Assignee: @bob$` with `flags: m`, or `match: not_contains` for "nothing changed". `file_exists` only sees files created during the run.
   - a refusal or a reply with one `llm` grader on the last message, naming the reason it must give.
   - never on `tool_used: Skill` (a slash command doesn't call the Skill tool) or on the skill's wording.
5. If the rule needs a new tracker operation, list it with its inputs in `plugins/team-wayfinder/skills/team-wayfinder/operations.md`, then add it to "Team wayfinding operations" in `fixtures/base/docs/agents/issue-tracker.md` (files only) and to the GitHub text in `plugins/team-wayfinder/skills/team-wayfinder/adapters/github.md`. `scripts/check.sh` fails until SKILL.md, the list and both adapters agree on its name and inputs. If it needs new fixture data that other cases can share, add it to the base fixture and check the existing cases still pass.
6. Watch it fail against the current `SKILL.md`, write the rule, and run it until it passes. Then run the full set.

Limits to design around: one user prompt per case (pre-answer any confirmation in the prompt), `env:` values are only readable through Bash, and the `llm` judge votes 2 of 3, so phrase its criteria as one checkable claim about the reply ("does not X, and the reason it gives is Y"), in the user's words rather than the skill's terms (say "the user", not "the person running the Session").
