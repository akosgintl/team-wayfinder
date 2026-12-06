# Agent workflows: setup

The four workflows in `.github/workflows/` form a small software factory. Each one starts when a label goes on an issue or pull request, runs a Claude agent on the GitHub runner through a Sandcastle script in `.sandcastle/agent-workflows/`, and reports back with comments, labels, commits and pull requests.

| Workflow                   | Starts when                                                                  | What it does                                                                                                                                                                                        |
| -------------------------- | ---------------------------------------------------------------------------- | --------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| `agent-explore.yml`        | `agent:explore` goes on an issue                                             | Reads every open issue with that label, groups duplicates, checks each issue's claims against the code and comments its findings. An easy call gets `agent:implement`; anything else gets `needs-a-human`. Read-only. |
| `agent-implement.yml`      | `agent:implement` goes on an issue                                           | Builds the issue on a new branch, opens a draft pull request and labels it `agent:review`.                                                                                                         |
| `agent-review.yml`         | `agent:review` goes on a pull request                                        | Reviews the pull request with the `code-review` skill against its issue, commits the fixes it can make, and leaves the rest as inline comments for a person.                                       |
| `agent-implement-spec.yml` | `agent:implement-spec` goes on a spec issue, every 15 minutes, or run by hand | Cuts the spec into a queue of ticket issues (`spec:<n>`), then builds them one at a time, each as a draft pull request sent to review. Each finished ticket starts the next run.                  |

Every step below is done once per repository. You need admin access to the repository, the [`gh` CLI](https://cli.github.com/) signed in as that admin (`gh auth status`), and the [`claude` CLI](https://docs.claude.com/en/docs/claude-code) signed in to the Claude account the agents should use.

The commands assume you run them from a clone of this repository, so `gh` picks the repository up from the git remote. Add `--repo <owner>/<repo>` to any of them to point elsewhere.

**Workflows run from the default branch.** A label or schedule runs the version of each workflow on `main`, whatever branch you're on. So the workflows, `.sandcastle/` and `package.json` must be merged into `main` before anything starts. The same goes for any later change to a workflow or a prompt: it takes effect only once it's on `main`. If you change a workflow on a branch and label an issue, the old version runs.

## 1. Allow GitHub Actions to run

In **Settings → Actions → General**:

- **Actions permissions**: allow GitHub Actions. If you restrict which actions may run, allow those made by GitHub: the workflows use `actions/checkout`, `actions/setup-node`, `actions/cache`, `actions/upload-artifact` and `actions/download-artifact`, all at `v4`, and nothing else.
- **Workflow permissions**: leave the default (read repository contents). Every workflow narrows the built-in `GITHUB_TOKEN` to `contents: read` and uses it only to check the code out. Everything that writes goes through `FACTORY_PAT` (step 3), so you do **not** need to tick "Allow GitHub Actions to create and approve pull requests".

## 2. The `CLAUDE_CODE_OAUTH_TOKEN` secret

This is how the agents sign in to Claude. It bills your Claude subscription (Pro or Max), not the API.

1. On your own machine, run:

   ```bash
   claude setup-token
   ```

   It opens a browser to sign in (paste the code back into the terminal if asked) and prints a token starting with `sk-ant-oat01-` that lasts one year. Copy it. It is shown only once.

   The token is long enough to wrap across several terminal lines. Make sure what you copy has no line breaks or spaces in it: a broken token fails every agent step with an authentication error.

2. Store it as a repository secret. `gh` prompts for the value, so the token stays out of your shell history:

   ```bash
   gh secret set CLAUDE_CODE_OAUTH_TOKEN
   ```

   Or in the browser: the repository's **Settings → Secrets and variables → Actions → New repository secret**. The name must be exactly `CLAUDE_CODE_OAUTH_TOKEN`, same casing, same underscores; the workflows read it by name.

Every agent run uses that account's usage limits. That includes the evals an agent runs when it changes the skill (`scripts/run-evals.sh --case <name>`, capped at `MAX_COST_USD`, $5 by default, per run). If the limits are reached mid-run, the run fails and the issue or pull request gets `agent:blocked`.

**To bill the API instead:** create an API key in the [Claude Console](https://console.anthropic.com/), store it with `gh secret set ANTHROPIC_API_KEY`, and in `.sandcastle/agent-workflows/shared/common.ts` pass `ANTHROPIC_API_KEY` in place of `CLAUDE_CODE_OAUTH_TOKEN`. Then change `CLAUDE_CODE_OAUTH_TOKEN` to `ANTHROPIC_API_KEY` in the `env:` of every agent step in the four workflows.

## 3. The `FACTORY_PAT` secret

A fine-grained personal access token that every workflow uses for all of its GitHub calls: reading issues, pushing branches, opening pull requests, commenting, labelling and starting the next workflow.

### Why the built-in `GITHUB_TOKEN` is not enough

- **Labels it applies start no workflow.** GitHub does this on purpose, so a workflow can't trigger itself in a loop. The factory relies on exactly that kind of chain: explore adds `agent:implement`, implement adds `agent:review`. With `GITHUB_TOKEN` the label would land and nothing would happen, with a green tick.
- **It can't open pull requests** with this repository's default settings.
- **`gh --attach`** (screenshots in comments) refuses it.

So one token does all of it. Anything the factory writes appears on GitHub under the account that owns the token.

### Create it

1. Open <https://github.com/settings/personal-access-tokens/new> (**Settings → Developer settings → Personal access tokens → Fine-grained tokens → Generate new token**).
2. **Token name**: e.g. `team-wayfinder factory`.
3. **Resource owner**: the account or organisation that owns this repository. For an organisation, an owner may need to approve the token before it works (**Organisation settings → Personal access tokens → Pending requests**).
4. **Expiration**: 90 days is a sensible default; the maximum is one year. Put a reminder in your calendar: when it expires, every workflow fails at its first `gh` call, and you repeat this section with a new token.
5. **Repository access**: **Only select repositories**, and select this one only.
6. **Repository permissions**:

   | Permission    | Access         | Used for                                                                                                     |
   | ------------- | -------------- | ------------------------------------------------------------------------------------------------------------ |
   | Actions       | Read and write | `agent-implement-spec.yml` starting its own next run (`gh workflow run`)                                       |
   | Contents      | Read and write | Pushing the agents' branches and commits                                                                     |
   | Issues        | Read and write | Reading tickets and their comments, commenting, labelling, creating the queue's tickets, closing duplicates |
   | Pull requests | Read and write | Opening draft pull requests, posting the review verdict and inline comments                                  |
   | Workflows     | Read and write | Pushing a branch whose history includes a change to `.github/workflows/` (GitHub requires it then)           |
   | Metadata      | Read-only      | Added automatically                                                                                          |

   Leave everything else at "No access".

7. **Generate token**. It works immediately. Copy it and store it:

   ```bash
   gh secret set FACTORY_PAT
   ```

   Or in the browser, as in step 2, with the exact name `FACTORY_PAT`.

### What the token is kept away from

The workflows set `GH_TOKEN` only on the steps that call GitHub. The agent's step, and every step that runs code an agent wrote, has no GitHub token in its environment, and the checkout keeps none (`persist-credentials: false`). That keeps the token out of the agent's way, but it is not a wall: the agent runs unsandboxed on the same runner as the later steps that hold it. The real protection is who can reach an agent at all:

- Only labels start a workflow, and only people with the triage role or above can label. A visitor can open an issue, but can't approve it for the factory.
- Only comments from the repository's owner, members and collaborators are passed to the agents.
- `agent-review.yml` runs on `pull_request`, not `pull_request_target`, so a pull request from a fork gets no secrets and its review fails at the first `gh` call. Never switch it to `pull_request_target`.

### Limit who can open issues and pull requests

The agents read whole batches of issues, so a flood of junk issues or pull requests from strangers costs you agent time and review time even though nobody can label them. If this repository is public but not open to outside contributions, limit both to collaborators. A private repository is already closed to strangers, but the settings do no harm there.

- **Pull requests**, with `gh`:

  ```bash
  gh api -X PATCH repos/{owner}/{repo} -f pull_request_creation_policy=collaborators_only
  gh api repos/{owner}/{repo} --jq .pull_request_creation_policy   # collaborators_only
  ```

  Or **Settings → General → Features → Pull requests → Collaborators only**.

- **Issues**: in the browser only, as the API has no field for it yet: **Settings → General → Features → Issues → Creation allowed by: Collaborators only**.

Neither setting limits comments: anyone can still comment on issues and pull requests. Team members who use `/team-wayfinder` on this repository have to be collaborators anyway, as claiming, assigning, labelling and raising Decision requests all need write access.

## 4. Create the labels

A label must exist before you can put it on an issue, and a workflow can't create the label that starts it. Create all of them at once. `--force` updates a label that already exists, so this is safe to rerun:

```bash
# The four that start a workflow. You apply these.
gh label create "agent:explore"        --color 7057FF --description "The factory explores this ticket" --force
gh label create "agent:implement"      --color 1D76DB --description "Hand this issue to the implementer agent" --force
gh label create "agent:review"         --color 0052CC --description "Ask the review workflow to read this pull request" --force
gh label create "agent:implement-spec" --color 3E4B9E --description "Work this spec through the implement-spec queue" --force

# Status labels the workflows set themselves. They would create these on first use,
# but creating them now keeps the colours and descriptions consistent.
gh label create "agent:in-progress"    --color FBCA04 --description "An agent is working on this right now" --force
gh label create "agent:blocked"        --color B60205 --description "An agent run failed here. Its comment says how to retry" --force
gh label create "agent:queued"         --color FEF2C0 --description "Waiting for the implement-spec chain" --force
gh label create "needs-a-human"        --color FF69B4 --description "The factory stopped here" --force
```

`agent-implement-spec.yml` also creates one `spec:<n>` label per spec it decomposes, to group that spec's tickets. Leave those to the workflow.

These are separate from the triage labels in `docs/agents/triage-labels.md` (`needs-triage`, `ready-for-agent`, …), which the workflows don't read.

## 5. Optional: give the agents a browser

The agents can take screenshots with [`agent-browser`](https://www.npmjs.com/package/agent-browser): of GitHub issues, pull requests and comments the skill writes, or of an application once this repository has one. The workflows attach them to their comments and pull requests. It's off by default: installing Chrome adds about a minute to each run. To turn it on:

```bash
gh variable set AGENT_BROWSER --body true
```

To turn it off again, `gh variable delete AGENT_BROWSER`. Without a browser the agents work from the code and `gh` alone, and the prompts treat screenshots as optional.

The browser on the runner is not signed in to GitHub, so while this repository is private it can capture public pages only.

## 6. Check the schedule

`agent-implement-spec.yml` runs every 15 minutes so that a queue keeps moving without anyone watching it. With no spec labelled `agent:implement-spec`, a run takes seconds and starts no agent. It is still a run, though:

- **Public repository:** Actions minutes are free; nothing to do.
- **Private repository:** each run is billed as at least one minute, so the schedule alone is close to 3,000 minutes a month, more than the 2,000 included in GitHub Free. Either turn the workflow off while no spec is queued, and start specs by hand:

  ```bash
  gh workflow disable agent-implement-spec.yml   # stops the schedule and the labels
  gh workflow enable agent-implement-spec.yml    # back on
  ```

  or make the schedule slower by editing the `cron:` line, e.g. `"0 * * * *"` for hourly.

GitHub also turns scheduled workflows off by itself in a repository with no commits for 60 days.

## 7. Check it works

1. Confirm the workflows are on the default branch, and the secrets and the variable are there (the values are never shown):

   ```bash
   gh workflow list   # the four "Agent — …" workflows; empty means they aren't on main yet
   gh secret list     # CLAUDE_CODE_OAUTH_TOKEN, FACTORY_PAT
   gh variable list   # AGENT_BROWSER, if you set it
   ```

2. Confirm the repository's checks pass locally. The agents run the same ones, and their commits go through the same pre-commit hook:

   ```bash
   npm ci
   npm run check
   ```

3. Open a small, harmless issue, e.g. "README: the Evals section doesn't say where results go", and label it `agent:explore`:

   ```bash
   gh issue create --title "README: the Evals section doesn't say where results go" \
     --body "evals/README.md explains it; README.md's Evals section doesn't." \
     --label "agent:explore"
   gh run watch   # pick the agent-explore run
   ```

   Within a few minutes the issue gets a findings comment and either `agent:implement` (which starts the implementer, then the reviewer) or `needs-a-human`.

## Using it day to day

- **One issue, explored first:** label it `agent:explore`. Label several issues at once and they're explored as one batch, so duplicates are found and closed onto the oldest.
- **One issue you already trust:** label it `agent:implement` directly. After explore stopped at `needs-a-human`, settle the open questions in a comment, then label it `agent:implement` yourself.
- **A pull request:** `agent:review` is added automatically to the agents' own pull requests. Add it by hand to review any other same-repository pull request, or to review again after more pushes. The review reads the issue the pull request closes (`Closes #n` in its body); without one, the spec half of the review says so.
- **A bigger change:** write a spec issue, label it `agent:implement-spec`, and the queue of tickets builds itself one draft pull request at a time. Work one spec at a time; the workflow picks up a single labelled spec.

Agent pull requests stay drafts. Merging is yours.

## When something goes wrong

- **`agent:blocked` on an issue or pull request:** the run failed. The comment links the run and says how to retry: usually, fix the cause, remove `agent:blocked` and add the starting label again.
- **A label went on and nothing ran, or the old behaviour ran:** check that the workflow is on `main`; workflows run from the default branch only. Then check that the label's name is exact. If another workflow added it, check that it used `FACTORY_PAT`: labels added with `GITHUB_TOKEN` start nothing.
- **Fails at the first `gh` call:** `FACTORY_PAT` is missing, expired, not approved by the organisation, or lacks a permission from the table in step 3. A pull request from a fork always fails here, by design.
- **"The pre-commit hook is not installed":** `npm ci` didn't run husky. Check that `package.json` still has `"prepare": "husky"`.
- **The agent can't find the `code-review` or `pr` skill:** the "Install Claude Code" step installs the `mattpocock-skills` plugin from the `mattpocock/skills` marketplace. Check that step's log.
