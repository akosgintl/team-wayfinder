# Workflow graph models for agent pipelines (LangGraph, BPMN, Temporal, CI DAGs)

Research for [#52](https://github.com/akosgintl/team-wayfinder/issues/52), input to [#53](https://github.com/akosgintl/team-wayfinder/issues/53). Context: the factory graph from [#44](https://github.com/akosgintl/team-wayfinder/issues/44). A **Task** is input gate → body → output gate. **Edges** are either one unconditional sequence or several conditional branches with exactly one **Default**. Cycles are allowed and capped by counters. Humans stand at gates. Open question: does the graph need fork/join?

Sources were read in December 2026. Quotes are verbatim. Anything not stated by a source is marked as **inference**.

**Source caveat (BPMN):** omg.org returned HTTP 403 (a Cloudflare challenge) for the BPMN 2.0.2 spec PDF, `formal/13-12-09`, <https://www.omg.org/spec/BPMN/2.0.2/PDF>, so the normative text could not be read. The BPMN section relies on the official docs of Camunda 8, a BPMN 2.0 engine. Those docs describe Camunda's implementation of the spec, not the spec itself. Check against the PDF before quoting BPMN as normative.

---

## 1. LangGraph

Sources: [Graph API](https://docs.langchain.com/oss/python/langgraph/graph-api), [Graph API control flow](https://docs.langchain.com/oss/python/langgraph/graph-api-control-flow), [Use the Graph API](https://docs.langchain.com/oss/python/langgraph/use-graph-api), [Interrupts](https://docs.langchain.com/oss/python/langgraph/interrupts), [Assistants](https://docs.langchain.com/langsmith/assistants).

- **Nodes and entry/exit checks.** Nodes are "sync or async functions that implement a step of the graph". They read shared state and return updates. `START` is "the virtual entry that delivers user input into the graph" and `END` "marks a terminal edge". There is no built-in input or output gate. A check is either code inside the node, or a conditional edge after it, or an `interrupt()` call inside it. Input and output *schemas* restrict which state keys go in and come out of the graph. That is data shaping, not a policy check.
- **Edges.**
  - *Sequence:* `add_edge("node_a", "node_b")` always routes.
  - *Conditional:* `add_conditional_edges(source, routing_fn, path_map?)`. The routing function returns the next node's name, or a list of names. An optional dict maps the function's return values to nodes.
  - *Default:* there is **no Default construct**. The "else" is whatever the routing function returns last. The docs don't say what happens when the return value is missing from the path map.
  - A node can also return `Command(goto=..., update=...)` "when a single step must both update state and choose what runs next".
- **Fork/join.**
  - *Fork:* a node with several outgoing edges runs its destinations "in parallel in the next super-step". `Send` runs "the same node once per item, each with its own input" when the number of items is known only at runtime (map-reduce).
  - *Join* is subtle. "Separate edges run `d` once per superstep in which any incoming branch completes", so the join node can run more than once. A list-form edge `add_edge(["b","c"], "d")` "runs `d` once, after all of the listed nodes have completed". However, if a listed node never runs (for example, a conditional edge skipped it), "`d` never runs" and no error is raised. `defer=True` "delays a node until all other pending tasks are completed" anywhere in the graph, which suits branches of unequal length.
  - Parallel writes to one state key need a reducer: "Add a reducer for any key that multiple nodes write".
  - *When it pays off:* the docs show it for map-reduce fan-out over a runtime list, and for independent branches whose results are merged by a reducer.
- **Cycles and limits.** Cyclic graphs are first-class: "Compose nodes and edges to build sequences, branches, and loops". "The usual pattern is a conditional edge that routes to END when a termination condition is met."
  - The global cap is `recursion_limit`, counted in *super-steps per run*, not per loop. It defaults to 10,007 from version 1.1.4 (10,000 in 1.0.6 to 1.1.3). It is set through config or `LANGGRAPH_DEFAULT_RECURSION_LIMIT`. Exceeding it raises `GraphRecursionError`.
  - `RemainingSteps` is a managed value. Use it to "route to a completion path before LangGraph raises `GraphRecursionError`". That makes it a graceful stop that runs a handoff path instead of crashing.
  - A per-loop counter, like our "implement ↔ review, cap 3", has to be a state key incremented by a node and tested in a conditional edge (**inference**: the docs don't show a per-edge counter primitive).
- **Human in the loop.**
  - `interrupt(payload)` inside a node pauses the run. It needs a checkpointer and a `thread_id`. You resume with `Command(resume=value)` on the same `thread_id`, and that value becomes the return value of `interrupt()`.
  - On resume, "the runtime restarts the entire node from the beginning". Side effects must therefore come after the interrupt or be idempotent.
  - Approve/reject pattern: resume with `True`/`False`, then route on the value.
  - Parallel interrupts are answered in one resume call that maps each interrupt ID to its value.
  - Static `interrupt_before`/`interrupt_after` exist, but the docs call them debugging tools and recommend `interrupt()` for HITL.
- **Definition and versioning.** The graph is Python or JS code, compiled with `.compile()`. Compilation checks that the graph has an entry from `START` and that every edge points at an existing node. The graph structure is versioned with that code (git). On LangSmith deployments, *assistants* are versioned configurations of a graph ("subsequent edits will automatically create new versions", with promote/rollback). That versions configuration, not graph structure.

## 2. BPMN 2.0 (via Camunda 8 docs; see the caveat above)

Sources: [Exclusive gateways](https://docs.camunda.io/docs/components/modeler/bpmn/exclusive-gateways/), [Parallel gateways](https://docs.camunda.io/docs/components/modeler/bpmn/parallel-gateways/), [Inclusive gateways](https://docs.camunda.io/docs/components/modeler/bpmn/inclusive-gateways/), [Multi-instance](https://docs.camunda.io/docs/components/modeler/bpmn/multi-instance/), [User tasks](https://docs.camunda.io/docs/components/modeler/bpmn/user-tasks/), [OMG BPMN page](https://www.omg.org/spec/BPMN/) (not readable).

- **Nodes and entry/exit checks.** Activities (tasks, sub-processes), events and gateways. Checks are not part of a task. They are separate **gateway** nodes placed before or after it, and boundary events (timers, errors) are attached to the activity. A User Task is "used to model work that needs to be done by a human". A Manual Task has no engine support.
- **Edges.** Sequence flows. Branching happens at gateways:
  - *Exclusive (XOR):* conditions are evaluated "in BPMN XML order" and the first match wins. The **default flow** is an explicit attribute of the gateway. "The default flow should not have a condition." "If no condition is fulfilled and the gateway has no default flow, an incident is created." This is the closest match to our "exactly one Default".
  - *Inclusive (OR):* "takes all sequence flows where the condition is fulfilled", and otherwise the default flow.
  - *Event-based:* the first event that arrives (a message or a timer) picks the path. This is how BPMN models "wait for the human, or time out".
- **Fork/join.**
  - *Parallel gateway:* "all flows are taken" when it forks. When it joins, "the process instance waits at the parallel gateway until each incoming sequence is taken".
  - An *inclusive* join waits for every flow that is still able to arrive. An *exclusive* join "has pass-through semantics and does not merge incoming concurrent flows".
  - *Multi-instance* activities run a body per collection item, either sequentially or in parallel, with a `completionCondition` that ends the rest early.
  - Explicit join gateways are what make BPMN fork/join well-defined. The price is extra node types, plus the classic risk that a parallel join waits forever behind an exclusive split (**inference**, a standard modeling pitfall rather than a quoted claim).
- **Cycles and limits.** Process graphs may loop back through gateways. The spec also defines Standard Loop Characteristics, which have a loop maximum and a loop condition (not verified here because the PDF was unreadable). Camunda documents multi-instance and suggests `for i in 1..n` for fixed counts. A cap is a modeled counter variable plus an exclusive gateway, or a loop maximum.
- **Human in the loop.** When execution reaches a user task, "The process instance stops at this point and waits until the user task instance is completed", and "When the user task instance is completed, the process instance continues". The engine persists the state while it waits. Assignee and candidate groups are attributes of the task. Timer boundary events model escalation.
- **Definition and versioning.** The process is an XML file (`.bpmn`), usually kept in git and deployed to the engine. Camunda's process-instance API addresses a definition by process ID plus `processDefinitionVersion`, and provides process-instance migration to a new definition. The docs read did not state explicitly the usual engine rule that "new deploy = new version, running instances stay on their version".

## 3. Temporal (durable workflows)

Sources: [Workflows](https://docs.temporal.io/workflows), [Workflow Definition](https://docs.temporal.io/workflow-definition), [Message passing (Python)](https://docs.temporal.io/develop/python/message-passing), [Versioning (Python)](https://docs.temporal.io/develop/python/versioning), [Continue-As-New](https://docs.temporal.io/workflow-execution/continue-as-new), [Python SDK README](https://github.com/temporalio/sdk-python).

- **Nodes and entry/exit checks.** There is **no explicit graph**: "a Workflow is a sequence of steps written in a general-purpose programming language". The steps are Activities, where side effects run and their results are recorded. Gates are plain `if` statements in workflow code, or Update *validators*, which can reject an incoming request before it is written to history.
- **Edges.** Sequence, conditional branches and defaults are ordinary control flow (`if/elif/else`). The `else` is the default, and the language enforces that one exists only if the author writes it.
- **Fork/join.** This is done with the SDK's concurrency primitives. In Python, an activity handle is "an `asyncio.Task`", and you should use `workflow.wait()` instead of `asyncio.wait()`. You fork by starting several activities and join by awaiting them all.
- **Cycles and limits.** Loops are plain code loops, and any counter is a local variable. There is no recursion limit. The practical cap is event history size: Continue-As-New lets you "checkpoint your Workflow's state and start a fresh Workflow" when history grows too large or when you need newer code.
- **Human in the loop.**
  - A **Signal** is "an asynchronous message sent to a running Workflow Execution to change its state and control its flow".
  - An **Update** is "a trackable synchronous request" that can return a result and be validated or rejected.
  - A **Query** reads state.
  - The canonical approval is `await workflow.wait_condition(lambda: self.approved_for_release)`, with a signal handler setting the flag. "A `timeout` can optionally be provided which will throw a `asyncio.TimeoutError` if reached."
  - Durability: workflows "can run—and keep running—for years". Resume is replay: "Temporal doesn't restore memory from a snapshot". The code re-runs against the recorded event history.
- **Definition and versioning.** The definition is code in your repo. Because of replay, changes to code with running executions need explicit versioning, otherwise deploying "is likely to cause a nondeterminism error". `workflow.patched()` "inserts a marker into the Event History" so that old and new executions take different branches, and `deprecate_patch()` retires the old branch. **Worker Versioning** (recommended) pins workflows to a code revision ("pin your Workflows to specific revisions, avoiding the need for patching").

## 4. CI DAGs: GitHub Actions and Argo Workflows

### GitHub Actions

Sources: [Workflow syntax](https://docs.github.com/en/actions/writing-workflows/workflow-syntax-for-github-actions), [Expressions](https://docs.github.com/en/actions/writing-workflows/choosing-what-your-workflow-does/evaluate-expressions-in-workflows-and-actions), [Managing environments](https://docs.github.com/en/actions/managing-workflow-runs-and-deployments/managing-deployments/managing-environments-for-deployment), [Deployments and environments reference](https://docs.github.com/en/actions/reference/workflows-and-actions/deployments-and-environments), [Re-running workflows](https://docs.github.com/en/actions/managing-workflow-runs-and-deployments/managing-workflow-runs/re-running-workflows-and-jobs).

- **Nodes and entry/exit checks.** Jobs. The entry check is `jobs.<id>.if`: a job whose condition fails is marked *skipped*. An environment with protection rules acts as an entry gate: "All deployment protection rules must pass before a job referencing the environment is sent to a runner." There is no exit check other than the job's success or failure status.
- **Edges.** `needs` lists jobs "that must complete successfully before this job will run". It is an AND-join over predecessors. Conditions sit on the *target* job (`if`), not on the edge. "A default status check of `success()` is applied unless you include one of these functions" (`always()`, `failure()`, `cancelled()`). So the implicit default is "continue on success". There is no XOR-with-default construct: you write complementary `if`s.
- **Fork/join.** Jobs "run in parallel by default", and `needs` serializes them, so fork/join is the *default* shape rather than an opt-in. "If a job fails or is skipped, all jobs that need it are skipped", unless the job uses `always()`. A matrix fans one job out to up to 256 runs. `fail-fast` (on by default) cancels the rest when one fails.
- **Cycles and limits.** A run is acyclic: `needs` only orders jobs within one run, and nothing in the syntax loops back. The docs read don't say how a circular `needs` is rejected. Retries happen *outside* the graph: a manual re-run uses "the same `GITHUB_SHA` … and `GITHUB_REF`" and is possible "up to 30 days after its initial run". Re-running a failed job also re-runs its dependents. A loop such as "implement ↔ review" would have to be modeled as a new run triggered by an event (**inference**).
- **Human in the loop.** Environment **required reviewers** gate a job: up to 6 people or teams, "Only one of the required reviewers needs to approve", and you can "prevent users from approving workflows runs that they triggered". A wait timer can be 1 to 43,200 minutes (30 days). The job sits waiting until approved.
- **Definition and versioning.** "You must store workflow files in the `.github/workflows` directory of your repository." The definition is versioned with the code, and a run uses the workflow file at the commit that triggered it. Protection rules live in repo settings, outside git.

### Argo Workflows

Sources: [DAG](https://argo-workflows.readthedocs.io/en/latest/walk-through/dag/), [Enhanced depends](https://argo-workflows.readthedocs.io/en/latest/enhanced-depends-logic/), [Conditionals](https://argo-workflows.readthedocs.io/en/latest/walk-through/conditionals/), [Recursion](https://argo-workflows.readthedocs.io/en/latest/walk-through/recursion/), [Suspending](https://argo-workflows.readthedocs.io/en/latest/walk-through/suspending/), [Intermediate inputs](https://argo-workflows.readthedocs.io/en/latest/intermediate-inputs/), [Workflow templates](https://argo-workflows.readthedocs.io/en/latest/workflow-templates/).

- **Nodes and entry/exit checks.** Templates (container, script, steps, dag, suspend). The entry check is `when:` (false → the task is *Skipped*) or `depends:` (false → *Omitted*).
- **Edges.** `dependencies: [B, C]`, or `depends` with boolean logic over task results: `"(task-2.Succeeded || task-2.Skipped) && !task-3.Failed"`. A bare task name means Succeeded, Skipped or Daemoned. An error path is expressed by depending on `.Failed`. There is **no explicit else or default**: you write complementary `when`/`depends` conditions.
- **Fork/join.** A DAG gives "maximum parallelism". In the diamond example, B and C run in parallel after A, and D waits for both. Fail-fast is the default ("no new tasks are scheduled"). `failFast: false` lets the other branches finish.
- **Cycles and limits.** A DAG is acyclic, but "Templates can recursively invoke each other!" A loop is a template calling itself under a `when`. The recursion page documents no depth limit, so the cap must be your own counter parameter (**inference**).
- **Human in the loop.** A `suspend` template pauses the workflow, and "a Workflow will not schedule any new steps until it is resumed" by `argo resume` or after a `duration`. **Intermediate parameters** let a human supply values at a suspend node in the UI, for example an approval choice `[YES, NO]` that is then available as `<node>.outputs.parameters.<name>` to later steps.
- **Definition and versioning.** YAML Kubernetes resources. A `WorkflowTemplate` "lives in your cluster" and "can be managed with GitOps by using Argo CD". The docs make no explicit versioning statement, so versioning is git plus whatever the cluster applies.

---

## Comparison at a glance

| | Node checks | Default branch | Fork/join | Cycles and cap | Human step | Definition lives in |
|---|---|---|---|---|---|---|
| LangGraph | code in node or conditional edge | none (routing fn decides) | fan-out edges / `Send`; join via list edge or `defer` | allowed; global `recursion_limit` (super-steps), `RemainingSteps` for graceful exit | `interrupt()` + `Command(resume)`; node re-runs | code (git); assistants version config |
| BPMN 2.0 | separate gateways, boundary events | explicit `default` flow on XOR/OR gateway; no default + no match = incident | parallel / inclusive gateways, multi-instance | allowed; modeled counter or loop maximum | User Task: instance waits until completed | `.bpmn` XML, deployed versions per definition |
| Temporal | `if` in code, Update validators | `else` | language concurrency (start N, await all) | plain loops; history size → Continue-As-New | Signal / Update + `wait_condition` (timeout) | code; patching or Worker Versioning |
| GitHub Actions | job `if`, environment protection rules | implicit `success()` | parallel by default; `needs` = AND-join; matrix | none inside a run; re-run / new run | required reviewers on environment | `.github/workflows` YAML at the triggering commit |
| Argo | `when`, `depends` | none (complementary conditions) | DAG, fail-fast | DAG acyclic; recursion through templates, no documented cap | `suspend` + intermediate parameters | YAML CRDs, GitOps |

## What this means for our graph

This section maps the findings onto Task / Gate / Edge / Default. It doesn't make the decision for #53.

- **Gates as part of the Task.** None of the five models puts entry and exit checks *inside* the node. BPMN uses separate gateway nodes and boundary events. GitHub Actions and Argo use a condition on the target (`if`, `when`, `depends`), which is closest to our input gate. LangGraph and Temporal leave checks to code. Our Task = input gate → body → output gate bundles what BPMN spreads over gateway + task + gateway. The closest "human at a gate" primitives are the GitHub environment (an approval before the job runs, with self-review prevention) and the BPMN User Task or LangGraph `interrupt()` (a pause until a human answers).
- **Exactly one Default.** Only BPMN has a first-class default flow, and its failure rule is instructive: no match and no default creates an *incident*, which is a stop for a human. Our rule "exactly one Default" removes that failure state by construction. GitHub Actions' implicit `success()` is a default of a different kind: a default *condition*, not a default *edge*. LangGraph, Temporal and Argo have no default and rely on the author.
- **Evaluation order.** BPMN evaluates conditions in document order, first match wins. If our conditional Edges can overlap, #53 needs either an order or a rule that conditions are mutually exclusive.
- **Cycles and counters.** Every cyclic model needs an explicit cap. LangGraph's `recursion_limit` is *global* (super-steps per run) and fails with an error. `RemainingSteps` is the pattern for a *graceful* exit to a completion path, which matches our "counter runs out → handoff artifact". Per-loop counters are user state everywhere: no model has a per-edge counter primitive. The CI DAGs ban cycles inside a run and loop by starting new runs. Because each of our Tasks is triggered by a visible handover, a cycle in our graph is, in practice, a sequence of separate runs, as in CI (**inference**). That puts the counter in durable tracker state (for example, a label or comment count) rather than in run memory.
- **Fork/join: when it pays off.** Fork/join earns its keep when independent work can run at the same time and be merged mechanically: map-reduce over a runtime list (LangGraph `Send`, BPMN multi-instance, a GH matrix), or parallel checks before one decision (CI jobs that `needs` all pass).
  - *Join cost:* every model needed a special rule for joins. LangGraph has three join variants, one of which silently never fires if a branch was skipped. In BPMN a parallel join can deadlock behind an XOR split. GitHub's `needs` skips dependents unless `always()`. Argo's fail-fast policy decides what happens to sibling branches.
  - *Options for #53* (not a recommendation): (a) no fork/join in the graph, with parallelism kept *inside* a Task's body (for example, several reviewers or checks inside "verify"), the way a GH matrix lives inside one job; (b) an AND-join on the input gate only ("wait for all incoming Edges"), like `needs`; (c) full fork/join with an explicit join rule for skipped branches.
- **Human steps and resume.** Every model persists state while it waits. LangGraph needs a checkpointer and `thread_id`, Temporal has its event history, BPMN engines persist, and GitHub and Argo keep the run object. Our gates resume from the tracker or git-host handover, so the tracker is our checkpointer (**inference**). LangGraph's "node re-runs from the beginning on resume" and Temporal's replay both argue for idempotent Task bodies.
- **Where the graph lives and versioning.** Every model keeps the definition in the repo or in a deployable artifact, never only in a UI. GitHub Actions is closest to our rule that "any change to a Task, Edge or gate condition is a reviewed PR": the definition is in-repo YAML, read at the triggering commit. GitHub also shows the split we already have: approvers live in repo settings and not in git, so gate *policy* versioned in git is stricter than GitHub's own model. Temporal and BPMN surface a question we haven't asked: **what happens to an item mid-flight when the graph changes?** Options are: pin each item to the graph version it started on (Temporal Worker Versioning, BPMN definition versions), or migrate it (Temporal patching, BPMN instance migration). Since our Tasks are triggered per handover, "read the graph at trigger time" (the GH model) is the simplest consistent choice (**inference**).
