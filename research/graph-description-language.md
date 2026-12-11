# A description language for the factory graph

Research for the ticket "Research: a description language for the factory graph" (#54, child of map #37).
Scope: the **notation** the factory graph is written in. The semantics of the graph models themselves
(LangGraph, BPMN, Temporal, CI DAGs) are covered by #52 and not repeated here.

Sources were read on 2026-12-11. Each claim cites the primary source that owns it (spec or first-party docs).

## What the notation has to carry

From the resolution of #44, the factory graph is:

- **Tasks**: input gate → body → output gate. The body is a run, a HITL session or human work.
- **Edges**: from an output gate to an input gate. One outgoing Edge = unconditional sequence. Two or more =
  each has a condition and **exactly one is the Default**.
- **Cycles are allowed** (implement ↔ review) and carry a **counter** (default cap 3). When it runs out, the run
  stops and hands off to a human (ticket comment + label).
- **Gate conditions**: "a human stands here unless …", evaluated **per item at trigger time**; undecidable → a human stands.
- **Every change is a human-reviewed PR**, so PR readability and diffability matter. Vendor neutrality matters.

Two features are rare in existing notations: **gate conditions as policy attached to a Task** (most languages
model a human step as its own node, not as a property of a gate), and **a counter attached to an Edge or cycle**
(most languages express it as data plus a condition, or as a retry on a single step).

## Short answer

- **No existing language expresses the model natively.** Every candidate needs either a convention on top
  (extension attributes, metadata keys, naming) or a custom schema. Human-at-gate-unless-condition is the hardest
  part everywhere.
- **Executable open standards** that fit best: **CNCF Serverless Workflow** (YAML, `switch` with exactly one
  `default` case, `then` jumps, JSON Schema, `listen` for events) and **BPMN 2.0** (the only one with a native
  default flow on a gateway, user tasks and a loop maximum, but XML is poor to review in a PR).
  **AWS ASL** has the cleanest `Choice` + `Default`, but it only executes on AWS (plus a few emulators).
- **Statecharts** (SCXML, XState) express cycles, guards with a fallback and counters well; they are
  state-oriented rather than task-oriented, and SCXML is XML.
- **CI YAML** (GitHub Actions, Argo, Tekton) are DAG engines: no cycles (Argo only via recursion), conditions
  are per-step skips, not Edges with a Default. They are runtimes we may *target*, not good source languages.
- **Diagram languages** (Mermaid, DOT, D2) only describe. Mermaid is the one GitHub renders inline in PRs, so it is
  the natural **generated view**, not the source of truth.
- **Code-first** (LangGraph, Temporal) executes directly but puts the graph inside a program: a graph change is a code
  diff, the graph cannot be validated or drawn without running code, and it ties us to an SDK.
- **Own YAML/JSON + JSON Schema** (optionally authored in **CUE** or **Pkl**) matches the model 1:1 and is the
  easiest to review, at the cost of owning the schema, a validator, a renderer and the interpreter.

## Candidates

### Open standards

**CNCF Serverless Workflow (DSL 1.x)**

- Format: YAML or JSON; the DSL reference is backed by a JSON Schema in the spec repo
  ([dsl-reference.md](https://github.com/serverlessworkflow/specification/blob/main/dsl-reference.md),
  [schema/](https://github.com/serverlessworkflow/specification/tree/main/schema)). Examples declare `dsl: '1.1.0'`.
- Conditional Edges with a Default: the `switch` task has cases with an optional `when` and a required `then`;
  "there can be only one default case", which is the case without `when`. Matches our "exactly one Default".
- Loops: flow directives `then: continue | exit | end | <taskName>`; "flow directives may only redirect to tasks
  declared within their own scope", so a jump back to an earlier task in the same `do` list is the loop. No built-in
  counter on a jump: the counter is workflow data updated with a `set` task and tested in a `switch` (`for` with
  `while` exists for iteration over a collection; `try`/`retry` has `limit.attempt.count` but retries one task).
- Fork/join: `fork` with `branches`, `compete: true` for first-wins.
- Human approval: none built in. The pattern is `listen` (wait for one/any/all events, e.g. a CloudEvent emitted when
  a PR is approved). Gate conditions would be a `switch` before the `listen`, or a convention in `metadata`.
- Executes: yes, on any conformant runtime (the spec repo lists SDKs and runtimes; e.g. Apache SonataFlow /
  Kogito implement earlier versions). Runtime maturity for 1.x varies, and none of the runtimes is GitHub-native.
- Neutral: CNCF project, Apache 2.0. Exit cost: low for the file, medium for the runtime.

**OMG BPMN 2.0.2 (XML)**

- Spec: [OMG BPMN 2.0.2](https://www.omg.org/spec/BPMN/2.0.2/) (ISO/IEC 19510).
- Conditional Edges with a Default: sequence flows carry `conditionExpression`; an exclusive gateway has a
  `default` attribute that names the one default flow. The closest native match to our Edge rule.
- Loops: sequence flows may point backwards; activities also take `standardLoopCharacteristics` with `loopMaximum`
  (a native cap on one activity's loop).
- Fork/join: parallel and inclusive gateways.
- Human steps: `userTask` (with `potentialOwner` / performer roles). Human-at-gate-unless-condition is modelled as an
  exclusive gateway in front of a user task.
- Readable in a PR: poor. The XML carries semantic model plus diagram-interchange coordinates (`bpmndi`); moving a box
  produces a diff. Authoring is tool-driven (bpmn.io, Camunda Modeler). Renders natively as a diagram.
- Executes: Camunda, Flowable, jBPM and others; expression languages and extensions are vendor-specific in practice.
- Neutral: an OMG/ISO standard; exit cost is in the vendor extensions, not the core XML.

**W3C SCXML 1.0 (XML statecharts)**

- Spec: [W3C Recommendation, 1 September 2015](https://www.w3.org/TR/scxml/).
- Conditional Edges with a Default: transitions have `event` and `cond`; when several match, the first in document
  order wins, so an unconditioned last transition acts as the default (by convention, not by a keyword).
- Loops and counters: transitions may target any state; counters live in `<datamodel>` and are changed with `<assign>`.
- Fork/join: `<parallel>` regions; `done.state.<id>` when all children finish.
- Human steps: none specific; a state waits for an external event (`<invoke>` starts an external service).
- Readable: XML, moderate. No standard graphical notation (Harel statecharts are the graphical origin).
- Executes: several interpreters exist (e.g. Apache Commons SCXML, Qt SCXML); ecosystem is small today.

**XState / Stately (JSON-shaped statecharts)**

- Docs: [stately.ai/docs/guards](https://stately.ai/docs/guards).
- Conditional Edges with a Default: an event can map to an array of guarded transitions; "the first transition whose
  `guard` evaluates to `true` will be taken"; "if none of the guards evaluate to `true`, the default transition will
  be taken" (an unguarded last entry).
- Loops and counters: in `context`, with guards such as `attempts < 3`.
- Human steps: a state that waits for an event.
- Readable: the machine config is a JS/TS object that can be kept as JSON if guards and actions are referenced by
  name (the docs recommend serialized guards "for better reusability and visualization"). Stately's editor visualizes
  and simulates it.
- Executes: the XState JS/TS runtime. Neutral-ish: MIT library, but a single vendor's format.

**Amazon States Language (AWS Step Functions)**

- Spec: [states-language.net](https://states-language.net/spec.html).
- Conditional Edges with a Default: `Choice` state with a non-empty `Choices` array and an optional `Default`; if
  nothing matches and there is no `Default`, the run fails with `States.NoChoiceMatched`. A `Choice` state cannot be
  an end state.
- Loops: "States can have multiple incoming transitions", so a `Next` back to an earlier state is a loop; the counter
  is data (intrinsic functions such as `States.MathAdd`) tested in a `Choice`. `Retry.MaxAttempts` (default 3) caps
  retries of one state only.
- Fork/join: `Parallel` (branches), `Map` (per item).
- Human steps: `.waitForTaskToken` callbacks; AWS says a callback task "might need to wait for a human approval", up
  to the one-year execution quota ([docs](https://docs.aws.amazon.com/step-functions/latest/dg/connect-to-resource.html)).
- Readable: JSON, verbose but linear and diffable. Renders in the AWS console / Workflow Studio.
- Executes: AWS Step Functions (plus local emulators). The spec is open; the only production runtime is AWS.
  High exit cost if we lean on AWS service integrations.

### CI / pipeline YAML

**GitHub Actions**

- Jobs form a DAG via `needs`; `if:` skips a job; no cycles. A loop means a workflow re-triggering itself
  through an event (e.g. a label change).
- Human approval: environments with required reviewers, "up to 6 people or teams", "only one of the required reviewers
  needs to approve" ([docs](https://docs.github.com/en/actions/how-tos/deploy/configure-and-manage-deployments/manage-environments)).
  Private repos need GitHub Team/Pro for this.
- Readable and diffable: yes; `actionlint` and the published workflow schema validate it. No diagram source (the run
  graph is shown only after a run).
- Executes on GitHub (and compatible runners such as Forgejo/Gitea Actions). This is where our runs may live anyway,
  but it describes jobs, not our Tasks and Edges.

**Argo Workflows**

- `steps` or `dag` templates; `when` conditions per step; loops via recursion: a template calls itself under a
  `when` ([recursion](https://argo-workflows.readthedocs.io/en/latest/walk-through/recursion/)). No Default concept.
- Human approval: a `suspend` template; resumed with `argo resume` or after a `duration`
  ([suspending](https://argo-workflows.readthedocs.io/en/latest/walk-through/suspending/)).
- Kubernetes CRD (YAML), CNCF graduated; needs a cluster.

**Tekton Pipelines**

- Tasks form a DAG via `runAfter` and result passing; `when` expressions (`input` / `operator` `in|notin` / `values`,
  CEL as alpha); `finally` tasks; no cycles and no built-in manual approval
  ([pipelines](https://tekton.dev/docs/pipelines/pipelines/)). Kubernetes CRD, CD Foundation.

### Diagram-first

**Mermaid** (`flowchart`): nodes, labelled edges, subgraphs. GitHub renders `mermaid` code blocks in Markdown, issues
and PRs ([docs](https://docs.github.com/en/get-started/writing-on-github/working-with-advanced-formatting/creating-diagrams)).
No semantics: a "default" or a counter is just a label; no schema; does not execute. Diffable text.

**Graphviz DOT**: the oldest graph text format; arbitrary attributes on nodes and edges (so `default=true`,
`cap=3` can be carried), mature layout engines, but GitHub does not render it inline. Describes only.

**D2** (Terrastruct, MPL 2.0): readable text diagrams with good layout; describes only; no GitHub inline rendering.

### Code-first

**LangGraph**: graphs built in Python/TS with `StateGraph`; `add_conditional_edges(source, routing_fn, path_map)`;
a run-level `recursion_limit` (default 10,000+ super-steps, `GraphRecursionError`) rather than a per-cycle cap;
`interrupt()` / `Command(resume=...)` for HITL ([graph API](https://docs.langchain.com/oss/python/langgraph/graph-api)).
No declarative file format: the graph is a program; it can be drawn (Mermaid export) only from the compiled graph.

**Temporal**: workflows are ordinary code in an SDK language; humans enter via Signals ("asynchronous write
requests") or Updates ("synchronous, tracked write requests")
([message passing](https://docs.temporal.io/encyclopedia/workflow-message-passing)). Very strong execution
guarantees, but there is no graph to read, validate or draw: control flow is the program.

### Config languages with schemas

**Plain YAML/JSON + JSON Schema**: we define `tasks`, `gates`, `edges`, `default`, `cap` exactly as #44 does. JSON
Schema validates shape (and, with `if/then`, some rules); graph rules such as "exactly one Default per fan-out",
"every cycle has a counter" or "every Edge target exists" need a small custom linter. Rendering = a script that emits
Mermaid. Executes only through our own interpreter (or by compiling to one of the runtimes above).

**CUE** (cuelang.org, Apache 2.0): types and values in one language; can validate plain YAML/JSON files
(`cue vet`) and import/export JSON Schema; constraints like "cap between 1 and 5" are one line. Cross-references
(edge targets exist) are expressible; "exactly one Default" is expressible with list comprehensions. Adds a language
reviewers must read.

**Pkl** (Apple, Apache 2.0): "configuration-as-code language with rich validation and tooling"
([intro](https://pkl-lang.org/main/current/introduction/index.html)); typed classes with constraints, renders to
JSON/YAML. Similar role to CUE, smaller ecosystem, Apple-led.

## Comparison

Legend: ✓ native, ~ via convention or data, ✗ not expressible / not available.

| Candidate | Cond. Edge + one Default | Capped cycle | Fork/join | Human step | Gate condition per item | PR readability | Validation | Diagram | Executes | Neutrality / exit cost |
|---|---|---|---|---|---|---|---|---|---|---|
| Serverless Workflow | ✓ `switch` + one `default` | ~ `then` back + counter in data | ✓ `fork` | ~ `listen` for event | ~ `switch` before `listen` | good (YAML) | JSON Schema | editors exist | ✓ conformant runtimes | CNCF; low |
| BPMN 2.0 XML | ✓ gateway `default` | ✓ back flow; `loopMaximum` per activity | ✓ gateways | ✓ `userTask` | ~ gateway before user task | poor (XML + layout) | XSD | ✓ native | ✓ Camunda, Flowable, jBPM | ISO; medium (extensions) |
| SCXML | ~ document order | ✓ datamodel | ✓ `<parallel>` | ~ wait for event | ~ `cond` | moderate (XML) | XSD | ✗ standard | ✓ few interpreters | W3C; low, small ecosystem |
| XState JSON | ~ unguarded last = default | ✓ context + guard | ✓ parallel states | ~ wait for event | ~ guard | good if serialized | TS types | ✓ Stately | ✓ JS/TS | MIT, single vendor |
| AWS ASL | ✓ `Choice` + `Default` | ~ `Next` back + `States.MathAdd` | ✓ `Parallel`/`Map` | ✓ `.waitForTaskToken` | ~ `Choice` before | fair (JSON) | schema, linters | ✓ AWS console | AWS only | high |
| GitHub Actions | ✗ (`if:` skips) | ✗ DAG | ✓ `needs` | ✓ env reviewers | ✗ | good | schema, actionlint | ✗ before run | ✓ GitHub | GitHub; medium |
| Argo Workflows | ✗ (`when` skips) | ~ recursion | ✓ dag | ~ `suspend` | ✗ | good | CRD schema | ✓ UI | ✓ K8s | CNCF; medium |
| Tekton | ✗ (`when` skips) | ✗ DAG | ✓ | ✗ | ✗ | good | CRD schema | ~ dashboard | ✓ K8s | CDF; medium |
| Mermaid | ~ label | ~ label | ~ shape | ~ label | ✗ | very good | ✗ | ✓ GitHub inline | ✗ | open; none |
| Graphviz DOT | ~ attribute | ~ attribute | ~ | ~ attribute | ✗ | good | ✗ | ✓ (not inline on GitHub) | ✗ | open; none |
| D2 | ~ label | ~ label | ~ | ~ label | ✗ | very good | ✗ | ✓ | ✗ | open; none |
| LangGraph | ✓ routing fn | ~ global recursion limit | ✓ | ✓ `interrupt()` | ✓ code | code diff | type checker | ✓ from compiled graph | ✓ | MIT lib; high |
| Temporal | ✓ code | ✓ code | ✓ code | ✓ Signals/Updates | ✓ code | code diff | compiler | ✗ | ✓ Temporal cluster/cloud | MIT server; high |
| Own YAML + JSON Schema | ✓ by design | ✓ by design | ✓ by design | ✓ by design | ✓ by design | very good | JSON Schema + custom linter | ✓ via generated Mermaid | own interpreter | ours; we own it |
| CUE / Pkl source | ✓ by design | ✓ by design | ✓ | ✓ | ✓ | good (new language) | ✓ strong, built in | via export | own interpreter | Apache 2.0; low |

## The implement ↔ automated review loop in the most promising notations

The loop: implement → automated review. If review fails, back to implement, at most 3 times; after the 3rd failure,
stop and hand off to a human. If review passes → human review → merge.

### 1. Own YAML (validated by JSON Schema or CUE)

```yaml
tasks:
  implement:
    body: run            # AFK run
    output_gate:
      human_unless: always   # Delegate: a human may be asked here; "always" = no human
  automated-review:
    body: run
  human-review:
    body: human
    input_gate:
      human_unless: never    # a human always stands here
  merge:
    body: human
  handoff:
    body: human              # stop: ticket comment + label

edges:
  - from: implement
    to: automated-review
  - from: automated-review
    to: human-review
    when: review.verdict == "pass"
  - from: automated-review
    to: implement
    when: review.verdict == "fail"
    cycle: { counter: review-rounds, cap: 3, on_exhausted: handoff }
  - from: automated-review
    to: handoff
    default: true
  - from: human-review
    to: merge
```

The diff for "raise the cap to 4" is one line. The linter checks: every fan-out has exactly one `default: true`,
every back-edge has `cycle.cap`, every target exists.

### 2. CNCF Serverless Workflow

```yaml
document: { dsl: '1.0.0', namespace: factory, name: implement-review, version: '0.1.0' }
do:
  - init:
      set: { rounds: 0 }
  - implement:
      call: http                # start the implement run on the runner
      with: { method: post, endpoint: https://runner.example/implement }
  - countRound:
      set: { rounds: '${ .rounds + 1 }' }
  - automatedReview:
      call: http
      with: { method: post, endpoint: https://runner.example/review }
  - route:
      switch:
        - pass:
            when: '${ .verdict == "pass" }'
            then: humanReview
        - retry:
            when: '${ .verdict == "fail" and .rounds < 3 }'
            then: implement
        - default:
            then: handoff
  - humanReview:
      listen:
        to:
          one: { with: { type: com.github.pull_request_review.approved } }
      then: merge
  - handoff:
      emit:
        event: { with: { type: factory.handoff, source: factory } }
      then: end
  - merge:
      call: http
      with: { method: put, endpoint: https://api.github.com/repos/o/r/pulls/1/merge }
```

Data-flow details (`input` / `output` / `export`, which keep `rounds` alongside the review verdict) are omitted for brevity. The counter is ordinary workflow data; the cap is buried in an expression, so "raise the cap" is an expression diff.
The human step is "wait for an event", which fits "the run never waits for a human; re-entry through a tracker change".

### 3. Mermaid (generated view, for PR descriptions and docs)

````markdown
```mermaid
flowchart LR
  implement[implement<br/>run] --> review[automated review<br/>run]
  review -- pass --> human[human review<br/>human: always]
  review -- "fail (≤3)" --> implement
  review -. default .-> handoff[stop → human<br/>comment + label]
  human --> merge
```
````

Renders inline on GitHub. It carries no semantics, so it should be generated from the source of truth, never edited
by hand.

(BPMN would express this most natively, with an exclusive gateway whose `default` points to the handoff and a
`userTask` for human review, but the same ~15 nodes become ~80 lines of XML plus layout coordinates, so it is not shown.)

## What this means for us

Trade-offs, not a decision (the decision belongs to #53).

- **Fit vs. standard.** No standard expresses "a human stands at this gate unless …" or a counter on an Edge.
  An own schema fits 1:1; a standard needs conventions (metadata keys, naming) that are effectively our own schema
  embedded in someone else's.
- **Describe vs. execute.** If the file only describes, something we write must interpret it (or compile it to
  GitHub Actions / labels / a runtime). If it executes, we pick a runtime and its operational cost. The
  `software-factory` design re-enters through tracker changes, which looks more like "describe + event-driven
  triggers" than a long-running workflow engine.
- **Readability in PRs.** YAML (own, Serverless Workflow) and Mermaid diff well. BPMN XML does not. Code-first
  diffs are readable to developers but hide the graph's shape and make every graph change a code change.
- **Validation.** JSON Schema covers shape but not graph rules; we need a small linter either way (exactly one
  Default, every cycle capped, no dangling Edges, every gate condition decidable or "human"). CUE/Pkl can carry more
  of these rules, at the cost of a language reviewers must learn.
- **Diagram.** Generating Mermaid from the source gives GitHub-inline diagrams for free; the source should not be the
  diagram itself.
- **Exit cost.** Own YAML: we own the schema forever, but it is small and can be compiled to Serverless Workflow or
  BPMN later. Serverless Workflow: low lock-in at the file level, but runtimes for DSL 1.x are young. ASL, LangGraph,
  Temporal: high lock-in to a runtime or SDK.
- **A middle path seen in practice:** own minimal YAML as source of truth + JSON Schema/CUE + a linter + generated
  Mermaid, with the option to compile to a standard (Serverless Workflow or BPMN) if we ever adopt an engine.
