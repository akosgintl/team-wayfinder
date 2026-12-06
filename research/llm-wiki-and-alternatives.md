# The LLM wiki pattern and its alternatives for team and agent knowledge

Research for issue #39 (child of map #37). Question: what is the Karpathy-style LLM wiki, and what alternatives are widespread in practice for a knowledge base that both humans and agents read and write? For each option: who writes it, who reads it, how it stays fresh, how it fits a Home Repo, and how it fails. **No decision is made here.**

Researched 2026-12-06 against primary sources (Karpathy's gist, specs, vendor docs, the original ADR post, one peer-reviewed paper). Where only a secondary source or a comment thread was available, it is marked.

## TL;DR

- **The LLM wiki** (Karpathy, April 2026) is a *compiled* knowledge base. There are three layers: immutable **raw sources**, an LLM-owned **wiki** of interlinked Markdown pages, and a **schema** file (AGENTS.md / CLAUDE.md) that tells the agent how to maintain it. There are three operations: **ingest**, **query**, **lint**. `index.md` is the catalogue the agent reads first, and `log.md` is an append-only timeline. Humans curate sources and ask questions. The LLM writes nearly all the pages. It was designed as a **personal** knowledge base at "moderate scale". Team use is mentioned only as an idea.
- **Docs-as-code in the repo** (AGENTS.md, skills, GLOSSARY, ADRs, llms.txt) is the most widely adopted pattern for *agent* knowledge today. It is human-curated, reviewed in PRs, versioned with the code, and read natively by every major coding agent. It fits a Home Repo exactly, because the Home Repo pattern *is* this pattern spread across repos.
- **Markdown vaults (Obsidian)** are a viewing and editing layer over the same plain files. They are not a separate store, so they combine with either of the above.
- **SaaS wikis (Notion, Confluence) with MCP** let agents read and write where non-developers already work. They have their own permission models, no PR review, and freshness that depends on people.
- **Agent memory systems** (Claude Code auto memory, Copilot Memory, Claude API memory tool, Letta, Mem0, Graphiti) are *agent-written*, mostly per-user or per-repo, and only partly visible to the team. Copilot Memory is the only one with built-in staleness handling (citations checked against code, 90-day expiry).
- **Auto-generated code wikis** (DeepWiki) are a read-only, regenerate-on-demand view of the code. They don't hold decisions or domain knowledge.
- **Evidence matters:** an ICLR 2026 paper found that repo context files generally *don't* raise agent task success and add over 20% inference cost. LLM-generated files hurt, and minimal human-written files helped slightly. Context is "a finite resource" (Anthropic). Every option here can fail by loading too much.

## 1. The Karpathy LLM wiki

Source: [karpathy/llm-wiki.md gist](https://gist.github.com/karpathy/442a6bf555914893e9891c11519de94f), created April 2026. The gist calls itself "intentionally abstract": structure and tooling depend on the domain. The many "LLM wiki" template repos are community interpretations, not Karpathy's.

**Core idea vs RAG.** In RAG the model "rediscovers" knowledge from chunks on every query, and nothing accumulates. In the wiki, the LLM "incrementally builds and maintains a persistent wiki", so knowledge is "compiled once and then kept current". The result is "a persistent, compounding artifact" with cross-references, flagged contradictions and synthesis already in place.

**Structure (three layers).**
1. **Raw sources**: curated articles, papers, images, data. Immutable. The LLM reads them and never edits them.
2. **Wiki**: LLM-generated Markdown pages (summaries, entity and concept pages, comparisons, an overview). "The LLM owns it entirely."
3. **Schema**: "the key configuration file" (e.g. CLAUDE.md / AGENTS.md) describing structure, conventions and workflows. The user and the LLM co-evolve it.

**Index and log.**
- `index.md` is a content-oriented catalogue: a link, a one-line summary and optional metadata for each page. It is updated on every ingest, and the LLM reads it first when answering. This avoids embedding infrastructure "at moderate scale (~100 sources, ~hundreds of pages)".
- `log.md` is a chronological, append-only record of ingests, queries and lint passes, with greppable prefixes (`grep "^## \[" log.md | tail -5`).

**Operations (how the agent maintains it).**
- **Ingest:** add a source. The LLM reads it, discusses takeaways, writes a summary page, updates the index and touches the related entity and concept pages ("10-15 wiki pages" per source), then appends to the log. Karpathy prefers one source at a time, supervised.
- **Query:** the LLM searches and answers with citations. Good answers can be filed back as new pages.
- **Lint:** periodic health checks for contradictions, stale claims, orphan pages, missing concept pages and missing cross-references.

**Tooling.** "Obsidian is the IDE; the LLM is the programmer; the wiki is the codebase." Optional: `qmd` (local BM25/vector search with re-ranking, as a CLI and an MCP server) once the index alone stops scaling, and git for history.

| | |
|---|---|
| **Who writes** | The LLM writes pages. The human curates sources and co-edits the schema. "You never (or rarely) write the wiki yourself." |
| **Who reads** | The LLM first (via the index). The human reads it in Obsidian. |
| **Freshness** | Event-driven (every ingest updates related pages) plus periodic lint. |
| **Home Repo fit** | Natural as a folder in the Home Repo (`raw/`, `wiki/`, `index.md`, `log.md`, schema in AGENTS.md). The Home Repo article itself lists "optionally a small wiki of Markdown files". |
| **Team use** | The gist lists a business/team case: an internal wiki fed by Slack threads, meeting transcripts, project docs and customer calls, "possibly with humans reviewing updates". This is not developed further. |

**Failure modes.**
- **Compiled lossiness.** The wiki summarises, so specific facts can be dropped. Gist commenters (unverified, not Karpathy) report ingest costs that were hard to justify, and one benchmark where wiki-only scored 0.64 vs 0.72 for hybrid RAG, losing "the specific facts people ask about".
- **Drift and hallucination compounding.** An LLM-written page can be wrong, and later pages build on it. Lint and source citations are the only guard. Nobody reviews a page the way a PR is reviewed.
- **Scale.** The index-first approach is explicitly for "moderate scale". Beyond that you need search.
- **Single-writer assumption.** It was designed for one curator. With a team, concurrent ingests touching the same 10-15 pages cause merge conflicts and divergent syntheses, and "who decides what matters" becomes unclear.
- **Authority confusion.** Synthesised pages read as authoritative even when they only reflect the sources that were ingested.

## 2. Docs-as-code in the repo

The family of plain files, versioned with the code, that agents read natively.

### 2a. AGENTS.md / CLAUDE.md (instructions)

- **What:** "a README for agents" holding build steps, tests and conventions. It is an open format, now "stewarded by the Agentic AI Foundation under the Linux Foundation", and read by Codex, Copilot coding agent, Cursor, Jules, Gemini CLI, Devin, Windsurf, Zed and others ([agents.md](https://agents.md/)).
- **Nesting:** in monorepos, "the closest AGENTS.md to the edited file wins". User prompts override it.
- **Claude Code** reads `CLAUDE.md` (project, user, org-managed, local scopes) and reads `AGENTS.md` when no CLAUDE.md exists, or both if configured. It supports `@path` imports (four hops deep) and path-scoped `.claude/rules/`. The docs say to "target under 200 lines per CLAUDE.md file. Longer files consume more context and reduce adherence." Project files are "shared with team members via source control" ([Claude Code memory](https://code.claude.com/docs/en/memory)). Instructions are "context ... not enforced configuration". For hard rules, use hooks.
- **Who writes / reads:** humans write it (devs, the architect), and every agent session reads it at start.
- **Freshness:** PR review. Nothing flags staleness automatically.
- **Failure modes:** bloat and "repository overviews". [Gloaguen et al., ICLR 2026](https://arxiv.org/abs/2602.11988) found context files "do not generally improve task success rates" and add "over 20%" inference cost. LLM-generated files tended to reduce success, and developer-written ones helped slightly. Their advice is to describe only minimal, non-standard requirements.

### 2b. Agent Skills (procedures)

- **What:** a directory with `SKILL.md` (YAML `name` + `description` + instructions) plus optional `scripts/`, `references/` and `assets/` ([Agent Skills spec](https://agentskills.io/specification)).
- **Progressive disclosure:** about 100 tokens of metadata load at startup for all skills. The body (under 5,000 tokens recommended, under 500 lines) loads on activation. Resources load on demand. This is the main structural answer to context bloat.
- **Who writes / reads:** humans write it, often with agent help. Agents read it when a task matches the description.
- **Freshness:** PR review. Evals can test whether a skill still works (this repo already does that for its own skill).
- **Failure modes:** a vague `description` means the skill never triggers or triggers wrongly. Skills duplicate knowledge that also lives in docs and drift apart from it.

### 2c. GLOSSARY.md and ADRs (domain language and decisions)

- **ADRs:** Nygard's original format is a short Markdown file in the repo (`doc/arch/adr-NNN.md`) with Title, Context, Decision ("We will..."), Status (proposed / accepted / deprecated / superseded) and Consequences. Numbers are never reused. Reversed decisions are marked superseded, not deleted. Each is one or two pages, because "large documents ... fall out of date" ([Nygard 2011](https://cognitect.com/blog/2011/11/15/documenting-architecture-decisions)).
- **GLOSSARY:** this repo's own convention (`docs/agents/domain.md`) is a root `GLOSSARY.md` (or a `GLOSSARY-MAP.md` pointing to one per bounded context) plus `docs/adr/`, created lazily when terms or decisions are actually resolved.
- **Who writes / reads:** humans decide, and agents often draft (e.g. during a grilling session). Agents read the relevant ADRs before working in an area. PMs and QA can read them rendered on GitHub.
- **Freshness:** ADRs are append-only by design, so history never goes stale, only status changes. The glossary is updated when language changes.
- **Failure modes:** decisions that never get recorded (made in chat, not in an ADR), and a glossary that diverges from the code's vocabulary.

### 2d. llms.txt (published docs for agents)

- **What:** a Markdown file at a site root or subpath. It has an H1 name, a blockquote summary and H2 sections of `[name](url): notes` link lists, plus `.md` versions of pages. Proposed by Jeremy Howard (September 2024), "mainly ... useful for inference" ([llmstxt.org](https://llmstxt.org/)).
- **Relevance:** it is an index format for *published* docs (it is a web convention, not a repo one). It is the same idea as Karpathy's `index.md` and the Home Repo's pointer list. Vendors use it (Claude Code, Agent Skills and Notion docs all ship one). It would matter if the team publishes internal docs as a site.

### Docs-as-code overall

| | |
|---|---|
| **Who writes** | Humans (mostly devs and the architect), with agents drafting into PRs. |
| **Who reads** | All coding agents natively. Humans in the IDE or GitHub. |
| **Freshness** | PR review, the same cadence as the code. No automatic staleness detection. |
| **Home Repo fit** | This *is* the Home Repo pattern: shared skills, AGENTS.md with one-line pointers to child repos, shared standards, glossary and cross-cutting decisions in the Home Repo, and repo-specific AGENTS.md and build commands in each child repo. Above about 20 repos, pointers move into per-area files ([Home Repo pattern](https://www.aihero.dev/the-home-repo-pattern)). |
| **Failure modes** | Bloat (see the paper). PM and QA rarely edit Markdown in git, so their knowledge stays elsewhere. Drift between skills and docs. |

## 3. Markdown vaults (Obsidian)

- **What:** a vault is "a folder on your local file system" of plain Markdown files. Obsidian "automatically refreshes your vault to keep up with any external changes", so an agent editing files is picked up. Per-vault config lives in `.obsidian/`, and the docs suggest git-ignoring `workspace.json` ([Obsidian data storage](https://obsidian.md/help/data-storage)).
- **Neighbour:** Basic Memory is "a knowledge graph written in plain Markdown" that agents access via MCP, "with every change reviewed by you". It has local and cloud options ([docs](https://docs.basicmemory.com/)). The docs page does not describe team features.

| | |
|---|---|
| **Who writes** | Anyone with the files: humans in Obsidian, agents through the file system. |
| **Who reads** | The same. Graph view, backlinks and search help humans navigate. |
| **Freshness** | No mechanism of its own. It inherits whatever process wraps it (LLM wiki lint, PR review). |
| **Home Repo fit** | Open the Home Repo (or its `docs/` / `wiki/` folder) as a vault. Wikilinks (`[[...]]`) render in Obsidian but not on GitHub, which is a choice to make. Don't nest vaults. |
| **Failure modes** | Team sync (Obsidian Sync vs git) and merge conflicts. Obsidian-only syntax and plugins (e.g. Dataview) lock in readers. It is a personal tool, so it tends to become one person's garden. |

## 4. Notion / Confluence with agent access (MCP)

- **Notion MCP:** hosted at `https://mcp.notion.com/mcp`. Interactive OAuth, after which the assistant "can read and update content you can access". There are org-shared connections (Notion recommends a service account) and, on Business/Enterprise, MCP tokens for headless use. Guests can't connect. The capabilities cover search, create and edit pages, manage databases, comments, suggested edits, and Notion-side "Skills" and memories. Some features are plan-gated ([get started](https://developers.notion.com/guides/mcp/get-started-with-mcp), [overview](https://developers.notion.com/docs/mcp)).
- **Atlassian Rovo MCP server:** cloud-hosted, connecting to Jira and Confluence. Confluence tools cover reading content and comments, CQL search, creating pages and comments, and updating with "full-body replacement or granular edits". Auth is OAuth 2.1 or an API token with read/write scopes. Admins control which AI tools and domains can connect. Site rate limits depend on plan ([supported tools](https://support.atlassian.com/atlassian-rovo-mcp-server/docs/supported-tools/), [admin](https://support.atlassian.com/security-and-access-policies/docs/manage-atlassian-mcp-server/)). The pages I read did not state explicitly whether calls run with the user's own Confluence permissions.

| | |
|---|---|
| **Who writes** | Everyone, PM and QA included. Agents write through MCP. |
| **Who reads** | Humans in the app. Agents only when the MCP server is connected and the session decides to search. Nothing loads automatically at session start the way AGENTS.md does. |
| **Freshness** | Page owners plus the vendor's own features (verification, page age). There is no code-coupled review. |
| **Home Repo fit** | Indirect: AGENTS.md carries pointers ("product decisions live in Notion space X; search via MCP") and the MCP config sits in the harness. The knowledge itself lives outside git. |
| **Failure modes** | Agents can't see the content unless the connector is wired up for every harness (e.g. some cloud harnesses don't load a repo's `.mcp.json`; see `research/agent-in-chat.md` on its own branch). Agent edits skip PR review. Vendor lock-in conflicts with the map's vendor-neutrality rule unless it sits behind MCP as an adapter. Identity is either per-user OAuth or a shared service account, each with audit trade-offs. Two sources of truth (wiki vs repo) drift apart. |

## 5. Agent memory systems

These are *agent-written* stores that persist across sessions. They differ in who sees them.

| System | Writer | Scope / visibility | Freshness | Source |
|---|---|---|---|---|
| **Claude Code auto memory** | Claude, from your corrections | Per repository, shared across worktrees, on the local machine. First 200 lines / 25 KB of `MEMORY.md` loaded. Not team-shared via git. | None automatic. The user edits it. | [docs](https://code.claude.com/docs/en/memory) |
| **GitHub Copilot Memory** | Copilot as it works, or on request. Writing repo facts needs write access. | Repo facts are shared with collaborators, user preferences are personal. Used across Copilot surfaces (CLI, cloud agent, code review, Slack, Teams). | **Each fact cites code and is checked against the current branch.** Up/down votes. Expires after 90 days without reinforcement (orgs can set 7-180). | [docs](https://docs.github.com/en/copilot/concepts/agents/copilot-memory) |
| **Claude API memory tool** | Claude, via file operations | A `/memories` directory that *your* app stores (client-side). Scope is whatever you map it to. | Yours to implement. The docs suggest expiring files not accessed in a long time. | [docs](https://platform.claude.com/docs/en/agents-and-tools/tool-use/memory-tool) |
| **Letta memory blocks** | The agent (built-in tools) plus developers via the API | In-context blocks. A block can be shared across agents: "update once, visible everywhere". | Last write wins. `read_only` blocks protect content. | [docs](https://docs.letta.com/guides/agents/memory-blocks) |
| **Mem0** | The service "distills [conversations] into facts" | Scoped by user, agent, app or run. Managed or OSS. | Managed by the service. | [docs](https://docs.mem0.ai/overview) |
| **Graphiti (Zep)** | Extraction from "episodes" | A temporal knowledge graph with provenance to the source episode | Bi-temporal edges, with "temporal edge invalidation" for conflicting facts | [docs](https://help.getzep.com/graphiti/getting-started/overview) |

- **Who reads:** the same agent (or agents sharing the store), automatically. Humans read it only if they go and look.
- **Home Repo fit:** weak. Most stores live outside git (local machine, vendor cloud, vector DB). Memory tool files *could* be committed into the Home Repo, but then they become docs-as-code with an agent as author.
- **Failure modes:** invisible knowledge (the team doesn't know what the agent "believes"), per-person divergence (my agent knows X and yours doesn't), stale facts, and no review gate. A wrong memory is applied silently. Anthropic notes memory is "not enforced configuration". GitHub likewise recommends custom instructions, not memory, for rules that must always hold. Good uses are progress logs for long-running tasks and personal preferences. The Claude memory tool docs describe a "multisession software development pattern" (progress log + feature checklist).

## 6. Other patterns seen in practice

- **Auto-generated code wikis (DeepWiki / Devin).** Devin "automatically indexes your repos" into a wiki with architecture diagrams and links to code. You steer it with `.devin/wiki.json` (up to 30 pages). The docs describe refresh as a manual "regenerate". Public DeepWiki and its MCP give basic Q&A ([Devin docs](https://docs.devin.ai/work-with-devin/deepwiki)). Writer: a machine. Reader: humans getting oriented and agents. It describes *what the code is*, not *why* (no decisions, no domain intent). Failure modes: stale between regenerations, plausible but wrong architecture prose.
- **Classic RAG / semantic search over everything.** This is the baseline Karpathy argues against. It retrieves raw chunks on demand, and nothing is compiled. Anthropic describes the trend toward "just-in-time" retrieval: agents keep "lightweight identifiers (file paths, stored queries, web links)" and load content with tools, with CLAUDE.md "naively dropped into context up front" as a hybrid ([Anthropic, context engineering](https://www.anthropic.com/engineering/effective-context-engineering-for-ai-agents)).
- **The tracker as knowledge.** Issue resolutions and PR descriptions hold the "why" of most decisions. This map already does this ("new terms are recorded in ticket resolutions"). Agents reach it through `gh` or tracker MCP. It is searchable but not compiled. Knowledge spreads across hundreds of threads unless something distils it, which is the gap the LLM wiki's *ingest* step fills.

## 7. Synthesis for a closed agile team (PM, architect, devs, QA) plus agents

Comparison only. No decision.

| Option | Primary writer | Primary reader | Review gate | Staleness defence | Home Repo fit | Vendor neutrality |
|---|---|---|---|---|---|---|
| LLM wiki | Agent | Agent first, humans via Obsidian/GitHub | Optional (supervised ingest) | Lint pass | Strong (a folder) | High (Markdown + git) |
| Docs-as-code (AGENTS.md, skills, GLOSSARY, ADRs) | Humans (agents draft) | All agents natively | PR review | Append-only ADRs, PR cadence | Native | High (open formats) |
| Obsidian vault | Anyone | Humans | None of its own | None of its own | Overlay on the repo | High (plain files) |
| Notion / Confluence + MCP | Everyone, including PM and QA | Humans, agents on demand | None (no PR) | Page owners | Pointer only | Low to medium (MCP is the adapter) |
| Agent memory | Agent | That agent | None | Copilot: citations + expiry. Others: none | Weak | Low (per product) |
| DeepWiki-style generated | Machine | Onboarding humans and agents | N/A | Regenerate | Separate | Low |

Observations:

1. **These layers are not mutually exclusive, and practitioners stack them.** A common pattern from the sources: a minimal, human-written **AGENTS.md** as the entry point; **skills** for procedures; **ADRs and a glossary** for decisions and language; and an optional **compiled layer** (LLM wiki) for distilled knowledge from raw inputs such as meetings, tickets and research. Vaults are a viewer. Memory systems are a per-agent scratchpad.
2. **The real axis is who has write authority and whether a review gate sits in front of agent writes.** The LLM wiki gives agents write authority with an optional gate. Docs-as-code gates everything through PRs. SaaS wikis and memory systems have no code-style gate. For a team that is hill-climbing trust in agents (map #37), the gate is the lever: agent-written pages can enter via PR first and earn looser review later.
3. **PM and QA participation is the main gap in docs-as-code.** Git-hosted Markdown is natural for devs and the architect and less so for PM and QA. Options: they write in tickets and an agent ingests the content into the repo (LLM wiki style), or the SaaS wiki stays their surface and is linked through MCP.
4. **Load less, point more.** The ICLR 2026 result, Claude Code's under-200-lines guidance, skills' progressive disclosure, Karpathy's index-first lookup and the Home Repo's one-line pointers all converge: the always-loaded layer should be a small index, and everything else should be fetched on demand.
5. **The Karpathy pattern is untested for teams.** It is a personal-wiki design. Concurrent ingests, ownership of synthesised pages and attribution of agent edits are open questions for a team. The one benchmark found in gist comments suggests a compiled wiki should complement, not replace, access to raw sources.

## Caveats

- Karpathy's gist is the only first-party description. The X post that preceded it was not retrievable. The comments (cost complaints, the 0.64 vs 0.72 benchmark) are unverified third-party claims.
- Notion and Atlassian docs did not state explicitly whether MCP calls are bounded by the user's own permissions (Notion's docs imply it). Check before relying on it.
- Vendor feature sets (Copilot Memory expiry, Notion plan gating, Rovo GA status) change often. They are as read on 2026-12-06.
- "Widespread in practice" is judged by tool support and vendor investment, not by usage surveys. No adoption statistics were found in primary sources.
