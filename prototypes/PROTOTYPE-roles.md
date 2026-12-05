# PROTOTYPE — throwaway draft of `docs/agents/roles.md` (default Preset)

> Question: [Default Preset: Base Role descriptions](https://github.com/akosgintl/team-wayfinder/issues/17).
> Not the real file. React to the wording; the validated text goes into the ticket's resolution.

---

# Role catalogue

Preset: `default`

| Slug            | Name          | Answers for                                                                                                          |
| --------------- | ------------- | -------------------------------------------------------------------------------------------------------------------- |
| `product-owner` | Product owner | **What** we build and **why**: the problem, who it's for, the scope, what comes first, and when the outcome is good enough. |
| `ux`            | UX designer   | **How people experience it**: user flows, interaction, wording on screen, and accessibility.                         |
| `architect`     | Software architect | **The system's shape across work items**: boundaries, integrations, data model, and qualities (security, performance, scale) that are costly to reverse. |
| `developer`     | Developer     | **How one piece of work gets built**: implementation approach, code-level design, technical feasibility and effort. |
| `qa`            | QA engineer   | **How we know it works**: testable acceptance criteria, test strategy, quality risks, and the bar a change must pass. |

## Team-added Roles

_None yet._

---

## Overlap test: sample questions → proposed Role

Each line is a question the Agent might see while charting. If two Roles both fit, the descriptions overlap.

| # | Question                                                                 | Proposed      | Close call?                                   |
| - | ------------------------------------------------------------------------ | ------------- | --------------------------------------------- |
| 1 | Should guest checkout ship in v1 or later?                               | product-owner | —                                             |
| 2 | What should the empty-state of the dashboard say and offer?              | ux            | product-owner (if "offer" = scope)            |
| 3 | Do we split billing into its own service?                                | architect     | —                                             |
| 4 | Which library do we use to parse the CSV import?                         | developer     | architect (if it becomes a cross-cutting dep) |
| 5 | What does "done" mean for the import: which file sizes must work?        | qa            | product-owner (the size limit itself is scope) |
| 6 | How do we test the payment flow without hitting the real provider?       | qa            | developer                                     |
| 7 | Where do we store uploaded files, and for how long?                      | architect     | product-owner (retention as a business rule)  |
| 8 | Is the onboarding wizard three steps or one long form?                   | ux            | —                                             |
| 9 | Can we meet a 200 ms response time on the search page?                   | architect     | developer (feasibility)                       |
| 10 | Which error message does the user see when the upload fails?            | ux            | —                                             |

Tie-break rules the descriptions imply (candidates for an extra clause):

- **product-owner vs qa** — PO decides *what* is acceptable; QA decides *how it is verified*.
- **architect vs developer** — architect if the choice spans more than one work item or is costly to reverse; otherwise developer.
- **product-owner vs ux** — PO decides *whether* something is in; UX decides *how* it is presented and used.

---

## Verdict (2026-12-05)

- Descriptions stay one line; tie-breaks stay implicit in the wording, no "not this" clauses.
- Sample-question assignments above accepted as-is (including #7 and #9 → architect).
- Display names: consistent, longer person-role form (Product owner, Developer, QA engineer, UX designer, Software architect).
