# What forces a repo split in Python, Java/Spring Boot and Rust, and what holds split repos together

Research for [#48](https://github.com/akosgintl/team-wayfinder/issues/48) (parent map: #37). Context: [#40](https://github.com/akosgintl/team-wayfinder/issues/40) settled that a Home Repo groups the Child Repos that change together. This note informs, but does not decide, whether factory runs live in the Home Repo or in each Child Repo.

Sources are linked inline. "Reasoning" marks a conclusion drawn from the sources rather than stated by them.

## TL;DR

- **The build tools rarely force a split.** uv, Cargo, Maven and Gradle all support many packages in one repo. What they do impose is **one resolution per workspace**: one lockfile and one `requires-python` (uv), one `Cargo.lock` (Cargo), one reactor version (Maven `${revision}`). Teams split when parts need **conflicting dependency versions**, **separate release cadences**, or **different visibility**. They also split when CI or ownership cost outgrows the tooling.
- **The non-tool forcers are usually the decisive ones.** GitHub grants read access **per repository**, so public/private mixes, client-owned code and licensing boundaries push toward a split. CODEOWNERS only gates reviews. It does not hide code.
- **Once repos are split, the glue is the same in every ecosystem.** There are three kinds: (1) a **version contract** (a private registry plus a BOM, platform or catalog, or semver crates); (2) a **local override** for co-development (Gradle `includeBuild`, Cargo `[patch]`, uv/Poetry `path` sources); (3) a **checkout manifest** (submodules, Google `repo`, west, meta, or Home Repo pointers). Contract tests (Pact `can-i-deploy`) replace the atomic commit you lost.
- **For agents:** a split costs whole-system visibility and atomic cross-repo changes. Local path resolution is the cheapest thing to get back: put sibling clones at known paths and add a per-ecosystem override file. Atomicity never fully comes back, so the factory has to orchestrate "linked PRs, merged in dependency order, gated by contract or integration checks".

---

## 1. What pushes a team from a monorepo to several repos

### 1.1 Build tooling limits, per ecosystem

**Python: uv workspaces**
- A workspace is "a collection of one or more packages ... managed together". Members share **one lockfile**: "the workspace shares a single lockfile, ensuring that the workspace operates with a consistent set of dependencies". The workspace also enforces **one `requires-python`** for every member ([uv: Workspaces](https://docs.astral.sh/uv/concepts/projects/workspaces/)).
- uv states the limit outright: "Workspaces are *not* suited for cases in which members have conflicting requirements". They also do not fit when each member needs its own virtual environment. The alternative uv offers is separate projects linked by `path` sources, which gives up `uv run --package` (same page).
- `tool.uv.sources` (workspace, path and git sources) is read only by uv: "Sources are only respected by uv". uv recommends `uv build --no-sources` before publishing ([uv: Managing dependencies](https://docs.astral.sh/uv/concepts/projects/dependencies/)). Reasoning: code that is shared through a workspace has to be published as a normal versioned package before a repo outside the workspace can consume it.

**Python: Poetry**
- Poetry's dependency docs describe `path` dependencies (`develop = true` for editable installs), `git` dependencies with `branch`, `rev`, `tag` and `subdirectory`, and private sources via `[[tool.poetry.source]]`. They describe **no native workspace**. Path dependencies are for local development only: "Before distributing your project, publish each path dependency and replace the path with a version constraint" ([Poetry: Dependency specification](https://python-poetry.org/docs/dependency-specification/)).
- Reasoning: a Poetry monorepo with several packages means several lockfiles and hand-wired path dependencies. That gives a team less reason to stay in one repo than uv or Cargo do.

**Java: Maven multi-module**
- The reactor collects the modules, sorts them so that "any project is built before it is required", and builds them. `-pl`, `-am` and `-amd` build a slice of the graph ([Maven: Multi-module guide](https://maven.apache.org/guides/mini/guide-multiple-modules.html)). Partial builds therefore come built in.
- The usual single-version setup is CI-friendly `${revision}` in the parent. With Maven 3 you **must** add the Flatten plugin, or the deployed artifacts "will not be consumable by Maven". Maven 4 with model 4.1.0 drops that requirement ([Maven CI Friendly Versions](https://maven.apache.org/maven-ci-friendly.html)). Reasoning: a multi-module build naturally releases **all modules at one version**. Modules that need their own versions and release cadence push toward separate builds and, often, separate repos.
- A project "can only inherit from a single parent". BOM import (`<type>pom</type><scope>import</scope>`) exists to work around that limit ([Maven: Dependency mechanism](https://maven.apache.org/guides/introduction/introduction-to-dependency-mechanism.html)).

**Java: Gradle**
- A composite build includes complete builds. It is "a more independent alternative to subprojects". "Included builds do not share any configuration with the root build", and they are referenced by coordinates, not `project(":x")`. Gradle names the use cases: co-developing a library and its consumer without publishing, and splitting a large codebase into builds that work independently "while still building together as a whole" ([Gradle: Composite builds](https://docs.gradle.org/current/userguide/composite_builds.html)).
- Reasoning: Gradle makes the boundary between one repo and many cheap to cross in **both** directions. Composite builds work the same way whether the included build sits in the same repo or in a sibling clone. The build tool therefore forces a split least in Gradle.

**Spring Boot (on Maven or Gradle)**
- "Each release of Spring Boot provides a curated list of dependencies ... When you upgrade Spring Boot itself, these dependencies are upgraded as well in a consistent way". The list ships as the `spring-boot-dependencies` BOM ([Spring Boot: Build systems](https://docs.spring.io/spring-boot/reference/using/build-systems.html)). In Gradle you apply it with the `io.spring.dependency-management` plugin, which lets you override versions through properties, or with native `platform()`, which "will likely result in faster builds". A `platform` only *recommends* versions, while `enforcedPlatform` *requires* them ([Spring Boot Gradle plugin: Managing dependencies](https://docs.spring.io/spring-boot/gradle-plugin/managing-dependencies.html)).
- Reasoning: Spring Boot services in one build share one Boot version. Separate deploy units that must upgrade Boot at different times are a common practical reason to split microservices into separate repos, or at least separate builds.

**Rust: Cargo workspaces**
- "All packages share a common `Cargo.lock` file" and "a common output directory". `[workspace.dependencies]` and `[workspace.package]` let members inherit versions and metadata. `[patch]`, `[replace]` and `[profile.*]` are honoured **only in the root manifest** ([Cargo: Workspaces](https://doc.rust-lang.org/cargo/reference/workspaces.html)).
- Path-only dependencies cannot go on crates.io. To publish, you give both `path` and `version`: the path is used locally and the version once published ([Cargo: Specifying dependencies](https://doc.rust-lang.org/cargo/reference/specifying-dependencies.html)). Reasoning: publishing pushes toward versioned crates, but a single repo can still publish many crates. That alone does not force a split.

### 1.2 Dependency and version management: one version policy vs per-repo pins

- **For one version:** Google's monorepo paper describes the repo as a "common source of truth" for tens of thousands of developers ([Potvin & Levenberg, CACM 2016, abstract](https://research.google/pubs/why-google-stores-billions-of-lines-of-code-in-a-single-repository/)). Dan Luu argues that one repo-wide version means "the repository can always be in a consistent state". He also says monorepos are "not strictly superior to manyrepos" ([danluu.com/monorepo](https://danluu.com/monorepo/), a well-known engineering write-up and not a primary source for any tool).
- **The tools encode this:** one uv lockfile, one `Cargo.lock`, one Maven reactor version, and the Spring Boot BOM.
- **What forces per-repo pins:** members with **conflicting requirements** (the case uv names explicitly), different language or runtime floors (one `requires-python` per uv workspace), or different framework upgrade cadences (Spring Boot). Each repo then pins versions on its own and needs a **registry plus a version contract** to stay compatible (section 2).

### 1.3 Independent release cadence and deploy units

- A multi-module or workspace build tends to release together: one `${revision}` and one lockfile. Microservices that deploy on their own schedules need a way to prove they are compatible **without** shared commits. Pact sells contract tests for exactly this. They confirm "that your applications will work together without having to deploy the world first" ([Pact docs](https://docs.pact.io/)). `can-i-deploy` checks the broker's matrix of verified consumer and provider versions against what is recorded as deployed in each environment ([Pact: can-i-deploy](https://docs.pact.io/pact_broker/can_i_deploy)).
- Reasoning: independent deploy units do **not** require separate repos, since a monorepo can deploy services separately. Separate repos do, however, **require** something like contract tests, because nothing else proves cross-service compatibility.

### 1.4 Access control and public/private mix

- GitHub assigns roles **per repository**: "You can customize access to each repository in your organization by assigning granular roles". No role is scoped to a directory ([GitHub: Repository roles](https://docs.github.com/en/organizations/managing-user-access-to-your-organizations-repositories/managing-repository-roles/repository-roles-for-an-organization)).
- CODEOWNERS requests and can require **reviews**. It does not restrict reading ([GitHub: About code owners](https://docs.github.com/en/repositories/managing-your-repositorys-settings-and-features/customizing-your-repository/about-code-owners)).
- **The result is a hard forcer:** a public part, a private part, or a part one client must not see each need their own repo. The Home Repo write-up names this as the case where a monorepo is impossible: mixing public and private repos ([AI Hero: The Home Repo pattern](https://www.aihero.dev/the-home-repo-pattern)).

### 1.5 CI cost and time

- Maven `-pl`/`-am`/`-amd`, `uv --package`, Cargo `-p` and `default-members`, and Gradle included builds all let CI build only a slice of the repo. Reasoning: CI cost becomes a *forcer* only when "what changed" detection is missing or the repo is too large for git and the toolchain. Dan Luu notes that big companies patch git and Mercurial to cope.
- Shared CI does not need a shared repo. GitHub reusable workflows can be called across repos as `{owner}/{repo}/.github/workflows/{file}@{ref}`, and "Using the commit SHA is the safest option" ([GitHub: Reusing workflows](https://docs.github.com/en/actions/sharing-automations/reusing-workflows)). Private workflow repos can be opened to the org, with a caveat: outside collaborators on calling repos can then see logs from runs that use them ([GitHub: Share with your organization](https://docs.github.com/en/actions/how-tos/reuse-automations/share-with-your-organization)).

### 1.6 Team and ownership boundaries

- Within one repo, CODEOWNERS covers review ownership. Reasoning: ownership forces a split only when teams need different **tooling, release process or permissions**. Tooling includes language versions and a Spring Boot version, and permissions include who may merge to main. Those boundaries map onto per-repo settings.

### 1.7 Licensing and open-sourcing parts

- A license is usually set per repo, though Cargo lets each crate carry its own `license` (inheritable via `[workspace.package]`). A crate destined for crates.io cannot depend on crates from another registry: "crates.io does not accept packages that depend on crates from other registries" ([Cargo: Registries](https://doc.rust-lang.org/cargo/reference/registries.html)). Reasoning: open-sourcing one part typically means its own public repo, plus making everything it depends on public as well.

### 1.8 Client-owned code

- Reasoning, combining 1.4 and 1.7: code a client owns, hosts, or must receive as a clean repo (contract hand-over, their own GitHub org) cannot sit in a shared monorepo, because read access is per repo and the history would leak. This is a hard forcer and matches the factory's "Home Repo per client/product".

### Forcers ranked

| Forcer | Hard or soft | Why |
| --- | --- | --- |
| Public/private mix, client-owned code, different licences | Hard | Read access is per repo |
| Conflicting dependency versions or runtime floors | Hard within one workspace | One lockfile / `requires-python` / BOM |
| Independent release cadence / framework upgrades | Soft | Possible in one repo, but tooling defaults to one version |
| Team ownership | Soft | CODEOWNERS covers reviews; split only if process or permissions differ |
| CI cost | Soft | Partial builds exist in all tools |

---

## 2. Once split, what holds the repos together

### 2.1 Version contract: registry plus a pinned set

| Ecosystem | Registry | "Pinned set" mechanism |
| --- | --- | --- |
| Python (uv) | `[[tool.uv.index]]`, optionally `explicit = true`, with a package pinned to an index via `tool.uv.sources`. Credentials come from env vars. The default `first-index` strategy protects against dependency confusion ([uv: Indexes](https://docs.astral.sh/uv/concepts/indexes/)) | No BOM equivalent. Each repo has its own `uv.lock`. A shared constraints file is possible (not verified here) |
| Python (Poetry) | `[[tool.poetry.source]]` with priority `supplemental`/`explicit` ([Poetry](https://python-poetry.org/docs/dependency-specification/)) | Per-repo `poetry.lock` |
| Maven | Maven repository (e.g. Nexus/Artifactory/GitHub Packages, not checked here) | Parent POM (only one) plus **imported BOMs**, which keep consumers "in synch with the versions distributed in the library" ([Maven](https://maven.apache.org/guides/introduction/introduction-to-dependency-mechanism.html)) |
| Gradle | Same Maven repository | `java-platform` published as a BOM. A **version catalog** published with the `version-catalog` plugin and imported in `settings.gradle` via `from("group:artifact:version")` ([Gradle: Version catalogs](https://docs.gradle.org/current/userguide/version_catalogs.html), [Platforms](https://docs.gradle.org/current/userguide/platforms.html)). Catalogs "do not affect resolution". Platforms do |
| Spring Boot | Same | `spring-boot-dependencies` BOM. A company BOM can import it and add internal libraries (reasoning) |
| Cargo | Alternate registry in `.cargo/config.toml` `[registries]`, publish with `cargo publish --registry`, restrict with `package.publish = ["my-registry"]` ([Cargo: Registries](https://doc.rust-lang.org/cargo/reference/registries.html)) | Semver requirements. No BOM. Each repo has its own `Cargo.lock` |

Trade-off: this is the most decoupled option, and each repo builds on its own. A cross-repo change, though, becomes **publish, bump, release** across N repos, and every intermediate state has to be compatible.

### 2.2 Local override: co-developing across repos without publishing

| Ecosystem | Mechanism |
| --- | --- |
| Gradle | `includeBuild("../lib")` or `--include-build ../lib`. Gradle substitutes the external dependency with the local build automatically (by coordinates). The include can be removed once the library is published ([Gradle](https://docs.gradle.org/current/userguide/composite_builds.html)) |
| Maven | No cross-repo equivalent in core. You can use an aggregator POM listing sibling dirs as `<modules>` (reasoning: the reactor accepts relative module paths) or `mvn install` the library to `~/.m2` first |
| Cargo | `[patch.crates-io] foo = { path = "../foo" }` or `[patch."https://github.com/org/repo"]`. It can also go in `.cargo/config.toml` "for local-only changes that you don't want to commit". It is root-only and transitive, and consumers must repeat it ([Cargo: Overriding dependencies](https://doc.rust-lang.org/cargo/reference/overriding-dependencies.html)) |
| uv | `tool.uv.sources` `path = "../lib"` (editable opt-in), or a git source with `rev`/`tag`/`branch` ([uv](https://docs.astral.sh/uv/concepts/projects/dependencies/)) |
| Poetry | `{ path = "../lib", develop = true }` or a git dependency |

Trade-off: this restores **local path resolution**, but only when sibling repos sit at known relative paths. Some forms get committed (Cargo `[patch]`, uv `path`) and must be reverted before release. Uncommitted forms (`.cargo/config.toml`, `--include-build`) avoid that.

### 2.3 Checkout manifest: getting all the repos onto disk at the right revisions

- **git submodules:** the superproject records "a particular commit" per submodule. Pitfalls include detached HEAD, `git pull` not updating submodules, pushing the parent before the submodule, and merge conflicts on the pointer ([Pro Git: Submodules](https://git-scm.com/book/en/v2/Git-Tools-Submodules)). This is the only option that gives an **atomic, reproducible snapshot** of N repos in one commit.
- **git subtree:** copies another repo's history into a subdirectory. Not researched in depth here.
- **Google `repo`:** a manifest git repo (`default.xml`) with `<project>`, `<remote>`, `revision` (branch or tag; "explicit SHA-1s should work in theory, but have not been extensively tested") and `groups` for partial sync ([repo manifest format](https://gerrit.googlesource.com/git-repo/+/HEAD/docs/manifest-format.md)).
- **west (Zephyr):** a manifest repo with `west.yml`. `west update` clones missing projects and checks out the revisions in the manifest ([west basics](https://docs.zephyrproject.org/west/latest/basics.html)).
- **meta:** `.meta.yaml` lists repos. `meta git clone` fetches them all, and `meta exec -- cargo test` runs across them with tag filters. It now ships an MCP server and agent skills ([mateodelnorte/meta](https://github.com/mateodelnorte/meta)).
- **Home Repo pointers:** AGENTS.md lists each repo with its purpose, local path, and clone URL if missing. Sessions start in the Home Repo, each repo is cloned once, and each feature gets a worktree. Pointers "do the same job" as submodules, which the write-up says work at 5-10 repos. Plain pointers hold up to about 20 repos; around 400 it recommends one file per business area. It explicitly prefers a monorepo "when you can have one" ([AI Hero: The Home Repo pattern](https://www.aihero.dev/the-home-repo-pattern)).

Trade-off: manifests and pointers give **whole-system visibility** to anyone, or any agent, starting from one place. Only submodules or SHA-pinned manifests record *which combination works together*. Plain pointers track branch heads.

### 2.4 Contract and consumer-driven tests

- Pact contracts are generated by consumer tests. Providers verify them, and "any provider behaviour not used by current consumers is free to change". `can-i-deploy` gates each deploy on the verified matrix, with exit code 0 or 1 ([Pact](https://docs.pact.io/), [can-i-deploy](https://docs.pact.io/pact_broker/can_i_deploy)). Pact has JVM, Python and Rust implementations (not individually verified here).
- Trade-off: this replaces the atomic commit with a **compatibility check**. It needs a broker and discipline, and it covers only interactions someone wrote a contract for.

### 2.5 Shared CI templates

- GitHub reusable workflows (`workflow_call`) are called cross-repo with SHA pins. Private sources need the org access setting ([GitHub](https://docs.github.com/en/actions/sharing-automations/reusing-workflows)). Gradle also recommends composite builds for sharing build logic ([Gradle](https://docs.gradle.org/current/userguide/composite_builds.html)), and Maven uses the parent POM's `pluginManagement`.

---

## 3. What an AI coding agent needs from each option

Three needs: **V** = whole-system visibility (can it read every related repo from one session?), **A** = atomic cross-repo change (can one change land or roll back as a unit?), **L** = local path resolution (does building repo X use the agent's edits in sibling repo Y?).

| Option | V | A | L | Agent notes |
| --- | --- | --- | --- | --- |
| Monorepo + workspace (uv / Cargo / Maven reactor / Gradle multi-project) | Full | Full (one commit/PR) | Full, native | Best case. Constraint: one lockfile and one runtime floor |
| Private registry + BOM/catalog/semver | None by itself | None: publish-then-bump chain | None: uses published artifacts | Agent must sequence releases. Hard to test an unreleased change end to end |
| Local overrides (`includeBuild`, `[patch]`, uv `path`) | Needs siblings on disk | None | Full once wired | Prefer uncommitted forms (`--include-build`, `.cargo/config.toml`) so agent PRs don't leak local paths |
| git submodules | Full (after `--recurse-submodules`) | Partial: parent pointer bump is atomic, child PRs are not | Paths fixed and known | Detached HEAD and push-order pitfalls hurt unattended agents |
| Manifest tools (repo, west, meta) | Full | None (meta/repo run commands, not transactions) | Paths fixed and known | meta has an MCP server and agent skills |
| Home Repo pointers | Full via AGENTS.md | None | Known paths if pointers give them | Lightest. Agents clone on demand and use a worktree per feature |
| Contract tests (Pact) | n/a | Substitutes a deploy gate for atomicity | n/a | Gives the agent a machine-checkable "safe to merge/deploy" signal per repo |
| Shared CI templates | n/a | n/a | n/a | Same checks run in every Child Repo. Pin by SHA |

Reasoning: no split-repo option gives **A**. The nearest substitutes are (a) submodule or manifest pins plus (b) contract or integration checks, run against linked PRs merged in dependency order.

---

## 4. Per-language summary

| | Python (uv / Poetry) | Java (Maven / Gradle, Spring Boot) | Rust (Cargo) |
| --- | --- | --- | --- |
| In-repo grouping | uv workspace: one lock, one `requires-python`. Poetry: no native workspace | Maven reactor + `${revision}`. Gradle multi-project | Cargo workspace: one `Cargo.lock`, shared `target/`, inherited deps |
| Typical split forcer | Conflicting deps or Python floors; Poetry's lack of workspaces | Separate deploy cadence / Spring Boot upgrades; Maven single-parent limit | Open-sourcing a crate (no deps from other registries); access control |
| Version contract across repos | Private index + per-repo lock | Parent POM + **BOM** (`spring-boot-dependencies` + company BOM), Gradle platform/catalog | Alternate registry + semver |
| Local cross-repo dev | `path` source (editable) | **Gradle `includeBuild`** (best in class). Maven: install or aggregator POM | **`[patch]`** in root or `.cargo/config.toml` |
| Agent friction once split | Medium: commit-and-revert `path` sources | Low (Gradle) / Medium (Maven) | Low: `.cargo/config.toml` patch is uncommitted |

---

## 5. What this means for a Home Repo factory

Reasoning throughout. These are inputs to the open decision, not the decision itself.

1. **Use the split forcers to decide Home Repo membership.** Hard forcers (client ownership, public/private, licence) decide which *repos* exist. The Home Repo groups the ones that change together. Soft forcers alone are a weak reason to split, and the write-up's "prefer a monorepo when you can" applies.
2. **The Home Repo should own a checkout manifest, not just prose pointers.** Agents need known local paths (**L**) and ideally a known-good set of revisions. Plain AGENTS.md pointers give V and L. Adding SHA pins (submodules or a manifest file) gives reproducible "this combination works" states that a factory run can start from.
3. **Ship per-ecosystem override recipes in the Playbook.** These are Gradle `--include-build`, Cargo `.cargo/config.toml` `[patch]`, and uv `path` sources. Agents should prefer the **uncommitted** forms so Child Repo PRs never carry sibling paths.
4. **Atomic cross-repo change is the factory's job, whichever side runs.** Atomicity is impossible across Child Repos, so someone has to open linked PRs, order merges by dependency (library, then BOM/registry bump, then consumers), and gate them on contract or integration checks. Pact `can-i-deploy` gives that gate a yes/no shape.
5. **Bearing on "runs in the Home Repo vs each Child Repo":**
   - *Home Repo runs* fit cross-repo work (V, ordering, linked PRs). They match the Home Repo write-up, where sessions start in the Home Repo and clone the children. They need credentials for every child, and they collide with per-repo access boundaries when a child is client-owned or private.
   - *Child Repo runs* fit single-repo changes and respect access boundaries, since each repo's CI only sees itself. They lose V unless the run checks out siblings via the Home Repo manifest.
   - A **hybrid** follows naturally from the sources. Shared CI templates (reusable workflows pinned by SHA) live centrally and run in each Child Repo. Cross-repo orchestration (planning, linked PRs, merge order) runs from the Home Repo. Note GitHub's caveat that outside collaborators on a calling repo can see logs of private shared workflows.
6. **Ecosystem bias:** Gradle and Cargo make split-but-co-developed repos cheap. Maven and Poetry make them costlier. A Java/Maven or Poetry client is more likely to benefit from staying in a monorepo where the hard forcers allow it.

## Not verified / gaps

- The Google CACM paper's full text (ACM returned 403). Only the abstract on research.google was read, so the specific Google monorepo claims are not quoted.
- Poetry: only the dependency-specification page was read. Third-party Poetry monorepo plugins were not checked.
- uv shared constraints across repos (`constraint-dependencies` / constraints files) were not verified for cross-repo use.
- git subtree was not researched beyond naming it.
- The Spring Boot Maven plugin page (starter-parent vs BOM import without parent) was not fetched. The Gradle side was verified.
- Pact library support for each language was not individually verified.
- Maven aggregator POMs pointing at sibling repo directories is reasoning from reactor behaviour, not a documented recipe.
