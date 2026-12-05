# Team Wayfinder

A team-scale variant of wayfinding, where decision tickets on a shared map belong to agile team roles rather than to individual people.

## Language

**Role**:
A responsibility within an agile team (e.g. product owner, developer, QA), independent of the person who currently fills it. Tickets are tied to a **Role**, never directly to a person.
_Hungarian_: Szerepkör (avoid: szerep)
_Avoid_: Person, member, owner, assignee

**Role catalogue**:
The list of **Roles** used by every map in a repo. Each **Role** in it has a stable short name, a display name and a one-line description of what it answers for. It starts from a **Preset** and can only grow beyond it.
_Hungarian_: Szerepkör-katalógus
_Avoid_: Role list, role config

**Preset**:
A ready-made starting **Role catalogue** for a way of working, chosen once when a repo is set up and never switched afterwards. Its **Roles** are the **Base Roles**. The default **Preset** holds product owner, developer, QA, UX and architect.
_Hungarian_: Alapbeállítás (avoid: alapérték, előbeállítás)
_Avoid_: Template, profile

**Base Role**:
A **Role** that comes from the **Preset**. It can never be removed from the **Role catalogue** and its short name never changes; a team that doesn't need one leaves it unfilled in the **Roster**.
_Hungarian_: Alap szerepkör (avoid: alap szerep)
_Avoid_: Default role, built-in role

**Assignee**:
The one person working a ticket at a given moment, chosen by claiming the ticket or by being assigned to it. A ticket has at most one **Assignee**; the ticket still belongs to its **Role**.
_Hungarian_: Felelős
_Avoid_: Driver, owner

**Roster**:
A team's current mapping of each **Role** to the people who fill it. Only a person the **Roster** lists for a ticket's **Role** may become that ticket's **Assignee**.
_Hungarian_: Beosztás
_Avoid_: Team list, member mapping

**Frontier**:
The open tickets of a map that are not blocked and not yet claimed. A person sees as takeable only the part of the **Frontier** whose **Role** they fill according to the **Roster**.
_Hungarian_: Frontvonal
_Avoid_: Backlog, queue

**Claim**:
Taking a ticket from the **Frontier**, which makes the claimer its **Assignee**. Only a person who fills the ticket's **Role** according to the **Roster** may claim it, and always as themselves, never through an **Agent**.
_Hungarian_: Claim, as in "magára veszi a jegyet" (takes the ticket on themselves)
_Avoid_: Pick up, grab

**Unassign**:
An **Assignee** giving up a ticket without closing it, so it has no **Assignee** again and returns to the **Frontier** unless it is blocked.
_Hungarian_: Visszaadás, as in "le-/visszaadja a jegyet" (gives the ticket back)
_Avoid_: Release (means a software release in IT), unclaim, drop, abandon

**Session**:
An **Assignee** working a ticket live with the **Agent**. Anyone may be present and speak, whether or not the **Roster** lists them; what they say is input, and the **Assignee** decides and chooses whether to note who they agreed it with. This is the synchronous way of working a ticket.
_Hungarian_: Munkamenet
_Avoid_: Meeting, joint grilling

**Handover**:
An **Assignee** passing a ticket on mid-work, either by reassigning it within its **Role** or by **Unassign**, and leaving a summary on the ticket of what is settled and what is still open, so the next **Assignee** carries on from there. This is the sequential way of working a ticket.
_Hungarian_: Átadás
_Avoid_: Hand-off (that word is avoided for **Decision request**), transfer

**Agent**:
A machine helper that an **Assignee** calls on from their own session to research, prototype or propose. An **Agent** never decides, never fills a **Role** and is never an **Assignee**.
_Hungarian_: Ágens
_Avoid_: Bot, assistant

**Ask**:
A non-blocking question an **Assignee** puts to a person or to a **Role** on their own ticket. A **Role** is reached through everyone the **Roster** lists for it. Work on the ticket goes on while the **Ask** waits for an answer. Together with the **Decision request**, it is the asynchronous way to involve someone who isn't in the **Session** or needs time to answer.
_Hungarian_: Kérdés
_Avoid_: Consult, Consulted, question (the ticket body's Question is something else), async grilling

**Decision request**:
A ticket an **Assignee** raises for another **Role** or person, which blocks their own ticket until it is closed. It has its own **Role**, and an **Assignee** only when a person was named. Together with the **Ask**, it is the asynchronous way to involve someone who isn't in the **Session** or needs time to answer.
_Hungarian_: Blokkoló kérdés (also: eldöntendő kérdés)
_Avoid_: Blocking ticket, dependency, hand-off

**Waiting**:
The state of a claimed ticket that has at least one open **Decision request**. Its **Assignee** keeps working on it but can't close it.
_Hungarian_: Vár
_Avoid_: Blocked (kept for unclaimed tickets off the **Frontier**), on hold

## Relationships

- A ticket has exactly one **Role**, and that **Role** is in the repo's **Role catalogue**
- A new ticket's **Role** is proposed by the **Agent** from the ticket's question and the **Role** descriptions, and decided by the person creating the ticket, who may pick any **Role**, including ones they don't fill
- A ticket can only be given a **Role** that the **Roster** lists at least one person for
- Any **Role** can own any kind of ticket; a **Role** never limits whether its tickets are grilled, prototyped, researched or done as tasks
- A ticket the **Agent** works alone (research, or a task with no human step) belongs to a **Role** filled by the person who started it, and that person is its **Assignee** and answers for the result; the **Agent** closes it for them without review
- Anyone the **Roster** lists may change a ticket's **Role** at any time, as long as the new **Role** has people, and must leave the ticket in a state the next person can continue from
- A **Role** that the **Roster** has ever filled can never become unfilled; whoever removes its last person names a replacement. A **Base Role** never filled stays empty and gets no tickets. The only way a filled **Role** leaves the **Roster** is when a team-added **Role** is removed from the **Role catalogue**
- The **Roster** names each person by their identity on the repo's tracker, and nothing else
- Anyone who may change the repo may change the **Roster**; being on the **Roster** is not required
- A map **Session** can't start while the **Roster** is empty or invalid
- The **Roster** and **Role catalogue** never change during a map **Session**; when the **Agent** finds no fitting filled **Role** for a question, it says so and may suggest the team add or fill one, and the team decides outside the **Session**
- A **Role catalogue** holds every **Base Role** of its **Preset** plus any **Roles** the team adds; only team-added **Roles** can be removed
- A **Role** can be filled by zero or more people at once; a person can fill many **Roles**
- A ticket has at most one **Assignee** at a time, and that **Assignee** fills the ticket's **Role** according to the **Roster**
- A person becomes **Assignee** by **Claim** (taking the ticket on themselves) or by assignment (someone else gives it to them); either way only a person filling the ticket's **Role** qualifies, and reassignment stays within that **Role**
- Anyone the **Roster** lists may assign a ticket to a person filling its **Role**; a **Decision request** aimed at a person is one such assignment
- A blocked ticket can be neither claimed nor assigned
- A ticket never gets an **Assignee** automatically, even when the **Roster** lists only one person for its **Role**
- A **Waiting** ticket keeps its **Assignee**
- An **Assignee** whom the **Roster** no longer lists for the ticket's **Role** can't close it; they can only **Unassign** it or reassign it within that **Role**
- In RACI terms, a ticket's **Role** is Responsible (R) and its **Assignee** is Accountable (A)
- The **Assignee** decides and closes the ticket on behalf of its **Role**; other people filling that **Role** are at most consulted
- RACI's Consulted and Informed are not used: other **Roles** and people are involved only through an **Ask** or a **Decision request**
- An **Ask** or a **Decision request** can only go to a **Role** that the **Roster** lists at least one person for
- A **Decision request** aimed at a person makes that person its **Assignee** and takes one of the **Roles** they fill; one aimed at a **Role** goes unclaimed onto that **Role**'s **Frontier**
- A ticket is **Waiting** while any of its **Decision requests** is open, and it can't be closed until all of them are
- A ticket is worked one **Session** at a time, by its **Assignee**; there is no asynchronous or multi-**Assignee** way of working it
- An answer given by someone present in a **Session** needs no **Ask** or **Decision request**; one is raised only for someone who isn't there or who needs time to answer
