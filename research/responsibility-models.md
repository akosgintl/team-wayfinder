# Responsibility-assignment models in agile teams (RACI and variants)

Research for issue #11 (child of planning map #1). Question: which responsibility-assignment models exist (RACI, RASCI, RACI-VS, DACI, RAPID, CAIRO, delegation levels, others)? What do their letters mean, what are their cardinality rules, and how do they separate "Consulted" from "Informed"? Which ones do agile teams actually use, at what level, and how are they criticised? The goal is to pick a narrower or wider variant for team-wayfinder, where a ticket already has exactly one accountable **Role** and at most one **Assignee**.

Sources are primary where they could be reached. Notes on how reliable each source is are in [Source notes](#source-notes) at the end.

---

## 1. Short answer

- All the models split one decision or task into **who does the work**, **who owns the outcome**, **who is asked first** and **who is told afterwards**. Most variants add one more letter on top of that core: support, verification, sign-off, veto or "explicitly left out".
- The only cardinality rule that the sources agree on is **one owner**: one Accountable (RACI), one Approver (DACI), "ideally" one Decide (RAPID), and a Product Owner who is "one person, not a committee" (Scrum). No model limits the number of Consulted or Informed.
- Consulted and Informed differ in the **direction and timing** of communication. Consulted is two-way and happens before the decision; Informed is one-way and usually happens after it.
- Agile teams use these models mostly **for decisions and team charters**, not for individual tickets. Inside the team, the Scrum Guide replaces them with three fixed accountabilities and self-managed "who does what". The common agile criticism of RACI is that it is prescriptive, encourages silos, and conflicts with whole-team ownership.
- team-wayfinder already has the core of the model: accountable Role = A, Assignee = R. The open design choice is whether to add C and I, and how a Role held by many people makes a single-owner decision.

## 2. The models

### RACI (responsibility assignment matrix / linear responsibility chart)

- **Letters:** Responsible (does the work), Accountable (owns the outcome and signs off), Consulted (asked for an opinion), Informed (kept up to date) [Wikipedia RAM; PMBOK 5th ed. §9.1.2.1, p. 262, as cited there].
- **Cardinality:** at least one Responsible; "there must be only one accountable stakeholder specified for each task or deliverable" [Wikipedia RAM, citing Margaria 2010, p. 492]. Wikipedia attributes this rule to "some" project-management theories, not all of them. PMI's own blog gives the same rule: one Accountable per task, shared Responsible allowed [PMI blog, via search summary]. One person may hold both R and A [Asana, via search summary].
- **Consulted vs Informed:** Consulted means "two-way communication"; Informed means "just one-way communication", often only on completion [Wikipedia RAM, citing Smith & Erwin, PMI chapter].
- **Level:** task or deliverable. The PMBOK places it in resource planning as a chart of who is responsible for what.

### RASCI / RACIS / RASIC

- Adds **S = Support**: people or resources that help the Responsible party carry out the work [Wikipedia RAM, citing Hightower 2008, p. 83; University of Essex responsibility matrix].
- No extra cardinality rule.

### RACI-VS / RACI-VSL

- Adds **V = Verifier** (checks that the result meets acceptance criteria) and **S = Signatory** (approves the verification and authorises release) [University of Essex; Wikipedia RAM, citing Blokdijk 2008, p. 81, where it is called RACI-VSL].
- Typical of regulated, sign-off-heavy settings [Umbrex, secondary]. No documented inventor or date.

### CAIRO / RACIO

- Adds **O = Omitted / Out of the loop**: people who are deliberately *not* involved, written down so that nobody wonders whether they should be [Wikipedia RAM, citing Bolman 2008, p. 112 and Dickstein 2008].

### PARIS (early PMBOK)

- Participant, Accountable, Review required, Input required, Sign-off required [Wikipedia RAM, citing PMBOK 2000, p. 111]. Here "review" and "sign-off" are explicit gates.

### RACI + F

- Adds **F = Facilitation**, proposed for Scrum projects (the Scrum Master as facilitator) [Wikipedia RAM, citing an archived Scrum Alliance article]. A Cprime author objects that F moves the chart from the "what" to the "how" [Cprime, via search summary].

### DACI (Atlassian Team Playbook; Kendrick 2006)

- **Driver:** "in charge of spinning up a decision plan", and pushes "the team to the best possible outcome".
- **Approver:** "will have the final say"; "it should be just one person, not several". Often a manager, "but it doesn't have to be".
- **Contributors:** "colleagues who are experts in their given areas".
- **Informed:** "aren't expected to contribute to the DACI decision" but "should at least be aware of the direction your team is heading" [Atlassian blog 2020]. The Team Playbook page puts it as "one person (yes: one!)" for the Approver [Atlassian Team Playbook, via search summary].
- **Level:** a single **decision**, recorded on its own page. This is the model closest to a wayfinder decision ticket. Driver ≈ Assignee, Approver ≈ accountable Role, Contributors ≈ Consulted.

### RAPID (Bain; Rogers & Blenko, HBR 2006)

- **Recommend:** "drives the process, gathering relevant input and developing a recommendation"; "Only one recommender is assigned for each decision" [Bain RAPID 2023].
- **Agree:** "must agree that the final recommendation is feasible". In practice this is a **veto**, so "only a few should have such veto power" [Bain, Who Has the D 2006].
- **Perform:** carries out the decision.
- **Input:** "provides expertise, experience, or information that shapes the recommendation".
- **Decide:** "the single point of accountability who commits the organization to action". "Ideally, there should only be one decider"; if a group holds D, it must be clear in advance how the group will decide when it does not agree [Bain RAPID 2023].
- **Order:** the roles "aren't carried out lockstep in that order" [Bain 2006].
- **Level:** an organisational **decision**, usually above team level. RAPID is the only model that separates the **person who proposes** from the **person who decides**, and the only one with an explicit **veto** letter.

### Delegation levels / Delegation Poker (Management 3.0, Jurgen Appelo)

- Seven levels per **decision area**: 1 Tell, 2 Sell, 3 Consult ("I will consult and then decide"), 4 Agree ("We will agree together"), 5 Advise ("I will advise but they decide"), 6 Inquire ("I will inquire after they decide"), 7 Delegate [Management 3.0 Delegation Poker].
- The results go on a **Delegation Board**: decision areas down the side, levels across the top. The board is reviewed over time, and levels move up as trust grows.
- This model does not assign letters to people. It describes **how much authority** moves between two parties (manager and team, or any two parties). In effect, levels 3 and 6 are "Consulted" and "Informed" seen from the side that delegates.
- **Level:** team charter / working agreement. Agile teams use it to agree which decision areas belong to the team.

### Scrum accountabilities (reference point, not a matrix)

- "Scrum defines three specific accountabilities within the Scrum Team: the Developers, the Product Owner, and the Scrum Master." "Within a Scrum Team, there are no sub-teams or hierarchies" [Scrum Guide 2020].
- "The Product Owner is one person, not a committee." The PO "may delegate the responsibility to others. Regardless, the Product Owner remains accountable" [Scrum Guide 2020]. This is RACI's one-A / delegable-R split.
- The 2020 revision moved to a "self-managing Scrum Team, choosing who, how, and what to work on" [Scrum Guide revisions]. Who does a task is chosen by the team, not assigned through a matrix.

## 3. Summary table

| Model | Doer | Owner (cardinality) | Asked before | Told after | Extra letters | Typical level |
|---|---|---|---|---|---|---|
| RACI | R (≥1) | A (exactly 1) | C (0..n, two-way) | I (0..n, one-way) | – | task / deliverable |
| RASCI | R | A (1) | C | I | S Support | task |
| RACI-VS(L) | R | A (1) | C | I | V Verifier, S Signatory | regulated deliverable |
| CAIRO / RACIO | R | A (1) | C | I | O Out of the loop | task |
| PARIS | P | A | I (input), R (review) | – | S Sign-off | task (PMBOK 2000) |
| RACI+F | R | A | C | I | F Facilitation | Scrum project |
| DACI | D Driver | A Approver (exactly 1) | C Contributors | I Informed | – | one decision |
| RAPID | R Recommend (1), P Perform | D Decide ("ideally" 1) | I Input, A Agree (veto, few) | – | Agree = veto | org decision |
| Delegation levels | – | per decision area, 7 levels | level 3 Consult | level 6 Inquire | – | team charter |
| Scrum | Developers (self-chosen) | PO (one person) for the backlog | – | – | – | team |

## 4. What agile teams actually use, and where

- **Ticket level:** the main ticket-level mechanism in agile practice is not a matrix but **self-selection** (claiming) inside fixed accountabilities [Scrum Guide 2020; Scrum.org on Developers deciding "who does what, how, and when", via search summary]. Ticket-level RACIs are mostly vendor templates (Lucid, Smartsheet, ClickUp), not framework guidance.
- **Decision level:** DACI (Atlassian) and RAPID (Bain) are explicitly decision tools. A decision gets one owner, one driver/recommender, a list of contributors/inputs, and a list of people to inform.
- **Team charter / working agreement level:** Delegation Poker and team-level RACIs serve to *discuss* boundaries. Even RACI critics on Scrum.org grant that "the conversations provoked by trying to construct one are often useful" [Scrum.org forum, Ian Mitchell].
- **Epic / programme level:** classic RACI and RACI-VS survive in governance and in regulated sign-off.

## 5. Criticism in agile contexts

- **Too prescriptive for complex work:** "RACIs tend not be very effective for Scrum teams ... because RACIs lean towards being prescriptive" [Scrum.org forum, Chris Belknap 2018]. Others quote it as "very 'waterfall'".
- **Silos and blame:** "RACI discourages team work and collaboration"; RACI charts can be "a sign of a dysfunctional organization", with worries about command-and-control and finger-pointing [Scrum.org forum, Paul Osborn summarising articles, 2019].
- **Whole-team ownership collapses the letters:** when the entire Scrum Team fills every column, the chart says nothing [Scrum.org forum, Daniel Wilhite 2019]. Microtool notes that RACI "is often rejected" in agile because the team as a whole is responsible [Microtool, via search summary].
- **The opposing view:** the Scrum Guide does give distinct accountabilities, so a light RACI can make them explicit [Scrum.org forum, Aruna Gunatilake]. A Cprime author argues that a RACI can even support decentralised decision-making [via search summary].
- **Over-focus on the owner:** Bain notes that companies take "Who has the D?" too literally and neglect the other roles [Bain, via search summary].
- **Veto creep:** too many Agree/Signatory holders bring back the committee bottlenecks the model was meant to remove ("only a few should have such veto power") [Bain 2006].

## 6. Implications for team-wayfinder (suggestions, not decisions)

- **Already covered:** accountable Role = A / Approver / D; Assignee = R / Driver / Recommend. This is DACI's shape at ticket level, and Scrum's "accountable even when delegating" pattern.
- **A wrinkle:** every model wants the owner to be **one person**. In team-wayfinder the owner is a **Role**, which many people can fill. RAPID's rule is the useful one: if a group holds D, define in advance how it decides. team-wayfinder needs an explicit rule, for example "any holder of the Role may close" or "the Assignee closes if they hold the Role, otherwise a Role holder confirms".
- **Narrow variant (recommended starting point): RACI with Roles.** A = exactly one Role. R = at most one Assignee. C = 0..n Roles, asked before the decision (two-way). I = 0..n Roles, told after the decision (one-way). Both C and I are optional lists.
- **Avoid:** Agree / Verifier / Signatory letters. They add vetoes and gates, which is exactly what agile criticism targets, and they conflict with the earlier finding (#10) that "ready" should be a checklist, not a gate.
- **Maybe later:** "O / out of the loop" is cheap and makes the omission visible, but adds little to a small team. Delegation levels fit better as a **map-level or team-charter setting** (which decision areas a Role may close alone and which need consulting) than as a per-ticket field.

---

## Source notes

- **[Scrum Guide 2020]** https://scrumguides.org/scrum-guide.html (primary, fetched).
- **[Scrum Guide revisions]** https://scrumguides.org/revisions.html (primary, fetched).
- **[Atlassian blog 2020]** "The DACI method: how to make better decisions during projects", 29 Oct 2020. https://www.atlassian.com/blog/teamwork/daci-method-for-better-project-decisions (primary, fetched).
- **[Atlassian Team Playbook]** https://www.atlassian.com/team-playbook/plays/daci. The page body did not render for the fetcher; the "one person (yes: one!)" quote comes from search snippets.
- **[Bain RAPID 2023]** "RAPID® Decision Making", Bain & Company, 13 Oct 2023. https://www.bain.com/insights/rapid-decision-making/ (primary, fetched).
- **[Bain 2006]** Rogers & Blenko, "Who Has the 'D'?", HBR Jan 2006, Bain reprint. https://www.bain.com/insights/who-has-the-d/ (primary, fetched).
- **[Management 3.0 Delegation Poker]** https://management30.com/practice/delegation-poker/ (primary, fetched; the page names no author, but the practice is Appelo's).
- **[Wikipedia RAM]** https://en.wikipedia.org/wiki/Responsibility_assignment_matrix. Secondary. Used as an index to the primary citations it gives (PMBOK 5th ed. p. 262; PMBOK 2000 p. 111; Kendrick 2006 p. 106; Hightower 2008 p. 83; Bolman 2008 p. 112; Blokdijk 2008 p. 81). Those books were **not** checked directly; the PMBOK is paywalled.
- **[PMI blog]** https://www.pmi.org/blog/stakeholder-management-raci. Returned 403 to the fetcher; the one-Accountable rule comes from the search summary.
- **[University of Essex]** https://essex.ac.uk/staff/strategic-project-delivery/responsibility-matrix (RASCI, RACI-VS definitions; via search summary).
- **[Umbrex]** https://umbrex.com/resources/frameworks/organization-frameworks/rasci-rasci-vs-variants/ (secondary; origin "unknown").
- **[Scrum.org forum]** "RACI for roles", 2018–2023. https://www.scrum.org/node/16519 (fetched; practitioner opinions, not official Scrum.org positions).
- **[Scrum.org Iqbal 2021]** "The Importance of Clear Accountability in Scrum". https://www.scrum.org/resources/blog/importance-clear-accountability-scrum (fetched).
- **[Cprime]** https://cprime.com/?p=62319, **[Lucid]** https://lucid.co/agile/raci/agile-raci-matrix, **[Microtool]** https://www.microtool.de/en/knowledge-base/what-is-raci/. Vendor commentary, used via search summaries only.
- **No primary source found:** the inventor or date of RACI-VS and CAIRO; Intuit as the origin of DACI (often claimed, not confirmed here).
