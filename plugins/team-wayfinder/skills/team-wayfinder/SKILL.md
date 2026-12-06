---
name: team-wayfinder
description: Plan a huge chunk of work (more than one agent run can hold) as a shared map of decision tickets on your issue tracker, and resolve them one at a time until the way to the destination is clear.
disable-model-invocation: true
metadata:
  credits:
    skill: wayfinder
    author: Matt Pocock
    url: "https://github.com/mattpocock/skills/blob/v1.3.2/skills/engineering/wayfinder/SKILL.md"
    version: "1.3.2"
    commit: d1478fcb140db0b93c0c8df17bcfd311844749d0
---

A loose idea has arrived, too big for one agent run, and wrapped in fog: the way from here to the **destination** isn't visible yet. Wayfinding is about finding that way, not charging at the destination. This skill charts the way as a **shared map** on the repo's issue tracker, then works its **decision tickets** (questions whose resolution is a decision, not slices of a build to execute) one at a time until the route is clear.

The destination varies per effort, and naming it is the first act of charting: it shapes every ticket. It might be a spec to hand off and iterate on, a decision to lock before planning starts, or a change made in place like a data-structure migration. The map is domain-agnostic: engineering work, course content, whatever fits the shape.

## Plan, don't do

Wayfinder is **planning** by default: each ticket resolves a decision, and the map is done when the way is clear, with nothing left to decide before someone goes and does the thing. The pull to just do the work is usually the signal you've reached the edge of the map and it's time to hand off. An effort can override this in its **Notes**, carrying execution into the map itself, but absent that, produce decisions, not deliverables.

## Refer by name

Every map and ticket is an issue, so it has a **name**: its title. In everything the human reads (narration, the map's Decisions-so-far), refer to it by that name, never by a bare id, number, or slug. A wall of `#42, #43, #44` is illegible; names read at a glance. The id and URL don't vanish; a name wraps its link, but they ride _inside_ the name, never stand in for it.

## The Map

The map is a single issue on this repo's issue tracker, labelled `wayfinder:map`, the canonical artifact. Its tickets are child issues of the map.

The map is an **index**, not a store. It lists the decisions made and points at the tickets that hold their detail; a decision lives in exactly one place, its ticket, so the map never restates it, only gists it and links.

**Where the map, its child tickets, blocking, and Frontier queries physically live is tracker-specific.** The tracker doc is `docs/agents/issue-tracker.md`, unless you were pointed at another. If there is none, tell the user to run `/setup-matt-pocock-skills`. Consult the tracker doc's "Wayfinding operations" section for how _this_ repo expresses them, and its "Team wayfinding operations" section for the Role operations this skill adds: each quoted operation name below, such as "Claim, then verify", is one of those, and [operations.md](operations.md) lists its inputs and what it returns or changes. If no tracker has been provided, default to the local-markdown tracker.

### The map body

The whole map at low resolution, loaded once per run. Open tickets are **not** listed: they are open child issues, found by query.

```markdown
## Destination

<what reaching the end of this map looks like: the spec, decision, or change this effort is finding its way to. One or two lines; every run orients to it before choosing a ticket.>

## Notes

This is a team-wayfinder map; work it with `/team-wayfinder`.

<domain; skills every run should consult; standing preferences for this effort>

## Decisions so far

<!-- the index: one line per closed ticket, enough to judge relevance, then zoom the link for the detail the ticket holds -->

- [<closed ticket title>](link): <one-line gist of the answer>

## Not yet specified

<!-- see "Fog of war": in-scope fog you can't ticket yet; graduates as the Frontier advances -->

## Out of scope

<!-- see "Out of scope": work ruled beyond the destination; closed, never graduates -->
```

### Tickets

Each ticket is a **child issue** of the map; the tracker's issue id is its identity. Its body is the question, sized to one 100K token agent run:

```markdown
## Question

<the decision or investigation this ticket resolves>
```

Each ticket carries a `wayfinder:<type>` label, one of `research`, `prototype`, `grilling`, `task` (see [Ticket Types](#ticket-types)), and exactly one `role:<slug>` label naming its Role (see [Proposing Roles](#proposing-roles)), written with "Set a ticket's Role". The map carries `wayfinder:map` only. These are the only labels a map and its tickets carry, never a triage label like `ready-for-agent`: they are decisions, not implementation work.

A ticket has at most one **Assignee**, the person working it now. A person becomes Assignee by a [Claim](#claim), **first**, before any work, so concurrent runs skip the ticket. The Assignee _is_ the claim: an open ticket with no Assignee is unclaimed. A ticket changes hands only as [Pass a ticket on](#pass-a-ticket-on) says.

Blocking uses the tracker's **native** dependency relationship: essential because it renders the Frontier _visually_ in the tracker's own UI, so the human sees what's takeable without opening the map. Only a tracker that lacks native blocking falls back to a body convention. A ticket is **unblocked** when every ticket blocking it is closed; the **Frontier** is the open, unblocked, unclaimed children, the edge of the known.

A ticket's **Role** is its one `role:<slug>` label ("Read a ticket's `role:` labels"). A ticket with no `role:` label, more than one, or one whose slug isn't in the catalogue has a **bad label**: nobody takes it from the Frontier until someone fixes its labels. A bad label never stops the run; only a broken Roster does.

**A person's Frontier** is the part of the Frontier whose Role they fill according to the Roster (any of them, if they fill several), in map order; read it with "Per-person Frontier". Everyone sees the whole Frontier, and each person takes only from their own part of it.

The **person** in a run is whoever runs the skill, known by the run's tracker identity ("Get the run's tracker identity").

The answer isn't part of the body; it's recorded on resolution (see [Work through the map](#work-through-the-map)). Assets created while resolving a ticket are linked from the issue, not pasted in.

### Unfilled Roles

A Role the Roster lists nobody for is **unfilled**. Nothing goes to an unfilled Role: no new ticket, no Role change, no Ask, no Decision request. When a request names one, **refuse** it: change nothing, name the Role, say the Roster lists nobody for it, and ask for a filled Role instead.

### Proposing Roles

Every new ticket, charted or graduated from fog, gets its Role through one **proposal block**, settled before any ticket is created.

1. **Propose** a Role for each new ticket: the catalogue Role whose "answers for" matches the ticket's question, with a one-line reason. Propose only Roles the Roster fills. The question decides the Role, never the type: any Role can own any `wayfinder:<type>`. The exception is an [AFK ticket](#afk-tickets): it belongs to whoever starts it, so propose a Role that person fills (while charting, the person charting). When no filled Role fits a question, say so on its line, propose the closest filled Role, and suggest the team add or fill a Role; the team decides that between runs, so the catalogue and Roster stay as loaded.
2. **Show the block**: one list, one line per new ticket, giving its title, proposed Role and reason. Ask the person to confirm it or change any line.
3. **Settle the block.** The person may give a ticket any Role in the catalogue, including Roles they don't fill; an [unfilled Role](#unfilled-roles) is refused. When their request already settles it (proposals accepted in advance, or Roles named), apply that and still show the block. The block is settled when every line holds a filled Role the person has confirmed. Until then, create no ticket; if the request leaves it unsettled, stop with nothing created.

Each created ticket then gets the `role:<slug>` label of its settled Role, with "Set a ticket's Role".

## Ticket Types

Every ticket is either **HITL** (human in the loop, worked live in its Assignee's [Session](#session)) or **AFK**, driven by the agent alone. A HITL ticket only resolves through that live exchange; the agent never stands in for any person's side of it (a grilling agent that answers its own questions has broken this).

- **Research** (AFK): Reading documentation, third-party APIs, or local resources like knowledge bases to surface a fact a decision waits on. Resolved by a subagent that calls the Skill tool with "research". Use when knowledge outside the current working directory is required.
- **Prototype** (HITL): Raise the fidelity of the discussion by making a cheap, rough, concrete artifact to react to (an outline, a rough take, a stub, or UI/logic code) by calling the Skill tool with "prototype". Links the prototype as an asset. Use when "how should it look" or "how should it behave" is the key question.
- **Grilling** (HITL): Conversation. The default case. Always call the Skill tool twice, for "grilling" and "domain-modeling".
- **Task** (HITL or AFK): Manual work that must happen before a _decision_ can be made: nothing to decide, prototype, or research, but the discussion is blocked until it's done. Signing up for a service so its API can be judged, provisioning access, moving data so its shape can be seen. This is the one type that _does_ rather than decides, and it earns its place by unblocking a decision, not by delivering the destination. The agent drives it alone where it can (AFK); otherwise it hands the human a precise checklist (HITL). Resolved when the work is done; the answer records what was done and any resulting facts (credentials location, new URLs, row counts) later tickets depend on.

### AFK tickets

An AFK ticket (research, or a task the Agent drives alone) belongs to the person who starts it. They [Claim](#claim) it, under one of the Roles they fill, before the Agent does any work; the Claim rules apply unchanged. The Agent then works it as that person and resolves it without review: resolution comment, close, context pointer, as soon as the work is done. The person who started it answers for the result.

Research findings are **facts**. A decision that waits on them lives in its own ticket, of the deciding Role, which the research ticket blocks; the research resolution records the facts and leaves the choice to that ticket.

## Claim

A **Claim** makes the person the ticket's Assignee. Work is always pulled: a ticket gets an Assignee only through a Claim or an explicit assignment, never automatically, even when the Roster lists one person for its Role. A stale claim stays until its Assignee gives it up. There are no locks; claim-then-verify keeps one Assignee per ticket. Use "Claim, then verify" for every read and write below.

1. **Check** the ticket, re-read now rather than taken from the Frontier you read earlier. Claim it only when all of these hold:
   - it is open and **unblocked**: every ticket blocking it is closed;
   - its one `role:` label names a Role the person fills according to the Roster;
   - it has no Assignee.

   These hold whatever the user asks, including covering for someone or reserving a ticket for later. When one fails, **refuse**: leave the ticket as it is and name the reason: the open blockers by name, the Role the person would need (its display name, and who fills it), or the current Assignee.
2. **Assign** the person, as the first write on the ticket.
3. **Verify**: re-read the ticket's Assignees. When anyone besides the person is listed, their claim landed at the same moment and wins: remove the person, leave the other Assignee in place, say so, and claim the next ticket of the person's Frontier, from step 1. When the person's Frontier has no ticket left, say so and stop.

The claimer is always a person, under the run's tracker identity. The Agent works _for_ that person: it fills no Role, is never an Assignee, and makes every Claim under the person's identity, never its own or a bot's. When asked to claim as the Agent or a bot, refuse and say that an Agent can't claim a ticket or be its Assignee. When the run's tracker identity isn't a person ("Check that a user is a person"), claim nothing.

## Pass a ticket on

A ticket changes hands, or Role, through these four moves. Each may be the whole request: do it as soon as [Run start](#run-start) is done, and work no ticket unless asked. Re-read the ticket before each move, as in [Claim](#claim).

Check who is asking first. Assign and Change Role are open to anyone the Roster lists, Unassign only to the ticket's Assignee. When the person may not make the move, or any other check fails, **refuse**: leave the ticket as it is and name the reason (for the person: that the Roster lists them for no Role, or who the ticket's Assignee is).

- **Assign**: anyone the Roster lists may make a person the ticket's one Assignee, replacing any Assignee it has. Check it as a [Claim](#claim), for the person being assigned: the ticket is open and unblocked (refused: name its open blockers), and the person is a person who fills the ticket's Role according to the Roster (refused: name the Role's display name and who fills it). Use "Assign a person".
- **Unassign**: the Assignee gives the ticket up without closing it. Use "Unassign"; the ticket stays open and returns to the Frontier unless it is blocked.
- **Handover**: an Assign that replaces an Assignee, and every Unassign, first leaves one comment on the ticket with "Comment on a ticket": a **Settled** part (what is decided so far) and an **Open** part (what is still to decide), so the next Assignee carries on from there. Take both from the person; ask for them when the request gives neither.
- **Change Role**: anyone the Roster lists may move the ticket to another Role in the catalogue at any time; an [unfilled Role](#unfilled-roles) is refused. Use "Set a ticket's Role", then remind the person to leave the ticket in a state the next person can continue from: a Handover summary for work already done.

### Roster drift

Each time this run reads a ticket that has an Assignee, check that the Roster lists that Assignee for the ticket's Role; a passing check goes unmentioned. When it fails, the ticket is in **Roster drift**: say so, naming the ticket, its Assignee, its Role and who fills it. Its Assignee may then only Unassign it or Assign it to someone who fills the Role, each a Handover. Closing it is refused, whatever the user asks: name the drift and offer those two moves. Drift is found only when a run touches the ticket; nothing watches for it in between.

## Session

A HITL ticket is worked in its Assignee's **Session**, one Session per ticket at a time. Anyone may be present (a call, Three Amigos, refinement), whether or not the Roster lists them. What they say is **input**; the Assignee decides and closes the ticket. Put your questions to the Assignee, and record as the answer only what the Assignee settles.

- **Grilling**: offer a joint Session: suggest the Assignee brings in whoever the question touches. **Prototype**: a joint Session is allowed. **HITL task**: hand the Assignee a checklist.
- Grilling happens live, in the Session. Someone who isn't present, or needs time to answer, is followed up outside the Session; ticket comments carry no grilling.
- When the Assignee names who they agreed a decision with ("agreed with QA"), note it in the resolution comment. Keep no participants list and no minutes.

## Involve other Roles

An answer given live in the Session is input and needs nothing more. To involve someone who isn't present, or who needs time to answer, the Assignee has exactly two tools, both raised from their own ticket without anyone's approval: an **Ask**, which blocks nothing, and a **Decision request**, which blocks the ticket until it is closed.

Either goes to a person or to a Role. A Role is reached through the people the Roster lists for it. An [unfilled Role](#unfilled-roles) is refused, raising nothing; offer two ways on as well: ask a named person instead, or add someone to the Roster first (between runs, see [Change the Role catalogue or Roster](#change-the-role-catalogue-or-roster)). A named person must be a user the tracker knows ("Check that a user exists").

### Ask

Post it on the Assignee's own ticket with "Post an Ask". To a Role, list the people the Roster has for it as `<display name>: @a, @b` and mention every one of them, unless the Assignee narrows it to one of them. To a person, mention them. Any one answer is enough, and work on the ticket goes on meanwhile. Only a later comment by someone the Ask mentions, other than its own author, answers it ("List unanswered Asks").

### Decision request

A Decision request is a new ticket: a child of the map, never of the asking ticket. Its body is the question, and its `wayfinder:<type>` is chosen as for any ticket (see [Ticket Types](#ticket-types)). Create it, with its blocking edge on the asking ticket, through "Raise a Decision request".

- **To a Role**: it gets that Role and no Assignee, so it lands on the Frontier of everyone filling that Role, for any of them to claim.
- **To a person**: that person is its Assignee, and it gets one of the Roles the Roster lists them for: the only one, or, when they fill several, the one settled by a [Proposing Roles](#proposing-roles) block limited to their Roles. A person the Roster lists for no Role is refused, with the same two ways on.

The asking ticket keeps its Assignee.

### Waiting

A claimed ticket with an open blocker is **Waiting** ("Detect Waiting"); the tracker stores no status for it. "Blocked" stays the word for unclaimed tickets off the Frontier. A Waiting ticket keeps its Assignee, who keeps working it and may raise more Asks and Decision requests; its close waits for its blockers (step 4 of [Work through the map](#work-through-the-map) refuses it until then).

## Fog of war

The map is _deliberately_ incomplete: don't chart what you can't yet see. Beyond the live tickets lies the **fog of war**: the dim view of decisions and investigations you can tell are coming but can't yet pin down, because they hang on questions still open. Resolving a ticket clears the fog ahead of it, graduating whatever's now specifiable into fresh tickets, one at a time, until the way to the destination is clear and no tickets remain.

The map's **Not yet specified** section is where that dim view is written down: the suspected question, the area to revisit later. It's the undiscovered ground beyond the Frontier, _toward_ the destination: everything here is in scope, just not sharp enough to ticket. Write as loosely or as fully as the view allows; it doubles as a signpost for collaborators reading where the effort is headed.

**Fog or ticket?** The test is whether you can state the question precisely now, _not_ whether you can answer it now.

- **Ticket when** the question is already sharp, even if it's blocked and you can't act on it yet.
- **Not yet specified when** you can't yet phrase it that sharply. Don't pre-slice the fog into ticket-sized pieces: it's coarser than a ticket, and one patch may graduate into several tickets, or none, once the Frontier reaches it.

**Not yet specified** excludes what's already decided (Decisions so far), what's already a live ticket, and what's out of scope (the next section).

## Out of scope

Fog only ever gathers _toward_ the destination. The destination fixes the scope, so work beyond it is **out of scope**: it isn't fog, and it doesn't belong in **Not yet specified**. It gets its own **Out of scope** section on the map: work you've consciously ruled out of _this_ effort. Scope, not sharpness, lands it here.

Out-of-scope work never graduates (the Frontier stops at the destination), so it returns only if the destination is redrawn, and then as a fresh effort, not a resumption.

Ruling something out of scope is a scoping act, not a step on the route. When a ticket that already exists turns out to sit past the destination (mis-scoped in while charting, or exposed by a resolution), **close it** (a closed ticket is unambiguously off the Frontier) and leave one line in the **Out of scope** section: the gist plus why it's out of scope, linking the closed ticket. It stays out of **Decisions so far**, which records the route actually walked; a scope boundary isn't a step on it.

## Invocation

Each invocation is one **run**. The request picks its entry point:

- [Setup](#setup): the user asks to set up the repo, or it has no Role catalogue or Roster yet. Runs in place of Run start.
- [Chart the map](#chart-the-map): the user brings a loose idea. [Run start](#run-start) first.
- [Work through the map](#work-through-the-map): the user brings a map, and maybe a ticket. Run start first.
- A single move on one ticket, asked for on its own: a [Pass a ticket on](#pass-a-ticket-on) move, an [Ask](#ask) or a [Decision request](#decision-request). Run start first, then that move only.
- [Change the Role catalogue or Roster](#change-the-role-catalogue-or-roster): skips Run start, as that section says.

Whatever the entry point, **never resolve more than one ticket per run**, with the exception of research tickets, each resolved by its own subagent.

### Setup

Setup readies the repo for its first map and touches no map. Do the steps in order. The tracker identity and the labels go through the "Team wayfinding operations" that step 1 settles.

1. **Write the Team wayfinding operations.** When the tracker doc is for GitHub, put the contents of [adapters/github.md](adapters/github.md) into it, copied as they are: they replace its "Team wayfinding operations" section, or go right after its "Wayfinding operations" section when it has none. Any other tracker keeps the "Team wayfinding operations" section its tracker doc already has; when it has none, stop and tell the user this tracker has no Team wayfinding operations yet.
2. **Choose the Preset.** Each file in [presets/](presets/) is a Preset, named by its file name without `.md`. Take the one the user named; when they named none, take the only one, or list them and ask when there are several. When `docs/agents/roles.md` already exists, the repo already has its catalogue: keep it, and skip this step and the next.
3. **Write the Role catalogue**: copy the chosen Preset's file, as it is, to `docs/agents/roles.md`.
4. **Write the first Roster**, when `docs/agents/roster.md` doesn't exist yet; an existing Roster stays as it is. Get the run's tracker identity ("Get the run's tracker identity"), and take the Roles the user said they fill (ask when they named none). Each must be a slug in the catalogue. Write one `## <slug>` section per picked Role, in catalogue order, each holding the single bullet `- <identity>`: the format Run start reads.
5. **Create the `role:` labels**: for every Role in the catalogue, create the label `role:<slug>` with "Create a label", the Role's display name as its description.
6. **Report** the files written and the labels created, and tell the user to commit `docs/agents/` and push it to the default branch: every run reads the catalogue and Roster from there.

When the user also asked to work a map, continue with Run start.

### Run start

A run rests on three things: the **Role catalogue**, the **Roster**, and the person running it. Load each once, here, before you read the map. They stay fixed for the rest of the run, even if the files change meanwhile.

1. **Load the Role catalogue**: read `docs/agents/roles.md` with "Read a file from the default branch on the remote": each Role's slug, display name, and what it answers for. When the file is absent there, the default **Preset** in [presets/default.md](presets/default.md) is the catalogue.
2. **Get the run's tracker identity** ("Get the run's tracker identity").
3. **Read the Roster**: read `docs/agents/roster.md` with "Read a file from the default branch on the remote". Its format: one `## <slug>` section per filled Role, in catalogue order, each listing people as `- <tracker identity>` bullets and nothing else.
4. **Validate the Roster.** It is broken when:
   - the file is missing;
   - it is empty: it has no Role section;
   - a section lists nobody;
   - a section's slug isn't in the catalogue;
   - it names a user the tracker doesn't know (check every listed person with "Check that a user exists").

   Check every rule against every section and person. A broken Roster **refuses** the run: name each problem found (the rule, and the section, slug, or user it hit), say it must be fixed in `docs/agents/roster.md` on the default branch, and end the run with the map and tracker untouched. A refusal is final for this run, whatever the user asked for.
5. **Report the start** in one line: who is running the skill and which Roles they fill.

### Chart the map

User invokes with a loose idea.

1. **Name the destination.** Call the Skill tool twice, for "grilling" and "domain-modeling", to pin down what this map is finding its way to: the spec, decision, or change. The destination fixes the scope, so it's settled first.
2. **Map the Frontier.** Grill again, **breadth-first** this time: fan out across the whole space rather than deep on any one thread, surfacing the open decisions and the first steps takeable now. **If this surfaces no fog** (the way to the destination is already clear, the whole journey small enough for one run), you don't need a map. Stop and ask the user how they'd like to proceed.
3. **Settle the Roles, then create the map.** Run [Proposing Roles](#proposing-roles) for the tickets you can specify now; once the block is settled, create the map (label `wayfinder:map`): Destination and Notes filled in (Notes opening with the team-wayfinder line), Decisions-so-far empty, the fog sketched into **Not yet specified**.
4. **Create the tickets you can specify now** as child issues of the map, each with its settled `role:<slug>` label ("Set a ticket's Role"), then wire blocking edges in a **second pass** (issues need ids before they can reference each other). Write cross-references in that pass too, with real ids: a placeholder `#<n>` auto-links to an unrelated issue. Wiring sorts them into the Frontier and the blocked; everything you can't yet specify stays in the fog: the **Not yet specified** section.
5. **Fire the research subagents.** For each unblocked `research` ticket you just created, first [Claim](#claim) it for the person charting (see [AFK tickets](#afk-tickets)); a refused Claim leaves that ticket on the Frontier, unfired. Then spin up a subagent with a fresh context window that calls the Skill tool with "research" to resolve it in parallel, capturing its findings on a throwaway `research/<name>` branch with a context pointer from the ticket. Push the branch but open no PR: it is never merged.
6. Stop: charting is one run's work; it hand-resolves nothing.

### Work through the map

User invokes with a map (URL or number). A ticket is **optional**: without one, you pick the next decision, not the user.

1. Load the **map**: the low-res view, not every ticket body.
2. Choose the ticket. If the user named one, use it. Otherwise read the person's Frontier ("Per-person Frontier"), report each bad-label ticket by name with its problem, and take the first ticket of the person's Frontier; when it has none, say so and stop. **Claim it** (see [Claim](#claim)) before any work.
3. Resolve it as the type its `wayfinder:<type>` label names (see [Ticket Types](#ticket-types)). Read the label, not just the body: the body never states the type. **Zoom as needed**: fetch the full body of any related or closed ticket on demand; call the Skill tool for whichever skills the `## Notes` block names. If in doubt, call the Skill tool twice, for "grilling" and "domain-modeling".
4. Record the resolution, after three checks:
   - **Roster drift**: when the ticket is in [Roster drift](#roster-drift), refuse to close it as that section says.
   - **Waiting**: when the ticket is [Waiting](#waiting), **refuse** to close it: leave it open and unchanged, name each open ticket blocking it, and say it closes once they are closed.
   - **Unanswered Asks** ("List unanswered Asks"): **warn** the Assignee about each, naming who was asked and what, and list each one in the resolution comment. This is a reminder, not a gate: the ticket still closes.

   Then post the answer as a **resolution comment**, **close** the issue, and **append a context pointer** to the map's Decisions-so-far.
5. Settle the Roles of every new ticket this step adds, surfaced or graduated, in one [Proposing Roles](#proposing-roles) block first. Add newly-surfaced tickets (create-then-wire); graduate any fog the answer has made specifiable, clearing each graduated patch from **Not yet specified** so it lives only as its new ticket. If the answer reveals that a ticket (this one or another) sits beyond the destination, **rule it out of scope** rather than resolving it on the route. If the decision invalidates other parts of the map, update or delete those tickets.

The user may run unblocked tickets in parallel, so expect other runs to be editing the tracker concurrently.

## Change the Role catalogue or Roster

When the user asks to add, rename, describe or remove a Role, or to add or remove people in the Roster, run these steps. They skip Run start on purpose: the catalogue and Roster stay fixed during a run, so they change between runs. Leave every map and ticket as it is. People may also edit `docs/agents/roles.md` and `docs/agents/roster.md` by hand under the repo's own rules; these steps add no permission check of their own.

1. **Read both files** with "Read a file from the default branch on the remote": the versions the next run loads. The repo has one catalogue, shared by every map.
2. **Find the Base Roles.** They are the Roles of the Preset the catalogue's `Preset:` line names, by slug, taken from that Preset's file in this skill's [presets/](presets/) folder, never from the catalogue's own table. A missing or edited `Preset:` line lifts no protection: when the line is absent or names no file in [presets/](presets/), the Base Roles are the Roles of every Preset whose slugs all appear in the catalogue, or of the default Preset when none does. Every other Role is **team-added**.
3. **Check the change against every rule below.** When it breaks one, **refuse**: change no file, and name the rule and the Role or person it hit. When a change has several parts, refuse the whole of it.

   Role catalogue:
   - A Base Role stays in the catalogue. A team with nobody for it leaves it unfilled in the Roster.
   - A Base Role's slug never changes. Its display name may be renamed and its "Answers for" extended, keeping what it means.
   - A team may add a Role: a new row with an unused slug, a display name and a one-line "Answers for".
   - Removing a team-added Role takes its Roster section with it. Before removing it, run "List a Role's open tickets". When it has any, **warn** first: name each ticket, say it should move to another Role, and remove the Role only after the user confirms (a confirmation the user already gave in this request counts).
   - Changing a team-added Role's slug is removing that Role and adding a new one: apply both rules.

   Roster:
   - Each section lists at least one person, and a section, once it exists, stays: the Role has been filled. Removing a Role's last person is refused unless the user names a replacement, who then fills it. A section leaves only with its team-added Role.
   - A person added must be a user the tracker knows ("Check that a user exists"), and a new section uses a slug from the catalogue, in catalogue order.
4. **Save the change** with "Save a change to the Role catalogue or Roster". When it adds a Role, also create its label `role:<slug>` with "Create a label", the Role's display name as its description. Then report what changed in one line per file.
