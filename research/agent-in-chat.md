# Agent-in-chat integrations: Slack, Teams, Discord

Research for issue #5 (child of map #1). Question: what integrations exist today for working with a coding agent from chat, and for each one: multi-turn conversation, issue-tracker read/write, identity mapping, setup cost, limits. Goal: decide whether chat-surface participation belongs on the team-wayfinder map.

Researched 2026-12-03 against first-party docs only. Several products are in beta or preview, so details may change.

## TL;DR

- **Slack is the mature surface.** Two first-party agents run multi-turn, thread-scoped coding sessions there: **Claude Tag** (Anthropic, public beta, Team/Enterprise) and **ChatGPT/Codex in Slack** (OpenAI, workspace-admin-deployed).
- **Teams** has **GitHub Copilot cloud agent** (public preview, paid Copilot plan) as its only first-party coding agent today. Claude Tag for Teams is waitlist-only. ChatGPT is in Teams, but the docs only describe Codex Cloud delegation for Slack.
- **Discord** has no hosted first-party coding agent. The only first-party path is **Claude Code channels** (research preview): a Discord bot bridged into *one person's locally running* Claude Code session. It is a personal remote control, not a team agent.
- **Identity splits two ways everywhere.** In shared channels, agents act under a **service/app identity** (Claude GitHub App, Teams Copilot integration identity, ChatGPT service account). In DMs they act as the **linked individual**. No product maps a chat user to a tracker user as a first-class concept. Claude Tag's Linear/Jira access is a single dedicated seat for the agent. The requester shows up only in Slack, not in the tracker's audit log.
- **Tracker access:** Claude Tag has first-party Linear, Jira/Atlassian, Asana and GitLab connectors and acts on GitHub through its own app. Copilot-in-Teams can create GitHub issues. Codex has a separate **Codex for Linear** surface (assign or @mention on an issue). The Slack/Teams Codex docs say nothing about trackers.
- **Build-your-own** is viable on any platform: the Claude Agent SDK (API key billing), the Microsoft Teams SDK, the Slack agent surfaces / Slack MCP server, or a Discord bot. You then own identity mapping, session state and hosting.

## 1. Claude Tag (Claude in Slack), Anthropic

The earlier "Claude Code in Slack" is retired and replaced by Claude Tag ([Claude Code in Slack](https://code.claude.com/docs/en/slack)).

- **What it is:** "Claude Tag puts Claude in your Slack channels with admin-governed access." Anyone in a channel tags `@Claude`, and the work runs in an ephemeral cloud sandbox ("the same engine that powers Claude Code on the web") ([overview](https://claude.com/docs/claude-tag/overview), [how it works](https://claude.com/docs/claude-tag/concepts/how-it-works.md)).
- **Multi-turn:** Yes, and it is shared. A thread binds to one session. "Anyone in the channel can steer a running session by replying in its thread, not just the person who started it," without re-mentioning. The thread transcript is durable. The sandbox is released when idle and rebuilt on the next reply, so files that only exist in the sandbox are lost ([how it works](https://claude.com/docs/claude-tag/concepts/how-it-works.md#what-survives-between-replies)). This suits grilling-style Q&A where Claude asks and a Role holder answers later in the thread. Mid-thread mentions only get "a window of the thread's messages, not the whole thread."
- **Issue tracker:** Admin-added connectors, under "Issue tracking: Linear, Asana, Jira — Read and write — File tickets and post status updates" ([add connections](https://claude.com/docs/claude-tag/admins/add-connections.md)). GitHub goes through the Claude GitHub App: branches, PRs, review, CI. The GitHub doc focuses on PRs and Actions and doesn't list issue permissions explicitly ([configure GitHub](https://claude.com/docs/claude-tag/admins/configure-github.md)). Custom HTTP APIs and remote MCP connectors can be added. Repos cloned into a session load `CLAUDE.md` and `.claude/skills/`, so a repo-local `team-wayfinder` skill would load. A repo's `.mcp.json` is never loaded, and hooks don't run.
- **Identity:** In channels, "Claude acts with its own service accounts, rather than as a specific user". PRs are authored by the Claude GitHub App. For Linear, the docs say to "create a personal API key from a dedicated Linear seat for Claude" ([Linear connection](https://claude.com/docs/claude-tag/admins/connections/linear.md)). Members can opt in to their *personal* claude.ai connectors for their own requests, and that work "runs with your permissions and is recorded under your name." In one-to-one DMs, it runs on the user's own claude.ai account and connectors. PRs are still authored by the app ([agent identity](https://claude.com/docs/claude-tag/concepts/agent-identity.md)). Cross-channel posts carry "Sent by Claude in #x on behalf of @jordan", so the requester is recorded only on the Slack side.
- **Setup cost:** Team or Enterprise plan. An Owner pairs the workspace (`@Claude connect` plus a code), sets a spend limit, adds channels, links the GitHub org (requires a GitHub org owner), and adds a connector per service using a dedicated account. Slack users don't need a Claude seat. Channel work bills by usage to an org balance ([overview](https://claude.com/docs/claude-tag/overview)).
- **Limits:** Public beta. Not available on individual plans or third-party deployments. Access is per channel, not per person ("What Claude can do never changes based on who asked"). It can't post into Slack Connect or cross-workspace shared channels. Config changes only reach new threads. Proxy egress is HTTP(S) only.

## 2. ChatGPT / Codex in Slack, OpenAI

- **What it is:** `@ChatGPT` in Slack. With Cloud delegation enabled, it "can send repository work to a separate Codex Cloud task and return the result to the thread" ([Codex Slack](https://learn.chatgpt.com/docs/third-party/slack)).
- **Multi-turn:** Yes, but tied to the requesting account. "Related requests in the same Slack thread can continue the coding task and environment" when the same account runs them. "A request from a different account may start a separate task." So a thread can't be co-steered by several Role holders the way Claude Tag allows.
- **Issue tracker:** The Slack docs don't describe any tracker integration. Linear is a separate surface (see §3).
- **Identity:** The user links their own account. "Repository work runs in a separate task using your account." For Codex Cloud: "The service account finds environments; the coding task runs as the requesting user" ([admin setup](https://learn.chatgpt.com/codex/enterprise/chatgpt-slack-and-teams)). This is real per-person identity, unlike Claude Tag channels.
- **Setup cost:** A ChatGPT workspace owner/admin deploys the Slack surface. It needs a published Cloud environment shared with the workspace. Users connect their accounts. Specific plans aren't named on the page.
- **Limits:** Slack Connect channels aren't supported. A channel reply "doesn't give every channel member access to the underlying task." "At launch, @ChatGPT does not include memory."

## 3. Codex for Linear, OpenAI (tracker-native, not chat)

Included because it is the "work the ticket where it lives" alternative to chat. You assign an issue to Codex or "mention `@Codex` in comment threads". "Follow up in the thread to continue the same chat." Identity comes from linking the Linear account via `@Codex`, and for triage automation "Codex runs chats using the account of the issue creator." It posts progress in the issue's Activity and a PR link at the end. The docs don't say it edits issue fields ([Codex Linear](https://learn.chatgpt.com/codex/third-party/linear)). Requires a GitHub-connected Codex environment and the Codex for Linear connector, which needs an admin on Enterprise.

## 4. Microsoft Teams

### 4a. GitHub Copilot cloud agent in Teams (GitHub/Microsoft)

- **What it is:** `@GitHub` in a channel, group chat or DM starts a Copilot cloud agent session in a cloud sandbox. The result is usually a PR ([GitHub docs](https://docs.github.com/en/copilot/how-tos/copilot-integrations/integrate-cloud-agent-with-teams), [changelog 2026-08-21](https://github.blog/changelog/2026-08-21-shared-agentic-work-with-github-copilot-in-microsoft-teams)).
- **Multi-turn:** Yes, and shared. Mention it again in the thread to refine, and "Copilot uses all messages since the previous mention." "Anyone in the conversation can add context or correct assumptions." Only users with write access to the repos can steer.
- **Issue tracker:** GitHub only. It can create one or more issues, including parent/child, from natural language, and reads the linked issue or PR plus the thread. General issue search isn't described.
- **Identity:** Each Teams user links their GitHub account. In DMs it uses "the permissions of your linked GitHub personal account". In channels and group chats it acts "under its app identity". Repo admins can require an extra approval for PRs by the "Microsoft Teams Copilot integration identity."
- **Setup cost:** Paid Copilot plan, with cloud agent and cloud sandboxes enabled by an org admin. Install the GitHub app in the team. Each user links their account. Sessions consume AI credits.
- **Limits:** Public preview. Up to 11 repos per session under the same owner, all requiring write access. Guests can't steer. The whole thread is captured and stored in the generated artifacts.

### 4b. Claude and Teams (Anthropic)

- **Claude Tag for Teams:** Not available. The waitlist page says Claude Tag "launched in Slack, and is now coming to Microsoft Teams", with no date ([waitlist](https://claude.com/es/form/claude-tag-teams-waitlist)).
- **Microsoft 365 connector:** This is not an in-Teams bot. It lets Claude (claude.ai, Cowork) "read channel and chat discussions" and "send chat and channel messages" with delegated, per-user permissions. Write actions need Entra admin consent and admin enablement ([M365 connector](https://claude.com/docs/connectors/microsoft/365.md)). Useful for posting to Teams *from* Claude, not for Teams users talking *to* an agent.

### 4c. ChatGPT in Teams (OpenAI)

`@ChatGPT` can be deployed to a Teams tenant by the same admin flow as Slack. The admin page's Codex Cloud section covers **only Slack**, and it notes "Features can differ between Slack and Teams" ([admin setup](https://learn.chatgpt.com/codex/enterprise/chatgpt-slack-and-teams)). Don't count on Codex coding tasks from Teams.

### 4d. Build your own on Teams

The Microsoft Teams SDK (TS/C#/Python) supports bots with @mentions, threaded replies, Adaptive Cards, enterprise SSO, and Graph calls "on their behalf" ([Teams SDK overview](https://learn.microsoft.com/en-us/microsoftteams/platform/teams-sdk-overview)). SSO gives a solid chat-user → Entra identity, which you would map to tracker users yourself. Cost: bot registration, hosting, tenant app approval, and your own agent backend (for example the Claude Agent SDK, §6).

## 5. Discord

- **No hosted first-party coding agent** from Anthropic, OpenAI or GitHub was found for Discord.
- **Claude Code channels (Anthropic, research preview):** A channel is "an MCP server that pushes events into your running Claude Code session". Telegram, Discord and iMessage plugins ship in the preview ([channels](https://code.claude.com/docs/en/channels)). It is two-way, so a Discord DM becomes a turn in a local session and Claude replies via a `reply` tool. Multi-turn works because it is one live session. The tracker is whatever that local Claude Code has (gh CLI, MCP servers). Identity is a **sender allowlist** bootstrapped by pairing codes, and the work runs with the *session owner's* local credentials. The docs warn that "anyone who can reply through the channel can approve or deny tool use in your session" (permission relay). Setup: create a Discord bot, enable Message Content Intent, install the plugin, then `claude --channels plugin:discord@claude-plugins-official`. Team/Enterprise orgs must enable `channelsEnabled`. Limits: "Events only arrive while the session is open." Events queue into one session and are processed in order. Custom channels (for example a Slack or Teams bridge) can be built per the [channels reference](https://code.claude.com/docs/en/channels-reference.md), but need `--dangerously-load-development-channels` or an org `allowedChannelPlugins` entry.
- **Discord platform constraint for any custom bot:** Without the privileged Message Content intent, bots get empty content except in DMs, mentions, and their own messages. Apps in 100+ servers must be verified and approved for the intent ([Discord gateway docs](https://docs.discord.com/developers/events/gateway)). An internal team bot that is mention-driven isn't affected.

## 6. Build-your-own backbone: Claude Agent SDK / MCP

- The **Claude Agent SDK** (Python/TS) gives Claude Code's tools, sessions (resume and fork for multi-turn), MCP, hooks and skills as a library ([Agent SDK](https://code.claude.com/docs/en/agent-sdk/overview)). Any chat bot (Slack, Teams, Discord) can front it: map thread id → session id, and map chat user → tracker user in your own config. Constraint: "Anthropic does not allow third party developers to offer claude.ai login or rate limits for their products". Use API-key billing.
- The **Slack platform** offers agent surfaces (split view, app threads, streaming) and a **Slack MCP server** that "lets AI apps search channels, send messages, manage canvases" from any MCP client ([Slack AI docs](https://docs.slack.dev/ai/)). The reverse direction also works: an agent running in Claude Code posts questions to Slack and reads answers back.

## Comparison

| Option | Surface | Multi-turn | Tracker read/write | Identity (chat ↔ tracker) | Setup cost | Status / key limits |
|---|---|---|---|---|---|---|
| Claude Tag | Slack channels, threads, DMs | Yes; thread = session, anyone in thread can steer | Linear, Jira, Asana, GitLab connectors (R/W); GitHub via Claude App (PRs; issues not explicit); custom HTTP/MCP | Channels: agent's own service accounts (one dedicated tracker seat); DM or opt-in personal connectors: the user | Team/Enterprise; Owner pairs workspace, GitHub org owner links app, admin adds per-service creds; usage billing | Public beta; per-channel not per-person access; Teams waitlist only |
| ChatGPT/Codex in Slack | Slack | Yes, but per requesting account | Not documented from Slack | Per-user linked ChatGPT account; task runs as requester | Workspace admin deploy + shared Cloud env + user linking | No Slack Connect; no memory at launch |
| Codex for Linear | Linear issue comments | Yes (comment thread) | Linear (comments/activity); GitHub PRs | Linked Linear account; triage runs as issue creator | Codex env + Linear connector (admin on Enterprise) | Not chat; field edits not documented |
| Copilot cloud agent in Teams | Teams channel, group chat, DM | Yes; shared, write-access users steer | GitHub issues (create, incl. sub-issues) and PRs | Per-user linked GitHub; channels act as app identity | Paid Copilot + admin policy + app install + per-user link; AI credits | Public preview; 11 repos/session, same owner |
| ChatGPT in Teams | Teams | Not documented | Not documented | Shared company account + optional personal auth | Tenant + workspace admins | Codex Cloud documented for Slack only |
| Claude M365 connector | claude.ai → Teams | n/a (Claude side) | n/a | Delegated per-user Entra | Entra admin consent | Not a Teams bot |
| Claude Code channels | Discord, Telegram, iMessage (+custom) | Yes; one live local session | Whatever the local session has (gh, MCP) | Sender allowlist via pairing; acts as session owner | Bot + plugin + `--channels`; org must enable | Research preview; session must be running; single-owner trust |
| DIY bot + Agent SDK | Any | Yes (session resume) | Any via MCP/CLI | You build it (e.g. Teams SSO/Entra, Slack/Discord ids → tracker) | High: hosting, bot registration, state | API-key billing only |

## Implications for team-wayfinder

- Per-person Role attribution in the tracker does **not** come for free from shared-channel agents. They act as one service identity. If the spec needs "Role holder X answered this grilling question", the skill must record the chat author itself, for example by writing the answering person's handle into the ticket comment. A Role ↔ person mapping should then include chat handles.
- The lowest-friction path to "answer grilling questions from chat" today is **Claude Tag on Slack** with the tracker connector plus the repo's skills auto-loading. On **Teams**, only Copilot (GitHub-only) works until Claude Tag for Teams ships. **Discord** means DIY or a personal Claude Code channel.
- Because every option is beta or preview and plan-gated, chat participation is a delivery/integration concern rather than part of the core role-based ticket model. That argues for keeping it off this map, or keeping only a thin requirement, and giving it its own wayfinder. The one requirement for this map is to keep ticket state and Q&A in the tracker, so any surface (CLI, Slack, Teams, Linear comments) can work a ticket.
