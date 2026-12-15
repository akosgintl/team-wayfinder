# How teams and agentic tools deliver one feature across several repos

Research for [#56](https://github.com/akosgintl/team-wayfinder/issues/56), feeding [#57](https://github.com/akosgintl/team-wayfinder/issues/57) ("How does one feature span several Child Repos?"). Context: a Run clones the Home Repo and the Child Repos it needs under `repos/<name>/` ([#49](https://github.com/akosgintl/team-wayfinder/issues/49)); tickets are cut by `to-tickets` as tracer-bullet vertical slices (schema, API, UI, tests), each verifiable alone, with end-to-end acceptance criteria per ticket.

This file gathers facts and options with their trade-offs. It makes **no decision**; that belongs to the grilling session on #57.

Sources were read on 2026-12-15. Each claim names its source; "not stated" means the primary source was checked and is silent.

## 1. Bottom line

- **Nothing in the mainstream toolchain merges across Git repositories atomically.** Gerrit's "submit whole topic" is the closest, and even Gerrit says multi-repository topics give no guarantee beyond triggering submission of all changes, with partial submission possible. GitHub merge queues and GitLab merge trains are per branch of one project. Zuul, GitLab MR dependencies and Mergify only enforce **order** (dependency merges first) and, in Zuul's case, **test together**.
- So every practitioner pattern for a cross-repo feature is: **one branch and one PR per repo, linked, merged in a documented order, with each step backward compatible** (expand–contract / parallel change), optionally with **contract tests** and **feature flags** to let each repo merge and deploy alone.
- Agent products that support several repos (Warp Factories, Cursor cloud agents, Devin environments, Copilot cloud sandboxes, Factory Missions, Sourcegraph Batch Changes) all **clone several repos into one workspace** but **still open one PR per repo**. Warp's multi-repository factory guide is the most explicit, and it is close to our Home Repo + `repos/<name>/` design: one issue, one shared branch name, one PR per repo prefixed `[1/2]`, `[2/2]`, cross-linked, provider merged first, "the factory never merges".

## 2. Branches, PRs and merge: what each mechanism actually guarantees

| Mechanism | Scope | What it guarantees | What it doesn't |
|---|---|---|---|
| Gerrit topics + `change.submitWholeTopic` | Changes in one Gerrit instance, any number of repos | Submitting one change in the topic submits all of them; a topic is submittable only when every change in it (and its dependencies) is | For multi-repo topics, "no other guarantees are given"; partial topic submission is possible though "very rare"; no sync to other hosts; topic names aren't namespaced [G1] |
| `repo` tool (AOSP) | Many Git projects behind one manifest | `repo start <branch> [projects]` creates the same branch in several projects; `repo upload -t` uploads them all to Gerrit under one topic ("For related changes, keep all the CLs in the same topic") [R1] | Atomicity is whatever Gerrit provides (above) |
| Zuul `Depends-On:` | Across projects and even across systems (a Gerrit change may depend on a GitHub PR) | A change is tested with its dependencies checked out; in a dependent pipeline with a **shared queue**, dependent changes are enqueued in order and if B fails, A that depends on it is dropped too; cycles only if `allow-circular-dependencies` is set [Z1] | Atomic merge is not stated; without a shared queue the dependency must merge first and the approval may need to be re-issued [Z1] |
| GitLab merge request dependencies | Cross-project ("works even if the merge request is in a different project") | Dependent MR cannot merge until its blockers merge; up to 10 blockers; nested since 16.7 | Ordering only, no all-or-nothing merge; Premium/Ultimate; not preserved on project import/export [GL2] |
| GitLab merge trains | One project | Each queued MR is tested against the MRs ahead of it | No cross-project ordering mentioned [GL1] |
| GitHub merge queue | One protected branch of one repo | Queues PRs into a busy branch after required checks | No cross-repo capability mentioned [GH1] |
| GitHub issue dependencies ("blocked by") | Issues (the REST response can include PR objects) | Records and filters `is:blocked` | Does not gate a PR's merge [GH2] |
| Mergify `Depends-On` | PRs in repos of the same owner | A PR with an open dependency is blocked until that PR merges | Ordering only; third-party [M1] |

**Merge order and backward compatibility.** Fowler's *parallel change* (expand, migrate, contract) is the standard way to make a backward-incompatible interface change safely across independently deployed parts; it "remove[s] the need for complex deployment orchestration of different services" and is an alternative to explicit API versioning [F2]. `to-tickets` already prescribes expand–contract for wide refactors inside one codebase; the same shape applies across repos, where the "expand" lands in the provider repo first. Warp's guide spells out the operational rule: merge the provider PR first, wait for deployment, then merge the consumer; revert in reverse; "Merging the consumer first can break it because the deployed provider does not yet serve the required contract" [W1].

**The monorepo alternative.** The usual argument for a monorepo is exactly that a cross-cutting change becomes one atomic commit. The well-known source is Potvin and Levenberg, "Why Google Stores Billions of Lines of Code in a Single Repository" (CACM, 2016); its page refused automated fetching here, so its claims are not quoted. In our setting the Home Repo plus `repos/<name>/` checkout gives the agent a monorepo-like *workspace*, but not a monorepo's atomic *commit*.

## 3. Decoupling: contracts and flags

**Consumer-driven contract tests (Pact).** Each side is tested in isolation against a contract generated by the consumer's tests; provider behaviour no consumer uses "is free to change without breaking tests" [P1]. The Pact Broker's `can-i-deploy` checks, before deploying a version, that it has a successful verification against the versions already in the target environment (exit 0 or 1), in both directions; `record-deployment` records what is where [P2]. **Pending pacts** let a consumer publish a new expectation from a feature branch without failing the provider's build; the consumer stays blocked by `can-i-deploy` until the provider verifies it [P3]. That gives a consumer-first workflow in which each repo's PR merges on its own and the *contract* carries the cross-repo coupling. Pact's own limits: it is for integrations where you "control the development of both the consumer and the provider"; it is not for public APIs, pass-through APIs, provider functional testing, or teams without "good communication channels" [P4].

**Feature flags (release toggles).** Toggles separate "[feature] release from [code] deployment", let in-progress features sit on mainline while it stays deployable, and should be temporary ("not stick around much longer than a week or two"); they carry inventory cost, so teams add a removal task when they create one [F1]. Fowler also notes a client-side toggle "decouples the release of the supplier from the client" [F2]. For us: a UI repo can merge a slice behind a flag before the API repo ships, and turning the flag on becomes the end-to-end moment.

## 4. Agentic tools: how they scope one task over several repos

| Product | Workspace | PRs | Review / merge |
|---|---|---|---|
| **Warp Factories** (multi-repository factory guide) [W1] | Every run checks out the factory's repositories under `/workspace`; one runner image with every repo's toolchain and per-repo dependency prefetch | One issue per coordinated change; one shared branch name across repos (e.g. `factory/118-order-status`); **one PR per repo**: "Cross-repository changes are not atomic"; titles `[1/2]`, `[2/2]`; each PR links the issue and the other PR and states merge order; foreman posts a summary comment | A review stage checks only that the PRs agree and can merge safely in order; "The factory never merges"; provider additions must be backward compatible (contract diff additions only); consumer checked against provider branch and current `main`; a breaking change gets a comment, no branch |
| **Cursor cloud agents** (formerly background agents) [C1] | Multi-repo environments: "The agent can inspect the full workspace, make coordinated changes, and open pull requests in the repos it changes"; needs read-write access to the repo and dependent repos | One PR per changed repo (branch details across repos not stated) | "merge-ready PRs with artifacts" (screenshots, video, logs); human takes over the remote desktop to test. Note: the docs URL now redirects to a "Grok Build" page with Cursor-branded content |
| **GitHub Copilot** [GH3][GH4] | Coding agent on GitHub Actions: "can only make changes in the repository specified when you start a task"; sessions in a cloud sandbox "can work across multiple repositories" (Copilot "clones each one into the sandbox") | "can open one pull request per task" (how that combines with several repos is not stated) | Normal PR review |
| **Devin** [D1] | An environment clones every configured repo (up to 10 concurrently) into `~/repos/<repo-name>` and runs each repo's blueprint in order | Multi-repo PR behaviour not stated in the pages read | Not stated |
| **Factory (Missions)** [FA1] | Large projects split into independent subtasks, one Droid each, "across dozens of repositories" | Features may ship as multiple PRs | Product page only; no technical docs found on the mechanics |
| **Sourcegraph Batch Changes** [S1] | A batch spec selects repos and runs one script in a container per repo | One changeset (PR/MR) per repo, previewed then published | Tracked together (reviews, CI, merge status) on one page; each changeset merged on its code host "as usual". Built for one *mechanical* change fanned out, not a feature with different work per repo |

Common pattern: **workspace = many repos, delivery unit = one PR per repo, coordination = links + order + a human merge.** None of them merge atomically.

## 5. Slicing and acceptance criteria: the options

The tension: `to-tickets` wants each ticket to be a vertical slice, verifiable alone, with end-to-end acceptance criteria. When the UI is in Child Repo A and the API in Child Repo B, "verifiable alone" and "one repo, one PR" pull apart. The options seen in the sources:

**Option A: one ticket spans several repos (vertical slice kept whole).**
The ticket stays the full tracer bullet; the Run clones every Child Repo it needs and opens one PR per repo, linked and ordered (the Warp pattern [W1]; also Cursor [C1]). End-to-end acceptance criteria stay on the ticket, verified in the Run's multi-repo workspace before PRs go out.
- Gains: keeps `to-tickets` unchanged; the AC is genuinely end-to-end; matches what multi-repo agent products do.
- Costs: the ticket is "done" only when several PRs have merged in order, so the tracker needs a notion of a ticket with N PRs; merge is not atomic, so between the first and last merge the system is in a mixed state that must be safe (expand-first, or behind a flag); review covers several repos at once; a human (or tool) must enforce merge order since GitHub has no native cross-repo PR gate [GH1][GH2]; larger context per Run.

**Option B: split per repo; each ticket points at one repo.**
A horizontal cut along repo lines (e.g. "API: add endpoint", "UI: call endpoint"), with blocking edges between them.
- Gains: one ticket = one repo = one PR; simplest Run, branch and review model; matches the single-repo Copilot coding agent [GH3].
- Costs: contradicts the vertical-slice rule; the provider ticket has no user-visible end-to-end behaviour, so its AC degrades to contract or API-level checks; the end-to-end AC needs a home (the consumer ticket, a final integrate-and-verify ticket, or the parent issue).

**Option C: per-repo tickets, contract-first, with the end-to-end AC in a final verify ticket.**
`to-tickets` already describes this shape for wide refactors: batches share an integration point and "all block a final integrate-and-verify ticket; green is promised only there". Applied across repos: a contract ticket (schema/OpenAPI/Pact in the Home Repo or the provider), per-repo tickets verified against the contract (Pact pending pacts and `can-i-deploy` [P2][P3]), and a final ticket carrying the end-to-end AC.
- Gains: each per-repo ticket is independently verifiable (against the contract) and independently mergeable; the coupling is explicit and machine-checked.
- Costs: contract tooling (Pact Broker or equivalent) to set up and run; an extra ticket per feature; Pact doesn't fit public APIs or pass-through APIs [P4]; the end-to-end AC is still deferred to the last ticket.

**Option D: one ticket spans repos, but each repo's PR is made independently mergeable (flags plus expand–contract).**
A variant of A that removes the ordering hazard: the provider change is additive/backward compatible and the consumer change sits behind a flag [F1][F2], so PRs can merge in any order and the AC is checked when the flag is turned on.
- Gains: keeps the vertical slice and the end-to-end AC; no atomic-merge need.
- Costs: flag lifecycle (create, flip, remove) adds tickets or steps; flag debt if removal is forgotten; "done" vs "released" becomes two states.

**Option E: a cross-repo gate in CI (Zuul-style).**
Test linked PRs together and enforce order with a gating system (Zuul `Depends-On` with a shared queue [Z1], GitLab MR dependencies on Premium [GL2], Mergify `Depends-On` [M1]).
- Gains: the strongest automated protection against merging an incompatible pair.
- Costs: new infrastructure (Zuul) or a paid tier or third-party app; still not atomic; GitHub has no native equivalent [GH1].

Where end-to-end AC can live, across the options: on the spanning ticket (A, D); on the consumer ticket (B); on a final integrate-and-verify ticket (C, and the wide-refactor rule in `to-tickets`); on the parent issue (B). The Home Repo is a natural place for cross-repo artefacts (contracts, end-to-end tests) since every Run clones it.

## 6. Gaps

- **Atomic cross-repo merge:** no mainstream tool provides it; Gerrit explicitly disclaims it for multi-repo topics [G1].
- **GitHub native cross-repo PR dependencies:** not found; issue dependencies exist but don't gate merges [GH2].
- **Copilot:** how "one pull request per task" applies to a multi-repo cloud sandbox session is not stated [GH3].
- **Devin, Factory:** no first-party page read describes how they open, link or order PRs across repos [D1][FA1].
- **Cursor:** branch naming across repos is not stated; its docs URL now redirects to a "Grok Build" page [C1].
- **Monorepo atomicity argument:** the CACM paper could not be fetched, so it's referenced but not quoted.

## Sources

- [G1] Gerrit, *Submitting Changes Across Repositories by using Topics*: https://gerrit-review.googlesource.com/Documentation/cross-repository-changes.html
- [R1] Android Open Source Project, *Repo command reference*: https://source.android.com/docs/setup/reference/repo
- [Z1] Zuul, *Project Gating* (cross-project dependencies): https://zuul-ci.org/docs/zuul/latest/gating.html
- [GL1] GitLab, *Merge trains*: https://docs.gitlab.com/ci/pipelines/merge_trains/
- [GL2] GitLab, *Merge request dependencies*: https://docs.gitlab.com/user/project/merge_requests/dependencies/
- [GH1] GitHub, *Merging a pull request with a merge queue*: https://docs.github.com/en/pull-requests/collaborating-with-pull-requests/incorporating-changes-from-a-pull-request/merging-a-pull-request-with-a-merge-queue
- [GH2] GitHub, *Creating issue dependencies*: https://docs.github.com/en/issues/tracking-your-work-with-issues/using-issues/creating-issue-dependencies ; changelog: https://github.blog/changelog/2025-08-21-dependencies-on-issues/
- [GH3] GitHub, *About Copilot coding agent*: https://docs.github.com/en/copilot/concepts/agents/coding-agent/about-coding-agent
- [GH4] GitHub, *About cloud sandboxes*: https://docs.github.com/en/copilot/concepts/security-governance-and-network-settings/about-cloud-sandboxes
- [M1] Mergify, built-in merge protections (`Depends-On`): https://docs.mergify.com/merge-protections/builtin
- [P1] Pact, *Introduction*: https://docs.pact.io/
- [P2] Pact, *Can I Deploy*: https://docs.pact.io/pact_broker/can_i_deploy
- [P3] Pact, *Pending pacts*: https://docs.pact.io/pact_broker/advanced_topics/pending_pacts
- [P4] Pact, *What is Pact good for?*: https://docs.pact.io/getting_started/what_is_pact_good_for
- [F1] Pete Hodgson (martinfowler.com), *Feature Toggles*: https://martinfowler.com/articles/feature-toggles.html
- [F2] Danilo Sato (martinfowler.com), *ParallelChange*: https://martinfowler.com/bliki/ParallelChange.html
- [W1] Warp, *Multi-repository factory*: https://docs.warp.dev/factories/guides/multi-repository-factory
- [C1] Cursor, *Cloud Agents*: https://cursor.com/docs/cloud-agent (redirects to https://docs.grok.com/build/agents-window/cloud-agent)
- [D1] Devin, *Enterprise environment overview*: https://docs.devin.ai/enterprise/environment-management/overview
- [FA1] Factory, *Missions* (product page): https://factory.com/product/missions
- [S1] Sourcegraph, *Batch Changes*: https://sourcegraph.com/docs/batch-changes
- Potvin & Levenberg, *Why Google Stores Billions of Lines of Code in a Single Repository*, CACM 2016: https://cacm.acm.org/research/why-google-stores-billions-of-lines-of-code-in-a-single-repository/ (not fetched; 403)
