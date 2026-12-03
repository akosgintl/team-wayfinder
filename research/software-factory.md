# Upstream `software-factory` skill: what's there and what can we reuse

Research for the ticket "Upstream software-factory skill: what's there and what can we reuse" (#6, child of map #1).

**Source:** https://github.com/mattpocock/skills at commit
[`1f8d61cb8488f474a657391d7d7bdb78a36642d7`](https://github.com/mattpocock/skills/tree/1f8d61cb8488f474a657391d7d7bdb78a36642d7)
(2026-12-03). All paths below are relative to that commit; `SF/` = `skills/in-progress/software-factory/`.

Files read in full: `SF/SKILL.md`, `SF/EXAMPLE-TASKS.md`, `SF/TICKET-TRACKERS.md`, `SF/GIT-HOSTS.md`,
`SF/RUNNERS.md`, `SF/OBSERVABILITY-PLATFORMS.md`, `skills/in-progress/README.md`,
`skills/engineering/wayfinder/SKILL.md`, `skills/engineering/wayfinder/agents/openai.yaml`,
`.changeset/software-factory-skill.md`, `.changeset/software-factory-frontmatter.md`,
`.changeset/wayfinder-frontier-sub-issues.md`, both ADRs in `.agents/adr/`, all of `.out-of-scope/`.

## Short answer

- `software-factory` is a **glossary / design-vocabulary skill**, not a workflow. It gives a fixed set of terms
  for designing "a system of agents that turns tickets, PRs and schedules into merged code", plus surveys of
  products per service slot and a checklist that defines when a design is finished (`SF/SKILL.md` L7, L48-98).
- It is **in-progress (beta)**: user-invoked only (`disable-model-invocation: true`), excluded from the plugin,
  "can change or disappear without warning" (`skills/in-progress/README.md` L3, L17; ADR 0002).
  History: added 2026-10-31 (`4ae2317`, upstream PR #1316), two small fixes since (`d18183f`, `9201b96`).
- It is **about execution, wayfinder is about planning.** Wayfinder's map ends "when the way is clear, with
  nothing left to decide before someone goes and does the thing" (`wayfinder/SKILL.md` L13); a factory is the
  thing that then does it. The two skills never reference each other.
- It has **no concept of human roles** (product owner, QA, ...). "Roles" in the factory are *tasks* performed by
  agent runs (explore, implement, review, rework, decompose...). Humans appear only as an undifferentiated
  "human" who files tickets, labels, reviews PRs and merges.
- It has **no chat-ingest design**. The nearest concept is the **ticket source** ("anything outside the
  factory that creates tickets: a feedback button, a monitor, an error tracker, an inbox"), with a
  dedup question per source. Chat appears only as a possible run trigger on bundled agent platforms and as an
  "outside filing" channel to check on trackers.
- Most reusable for team-wayfinder: the **"ticket tracker is the human interface"** principle, the
  **"a run never waits for a human"** rule (re-entry through tracker changes), **labels as routers**,
  **bot identity** (attributing agent vs human), the **ticket-source + dedup** framing for chat ingest, and the
  **"Question every task"** checklist, which maps well onto a per-Role checklist.

## 1. What software-factory defines

### Concepts (glossary, `SF/SKILL.md` L9-46)

Terms are canonical; each lists words to *avoid*.

| Term | Definition (paraphrased, with key wording quoted) |
| --- | --- |
| **Task** | "A kind of work the factory performs, defined once and run many times: review, explore, implement, ratchet." Works on a ticket, a PR, or the codebase. Avoid: job, workflow, action. |
| **Trigger** | The event that starts a run: a change in tracker or git host, an orchestrator clock, or another run. |
| **Run** | One execution of a task on one runner, a black box. "A run never waits for a human: it ends, and the human's later change to the ticket tracker or git host triggers a new run." Avoid: session. |
| **Runner** | The disposable machine. "A run's only memory of earlier runs is the ticket tracker, the git host and the orchestrator." |
| **Ticket tracker** | "Where tickets live, and the factory's human interface: humans schedule work by filing tickets, talk to agents in their comments, and their changes to tickets trigger runs." |
| **Ticket source** | "Anything outside the factory that creates tickets in the ticket tracker: a feedback button, a monitor, an error tracker, an inbox." Avoid: intake, data source. |
| **Git host** | Where branches, PRs, reviews live. |
| **Orchestrator** | Receives triggers, starts runs, records queued/in-flight/finished. |
| **Observability platform** | Optional; where runs' logs/traces go. "A run never decides on it until something writes it into the ticket tracker or git host." |

### Design flow (`SF/SKILL.md` L48-98)

1. **Start from the user's problem**, not the factory (untriaged tickets, PRs waiting...) and pick tasks from
   `EXAMPLE-TASKS.md`.
2. **Start slow**: "Every trigger is an accelerator. Accelerators without brakes make a slop cannon." Three
   brakes: automated checks, automated review, human review. Add one trigger at a time, throttled; "cap every
   loop of runs at a few tries before a human."
3. **Fill every slot** (tracker, source, git host, orchestrator, runner, observability), one product may fill
   several. Three reference designs: All on GitHub / Linear tickets / Own tracker. "Buy the services and build
   the tasks." Favour an off-the-shelf tracker.
4. **Question every task**: (1) what triggers it, (2) what it does and which services it reads/writes, (3) what
   it triggers next, (4) where a human re-enters, (5) what stops two runs doing the same work. For each ticket
   source: what stops it filing the same ticket twice?
5. **Done** when every slot names a product (or a deliberate none) and every task/source answers every question.

The skill is meant to be "call[ed] alongside a grilling session" (`skills/in-progress/README.md` L17;
`.changeset/software-factory-skill.md`).

### Agents / "roles" (`SF/EXAMPLE-TASKS.md`)

Agent behaviour is expressed as tasks, each with Trigger / Does / Triggers-next:
Explore (triage; "never pushes"; leaves findings on the ticket; non-easy cases end "labelled as waiting for a
human"), Implementer (draft PR), Automated review, Rework (bounded retries then human), Decompose (spec ->
dependent tickets; implementer picks next ticket whose deps are closed), Ratchet (daily), Fix (factory's own
failures; "fixes never chain"; always human review), Architecture (nightly, files candidates; "a human picks a
candidate and labels it"), Retro (1 in 10 merged PRs; proposes changes to the factory's own instructions).

Every chain has an explicit **human re-entry point**, always via a label or review on the tracker/git host.

### Ingest

- **Ticket sources** (`SF/SKILL.md` L32-34; `SF/EXAMPLE-TASKS.md` L53-59): a feedback button files tickets
  with the explore label pre-applied; a monitor files one ticket per problem and **comments on the open ticket
  instead when it sees the same problem again**, and reopens if the problem persists after a fix.
- **Outside filing** is a tracker-selection question: "how does a ticket source or customer create tickets:
  forms, email, chat, API?" (`SF/TICKET-TRACKERS.md` L71).
- **Thread** question: "can a human answer an agent in comments, and does that reply trigger the next run?"
  (`SF/TICKET-TRACKERS.md` L68).
- Chat as a trigger exists only on bundled agent platforms: runs "start from an @-mention or assignment in the
  git host or ticket tracker, a chat message, a schedule, or an HTTP call" (`SF/RUNNERS.md` L39).

### Multiple humans

Not modelled. Hints only:
- Tracker types are chosen partly by **who** files: "product, support or design staff schedule work" ->
  agent-native tracker such as Linear (`SF/TICKET-TRACKERS.md` L21); non-developers need an account, so a
  feedback button files through the API (L11); repo-native trackers are "the weakest" for outside filing, so "a
  factory graduates to a git-host tracker once others file tickets" (L53).
- **Identity**: "is there an API plus a bot identity, so runs act as themselves and humans tell agent from
  colleague?" (`SF/TICKET-TRACKERS.md` L69); `GIT-HOSTS.md` L68 adds that a separate bot identity lets an
  automated review approve a PR another identity authored.
- Guest roles appear once, as a feature to verify on Plane (`SF/TICKET-TRACKERS.md` L38).

## 2. Relation to wayfinder

| | wayfinder (`skills/engineering/wayfinder/SKILL.md`) | software-factory |
| --- | --- | --- |
| Status | Promoted, ships in plugin | In-progress beta, not shipped |
| Purpose | Plan: resolve decisions until the way to a destination is clear (L7, L13) | Design an execution system that turns tickets into merged code |
| Unit of work | Decision ticket, child issue of a `wayfinder:map` issue (L21, L57-65) | Task (kind of work) and run (one execution) |
| Human involvement | HITL vs AFK per ticket type; HITL "only resolves through that live exchange; the agent never stands in for the human's side" (L75) | Runs never wait for humans; humans re-enter by changing tracker / git host |
| Concurrency | Claim = assign to the dev driving the map, first (L67); user may run tickets in parallel (L128) | Question 5: "What stops two runs doing the same work?"; concurrency groups (`SF/RUNNERS.md` L19) |
| Dependencies | Native tracker blocking; frontier = open, unblocked, unclaimed (L69) | Decompose task records dependencies; implementer picks next ticket whose deps are closed |
| Tracker | Tracker-specific ops via `/setup-matt-pocock-skills`; first-class GitHub, GitLab, local markdown only (`.out-of-scope/mainstream-issue-trackers-only.md`) | Surveys six tracker types incl. Linear, Jira, Notion; tracker is a slot to fill |
| Humans | One "dev driving the map" | One undifferentiated "human" |

Points of contact: wayfinder's output (a clear spec) is a natural input to the factory's **Decompose task**
("a spec ticket is labelled" -> tickets with dependencies), and both share the tracker-centric memory model
(state lives in the issue tracker, not in a session). Wayfinder's research tickets already follow the factory
shape (AFK subagent, writes to a never-merged `research/<name>` branch; L77, L115).

## 3. What team-wayfinder could reuse or align with

**Reuse directly (vocabulary and principles)**

1. **"The ticket tracker is the human interface."** For a multi-human, role-based map this is the right
   default: each Role interacts with the map only through issues, comments, labels, assignment.
2. **Re-entry through tracker changes.** The factory rule "a run never waits for a human" matches
   wayfinder's one-ticket-per-session model; for team-wayfinder it suggests that handing a ticket to another Role
   is a tracker change (assign / label), not a session that blocks.
3. **Ticket source + dedup** as the frame for ingest from chat: treat a chat channel as a ticket source; the
   design must answer "what stops it filing the same ticket twice?", and the monitor pattern (comment on the
   existing open ticket instead of filing a new one) is a ready-made answer.
4. **Labels as the router** (`SF/TICKET-TRACKERS.md` L11, L67): on GitHub, labels are the dependable routing
   field. A `role:<name>` label (or assignment) per ticket fits alongside wayfinder's existing `wayfinder:<type>`
   labels. Note wayfinder says `wayfinder:` labels are "the only labels a map and its tickets carry" (L65), so a
   role label is a deliberate deviation team-wayfinder must decide on.
5. **Bot identity**: distinguish agent comments from Role-holders' comments; on GitHub use a GitHub App, not
   `GITHUB_TOKEN`, if any automation must chain (`SF/GIT-HOSTS.md` L81).
6. **The five questions per task** adapt into a per-Role checklist: what triggers this Role's work, what it
   reads/writes, what it hands off next, where another human re-enters, what stops two people resolving the
   same ticket.
7. **"Start slow" / bounded loops**: cap automated loops before handing to a human; relevant if team-wayfinder
   ever auto-fires AFK tickets.

**Align with, but don't copy**

- The **survey files** (trackers, git hosts, runners, observability) are product research dated 2026-10 and
  self-declared stale-prone; useful only if team-wayfinder needs non-GitHub trackers (Linear/Jira are where
  "product, support or design staff" live). Upstream's own plugin refuses first-class non-GitHub/GitLab trackers
  (`.out-of-scope/mainstream-issue-trackers-only.md`), so a team variant targeting Jira/Linear would go through
  the setup skill's "Other" prose path.
- Factory **tasks are agent roles, not human roles.** Team-wayfinder's Roles (PO, developer, QA) must be
  defined fresh; there is nothing upstream to inherit. A loose mapping exists (Explore ~ QA/triage, Decompose ~
  PO/dev, Automated review ~ QA/reviewer), but upstream does not draw it.

**Caveats**

- Upstream will not accept a team-wayfinder skill as a contribution (`.out-of-scope/new-skills.md`); it must be
  published separately.
- `software-factory` is beta and may change or vanish (`skills/in-progress/README.md` L3). Pin the SHA above if
  quoting it.
- Nothing upstream addresses **multiple humans claiming/owning tickets by Role**; wayfinder's claim model
  ("assign it to the dev driving the map") assumes a single driver. That is the gap team-wayfinder fills.
