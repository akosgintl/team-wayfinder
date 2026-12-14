# What software factory products measure about agent work

Research for "Research: what software factory products measure about agent work" (#55, child of map #37,
feeds #45). It goes deeper on measurement only and does not repeat the landscape survey (#38,
`research/agentic-sdlc-landscape.md` on branch `research/agentic-sdlc-landscape`).

Sources were checked on 2026-12-14. They are vendor docs, API references, changelogs and the vendors' own
engineering blogs. Labels used below:

- **Documented**: described in product docs or an API reference, so it is a shipped feature.
- **Vendor claim**: a number or outcome the vendor reports about itself (blog, marketing page). Not
  independently checked.
- **UNVERIFIED**: I could not trace it to a primary source.

## Short answer

1. **Almost everyone measures; almost nobody gates on it.** Every product has per-run or per-PR telemetry
   and a dashboard. In no product did I find a documented rule that *loosens* a human gate because a metric
   is good (for example "auto-merge this agent's PRs once its revert rate is under X"). The gates that do
   exist are either per-item (this PR's risk class, this run's CI status) or human-set configuration.
   Measurement is used for *hill-climbing the agent* and for *ROI reporting*, not for autonomy decisions.
2. **The common metric set has converged.** Per run: cost (tokens or credits), duration, size, outcome
   (PR merged / closed / abandoned). Per agent or team: PRs created vs merged, median time to merge, active
   users. Per reviewer bot: findings posted vs findings acted on ("acceptance", "addressed", "resolution"
   rate).
3. **The strongest human-feedback signal is "was the comment acted on by merge time", judged by an LLM**,
   not thread-resolution clicks or emoji. Cursor Bugbot, CodeRabbit and Greptile all compute it that way and
   all say explicitly that resolving the thread does not count. Reactions are a secondary, sparse signal.
4. **Only Warp Factories ships a full evals loop for a factory**: LLM scorers on sampled runs, benchmarks
   of configurations on fixed tasks with repetitions, and self-improvement PRs gated by human review. Its
   dashboard is also the only one with autonomy and escape metrics (human touchpoints per merged PR,
   revert rate, PRs abandoned).
5. **Eval guidance from the labs is consistent**: grade outcomes in the environment, not the agent's
   claims; prefer deterministic graders; calibrate LLM graders against humans; read transcripts; keep
   capability and regression suites apart (Anthropic). OpenAI's current guidance is thin: before/after case
   suites over Agents SDK traces, using Promptfoo.
6. **DORA gives the system-level escape metrics** (change fail rate, deployment rework rate) and the
   finding that AI raises throughput *and* instability, so local agent metrics must be paired with
   downstream stability metrics.

## 1. Per-product findings

Each entry covers: metrics (run / agent / team), evals, human-feedback signals, post-run analysis, and
whether any of it drives autonomy or gating.

### 1.1 Warp Factories / Oz

The most complete measurement system found. All **Documented** unless marked.

- **Run-level.** A run's detail view shows "its timeline, cost, and child runs"; from a run you can view
  the full session, score it, or "turn it into a benchmark task"
  (https://docs.warp.dev/factories/factory-dashboard/).
- **Factory dashboard tabs** (https://docs.warp.dev/factories/measure-and-improve/):
  - *Spend*: inference, compute and platform spend; spend by model and by harness; agent hours.
  - *Efficiency*: cost per merged PR, PRs merged per $1K, agent hours per merged PR. Cost per merged PR is
    "lifetime attributed cost of factory PRs opened in the range, merged or not", divided by PRs merged.
  - *Productivity*: PRs shipped, **PRs abandoned** (closed "without merging, or 7 days without a commit or
    human activity"), **cycle time (DORA)** split into kickoff→PR open, PR open→first human review, first
    review→merge, and **revert rate**: "share and count of merged factory PRs reverted by a later merged PR
    in the same repository".
  - *Autonomy*: **human touchpoints per merged PR**, "the average number of observed human interactions per
    merged PR", across PR activity and human follow-ups on linked factory tasks.
  - *Scorers*: "Overall pass rate (weighted across all Scorers)".
  - Also: median first review wait ("excluding bots and agents") and factory adoption (share of merged PRs
    attributed to factories).
  - Tokens are not shown; cost is.
- **Scorers (evals on production runs)** (https://docs.warp.dev/factories/measure-and-improve/scorers/):
  - "an LLM-based evaluation, or eval, that checks whether completed runs meet criteria you define."
    No deterministic scorer type is documented.
  - Fields: target (workers, blueprint stages, or whole task trees), judge instructions, judge model,
    classifications each with a score, pass threshold, **sample rate**. Result per run: classification,
    score, reasoning. File form: `scorers/<name>/scorer.md`.
  - Default scorers: Code Quality, Efficiency, Task Compliance, Procedure Compliance, Verbosity, Stage
    Transition Compliance, sampled at 10%.
  - Example criterion: "Did the worker run the tests before opening a pull request?"
- **Benchmarks (offline evals of configurations)** (https://docs.warp.dev/factories/benchmarks/):
  - A suite is tasks with one target (worker, stage or task). Each task has a prompt and correctness
    criteria, optionally pinned to repo commits; tasks can be created from completed runs.
  - A trial = one task × one configuration; **repetitions** add trials. A configuration is a factory
    branch (its full definition: harness, model, runner, workers) or manual overrides.
  - Reports scorer averages, an "Overall" value, a correctness-vs-cost chart, total cost and run time.
    An "Overall recommendation" names the best configuration when results are comparable.
  - Guidance: "Change one configuration at a time", then compare later production runs against the
    recorded baseline.
- **Self-improvement (post-run analysis → PRs)**
  (https://docs.warp.dev/factories/measure-and-improve/self-improvement/):
  - Scorer failures (score below threshold) are grouped per agent into a follow-up run once there are 25
    unreviewed failures or the oldest is 7 days old (`selfImprovement.failedRunThreshold`, 1–50).
  - The run opens a PR against application code or the factory definition (prompts, skills, config), with
    a "Regressions addressed" section linking the failing runs and scorer results.
  - "Nothing is adopted without your review"; a reviewer is requested at random from admins/team.
  - The measure-and-improve page says factory-configuration proposals "should be benchmarked before
    they're applied". That is advice, not an enforced check.
- **Gating.** Gates are human ("A factory pauses when a person needs to decide"). A gate can carry a
  prose `when` condition that the worker evaluates
  (https://docs.warp.dev/factories/blueprints/gates/), which is the closest thing to "a human decides
  unless …". Nothing ties gates to scores or dashboard metrics; the Autonomy tab is reporting only. The
  Reviewing stage's verdict is "advisory" (https://docs.warp.dev/factories/how-factories-work.md).

### 1.2 Factory (factory.ai / factory.com)

Docs moved from docs.factory.ai to docs.factory.com (308 redirect).

- **Analytics** (Documented, Enterprise): a hosted dashboard and Analytics API (Manager/Owner only) covering
  activity, tokens, productivity and tool use (https://docs.factory.com/reference/analytics-api). Factory's
  announcement frames the four endpoints as adoption, spend, output and tool usage
  (https://factory.ai/news/factory-analytics, vendor blog).
- **OTEL export** (Documented, https://docs.factory.com/enterprise/telemetry/data-reference): counters such
  as `droid.code.lines_modified`, `droid.git.commits`, `droid.git.pull_requests`, `droid.tool.invocations`,
  `droid.skill.invocations`, `droid.session.count`, and `droid.command.blocked` (commands blocked by
  policy). With `telemetry.format: genai` you get `gen_ai.*` spans instead; a tool span with
  `error.type=rejected` marks a policy denial. No per-session outcome metric and no record of human
  accept/reject decisions are documented.
- **Agent Effectiveness dashboard** (Documented, requires the Advanced Analytics control;
  https://docs.factory.com/agent-effectiveness/dashboard): *Throughput* (project, issue and PR cycle time;
  consumption by project/user vs targets), *Output* (sessions classified by intent such as feature, bug fix,
  maintenance, as a share of engineer time and credits; planned vs actual allocation), *Attribution*
  (session → tracker work stream → PRs). Search results describe it as Private Preview; the page itself
  does not say so (UNVERIFIED).
- **Agent Readiness** (Documented, https://docs.factory.com/agent-readiness/dashboard): scores *repos*, not
  agents. Criteria in nine categories (Testing, Security, Documentation, Build System, Task Discovery, …);
  levels 1–5; a repo moves up when 80% of its current level's criteria pass. The docs do not say readiness
  level changes what agents may do.
- **Evals:** none customer-facing. Benchmark marketing (Terminal-Bench) is covered in #38.
- **Gating:** automations auto-pause after repeated failures (covered in #38). No metric-driven autonomy.

### 1.3 Port (AgentOps)

Port measures agents as catalog entities; its "measurement" is mostly recipes you build yourself.

- **AgentOps overview** (https://docs.port.io/solutions/agentops/overview/): claims "ROI tracking shows
  which assets are worth keeping" and when "an agent costs more than the work it replaces"; scorecards
  "codify your standards as policy as code"; "promotion gates" control lifecycle stages; a kill switch can
  pause any agent. The page names no metric or threshold: **vendor claim** at the level of detail checked.
  I found no docs page defining promotion gates (UNVERIFIED as a shipped feature).
- **Guides (Documented recipes, not built-in metrics):**
  - *Track AI-driven pull requests*
    (https://docs.port.io/guides/all/track-ai-driven-pull-requests/): detects agent PRs by name matching
    ("copilot", "claude", "devin"), computes `leadTimeHours` (created→merged) and a work status. No merge
    rate, revert or quality metric. No gates.
  - *Measure AI feedback* (https://docs.port.io/guides/all/measure-ai-feedback/): developers write
    `/feedback` PR comments about AI tools; a Port agent infers sentiment, a 1–5 rating and categories
    (helpfulness, accuracy, tone, …) and charts them. No thresholds or gates.
- **Scorecards as guardrails** (Documented,
  https://docs.port.io/governance/standards-and-compliance/examples/scorecard-use-cases/): an "agent
  dispatch readiness" scorecard can gate whether an agent workflow node runs on a service. This gates on
  the *target's* properties (like Factory's Agent Readiness), not on the agent's track record.

### 1.4 Devin (Cognition)

- **Session Insights, per run** (Documented, https://docs.devin.ai/product-guides/session-insights.md):
  ACU usage, user message count (a proxy for course corrections; no separate intervention count is
  defined), size XS–XL ("Sessions classified as L or XL are flagged as unhealthy"), category (one of 11),
  detected issues with high/medium/low impact, a colour-coded timeline, an **Improved Prompt** with a
  "Changes Made" list, suggested machine/repo setup actions, and **Useful vs Misleading Knowledge**.
  Every session is classified automatically; full analysis is automatic only for L/XL sessions, otherwise
  on demand or via API.
- **Metrics API** (Documented, https://docs.devin.ai/_llms/en/api.txt):
  - Session metrics: `sessions_created_count`, by origin (api, automation, jira, linear, slack, …), by
    size, `sessions_with_merged_prs_count` (also by size), `avg_acus_per_session`. The only outcome metric
    is "has merged PRs" (https://docs.devin.ai/api-reference/v3/metrics/metrics-sessions.md).
  - PR metrics: created / open / merged / closed-without-merge, plus **taken-over** counts (Devin pushed to
    a PR it did not create) (https://docs.devin.ai/api-reference/v3/metrics/metrics-prs.md).
  - DAU/WAU/MAU, sessions by category, daily ACU consumption per session/user/org, guardrail violations
    (beta), audit logs.
- **Devin Coach** (Documented, https://docs.devin.ai/enterprise/features/devin-coach.md): prechecks prompts
  for wasteful patterns; admins see suggestions shown/accepted/rejected and acceptance rate. **Blocker
  analytics** group recurring runtime blockers ("missing permissions, blocked network access, or broken
  environments") with links to sessions, so one fix's reach is visible.
- **Evals:** none customer-facing found.
- **Gating:** ACU caps and budgets (usage policies). The prompt precheck can require confirmation. Nothing
  metric-driven.

### 1.5 GitHub Copilot coding agent (cloud agent) and code review

All **Documented** in the usage metrics API
(https://docs.github.com/en/copilot/reference/copilot-usage-metrics/metrics-api-fields.md), daily, at
enterprise, org, user and (since 2026-07) repository level
(https://github.blog/changelog/2026-07-17-repository-level-github-copilot-usage-metrics-generally-available).

- **Agent output:** `pull_requests.total_created_by_copilot`, `total_merged_created_by_copilot`,
  `median_minutes_to_merge_copilot_authored`; daily/weekly/monthly active cloud-agent users. Merge and
  time-to-merge fields arrived 2026-02
  (https://github.blog/changelog/2026-02-19-pull-request-throughput-and-time-to-merge-available-in-copilot-usage-metrics-api/).
- **Review outcomes** (repository reports): `copilot_code_review.total_comments_evaluated` and
  `total_comments_addressed`, broken down by severity, review tier, comment type and customization;
  `total_merged_no_human_change_request_after_review`; suggestions vs applied suggestions per comment type
  (https://github.blog/changelog/2026-04-08-copilot-reviewed-pull-request-merge-metrics-now-in-the-usage-metrics-api).
- **Human review latency:** `pull_request_review_times[]` with median and p90 for ready→first review,
  first→final review, final review→merge.
- **IDE agent mode:** `code_acceptance_activity_count`, `loc_added_sum`, etc.
- **Not measured:** no per-session cost/tokens, no reverts, no outcome beyond merged.
- **Gating:** none metric-driven. Copilot reviews do not count toward required approvals by default (#38).

### 1.6 Cursor Bugbot (docs now under Grok Build)

- **Resolution rate** (vendor engineering blog, 2026-01-15, https://cursor.com/blog/building-bugbot): an
  LLM decides "at PR merge time, which bugs were actually resolved by the author in the final code".
  Cursor spot-checked it with PR authors. They report 40 major experiments taking it from 52% to over 70%,
  and that "Many changes, surprisingly, regressed our metrics". **Vendor claim** for the numbers;
  the method is the interesting part.
- **Offline eval:** BugBench, "a curated benchmark of real code diffs with human annotated bugs", used
  alongside online resolution rate (same post).
- **Learning from feedback** (vendor blog, 2026-04-08, https://cursor.com/blog/bugbot-learning): downvotes,
  replies and human reviewer comments about missed bugs become candidate rules; a rule becomes active
  "once enough signal accumulates" and is disabled if it "starts generating consistent negative signal".
  Rules can be edited or deleted in the UI. Comparative table (Bugbot 78.13%, Greptile 63.49%, CodeRabbit
  48.96%) is a **vendor claim** comparing competitors with Cursor's own judge.
- **Documented** (https://docs.grok.com/build/agents-window/bugbot): per-rule analytics (issues found, PRs
  reviewed, accepted issues, acceptance rate); a review analytics API
  (`GET /analytics/team/bugbot-reviews`) with `bugs_found`, `cost_cents` and per-finding
  `resolution_status` (resolved/unresolved); dry-run reviews; Autofix capped at 3 attempts per PR.
- **Gating:** the check is `neutral` by default; blocking needs branch protection plus a
  fail-on-unresolved setting. Per-PR, not metric-driven.

### 1.7 CodeRabbit

- **Dashboard** (Documented, https://docs.coderabbit.ai/guides/dashboard-metrics): acceptance rate
  (accepted ÷ posted, per severity and category), comments by severity/category, avg review iterations per
  PR, time to merge / last commit / first and last human review (avg, median, p75, p90), tool findings
  (SAST, linters), pipeline failures, learnings created/applied, "Reviewer Time Saved" (AI-estimated, a
  soft metric).
- **What counts as accepted:** "A comment counts as accepted when CodeRabbit can verify that the feedback
  was fully addressed"; "set by CodeRabbit's verification logic, not by the Git provider's thread state".
  Manual resolve, `@coderabbitai resolve`, partial fixes and suppressing via a Learning do **not** count.
  Ignored and rejected comments are indistinguishable. Metrics API: `/v1/metrics/review-comments`
  (Enterprise).
- **Learnings usage** (Documented, https://docs.coderabbit.ai/guides/learnings): each learning shows a
  usage count and last-used date, flagged Active or Never Used; `approval_delay` 0–30 days before a
  learning applies, unless an admin disapproves.
- **Gating:**
  - Pre-merge checks (built-in and custom pass/fail rules) in warning or error mode; CodeRabbit as a
    required reviewer withholds approval until checks pass; overrides via `@coderabbitai ignore pre-merge
    checks` are recorded with who did it (https://docs.coderabbit.ai/pr-reviews/pre-merge-checks).
    Docs advise starting checks in warning mode and moving to error once the team agrees.
  - **Auto-merge of low-risk PRs** (https://docs.coderabbit.ai/triage/guides/merge-low-risk-pull-requests):
    an automation merges PRs whose per-PR Merge risk is Minimal/Low and human review need is Light, after
    re-checking conditions and branch rules; an optional condition also requires a person's approval.
    This is the only documented autonomy rule found, and it uses a **per-item LLM risk class**, not
    historical metrics.

### 1.8 Greptile

- **Analytics** (Documented, https://www.greptile.com/docs/analytics.md): PRs reviewed, reviews, comments
  per PR, bugs caught by severity (P0 "Must fix before merge…", P1, P2), time to merge, **addressed
  rate** (share of comments on closed/merged PRs addressed "by follow-up code changes or positive
  feedback"), comment ratings (up/down votes). Per-repo leaderboards; team filter.
- **How "addressed" is judged:** the docs compare first and last commit; the changelog says "Addressed"
  is determined by an LLM-as-judge and reports 30%→43% addressed after a change
  (https://www.greptile.com/changelog, vendor claim for the numbers).
- **Learning** (Documented, https://www.greptile.com/docs/how-greptile-works/memory-and-learning.md):
  reactions, replies, addressed-vs-ignored and team PR comments tune what is flagged ("suppressed after 3
  ignores" for nitpicks); security and logic errors are never suppressed. No approval step for learned
  behaviour is documented.
- **Gating:** none found.

### 1.9 Graphite

- **Insights** (Documented, https://graphite.com/docs/insights-stats-definitions.md): PRs merged and
  reviewed, wait to first review, publish→merge, review cycles until merge, review response time. Merged
  PRs only. **No AI- or agent-specific stats.**
- **AI review dashboard** (Documented, https://graphite.com/docs/ai-review-comments.md): issues found,
  issues accepted ("issues that led to code changes"), acceptance rate, **downvote rate**, per-category
  acceptance, analytics for custom rules and exclusions. Whether feedback changes future reviews is not
  documented.
- **Gating:** not documented for AI reviews.

### 1.10 Tessl

Evals for *skills/context*, not for runs. All **Documented**.

- **Skill review**: a static score of how well a skill is written (description clear enough to load at the
  right time; specific, actionable content)
  (https://docs.tessl.io/improving-your-skills/overview-improving-skills-and-plugins.md).
- **Skill evaluation**
  (https://docs.tessl.io/improving-your-skills/evaluate-skill-quality-using-scenarios.md):
  - Scenario = `task.md` (only file the agent sees) + `criteria.json` (a `weighted_checklist` with
    categories INTENT, DESIGN, MUST_NOT, MINIMALITY, REUSE, INTEGRATION, EDGE_CASE) + optional
    `scenario.json` fixtures.
  - A judge scores each solve; score = awarded ÷ max, with partial credit.
  - Default runs each scenario **without and with** the skill and reports the difference. Variants can
    change agent, model and fixtures. `--runs` 1–10, with the warning that one attempt "cannot show how
    much agent behavior varies"; overlapping spreads mean no real difference.
  - `--quality-check` drops scenarios that are infeasible, leak the rubric or carry little signal.
  - Scenarios are saved with the skill and rerun as regression tests; publishing runs evals by default.
- **Gating:** gating PRs on a review score is mentioned without specifics; no thresholds documented.

### 1.11 Engineering-metrics vendors (LinearB, Jellyfish, DX)

They measure agents from git metadata, not from runs.

- **LinearB** (Documented, beta, https://linearb.helpdocs.io/article/q8veszh4nr-ai-analytics-adoption-workflow-and-impact):
  "Coding Agents" are detected by PRs opened by known agents or by agent branch-name patterns; AI review
  by comments from known tools. Reports compare AI-assisted vs non-AI PRs (for example "Throughput
  Impact"). No agent-specific quality metric or gating is documented on that page.
- **Jellyfish** (vendor blog, 2025-11-18,
  https://jellyfish.co/blog/new-in-ai-impact-agent-developer-insights-executive-reporting/): Autonomous
  Agent Insights tracks agent-generated code, agent PRs, AI contribution ratio and merge rate for Devin,
  Factory, Codegen, Claude, Copilot agent and Jules. No definitions published. Its benchmark posts report
  agent PR share, "AI-only review" share (~0.6% median) and higher abandonment of agent PRs; figures vary
  between posts (vendor research, treat as directional; https://jellyfish.co/ai-engineering-trends/).
- **DX** (vendor guidance, updated 2025-08-13,
  https://getdx.com/blog/how-to-implement-ai-measurement-framework/): AI Measurement Framework with three
  dimensions, utilization / impact / cost. Agent-flagged metrics: "tasks assigned to AI agents" and
  "human-equivalent hours of work completed by autonomous agents". Advice: "treat agents as extensions of
  the developers and teams that oversee their work"; "Metrics like code generation volume are
  particularly susceptible to gaming". No autonomy guidance.

### 1.12 Harness telemetry: Claude Code (Anthropic)

Not a factory product, but the most likely harness, so its signals matter.

- **OTEL metrics** (Documented, https://code.claude.com/docs/en/monitoring-usage):
  `claude_code.cost.usage` and `claude_code.token.usage` (attributable to model, agent, skill, plugin, MCP
  tool), `claude_code.pull_request.count`, `claude_code.commit.count`, `claude_code.lines_of_code.count`,
  `claude_code.active_time.total` (user vs cli).
- **Human-decision signal:** `claude_code.code_edit_tool.decision` with `decision` accept/reject and
  `source` (`config`, `hook`, `user_permanent`, `user_temporary`, `user_abort`, `user_reject`), plus
  `tool_decision` events. This is a ready-made override/approval signal at the tool-permission level.
- Events: `api_request` (cost, tokens, duration per call), `tool_result` (success, duration),
  `api_error`, `api_refusal`.

## 2. Eval guidance from the labs and DORA

### 2.1 Anthropic, "Demystifying evals for AI agents" (2026-01-09)

https://www.anthropic.com/engineering/demystifying-evals-for-ai-agents. Beyond the points already in #38
(capability vs regression, pass@k vs pass^k, 20–50 real-failure tasks):

- **Grader types:** code-based (fast, cheap, reproducible, brittle), model-based (flexible, needs
  calibration against humans), human (gold standard, slow). Scores can be weighted, binary or hybrid,
  with partial credit.
- **Grade the outcome, not the claim:** check the final environment state; "often better to grade what
  the agent produced, not the path it took". Use the transcript for turns, tool calls and tokens.
- **Track per trial:** turns, tool calls, total tokens, latency; cost per task and error rate as baselines.
- **Isolate trials:** start each from a clean environment (an agent once gained an advantage by reading
  git history left by earlier trials).
- **"Read the transcripts!"**; "Failures should seem fair".
- **Saturation:** near-saturated evals hide real gains and should be revised.
- **Layering:** evals sit beside production monitoring, A/B tests, user feedback and transcript review;
  "no single evaluation layer catches every issue" (Swiss cheese model).
- **Coding agents:** unit tests for correctness, an LLM rubric for code quality, static analysis or
  tool-call checks only as needed.

### 2.2 OpenAI, agent evals (current)

https://developers.openai.com/api/docs/guides/agent-evals. The hosted Evals API was shut down on
2026-11-30 (#38). Current guidance: trace runs with the Agents SDK; check the final response *and* key
intermediate actions (right tool, right arguments, "requested approval before taking an action"); pick
representative inputs including observed failures; run the same cases before and after a change; use
Promptfoo for test cases and assertions. No production-feedback or coding-specific guidance.

### 2.3 DORA

- **Delivery metrics** (https://dora.dev/guides/dora-metrics/): throughput = change lead time, deployment
  frequency, failed deployment recovery time; instability = **change fail rate** ("deployments that
  require immediate intervention") and **deployment rework rate** ("deployments that are unplanned but
  happen as a result of an incident in production").
- **2025 State of AI-assisted Software Development** (announced 2025-09-23,
  https://cloud.google.com/blog/products/ai-machine-learning/announcing-the-2025-dora-report): ~5,000
  respondents; 90% use AI; 30% have little or no trust in AI-generated code; AI adoption now correlates
  positively with throughput but **still negatively with delivery stability**, attributed to higher change
  volume exposing weak downstream controls.
- **AI Capabilities Model**
  (https://cloud.google.com/blog/products/ai-machine-learning/introducing-doras-inaugural-ai-capabilities-model):
  seven amplifiers: clear AI stance, healthy data ecosystems, AI-accessible internal data, strong version
  control (frequent commits, rollback), small batches, user-centric focus, quality internal platforms.
- **Agents:** DORA has no agent-specific measurement guidance. I found no 2026 DORA report on agents
  (UNVERIFIED that none exists).

## 3. Cross-cutting patterns

| Pattern | Who does it | Status |
| --- | --- | --- |
| Cost per run / per merged PR | Warp (cost per merged PR, PRs per $1K), Devin (ACU per session), Bugbot (`cost_cents` per review), Claude Code OTEL | Documented |
| Run size / health classes | Devin (XS–XL; L/XL "unhealthy") | Documented |
| Outcome = merged / closed / abandoned | Devin, Copilot, Warp (abandoned = closed or 7 days idle), Jellyfish | Documented (Jellyfish undefined) |
| Escape metric | Warp revert rate only; DORA change fail / rework rate at deploy level | Documented |
| Human-intervention count | Warp (touchpoints per merged PR), Devin (user messages, take-overs) | Documented |
| Reviewer "acted on by merge" rate, LLM-judged | Bugbot, CodeRabbit, Greptile, Copilot (`comments_addressed`), Graphite | Documented; cross-vendor numbers are vendor claims |
| Thread resolve ≠ accepted | CodeRabbit, Bugbot (forum), explicitly | Documented |
| LLM scorers on sampled production runs | Warp (10% default) | Documented |
| Benchmarks of configurations with repetitions | Warp, Tessl (variants, `--runs`), Cursor BugBench (internal) | Documented / vendor blog |
| With-vs-without context A/B | Tessl | Documented |
| Post-run analysis → proposed fix | Devin (Improved Prompt, misleading Knowledge), Warp self-improvement PRs, Devin blocker analytics | Documented |
| Feedback → learned rules | Bugbot (activate/disable by signal), CodeRabbit (approval delay, usage count), Greptile (no approval) | Documented |
| Metric-driven loosening of a human gate | **nobody** | — |
| Per-item risk class gating auto-merge | CodeRabbit low-risk auto-merge | Documented |

## 4. Implications for our factory

**Common (table stakes) — the Run summary already covers most of it.** Outcome, cost (tokens), time,
harness + model are what every product records. Add three fields that the products show are worth having:

- **Size class** (Devin's XS–XL) derived from tokens/time, so "large run" is a reviewable fact.
- **Human touchpoints** during the run (asks answered, gate answers, take-overs), as Warp and Devin count.
- **Terminal state** that distinguishes merged / closed / **abandoned (idle N days)**, as Warp defines it.

**Worth stealing.**

1. **Warp's improvement loop, almost verbatim, for task-definition changes:** sampled LLM scorers on
   real runs with recorded reasoning → failures clustered per task → a proposed PR to the task definition
   with links to the failing runs ("Regressions addressed") → benchmark the changed definition on fixed
   tasks with repetitions, one change at a time → human merges. This is our "evals gate changes to task
   definitions" with a concrete shape.
2. **"Create a benchmark task from this run"** (Warp): every escaped failure becomes an eval case. Matches
   Anthropic's "20–50 tasks from real failures".
3. **Tessl's with-vs-without baseline and variance rules** for evaluating skill/task changes: report the
   delta, run ≥3 repetitions, treat overlapping spreads as "no evidence", and filter rubric-leaking
   scenarios.
4. **"Acted on by merge time", judged by an LLM, as the override metric for agent reviewers and for agent
   PRs.** Thread-resolve and reactions are noisy; every serious reviewer vendor converged on this. For
   human approval points, the equivalent is: did the human approve as-is, approve after changes, or reject.
5. **Revert rate defined Warp's way** (merged PR reverted by a later merged PR in the same repo) plus
   **reopened tickets** as our escape metrics, paired with DORA's change fail rate where we deploy. DORA's
   finding (AI raises throughput and instability) is the argument for never loosening a gate on throughput
   metrics alone.
6. **Per-run post-mortem for large or failed runs only** (Devin: automatic for L/XL), producing an
   improved prompt and a list of misleading context — feeds "fix-the-factory".
7. **Harness OTEL as the data source.** Claude Code already emits cost, tokens, PRs, commits and
   accept/reject decisions with their source; the Run summary can be built from it rather than from
   scraping transcripts.
8. **Warning mode before error mode** (CodeRabbit pre-merge checks) and **recorded overrides** (who
   overrode which check) — a cheap way to collect override data before a rule is enforced.

**Gaps (nobody does this; we would be first, so design carefully).**

- **No product loosens a human gate based on measured track record.** Our "a human decides unless …"
  rule has no prior art to copy. The nearest designs are CodeRabbit's per-PR risk class for auto-merge and
  Warp's prose `when` conditions on gates. We need our own policy: a minimum sample size, a window, the
  metric (override rate at that gate + escapes), and an automatic re-tightening rule when escapes appear.
  Bugbot's "disable a rule when it generates consistent negative signal" is the closest pattern for the
  re-tightening half.
- **Override rate at human approval points is not measured anywhere as such.** Vendors measure the agent
  reviewer's acceptance, not the human gate's override rate. We must define it (approve as-is vs
  change-requested vs rejected, per Gate, per task version).
- **Escapes are thin.** Only Warp measures reverts; nobody measures reopened tickets or links an escape
  back to the run, task version and gate that let it through. Our trace link + task version makes that
  join possible.
- **Results are not tied to task versions.** Vendors attribute by model/harness (Warp) or by tool (the
  rest). Recording the task version in every Run summary lets us compare versions on production data, not
  only on benchmarks.
- **LLM judges are rarely calibrated in the product.** Warp and Cursor advise checking the judge against
  human review; none ship a calibration report. Keep a small human-labelled set per scorer and record
  agreement.
