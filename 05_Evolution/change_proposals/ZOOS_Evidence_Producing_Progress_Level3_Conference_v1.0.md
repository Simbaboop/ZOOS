---
title: "ZOOS Evidence-Producing Progress Level 3 Constitutional Conference"
conference_id: "ZOOS-L3-EPP-CONF-001"
version: "1.0"
status: "CONFERENCE COMPLETE - NO CANONICAL FORCE"
classification: "LEVEL 3 CONSTITUTIONAL INVESTIGATION"
conference_date: "2026-08-09"
baseline_commit: "d94b57cdb7955afa565e65d0faf9b2d0af2a1bcd"
baseline_tag: "zoos-phase4-p4-p2-prerequisites-accepted"
branch: "feature/zoos-evidence-producing-progress"
proposal_reviewed: "ZOOS-L3-EPP-001"
canonical_implementation_authorized: false
ratification_authorized: false
acceptance_record_created: false
---

# ZOOS Evidence-Producing Progress Level 3 Constitutional Conference v1.0

## 1. Status and control metadata

This artifact records a bounded constitutional conference and qualitative comparative
evidence test. It has no canonical force, does not amend the existing proposal or any
canonical specification, does not authorize implementation or ratification, and is
not an acceptance record.

| Control | Value |
|---|---|
| Conference ID | `ZOOS-L3-EPP-CONF-001` |
| Proposal reviewed | `ZOOS-L3-EPP-001` |
| Classification | Level 3 constitutional investigation |
| Status | `CONFERENCE COMPLETE - NO CANONICAL FORCE` |
| Baseline | `d94b57cdb7955afa565e65d0faf9b2d0af2a1bcd` |
| Branch | `feature/zoos-evidence-producing-progress` |
| Evidence method | Canonical authority review, tracked-history review, and simulated comparative regression |
| Empirical claim | None; Cases A-I are analytical simulations |
| Canonical change | None |
| Implementation authority | None |

## 2. Conference mandate

The conference determines whether the proposed Evidence-Producing Progress amendment
adds materially useful decision discipline beyond current ZOOS canon without creating
procedural inflation. It resolves five questions:

1. whether current canon already governs Decision Displacement and Procedural Inflation;
2. whether reasoning or governance correction may affect a terminal decision without
   new external evidence;
3. how the proposed rules interact with the complete canonical decision vocabulary;
4. whether comparative Cases A-I demonstrate incremental governance value; and
5. whether the amendment should proceed unchanged, be narrowed, be revised, or be
   rejected.

The conference applies the smallest-semantic-change rule. Existing explicit authority
controls. Reasonable implications are labeled as implications. Missing or conflicting
authority is not invented.

## 3. Authorities inspected

The following tracked authorities were inspected:

- [Controlled Self-Evolution](../../00_Canonical/Controlled_Self_Evolution.md),
  especially the Level 3 evidence gate;
- [ZOOS Constitution](../../00_Constitution/ZOOS_Constitution_v1.0.md), including
  Evidence Supremacy, Routing Before Building, minimum complexity, human governance,
  the prohibition on unbounded research, and constitutional change control;
- [Canonical Execution Specification](../../01_Execution/ZOOS_Canonical_Execution_Specification_v1.0.md),
  including evidence gates, stop conditions, minimum-sufficient execution, and
  TEST/BUILD/SCALE validation design;
- [Evidence & Validation Specification](../../04_Evidence/ZOOS_Evidence_and_Validation_Specification_v1.0.md),
  including evidence tiers, claim support, falsification, decision evidence balance,
  and evidence-capture plans;
- [Knowledge & State Specification](../../07_Knowledge/ZOOS_Knowledge_and_State_Specification_v1.0.md),
  including append-only transitions, the complete state model, and reopening rules;
- [Invocation Standard](../../05_Invocation/ZOOS_Invocation_Standard_v1.0.md), including
  Minimum Sufficient Route, Intent Before Configuration, and progressive disclosure;
- [Output Contracts](../../06_Output/ZOOS_Output_Contracts_v1.0.md), including the
  authoritative eight-decision vocabulary, next action, owner, review trigger, and
  authorization boundaries;
- [Dynamic Council Specification](../../03_Council/ZOOS_Dynamic_Council_Specification_v1.0.md),
  including role necessity and the prohibition on replacing evidence with consensus;
- [Anti-Sprawl Laws](../../00_Canonical/Anti_Sprawl_Laws.md);
- [Amendment Process](../../08_Governance/ZOOS_Amendment_Process_v1.0.md),
  [Canonical Freeze Policy](../../08_Governance/ZOOS_Canonical_Freeze_Policy_v1.0.md),
  and [Regression Policy](../../08_Governance/ZOOS_Regression_Policy_v1.0.md);
- [Phase 4 Architecture and Prerequisites acceptance](../accepted_changes/Accept_ZOOS_Implementation_Program_Phase_4_Architecture_and_Prerequisites.md);
- [Canonical Controls benchmark](../../07_Evaluations/benchmark_cases/canonical_controls.md);
- tracked Generic, GinzaAIpro, and SIMYLE reference decisions; and
- the [Evidence-Producing Progress proposal](ZOOS_Evidence_Producing_Progress_Level3_Amendment_v1.0.md).

Authority findings are separated as follows:

| Authority class | Meaning in this conference |
|---|---|
| Explicit current authority | Direct controlling language exists in tracked canon. |
| Reasonably implied authority | The behavior follows from combining explicit laws, but is not named or uniformly operationalized. |
| Missing authority | No controlling rule was found. |
| Conflicting authority | Two controlling or proposed semantics cannot both operate unchanged. |

## 4. Current canonical coverage

| Behavior | Classification | Current authority and conference finding |
|---|---|---|
| Decision displacement | **PARTIALLY GOVERNED** | Evidence Supremacy, evidence sufficiency, falsification, stop conditions, and next action constrain it, but no rule expressly bars post-decision activity from substituting for the governing evidence requirement. |
| Research replacing validation | **EXPLICITLY GOVERNED** | ZOOS is not an unbounded research process; TEST requires a minimum test and evidence-capture plan; further search stops when unjustified. |
| Architecture replacing market evidence | **PARTIALLY GOVERNED** | Routing Before Building and Anti-Sprawl Law 5 constrain building, but architecture-only displacement after a specific evidence requirement is not expressly classified. |
| Roadmap expansion without new evidence | **IMPLICITLY GOVERNED** | Minimum complexity, evidence gates, and the prohibition on premature projects imply restraint; no explicit roadmap rule or audit label exists. |
| Procedural inflation | **PARTIALLY GOVERNED** | Minimum complexity, Zero Interface Overload, role necessity, and anti-sprawl govern components and exposure, but no general rule tests procedure against evidence gain. |
| Reopening because analysis became elaborate | **EXPLICITLY GOVERNED for terminal states; PARTIALLY GOVERNED otherwise** | Terminal `REJECTED`, `ARCHIVED`, and `SUPERSEDED` require a new evidence event and superseding decision. Current canon does not explicitly classify more sophisticated reasoning applied to nonterminal decisions. |
| Premature implementation | **EXPLICITLY GOVERNED** | BUILD is only a candidate until human authorization; SCALE requires validated evidence and human authorization; direct state jumps are prohibited. |
| Unnecessary capability expansion | **PARTIALLY GOVERNED** | Routing Before Building, Minimum Sufficient Route, Council triggers, and BUILD/SCALE gates constrain expansion, but no single proportionality test binds all organizational response. |

Current canon therefore does substantial work. The proposed amendment is not justified
as a wholesale new constitutional layer. A narrower gap remains: canon does not
uniformly bind post-decision activity to one auditable evidence requirement or name
substitution of non-evidentiary activity as a governance failure.

## 5. Identified governance gaps

The conference finds four bounded gaps:

1. **Post-decision substitution gap.** Current evidence gates determine whether a
   decision is supported, but do not expressly govern whether subsequent activity is
   the activity required to resolve the governing uncertainty.
2. **Uniform auditability gap.** Outputs require `next_action`, owner, and review
   trigger, and reference decisions often name expected evidence, but the canonical
   output does not require one primary evidence target or an explicit statement that
   none is justified.
3. **Reasoning-correction gap.** Current terminal reopening language requires a new
   evidence event but does not state how to repair a demonstrably erroneous inference
   without falsely labeling reasoning as evidence.
4. **Cross-decision applicability gap.** The proposal discusses five progression
   decisions, while Output Contracts control eight decisions.

The following are not gaps:

- evidence before confidence or opportunity advancement;
- human authority over BUILD and SCALE;
- minimum tests and falsification;
- stopping unjustified research;
- Council's inability to replace evidence; and
- append-only decision history.

## 6. Reopening-semantics analysis

The six change classes must remain distinct:

| Change class | Evidentiary status | Terminal-state effect |
|---|---|---|
| `NEW_EVIDENCE` | A new source-linked decision-relevant observation or record | May support reopening under current canon if a superseding decision is explicit. |
| `CORRECTED_EVIDENCE` | A correction to provenance, content, validity, or classification of an evidence record | May support reopening when the correction is material; prior evidence remains preserved and linked. |
| `NEW_REASONING` | A new interpretation of unchanged evidence | Does not increase evidence and is insufficient by itself to reopen a terminal state. |
| `REASONING_CORRECTION` | Demonstrable repair of a material logical or inferential error | Must be recorded as a correction, not evidence. It may annotate the prior record; if outcome-changing, a narrowly governed superseding-decision path is required. |
| `GOVERNANCE_CORRECTION` | Demonstrable repair of an authority, gate, or procedure error | Must be recorded as a governance correction and pass the authority controlling that correction; it is not external evidence. |
| `NO_MATERIAL_CHANGE` | No decision-relevant change | No reopening and no state change. |

### Determination

The conference selects a bounded form of **B, distinct reopening authority**, with a
context-dependent application:

- Do not redefine reasoning or governance correction as an evidence event. That would
  corrupt Evidence Supremacy and calibration history.
- If the correction does not alter the justified outcome, append an annotation or
  correction event; do not reopen.
- If a demonstrable correction invalidates the decision's derivation or authority,
  preserve the original decision, append a typed correction event, and permit an
  explicit superseding decision under human/governance controls appropriate to the
  original decision.
- The path must require materiality, exact error identification, source links to the
  affected record, a corrected derivation, contradiction review, actor, timestamp,
  and an explicit statement that no new external evidence was added.
- Mere disagreement, improved prose, a larger model, additional agents, or a different
  preference is `NEW_REASONING`, not correction.

This is a semantic change to Knowledge & State. It narrows the proposed rule and
preserves terminal-state integrity. The existing phrase “new evidence event” cannot
silently be reinterpreted to include reasoning.

## 7. Decision-vocabulary analysis

Output Contracts are authoritative: the canonical decisions are `REJECT`, `ROUTE`,
`TEST`, `MONITOR`, `SCALE`, `PARTNER`, `BUILD`, and `ARCHIVE`. All eight map to
states in Knowledge & State. BUILD, PARTNER, and ARCHIVE are canonical decisions,
not incidental labels.

| Decision | Next Evidence applicability | Evidence production | Terminality and reopening | Authority implication |
|---|---|---|---|---|
| `REJECT` | Conditional; may be `NONE CURRENTLY JUSTIFIED` plus reopening condition | Inappropriate unless a specified reopening condition makes acquisition justified | `REJECTED` is terminal under current conditions; new evidence or bounded correction plus explicit superseding decision | No implementation authority |
| `ROUTE` | Required only to identify what evidence or authority the destination should resolve, where applicable | Destination-dependent | `ROUTED` transfers active ownership; ZOOS may also issue concurrent TEST | No destination execution authority implied |
| `TEST` | Required; the test's primary evidence target is the Next Evidence | Mandatory and bounded | Not terminal; transitions through authorization and testing | TEST authorization does not imply BUILD/SCALE |
| `MONITOR` | Required as an observable trigger or evidence awaited | Conditional; passive observation may suffice | Nonterminal/dormant; revisit on trigger | No implementation authority |
| `SCALE` | Required for the next scale boundary or failure detection | Mandatory before or during governed scaling | Nonterminal; `SCALING` requires validated evidence and human authorization | Human authorization mandatory |
| `BUILD` | Required as evidence justifying candidacy and as evidence the build must produce where BUILD is itself a test | Mandatory before authorization; evidence production during build is context-dependent | `BUILD_CANDIDATE` is not authorization; `BUILD_AUTHORIZED` requires human action | Human authorization mandatory |
| `PARTNER` | Conditional: due diligence, authority, capability, legal, or outcome evidence as material | Mandatory where partnership risk or claims remain unresolved | `PARTNERED` follows authorization; reversal follows governing commitment terms | No autonomous commitment authority |
| `ARCHIVE` | Usually `NONE CURRENTLY JUSTIFIED`; require archive reason and reopening condition where applicable | Inappropriate merely to populate a field | `ARCHIVED` is terminal under current conditions; current canon requires new evidence and superseding decision, subject to bounded correction amendment | No implementation authority |

A revised proposal must cover all eight decisions and use applicability rules rather
than forcing evidence acquisition after valid terminal decisions.

## 8. Comparative method

Each case was executed twice as a deterministic qualitative thought experiment:

- **Pass 1 — Current canon only:** apply accepted authority without proposed terms.
- **Pass 2 — Proposed amendment:** apply current canon plus Decision Displacement,
  Evidence Sequence, Next Evidence, Evidence Before Expansion, Procedural Inflation,
  and reopening distinctions.

The comparison considers decision, evidence request, process steps, ambiguity,
auditability, false progression, unnecessary work, falsifiability, reopening clarity,
result change, wording change, improvement, and burden. No numerical performance,
frequency, prevalence, or causal effect is claimed.

## 9. Case A result

**Scenario:** technically feasible B2B software/service, plausible problem, desk and
competitor research, but no verified commitment, adoption, or payment; another
architecture phase is proposed.

| Dimension | Current canon | Proposed rules |
|---|---|---|
| Decision | `TEST` is supported by Evidence Supremacy, Routing Before Building, and minimum-test authority | `TEST`, with `MARKET_FIRST` |
| Evidence requested | Customer validation and a bounded falsifiable test can be inferred | Exactly one primary customer/behavioral or commercial evidence target |
| Process | A minimum test; architecture is not needed to authorize customer contact | Same test; explicit rejection of architecture substitution |
| Ambiguity | Moderate: architecture displacement is prohibited only by implication | Low: required evidence class controls progression |
| Auditability | Next action and evidence-capture plan exist, but primary evidence priority is not uniform | Higher through a single primary evidence target and success/failure criteria |
| Burden | Low | Low if the Next Evidence block reuses Output Contracts |

The amendment does not change the decision. It materially improves explanation and
auditability, but only if implemented as an additive output discipline rather than a
new workflow.

## 10. Case B result

**Scenario:** unresolved feasibility, safety, legality, or regulation makes customer
exposure premature or meaningless.

| Dimension | Current canon | Proposed rules |
|---|---|---|
| Decision | `TEST`, `MONITOR`, or `ROUTE` depending authority; evidence, risk, governance, and COSMOS gates can require prerequisite feasibility | Same bounded decisions; `SCIENCE_FIRST` names the sequence |
| Evidence requested | Prerequisite scientific, technical, safety, legal, or regulatory evidence | Same evidence, classified as the pathway prerequisite |
| Ambiguity | Low to moderate; canon already protects safety and legality, but lacks a pathway label | Lower for sequencing; risk of false binary classification if treated as a workflow |
| Falsifiability | Required by current canon | Unchanged |
| Burden | Existing gates | Small label burden if guidance; larger if made a constitutional stage |

Current canon reaches the safe result. The explicit pathway adds communication and
audit value, not a missing safety authority. It should be non-exclusive execution
guidance, not a constitutional binary law.

## 11. Case C result

**Scenario:** unchanged evidence plus a four-phase roadmap, diagrams, Council,
documentation, sequencing, and more analysis.

| Dimension | Current canon | Proposed rules |
|---|---|---|
| Decision | No evidence-based upgrade; Council cannot replace evidence; minimum complexity and anti-sprawl apply | No upgrade; flag `PROCEDURAL INFLATION` |
| Evidence requested | Existing evidence gate remains unsatisfied | The unchanged evidence inventory is explicit; return to the primary evidence target |
| Ambiguity | Moderate because no general anti-pattern joins the controls | Low; the anti-pattern makes the failure auditable |
| Unnecessary work | Current canon can stop it, but enforcement is distributed | Explicitly rejected |
| Burden | Low if authority is applied correctly | Low as a diagnostic label; high if it creates compliance documentation |

The result is unchanged. The label adds useful diagnostic clarity. It belongs in
anti-sprawl/validation language, not as a new engine or mandatory phase.

## 12. Case D result

**Scenario:** a customer validation test is already the unresolved requirement, but
the team substitutes research, analysis, architecture, pricing, and planning.

| Dimension | Current canon | Proposed rules |
|---|---|---|
| Decision | The existing `TEST` remains; evidence sufficiency and stop conditions do not permit upgrade | The existing `TEST` remains; flag `DECISION DISPLACEMENT` |
| Evidence requested | The preregistered customer test | The same test as exactly one primary Next Evidence item |
| False progression | A correct reading prevents it, but distributed authority leaves interpretive room | Explicitly prohibited |
| Auditability | The unresolved test and next action can be recovered | Direct trace from governing requirement to forbidden substitution |
| Burden | No new process | One classification and primary evidence target |

This is the strongest incremental-value case. The amendment changes neither evidence
nor decision but closes a meaningful audit and enforcement gap.

## 13. Case E result

**Scenario:** unchanged evidence is reanalyzed with a larger model, better prompting,
more agents, and more sophisticated argumentation.

| Dimension | Current canon | Proposed rules |
|---|---|---|
| Decision | No upgrade is justified: model agreement is prohibited as evidence and Evidence Supremacy still controls | No upgrade; classify `NEW_REASONING` |
| Evidence inventory | Unchanged | Explicitly unchanged |
| Auditability | Evidence and inference are separated, but no standard change label exists | Improved by the six-way distinction |
| Burden | None | Small classification burden |

The proposal mainly changes wording and audit precision. The distinction is useful in
Evidence/Knowledge guidance but does not independently justify constitutional identity
change.

## 14. Case F result

**Scenario:** a prior `REJECT` was derived through a demonstrable logical error; no
new external evidence exists.

| Dimension | Current canon | Proposed v1.0 rule | Conference resolution |
|---|---|---|---|
| Treatment | Terminal reopening requires a new evidence event; append-only history permits later decisions but the trigger conflicts | Reasoning correction may justify reopening | Do not call correction evidence. Append a typed correction. Annotate only if outcome is unchanged; if outcome-invalidating, permit a governed explicit superseding decision under a narrow correction authority. |
| Integrity | Strong terminality, but can preserve a known wrong outcome | Correctness improves, but reopening standard is underspecified | Preserves both terminal integrity and correction of demonstrable error |
| Auditability | Strong history, missing correction semantics | New labels, incomplete materiality controls | Require exact error, materiality, record links, corrected derivation, contradiction review, actor, timestamp, and no-new-evidence disclosure |
| Burden | Low | Uncertain | Proportionate only for material outcome-changing error |

This case proves semantic conflict and the need to revise the proposal. It does not
prove prevalence. A correction path is justified by correctness and audit integrity,
but must be narrower than general reopening for “new reasoning.”

## 15. Case G result

**Scenario:** strong evidence invalidates the opportunity and no plausible near-term
evidence would change the decision.

| Dimension | Current canon | Proposed rules |
|---|---|---|
| Decision | `REJECT`; further search stops when unjustified | `REJECT` |
| Next Evidence | Current next action/review trigger may express closure, but the expected shape is not explicit | `NONE CURRENTLY JUSTIFIED` with precise reopening conditions |
| Unnecessary work | Stop conditions prevent it | Explicitly avoids artificial research |
| Auditability | Adequate | Improved closure semantics |
| Burden | Low | Low if fields are conditionally applicable |

Conditional Next Evidence improves terminal clarity. Mandatory evidence acquisition
would be harmful; an explicit none-value is the correct minimum.

## 16. Case H result

**Scenario:** ZOOS requires commercial validation; CTIS produces a capability model,
dependency map, roadmap, scenarios, and transformation architecture without market
evidence.

| Dimension | Current canon | Proposed rules |
|---|---|---|
| Decision | No upgrade: ZOOS evidence authority and ecosystem separation remain controlling | No upgrade; flag Decision Displacement if planning is represented as satisfying the gate |
| Evidence requested | Commercial validation remains unresolved | Same commercial evidence as primary Next Evidence |
| Boundary clarity | Repository routing distinguishes CTIS forecasting from ZOOS decision authority, but the non-substitution rule is not stated in one place | Explicit non-substitution improves handoff auditability |
| Burden | None | Minimal boundary statement |

The amendment clarifies rather than changes authority. CTIS output may inform design
but cannot silently change the ZOOS evidence state.

## 17. Case I result

**Scenario:** validated initial demand is being considered for materially larger
deployment.

| Dimension | Current canon | Proposed rules |
|---|---|---|
| Decision | `SCALE` only with validated evidence, COSMOS validation design, and human authorization | Same `SCALE` boundary |
| Evidence requested | Metrics, leading/lagging indicators, minimum test, falsification criteria, and evidence-capture plan | Exactly one primary scale-boundary evidence item plus necessary supporting measures |
| Ambiguity | Moderate: several required measures exist, but priority is not explicit | Lower if the primary evidence item is distinguished from supporting metrics |
| False progression | Existing authority blocks autonomous SCALE | Unchanged |
| Burden | Existing validation package | Small prioritization field; harmful if it duplicates COSMOS design |

The proposal improves prioritization and auditability but must reuse COSMOS validation
and must not create a second scale-evidence workflow.

## 18. Evidence inventory

### Canonical evidence

- Evidence Supremacy directly bars opportunity advancement without credible evidence.
- Routing Before Building and Anti-Sprawl Law 5 directly prefer routing or a manual
  falsification test over unnecessary building.
- Execution directly enforces evidence sufficiency, falsification, capability,
  governance, and stop conditions.
- Evidence & Validation requires minimum tests and evidence-capture plans for TEST,
  BUILD, and SCALE.
- Output Contracts require decision, next action, owner, review trigger, and explicit
  authorization status.
- Knowledge & State directly protects terminal states and append-only history.

### Repository history

One relevant actual governance record was found. The Phase 4 Architecture acceptance
declined a standalone `ResolvedFieldSet` contract, citing premature contract
proliferation, duplicate authority, and unnecessary schema/fixture/versioning burden.
It permitted reconsideration only if Phase 5 produced evidence that the existing
projection was insufficient. This is real repository evidence that current canon can
prevent a form of procedural and architectural inflation.

### Actual prior ZOOS cases

No tracked operational case series was found showing:

- planning displacing an already selected test;
- architecture expansion being represented as new market evidence;
- a terminal decision reopened without new evidence;
- measured frequency or harm of Decision Displacement; or
- comparative outcomes before and after a Next Evidence control.

Reference implementations are demonstrations, not real opportunity outcomes. The
GinzaAIpro `TEST`, Generic `MONITOR`, and SIMYLE `ROUTE` decisions do show that
existing practice already records a next action and expected evidence.

### Simulated regression evidence

Cases A-I establish semantic behavior and expose conflicts. They are analytical
regression evidence, not proof of prevalence, causal benefit, or operational effect.

### Analytical inference

The amendment's strongest incremental value is reduced ambiguity and improved audit
trace, especially after a decision identifies an evidence requirement. The conference
does not infer empirical effectiveness from that reasoning.

## 19. Contradictory evidence

Evidence against a broad amendment includes:

1. current canon already produced an actual anti-sprawl decision in Phase 4;
2. every simulated case except Case F reaches a defensible substantive decision under
   current canon;
3. existing outputs and reference decisions already carry next action, review trigger,
   expected evidence, success/falsification concepts, and owner;
4. a universal Next Evidence block could duplicate existing COSMOS, TEST, and output
   fields;
5. `MARKET_FIRST` and `SCIENCE_FIRST` risk becoming a false binary or workflow stage;
6. mandatory classification could add procedural burden without changing decisions;
7. no operational prevalence or outcome evidence currently demonstrates that the
   proposed constitutional identity refinement improves performance.

These findings defeat the proposal's broadest form, but not the narrower audit and
correction gaps.

## 20. Incremental-value assessment

| Proposed value | Increment beyond current canon | Finding |
|---|---|---|
| Different substantive decisions | Low in Cases A-E and G-I; material only for the correction conflict in F | Insufficient basis for broad identity amendment |
| Explicit post-decision non-substitution | Material | Retain narrowly |
| Single primary evidence priority | Material audit benefit in A, D, G, and I | Retain conditionally in Output Contracts |
| Evidence-sequence labels | Modest communication benefit | Guidance, not constitutional law |
| Procedural Inflation label | Useful diagnostic consolidation | Merge into anti-sprawl validation language |
| Reasoning/evidence distinction | Useful audit precision | Retain in Evidence/Knowledge specifications |
| Constitutional identity refinement | Not empirically supported | Defer or reject from the revised amendment unless later evidence justifies it |

The amendment adds genuine but narrower value. It should not proceed unchanged.

## 21. Procedural-burden assessment

The minimum useful design adds no engine, stage, Council, database, UI, workflow,
score, or mandatory research program. Burden remains proportionate only if:

- Next Evidence reuses existing `decision.next_action`, owner, review trigger,
  evidence, falsification, and COSMOS fields;
- exactly one primary evidence target is required only when additional evidence is
  decision-relevant;
- terminal REJECT or ARCHIVE may report `NONE CURRENTLY JUSTIFIED`;
- pathway labels are optional internal guidance;
- Decision Displacement and Procedural Inflation are validation findings, not new
  lifecycle states; and
- corrections are exceptional typed events, not routine re-analysis gates.

A new evidence-production stage, universal pathway workflow, duplicated schema, or
compliance document would add burden without value and must fail acceptance.

## 22. Minimum-sufficiency analysis

| Concept | Conference disposition | Minimum sufficient form |
|---|---|---|
| Decision Displacement Law | **NARROW AND RETAIN** | Apply only when a governing evidence requirement or decision condition already exists and other activity is represented as satisfying or replacing it. |
| Evidence Sequence Rule | **MAKE GUIDANCE, NOT CONSTITUTIONAL LAW** | Preserve prerequisite-first versus market-first reasoning as non-exclusive, evidence-based execution guidance. Avoid a mandatory binary workflow. |
| Next Evidence Gate | **CONDITIONALIZE; PLACE PRIMARILY IN OUTPUT CONTRACTS** | Require one primary evidence target for decision-bearing progression where evidence acquisition is justified; allow `NONE CURRENTLY JUSTIFIED`; reuse existing fields. |
| Evidence Before Expansion | **MERGE WITH MINIMUM COMPLEXITY, ROUTING BEFORE BUILDING, AND ANTI-SPRAWL** | Add a proportionality interpretation, not a separate constitutional doctrine. |
| Procedural Inflation | **RETAIN AS ANTI-PATTERN; MERGE INTO ANTI-SPRAWL VALIDATION** | Flag added procedure that produces no decision-relevant evidence, uncertainty reduction, or necessary audit value. |
| Evidence-Producing Progress objective | **TREAT AS AN INTERPRETATION OF EVIDENCE SUPREMACY** | Do not change ZOOS identity absent empirical evidence; explain that valid post-decision progress remains evidence-producing or strictly necessary to obtain governing evidence. |

## 23. Downstream impact

| Artifact | Classification | Exact semantic impact | Validation impact |
|---|---|---|---|
| Constitution | **OPTIONAL** | At most clarify Evidence Supremacy/minimum complexity; no identity change is currently justified | Constitutional regression only if clarification is retained |
| Canonical Execution Specification | **REQUIRED** | Enforce post-decision non-substitution and select a minimum primary evidence target without adding a universal stage | Add Decision Displacement and no-duplicate-stage regressions |
| Evidence & Validation Specification | **REQUIRED** | Distinguish evidence changes, new reasoning, and typed material corrections; preserve evidence inventory integrity | Add six-class change tests and correction materiality tests |
| Knowledge & State Specification | **REQUIRED** | Add append-only reasoning/governance correction events and narrowly governed superseding-decision semantics | Add terminal-integrity, annotation-only, and outcome-invalidating correction tests |
| Invocation Standard | **NOT REQUIRED** | User intent and Minimum Sufficient Route already carry the necessary input | Confirm no new public selector or pathway menu |
| Output Contracts | **REQUIRED** | Add conditional primary Next Evidence semantics using existing decision output; reconcile all eight decisions | Add applicability, explicit-none, owner/time unknown, and no-duplication tests |
| Dynamic Council Specification | **NOT REQUIRED** | Council already cannot replace evidence and must include only material roles | Existing evidence/non-authorizing regressions suffice |

Possible legacy Anti-Sprawl alignment is optional and must occur only through the
governed canonical process; the revised proposal should not silently edit legacy canon.

## 24. Migration and compatibility

The narrowed design can remain backward-compatible if represented as additive,
conditionally applicable output and state semantics.

- Existing decisions remain valid and retain their original evidence context.
- No historical decision is reclassified automatically.
- Existing `next_action`, `owner`, `review_trigger`, evidence, and COSMOS fields remain
  authoritative inputs; a primary evidence designation must reference rather than
  duplicate them.
- Existing terminal states remain closed unless a new evidence event or the newly
  ratified, narrowly typed correction authority applies.
- Consumers that do not understand the additive field require versioned compatibility
  handling; absence in historical records means `NOT RECORDED UNDER PRIOR VERSION`,
  not noncompliance.
- Release notes must identify the correction-path semantic change, all-eight-decision
  applicability, explicit-none behavior, and compatibility treatment.
- Migration instructions are required for output/state consumers but must not rewrite
  historical records.

No schema, contract, registry, validator, runtime, or migration is implemented here.

## 25. Remaining unknowns

1. Operational prevalence and harm of Decision Displacement are unknown.
2. Whether a primary Next Evidence field improves time-to-evidence or decision quality
   in real runs is unknown.
3. The optimal representation of a correction event is not yet specified and must not
   be invented in canon without design and regression review.
4. Whether BUILD-as-test requires special Next Evidence wording is unresolved.
5. Partnership reversal may depend on legal commitments outside ZOOS authority.
6. The precise boundary between corrected evidence and reasoning correction requires
   adversarial fixtures.
7. No empirical case tests the burden of the proposed classifications.

## 26. Conference findings

1. Current canon already governs most substantive outcomes in Cases A-E and G-I.
2. Current canon only partially governs post-decision substitution and general
   procedural inflation; the remaining value is auditability and enforcement clarity.
3. Case F exposes a genuine conflict: correctness may require repairing an erroneous
   decision, but reasoning must not be mislabeled evidence.
4. A narrowly typed correction/supersession authority is preferable to broad reopening.
5. The authoritative decision vocabulary contains eight decisions, not five.
6. Next Evidence is useful only as a conditional primary evidence designation that
   reuses existing outputs and permits explicit closure.
7. Evidence-sequence pathways are useful guidance but do not justify a constitutional
   binary workflow.
8. The identity refinement “ZOOS minimizes ... evidence-free progress” is not supported
   by sufficient empirical evidence for ratification.
9. The proposal should be revised and narrowed before further evidence collection or
   ratification review.

## 27. Required proposal revisions

A revised proposal must:

1. narrow Decision Displacement to substitution after a governing evidence requirement
   or decision condition has been identified;
2. treat Evidence-Producing Progress as an interpretation of existing Evidence
   Supremacy rather than an identity change unless later evidence supports elevation;
3. make `MARKET_FIRST` and `SCIENCE_FIRST` non-exclusive execution guidance;
4. cover all eight canonical decisions;
5. make Next Evidence conditional and primarily an Output Contracts concern;
6. permit `NONE CURRENTLY JUSTIFIED` for terminal decisions without artificial work;
7. distinguish correction events from evidence events;
8. define a narrow material, append-only, auditable superseding-decision authority for
   outcome-invalidating reasoning or governance correction;
9. merge Evidence Before Expansion with existing minimum-complexity, Routing Before
   Building, and anti-sprawl authority;
10. retain Procedural Inflation only as a diagnostic anti-pattern;
11. reduce required canonical impact to Execution, Evidence, Knowledge, and Output,
    with Constitution optional and Invocation/Council unchanged;
12. specify compatibility, migration, release notes, and regressions; and
13. state that simulated cases establish semantic behavior, not operational prevalence.

## 28. Level 3 evidence sufficiency

The Level 3 requirement for **sufficient supporting evidence is not satisfied for
ratification**.

The evidence supports revision because:

- tracked authority establishes a specific audit gap;
- one actual repository record demonstrates current anti-sprawl effectiveness and
  therefore supports narrowing;
- comparative Cases A-I show which proposed concepts add semantic value and which only
  restate current canon; and
- Case F proves an internal semantic conflict requiring resolution.

The evidence does not support ratification because:

- nine simulated cases are not proof of real-world prevalence or improvement;
- no tracked operational case series shows decision displacement frequency or harm;
- no comparative run evidence shows improved decision quality or reduced unnecessary
  work; and
- correction semantics have not been tested against adversarial fixtures.

After revision, evidence collection should include real or replayable cases comparing
current canon with the narrowed rules, including false-positive burden, terminal-state
integrity, time-to-decisive-evidence, and correction accuracy. No numeric threshold
should be invented before observations exist.

## 29. Ratification readiness

The amendment is **not ready for Level 3 ratification preparation** in its current
form. It is ready for a revised Level 3 amendment proposal that incorporates the
conference findings and defines the minimum evidence plan.

Before ratification preparation, the revised proposal must receive:

- tracked supporting and contradictory cases;
- executed regressions for all eight decisions and six change classes;
- challenger review of the correction path;
- compatibility and migration validation;
- a complete versioned decision record;
- release notes;
- named ratifier and effective date; and
- explicit human ratification.

No recommendation below authorizes canonical or runtime implementation.

## 30. Final recommendation

The conference resolves the prior `CONFERENCE REQUIRED` disposition. Current canon is
stronger than the proposal assumed, but a narrower post-decision audit and correction
gap remains. Revision is justified; ratification is not.

**AUTHORIZE REVISED LEVEL 3 AMENDMENT PREPARATION**

This recommendation has no canonical force and does not authorize implementation.
