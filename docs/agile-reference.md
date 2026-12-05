# Agile reference

Outside terms that come up while designing team-wayfinder: agile practices, responsibility models and project-management sources. This is study material, not part of the spec. team-wayfinder's own vocabulary lives in [`GLOSSARY.md`](../GLOSSARY.md); where a term here is adopted there, the glossary wins.

Each entry gives a one- or two-line meaning, the Hungarian term where one is in use, and a source. Detail and full citations are in the research files:

- [`research/responsibility-models.md`](https://github.com/akosgintl/team-wayfinder/blob/research/responsibility-models/research/responsibility-models.md)
- [`research/agile-intake-to-ready.md`](https://github.com/akosgintl/team-wayfinder/blob/research/agile-intake-to-ready/research/agile-intake-to-ready.md)

## Responsibility models

**RACI** (responsibility assignment matrix). For each task or decision, it says who:

| Letter | English | Hungarian | Meaning | How many |
|---|---|---|---|---|
| R | Responsible | Végrehajtó | does the work | one or more |
| A | Accountable | Felelős | owns the outcome and signs it off | exactly one person |
| C | Consulted | Konzultált | is asked before the decision (two-way) | zero or more |
| I | Informed | Tájékoztatott | is told after the decision (one-way) | zero or more |

One person may be both R and A. Hungarian texts sometimes translate R as "Felelős" too; in this project, **Felelős** always means A and **Végrehajtó** always means R. Source: PMBOK 5th ed. §9.1.2.1 (via Wikipedia, "Responsibility assignment matrix").

How team-wayfinder uses RACI: the ticket's **Role** is R and the ticket's **Assignee** is A (see `GLOSSARY.md`; in Hungarian the **Assignee** is the **Felelős**). C and I are not adopted: [Involving other Roles in a ticket](https://github.com/akosgintl/team-wayfinder/issues/13) replaced them with the simpler **Ask** (non-blocking) and **Decision request** (blocking).

**RACI variants.** Each adds a letter to RACI:

- **RASCI**: S = Support, people who help R.
- **RACI-VS**: V = Verifier, S = Signatory, for regulated sign-off.
- **CAIRO**: O = Out of the loop, people deliberately not involved.
- **RACI+F**: F = Facilitation, proposed for Scrum.

Source: Wikipedia, "Responsibility assignment matrix".

**PARIS.** An early PMBOK chart (2000): Participant, Accountable, Review required, Input required, Sign-off required.

**DACI.** A decision-making model popularised by Atlassian: **D**river (runs the decision process), **A**pprover (exactly one, has the final say), **C**ontributors (experts who give input), **I**nformed. Source: [Atlassian Team Playbook](https://www.atlassian.com/team-playbook/plays/daci).

**RAPID.** Bain's decision model: **R**ecommend, **A**gree (a veto, given to few), **P**erform, **I**nput, **D**ecide (ideally one). It is the only model that separates proposing from deciding. Source: [Bain, "RAPID Decision Making"](https://www.bain.com/insights/rapid-decision-making/).

**Delegation Poker / Delegation Board.** A Management 3.0 practice (Jurgen Appelo). For each decision area, a manager and a team vote with cards on how much authority the team gets. There are seven levels: Tell, Sell, Consult, Agree, Advise, Inquire, Delegate. The results go on a Delegation Board and are revisited as trust grows. It sets the rules for a whole team, not for a single ticket. Source: [Management 3.0](https://management30.com/practice/delegation-poker/).

## Agile practices and frameworks

**Scrum accountabilities.** Scrum defines three: Product Owner (one person, not a committee; stays accountable even when they delegate), Scrum Master, and Developers. The team chooses who works on what. Hungarian: Product Owner / termékgazda, Scrum Master, fejlesztők. Source: [Scrum Guide 2020](https://scrumguides.org/scrum-guide.html).

**Product Backlog Refinement (PBR).** Ongoing work to clarify, split and size backlog items before they are planned. LeSS runs it with the whole team, usually up to about 10% of a Sprint. Hungarian: backlog-finomítás. Source: Scrum Guide 2020; [LeSS PBR](https://less.works/less/framework/product-backlog-refinement).

**Definition of Ready (DoR).** A team-made checklist for when an item can be planned. It is not in the Scrum Guide, and Scrum.org warns it can turn into a gate. Source: Agile Alliance; Scrum.org.

**Three Amigos.** A short, per-story meeting from BDD practice. Business (PO/BA), development and testing look at a story together before work starts and agree on examples and acceptance criteria. Source: [Agile Alliance](https://www.agilealliance.org/glossary/three-amigos/).

**Discovery trio.** Product manager, designer and engineer, who explore an idea together before the team commits to it. This comes from dual-track / continuous discovery.

**Shape Up: shaping, pitch, betting table.** Basecamp's method:

- **Shaping**: a small closed-door group of one to three people turns an idea into a **pitch**, which covers the problem, the appetite, the solution, rabbit holes and no-gos.
- **Betting table**: senior leaders choose which pitches to build in the next cycle.

Source: Shape Up (Ryan Singer).

**Kanban replenishment.** A recurring meeting that decides which items move from the pool of options past the commitment point. Committing to a date is a separate, later step, called delivery planning. Source: Kanban Guide; Kanban University.

**SAFe terms.**

- **Epic Owner**: drafts the Lean Business Case.
- **Lean Portfolio Management (LPM)**: makes the go/no-go decision.
- **PI Planning**: a two-day planning event for all teams of an Agile Release Train, held every 8 to 12 weeks.

Source: [Scaled Agile Framework](https://framework.scaledagile.com/). Many SAFe pages now need a login.

## Other sources

**PMBOK.** PMI's *Project Management Body of Knowledge*, the reference guide of classic, non-agile project management. RACI comes from it.

**BPMN swimlane.** In a BPMN process diagram, a lane groups the activities that belong to one participant or role. It is a good picture of team-wayfinder: each **Role** is a lane, and the **Roster** says which people work in that lane.

## Methods for sharpening terms

**Ubiquitous Language.** From Domain-Driven Design (Eric Evans, 2003): the team and the code use one shared, precise vocabulary for the domain, and every ambiguity in it is treated as a design problem. `GLOSSARY.md` is this project's ubiquitous language. Hungarian: közös (egységes) szakmai nyelv. Source: Evans, *Domain-Driven Design*, ch. 2.

**Example-sentence test.** Put each candidate term into the same concrete sentence ("Anna ___ the ticket, now she is accountable") and see which one reads true. It is the scenario technique of DDD applied to wording: terms are judged in use, not in isolation.

**Decision matrix (Pugh matrix).** List the options as rows and the criteria as columns, then score or annotate how each option meets each criterion. Stuart Pugh's version compares every option against one baseline. Hungarian: döntési mátrix. Source: Pugh, *Total Design* (1991).
