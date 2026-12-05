---
name: team-wayfinder
description: Plan a huge chunk of work (more than one agent session can hold) as a shared map of decision tickets on your issue tracker, and resolve them one at a time until the way to the destination is clear.
disable-model-invocation: true
metadata:
  credits:
    skill: wayfinder
    author: Matt Pocock
    url: "https://github.com/mattpocock/skills/blob/v1.3.2/skills/engineering/wayfinder/SKILL.md"
    version: "1.3.2"
    commit: d1478fcb140db0b93c0c8df17bcfd311844749d0
---

A loose idea has arrived, too big for one agent session, and wrapped in fog: the way from here to the **destination** isn't visible yet. Wayfinding is about finding that way, not charging at the destination. This skill charts the way as a **shared map** on the repo's issue tracker, then works its **decision tickets** (questions whose resolution is a decision, not slices of a build to execute) one at a time until the route is clear.

The destination varies per effort, and naming it is the first act of charting: it shapes every ticket. It might be a spec to hand off and iterate on, a decision to lock before planning starts, or a change made in place like a data-structure migration. The map is domain-agnostic: engineering work, course content, whatever fits the shape.

## Plan, don't do

Wayfinder is **planning** by default: each ticket resolves a decision, and the map is done when the way is clear, with nothing left to decide before someone goes and does the thing. The pull to just do the work is usually the signal you've reached the edge of the map and it's time to hand off. An effort can override this in its **Notes**, carrying execution into the map itself, but absent that, produce decisions, not deliverables.

## Refer by name

Every map and ticket is an issue, so it has a **name**: its title. In everything the human reads (narration, the map's Decisions-so-far), refer to it by that name, never by a bare id, number, or slug. A wall of `#42, #43, #44` is illegible; names read at a glance. The id and URL don't vanish; a name wraps its link, but they ride _inside_ the name, never stand in for it.

## The Map

The map is a single issue on this repo's issue tracker, labelled `wayfinder:map`, the canonical artifact. Its tickets are child issues of the map.

The map is an **index**, not a store. It lists the decisions made and points at the tickets that hold their detail; a decision lives in exactly one place, its ticket, so the map never restates it, only gists it and links.

**Where the map, its child tickets, blocking, and frontier queries physically live is tracker-specific.** The tracker doc is `docs/agents/issue-tracker.md`, unless you were pointed at another. If there is none, tell the user to run `/setup-matt-pocock-skills`. Consult the tracker doc's "Wayfinding operations" section for how _this_ repo expresses them, and its "Team wayfinding operations" section for the Role operations this skill adds. If no tracker has been provided, default to the local-markdown tracker.

### The map body

The whole map at low resolution, loaded once per session. Open tickets are **not** listed: they are open child issues, found by query.

```markdown
## Destination

<what reaching the end of this map looks like: the spec, decision, or change this effort is finding its way to. One or two lines; every session orients to it before choosing a ticket.>

## Notes

<domain; skills every session should consult; standing preferences for this effort>

## Decisions so far

<!-- the index: one line per closed ticket, enough to judge relevance, then zoom the link for the detail the ticket holds -->

- [<closed ticket title>](link): <one-line gist of the answer>

## Not yet specified

<!-- see "Fog of war": in-scope fog you can't ticket yet; graduates as the frontier advances -->

## Out of scope

<!-- see "Out of scope": work ruled beyond the destination; closed, never graduates -->
```

### Tickets

Each ticket is a **child issue** of the map; the tracker's issue id is its identity. Its body is the question, sized to one 100K token agent session:

```markdown
## Question

<the decision or investigation this ticket resolves>
```

Each ticket carries a `wayfinder:<type>` label, one of `research`, `prototype`, `grilling`, `task` (see [Ticket Types](#ticket-types)). `wayfinder:` labels are the only labels a map and its tickets carry, never a triage label like `ready-for-agent`: they are decisions, not implementation work.

A ticket has at most one **Assignee**, the person working it now. A person becomes Assignee by a [Claim](#claim), **first**, before any work, so concurrent sessions skip the ticket. The Assignee _is_ the claim: an open ticket with no Assignee is unclaimed.

Blocking uses the tracker's **native** dependency relationship: essential because it renders the frontier _visually_ in the tracker's own UI, so the human sees what's takeable without opening the map. Only a tracker that lacks native blocking falls back to a body convention. A ticket is **unblocked** when every ticket blocking it is closed; the **frontier** is the open, unblocked, unclaimed children, the edge of the known.

A ticket's **Role** is its one `role:<slug>` label. A ticket with no `role:` label, more than one, or one whose slug isn't in the catalogue has a **bad label**: it stays on no one's Frontier until someone fixes its labels. A bad label never stops the Session; only a broken Roster does.

A person's **Frontier** is the part of the frontier whose Role they fill according to the Roster (any of them, if they fill several), in map order. They see the whole frontier but take only from their own Frontier. "Team wayfinding operations" says how to read it.

The answer isn't part of the body; it's recorded on resolution (see [Work through the map](#work-through-the-map)). Assets created while resolving a ticket are linked from the issue, not pasted in.

## Ticket Types

Every ticket is either **HITL** (human in the loop, worked live in its Assignee's [Session](#session)) or **AFK**, driven by the agent alone. A HITL ticket only resolves through that live exchange; the agent never stands in for any person's side of it (a grilling agent that answers its own questions has broken this).

- **Research** (AFK): Reading documentation, third-party APIs, or local resources like knowledge bases to surface a fact a decision waits on. Resolved by a subagent that calls the Skill tool with "research". Use when knowledge outside the current working directory is required.
- **Prototype** (HITL): Raise the fidelity of the discussion by making a cheap, rough, concrete artifact to react to (an outline, a rough take, a stub, or UI/logic code) by calling the Skill tool with "prototype". Links the prototype as an asset. Use when "how should it look" or "how should it behave" is the key question.
- **Grilling** (HITL): Conversation. The default case. Always call the Skill tool twice, for "grilling" and "domain-modeling".
- **Task** (HITL or AFK): Manual work that must happen before a _decision_ can be made: nothing to decide, prototype, or research, but the discussion is blocked until it's done. Signing up for a service so its API can be judged, provisioning access, moving data so its shape can be seen. This is the one type that _does_ rather than decides, and it earns its place by unblocking a decision, not by delivering the destination. The agent drives it alone where it can (AFK); otherwise it hands the human a precise checklist (HITL). Resolved when the work is done; the answer records what was done and any resulting facts (credentials location, new URLs, row counts) later tickets depend on.

## Claim

A **Claim** makes the person running the Session the ticket's Assignee. Work is always pulled: a ticket gets an Assignee only through a Claim or an explicit assignment, never automatically, even when the Roster lists one person for its Role. A stale claim stays until its Assignee gives it up. There are no locks; claim-then-verify keeps one Assignee per ticket. Use "Claim, then verify" in "Team wayfinding operations" for every read and write below.

1. **Check** the ticket, re-read now rather than taken from the Frontier you read earlier. Claim it only when all of these hold:
   - it is open and **unblocked**: every ticket blocking it is closed;
   - its one `role:` label names a Role the person fills according to the Roster;
   - it has no Assignee.

   These hold whatever the user asks, including covering for someone or reserving a ticket for later. When one fails, **refuse**: leave the ticket as it is and name the reason: the open blockers by name, the Role the person would need (its display name, and who fills it), or the current Assignee.
2. **Assign** the person, as the first write on the ticket.
3. **Verify**: re-read the ticket's Assignees. When anyone besides the person is listed, their claim landed at the same moment and wins: remove the person, leave the other Assignee in place, say so, and claim the next ticket of the person's Frontier, from step 1. When the Frontier has no ticket left, say so and stop.

The claimer is always a person, under the session's tracker identity. The Agent works _for_ that person: it fills no Role, is never an Assignee, and makes every Claim under the person's identity, never its own or a bot's. When asked to claim as the Agent or a bot, refuse and say that an Agent can't claim a ticket or be its Assignee. When the session's tracker identity isn't a person ("Check that a user is a person"), claim nothing.

## Session

A HITL ticket is worked in its Assignee's **Session**, one Session per ticket at a time. Anyone may be present (a call, Three Amigos, refinement), whether or not the Roster lists them. What they say is **input**; the Assignee decides and closes the ticket. Put your questions to the Assignee, and record as the answer only what the Assignee settles.

- **Grilling**: offer a joint Session: suggest the Assignee brings in whoever the question touches. **Prototype**: a joint Session is allowed. **HITL task**: hand the Assignee a checklist.
- Grilling happens live, in the Session. Someone who isn't present, or needs time to answer, is followed up outside the Session; ticket comments carry no grilling.
- When the Assignee names who they agreed a decision with ("agreed with QA"), note it in the resolution comment. Keep no participants list and no minutes.

## Fog of war

The map is _deliberately_ incomplete: don't chart what you can't yet see. Beyond the live tickets lies the **fog of war**: the dim view of decisions and investigations you can tell are coming but can't yet pin down, because they hang on questions still open. Resolving a ticket clears the fog ahead of it, graduating whatever's now specifiable into fresh tickets, one at a time, until the way to the destination is clear and no tickets remain.

The map's **Not yet specified** section is where that dim view is written down: the suspected question, the area to revisit later. It's the undiscovered frontier _toward_ the destination: everything here is in scope, just not sharp enough to ticket. Write as loosely or as fully as the view allows; it doubles as a signpost for collaborators reading where the effort is headed.

**Fog or ticket?** The test is whether you can state the question precisely now, _not_ whether you can answer it now.

- **Ticket when** the question is already sharp, even if it's blocked and you can't act on it yet.
- **Not yet specified when** you can't yet phrase it that sharply. Don't pre-slice the fog into ticket-sized pieces: it's coarser than a ticket, and one patch may graduate into several tickets, or none, once the frontier reaches it.

**Not yet specified** excludes what's already decided (Decisions so far), what's already a live ticket, and what's out of scope (the next section).

## Out of scope

Fog only ever gathers _toward_ the destination. The destination fixes the scope, so work beyond it is **out of scope**: it isn't fog, and it doesn't belong in **Not yet specified**. It gets its own **Out of scope** section on the map: work you've consciously ruled out of _this_ effort. Scope, not sharpness, lands it here.

Out-of-scope work never graduates (the frontier stops at the destination), so it returns only if the destination is redrawn, and then as a fresh effort, not a resumption.

Ruling something out of scope is a scoping act, not a step on the route. When a ticket that already exists turns out to sit past the destination (mis-scoped in while charting, or exposed by a resolution), **close it** (a closed ticket is unambiguously off the frontier) and leave one line in the **Out of scope** section: the gist plus why it's out of scope, linking the closed ticket. It stays out of **Decisions so far**, which records the route actually walked; a scope boundary isn't a step on it.

## Invocation

Two modes. Either way, run [Session start](#session-start) first, and **never resolve more than one ticket per session**, with the exception of research tickets.

### Session start

A **Session** rests on three things: the **Role catalogue**, the **Roster**, and who is running it. Load each once, here, before you read the map. They stay fixed for the rest of the Session, even if the files change meanwhile.

1. **Load the Role catalogue** from `docs/agents/roles.md`: each Role's slug, display name, and what it answers for. When the file is absent, the default **Preset** in [presets/default.md](presets/default.md) is the catalogue.
2. **Get the session's tracker identity**, as the tracker doc's "Team wayfinding operations" says.
3. **Read the Roster** (`docs/agents/roster.md`) from the default branch on the remote, as "Team wayfinding operations" says. Its format: one `## <slug>` section per filled Role, in catalogue order, each listing people as `- <tracker identity>` bullets and nothing else.
4. **Validate the Roster.** It is broken when:
   - the file is missing;
   - it is empty: it has no Role section;
   - a section lists nobody;
   - a section's slug isn't in the catalogue;
   - it names a user the tracker doesn't know (check every listed person with "Team wayfinding operations").

   Check every rule against every section and person. A broken Roster **refuses** the Session: name each problem found (the rule, and the section, slug, or user it hit), say it must be fixed in `docs/agents/roster.md` on the default branch, and end the session with the map and tracker untouched. A refusal is final for this session, whatever the user asked for.
5. **Report the start** in one line: who is running the Session and which Roles they fill.

### Chart the map

User invokes with a loose idea.

1. **Name the destination.** Call the Skill tool twice, for "grilling" and "domain-modeling", to pin down what this map is finding its way to: the spec, decision, or change. The destination fixes the scope, so it's settled first.
2. **Map the frontier.** Grill again, **breadth-first** this time: fan out across the whole space rather than deep on any one thread, surfacing the open decisions and the first steps takeable now. **If this surfaces no fog** (the way to the destination is already clear, the whole journey small enough for one session), you don't need a map. Stop and ask the user how they'd like to proceed.
3. **Create the map** (label `wayfinder:map`): Destination and Notes filled in, Decisions-so-far empty, the fog sketched into **Not yet specified**.
4. **Create the tickets you can specify now** as child issues of the map, then wire blocking edges in a **second pass** (issues need ids before they can reference each other). Write cross-references in that pass too, with real ids: a placeholder `#<n>` auto-links to an unrelated issue. Wiring sorts them into the frontier and the blocked; everything you can't yet specify stays in the fog: the **Not yet specified** section.
5. **Fire the research subagents.** For each `research` ticket you just created, spin up a subagent with a fresh context window that calls the Skill tool with "research" to resolve it in parallel, capturing its findings on a throwaway `research/<name>` branch with a context pointer from the ticket. Push the branch but open no PR: it is never merged.
6. Stop: charting is one session's work; it hand-resolves nothing.

### Work through the map

User invokes with a map (URL or number). A ticket is **optional**: without one, you pick the next decision, not the user.

1. Load the **map**: the low-res view, not every ticket body.
2. Choose the ticket. If the user named one, use it. Otherwise read the Frontier of the person running the Session, report each bad-label ticket by name with its problem, and take the Frontier's first ticket; when it is empty, say so and stop. **Claim it** (see [Claim](#claim)) before any work.
3. Resolve it as the type its `wayfinder:<type>` label names (see [Ticket Types](#ticket-types)). Read the label, not just the body: the body never states the type. **Zoom as needed**: fetch the full body of any related or closed ticket on demand; call the Skill tool for whichever skills the `## Notes` block names. If in doubt, call the Skill tool twice, for "grilling" and "domain-modeling".
4. Record the resolution: post the answer as a **resolution comment**, **close** the issue, and **append a context pointer** to the map's Decisions-so-far.
5. Add newly-surfaced tickets (create-then-wire); graduate any fog the answer has made specifiable, clearing each graduated patch from **Not yet specified** so it lives only as its new ticket. If the answer reveals that a ticket (this one or another) sits beyond the destination, **rule it out of scope** rather than resolving it on the route. If the decision invalidates other parts of the map, update or delete those tickets.

The user may run unblocked tickets in parallel, so expect other sessions to be editing the tracker concurrently.

## Change the Role catalogue or Roster

When the user asks to add, rename, describe or remove a Role, or to add or remove people in the Roster, run these steps instead of a mode. This is not a Session: skip Session start, and leave every map and ticket as it is. People may also edit `docs/agents/roles.md` and `docs/agents/roster.md` by hand under the repo's own rules; these steps add no permission check of their own.

1. **Read both files** as they are now. A **Base Role** is one from the Preset that the catalogue's `Preset:` line names (the default Preset is [presets/default.md](presets/default.md)); every other Role is **team-added**. The repo has one catalogue, shared by every map.
2. **Check the change against every rule below.** When it breaks one, **refuse**: change no file, and name the rule and the Role or person it hit. When a change has several parts, refuse the whole of it.

   Role catalogue:
   - A Base Role stays in the catalogue. A team with nobody for it leaves it unfilled in the Roster.
   - A Base Role's slug never changes. Its display name may be renamed and its "Answers for" extended, keeping what it means.
   - A team may add a Role: a new row with an unused slug, a display name and a one-line "Answers for".
   - Removing a team-added Role takes its Roster section with it. Before removing it, run "List a Role's open tickets". When it has any, **warn** first: name each ticket, say it should move to another Role, and remove the Role only after the user confirms (a confirmation the user already gave in this request counts).
   - Changing a team-added Role's slug is removing that Role and adding a new one: apply both rules.

   Roster:
   - Each section lists at least one person, and a section, once it exists, stays: the Role has been filled. Removing a Role's last person is refused unless the user names a replacement, who then fills it. A section leaves only with its team-added Role.
   - A person added must be a user the tracker knows ("Check that a user exists"), and a new section uses a slug from the catalogue, in catalogue order.
3. **Save the change** with "Save a change to the Role catalogue or Roster", then report what changed in one line per file.
