# The agentic software-delivery landscape, and what to learn from it

Research for "Research: the agentic software-delivery landscape and what to learn from it" (#38, child of map #37).
Sources were checked on 2026-12-06 and are primary wherever possible: official docs, GitHub repos, vendor
blogs and authors' own writing. Two secondary sources are used on purpose and labelled: Birgitta Böckeler's
article on martinfowler.com, used for its SDD taxonomy, and a news article on the Cursor acquisition.
**UNVERIFIED** marks any claim I could not trace to a primary source.

No tool is chosen here; Phase 0 makes no tool decisions. Prices appear only where they show the shape of a
product.

**Key to the per-product sections.** Each product gets one entry with these seven fields:

| Field | What it answers |
| --- | --- |
| **What it is** | A short description. |
| **Stages** | Which SDLC stages it covers, out of intake, triage, discovery, spec, decompose, implement, test, review, merge, deploy and feedback. |
| **Slots** | Which factory slots it fills: ticket tracker, ticket source, chat, orchestrator, runner + harness, test environment, deploy platform, observability, git host. |
| **HITL** | Its stance on human-in-the-loop. |
| **Quality** | How it measures agent quality: evals, metrics, hill climbing. |
| **Lock-in** | How vendor-locked it is. |
| **Steal** | The one idea worth stealing. |

## Short answer

1. **Everyone has converged on the same skeleton.** Work comes in through a tracker, chat or webhook. An
   orchestrator claims it, runs one isolated agent run per work item in a disposable workspace, and ends at
   a PR or a handoff state that a human acts on. OpenAI Symphony, Warp Factories, Factory Droids,
   GitHub Agent HQ, Devin, Linear's agent platform, OpenHands and Claude Code (GitHub Actions and cloud
   sessions) all follow it. Our `software-factory` vocabulary (task, trigger, run, runner, ticket tracker,
   orchestrator) describes the market well.
2. **The portable layer is now a set of open standards.** MCP, AGENTS.md and Agent Skills (SKILL.md) are
   all stewarded by the Linux Foundation's Agentic AI Foundation. ACP (Agent Client Protocol) is emerging
   as the way to drive *any* harness. Almost every product reads AGENTS.md and speaks MCP, so swapping
   harnesses per task (Claude ↔ Codex ↔ Grok) is realistic.
3. **Humans move upstream.** The products that think hardest about humans put the gate at the spec or plan,
   not at the code: HumanLayer's ACE-FCA/QRSPI, Spec Kit, Kiro, BMAD, OpenSpec and Warp Factories. Merge
   stays human by default everywhere, enforced by branch protection, not by the agent's own good behaviour.
4. **Few products measure quality, and the ones that do differ widely.** Strongest:
   - Anthropic's eval guidance: capability vs regression suites, pass@k vs pass^k.
   - Warp Factories: scorers, observer agents, benchmarks of configurations.
   - Devin Session Insights: a post-mortem on every run.
   - Tessl: with-skill vs without-skill evals, plus verifiers.

   Review tools turn feedback into memory: CodeRabbit Learnings, Cursor/Grok Build Bugbot rules and
   acceptance rate, Greptile reactions. Most others publish only benchmark marketing (Terminal-Bench,
   SWE-bench).
5. **The market is moving fast; three moves affect planning.**
   - Cursor now sits under xAI/SpaceX and its docs redirect to "Grok Build".
   - Google Jules shuts down on 2026-12-31.
   - HumanLayer's original approval SDK is deprecated.

   Lesson: **bind the factory to standards, not to products.**

## 1. Overview matrix

Legend: ● core, ◐ partial or through an integration, blank = not covered.

| Product | Intake | Triage | Disc. | Spec | Decomp. | Impl. | Test | Review | Merge | Deploy | Feedback |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| OpenAI Symphony | ● | ◐ | | | | ● | ◐ | ◐ | ◐ | | |
| OpenAI Codex family | ◐ | | | | | ● | ● | ● | ◐ | | |
| xAI Grok (Grok Build) | | | | ◐ | | ● | ◐ | ◐ | | | |
| Anthropic Claude Code family | ◐ | ◐ | ◐ | ◐ | | ● | ● | ● | | | ◐ |
| HumanLayer (ACE-FCA, QRSPI) | ◐ | | ● | ● | ● | ● | | ◐ | | | |
| Factory (Droids) | ● | ● | ◐ | | | ● | ● | ● | ◐ | | ● |
| Warp (ADE, Oz, Factories) | ● | ● | ◐ | ● | ● | ● | ◐ | ● | ◐ | | ◐ |
| Port | ● | ● | ● | | | | | | | ◐ | ● |
| Backstage | | | ● | | | ◐ | | | | ◐ | |
| Tessl | | | | ● | | ● | ● | ● | | | ◐ |
| GitHub Spec Kit | | | | ● | ● | ● | ● | | | | |
| AWS Kiro | | | | ● | ● | ● | ● | | | | |
| BMAD Method | | | ● | ● | ● | ● | ● | ● | | | ◐ |
| OpenSpec | | | ◐ | ● | ● | ● | ◐ | | | | |
| GitHub Copilot agent + Agent HQ | ● | ◐ | | | | ● | ● | ● | ● | | |
| CodeRabbit | | ◐ | | | | ◐ | ◐ | ● | | | ● |
| Greptile | | | | | | | | ● | | | ◐ |
| Graphite | | | | | ● | | | ● | ● | | |
| PR-Agent (ex-Qodo) | | | | | | | | ● | | | |
| Devin | ● | | ● | | ◐ | ● | ● | ● | | | ● |
| Cursor / Grok Build agents + Bugbot | ◐ | | | | | ● | ● | ● | | | ◐ |
| OpenHands | ◐ | | | | ◐ | ● | ◐ | | | | |
| Amp | | | | | | ● | | ◐ | | | |
| Linear (Agents in Linear) | ● | ● | | | | ◐ | | ◐ | | | |
| Aider | | | | | | ● | ◐ | | | | |

**Deploy is almost empty.** No agentic SDLC product here owns deployment. Deploy stays with CI/CD and
platform tools, which is why part iii of the map is a separate learning track. Port and Backstage touch it
only through self-service actions and templates.

## 2. The products the driving dev named

### 2.1 OpenAI Symphony (and its SPEC)

- **What it is.** An Apache-2.0 repo, https://github.com/openai/symphony. Its README describes it as turning
  "project work into isolated, autonomous implementation runs, allowing teams to manage work instead of
  supervising coding agents". The main artifact is a **language-neutral `SPEC.md`**. The README suggests you
  "tell your favorite coding agent to build Symphony" from it. There is also an experimental reference
  implementation in Elixir. The README calls the project "a low-key engineering preview for testing in
  trusted environments".
- **What SPEC.md defines.** Source: https://github.com/openai/symphony/blob/main/SPEC.md.
  - **Purpose:** "Define a service that orchestrates coding agents to get project work done". Concretely,
    a long-running service that reads work from an issue tracker, creates an isolated workspace for each
    issue, and runs a coding-agent session in it.
  - **Scope:** "Symphony is a scheduler/runner and tracker reader." Writing to the tracker (state changes,
    comments, PR links) is left to the agent, through adapter tools that run inside Symphony, so "the child
    receives tool results, not a raw token".
  - **Entities:** Issue (normalized work item), Workflow Definition, Workspace (one per issue identifier),
    Run Attempt, Live Session, Retry Entry, and Orchestrator Runtime State. The orchestrator is the only
    component that changes scheduling state.
  - **`WORKFLOW.md` is policy that lives in the repo.** It has YAML front matter (tracker, polling,
    workspace, hooks, agent) plus a Markdown prompt template. Rendering is strict: an unknown variable
    fails the attempt. The file is hot-reloaded without a restart.
  - **Two sets of states:**
    - Tracker states use the provider's own names, configured as `active_states` and `terminal_states`.
    - Internal claim states are `Unclaimed → Claimed → Running → RetryQueued → Released`.

    Dispatch is ordered by priority, then age, then ID. It is filtered by required labels and capped by a
    concurrency limit.
  - **The tracker interface is read-only:** `fetch_issues_by_states` and `fetch_issues_by_ids`. The
    reference implementation has adapters for Linear, GitHub Issues and Jira. Its Linear workflow expects
    custom statuses "Rework", "Human Review" and "Merging".
  - **Workspaces** are deterministic per issue, reused between runs, and not deleted after success. They
    have lifecycle hooks: `after_create`, `before_run`, `after_run`, `before_remove`.
  - **Retries:**
    - After a normal exit, a quick "continuation retry" checks whether the issue is still active.
    - Failures back off exponentially.
    - A stall timeout kills and retries a run that has gone quiet.
    - Every tick reconciles state: an issue that reached a terminal state has its run stopped and its
      workspace cleaned.
  - **No database.** Scheduler state lives in memory and is rebuilt from the tracker and the filesystem
    after a restart.
  - **Human handoff:** "A successful run can end at a workflow-defined handoff state (for example
    `Human Review`), not necessarily `Done`."
  - **Proof of work** is not in the spec. Only the README demo mentions it: CI status, PR review feedback,
    complexity analysis and walkthrough videos, after which agents "land the PR".
- **Stages:** intake and triage (through state and label filters), implement, and handoff to review and
  merge. Merge happens through an agent skill. Deploy and feedback are not covered.
- **Slots:** orchestrator, with a pluggable tracker and runner/harness. Observability is limited to logs
  and an optional dashboard; a rich UI and a multi-tenant control plane are non-goals.
- **HITL:** the tracker is the control plane, and humans manage tickets. The spec deliberately mandates no
  approval policy, but each implementation must document its posture. It also says to treat "harness
  hardening as part of the core safety model".
- **Quality:** nothing in the spec. OpenAI's companion essay "Harness engineering"
  (https://openai.com/index/harness-engineering/) puts quality in the harness:
  - "Golden principles" enforced by linters.
  - Background agents that open cleanup PRs.
  - Review that is almost entirely agent-to-agent.

  It reports about 1,500 PRs from 3 to 7 engineers over 5 months.
- **Lock-in:** the spec and its tracker adapters are neutral. The runner protocol, however, assumes the
  Codex app-server (`codex app-server` is the default command and a listed dependency).
- **Steal:** **the tracker is the only state store, and the workflow policy is a versioned file in the
  repo.** A run succeeds when it reaches the *next handoff state*, not when it reaches "Done". The SPEC
  is also a reusable model of a spec that agents can build from.

### 2.2 OpenAI Codex ecosystem

- **What it is.** One agent family with several surfaces:
  - Codex Cloud: one sandbox per task, ending in a diff or PR.
  - Codex CLI: Apache-2.0, https://github.com/openai/codex.
  - IDE extension and desktop app.
  - GitHub code review.
  - Slack: `@ChatGPT` delegates to Codex Cloud.
  - Linear: assign an issue to Codex or @mention it; triage rules can route issues automatically.
  - Codex SDK and app-server, for CI/CD.
  - OpenAI Agents SDK.

  Sources: https://learn.chatgpt.com/docs/cloud, https://learn.chatgpt.com/docs/third-party/github,
  https://developers.openai.com/codex/integrations/linear, https://learn.chatgpt.com/docs/codex-sdk.
- **Stages:** intake (Slack, Linear), implement, test (in the sandbox), review, merge through a PR. Deploy is
  not covered.
- **Slots:** runner + harness, chat, review bot on the git host, ticket-source connector. Orchestration
  comes from Symphony or the SDK.
- **HITL:**
  - Sandbox modes: `read-only`, `workspace-write`, `danger-full-access`.
  - Approval policies: `on-request`, `never`.
  - Code review deliberately "flags only P0 and P1 issues".
  - Linear notifies a person when Codex needs input or the work is ready for review.

  Source: https://learn.chatgpt.com/docs/sandboxing.
- **Quality:** the hosted Evals API and trace-grading dashboard **shut down on 2026-11-30**
  (https://developers.openai.com/api/docs/guides/evals.md). The current guidance uses Agents SDK traces,
  plus before-and-after case suites that check both the final output and the intermediate actions, and
  points to Promptfoo (https://developers.openai.com/api/docs/guides/agent-evals).
- **Lock-in:**
  - The CLI and Agents SDK are open source. The Agents SDK is "provider-agnostic"; the CLI supports custom
    model providers, including Ollama and Bedrock.
  - MCP and AGENTS.md are supported: files can be nested, the closest one wins, and the default size cap
    is 32 KiB.
  - Cloud, Slack, Linear and review are ChatGPT-plan SaaS.
- **Steal:** **a reviewer limited to P0 and P1 findings** that reads its review rules from AGENTS.md.
  The noise budget is part of the product. Also: AGENTS.md as a layered, path-scoped instruction file.

### 2.3 xAI Grok ecosystem

- **What it is.**
  - **Models.** grok-code-fast-1 is "a speedy and economical reasoning model that excels at agentic
    coding" (https://spacexsi.com/news/grok-code-fast-1, which x.ai redirects to). Grok 4.5 is now in
    GitHub Copilot
    (https://github.blog/changelog/2026-08-05-grok-4-5-is-now-available-in-github-copilot/).
  - **Grok Build CLI.** A first-party terminal agent with plan mode, parallel subagents in worktrees,
    headless `-p` and ACP (https://grok.com/news/grok-build-cli).
  - **API tools.** Web search, X search, code execution and remote MCP
    (https://docs.x.ai/developers/tools/overview.md).
  - **Cursor.** Since the 2026 SpaceX/xAI acquisition (TechCrunch, secondary:
    https://techcrunch.com/2026/06/16/spacex-to-acquire-cursor-for-60b-in-stock-days-after-blockbuster-ipo/),
    Cursor's docs 308-redirect to `docs.grok.com/build/...`. I checked the redirect myself. Cursor's cloud
    agents and Bugbot are therefore now effectively part of the xAI ecosystem; see §3.3.
- **Stages:** implement and test locally, with spec work via plan mode. Through the Cursor-derived products
  it also reaches cloud implementation and review.
- **Slots:** model plus runner + harness. Everything else comes from third parties.
- **HITL:** plans are approved and edited before execution, and diffs are reviewed. xAI's remote-MCP docs
  say OpenAI-style `require_approval` is "not currently supported".
- **Quality:** 70.8% on SWE-bench Verified with an internal harness. xAI says benchmarks "don't fully
  reflect" real-world engineering, so it pairs them with **routine human assessments** and tracks
  tokens per second and a cache-hit rate above 90%.
- **Lock-in:**
  - The model and the CLI are proprietary.
  - Grok Build supports AGENTS.md, plugins, hooks, skills, MCP and ACP "out of the box".
  - The API is compatible with OpenAI's Responses API.
  - Whether Grok Build can run non-xAI models is UNVERIFIED.
- **Steal:** **combine benchmarks with routine human end-to-end assessments**, and treat speed and cost
  (tokens per second, cache hits) as first-class agent-quality metrics.

### 2.4 Anthropic / Claude ecosystem

- **What it is.**
  - **Claude Code** runs in the terminal, IDEs, desktop, web and mobile. It reads CLAUDE.md (and
    AGENTS.md) and has skills, hooks, subagents and plugins. It also offers headless `claude -p`,
    background agents, cloud scheduled tasks triggered by API or GitHub events, and Slack (Claude Tag)
    (https://code.claude.com/docs/en/overview).
  - **Agent SDK:** the same engine as a library.
  - **`claude-code-action@v1`:** `@claude` in issues and PRs makes it implement, push and open PRs. It can
    also run any prompt or skill on any GitHub event
    (https://code.claude.com/docs/en/github-actions.md).
  - **Code Review (Team/Enterprise):** several agents look for issues in parallel, a verification step
    filters false positives, and findings are ranked by severity before they are posted as inline comments
    and a check run (https://code.claude.com/docs/en/code-review.md).
- **Standards:**
  - MCP joined the Agentic AI Foundation (AAIF) on 2025-12-09, together with goose and AGENTS.md
    (https://blog.modelcontextprotocol.io/posts/2025-12-09-mcp-joins-agentic-ai-foundation/).
  - Agent Skills (SKILL.md) was donated to AAIF on 2026-10-22
    (https://www.anthropic.com/news/donating-agent-skills-to-the-agentic-ai-foundation).
- **Stages:** triage, implement, test, review, and feedback (CI-failure analysis on a schedule). Merge and
  deploy stay with humans and CI.
- **Slots:** runner + harness (its strongest point), chat, and git-host integration. Orchestration comes
  through the SDK, subagents and cloud sessions.
- **HITL:**
  - Code Review "doesn't approve or block" unless an approvals policy opts in.
  - Only users with write access can trigger the Action, and bot actors are rejected.
  - "Building effective agents" recommends checkpoints and stopping conditions
    (https://www.anthropic.com/engineering/building-effective-agents).
- **Quality:** "Demystifying evals for AI agents"
  (https://www.anthropic.com/engineering/demystifying-evals-for-ai-agents) is the most rigorous primary
  source in this survey:
  - Prefer deterministic graders, use LLM graders where needed, and calibrate with humans.
  - Separate **capability evals** (low pass rate, room to climb) from **regression evals** (near 100%).
    Move saturated capability evals into the regression suite.
  - Use **pass@k** when one success is enough and **pass^k** when consistency is required.
  - Start with 20–50 tasks drawn from real failures, and read the transcripts.
- **Lock-in:**
  - The model is Claude only, but it can be served through Bedrock, Vertex or Foundry.
  - The surrounding layer (MCP, Skills, AGENTS.md) is vendor-neutral.
  - Code Review is GitHub-only and runs on Anthropic infrastructure.
- **Steal:** **the capability-vs-regression eval split, with pass^k as the bar for anything the factory
  runs unattended.** This is the hill-climbing mechanism the map asks for. Second: a reviewer that finds,
  then verifies, then ranks.

### 2.5 HumanLayer / Dex Horthy (12-factor agents, ACE-FCA)

- **What it is.**
  - **12-Factor Agents** (https://github.com/humanlayer/12-factor-agents) is a set of principles for
    production agents:
    1. Natural language to tool calls.
    2. Own your prompts.
    3. Own your context window.
    4. Tools are just structured outputs.
    5. Unify execution and business state.
    6. Launch, pause and resume with simple APIs.
    7. Contact humans with tool calls.
    8. Own your control flow.
    9. Compact errors into the context window.
    10. Small, focused agents.
    11. Trigger from anywhere, meet users where they are.
    12. The agent is a stateless reducer.

    Honorable mention: pre-fetch context.
  - **ACE-FCA** ("Advanced Context Engineering for Coding Agents") is a Research → Plan → Implement
    workflow built on **frequent intentional compaction**. It keeps context use at about 40–60% and writes
    each phase's output to a file
    (https://github.com/humanlayer/advanced-context-engineering-for-coding-agents/blob/main/ace-fca.md).
    The current site markets a successor called "QRSPI", in which "every phase is a place to push back".
    Its exact stages are UNVERIFIED.
  - **The legacy `.claude/commands`** (at the `legacy-final` tag) include:
    - `research_codebase`, which must "ONLY describe what exists".
    - `create_plan`, `implement_plan`, `validate_plan`.
    - `create_handoff` and `resume_handoff`.
    - Linear and PR helpers.
  - **The product today** is a "multiplayer coding agent IDE and cloud". It runs Claude Code, Codex,
    OpenCode or Pi on your own machines (https://www.humanlayer.dev/).
  - **The original human-approval SDK is deprecated.** The repo was reset on 2026-10-22 and the old code
    lives on the `legacy` branch.
- **Stages:** discovery (research), spec and decompose (plan), implement, review of plans; Linear intake in
  the legacy commands.
- **Slots:** orchestrator and team UI on top of third-party harnesses and your own compute.
- **HITL:** the strongest stance in the survey: "Do not outsource the thinking." Humans review **research
  and plans, not code**, because "a bad line of a plan could lead to hundreds of bad lines of code" and a
  200-line plan is something a human can actually read.
- **Quality:** anecdotes only (a BAML bug fix, about 35k LOC in about 7 hours), including an honest account
  of failures. There is no eval framework.
- **Lock-in:** low: Apache-2.0, works with several harnesses, bring your own key.
- **Steal:** **review the plan, not the diff.** Separate research, plan and implement into phases, each
  with a written artifact, and compact context into files between phases. Also factor 7: contacting a
  human is just another tool call, and the run ends there, which matches our "a run never waits for a
  human" rule.
- **Note:** Dex Horthy's affiliation is unclear. AI Engineer lists him at Factory, Latent Space as
  HumanLayer's CEO.

### 2.6 Factory (factory.com, formerly factory.ai)

- **What it is.** "Droid" is a single agent that "runs the same everywhere": desktop, web, CLI, headless
  `droid exec`, cloud sessions and "Droid Computers". It scales "from a single session to an automated
  SDLC". Workstreams run "a team of agents in parallel". It also has skills, hooks, MCP, AGENTS.md and
  Wikis (https://docs.factory.com/). The older lineup of one Droid per role (code, review, reliability,
  knowledge) has become one Droid plus automation templates.
- **Stages:** nearly end-to-end, through templates (https://factory.com/product/automations):
  - Intake and triage: Slack Ticket Filer, New Issue Investigator.
  - Implement: Ticket to PR, Slack Bug Fixer.
  - Test: Test Coverage.
  - Review: PR Reviewer, Review Comment Fixer.
  - CI: CI Failure Triage.
  - Incidents: Sentry/Datadog/PagerDuty alert responder.
  - Knowledge: Docs Refresh.

  Triggers are schedules, Slack, GitHub events and webhooks. Deploy is not covered.
- **Slots:** orchestrator, runner + harness, test environment (Droid Computers), chat and tracker
  integrations.
- **HITL:** lighter. Automations open PRs "when safe", and oversight comes from run visibility plus an
  **auto-pause after 5 consecutive failures**. The "agent-native development" essay keeps architectural
  decisions and guardrails with humans (https://factory.com/build-with-agents).
- **Quality:** benchmark claims. On Terminal-Bench (Sept 2025) Factory scored 58.75%, against Claude Code at
  43.2% and Codex CLI at 42.8%, with the claim that "agent design, not just choice of model, is the decisive
  factor" (https://factory.com/news/terminal-bench). It prefers "automatic, objective verification over
  manual review". No customer-facing eval tooling was found.
- **Lock-in:** model-agnostic (Anthropic, OpenAI, Google, xAI, open models, custom endpoints with your own
  key). The platform is proprietary; whether the CLI source is closed is UNVERIFIED.
- **Steal:** **a catalogue of trigger→action automation templates, each mapped to one SDLC stage, with an
  automatic circuit breaker.** And its rule of thumb: "You cannot delegate what you cannot define."

### 2.7 Warp (warp.dev)

- **What it is.** Three layers:
  - **Warp 2.0, the "Agentic Development Environment"** (2025-06): terminal, editor, multithreaded agents,
    shared rules, MCP
    (https://www.warp.dev/blog/reimagining-coding-agentic-development-environment).
  - **Oz** (2026-02): cloud agent orchestration through CLI, web, API/SDK and schedules. Warp says "Oz is
    writing 60% of our PRs"
    (https://www.warp.dev/blog/oz-orchestration-platform-cloud-agents).
  - **Warp Factories** (2026-08, closed beta): "open infrastructure for building your own software
    factory" (https://warp.dev/blog/open-infrastructure-for-building-a-software-factory). This is the
    product closest to what map #37 describes. Its building blocks
    (https://docs.warp.dev/factories/how-factories-work.md):
    - Definition files, which can live in your GitHub repo.
    - **Workers:** the Foreman, a Lifecycle worker and a Researcher.
    - **Blueprints:** stage order and gates.
    - **Work items** that keep their identity "from intake to handoff".
- **Stages:** intake, triage, spec, plan, implement, review and merge handoff. Deploy is not covered.
- **Slots:** orchestrator (Foreman), runner + harness (hosted or self-hosted), chat (Slack), tracker skills
  (Linear, Jira), git host (GitHub), and a built-in scoring and benchmarking layer.
- **HITL:** "A factory pauses when a person needs to decide". By default it pauses at **spec approval,
  questions, and merge**, and branch protection can make merges human-only. The ADE has configurable
  autonomy and command allow/deny lists.
- **Quality:** the most built-in of any product here:
  - **Scorers** rate runs on token spend, code quality and defects.
  - **Observer agents** propose self-improvement PRs, and "nothing is adopted on its own".
  - **Benchmarks** compare model and harness configurations on fixed tasks.
- **Lock-in:** moderate:
  - Harness choice: Warp Agent, Claude Code or Codex.
  - Bring your own inference.
  - AGENTS.md is the default rules file; WARP.md still works and wins if both exist.
  - The Factories platform itself is closed.
- **Steal:** **factory-as-code, plus a factory that improves itself through PRs.** Definitions and
  blueprints are reviewed like code. Scorers and observers propose changes to the factory as PRs that a
  human merges. This is the "fix-the-factory" and "retro" roadmap items as product features.

### 2.8 Port (port.io)

- **What it is.** An internal developer portal that now calls itself an "agentic engineering platform": a
  governance layer over AI agents, built on its "Context Lake" (the software catalog). Port does not supply
  coding agents. It governs other agents: Claude Agent SDK, OpenAI Agents SDK, Bedrock, Cursor cloud
  agents (https://docs.port.io/ai-agents/overview).
- **Stages:** intake and triage (workflows), discovery (catalog as context), deploy (self-service
  actions), feedback (scorecards).
- **Slots:** a governance-flavoured orchestrator, and the context source for every agent. Its hosted MCP
  server exposes the catalog and actions as tools.
- **HITL:** each workflow "can include approval and guardrail requirements", and autonomy stays within the
  boundaries the platform team sets.
- **Quality:**
  - A registry of agents, skills and MCP servers, each with an owner and a status.
  - "AgentOps" tracking of return on investment and skill adoption
    (https://docs.port.io/agent-management/overview/).
  - Scorecards with Bronze, Silver and Gold levels (https://docs.port.io/scorecards/overview).

  No eval metrics per agent were found.
- **Lock-in:** agent-neutral, connected over MCP; the platform is SaaS.
- **Steal:** **agents call the same governed self-service actions as humans**, through a narrow
  per-agent ("virtual") MCP server. **Scorecards** give the hill-climbing ratchet something to measure.

## 3. Wider landscape

### 3.1 Spec-driven development (SDD) toolkits

**Taxonomy.** Birgitta Böckeler's "Understanding Spec-Driven-Development: Kiro, spec-kit, and Tessl"
(martinfowler.com, 2025-10-15, secondary but high-trust,
https://martinfowler.com/articles/exploring-gen-ai/sdd-3-tools.html) defines three levels:

- **Spec-first:** a spec is written before the task and guides that one task.
- **Spec-anchored:** the spec is kept and evolved together with the feature.
- **Spec-as-source:** humans edit only the spec, never the code.

She found every tool to be spec-first in practice. Her warnings:

- One workflow is forced on every size of task.
- Reviewing the markdown can cost more than reviewing the code.
- Agents ignore or over-apply instructions, which gives a "false sense of control".
- The approach risks repeating the inflexibility of model-driven development.

| Tool | Key concepts | Human gates | Quality | Lock-in | Steal |
| --- | --- | --- | --- | --- | --- |
| **Tessl** (tessl.io) | Started as a spec registry with 10k+ "usage specs" plus a framework where specs map one-to-one to code files. Has pivoted to an "agent enablement platform": a skills registry, scheduled "loops" (code review, vulnerability fixes), a "factory" made of loops, evals. SDD now lives on as the plugin `tessl-labs/spec-driven-development`, with `.spec.md` files whose YAML `targets` name code files and links like `[@test] path` | "Never begin implementation without an approved spec" | **Strong.** Evals of with-skill vs without-skill runs. Test variants compare models, agents and skill versions. Verifiers are LLM-judge binary checklists: `warn` is advisory, `error` blocks the PR (https://docs.tessl.io/llms.txt) | Proprietary SaaS. Works with several agents; skills are plain files in the repo | **Requirement-to-test links that a machine can check, and a before/after eval for every change to agent context** |
| **GitHub Spec Kit** (github/spec-kit) | MIT. One `/constitution` per project, then `specify` → `plan` → `tasks` → `implement` → `converge` per feature. Has extensions, hooks, presets and workflows | The human reviews each step's output. `[NEEDS CLARIFICATION]` markers block completion | Test-first is "NON-NEGOTIABLE" in the constitution. Checklists act as a definition of done | Low: works with 15+ agents (https://github.com/github/spec-kit) | **A versioned "constitution" of non-negotiable rules, plus explicit clarification markers that block progress** |
| **AWS Kiro** (kiro.dev) | An IDE, CLI and web product. Specs are `requirements.md` (in EARS notation), `design.md` and `tasks.md`. Tasks run in dependency waves. Steering files are `product.md`, `tech.md` and `structure.md`, and it also reads AGENTS.md. Hooks include `PreToolUse` and `Stop` | Feature specs pause for approval between phases. Each document can get inline review comments | **EARS requirements become property-based tests** (https://kiro.dev/docs/specs/correctness/). "Analyze Requirements" checks for gaps before design | High: proprietary IDE with its own credits; offers many models | **Requirements written in EARS, compiled into property tests that trace back to them** |
| **BMAD Method** (bmad-code-org) | MIT, v7. Agile personas: analyst, PM, UX, architect, ticket-slicer, dev, test architect. `bmad-build-auto` does one story per run: plan, implement, self-review, commit locally, never push (https://docs.bmad-method.org/build/autonomous-development-loops/) | **The runner can only reach `built` or `blocked`; only a human marks a story done.** Stories flagged for a human are skipped | Verification checks per story, review subagents with separate "lenses", a block if review does not converge | Low: works with several agents | **The ticket carries the spec, invariants and verification checks, and an agent can never set "done"** |
| **OpenSpec** (Fission-AI) | MIT and brownfield-first. `openspec/specs/` holds the truth. Each change is a folder with a proposal, **delta specs** (ADDED / MODIFIED / REMOVED), design and tasks. Archiving merges the deltas into the living spec | The human reviews the proposal before any code is written | Light: a `verify` step | Low: works with 30+ assistants (https://github.com/Fission-AI/OpenSpec) | **Specs change through reviewable deltas that merge into a living spec, which fits PR review naturally** |
| **Agent OS** (Builder Methods) | Free and open source. Discovers coding standards from the codebase and injects them into context; shapes specs in plan mode | UNVERIFIED | UNVERIFIED | Low | **Reverse-engineer standards from the existing code** |

### 3.2 Internal developer portals beyond Port

- **Backstage** (CNCF, Apache-2.0, https://backstage.io/docs/ai/):
  - A software catalog, Software Templates (a scaffolder that creates a repo and publishes it to the git
    host) and plugins.
  - **The AI angle:** `plugin-mcp-actions-backend` exposes registered actions as MCP tools with OAuth. The
    catalog models MCP servers (`API` entities with `type: mcp-server`) and AI resources (skills,
    governance rules) as owned entities.
  - **A warning in its own docs:** the Actions Registry does not enforce permissions; every action must
    check authorisation itself (https://backstage.io/docs/ai/mcp-actions).
  - **Steal:** skills and MCP servers are catalog entities with an owner and a lifecycle.
- **Cortex and OpsLevel** both ship MCP servers (https://github.com/cortexapps/cortex-mcp,
  https://docs.opslevel.com/docs/mcp). The portal category as a whole is turning itself into "the context
  and actions agents use".

### 3.3 Agentic review and CI

| Product | Shape | HITL | Quality and memory | Lock-in | Steal |
| --- | --- | --- | --- | --- | --- |
| **GitHub Copilot coding agent, code review and Agent HQ** | Issue, chat or automation → one agent → one PR, running on Actions runners (self-hosted allowed). Agent HQ / mission control assigns, steers and tracks agents from Anthropic, OpenAI, Google, Cognition and xAI (https://blog.github.com/news-insights/company-news/welcome-home-agents/) | One branch and one PR per task. Copilot reviews **do not count toward required approvals by default**. Rulesets can block the agent. Sessions have a 59-minute limit (https://docs.github.com/en/copilot/concepts/agents/coding-agent/about-coding-agent) | Metrics dashboard, Code Quality rulesets | GitHub only; several agents and models; AGENTS.md; MCP | **Review rules are read from the PR's head branch**, so rule changes are tested in the PR that makes them. **The git host becomes a policy control plane** for which agents may run |
| **CodeRabbit** | Review on PRs, in the IDE and the CLI, plus triage, sandboxed "Verify" with screenshots, and a coding agent (https://docs.coderabbit.ai/) | The agent delivers commits or stacked PRs "for approval" | **Learnings:** an `@coderabbitai` reply creates one. It applies only to its PR until merge, then becomes repo-wide. Optional admin approval delay of 0–30 days. Exportable via API and MCP (https://docs.coderabbit.ai/guides/learnings) | SaaS; works with GitHub, GitLab, Azure DevOps and Bitbucket | **Feedback memory is scoped like code: it becomes global only after merge, behind an approval delay** |
| **Greptile** | Review built on a graph of the whole codebase (https://www.greptile.com/docs/introduction) | Comments only. "Fix with your Agent" hands a finding to Claude Code, Codex, Cursor or Devin | 👍/👎 reactions suppress finding types the team ignores | Can be self-hosted or air-gapped; custom models | **Reactions on findings act as a reward signal for the reviewer** |
| **Graphite (Graphite Agent)** | Stacked PRs, AI review, merge queue, Insights (https://graphite.com/docs) | "AI will never replace human code review" (secondary, UNVERIFIED) | Insights (metrics not specified) | GitHub only | **Small stacked PRs as the unit of agent output, plus a merge queue** |
| **PR-Agent** (formerly Qodo) | `/describe`, `/review`, `/ask`; runs as an Action, CLI or webhook. Given to the community, moving to a foundation (https://github.com/qodo-ai/pr-agent) | Advisory | None | **MIT; any model through LiteLLM; works with five git hosts** | **A fully neutral baseline reviewer to benchmark the others against** |
| **Cursor (now Grok Build) cloud agents + Bugbot** | Cloud VM agents started from Slack, Linear, GitHub or the API. PRs come with demo artifacts: screenshots, video, logs (https://docs.grok.com/build/agents-window/cloud-agent) | Reviewers can take over the remote desktop. **Bugbot Autofix is capped at 3 attempts per PR** | Rules learned from merged and closed PRs and from `@cursor remember`. **Acceptance rate and resolution status for every finding** (https://docs.grok.com/build/agents-window/bugbot) | Curated models; MCP; ownership has changed | **Evidence artifacts on every PR, and acceptance rate as the reviewer-quality metric** |

### 3.4 Orchestrators and autonomous agents

- **Devin (Cognition)**, https://docs.devin.ai/.
  - **What it is:** an autonomous agent with a shell, IDE and browser. Work comes in from web, CLI, Slack,
    Teams, the API, Linear or Jira.
  - **Discovery:** DeepWiki. **Review:** Devin Review, which also reviews human PRs and sorts bugs into
    "needs your attention / Devin is fixing / fixed / invalidated".
  - **Quality:** **Session Insights** (https://docs.devin.ai/product-guides/session-insights.md) is the
    best per-run feedback loop found:
    - It rates the run's issues by impact.
    - It produces an "Improved Prompt".
    - It flags misleading Knowledge items.
    - It sizes runs from XS to XL, and L/XL runs count as "unhealthy".
    - It tracks compute used and how often a human had to intervene.
  - **Lock-in:** proprietary; DeepWiki has a free MCP server.
  - **Steal:** **an automatic post-mortem on every large run** that suggests changes to the prompt,
    environment and knowledge. Also **human-intervention count and run size as health metrics**.
- **Linear (Agents in Linear)**, https://linear.app/developers/agent-interaction.
  - **What it is:** agents are app users, and assigning an issue to one delegates it.
  - **The Agent Session protocol:** 6 session states, including `awaitingInput`. Activity types are
    thought, action, elicitation, response and error. The agent keeps a plan checklist that is replaced
    as a whole. Guidance can be set per workspace and per team, and agents must respond within 10 seconds.
  - **Linear's own cloud coding agent** runs Claude Code or Codex and delivers draft PRs. "GitHub
    permissions and review requirements still determine what ships."
  - **Steal:** **a typed agent-activity protocol on the ticket.** "Elicitation" is how an agent asks a
    human, which maps directly to our "run ends, human re-enters through the tracker".
- **OpenHands** (MIT, https://github.com/OpenHands/OpenHands).
  - **What it is:** now "Agent Canvas", a self-hosted control center that can drive OpenHands, Claude Code,
    Codex, Gemini or any harness that speaks ACP. Automations connect GitHub, Slack and Linear.
  - **Resolver pattern:** a `fix-me` label or a mention opens a **draft PR on success, or pushes a branch
    on failure**, then comments the result (docs page 404; taken from the PyPI page and search snippets).
  - **Lock-in:** the most vendor-neutral orchestrator here.
  - **Steal:** **driving harnesses over ACP is the neutral adapter for the "runner + harness" slot.**
- **Google Jules: shutting down on 2026-12-31.** The changelog says: "Jules will wind down on December 31,
  2026" (https://jules.google/docs/changelog; I verified this myself). Ideas worth keeping from it:
  - A **Planning Critic** that reviews plans that were auto-approved.
  - A Critic Agent that reviews code before completion.
  - Memory per repo.
  - A CI Fixer.
  - Suggested and Scheduled tasks.
- **Amp** (spun out of Sourcegraph as Amp Frontier Corp. on 2025-12-02, https://ampcode.com/news/amp-frontier-corporation).
  - **What it is:** a multi-model agent with **oracle and librarian subagents**, a meta-agent coordinator,
    per-thread cloud machines and shared threads.
  - **Steal:** **a "second opinion" model for hard reasoning and review.**
- **Aider** (open source, https://aider.chat/).
  - **What it is:** a terminal pair-programmer that commits every edit with a message, runs a lint and
    test loop, and works with almost any model, including local ones.
  - **Steal:** **every agent edit is a git commit, so undo is just git.**

## 4. Synthesis

### Recurring patterns

1. **Tracker as the control plane, run as a stateless reducer.** Symphony (no database; state rebuilt from
   the tracker), 12-factor #5, #6 and #12, Linear's Agent Session protocol and Warp work items all make
   the ticket the durable state. Runs are disposable. This confirms the `software-factory` rule that "a run
   never waits for a human".
2. **Handoff states, not "Done".** Agents end at `Human Review`, `built`, `blocked`, `awaitingInput` or a
   draft PR. A human, or branch protection, owns the final transition. BMAD's rule that an agent can never
   mark work done, and Copilot reviews not counting toward required approvals, are the same idea.
3. **Humans gate the spec and plan first, and the code second.** HumanLayer, Spec Kit, Kiro, BMAD,
   OpenSpec and Warp Factories all put the first mandatory human gate at the spec or plan. The cost
   argument: a bad line in a plan becomes hundreds of bad lines of code. Böckeler's counterpoint: the
   spec ceremony must scale with the size of the task.
4. **The factory is code.** Symphony's `WORKFLOW.md`, Warp's factory definitions and blueprints, the Spec
   Kit constitution, Kiro steering and hooks, AGENTS.md and skills: policy lives in versioned files and
   changes through PRs. Copilot even reads review rules from the PR's head branch.
5. **Open standards are the exit strategy.** MCP for tools and context, AGENTS.md for instructions, Agent
   Skills for reusable procedures (all three under AAIF), and ACP for driving harnesses. Products that
   adopt them (Warp, Factory, Grok Build, OpenHands, Devin, Port, Backstage) can be swapped per slot.
   Products that don't are the lock-in risk.
6. **Circuit breakers on every loop.**
   - Factory auto-pauses after 5 failures.
   - Bugbot Autofix stops at 3 attempts.
   - Symphony uses exponential backoff, stall timeouts and a cap on turns.
   - BMAD blocks when the review loop does not converge.

   This matches the `software-factory` rule "cap every loop at a few tries before a human".
7. **Review is noise-budgeted and verified.** Codex reports only P0 and P1. Claude Code Review does find →
   verify → rank. Greptile suppresses ignored finding types. Bugbot tracks how often findings are accepted.
   Without these, agentic review becomes a slop cannon of its own.
8. **Feedback turns into memory, which is scoped and gated.** CodeRabbit Learnings (repo-wide only after
   merge, behind an approval delay), Bugbot learned rules, Jules memory, Devin Knowledge, Warp observer PRs.
   The best designs never let memory change on its own; a human approves it.
9. **Measuring quality is the gap.** Only a few products have a real hill-climbing loop: Anthropic's eval
   method, Warp's scorers and benchmarks, Devin's Session Insights, Tessl's evals and verifiers. Benchmarks
   such as Terminal-Bench and SWE-bench are marketing, not factory metrics.
10. **Nobody does agentic deploy.** Every product stops at merge or handoff. Deploy stays with CI/CD and
    platform tooling (Port actions, Backstage templates).

### Ideas worth stealing (ranked for map #37)

1. **The Symphony SPEC as a template** for our orchestrator slot: tracker-read-only interface, claim states,
   workspace per ticket, repo-owned `WORKFLOW.md`, handoff states, reconciliation on every tick, no
   database.
2. **Eval method from Anthropic, for hill climbing:**
   - Capability evals vs regression evals.
   - pass^k as the bar for unattended work.
   - 20–50 cases drawn from real failures.
   - Graduate saturated capability evals into the regression suite.
3. **A post-mortem per run** (Devin Session Insights), plus **Warp-style observers that propose factory
   fixes as PRs**. Together they implement "lessons learned" and "fix-the-factory".
4. **Review research and plans, not only diffs** (HumanLayer ACE-FCA), with **clarification markers that
   block progress** (Spec Kit) and **a critic on the plan** (Jules).
5. **Agents can't say "done"** (BMAD). **Agent reviews don't count as approvals** (GitHub). Merge is
   protected by branch rules.
6. **Typed agent-activity protocol on the ticket** (Linear: thought, action, elicitation, response, error),
   so that human re-entry is explicit and structured.
7. **Reviewer quality metrics:** acceptance rate and resolution status for every finding (Bugbot);
   reactions as a reward signal (Greptile); a P0/P1-only noise budget (Codex).
8. **Learnings are scoped like code** (CodeRabbit): they apply only to their own PR until merge, then
   become repo-wide behind an approval delay.
9. **Evidence on every PR**: screenshots, video, CI status, walkthroughs (Cursor/Grok Build, Symphony's
   proof of work, CodeRabbit Verify). This matches part ii's "evidence-based testing".
10. **Specs evolve by delta** (OpenSpec), and **requirements trace to tests** (Kiro EARS → property tests,
    Tessl `[@test]` links).
11. **Agents use the same governed actions as humans** (Port), through scoped MCP servers; **skills and MCP
    servers are catalog entities with owners** (Backstage).
12. **An automation catalogue with circuit breakers** (Factory): each trigger → action template is tied to
    one SDLC stage and auto-pauses after repeated failure.

### Implications for vendor neutrality

- Bind each slot to a standard: MCP (tools/context), AGENTS.md + Skills (instructions), ACP or headless
  CLI (`claude -p`, `codex exec`, `droid exec`, `grok -p`) for harnesses, webhooks and the git host for
  triggers, OpenTelemetry for observability. Every harness surveyed has a headless mode, which is what
  makes "every task names its harness" feasible.
- Products that bundle orchestrator, runner and review (Devin, Factory, Warp Factories, Copilot Agent HQ)
  are the most convenient and the hardest to exit. Under the map's rule, choosing one would need an explicit
  justification.
- Recent churn (Cursor moving under xAI, Jules shutting down, HumanLayer's SDK deprecated, OpenAI's hosted
  Evals API retired, Tessl pivoting) shows that keeping evals, specs and memory **in the repo** is safer
  than keeping them in a vendor's dashboard.

## 5. Caveats and unverified items

- **Secondary sources:**
  - Cursor's acquisition by SpaceX/xAI comes from TechCrunch. The docs redirect to `docs.grok.com` is
    verified first-hand.
  - The Graphite quote comes from devclass, because the primary post returned 404.
- **UNVERIFIED:**
  - HumanLayer QRSPI's exact stages, and whether CodeLayer still exists.
  - Whether Factory's CLI is closed-source.
  - Whether Grok Build can run non-xAI models.
  - Agent OS's spec and verify steps.
  - OpenHands benchmark claims.
  - Kiro's license terms.
- **Failed pages:**
  - docs.port.io agentic-work-management (404)
  - graphite.com agent launch post (404)
  - OpenHands GitHub Action docs (404)
  - humanlayer `main/.claude/commands` (404; the folder exists only at the `legacy-final` tag)
  - docs.factory.com integrations (404)
  - `github.com/openai/openai-agents-python` (timed out; the raw README was used)
- **Redirects:** factory.ai → factory.com, cursor.com/docs → docs.grok.com, x.ai/news → grok.com or
  spacexsi.com, developers.openai.com/codex → learn.chatgpt.com.
- **Not covered:** the many smaller tools (Cline, Roo, Kilo, Windsurf, Gemini CLI, Augment, Sweep,
  Tabnine). They are mostly harnesses and add no new pattern beyond the ones above.
- **How the research was done:** four parallel research passes, each grouped by product family. I spot-checked
  the surprising claims myself: the Symphony SPEC quotes, the Jules turndown, and the Cursor redirect.
