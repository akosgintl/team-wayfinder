# Pulling another Role into a ticket: tracker mechanisms

Research for [#12](https://github.com/akosgintl/team-wayfinder/issues/12) (child of map #1, feeds grilling ticket #13). Researched 2026-12-03 against official docs, API schemas and CLI help. Builds on [#4's findings](https://github.com/akosgintl/team-wayfinder/blob/research/tracker-role-mechanisms/research/tracker-role-mechanisms.md); facts already established there (labels, issue fields, assignee counts, parent/blocking support, CLI landscape) are not repeated.

**Question.** In GitHub Issues, Linear and Jira, which native mechanisms let a ticket's **Assignee** ask people in other **Roles** for input, and how are those people notified? For each mechanism: does it notify, can it target a group instead of a person, does it show up in the target's own queue, and can an agent drive it via CLI/API?

**Assumption (from #4).** A Role is a label or field on the ticket, plus a roster mapping Role → people. So "target a Role" in practice means one of: (a) the tracker has a group object that can mirror a Role, or (b) the skill expands the roster into individual people.

## TL;DR

- **Every tracker notifies individuals reliably** via @-mention, assignment and (except GitHub) subscribing someone else as a watcher/subscriber. Roster expansion to individuals therefore works everywhere and is the portable baseline.
- **Group targeting is uneven:**
  - GitHub: `@org/team` mentions notify every team member, but **only in organisation-owned repos**. This repo is user-owned, so it has no teams.
  - Linear: no group/team mentions for Linear users (only GitHub teams via the GitHub integration). But a user can **subscribe to a label**, so whoever fills a Role can subscribe once to that Role's label and get notified about tickets carrying it. Triage responsibility notifies a team's chosen responders (Business/Enterprise only).
  - Jira: **Atlassian Team @-mentions** tag all members (admin groups can't be mentioned). The REST **notify** endpoint emails arbitrary users **and groups**. Notification schemes can target a **Project role**, a group, or a user/group picker field. **Project roles are a native Role → people mapping**, which #4 didn't cover.
- **"Visible in the target's own queue" only really happens with assignment.** Mentions and subscriptions land in the notification inbox, not the work queue. A **sub-issue assigned to a person in the other Role** is the only mechanism that's visible, trackable and closable in all three trackers. But because a ticket has one Assignee, someone must pick the person; the child can't be "assigned to a Role".
- **Review/approval requests are not available on issues.** GitHub review requests (which can target teams) exist only on PRs. Jira approvals and request participants exist only in Jira Service Management. Linear has none on issues.
- **Agent drivability:** GitHub `gh` covers mentions (comment), assignment and sub-issues; subscribing *others* is impossible (`updateSubscription` only affects the caller). Linear GraphQL/MCP can subscribe others (`issueSubscribe(userId|userEmail)`, `subscriberIds`). Jira REST covers watchers (`POST .../watchers`, needs *Manage watcher list* for others), comments and `notify`. `twg` has `watcher add`; `acli` only `watcher-remove`.

## GitHub Issues

| Mechanism | Notifies? | Group target? | In target's queue? | Agent (CLI/API) |
|---|---|---|---|---|
| **@-mention** (body or comment) | Yes. Being @mentioned, or being in an @mentioned team, auto-subscribes you to the thread. Editing a comment to add a mention also notifies. Only people with read access are notified, and for org repos only org members. [notifications](https://docs.github.com/en/subscriptions-and-notifications/concepts/about-notifications), [mentions](https://docs.github.com/en/get-started/writing-on-github/getting-started-with-writing-and-formatting-on-github/basic-writing-and-formatting-syntax) | `@org/team` notifies team members (a parent-team mention also reaches child teams). **Org repos only**, so not available on user-owned repos like this one ([#4](https://github.com/akosgintl/team-wayfinder/blob/research/tracker-role-mechanisms/research/tracker-role-mechanisms.md)). | Inbox reason `mention` / `team_mention`. Searchable: `mentions:USER`, `team:ORG/TEAM`, `involves:USER`. [search](https://docs.github.com/en/search-github/searching-on-github/searching-issues-and-pull-requests) | `gh issue comment N --body "@alice ..."`. |
| **Assignment** (incl. sub-issue assignee) | Yes. Being assigned auto-subscribes you, and on issues "assignment takes priority over a direct mention or a team mention" as the inbox reason. [notifications](https://docs.github.com/en/subscriptions-and-notifications/concepts/about-notifications) | No. Users (plus Copilot) only. | **Yes**: `assignee:@me` is a true work queue. | `gh issue edit --add-assignee`. |
| **Sub-issue** | Via its assignee (above). Creating a sub-issue alone notifies nobody new. | Only via labels or a field on the child (no notification). | Yes, if assigned. Progress also rolls up on the parent. | `gh issue create --parent N --assignee X --label role:qa`. |
| **Subscribe / watch** | Subscribers get thread notifications. | — | Inbox only. | **Self only.** GraphQL `updateSubscription` takes just `subscribableId` + `state`; there's no user argument (verified by schema introspection). `gh` has no subscribe command. |
| **Linked / referenced issue** (`#N`, blocked-by) | Not documented as a notification trigger. It shows as a timeline cross-reference. | — | No. | `gh issue edit --add-blocked-by`. |
| **Review request** | Yes, with inbox reason `review requested`. | Yes, teams (`team-review-requested:`). | Yes (`review-requested:@me`). | **PRs only.** Not usable for issue tickets. |

## Linear

| Mechanism | Notifies? | Group target? | In target's queue? | Agent (CLI/API) |
|---|---|---|---|---|
| **@-mention** | Yes. Being mentioned in a description or comment notifies you and subscribes you; a comment mention subscribes you to that thread only. [inbox](https://linear.app/docs/inbox.md), [notifications](https://linear.app/docs/notifications.md) | No Linear team/group mentions are documented. The schema's only team-mention construct is **GitHub teams** via the GitHub integration ("can be requested as PR reviewers and mentioned in comments"). [schema](https://raw.githubusercontent.com/linear/linear/master/packages/sdk/src/schema.graphql) | Inbox only. | `commentCreate` with a mention, via GraphQL or MCP. |
| **Assignment** | Yes. You're notified when assigned, and auto-subscribed. [inbox](https://linear.app/docs/inbox.md) | No (one user, plus an optional agent delegate per #4). | **Yes** ("My issues"). | `issueUpdate(assigneeId)`. |
| **Sub-issue** | Via its assignee. A sub-issue created by someone outside the owning team defaults to that team's **Triage** (below). | Indirectly, via the target team's triage. | Yes, if assigned. | `issueCreate(parentId, assigneeId, labelIds)`. |
| **Subscribers** | Subscribers get Inbox notifications for "key events" (status changes, completion, urgent priority, blocking changes; comments via subscription). [notifications](https://linear.app/docs/notifications.md) | No, users only. | Inbox only. | **Can subscribe others.** `issueSubscribe(id, userId \| userEmail)` ("provide one of them to choose another workspace user"). `issueCreate/issueUpdate.subscriberIds` takes a full replacement list. [schema](https://raw.githubusercontent.com/linear/linear/master/packages/sdk/src/schema.graphql) |
| **Label notification subscription** | A `LabelNotificationSubscription` sends "notifications for events related to issues with this label", for chosen event types such as `issueCreated` or `issueStatusChanged`. [schema](https://raw.githubusercontent.com/linear/linear/master/packages/sdk/src/schema.graphql) | **Yes, effectively per Role**: each person filling a Role subscribes once to the `Role › X` label. | Inbox only. | `notificationSubscriptionCreate(labelId, notificationSubscriptionTypes)`, but it **subscribes the authenticated user only**. Each person sets it up themselves (or each person's agent does). |
| **Triage + triage responsibility** | Issues created by non-members land in the team's Triage. Triage responsibility notifies (or auto-assigns, rotating through) chosen members, or follows a PagerDuty/OpsGenie/Rootly/Incident.io schedule. [triage](https://linear.app/docs/triage.md) | Yes, per *team*, not per label. | Triage view; auto-assign puts it in the responder's queue. | Configured in the UI. Notification type `triageResponsibilityIssueAddedToTriage`. **Business/Enterprise only.** |
| **Related relation** | Only `blocks` changes are listed as notifying subscribers. | — | No. | `issueRelationCreate(type: related)`. |
| **Review/approval** | None on issues. Review requests exist only for linked PRs (`pullRequestReviewRequested`). | — | — | — |

## Jira Cloud

| Mechanism | Notifies? | Group target? | In target's queue? | Agent (CLI/API) |
|---|---|---|---|---|
| **@-mention** | Yes. | **Atlassian Teams can be @-mentioned**, which tags every member. **Admin-created groups can't be mentioned**; Atlassian's KB suggests creating a Team instead. [KB](https://support.atlassian.com/jira/kb/how-to-mention-a-group-of-users-using-feature-in-a-jira-issue/). Team mentions through the REST comment API are a known gap (open request [JRACLOUD-92581](https://jira.atlassian.com/browse/JRACLOUD-92581)). Automation has a documented workaround. [KB](https://support.atlassian.com/jira/kb/mention-a-team-in-jira-cloud-automation-using-the-add-comment-action/) | Notification only. | REST `POST /rest/api/3/issue/{key}/comment` with an ADF `mention` node (account ID); `acli ... comment-create`, `twg jira workitem comment create`. |
| **Watchers** | Watchers receive notifications per the notification scheme. | No, users only. | No (a "Watching" filter, not a queue). | REST `POST /rest/api/3/issue/{key}/watchers` with an account ID. Adding **other** users needs the *Manage watcher list* permission, and "Allow users to watch issues" must be ON. [REST spec](https://developer.atlassian.com/cloud/jira/platform/swagger-v3.v3.json). `twg jira workitem watcher add`; `acli` has only `watcher-remove`. [acli](https://developer.atlassian.com/cloud/acli/reference/commands/jira-workitem/), [twg](https://developer.atlassian.com/platform/teamwork-graph/twg-cli/commands/commands-catalog/) |
| **Notify endpoint** | `POST /rest/api/3/issue/{key}/notify` "creates an email notification for an issue". Recipients: `users`, `groups`, `groupIds`, plus booleans `assignee`, `reporter`, `watchers`, `voters`; optional `restrict` by permission. Needs only *Browse Projects*. [REST spec](https://developer.atlassian.com/cloud/jira/platform/swagger-v3.v3.json) | **Yes, groups.** | Email only (one-shot; doesn't subscribe anyone). | REST only. |
| **Notification scheme** | Admin-configured event → recipient rules. Recipient types: `CurrentAssignee`, `Reporter`, `ProjectLead`, `ComponentLead`, `User`, `Group`, **`ProjectRole`**, `AllWatchers`, **`UserCustomField`**, **`GroupCustomField`**, ... [REST spec](https://developer.atlassian.com/cloud/jira/platform/swagger-v3.v3.json) | **Yes.** E.g. a "Consulted Roles" group-picker field, or one user-picker field per Role, then notify that field's value on update. | Notification only. | Admin config via REST `/notificationscheme`. Agents then just set the field. |
| **Project roles** | Not a mechanism on its own; it's a recipient/permission target. | `GET /rest/api/3/project/{key}/role/{id}` returns a project role's actors (users and groups) per project. [REST spec](https://developer.atlassian.com/cloud/jira/platform/swagger-v3.v3.json) | — | **A native Role → people roster** (per project) that #4 didn't list. Caveat: its default roles (Administrators, Developers...) also drive permissions, so custom roles like "QA" would be shared with permission config. |
| **Sub-task / child work item** | Via its assignee (notification scheme "Issue Assigned"). | Component default assignee can auto-assign by Role (#4). | **Yes**, if assigned. | REST `POST /rest/api/3/issue` with `parent`; `acli/twg ... create`. Depth limits per #4. |
| **Issue link** ("relates to") | No notification of its own (the link appears on both issues). | — | No. | REST `/issueLink`; `twg jira workitem link workitem`. |
| **Request participants / approvals** | Participants are notified; approvers act on approvals. | Organisations/groups (JSM config). | Yes (JSM portal/queues). | **Jira Service Management only** (`/rest/servicedeskapi/request/{key}/participant`, `.../approval/{id}`, where approval is decided by the assigned approver). [JSM REST](https://developer.atlassian.com/cloud/jira/service-desk/swagger.v3.json). Not usable for software-project tickets. |

## Comparison

| Need | GitHub Issues | Linear | Jira Cloud |
|---|---|---|---|
| Notify a specific person | @-mention, assign | @-mention, assign, subscribe them | @-mention, assign, add watcher, `notify` |
| Notify a whole Role/group natively | `@org/team` (**org repos only**) | Label subscription (each person opts in) or triage responsibility (team, paid) | Team @-mention; `notify` to groups; scheme → ProjectRole / group field |
| Put the ask in their **work queue** | Assigned sub-issue | Assigned sub-issue (or triage) | Assigned sub-task / child |
| Subscribe someone else | **Impossible** | Yes (`issueSubscribe`, `subscriberIds`) | Yes (watchers, needs permission) |
| Review/approval on issues | — (PRs only) | — (PRs only) | — (JSM only) |
| Agent tooling | `gh` (comment, assignee, `--parent`) | GraphQL / MCP | REST v3; `twg` (`watcher add`, `comment create`) |

## Implications for team-wayfinder (inputs to #13, not decisions)

1. **Portable baseline:** expand the Role through the roster and **@-mention each current holder** in a comment on the ticket. It notifies everywhere, needs no admin setup, works from every agent toolchain, and is searchable (GitHub `mentions:`). Its weakness: the ask lives only in inboxes, so nothing tracks whether it was answered.
2. **Trackable ask:** a **sub-issue owned by the consulted Role** (Role label set explicitly, since labels don't inherit per #4) is the only cross-tracker way to get the ask into a queue and have completion visible on the parent. It fits the existing model: the child has its own one Role and, once claimed, its own one Assignee. Notification happens only when someone is assigned or mentioned, so pair it with step 1 (mention the Role's holders on the child) rather than pre-assigning.
3. **Use native group fan-out opportunistically, behind the adapter:** GitHub org teams, Linear per-person label subscriptions, Jira Teams / project roles / `notify`-to-group. None is portable, and GitHub's isn't even available on this repo.
4. **Don't rely on watcher/subscriber lists** as the record of "who was consulted": GitHub can't set them for others, and all three trackers auto-add people on mention or assignment, so the list is noisy. If #13 wants a Consulted/Informed record, it needs its own field or label (e.g. `consulted:qa`), or a line in the ticket body.
5. Review/approval/participant features are PR- or JSM-only, so they're out of scope for decision tickets.

## Sources not fully verified / open points

- GitHub: whether a plain `#N` cross-reference notifies the referenced issue's subscribers isn't stated on the pages consulted. Treated as "timeline only".
- Linear: whether a label subscription fires when the label is **added later** (vs. `issueCreated` with the label) isn't documented. The enum includes `issueAddedToView`, but its semantics for labels are unverified. Absence of team mentions is inferred from the docs and schema not mentioning them.
- Linear: the claim that a sub-issue created in another team goes to triage is inferred from "Issues created by members outside your team default to Triage status".
- Jira: whether Team @-mention members receive notifications (vs. being "tagged") isn't stated explicitly in the KB; the community GA announcement says the mention pings members.
