# How agile teams take an idea from intake to "ready"

Research for issue #10 (child of planning map #1). Question: how do agile teams (Scrum, Kanban, SAFe, LeSS, Shape Up, dual-track / product discovery) move a new idea, request or initiative from intake to "ready to build"? Which Roles act at each step, which sessions do they use, and what shape does each session have?

Participant shapes used throughout:

- **Solo**: one person working alone.
- **Same-Role group**: several people who hold the same Role (e.g. all Developers, all members of several teams).
- **Cross-Role group**: one or more people from each of several Roles (e.g. PO + Developers, the PM/design/engineering trio).

Sources are primary where they could be reached. Notes on how reliable each source is are in [Source notes](#source-notes) at the end.

---

## 1. The common flow

All the frameworks share a funnel, even when they give its stages different names or none:

```
intake  ->  triage / screening  ->  discovery / shaping  ->  refinement  ->  commitment / planning  ->  build
(anyone)    (owner, often solo)     (small cross-Role)      (team)          (team + owner)
```

1. **Intake**: anyone can raise an idea. No framework limits who may submit.
   - SAFe team backlog: "Any team member can contribute stories"; items also come from the ART backlog, the team's local context, and retrospectives [SAFe Team Backlog].
   - SAFe portfolio: epic ideas enter a **Funnel** state of the portfolio Kanban [SAFe Portfolio Kanban].
   - Shape Up: there is **no central intake**. "Everyone can still track pitches, bugs, requests, or things they want to do independently without a central backlog", and Support, Product and programmers each keep their own lists [Shape Up ch. 7].
2. **Triage / screening**: one accountable owner decides whether the item is worth more effort.
   - Scrum: the Product Owner is "accountable for effective Product Backlog management", including "ordering Product Backlog items". The PO "may delegate" this work but "remains accountable" [Scrum Guide 2020].
   - SAFe portfolio: an initial **Reviewing** state decides whether the idea deserves analysis or belongs in a lower-level Kanban. Reviewing, Analyzing and Ready have WIP limits [SAFe Portfolio Kanban, via search summary].
   - Kanban: this is the **replenishment / commitment** cadence. It moves requests "over the commitment point" out of a pool of options [Kanban University cadences].
3. **Discovery / shaping**: reduce the risk of an idea before the team commits.
   - Dual-track: product manager, designer and lead engineer work "side by side" to produce "validated product backlog items" [SVPG Dual-Track]. Each discovery loop ends in "build it, kill it, or keep learning" [Patton].
   - Shape Up: **shaping** is "a closed-door, creative process" done by one generalist or by "one or two other people" [Shape Up ch. 2]. The output is a written **pitch** (problem, appetite, solution, rabbit holes, no-gos) [Shape Up ch. 6].
   - SAFe: in **Analyzing**, the Epic Owner builds a **Lean Business Case** (epic hypothesis, MVP, cost estimate) [SAFe Epic; SAFe Portfolio Kanban].
4. **Refinement**: break items down and clarify them until they can be done.
   - Scrum: refinement is "the act of breaking down and further defining Product Backlog items", "an ongoing activity". Items are "ready for selection" when they "can be Done by the Scrum Team within one Sprint". "The Developers who will be doing the work are responsible for the sizing" [Scrum Guide 2020].
   - LeSS: the whole team refines, "not a subset and not the PO or a separate analysis group alone". Refinement usually takes up to 10% of Sprint capacity [LeSS PBR].
   - Three Amigos: business, development and testing perspectives examine an increment "before, during, and after development" [Agile Alliance, Three Amigos].
5. **Commitment / planning**: the team pulls ready items in.
   - Scrum Sprint Planning: whole Scrum Team, at most 8 hours for a one-month Sprint. It covers three topics (why, what, how) and produces a Sprint Goal plus a Sprint Backlog [Scrum Guide 2020].
   - Shape Up betting table: senior leadership, "rarely goes longer than an hour or two". The output is a cycle plan [Shape Up ch. 8].
   - SAFe portfolio go/no-go: LPM decides at Portfolio Sync from the Lean Business Case [SAFe Portfolio Kanban, via search summary]. At ART level, **PI Planning** runs two days, every 8 to 12 weeks, with all teams [SAFe PI Planning].
   - Kanban: replenishment is the commitment to *do* an item. **Delivery Planning** is a separate, later commitment to a *date* [Kanban University cadences].

---

## 2. Roles at each step

| Step | Scrum | Kanban | SAFe (team + portfolio) | LeSS | Shape Up | Dual-track |
|---|---|---|---|---|---|---|
| Intake | anyone -> PO | anyone (no roles prescribed) | anyone; Funnel for epics | anyone -> PO | anyone, each keeps own list | anyone |
| Triage | PO (accountable) | replenishment participants | Epic Owner / LPM (Reviewing) | PO | the shaper picks what to shape | PM (with trio) |
| Discovery | not prescribed | not prescribed | Epic Owner (+ architects), Lean Business Case | teams with users/customers in PBR | shaper(s): 1 to 3 senior generalists | PM + designer + engineer trio, whole team "wherever possible" |
| Refinement | Scrum Team; Developers size | team-defined policies | PO + team | whole team(s) + PO | none: teams find their own tasks after the bet | delivery team |
| Commit / plan | whole Scrum Team | replenishment + delivery planning | LPM go/no-go; PI Planning; iteration planning | Sprint Planning One/Two | betting table (CEO/CTO-level) | team |

Kanban is the exception: its only role-like term is "Kanban system members ... those who participate in the value delivery of a Kanban system". It prescribes no roles and no meetings [Kanban Guide].

---

## 3. Sessions and ceremonies

Length is the source's own timebox where one exists. Otherwise it is marked as typical practice or not specified.

### Scrum (Scrum Guide 2020)

- **Product Backlog management (PO)**: **solo**, async. Input: stakeholder requests and the Product Goal. Output: an ordered backlog and created/communicated PBIs. Can be delegated, but accountability stays with the PO. The PO is one person, not a committee.
- **Product Backlog refinement**: "an ongoing activity", *not* a formal event. The Guide does not say who attends. Developers own sizing and the PO helps with trade-offs, so in practice it is **cross-Role** (PO + Developers). Can be sync or async. Output: items that are smaller, more precise, sized and ordered. No timebox.
- **Sprint Planning**: **cross-Role**, sync. Whole Scrum Team; "may also invite other people ... to provide advice". At most 8 hours per one-month Sprint. Input: Product Backlog, Product Goal, Increment, capacity. Output: Sprint Goal and Sprint Backlog.
- **Sprint Review**: **cross-Role + stakeholders**, sync. "a working session", not a presentation. It feeds new and changed PBIs back into intake.
- **Definition of Ready**: not in the Scrum Guide. The Guide only says items are "ready for selection". DoR is a team add-on that dates from 2008 [Agile Alliance DoR]. Scrum.org warns it can become a gate "weaponized" against the PO and should be built by the whole team [Scrum.org DoR].

### Kanban (Kanban Guide; Kanban University)

- **Definition of Workflow**: **cross-Role / all members**, sync, done once and revisited. It must define units of value, started/finished points, states, WIP control, explicit policies and a Service Level Expectation [Kanban Guide].
- **Replenishment / Commitment meeting**: **cross-Role**, sync. Weekly in Kanban University's example. Input: the pool of options. Output: items pulled over the commitment point [Kanban University cadences]. Third-party guides put the cadence anywhere from daily to monthly.
- **Delivery Planning**: commits to a delivery date. Kept separate from the commitment to do the work.
- **Strategy Review, Operations Review, Risk Review, Service Delivery Review**: higher-level feedback loops. The Kanban Guide says reviews "can occur continuously, at regular intervals, or through a combination", with "no requirement ... to wait for a formal meeting".

### SAFe (team and portfolio)

- **Epic analysis / Lean Business Case**: the Epic Owner drafts it (**solo**, async) with architects and others (**cross-Role**). Output: hypothesis, MVP, cost estimate, Lean Business Case.
- **Portfolio Sync / go-no-go**: **same-Role group** (the LPM leadership body: business owners, enterprise architect, etc.), sync. Input: Lean Business Case. Output: Go means it enters the portfolio backlog, sequenced by WSJF. No-go means it moves to Done.
- **Team backlog refinement**: PO + team (**cross-Role**), sync. The PO owns the team backlog. SAFe's public pages do not give a frequency; a weekly session is common practice (unverified, page behind login).
- **PI Planning**: all ART teams plus business owners and stakeholders, led by the RTE (**cross-Role, multi-team**), sync, 2 days every 8 to 12 weeks. Output: committed PI objectives per team and the ART planning board [SAFe PI Planning]. It includes team breakouts, which are cross-Role inside a team (detail behind login).
- **Iteration Planning**: team + PO, sync (standard SAFe; detail behind login).

### LeSS

- **Overall PBR**: PO + all teams or "a couple of representatives per team" (**cross-Role**), short and light. Output: related items split into groups and assigned to groups of teams [LeSS PBR].
- **Multi-team PBR**: the default. "All teams in the product group meet in the same room at the same time", plus SMEs, users, customers and the PO. **Same-Role-heavy, multi-team**, sync, about 10% of the Sprint. Output: items ready, meaning no more "what" questions, plus size/value/risk [LeSS PBR].
- **Single-team PBR**: rare, used mainly when one team works early on a very large item.
- **Sprint Planning One**: all teams + PO, "a relatively simple and often short meeting". Teams decide among themselves who takes which ready items [LeSS SP1].
- **Sprint Planning Two**: per team (or multi-team), creates the plan of work. This is **same-Role** if you count every team member as a Developer.

### Shape Up

- **Shaping**: **solo or 2 to 3 people**, private, async/closed-door. Mixed skills (design + technical + strategy) in one generalist or a small group. Output: a pitch [Shape Up ch. 2].
- **Pitch review**: **async, cross-Role**. The pitch is posted for people to read "on their own time". Comments "poke holes" but do not approve or reject [Shape Up ch. 6].
- **Betting table**: **same-Role (senior leadership)**, sync, one to two hours during the 2-week cool-down. Input: new pitches plus one or two revived ones. Output: a cycle plan that nobody can interrupt [Shape Up ch. 8].
- **No refinement or grooming**: "there's no 'grooming' or backlog to organize". The build team gets the whole shaped project and discovers its own tasks.

### Dual-track / continuous discovery

- **Discovery work**: **cross-Role trio** (PM, designer, engineer), continuous, partly sync (interviews, prototype tests) and partly async. Output: validated backlog items, prototypes as spec, or a kill decision [SVPG; Patton; Torres].
- Patton: "you shouldn't think of it as two processes – just two parts of one process". The PM, designer and senior engineer lead, but "must involve the whole team in discovery tasks wherever possible" [Patton].
- Torres: the trio is "jointly responsible for a shared outcome" and decides together [Product Talk].
- **Three Amigos / story kick-off**: business + development + testing (**cross-Role**), short, sync, held per story [Agile Alliance].

---

## 4. Where frameworks disagree

1. **Backlog or no backlog.** Scrum, SAFe and LeSS keep a single ordered backlog under one owner. Shape Up rejects a central backlog ("a big weight we don't need to carry"); unchosen pitches simply drop.
2. **Who refines.** The Scrum Guide does not name an owner for refinement; only sizing belongs to Developers. LeSS insists the *whole* team refines and warns against PO-only or analyst-only refinement. Shape Up has no refinement step: shapers do the risky thinking solo and builders do the rest after the bet. Dual-track puts it in a trio but wants the whole team involved.
3. **Definition of Ready.** Common in practice (Agile Alliance, SAFe practitioners) but absent from the Scrum Guide. Scrum.org warns it turns into a stage gate.
4. **Roles and meetings at all.** The Kanban Guide prescribes neither. Scrum prescribes accountabilities and events. SAFe prescribes many named roles (Epic Owner, RTE, LPM, Business Owners).
5. **Who commits.** Scrum and LeSS: the team, in Sprint Planning. Shape Up: senior leadership at the betting table, after which the team owns scope. SAFe: LPM for epics, teams for PI objectives (with a confidence vote, per common SAFe practice).
6. **Open or closed discovery.** Shape Up shaping is deliberately private ("closed-door"). Dual-track discovery is collaborative and should involve the whole team.
7. **Two commitments or one.** Kanban separates committing to *do* an item (replenishment) from committing to a *date* (delivery planning). Scrum merges both into Sprint Planning.

---

## 5. Reference table

| Session | Framework | Step | Shape | Sync/async | Typical length / cadence | Input | Output |
|---|---|---|---|---|---|---|---|
| Backlog management | Scrum | intake, triage | solo (PO) | async | continuous | requests, Product Goal | ordered backlog |
| Shaping | Shape Up | discovery | solo or 2-3 people | async, private | during the 6-week cycle | raw idea | pitch |
| Lean Business Case | SAFe | discovery | solo (Epic Owner) + cross-Role input | async | weeks | epic idea | LBC, MVP, hypothesis |
| Pitch commenting | Shape Up | discovery review | cross-Role | async | before betting | pitch | comments, gaps found |
| Discovery work | Dual-track | discovery | cross-Role trio | mixed | continuous, weekly touchpoints | opportunity | validated PBI / kill |
| Three Amigos | BDD practice | refinement | cross-Role (biz/dev/test) | sync | short, per story | story | examples / acceptance criteria |
| Backlog refinement | Scrum | refinement | cross-Role (PO + Devs) | sync or async | ongoing (no timebox) | PBIs | smaller, sized, ordered PBIs |
| Overall PBR | LeSS | refinement | cross-Role (PO + team reps) | sync | short | upcoming items | items split and assigned to teams |
| Multi-team PBR | LeSS | refinement | same-Role multi-team + PO/users | sync | about 10% of the Sprint | items | ready items |
| Replenishment | Kanban | triage + commit | cross-Role | sync | e.g. weekly | options pool | items past commitment point |
| Delivery planning | Kanban | commit (date) | cross-Role | sync | as needed | committed items | delivery date |
| Portfolio Sync go/no-go | SAFe | commit | same-Role (LPM) | sync | periodic | LBC | Go -> backlog / No-go |
| Betting table | Shape Up | commit | same-Role (senior leaders) | sync | 1-2 h every 6-8 weeks | pitches | cycle plan |
| Sprint Planning | Scrum | commit | cross-Role (whole team) | sync | at most 8 h per month-long Sprint | backlog, capacity | Sprint Goal + Sprint Backlog |
| Sprint Planning One | LeSS | commit | cross-Role multi-team | sync | short | ready items | item-to-team allocation |
| Sprint Planning Two | LeSS | plan | same-Role (one team) | sync | not specified | allocated items | task plan |
| PI Planning | SAFe | commit | cross-Role multi-team | sync | 2 days every 8-12 weeks | vision, ART backlog | PI objectives, ART board |
| Sprint Review | Scrum | feedback -> intake | cross-Role + stakeholders | sync | at most 4 h per month-long Sprint | Increment | backlog adaptations |

**Summary by shape**

- **Solo**: early in the flow. Ordering and triage (PO), shaping (Shape Up, often), drafting a business case (Epic Owner). The common rule is *one accountable person drafts, then others review*.
- **Same-Role group**: decision and allocation bodies. Shape Up's betting table, SAFe's LPM, LeSS multi-team PBR and Sprint Planning Two (all Developers). Its purpose is to pool capacity or authority across peers.
- **Cross-Role group**: the main way to clarify and commit. Refinement, Three Amigos, the discovery trio, Sprint Planning, replenishment, PI Planning. Every framework that defines Roles puts the *commit to build* step in a cross-Role session.
- **Async**: explicit in only a few places. Shape Up pitch comments, PO backlog work, shaping, and the Kanban Guide's statement that reviews need not be formal meetings. Everything else is assumed to be synchronous.

---

## 6. Implications for team-wayfinder (suggestions only, no decisions)

- **Mirror the funnel, not one framework.** A neutral flow (intake -> triage -> discovery -> refinement -> commit) maps onto every framework above. Roles plug into steps instead of being tied to Scrum names.
- **All three session shapes are well-attested and line up with steps.** Solo fits drafting and triage. Same-Role groups fit pooling peers (leadership bets, all-developer sizing). Cross-Role groups fit clarification and commitment. team-wayfinder could pick a default shape per ticket type based on which step the ticket belongs to.
- **Use "one accountable Role, many contributors".** Scrum's PO "remains accountable" even when delegating, and SAFe's Epic Owner works the same way. A decision ticket could have one owning Role plus consulted Roles.
- **Make async the default for drafting and review, sync for commitment.** This follows Shape Up's async pitch comments plus a short sync betting table. Grilling sessions could run as async comment rounds, with a sync session only for go/no-go.
- **Make "ready" an explicit, team-owned checklist, not a gate.** Base it on the Scrum Guide's "can be Done within one Sprint" and LeSS's "no further 'what' questions". Follow Scrum.org's caution that the whole team should own it.
- **Allow "kill" as a valid outcome of discovery tickets** (Patton's "build it, kill it, or keep learning"), and allow shaping-style private drafting before a ticket is shared.
- **Consider separating "commit to do" from "commit to when"** (Kanban's replenishment vs delivery planning) if team-wayfinder tracks scheduling.
- **The trio (PM, design, engineering) plus QA (Three Amigos) is the most widely cited cross-Role set.** It is a sensible default Role list: product owner, designer, developer, QA, with leadership/stakeholders as an optional approver Role.

---

## Sources

- [Scrum Guide 2020] https://scrumguides.org/scrum-guide.html
- [Kanban Guide] https://kanbanguides.org/english/
- [Kanban University cadences] https://kanban.university/kanban-cadences/
- [SAFe Team Backlog] https://framework.scaledagile.com/team-backlog/
- [SAFe Portfolio Kanban] https://framework.scaledagile.com/portfolio-kanban/
- [SAFe Epic] https://framework.scaledagile.com/epic/
- [SAFe PI Planning] https://framework.scaledagile.com/pi-planning/
- [LeSS PBR] https://less.works/less/framework/product-backlog-refinement
- [LeSS SP1] https://less.works/less/framework/sprint-planning-one
- [Shape Up ch. 2, Principles of Shaping] https://basecamp.com/shapeup/1.1-chapter-02
- [Shape Up ch. 6, Write the Pitch] https://basecamp.com/shapeup/1.5-chapter-06
- [Shape Up ch. 7, Bets, Not Backlogs] https://basecamp.com/shapeup/2.1-chapter-07
- [Shape Up ch. 8, The Betting Table] https://basecamp.com/shapeup/2.2-chapter-08
- [SVPG Dual-Track] https://www.svpg.com/dual-track-agile/
- [Patton] https://www.jpattonassociates.com/dual-track-development/
- [Product Talk, product trio] https://www.producttalk.org/2021/08/product-trio/
- [Agile Alliance, Three Amigos] https://www.agilealliance.org/glossary/three-amigos/
- [Agile Alliance DoR] https://www.agilealliance.org/glossary/definition-of-ready/
- [Scrum.org DoR] https://www.scrum.org/resources/blog/ready-or-not-demystifying-definition-ready-scrum

## Source notes

- **SAFe**: most article bodies on framework.scaledagile.com now require a login. Verified directly: PO owns the team backlog; intake sources; PI Planning (2 days, every 8 to 12 weeks, outputs); every epic needs an MVP, a Lean Business Case and a cost estimate, approved by Portfolio Leadership. The portfolio Kanban state names (Funnel, Reviewing, Analyzing, Ready, Implementing, Done), LPM go/no-go at Portfolio Sync, and WIP limits on Reviewing/Analyzing/Ready come from search-result summaries of SAFe's own pages. Treat them as likely but not quoted. Iteration Planning, breakouts and the confidence vote are standard SAFe but were not verified here.
- **Atlassian**: the agile coaching pages (backlog refinement, sprint planning) did not render their body text for the fetch tool, so this note does not cite them.
- **Kanban replenishment cadence**: Kanban University gives only an example (weekly). The ranges from daily to monthly come from vendor blogs (Businessmap, Nimble).
