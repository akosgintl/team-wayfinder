# Which artifacts an agentic team produces, and where they live

This is research for "Research: which artifacts an agentic team produces, and where they live" (#50), a child of map #37. It builds on "What is a software factory, for us?" (#42) and the LLM wiki research (#39). Sources were checked on 2026-12-08.

The primary sources are:

- The mattpocock skills, v1.3.2, as installed locally under `~/.claude/plugins/cache/mattpocock/mattpocock-skills/1.3.2/skills/`. Paths below are relative to that `skills/` folder.
- This repo's `docs/agents/*`.
- The `software-factory` skill and factory experiment on branch `setup/agent-factory`.
- Official vendor docs and specs, linked inline.

**UNVERIFIED** marks any claim I couldn't trace to a primary source. This ticket makes no decision: it feeds the grilling ticket #51.

## Short answer

1. **The mattpocock skills split artifacts three ways.**
   - **The tracker** holds work and its conversation: the map, tickets, specs, agent briefs, triage notes, resolutions, and labels as state.
   - **The repo** holds durable knowledge that agents load or review against: `GLOSSARY.md`, `docs/adr/`, `CLAUDE.md`/`AGENTS.md`, `CODING_STANDARDS.md`, `docs/agents/*` and `.out-of-scope/`.
   - **Throwaway places** hold everything else. Research findings and prototypes go on unmerged branches. Handoffs, exploration notes and architecture reports go to the OS temp directory.

   The tracker is reached only through one seam, `docs/agents/issue-tracker.md`. That doc can describe GitHub, GitLab, local files under `.scratch/`, or any other tracker in free prose. So "GitHub Issues" is a default, not a dependency.
2. **The wider market adds few new artifact types, but it moves some of them.**
   - **Specs:** spec-driven tools keep the spec itself in the repo, on a branch: Spec Kit `specs/<branch>/`, OpenSpec `openspec/changes/`, Kiro `requirements.md`/`design.md`/`tasks.md`. Tracker-first products (Linear, Symphony) keep the spec on or next to the ticket.
   - **Agent knowledge and memory:** these split into reviewed repo files and vendor-held stores. The repo files are AGENTS.md, Copilot instructions and Kiro steering. The vendor-held stores are Copilot Memory, CodeRabbit Learnings, Devin Knowledge and Claude auto memory.
   - **Incident learning:** postmortems go to a shared, reviewed repository (Google SRE).
   - **Chat:** GitLab's rule is that chat is for announcing, and the result lands in a reviewed store.
3. **Why there: placement follows four forces.** Each artifact sits where its reviewers, its triggers, its lifetime and its loader are:
   - **Reviewers:** git review for durable knowledge, the tracker for anyone (PM, QA) to discuss.
   - **Triggers:** labels and status changes start runs.
   - **Lifetime:** versioned with the code, alive while the work is open, or disposable.
   - **Loader:** agents load repo files at session start, and fetch tickets on demand.
4. **One place or two?** Nearly everyone keeps the **task** (identity, state, discussion) in the tracker. The **lasting result** goes into the repo whenever it must outlive the task or govern the code: ADRs, glossary terms, standards, specs in spec-driven tools, and research findings. The two are joined by a **context pointer**, and the rule that matters is that content is never duplicated. The wayfinder skill says a decision "lives in exactly one place, its ticket". Handoff says "Do not duplicate content already captured in other artifacts".

## 1. Inventory: what the mattpocock skills store today, and where

### 1.1 The seam: `docs/agents/*`

The `setup-matt-pocock-skills` skill writes three config docs. Every other engineering skill reads them instead of hard-coding a tool (`engineering/setup-matt-pocock-skills/SKILL.md`):

- `docs/agents/issue-tracker.md` says where issues live. The options are GitHub (`gh`), GitLab (`glab`), local markdown under `.scratch/`, or "Other (Jira, Linear, etc.)", where the user describes the workflow "in one paragraph; the skill will record it as freeform prose".
- `docs/agents/triage-labels.md` maps the five canonical triage roles to real label strings.
- `docs/agents/domain.md` gives the layout of `GLOSSARY.md` and `docs/adr/`, single-context or multi-context.
- An `## Agent skills` block of pointers goes in `CLAUDE.md` or `AGENTS.md`. The skill edits whichever already exists and never creates the second.

Wayfinder says the same about its own storage: "Where the map, its child tickets, blocking, and frontier queries physically live is tracker-specific", and it consults the tracker doc's "Wayfinding operations" section (`engineering/wayfinder/SKILL.md`). This repo's `docs/agents/issue-tracker.md` fills that section in for GitHub: sub-issues, native blocking, and a frontier query.

### 1.2 Artifacts on the tracker (today: GitHub Issues)

| Artifact | Shape | Written by | Read by |
| --- | --- | --- | --- |
| Wayfinder **map** | One issue labelled `wayfinder:map`, with Destination / Notes / Decisions so far / Not yet specified / Out of scope sections. It is "an index, not a store". | wayfinder (chart; resolve appends a context pointer) | wayfinder, every session ("loaded once per session") |
| Wayfinder **ticket** | A child issue (sub-issue) whose body is `## Question`, with one `wayfinder:<type>` label (`research`, `prototype`, `grilling`, `task`). | wayfinder | wayfinder, research, prototype, grilling |
| **Claim** | Assignee = the driving dev ("That assignee _is_ the claim"). | wayfinder | the frontier query |
| **Blocking edges** | Native issue dependencies. A tracker without them falls back to a body line. | wayfinder, to-tickets | the frontier query, implement-spec |
| **Resolution** | A comment on the ticket, then the issue is closed. "The answer isn't part of the body". | wayfinder (all types) | later sessions zooming in |
| **Spec** | One issue (Problem Statement, Solution, User Stories, Implementation/Testing Decisions, Out of Scope), labelled `ready-for-agent`. | to-spec | to-tickets, implement-spec, code-review (Spec axis) |
| **Implementation tickets** | Issues (What to build, Acceptance criteria, Blocked by), sub-issues of the spec, labelled `ready-for-agent`. | to-tickets | implement, implement-spec |
| **Triage state** | Exactly one category role (`bug`/`enhancement`) and one state role (`needs-triage`, `needs-info`, `ready-for-agent`, `ready-for-human`, `wontfix`) per issue. | triage | triage, humans, the factory's routing |
| **Agent brief** | A comment, "the authoritative specification that an AFK agent will work from … the agent brief is the contract". | triage (`ready-for-agent`/`ready-for-human`) | implementer |
| **Triage notes** | A `## Triage Notes` comment (established so far / still needed). | triage (`needs-info`) | triage when resuming, the reporter |
| **AI disclaimer** | Every triage comment starts with "*This was generated by AI during triage.*" | triage | humans |

Sources: `engineering/wayfinder/SKILL.md`, `engineering/to-spec/SKILL.md`, `engineering/to-tickets/SKILL.md`, `engineering/triage/SKILL.md`, `engineering/triage/AGENT-BRIEF.md`, and this repo's `docs/agents/issue-tracker.md` and `docs/agents/triage-labels.md`.

Labels carry a lot of weight here. On this repo, `gh label list` shows the five triage labels, five `wayfinder:*` labels, and the factory experiment's routing labels (`agent:explore`, `agent:implement`, `agent:review`, `agent:implement-spec`, `agent:in-progress`, `agent:queued`, `agent:blocked`, `needs-a-human`). In the experiment, labels are the **triggers**: "Each one starts when a label goes on an issue or pull request" (`docs/agent-workflows.md` on `setup/agent-factory`). The software-factory skill's tracker survey says why: on a git-host tracker "Labels are the dependable router, because statuses live on a separate board" (`TICKET-TRACKERS.md`).

### 1.3 Artifacts on the git host (branches, PRs)

| Artifact | Where | Written by | Read by |
| --- | --- | --- | --- |
| **Research findings** | `research/<name>` branch, one Markdown file. "Push the branch but open no PR: it is never merged." A context pointer goes on the ticket. | research (via wayfinder) | the deciding session, by link |
| **Prototype** | A throwaway branch, "out of main", with a context pointer on the issue. The verdict goes in the issue or a commit. "The main branch keeps only the validated decision." | prototype | the deciding session |
| **Integration branch + draft PR** | One branch per spec, one worktree/branch per ticket, and a draft PR "marked as closing the spec and tickets". | implement-spec | code-review, humans |
| **PR body** | Summary (diagram/diff-sketch), **Evidence** (before/after screenshot, output or test run), **Merge Danger** (one-way/two-way door, blast radius). | pr | human reviewer |
| **Commits** | Issue references in commit messages are how code-review finds the spec. "Issue references in the commit messages (`#123`, `Closes #45` …)" is its first lookup. The diagnosing-bugs skill puts "The hypothesis that turned out correct" in the commit/PR message. | implement, diagnosing-bugs | code-review, future debuggers |
| **Review findings** | Reported as two sections (`## Standards`, `## Spec`). In the factory experiment they are posted as inline PR comments plus fix commits. | code-review | implementer, human |

Sources: `engineering/wayfinder/SKILL.md` (Chart step 5), `engineering/prototype/SKILL.md` (rule 6), `engineering/implement-spec/SKILL.md`, `engineering/pr/SKILL.md`, `engineering/code-review/SKILL.md`, `engineering/diagnosing-bugs/SKILL.md`, and `docs/agent-workflows.md` on `setup/agent-factory`.

### 1.4 Durable repo files

| File | Purpose (as the skill states it) | Written by | Read by |
| --- | --- | --- | --- |
| `GLOSSARY.md` (or `GLOSSARY-MAP.md` → per-context `GLOSSARY.md`) | Domain language. "Totally devoid of implementation details … It is a glossary and nothing else." Created lazily and updated inline as terms resolve. | domain-modeling (via grilling, grill-with-docs, triage) | every skill ("use the term as defined in `GLOSSARY.md`"), pr, to-spec, to-tickets |
| `docs/adr/NNNN-slug.md` | Only when a decision is hard to reverse, surprising without context, *and* the result of a real trade-off. | domain-modeling | to-spec, to-tickets, triage, improve-codebase-architecture ("Flag ADR conflicts") |
| `CLAUDE.md` / `AGENTS.md` | "Pushed to the context window of any agent working in this repo. They should be used incredibly sparingly, usually only for navigation pointers." | setup (Agent skills block), retro (proposals) | every session, automatically |
| `CODING_STANDARDS.md` | "Read during review, not implementation." Reserved for "genuine judgement calls"; mechanical rules become checks instead. | retro (proposes), humans | code-review (Standards axis; "must be on the list") |
| `docs/agents/*.md` | Tracker, labels and domain layout (§1.1). | setup-matt-pocock-skills | all engineering skills |
| `.out-of-scope/<concept>.md` | Rejected *enhancements*: "Institutional memory" plus "Deduplication". One file per concept, listing prior issues. | triage (`wontfix`, rejected enhancement) | triage step 1, on every new issue |
| `.scratch/<feature>/…` | **Only when the tracker is local markdown**: `spec.md`, `issues/NN-slug.md`, and the wayfinder `map.md`. code-review also searches `.scratch/` for a spec. | to-spec, to-tickets, wayfinder (local tracker) | the same skills |
| Skills (`.claude/skills/*/SKILL.md`) | Docs whose description sits in context, or user-invoked commands. | retro, writing-for-agents | the harness |
| Automated checks (lint rules, pre-commit, CI jobs) | retro: "Default to building the check over writing the rule." | retro | CI, pre-commit |
| Wizards (`scripts/…`) | "Ephemeral by default". Committed and linked from the README only if repeatable. | wizard | humans |

Sources: `engineering/domain-modeling/SKILL.md`, `engineering/domain-modeling/ADR-FORMAT.md`, `engineering/retro/SKILL.md`, `engineering/triage/OUT-OF-SCOPE.md`, `engineering/setup-matt-pocock-skills/issue-tracker-local.md`, `engineering/code-review/SKILL.md`, `engineering/wizard/SKILL.md`, and this repo's `docs/agents/domain.md`.

### 1.5 Outside the repo and the tracker (deliberately)

| Artifact | Where | Skill |
| --- | --- | --- |
| Handoff document | OS temp dir (`$TMPDIR`/`/tmp`), "not the current workspace". It references other artifacts "by path or URL" instead of duplicating them. | handoff, claude-handoff (`in-progress/`) |
| Exploration notes for implementers | "a directory outside the repo, accessible by all future subagents" | implement-spec |
| Architecture report | A self-contained HTML file in the OS temp dir, "so nothing lands in the repo" | improve-codebase-architecture |
| Chief-of-staff wiki | A shared wiki if one exists; otherwise a location agreed with the user. It has `index.md` and one page per thing. Sources "are never copied in or edited. Pages cite them." | chief-of-staff (`in-progress/`) |
| Teaching workspace | `MISSION.md`, `RESOURCES.md`, `learning-records/`, `lessons/`, `reference/`, `NOTES.md` in the current directory | teach |
| Session logs | The harness's own store. retro reads them as "primary sources". | retro |

### 1.6 What the factory experiment adds (`setup/agent-factory`)

- `.github/workflows/agent-*.yml` hold the trigger wiring.
- `.sandcastle/agent-workflows/*/prompt.md` and `*-schema.ts` hold task prompts and output schemas, versioned in the repo.
- `docs/agent-workflows.md` is the setup runbook.
- `CODING_STANDARDS.md` and `.husky/pre-commit` are the brakes.
- Secrets live in the git host's secret store (`CLAUDE_CODE_OAUTH_TOKEN`, `FACTORY_PAT`).

All run output goes back to the git host as "comments, labels, commits and pull requests". The software-factory skill sets the rule: "a run's only memory of earlier runs is the ticket tracker, the git host and the orchestrator", and the observability platform's content counts only "until something writes it into the ticket tracker or git host" (`SKILL.md`).

## 2. Wider view: what other teams and products keep, and where

| Artifact | Product / practice | Where it lives | Source |
| --- | --- | --- | --- |
| Spec, plan, tasks, research, data model, contracts | GitHub Spec Kit | `specs/<branch>/` in the repo (`spec.md`, `plan.md`, `research.md`, `data-model.md`, `contracts/`, `tasks.md`). "All documents properly versioned in a feature branch". | https://github.com/github/spec-kit/blob/main/spec-driven.md |
| Project principles | Spec Kit | `memory/constitution.md` in the repo | same |
| Live specs plus change proposals | OpenSpec | `openspec/specs/` (current), `openspec/changes/<id>/` (`proposal.md`, `design.md`, `tasks.md`, spec deltas), archived to `openspec/changes/archive/<date>-<id>/` | https://github.com/Fission-AI/OpenSpec |
| Spec per feature | AWS Kiro | `requirements.md` (or `bugfix.md`), `design.md`, `tasks.md`. The specs page doesn't state the path (UNVERIFIED: `.kiro/specs/`). | https://kiro.dev/docs/specs/ |
| Steering (agent instructions) | Kiro | `.kiro/steering/` (workspace) or `~/.kiro/steering/` (global). "Steering files are part of your codebase … Treat steering changes like code changes - require reviews." AGENTS.md is read too. | https://kiro.dev/docs/steering/ |
| Agent instructions | AGENTS.md standard | Repo root, plus nested files in subprojects (nearest wins). "README.md files are for humans". | https://agents.md/ |
| Agent instructions | GitHub Copilot | `.github/copilot-instructions.md`, `.github/instructions/*.instructions.md`, `AGENTS.md` (nearest wins), or `CLAUDE.md`/`GEMINI.md` at the root | https://docs.github.com/en/copilot/how-tos/configure-custom-instructions/add-repository-instructions |
| Agent instructions (layered) | Claude Code | Managed policy (`/etc/claude-code/CLAUDE.md`), user `~/.claude/CLAUDE.md`, project `./CLAUDE.md` ("Team members via source control"), local `CLAUDE.local.md` (gitignored) | https://code.claude.com/docs/en/memory |
| Agent-written memory | Claude Code auto memory | `~/.claude/projects/<project>/memory/`. "Auto memory is machine-local … not shared across machines or cloud environments." | https://code.claude.com/docs/en/memory |
| Agent-written memory | Copilot Memory | On GitHub, per repository (viewed and deleted in repo settings). 90-day default expiry; citations checked against the current branch. | https://docs.github.com/en/copilot/concepts/agents/copilot-memory |
| Review learnings | CodeRabbit | "an internal database that it associates with your Git platform organization". Created from PR/issue comments; exportable as CSV/API. Also auto-reads `CLAUDE.md`, `.cursorrules` and `.github/copilot-instructions.md`. | https://docs.coderabbit.ai/knowledge-base/learnings |
| Agent knowledge | Devin | In Devin (Settings → Knowledge), org-wide, pinnable to repos. Devin-suggested items need human save. Migrated items are "not committed to your repos". | https://docs.devin.ai/product-guides/knowledge |
| Workflow policy | OpenAI Symphony | `WORKFLOW.md`, "repository-owned and version-controlled". The tracker drives scheduling; no persistent database; ticket writes are done by the agent, not the orchestrator. | https://github.com/openai/symphony/blob/main/SPEC.md |
| Agent session record | Copilot cloud agent | "session logs show the work and tools used" on GitHub, beside the PR | https://docs.github.com/en/copilot/concepts/agents/coding-agent/about-coding-agent |
| Spec / brief beside issues | Linear | Project overview plus project documents in the same tool as the issues. "The project lead is in charge of writing the spec". | https://linear.app/docs/projects |
| Agent-native tickets | Beads | `.beads/` (Dolt DB; `issues.jsonl` "is an export … not the source of truth"), synced over the git remote | https://github.com/steveyegge/beads |
| Decision records | ADRs (Nygard 2011) | "We will keep ADRs in the project repository under doc/arch/adr-NNN.md", in Markdown. Stakeholders get links, since GitHub renders them "just as friendly as any wiki page". | https://www.cognitect.com/blog/2011/11/15/documenting-architecture-decisions |
| Postmortems / lessons learned | Google SRE | Drafted in a shared doc with comments, reviewed by senior engineers, then added to "a team or organization repository of past incidents" and shared widely so others can "find and learn" | https://sre.google/sre-book/postmortem-culture/ |
| Handbook vs chat vs issues | GitLab handbook-first | Discussion starts in issues/MRs; the result is written into the handbook through a merge request, then announced in Slack ("Document the solution first, then announce") | https://handbook.gitlab.com/handbook/company/culture/all-remote/handbook-first/ |
| Wiki / team knowledge | Karpathy LLM wiki, Notion/Confluence via MCP, Obsidian | See the #39 findings: options stack; the deciding axes are who writes and whether agent writes are reviewed | https://github.com/akosgintl/team-wayfinder/blob/research/llm-wiki-and-alternatives/research/llm-wiki-and-alternatives.md |

Artifacts that appear in the wider market but have **no mattpocock home today**:

- Eval suites and results. These are #45's topic; the #38 landscape said "keep specs, evals and memory in the repo".
- Run traces and observability data.
- Postmortems for factory incidents.
- Chat summaries. #42 says "No decision lives only in chat"; GitLab practice agrees.
- Release notes and changelogs.
- Agent-written memory. It is a separate store in every product above, and it is invisible to the team unless it is exported or committed.

## 3. Why there

### 3.1 The forces that place an artifact

1. **Who must read and write it, and how it is reviewed.**
   - Repo files go through PR review. That is the right gate for anything that steers agents or encodes decisions. Kiro says "Treat steering changes like code changes - require reviews". The #39 finding was that an unreviewed agent write is the main risk.
   - Tracker items can be written by anyone with an account, including PM and QA. They are for discussion and the "talk to agents in their comments" interface (software-factory `TICKET-TRACKERS.md`).
2. **Whether it is a trigger or state.**
   - Labels, assignees, status and blocking live on the tracker because changes to them emit the events that start runs. The tracker survey's "Triggers" and "Routing" questions are about exactly this.
   - The claim is an assignee *so that* "concurrent sessions skip it" (wayfinder).
3. **Lifetime and versioning.**
   - **Versioned with the code** (repo): what must match a given commit. This covers glossary, ADRs, standards, instructions, task prompts and specs in spec-driven tools ("Specifications stay in sync with code", Spec Kit).
   - **Alive while the work is open** (tracker): ticket, brief, triage notes.
   - **Kept as a primary source but never merged** (branch): research and prototypes.
   - **Disposable** (temp): handoffs, reports.
4. **How agents load it.**
   - Repo files at known paths are loaded at session start (`CLAUDE.md`/`AGENTS.md`) or read by convention (`GLOSSARY.md`, `docs/adr/`, `CODING_STANDARDS.md`).
   - Tickets are fetched on demand by reference.
   - This is why retro keeps `CLAUDE.md` to "navigation pointers", and why the wayfinder map is an index.

### 3.2 Artifact → where → who → why

| Artifact | Where (mattpocock today) | Writes | Reads | Why there |
| --- | --- | --- | --- | --- |
| Work item (ticket, spec, map) | Tracker issue | PM/dev via to-spec, to-tickets, wayfinder; ticket sources | Agents on demand; all roles | Identity, assignee, blocking and state are tracker-native and emit triggers. Non-developers can file and comment there. |
| Labels (triage, `wayfinder:*`, `agent:*`) | Tracker | triage, wayfinder, factory runs, humans with the triage role | Orchestrator, frontier query | They are the routing keys and triggers; on a git-host tracker "labels are the dependable router". |
| Agent brief / triage notes / resolution | Tracker comment | triage, wayfinder | Implementer, later sessions | They belong to one work item's history; a comment keeps the original body as context and the brief as "the contract". |
| Findings, prototypes | Unmerged `research/` or prototype branch, linked from the ticket | research, prototype | The deciding session | Big, citable, diffable primary sources that must not pollute `main` or bloat the ticket. "Assets … are linked from the issue, not pasted in." |
| Glossary | Repo `GLOSSARY.md` | domain-modeling (grilling) | Every skill | Shared vocabulary must be versioned, reviewed and loadable by convention. |
| ADR | Repo `docs/adr/` | domain-modeling | Planning and review skills | It explains *why the code is this way*, so it must sit with that code and its history (Nygard). |
| Agent instructions | Repo `CLAUDE.md`/`AGENTS.md`, skills | setup, retro (proposed), humans | Every session (auto-loaded) | An open standard read natively by every harness; reviewed like code. |
| Coding standards | Repo `CODING_STANDARDS.md` (judgement) or automated checks (mechanical) | retro, humans | code-review | Review reads them cold against a diff; mechanical rules belong in CI. |
| Rejected-request memory | Repo `.out-of-scope/` | triage | triage | Closed issues are hard to find by concept; a file per concept dedupes future requests. |
| Tracker/labels/domain config | Repo `docs/agents/*` | setup | All engineering skills | The single seam that keeps skills tool-agnostic. |
| PR, evidence, review findings | Git host PR | implementer, pr, code-review | Human reviewer | They describe one diff. #42 already decided "PR evidence lives with the PR". |
| Handoffs, exploration notes, reports | OS temp / outside the repo | handoff, implement-spec, improve-codebase-architecture | The next session | Disposable; anything durable should already be in another artifact. |
| Agent memory | Harness/vendor store (machine-local or SaaS) | The agent | That agent only | A vendor convenience. It is not reviewed and not shared: a vendor-neutrality and team-visibility gap. |

### 3.3 Task and content: one place or two?

- **One place (the tracker)** is the mattpocock default for *work content*. The spec is an issue body, the brief and the resolution are comments, and the map "never restates" a decision but links it. Symphony works the same way, with policy in the repo. Linear holds specs as project documents in the same tool.
- **Two places, joined by a pointer**, is the norm when the content must outlive the task or govern the code:
  - wayfinder research findings on a branch;
  - a prototype on a branch, with only its verdict in the issue;
  - an ADR or glossary term written during a grilling ticket;
  - a `.out-of-scope/` file linked from the `wontfix` comment;
  - GitLab's issue for discussion and handbook MR for the result;
  - SRE's draft doc that becomes a repository entry.
- **Spec-driven tools move the task's content into the repo.** Spec Kit, OpenSpec and Kiro keep spec, plan and task list as files on a branch, reviewed in the PR. A tracker, if there is one, holds only the pointer. Beads goes furthest and puts the tickets themselves next to the code.
- The binding rule everywhere is **no duplication: one home per fact, pointers elsewhere**. It appears in wayfinder ("a decision lives in exactly one place"), handoff, chief-of-staff ("Sources … are never copied in"), and in Spec Kit's and OpenSpec's single live spec.

## 4. What this means for the Home Repo factory (input to #51, not a decision)

- **The default from #42 holds, with one seam to watch.** The mattpocock skills treat "the issue tracker" abstractly through `docs/agents/issue-tracker.md`. If the central tracker is *not* GitHub Issues, three things still need answers:
  - **Native blocking and sub-issues.** Wayfinder and the frontier query need them.
  - **Labels as triggers.** The orchestrator must see the tracker's events.
  - **The spec link from commits.** code-review looks for issue references in commit messages, so tracker keys in commits must resolve.
- **Repo-file homes are Home Repo versus Child Repo versus Playbook questions.**
  - Glossary, ADRs, `docs/agents/*` and `.out-of-scope/` describe a client or product, so they fit the Home Repo.
  - `CODING_STANDARDS.md` and lint checks act on code, so they may belong in a Child Repo.
  - Skills, task prompts and generic standards are client-independent, so they fit the Playbook.
- **Gaps to decide:**
  - where evals and run results live (#45);
  - where factory-run postmortems and lessons learned land (retro proposes repo changes, but no "lesson" artifact exists);
  - how chat outcomes are captured (#42: never only in chat);
  - whether vendor-held agent memory is allowed at all, or must be exported or committed.

## Sources

Local primary sources (mattpocock-skills v1.3.2, `skills/`):

- `engineering/`: `wayfinder`, `triage` (plus `AGENT-BRIEF.md`, `OUT-OF-SCOPE.md`), `to-spec`, `to-tickets`, `implement`, `implement-spec`, `code-review`, `retro`, `research`, `prototype`, `pr`, `domain-modeling` (plus `ADR-FORMAT.md`), `grill-with-docs`, `diagnosing-bugs`, `wizard`, `improve-codebase-architecture`, `setup-matt-pocock-skills` (plus `issue-tracker-*.md`)
- `productivity/`: `handoff`, `teach`
- `in-progress/`: `claude-handoff`, `chief-of-staff`, `software-factory`

This repo:

- `docs/agents/issue-tracker.md`, `docs/agents/triage-labels.md`, `docs/agents/domain.md`
- `gh label list` (2026-12-08)
- Branch `setup/agent-factory`: `.claude/skills/software-factory/{SKILL,TICKET-TRACKERS,EXAMPLE-TASKS}.md`, `docs/agent-workflows.md`
- Tickets #39, #42 and map #37

Web (all accessed 2026-12-08):

- GitHub Spec Kit, `spec-driven.md`: https://github.com/github/spec-kit/blob/main/spec-driven.md
- OpenSpec README: https://github.com/Fission-AI/OpenSpec
- Kiro specs: https://kiro.dev/docs/specs/
- Kiro steering: https://kiro.dev/docs/steering/
- AGENTS.md: https://agents.md/
- GitHub Copilot repository instructions: https://docs.github.com/en/copilot/how-tos/configure-custom-instructions/add-repository-instructions
- GitHub Copilot Memory: https://docs.github.com/en/copilot/concepts/agents/copilot-memory
- GitHub Copilot cloud agent: https://docs.github.com/en/copilot/concepts/agents/coding-agent/about-coding-agent
- Claude Code memory: https://code.claude.com/docs/en/memory
- CodeRabbit Learnings: https://docs.coderabbit.ai/knowledge-base/learnings
- Devin Knowledge: https://docs.devin.ai/product-guides/knowledge
- OpenAI Symphony SPEC: https://github.com/openai/symphony/blob/main/SPEC.md
- Linear projects: https://linear.app/docs/projects
- Beads: https://github.com/steveyegge/beads
- Nygard, "Documenting Architecture Decisions" (2011): https://www.cognitect.com/blog/2011/11/15/documenting-architecture-decisions
- Google SRE Book, "Postmortem Culture": https://sre.google/sre-book/postmortem-culture/
- GitLab handbook-first: https://handbook.gitlab.com/handbook/company/culture/all-remote/handbook-first/. The page body didn't render through my fetch tool; its claims are taken from search-result excerpts of this page and are marked as such here (treat as partially verified).
