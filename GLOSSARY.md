# Team Wayfinder

A team-scale variant of wayfinding, where decision tickets on a shared map belong to agile team roles rather than to individual people.

## Language

**Role**:
A responsibility within an agile team (e.g. product owner, developer, QA), independent of the person who currently fills it. Tickets are tied to a **Role**, never directly to a person.
_Hungarian_: Szerepkör
_Avoid_: Person, member, owner, assignee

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
Taking a ticket from the **Frontier**, which makes the claimer its **Assignee**. Only a person who fills the ticket's **Role** according to the **Roster** may claim it.
_Hungarian_: Claim, as in "magára veszi a jegyet" (takes the ticket on themselves)
_Avoid_: Pick up, grab

**Agent**:
A machine helper that an **Assignee** calls on from their own session to research, prototype or propose. An **Agent** never decides, never fills a **Role** and is never an **Assignee**.
_Hungarian_: Ágens
_Avoid_: Bot, assistant

## Relationships

- A ticket has exactly one **Role**
- A **Role** can be filled by zero or more people at once; a person can fill many **Roles**
- A ticket has at most one **Assignee** at a time, and that **Assignee** fills the ticket's **Role** according to the **Roster**
- A person becomes **Assignee** by **Claim** (taking the ticket on themselves) or by assignment (someone else gives it to them); either way only a person filling the ticket's **Role** qualifies, and reassignment stays within that **Role**
- In RACI terms, a ticket's **Role** is Responsible (R) and its **Assignee** is Accountable (A)
- The **Assignee** decides and closes the ticket on behalf of its **Role**; other people filling that **Role** are at most consulted
