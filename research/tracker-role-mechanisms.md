# Expressing Role and responsibility in GitHub, Linear and Jira

Research for [#4](https://github.com/akosgintl/team-wayfinder/issues/4) (child of map #1). Researched 2026-12-03 against official docs, API schemas and CLI help.

**Question.** For GitHub Issues, Linear and Jira, which native mechanisms can express (1) which **Role** a ticket belongs to and (2) who is working it? Also: native sub-issues/parent links, native blocking dependencies, and the CLI/API an agent can use.

A **Role** is a team responsibility (product owner, developer, QA…), independent of whoever fills it. So the question is really whether each tracker has a *non-person* dimension that can carry the Role, kept separate from the *person* dimension (the assignee).

## TL;DR

- **"Who is working it" maps cleanly everywhere: the assignee.** GitHub allows up to 10 assignees. Linear and Jira allow exactly one, though Linear can additionally *delegate* to an agent.
- **No tracker has a native "Role" concept.** Each needs a convention built on a categorisation primitive:
  - **GitHub:** a `role:*` label (works everywhere, can't enforce one value), or a single-select **issue field** `Role` (enforces one value, newer, and `gh` has no flag for it).
  - **Linear:** a **label group** `Role`. Issue label groups are single-select, so they enforce one Role per ticket. Linear has no custom fields.
  - **Jira:** a single-select **custom field** `Role` is the cleanest. **Components** (with a component lead / default assignee) come closest to a native "Role → person" mapping. Labels are free-text and work as a fallback.
- **The Role → person mapping isn't native anywhere** except Jira's component lead / default assignee. For GitHub and Linear it must live in a convention, e.g. a roster file in the repo or on the map.
- **Parent/child and blocking are native in all three**, and all three can be used from a CLI or API. Jira's blocking is a configurable *link type* ("Blocks"), not a first-class field.

## GitHub Issues

| Mechanism | Native facts | Fit for Role / worker |
|---|---|---|
| Labels | Repo-scoped, free-form, any number per issue. `gh issue create/edit --label/--add-label`. | **Role (fallback):** `role:developer` etc. Nothing stops two `role:*` labels being applied at once. |
| Issue types | Org- or user-level, up to 25 types; defaults Bug/Task/Feature. `gh issue create/edit --type`. [docs](https://docs.github.com/en/issues/tracking-your-work-with-issues/configuring-issues/managing-issue-types-in-an-organization) | One per issue, but semantically it's the "kind of work", not "who's responsible". Better kept for ticket kind (research/decision…). |
| Issue fields (custom fields) | Org- or user-level typed fields: single-select, text, number, date, and multi-select (multi-select per the personal-account changelog only). Limits: 25 fields, 100 options per single-select, 10 pinned per issue type. Shown when pinned to an issue type. Set via REST `/repos/{o}/{r}/issues/{n}/issue-field-values` (GET/POST/PUT/DELETE), GraphQL and webhooks. GA 2026-07; available for personal accounts since 2026-11-11. [docs](https://docs.github.com/en/issues/tracking-your-work-with-issues/using-issues/managing-issue-fields), [REST](https://docs.github.com/en/rest/issues/issue-field-values), [changelog](https://github.blog/changelog/2026-11-11-issue-types-and-fields-are-available-for-personal-accounts/) | **Role (clean):** single-select `Role` field, one value enforced. Caveat: `gh issue` 2.102 has no field flag, so an agent needs `gh api`. |
| Teams | Org teams exist, but assignees are users (plus Copilot). The assignment docs describe only individual users. [docs](https://docs.github.com/en/issues/tracking-your-work-with-issues/using-issues/assigning-issues-and-pull-requests-to-other-github-users) | Not usable as Role on an issue. Also unavailable on user-owned repos such as this one. |
| Projects fields | Projects (v2) have custom fields: text, number, date, single-select, iteration. [docs](https://docs.github.com/en/issues/planning-and-tracking-with-projects/understanding-fields) | Possible, but only inside a project. Issue fields supersede this for per-issue metadata. |
| Assignees | **Up to 10 per issue.** Assignable: yourself, commenters, people with write access, org members with read access, and Copilot. [docs](https://docs.github.com/en/issues/tracking-your-work-with-issues/using-issues/assigning-issues-and-pull-requests-to-other-github-users) | **Worker (clean).** Multiple people can share one ticket. |
| Sub-issues / parent | Native. Up to 100 sub-issues per parent, 8 levels deep, cross-repo. `gh issue create --parent`, `gh issue edit --parent/--remove-parent/--add-sub-issue/--remove-sub-issue`. REST `/issues/{n}/sub_issues`, `/parent`. [docs](https://docs.github.com/en/issues/tracking-your-work-with-issues/using-issues/adding-sub-issues), [REST](https://docs.github.com/en/rest/issues/sub-issues) | Clean. Already used by this repo's map (#1 → #4). |
| Blocking | Native "blocked by" / "blocking". `gh issue create --blocked-by/--blocking`, `gh issue edit --add-blocked-by/--add-blocking/--remove-*`, `gh issue view --json blockedBy,blocking`. REST `/issues/{n}/dependencies/blocked_by` and `/blocking`. [docs](https://docs.github.com/en/issues/tracking-your-work-with-issues/using-issues/creating-issue-dependencies), [REST](https://docs.github.com/en/rest/issues/issue-dependencies) | Clean. |
| Agent access | `gh` CLI (verified: v2.102.0 `gh issue edit --help` has every flag above except issue fields), `gh api` for REST/GraphQL. | Best-in-class for agents. |

## Linear

| Mechanism | Native facts | Fit for Role / worker |
|---|---|---|
| Labels | Workspace labels (available to all teams) or team labels (`IssueLabel.team` is null for a workspace label). Labels can be grouped: a group label (`isGroup: true`) "cannot be applied directly"; its children can. Issue label groups were introduced as "groups of single-select labels". Sub-teams inherit their parent team's labels. [schema](https://raw.githubusercontent.com/linear/linear/master/packages/sdk/src/schema.graphql), [2022 release](https://linear.app/releases/2022.md), [sub-teams](https://linear.app/docs/sub-teams.md) | **Role (clean):** workspace label group `Role` with children `Product owner`, `Developer`, `QA`. Single-select enforces one Role per issue. |
| Custom fields | **None for issues.** The GraphQL schema has no issue custom-field type. Properties are fixed: status, priority, estimate, labels, cycle, project, etc. | Not available; use label groups. |
| Teams | An issue belongs to exactly one team ("can only be tied to one team"). Sub-teams nest up to 5 levels. [teams](https://linear.app/docs/teams.md), [sub-teams](https://linear.app/docs/sub-teams.md) | A team per Role is possible but heavy-handed. Teams also carry workflow, cycles and members, and an issue can't span teams. Not recommended. |
| Assignee | **Single assignee** ("assigned to a single person at a time"). Separately, an issue can be **delegated** to an agent (`Issue.delegate`) while the human assignee keeps ownership. [docs](https://linear.app/docs/assigning-issues.md) | **Worker (clean, one person).** The assignee + delegate split fits "human owns, agent does". |
| Sub-issues / parent | Native `Issue.parent` / `Issue.children`; children can have their own children (the schema says to "read deeper levels of the hierarchy"). Sub-issues inherit team, priority and project, but not labels. [docs](https://linear.app/docs/parent-and-sub-issues.md) | Clean. Because labels aren't inherited, the Role must be set on each child. |
| Blocking | Native issue relations: `IssueRelationType` = `blocks`, `duplicate`, `related`, `similar`. Read both `relations` and `inverseRelations` to see links in both directions. Projects also have their own end→start dependencies. [schema](https://raw.githubusercontent.com/linear/linear/master/packages/sdk/src/schema.graphql), [project deps](https://linear.app/docs/project-dependencies) | Clean. |
| Agent access | GraphQL API at `https://api.linear.app/graphql` (API key or OAuth); TypeScript SDK; webhooks; hosted **MCP server** `https://mcp.linear.app/mcp` (plus `/readonly`). **No official general-purpose CLI** (the docs list only a "CLI Importer"). [graphql](https://linear.app/developers/graphql.md), [mcp](https://linear.app/docs/mcp.md), [index](https://linear.app/llms.txt) | Good via MCP or GraphQL. A CLI-centric skill would need a thin wrapper script. |

## Jira (Cloud)

| Mechanism | Native facts | Fit for Role / worker |
|---|---|---|
| Labels | Free-text field: "select from an existing label or create new ones". [field types](https://support.atlassian.com/jira-cloud-administration/docs/custom-fields-types-in-company-managed-projects/) | **Role (fallback):** `role-qa` etc. No validation, and typos create new labels. |
| Custom fields | Admin-defined. Includes select lists (single, multi, cascading), user picker (single/multi), group picker (single/multi). Scoped by contexts. In team-managed spaces, fields can't be shared across spaces. [field types](https://support.atlassian.com/jira-cloud-administration/docs/custom-fields-types-in-company-managed-projects/), [team-managed fields](https://support.atlassian.com/jira-software-cloud/docs/customize-an-issues-fields-in-team-managed-projects/) | **Role (clean):** single-select `Role` field. Or, to record people per Role on the ticket, a user-picker field per Role (e.g. "QA owner"). |
| Components | Per space (project). Each can have a **component lead** and a **default assignee** (space default, space owner, component lead, or unassigned). With several components, Jira assigns the default assignee of the component that comes first alphabetically. [components](https://support.atlassian.com/jira-software-cloud/docs/configure-jira-components/) | **Role (closest to native "Role → person"):** component = Role, component lead = current role holder, and auto-assignment comes for free. Caveats: per-space only, and the alphabetical tie-break is awkward when a ticket has several Roles. |
| Teams | **Team** custom field links a work item to an Atlassian team; it's used with JQL (`"Team" IN (...)`) and in automation (workflows need the team UUID). Spaces can have up to 15 linked teams. [teams in Jira](https://support.atlassian.com/platform-experiences/docs/using-atlassian-teams-in-jira-projects/) | Fits "squad", not Role. An Atlassian team is a set of people. |
| Assignee | **Single assignee** (`PUT /rest/api/3/issue/{key}/assignee`). For more people, use multi-user-picker custom fields. [REST spec](https://developer.atlassian.com/cloud/jira/platform/swagger-v3.v3.json) | **Worker (clean, one person).** |
| Sub-tasks / parent | Native hierarchy: Epic (level 1) → standard work types such as Story/Task (0) → Subtask (−1). Set with the `parent` field. Premium/Enterprise can add levels above Epic. Changing the hierarchy breaks existing parent/child links. [hierarchy](https://support.atlassian.com/jira-cloud-administration/docs/configure-the-issue-type-hierarchy/) | Mostly clean, but **depth is fixed per type**: a Subtask can't have children, and a Story's parent must be an Epic-level type. A map → research → sub-research tree must fit those levels. |
| Blocking | **Issue links** with admin-configurable link types (blocks, relates to, duplicates, clones…). Links work across spaces. REST `POST /rest/api/3/issueLink`, `GET/POST /rest/api/3/issueLinkType`. Link direction is inward/outward. [link docs](https://support.atlassian.com/jira-software-cloud/docs/link-issues/) | Clean if the "Blocks" type exists (default sites have it). Agents must get the inward/outward direction right, so verify per site with `issueLinkType`. |
| Agent access | REST API v3 (full). **Atlassian CLI** `acli jira workitem` has create/edit/assign/link/search/transition/view…; `create` takes `--assignee`, `--label`, `--parent`, `--type`, `--from-json` (custom fields via JSON). [acli create](https://developer.atlassian.com/cloud/acli/reference/commands/jira-workitem-create/), [acli workitem](https://developer.atlassian.com/cloud/acli/reference/commands/jira-workitem/). Note: Atlassian now recommends the **Teamwork Graph CLI** (`twg`), with acli to be deprecated (no date yet); `twg jira workitem create/update/link…` plus field-metadata discovery. [acli intro](https://developer.atlassian.com/cloud/acli/guides/introduction/), [twg catalog](https://developer.atlassian.com/platform/teamwork-graph/twg-cli/commands/commands-catalog/) | Good, but the CLI landscape is shifting. Pin to REST or `twg`. |

## Comparison

| Capability | GitHub Issues | Linear | Jira Cloud |
|---|---|---|---|
| Role as label | `role:*` labels (no exclusivity) | Label group `Role` (**single-select, enforced**) | Free-text labels (no validation) |
| Role as typed field | Issue field, single-select (`gh api` only) | — (no custom fields) | Custom select field (cleanest) |
| Role via component/team | — (no team assignees) | Team per Role (not recommended) | **Components + lead/default assignee** (native Role → person) |
| Assignees | Up to 10 users (+ Copilot) | 1 user + 1 delegated agent | 1 user (+ user-picker fields) |
| Parent / sub-issues | Native, 8 levels, 100 children | Native, nested | Native, fixed levels (Epic/Story/Subtask; more on Premium) |
| Blocking | Native blocked-by/blocking | Native `blocks` relation | Issue link type "Blocks" (configurable) |
| Agent CLI | `gh` (first-class) | none official; MCP + GraphQL | `acli` (being deprecated) / `twg`; REST v3 |

## What maps cleanly and what needs a fallback convention

**Clean in all three:**
- *Who is working it* → assignee. One person in Linear and Jira, so the spec should assume **one assignee per ticket** as the lowest common denominator. GitHub's multiple assignees are a bonus, not something to rely on.
- *Parent/child* → native in all three. In Jira, the map hierarchy has to fit the configured level scheme.
- *Blocking* → native in all three. In Jira, check that the "Blocks" link type exists and get its direction right.

**Needs a convention:**
1. **Role on a ticket.** No tracker has a "Role" attribute. Recommended order of preference, per tracker:
   - GitHub: issue field `Role` (single-select) if writing through `gh api` is acceptable, otherwise a `role:<name>` label.
   - Linear: workspace label group `Role`.
   - Jira: single-select custom field `Role`, or Components when the team wants auto-assignment.

   Portable lowest common denominator: **a label named `role:<name>`** (Jira: `role-<name>`, since Jira labels can't contain spaces), with "exactly one Role label per ticket" enforced by the skill, not the tracker.
2. **Role → current person (the roster).** Only Jira (component lead / default assignee) stores this natively. Elsewhere it needs a team-owned roster, e.g. a file in the repo or a section on the map, that the skill reads to suggest or set the assignee when a Role's ticket is picked up.
3. **Role inheritance.** Linear doesn't copy labels to sub-issues, and GitHub/Jira don't either. The skill must set the Role on each child explicitly.
4. **Agent participation.** Linear's assignee + delegate split and GitHub's `@copilot` assignee are native. Jira has no equivalent, so a "the agent is working this" marker there needs a convention (label or comment).
5. **Tooling parity.** GitHub has a complete CLI. Linear has no official CLI (use MCP/GraphQL). Jira's CLI is mid-transition (acli → twg). The skill should talk to a small tracker adapter, not to CLI flags directly.

## Sources not fully verified / open points

- GitHub issue-field types: the user-level docs list text/number/date/single-select, while the personal-account changelog adds multi-select.
- Linear: the docs don't state a nesting-depth limit for sub-issues. The "single-select" label-group behaviour is sourced from the 2022 release notes; the current label docs page was not reachable (404) at research time.
- Jira: the exact inward/outward semantics of the default "Blocks" link type are not restated here. Query `GET /rest/api/3/issueLinkType` per site.
