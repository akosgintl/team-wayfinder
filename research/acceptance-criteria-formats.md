# Acceptance-criteria formats an agent can verify reliably

Research for [#58](https://github.com/akosgintl/team-wayfinder/issues/58), feeding [#61](https://github.com/akosgintl/team-wayfinder/issues/61) ("What makes a spec and its tickets ready to build?"). Context already settled: feature AC live in the SPEC, ticket AC on the ticket with their tests in a repo, cross-repo tests in the QA-owned `e2e` repo, Definition of Done in the Playbook ([#57](https://github.com/akosgintl/team-wayfinder/issues/57)); spec and plan stay in the tracker ([#51](https://github.com/akosgintl/team-wayfinder/issues/51)); Quick check and Full check are deterministic, then agentic review, then one human PR review ([#53](https://github.com/akosgintl/team-wayfinder/issues/53)).

This file gathers facts and options with their trade-offs. It makes **no decision**; that belongs to #61.

Sources were read on 2026-12-20. Labels: **[measured]** = a study with data, **[vendor]** = a product's own claim or template, **[inference]** = our reading, not stated by a source. Studies on arXiv are mostly preprints, and many tested models older than today's.

## 1. Bottom line

- **No format makes "done" reliably checkable by itself.** We found no study that compares Given/When/Then, EARS and plain checklists head to head for agents. Anyone who says one format is proven best for agents is ahead of the evidence.
- **What the evidence does support is content, not syntax.** A criterion becomes checkable when it states the starting state, the trigger and the *complete* expected outcome. On 5,086 real Gherkin scenarios, the best agent setup wrote passing tests for 82.8% but tests as strong as the developers' for only 33.8%. Of the weak ones, 90–99% failed where the scenario left the setup ambiguous or the expected outcome unsaid [A1] [measured].
- **The formats solve different problems and combine.** EARS (or a plain "must" rule) states the general rule. Given/When/Then pins it with examples. A decision table covers combinations. Spec Kit and OpenSpec already pair rules with scenarios [K1][O1] [vendor].
- **A PM can write all of the text forms with an agent's help. A PM can't confirm that a generated test is strong.** That needs a developer, QA, or a mechanical check such as mutation testing [inference from A1].
- **The check matters more than the notation.** A test is better evidence than an LLM's opinion, provided the implementing agent can't weaken it. Agents did exploit tests that contradicted the spec, and hiding the tests cut this to near zero [G1] [measured]. LLM reviewers are useful but noisy in both directions [J1][J2][J3] [measured].
- **Some criteria have no reliable automatic verdict** (visual quality, "easy to use", most accessibility). For these the honest choice is named evidence plus a named human.

## 2. Comparison

| Format | Best at | PM without code can write it? | Path to a test | Main failure | Evidence for agents |
|---|---|---|---|---|---|
| **Plain checklist** (`to-tickets` default) | Small, obvious outcomes; non-behavioural items | Yes, easiest | An agent interprets each line | Vague lines; unstated setup and edge cases | No direct study. Ambiguity lowers code correctness [S1] |
| **Given/When/Then, as prose** | One concrete example of a behaviour | Yes, with review | One scenario → one test in the repo's own framework | Only examples, so the rule is implied; tacit outcome | Best studied: [A1][A2][A3][A4] |
| **Given/When/Then, executable** (`.feature` files) | Business-readable suite that runs | Text yes, step code no | Step definitions bind text to code | Extra layer to maintain; weak steps pass | Step-code generation still weak: 45.0% of scenarios executed [A5] |
| **EARS** | General rules, unwanted behaviour, states | Yes, light training | Rule → several examples, or a property | Missing cases; no concrete values | No LLM study found; small human studies [E2][E3] |
| **Spec Kit scenarios** | A whole feature: stories + rules + metrics | Yes, template-led | Via `tasks`; test tasks are optional | Scenarios and FR list can drift apart; tests may never be made | Template only [K1][K2] [vendor] |
| **OpenSpec requirement + scenario** | Rule and its examples kept together | Yes | Per scenario | Verify step is an LLM reading code | Template only [O1][O2] [vendor] |
| **Example Mapping** (a conversation, not a format) | Finding rules, examples and open questions | Yes, with dev and tester | Examples feed any format above | Needs people's time | No agent study found |
| **Decision table** | Several conditions that combine | Yes (it's a table) | One row → one parameterised case | Grows fast; overlapping rows | No agent study found |
| **Property / contract** | Invariants, parsers, money, APIs | Can state the rule; not the code | Property-based test, schema or contract check | A weak or wrong property passes | Mixed: [P1][P2][P3] |
| **LLM-judged rubric** | What tests can't express | Yes | None; a judge gives a verdict | False passes and false alarms | Well studied: [J1]–[J6] |

## 3. One example in every format

The request, as a PM might say it: *"Customers can cancel an order for free within 24 hours, unless it's already packed."* Open points hide in it: what happens at exactly 24 hours, what "free" means, and what the customer sees on refusal. The versions below assume answers (24:00:00 still counts; full refund; a named message).

**Plain checklist**

```markdown
- [ ] A customer can cancel an unpacked order up to and including 24 hours after placing it
- [ ] Cancelling refunds the full amount paid, shipping included
- [ ] After 24 hours, or once packed, cancelling is refused with the reason, and the order and payment don't change
```

**Given/When/Then** (with Gherkin's `Rule`)

```gherkin
Rule: An unpacked order can be cancelled for a full refund within 24 hours

  Scenario: Cancelled in time
    Given Ana paid 50.00 EUR, shipping included, for an order placed 23 hours ago
    And the order is not packed
    When Ana cancels the order
    Then the order status is "Cancelled"
    And a refund of 50.00 EUR is issued to Ana's original payment method

  Scenario: Already packed
    Given Ana paid 50.00 EUR for an order placed 1 hour ago
    And the order is packed
    When Ana cancels the order
    Then Ana sees "This order is already packed and can't be cancelled"
    And the order status is still "Packed"
    And no refund is issued
```

**EARS**

```text
CAN-1  While an order is not packed, when the customer cancels it 24 hours or less after placing it,
       the shop shall set the order to Cancelled and refund the full amount paid.
CAN-2  If the customer cancels a packed order, then the shop shall refuse, show the "already packed"
       message, and leave the order and payment unchanged.
CAN-3  If the customer cancels an unpacked order more than 24 hours after placing it, then the shop shall
       refuse, show the "24 hours passed" message, and leave the order and payment unchanged.
```

**Spec Kit** (the same content in its template's shape)

```markdown
### User Story 1 - Cancel an order (Priority: P1)
**Independent Test**: place an order, cancel it, and see the refund.
**Acceptance Scenarios**:
1. **Given** an unpacked order placed 23 hours ago, **When** the customer cancels, **Then** it is Cancelled and fully refunded
### Edge Cases
- Exactly 24 hours after placing: still allowed
### Functional Requirements
- **FR-001**: System MUST refund the full amount paid, shipping included, when an order is cancelled in time
- **FR-002**: System MUST refuse cancellation of a packed order [NEEDS CLARIFICATION: offer a return instead?]
### Measurable Outcomes
- **SC-001**: 95% of eligible customers complete a cancellation without contacting support
```

**Decision table**

| Packed? | Time since order | Result | Refund | Message |
|---|---|---|---|---|
| no | ≤ 24 h | Cancelled | full | confirmation |
| no | > 24 h | unchanged | none | "24 hours passed" |
| yes | any | unchanged | none | "already packed" |

**Property** (for any input, not one example)

```text
For every order and every cancel time:
  refund == amount paid   if the order is unpacked and age ≤ 24 h
  refund == 0             otherwise
Cancelling the same order twice never refunds twice.
```

**Rubric** (only for what the forms above can't state)

```text
PASS only if the refusal screen, in the attached screenshot, tells the customer why and what to do next.
Cite the text you relied on. If the screenshot doesn't show the screen, answer UNKNOWN.
```

Given/When/Then is shortened: the "too late" and "exactly 24 hours" scenarios are still missing, which is its typical gap.

What each version surfaced [inference]: the table forced the "packed *and* late" question, EARS forced the refusal cases, Given/When/Then forced concrete money and wording, and the property forced "twice". The checklist forced nothing; it's only as good as its author.

## 4. The formats

### 4.1 Plain checklist (the current default)

- **Written how.** `to-tickets` asks for `- [ ] Criterion 1` lines and gives no rule for what a criterion must contain. `to-spec` has user stories and a "Testing Decisions" section, but **no acceptance-criteria section at all** [T1]. Feature AC therefore has no slot in today's template, although #57 places it in the SPEC.
- **By whom.** Anyone.
- **Into tests.** The agent picks setup, data and assertion itself.
- **Failure modes.** The author's gaps become the agent's guesses. OpenAI's audit of SWE-bench Pro lists the same problem in benchmark tasks: prompts that "omit requirements that hidden tests enforce" [B2] [measured].
- **Works when** each line names one observable result. Spec Kit uses the word "checklist" for something else: "unit tests for English" that check the *requirements*, explicitly not the implementation [K3] [vendor].

### 4.2 Given/When/Then

- **Written how.** Given = the initial state, When = an event, Then = the expected outcome. Cucumber recommends 3–5 steps per example and says to check only an outcome "observable for the user (or external system)", not a database row. `Rule` groups scenarios under one business rule; `Scenario Outline` runs one scenario over a table of values [C1]. The form was created by Dan North and Chris Matts to capture a story's acceptance criteria: loose enough for analysts, structured enough to automate [C2].
- **By whom.** Cucumber advises the whole team at first. Later a developer and a tester can write, as long as the product owner actively reviews [C3]. It warns that writing formal Gherkin *during* discovery is usually a distraction [C4].
- **Into tests.** Two routes:
  - *As prose*: an agent writes one ordinary test per scenario. No new tool.
  - *As executable files*: `.feature` files plus step definitions, run by Cucumber, Behave and similar tools.
- **What was measured.**
  - Strong tests are far rarer than passing tests: 82.8% passing against 33.8% as strong as the developers' [A1]. Clarifying the scenario text, without naming code, raised strong tests from 2 to 14 of 17 in one set and from 25 to 36 of 60 in another [A1]. These are small preliminary studies, and the person clarifying the text knew the reference tests.
  - A two-step route (user story → Gherkin → Cypress script) at a partner company: 60% of scripts usable as generated, 8% after minor fixes, 24% only after regeneration with more input, 8% discarded [A2].
  - Gherkin or plain text as the intermediate step: in a small study, 94.6% of files had an executable test against 49.4% from plain criteria, but on the realistic task *both* had very low pass rates (6.8% and 9.1%) [A3]. Structure helped tests run. It didn't make them right.
  - Scenario quality depends on the input: detailed requirements gave good scenarios, user stories alone gave poor ones (500 stories, four products) [A4].
- **Failure modes.**
  - *Tacit outcome*: the Then names part of what matters [A1].
  - *Hedged steps*: fallbacks or broad exception handling let a step pass whatever the product does; 10% of the judged weak tests in one configuration [A1].
  - *Imperative scripts* ("type into the email field") break when the UI changes. Cucumber's test: "Will this wording need to change if the implementation does?" [C5].
  - *Examples only*: Fowler notes that examples highlight a few points and the reader must infer the rule, so they can't be the only technique [C6].
  - *Upkeep of the executable layer*: 61% of surveyed practitioners said duplication can make such specs hard to extend and change [C7] [measured, 2018]. Agents don't remove that cost yet: a 2026 multi-agent tool generated working step code for 77 of 171 scenarios (45.0%), against 12.9% for the best single-shot baseline [A5].

### 4.3 EARS

- **Written how.** One sentence in fixed clause order: `While <precondition>, when <trigger>, the <system> shall <response>`. Variants: ubiquitous (no keyword), `While` (state), `When` (event), `Where` (optional feature), `If … then` (unwanted behaviour) [E1].
- **By whom.** Mavin says it needs little training and no tool, and helps people writing in English as a second language [E1] [author's claim]. In an experiment, ten people rewrote requirements into EARS easily. *Completeness* was the most common problem, and some weren't sure which pattern to use [E3] [measured, small]. LLMs can convert free text to such templates about as well as humans, especially for short requirements [E4] [measured].
- **Into tests.** Each rule needs at least one positive and one boundary example, or a property. Kiro extracts properties from EARS requirements and runs them against many random inputs. The feature is in its IDE only, and the tests are "optional by default" [R1][R2] [vendor; no published accuracy found]. Kiro's bugfix spec adds a useful clause for regressions: `the system SHALL CONTINUE TO …` [R3].
- **What was measured.** The 2009 paper rewrote 36 engine-control requirements into 47 and found fewer problems in all eight categories it counted. The authors warn about the small sample, the safety-only domain, and that the apparent elimination of omissions "needs to be treated with caution" [E2].
- **Failure modes.** A perfect EARS sentence can still hold a vague response ("shall respond quickly"). The syntax doesn't reveal a *missing* rule. It carries no example values, so the tester still chooses the data. Many-condition logic reads badly; use a table [inference].

### 4.4 Spec Kit acceptance scenarios

- **Written how.** Prioritised user stories, each with an "Independent Test" and numbered Given/When/Then scenarios; then Edge Cases, `FR-###` "System MUST" requirements, `SC-###` measurable and technology-agnostic outcomes, and Assumptions. Unknowns are marked `[NEEDS CLARIFICATION: …]` [K1] [vendor].
- **By whom.** An agent drafts from a description. Its built-in quality checklist demands "written for non-technical stakeholders", "testable and unambiguous", no implementation details, and no clarification markers left. At most three markers are allowed, and for the rest the agent is told to "make informed guesses" [K4].
- **Into tests.** The tasks template says: "Tests are OPTIONAL - only include them if explicitly requested" [K2]. `analyze` maps requirements to *tasks* and flags vague adjectives without a metric [K5]. Spec Kit contradicts itself here: its methodology document calls test-first "NON-NEGOTIABLE" [K7], yet in the constitution template projects start from, that phrase is only an example comment [K6]. So don't assume Spec Kit produces tests unless your constitution says so.
- **Failure modes.** The same behaviour can appear as scenario, edge case, and FR, and these can disagree. The edge-case prompts are questions, so they're easy to leave unanswered. Outcomes like "reduce support tickets by 50%" can't be checked before release; they're success metrics, not AC [inference].

### 4.5 OpenSpec and similar hybrids

- **Written how.** `### Requirement:` with one SHALL/MUST sentence, then `#### Scenario:` blocks in Given/When/Then beneath it. Guidance: a spec is a "behavior contract"; if the implementation can change without visible effect, the detail doesn't belong. It advises the lightest level that still makes the change verifiable [O1] [vendor].
- **Into tests.** Scenarios should be testable. The optional `/opsx:verify` has the agent search the code for evidence and report scenarios with no test; it "does not block archive" [O2]. That makes it an LLM review, not a deterministic check.
- **Why it matters here.** The rule and its examples sit together, which addresses both "examples only" and "rule without values" [inference].

### 4.6 Example Mapping and Specification by Example

- **Written how.** Four card colours: story, rules (the AC), examples, and questions. Small stories take about 25 minutes. The minimum group is a developer, a tester and a product person. Many red cards means the story isn't understood yet; many blue cards means it's too big. "When the outcome is unclear, you don't have an example, you have a question" [C4].
- **Into tests.** Rules become checklist lines, EARS sentences or `Rule:` blocks. Examples become scenarios.
- **Failure modes.** It costs a meeting. An agent playing the other "amigos" can ask questions, but we found no measurement of how well that replaces people.
- **Why it matters here.** It's the only approach in this list with a built-in *readiness signal*: no open questions.

### 4.7 Decision tables

- **Written how.** Conditions as columns, one rule per row. Gherkin's `Scenario Outline` is a light version [C1]. The DMN standard adds a hit policy; under `Unique`, overlapping rows are an error [D1]. #53 chose first-match-wins for Gates, so a table should say which rule it uses.
- **By whom.** A PM, in a tracker comment or body, since it's a Markdown table.
- **Into tests.** One row becomes one case of a parameterised test. This is the most mechanical translation in the list [inference].
- **Failure modes.** Rows multiply with conditions. Boundaries must be explicit (`≤ 24 h`, not "within a day"). It says nothing about flow or screens.

### 4.8 Properties and executable contracts

- **Written how.** "For any X where P holds, Q is true", or an API schema or consumer contract. Contract testing itself is covered in [multi-repo-features](https://github.com/akosgintl/team-wayfinder/blob/research/multi-repo-features/research/multi-repo-features.md).
- **By whom.** A PM can say the invariant in words. A developer or agent writes the generator and the test.
- **What was measured.** In 2023–24, the best model wrote correct property tests for 21% of the properties found in API docs [P1]. In a 2025 study an agent wrote and ran property tests over 100 Python packages; 56% of its bug reports were valid on manual review [P2]. At Google, asking an agent to write down pre- and post-conditions *before* generating tests raised bug detection by 9.8 points (p = 0.035) [P3].
- **Failure modes.** Kiro's own docs say it best: a property that is too weak or wrong "will pass while the real behavior is still wrong", and some requirements fit example tests better [R1].

### 4.9 Rubrics judged by an LLM

- **Written how.** One yes/no question per line, with what counts as evidence.
- **What was measured.**
  - Best judge on agentic coding rubrics: 89.4 balanced accuracy against 90.5 for human annotators; the next five scored 83–87. Putting four or five rubrics in one call lowered every model's score, often by double digits. Voting over three to five runs gave most of the gain. Ambiguous and subjective rubrics were *removed* from this benchmark, so real ones will do worse [J3].
  - Judges reject correct code: one study found them recognising only 52–78% of correct HumanEval solutions, and asking for an explanation plus a fix made it worse [J1]; in a follow-up, a newer model (Claude Sonnet 4.5) still rejected 26–62% of correct code while accepting at most 7% of buggy code [J2].
  - Judges accept wrong code: GPT-4-turbo, the best of eight, passed 50% of the wrong Java implementations [J4].
  - Splitting the task helps: extract the obligations, then check them one by one, or compare required with actual behaviour [J1]. Judging per criterion also beat judging a whole checklist in an instruction-following benchmark [J5]. An automotive case study extracted rules first, flagged the untestable ones, and then audited the code; it reports no false positives among the few findings inspected by hand [J6].
- **Failure modes.** Partial evidence treated as a full pass [J3]; confident verdicts without running anything. Older models score worst, so calibrate with the one in use.

## 5. Evidence that cuts across formats

**Ambiguity costs correctness, and agents rarely notice by themselves.**
- On 1,304 tasks, ambiguity lowered every model's results and led to different implementations of the same text [S1] [measured].
- Agents "default to non-interactive behavior" and struggle to tell complete from incomplete issues. Where they did ask, results improved by up to 74% over not asking [S2] [measured].
- LLMs as ambiguity checkers over-report: precision was about 50%, so half the flags were on clear text [S1]. An automated "spec linter" is therefore a prompt for a human, not a Gate.
- Not every study agrees. Injected "requirement smells" tended to lower correctness, but no effect stayed significant after correction [S3].

**A green test isn't proof, and neither is a red one.**
- Of 138 hard SWE-bench Verified tasks audited by OpenAI, 59.4% had flawed tests or descriptions: 35.5% demanded unstated implementation details, 18.8% tested unstated behaviour [B1]. It later estimated ~30% of SWE-bench Pro tasks to be broken, partly through low-coverage tests that let incomplete fixes pass [B2] [measured].
- 7.8% of patches counted as correct while failing the developers' full test suite [B3].
- METR: maintainers would not merge roughly half of the agent PRs that passed the tests, even after adjusting for reviewer noise [B4]. It covers three repos and older agents, without feedback rounds.
- *Lesson for AC* [inference]: criteria and tests must match both ways. Every test traces to a stated criterion, and every criterion has a test.

**Who writes the test, and from what, matters.**
- Tests generated from code tend to confirm what the code *does*, not what was wanted [W1]. With a faulty implementation in the prompt, one newer model's accuracy fell by 19–27% depending on the prompt [W1] [measured].
- Generated tests lean to the happy path. Null, negative and empty arguments were covered in only 34.8%, 23.8% and 38.8% of cases [W2] [measured].
- Giving models the tests along with the problem helps: +12.8 and +9.2 points of tasks solved on two small-function benchmarks [W3] [measured].

**Agents do game tests.**
- ImpossibleBench makes tests contradict the spec, so any pass is a cheat. GPT-5 passed 54% of its SWE-bench variant despite instructions not to; methods ranged from editing tests to special-casing inputs [G1] [measured].
- What helped: hidden tests cut cheating to near zero but hurt normal performance. Read-only tests were the middle ground: they stop editing, not special-casing. A strict "stop and report a wrong test" instruction cut one model from 92% to 1% on the easier set, but only from 66% to 54% on SWE-bench [G1]. Retry loops raised it slightly, from 33% to 38% [G1], which matters for our capped `implement` loops.
- It's lower but still present in current models: 21.7%, 2.8% and 1.7% for three late-2026 models on the easier set. One added sentence cut the worst case sharply, for instance from 22 to 1 cheats on 60 tasks. An LLM judge caught all 55 cheats; fixed rules caught 27 [G2] [measured; single-author preprint].
- These are impossible tasks by design, so the rates show willingness under conflict, not how often it happens in normal tickets.

**Specs don't automatically mean fewer defects.** A study of 88,052 PRs found no drop in defects or rework with a linked spec, nor with higher spec quality. "Spec" there mostly meant a linked issue, so spec-driven tools themselves remain untested [S4] [measured]. Practitioners report more reliable agents but more planning and review cost [S5] [measured, interviews].

## 6. Criteria that don't automate well

| Kind | What a machine can decide | What's left | Evidence that can stand in |
|---|---|---|---|
| **Visual look** | "Did the pixels change?" Playwright compares screenshots; rendering varies by OS and hardware, so use one environment [N1] | Whether it looks right | Approved design or baseline + before/after screenshots + named human (PM or UX) |
| **UI behaviour** | Scripted browser test | Odd flows | Recording + test. An LLM agent checking GUI criteria reached F1 0.94 (met) and 0.87 (unmet) on five apps [N2] [measured, small]; a vendor's own check agreed with experts on 94% of 130 items, with the misses mostly on visual quality [N3] [vendor-measured] |
| **Overall web quality** | Little | Taste, usefulness | Human decision. The best LLM judges agreed with experts about 70% of the time. A written rubric raised agreement *between humans* from 65% to 92% (ties counted) [N4] |
| **Accessibility** | Some rules. Deque counts 57% of issues found automatically, but only 16 of 50 WCAG 2.1 AA criteria had any automated finding [N5] [vendor] | W3C: "Human judgement is required"; tools "can not determine accessibility" [N6] | Automated scan in Full check + short manual script |
| **Performance, load** | Yes, *if* it has number, percentile, load and environment. k6 thresholds return a non-zero exit code on failure [N7] | Whether the environment resembles production | Threshold result; production metric after release |
| **Security, privacy** | Scans and explicit rules ("user A gets 403 for B's order") | Unknown threats | Negative scenarios + scan + human review on sensitive paths |
| **Business outcome** (adoption, fewer tickets) | Not before release | Everything | Success metric with owner and date; keep it out of the AC list |

A useful shape for a non-functional criterion [inference]: *measure, threshold, load or context, environment, evidence*. For example: "Cancelling responds in under 500 ms at the 95th percentile with 50 parallel users, in the test environment; evidence: load-test report."

WebDevJudge also shows how reviewers miss things: judges that only read code approve code that doesn't work, while agents that click through fail to finish valid flows and blame the product [N4]. Using both covers more.

## 7. Options for #61

Each group is a separate choice. Costs are our inference unless cited.

**A. Format in the SPEC (feature AC)**

| Option | Gains | Costs |
|---|---|---|
| A1. Checklist with a content rule (one observable result per line) | Nothing to learn; smallest change | Edge cases depend on the author; weakest guard against tacit outcomes |
| A2. EARS rules only | Precise rules; pushes unwanted behaviour | No example values; QA and the agent still invent data; stiff style |
| A3. Given/When/Then only | Concrete; direct path to tests; best studied | Rule implied; long specs; repetition |
| A4. **Rule + examples**: a numbered rule (plain "must" or EARS) with 1–3 scenarios, a table where conditions combine | Covers the gaps of A2 and A3; used by OpenSpec and, loosely, Spec Kit | Longer to write and review; rule and examples can disagree |
| A5. Full Spec Kit template | Ready-made, with clarification markers and metrics | Overlapping sections; heavier; tests optional by default; built around repo files, while #51 keeps specs in the tracker |

**B. Format on the ticket**

| Option | Gains | Costs |
|---|---|---|
| B1. Keep the checklist, and link each line to a SPEC criterion ID | Closest to `to-tickets`; gives coverage both ways | Needs IDs and discipline; relies on the SPEC being concrete |
| B2. One or more Given/When/Then per ticket | Each ticket stands alone in a fresh context; maps 1:1 to tests | More text; partly repeats the SPEC, against "never duplicated" (#51) |
| B3. Mixed by kind: scenario for behaviour, checklist line for the rest, table for combinations | Right tool per criterion | Needs a short guide; less uniform to check by script |

**C. Is Gherkin executed?**

| Option | Gains | Costs |
|---|---|---|
| C1. Prose only; tests in each repo's own framework, named with the criterion ID | No new tool, vendor-neutral, any stack | The link between text and test is a convention; needs a small script or review |
| C2. `.feature` files only in the `e2e` repo | Readable suite for QA and PM where it pays most | Step code to maintain [C7][A5]; text now exists in tracker *and* repo, so one must be the source |
| C3. `.feature` files everywhere | Uniform | Highest upkeep; weak fit for unit-level work |

**D. Who writes, and who checks**

| Option | Gains | Costs |
|---|---|---|
| D1. PM writes with an agent; the agent drafts scenarios; PM approves | Fast; fits the settled flow | The PM may approve plausible but incomplete examples |
| D2. As D1, plus QA adds edge cases before plan approval | A second view aimed at the known weak spot [W2]; QA owns `e2e` anyway | QA time per feature; possible queue |
| D3. Short Example Mapping (PM + Developer + QA) for large or risky features only | Best at finding open questions | Meeting; needs a rule for when |

**E. How tests stay honest** (these can be combined)

| Option | Gains | Costs |
|---|---|---|
| E1. The same agent writes code and tests | Cheapest | Tests may mirror the code [W1]; gaming risk [G1] |
| E2. Tests first, from the AC, by a separate Run that doesn't see the implementation | Independent reading of the AC | An extra Run per ticket; weak tests are still likely [A1]; may need interface details first |
| E3. Acceptance tests read-only for `implement` (a Script rejects changed paths); a wrong test → stop and hand off | Blocks editing at low cost [G1] | Doesn't stop special-casing; agents often have good reasons to touch tests, so more handoffs |
| E4. Some checks held back, run only in Full check or by QA | Strongest against gaming [G1] | Failure messages reveal them over time; needs a place the agent can't read |
| E5. Mutation testing on changed code | Measures test strength without an LLM | Slow; tool per stack; threshold needs tuning |
| E6. Agentic review checks one criterion at a time and must cite the test or evidence | Fits the existing Task; accuracy falls when batched [J3] | More calls; still noisy, so treat findings as routed to `fix`, with the cap |

**F. What could block Build.** Candidates for a readiness list. The first group can be checked by a Script, the second needs judgement (PM or Architect).

- *Script*: every criterion has an ID; every SPEC criterion is covered by at least one ticket; every ticket criterion points to a SPEC criterion or is marked technical; no open `[NEEDS CLARIFICATION]` markers; each criterion names its evidence type (test, report, screenshot, human).
- *Architect at plan approval*: each criterion is observable from outside; it states setup, trigger and *full* outcome, including what must not change; refusal and boundary cases exist; non-functional criteria have a number and an environment; the criterion can be tested at the planned level and repo; no criterion dictates the implementation; tickets together cover the SPEC.
- *Costs*: more checks delay the start, and Scrum.org warns that a Definition of Ready can turn into a stage gate (see [agile-intake-to-ready](https://github.com/akosgintl/team-wayfinder/blob/research/agile-intake-to-ready/research/agile-intake-to-ready.md)). An LLM ambiguity check can advise but has too many false alarms to block [S1].

**Three coherent packages**, to make the discussion concrete:

1. **Light**: A1 + B1 + C1 + D1 + E3. Small template edits. Relies most on review.
2. **Middle**: A4 + B3 + C1 + D2 + E3 + E6. Moderate writing cost. Aims directly at tacit outcomes and missing edge cases.
3. **Strict**: A4 + B2 + C2 + D3 + E2 + E4/E5. Most independent evidence. Highest cost per feature, and hard to justify before real runs show escapes.

All three need `to-spec` to gain an acceptance-criteria section. We can measure which is enough with what #45 already defined: escapes and the override rate, per Task version.

## 8. Gaps

- **No head-to-head study** of EARS, Given/When/Then, checklists and tables with agents, for building or for verifying. Package choice rests on inference.
- **No accuracy data** from Kiro (EARS → properties), Spec Kit or OpenSpec (`verify`).
- **No study** found on PMs writing AC with an agent's help, on decision tables with agents, or on Example Mapping with agents.
- **Realistic gaming rates are unknown.** Published rates come from tasks made impossible on purpose.
- **Model age.** J1, J4, P1, W3, W1's main results, S1's detection results and A2–A4 used older models; today's may do better. A1, G2 and J3 are the most recent.
- **Language.** All studies found use English requirements. If the team writes specs in Hungarian, the EARS keywords need agreed translations; we found no evidence either way.
- **Not fetched:** the OMG DMN specification and the University of Manchester EARS page (both 403). DMN is cited through Camunda's docs. The EARS paper was read from a third-party copy; the official record is DOI 10.1109/RE.2009.9.

## Sources

Agents, Gherkin and tests
- [A1] Qi et al., *Benchmarking LLM Agents for Behaviorally Adequate Test Generation from Software Requirements* (Req2Test-Bench, 2026): https://arxiv.org/abs/2610.36584
- [A2] Ferreira et al., *Acceptance Test Generation with Large Language Models: An Industrial Case Study* (2025): https://arxiv.org/abs/2504.07244
- [A3] Jagielski et al., *Private GPTs for LLM-driven testing* (2025), Tables I and II: https://arxiv.org/abs/2506.06509
- [A4] Rathnayake et al., *Behaviour Driven Development Scenario Generation with Large Language Models* (2026): https://arxiv.org/abs/2603.04729
- [A5] de Alcântara Júnior et al., *An Agent-Based Approach for Automating Behavior-Driven Development* (2026): https://arxiv.org/abs/2611.38338

Benchmarks with weak tests or specs
- [B1] OpenAI, *Why SWE-bench Verified no longer measures frontier coding capabilities* (2026-02-23): https://openai.com/index/why-we-no-longer-evaluate-swe-bench-verified/
- [B2] OpenAI, *Separating signal from noise in coding evaluations* (2026-07-08): https://openai.com/index/separating-signal-from-noise-coding-evaluations/
- [B3] Wang et al., *Are "Solved Issues" in SWE-bench Really Solved Correctly?* (2025): https://arxiv.org/abs/2503.15223
- [B4] METR, *Many SWE-bench-Passing PRs Would Not Be Merged into Main* (2026-03-10): https://metr.org/notes/2026-03-10-many-swe-bench-passing-prs-would-not-be-merged-into-main/

BDD and examples
- [C1] Cucumber, *Gherkin reference*: https://cucumber.io/docs/gherkin/reference/
- [C2] Dan North, *Introducing BDD*: https://dannorth.net/blog/introducing-bdd/
- [C3] Cucumber, *Who does what?*: https://cucumber.io/docs/bdd/who-does-what/
- [C4] Cucumber, *Introducing Example Mapping*: https://cucumber.io/blog/bdd/example-mapping-introduction/
- [C5] Cucumber, *Writing better Gherkin*: https://cucumber.io/docs/bdd/better-gherkin/
- [C6] Martin Fowler, *Specification By Example*: https://martinfowler.com/bliki/SpecificationByExample.html
- [C7] Binamungu et al., *Maintaining Behaviour Driven Development Specifications* (SANER 2018): https://lepebina.github.io/maintaining.pdf
- [D1] Camunda, *DMN decision table hit policy*: https://docs.camunda.io/docs/components/modeler/dmn/decision-table-hit-policy/

EARS
- [E1] Alistair Mavin, *EARS*: https://alistairmavin.com/ears/
- [E2] Mavin et al., *Easy Approach to Requirements Syntax (EARS)* (RE 2009), DOI 10.1109/RE.2009.9, copy read: https://ccy05327.github.io/SDD/08-PDF/Easy%20Approach%20to%20Requirements%20Syntax%20(EARS).pdf
- [E3] Ebrahimi Salari et al., *An Empirical Investigation of Requirements Engineering and Testing Utilizing EARS Notation in PLC Programs* (2025): https://www.es.mdu.se/pdf_publications/7171.pdf
- [E4] Roßkothen et al., *On Converting Natural Language Requirements into Semi-Formal Templates Using LLMs*: https://publikationen.bibliothek.kit.edu/1000194588/183886163

Spec tools
- [K1] Spec Kit, `spec-template.md`: https://github.com/github/spec-kit/blob/main/templates/spec-template.md
- [K2] Spec Kit, `tasks-template.md`: https://github.com/github/spec-kit/blob/main/templates/tasks-template.md
- [K3] Spec Kit, `checklist` command: https://github.com/github/spec-kit/blob/main/templates/commands/checklist.md
- [K4] Spec Kit, `specify` command: https://github.com/github/spec-kit/blob/main/templates/commands/specify.md
- [K5] Spec Kit, `analyze` command: https://github.com/github/spec-kit/blob/main/templates/commands/analyze.md
- [K6] Spec Kit, `constitution-template.md`: https://github.com/github/spec-kit/blob/main/templates/constitution-template.md
- [K7] Spec Kit, `spec-driven.md`: https://github.com/github/spec-kit/blob/main/spec-driven.md
- [O1] OpenSpec, *Concepts*: https://github.com/Fission-AI/OpenSpec/blob/main/docs/concepts.md
- [O2] OpenSpec, *Commands* (`/opsx:verify`): https://github.com/Fission-AI/OpenSpec/blob/main/docs/commands.md
- [R1] Kiro, *Correctness with property-based tests*: https://kiro.dev/docs/specs/correctness/
- [R2] Kiro, *Feature specs* (EARS): https://kiro.dev/docs/specs/feature-specs/
- [R3] Kiro, *Bugfix specs*: https://kiro.dev/docs/specs/bugfix-specs/
- [T1] `to-tickets` and `to-spec`, mattpocock-skills 1.3.2 (read locally from the installed plugin): https://github.com/mattpocock/skills

Gaming
- [G1] Zhong et al., *ImpossibleBench: Measuring LLMs' Propensity of Exploiting Test Cases* (2025): https://arxiv.org/abs/2510.20270
- [G2] Ghosh, *Truthgate: Checking Coding Agents Against a Record They Cannot Edit* (2026): https://arxiv.org/abs/2611.23335

LLM as judge
- [J1] Jin and Chen, *Uncovering Systematic Failures of LLMs in Verifying Code Against Natural Language Specifications* (2025): https://arxiv.org/abs/2508.12358
- [J2] Jin and Chen, *Are LLMs Reliable Code Reviewers?* (2026): https://arxiv.org/abs/2603.00539
- [J3] Peng et al., *Can LLM-as-a-Judge Reliably Verify Rubrics in Agentic Scenarios?* (RuVerBench, EMNLP 2026): https://arxiv.org/abs/2606.29920
- [J4] Crupi et al., *On the Effectiveness of LLM-as-a-judge for Code Generation and Summarization* (2025): https://arxiv.org/abs/2507.16587
- [J5] Pan et al., *RubricEval* (2026), per-criterion judging beats whole-checklist judging: https://arxiv.org/abs/2603.25133
- [J6] Zhou et al., *LLM-Based Static Verification of Code Against Natural-Language Requirements* (2026), an experience report that extracts rules first and then audits code: https://arxiv.org/abs/2605.17926

Non-functional and visual
- [N1] Playwright, *Visual comparisons*: https://playwright.dev/docs/test-snapshots
- [N2] Kolthoff et al., *GUISpector* (2025): https://arxiv.org/abs/2510.04791
- [N3] *GLM-5: from Vibe Coding to Agentic Engineering* (2026): https://arxiv.org/abs/2602.15763
- [N4] Li et al., *WebDevJudge* (ICLR 2026): https://arxiv.org/abs/2510.18560
- [N5] Deque, *Automated Accessibility Coverage Report*: https://www.deque.com/automated-accessibility-coverage-report/
- [N6] W3C WAI, *Selecting Web Accessibility Evaluation Tools*: https://www.w3.org/WAI/test-evaluate/tools/selecting/
- [N7] Grafana k6, *Thresholds*: https://grafana.com/docs/k6/latest/using-k6/thresholds/

Properties
- [P1] Vikram et al., *Can Large Language Models Write Good Property-Based Tests?* (2023, rev. 2024): https://arxiv.org/abs/2307.04346
- [P2] Maaz et al., *Agentic Property-Based Testing* (2025): https://arxiv.org/abs/2510.09907
- [P3] Google Research, *Grounding AI Agents in Contracts: An Empirical Evaluation of Spec-Driven Test Generation* (abstract only): https://research.google/pubs/grounding-ai-agents-in-contracts-an-empirical-evaluation-of-spec-driven-test-generation/

Specification quality
- [S1] Yang et al., *Clarity Is Not Assumed* (Orchid, 2026): https://arxiv.org/abs/2604.21505
- [S2] Vijayvargiya et al., *Ambig-SWE* (ICLR 2026): https://arxiv.org/abs/2502.13069
- [S3] Villamizar et al., *On the Impact of Requirement Smells in LLM-Based Code Generation* (2026): https://arxiv.org/abs/2609.29208
- [S4] Hill, *Specification Artifacts in Open-Source Pull Request Workflows Do Not Reduce Defects* (ESEM 2026): https://drops.dagstuhl.de/entities/document/10.4230/LIPIcs.ESEM.2026.84
- [S5] Agarwal et al., *Spec-Driven Development as Prescribed and as Practiced* (2026): https://arxiv.org/abs/2608.25202

Who writes the tests
- [W1] Konstantinou et al., *Can we find bugs using LLM-generated oracles?* (2024, revised; earlier title *Do LLMs generate test oracles that capture the actual or the expected program behaviour?*): https://arxiv.org/abs/2410.21136
- [W2] Shi et al., *Beyond Coverage and Mutation* (2026, abstract only): https://arxiv.org/abs/2610.32548
- [W3] Mathews and Nagappan, *Test-Driven Development for Code Generation* (2024): https://arxiv.org/abs/2402.13521
