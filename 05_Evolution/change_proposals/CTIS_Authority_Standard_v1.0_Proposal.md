---
title: "Capability and Transformation Intelligence System Authority Standard v1.0 Proposal"
system: "CTIS"
version: "1.0"
status: "PROPOSED - NON-CANONICAL"
authority: "Accepted ZOOS-CTIS C0 Authority Resolution and Governance Artifact Preparation"
baseline_branch: "feature/zoos-ctis-coupling"
baseline_commit: "fe626e9efa7aed8178cd1473561024ab4b00e58b"
baseline_tag: "zoos-ctis-c0-authority-resolution-accepted"
proposal_date: "2026-08-06"
scope: "Minimum sufficient authority architecture for CTIS"
implementation_authorized: false
---

# Capability and Transformation Intelligence System Authority Standard v1.0 Proposal

## 1. Status and control metadata

This is a governance proposal for the future Capability and Transformation
Intelligence System (CTIS) Authority Standard v1.0. It is not the standard,
canon, a runtime specification, a contract, a schema, a forecast record, or
implementation authority.

| Control | Value |
|---|---|
| Repository | `C:\SimbaDev\ZOOS` |
| Branch | `feature/zoos-ctis-coupling` |
| Baseline commit | `fe626e9efa7aed8178cd1473561024ab4b00e58b` |
| Baseline tag | `zoos-ctis-c0-authority-resolution-accepted` |
| Starting tree | Clean |
| Proposal status | `PROPOSED - NON-CANONICAL` |
| Final standard | Not created; separately reviewed preparation proposed |
| Runtime implementation | Not authorized |

## 2. Baseline

The local branch, full commit, baseline tag, synchronized state supplied by the
owner, and clean working tree were verified before drafting. The sole authorized
repository change is this proposal.

The [C0 authority-resolution acceptance](../accepted_changes/Accept_ZOOS_CTIS_C0_Authority_Resolution_and_Governance_Artifact_Preparation_v1.0.md)
authorizes preparation of this proposal first. It does not authorize the final
standard, coordinator proposal, interfaces, runtime, storage, or platformization.

## 3. Governing authorities

The proposal is bounded by:

1. [ZOOS-CTIS C0 architecture proposal](ZOOS_CTIS_Canonical_Coupling_Architecture_Proposal_v1.0.md)
   and [C0 acceptance](../accepted_changes/Accept_ZOOS_CTIS_Canonical_Coupling_Architecture_C0_v1.0.md);
2. [C0 authority-resolution proposal](ZOOS_CTIS_C0_Authority_Resolution_Proposal_v1.0.md)
   and [authority-resolution acceptance](../accepted_changes/Accept_ZOOS_CTIS_C0_Authority_Resolution_and_Governance_Artifact_Preparation_v1.0.md);
3. [ZOOS Constitution](../../00_Constitution/ZOOS_Constitution_v1.0.md);
4. [ZOOS Evidence and Validation Specification](../../04_Evidence/ZOOS_Evidence_and_Validation_Specification_v1.0.md);
5. [ZOOS Knowledge and State Specification](../../07_Knowledge/ZOOS_Knowledge_and_State_Specification_v1.0.md);
6. [ZOOS Invocation Standard](../../05_Invocation/ZOOS_Invocation_Standard_v1.0.md);
7. [ZOOS Output Contracts](../../06_Output/ZOOS_Output_Contracts_v1.0.md);
8. [ZOOS Dynamic Council Specification](../../03_Council/ZOOS_Dynamic_Council_Specification_v1.0.md);
9. [Routing Rules](../../00_Canonical/Routing_Rules.md),
   [Anti-Sprawl Laws](../../00_Canonical/Anti_Sprawl_Laws.md), and
   [Controlled Self-Evolution](../../00_Canonical/Controlled_Self_Evolution.md);
10. [Canonical Freeze Policy](../../08_Governance/ZOOS_Canonical_Freeze_Policy_v1.0.md),
    [Amendment Process](../../08_Governance/ZOOS_Amendment_Process_v1.0.md), and
    [Regression Policy](../../08_Governance/ZOOS_Regression_Policy_v1.0.md);
11. ZOOS-side COSMOS, HCOD, HCIS, and IGL relationships in the Constitution,
    Execution, Council, and accepted Phase 4 governance records;
12. [GinzaAIpro application boundary](../../01_Applications/GinzaAIpro/README.md)
    and [SIMYLE non-canonical reference boundary](../../09_Reference_Implementations/README.md).

No standalone COSMOS, HCOD, HCIS, IGL, GinzaAIpro, or SIMYLE constitution is
invented here. Repository evidence and higher authority retain veto power.

## 4. Problem statement

The accepted coupling architecture requires CTIS to be independently complete,
but no standalone authority presently governs its identity, semantic classes,
forecast discipline, validation, immutability, or platformization boundary. A
broad constitution or platform specification would be premature; leaving the
authority implicit would permit forecasts to become facts, capability opinions
to masquerade as evidence, and transformation recommendations to become hidden
implementation authority. The solution is a compact, explicit Authority Standard.

## 5. Canonical identity

- **Full name:** Capability and Transformation Intelligence System;
- **Acronym:** CTIS;
- **Identity:** an independently invocable, evidence-governed capability and
  transformation intelligence system.

CTIS evaluates capability state, gaps, dependencies, constraints, transformation
pathways, scenarios, and governed forecasts. It does not determine whether an
opportunity is justified; that remains ZOOS authority.

## 6. Purpose

CTIS exists to make capability and transformation reasoning explicit,
evidence-linked, falsifiable, auditable, and safer to act upon. It determines
what would be required to move from an evidenced current state toward a declared
target state, what could prevent that movement, and what observations would
defeat or revise the pathway.

## 7. Governing questions

CTIS must answer:

1. What capabilities currently exist?
2. What capabilities are missing?
3. What dependencies constrain transformation?
4. What future states are plausible?
5. What scenarios should be considered?
6. What forecasts are justified?
7. What sequence of changes reduces execution risk?
8. What evidence would invalidate the proposed pathway?

## 8. Scope

The minimum authority domains for the final standard are identity, purpose,
scope, independent and coupled invocation, inputs, outputs, capability and gap
semantics, transformation, dependencies, constraints, current and target states,
scenarios, forecasts, epistemic distinctions, confidence, calibration, forecast
eligibility and evaluation, immutability, versioning, validation, failure,
anti-sprawl, platformization, ecosystem relationships, professional boundaries,
security, and knowledge capture.

CTIS authority is assessment and recommendation authority only.

## 9. Explicit non-goals

The standard must not:

- decide whether an opportunity is justified;
- override or reinterpret a ZOOS decision;
- authorize implementation, expenditure, deployment, or regulated action;
- duplicate ZOOS evidence qualification or COSMOS outcome modeling;
- define a runtime, database, UI, agent system, plugin framework, or broad
  enterprise-architecture platform;
- create coupling contracts or coordinator authority;
- create numeric confidence without an accepted calibration basis;
- establish external-system authority absent tracked evidence.

## 10. Independent invocation

A minimum independent CTIS invocation contains:

```yaml
objective:
current_state:
target_state_or_desired_outcome:
scope:
time_horizon:
known_constraints: []
evidence_supplied: []
requested_depth:
requested_output:
```

The objective must be an accepted capability, transformation, future-state,
dependency, scenario, or readiness question. No ZOOS decision is implied.
Required current-state evidence must be identified and validated. Materially
missing current-state evidence causes fail-closed status, not invented state.

## 11. Coupled invocation

In Coupled Mode, CTIS may later receive a versioned
`OpportunityCapabilityHandoff`. The final standard must require:

- immutable reference to the ZOOS decision and source run;
- handoff and contract-version validation;
- preserved evidence provenance and balance;
- explicit unresolved conditions;
- no silent evidence repair;
- no reinterpretation, upgrading, or downgrading of the ZOOS decision;
- activation consistent with the accepted decision matrix;
- explicit `COUNTERFACTUAL - NON-ACTIVATING` labeling after `REJECT`.

The future handoff contract is not created by this proposal.

## 12. Input classes

Minimum CTIS input classes are:

- accepted objective;
- observed current-state data;
- target state or desired outcome;
- capability records and ownership information;
- dependencies and constraints;
- time horizon and boundary conditions;
- evidence references and source limitations;
- assumptions and hypotheses;
- scenario premises;
- prior forecasts and evaluations when relevant;
- ZOOS handoff references in Coupled Mode;
- requested depth and output;
- source-system and authority versions.

Each input must preserve its epistemic class and provenance.

## 13. Output classes

Recommend these minimum logical output classes for later contract assessment:

| Output class | Purpose | Minimum boundary |
|---|---|---|
| `CapabilityAssessment` | Evidence-linked current capability state | No implementation authorization |
| `CapabilityGapRecord` | Difference between current and target capability | No assumed owner or remedy |
| `DependencyMap` | Typed dependencies and failure consequences | No hidden causal certainty |
| `TransformationScenario` | Bounded alternative pathway | Not a forecast by default |
| `TransformationRoadmap` | Recommended sequence and gates | Recommendation only |
| `ForecastRecord` | Falsifiable future proposition | Immutable after issue |
| `ForecastEvaluation` | Outcome-linked assessment of a forecast | Separate from issued record |
| `CapabilityTransformationAssessment` | Reference-level synthesis of the above | Does not merge epistemic classes |

These are candidate semantic outputs, not contracts created or authorized here.
The final standard must use only outputs necessary to preserve authority and audit.

## 14. Capability semantics

A capability is the evidenced ability of an identified actor, organization,
vehicle, or system to perform a bounded function under stated conditions.

Minimum vocabulary:

- **existing capability:** currently evidenced and available;
- **partial capability:** some required ability exists, with declared limits;
- **missing capability:** required ability is not evidenced as present;
- **enabling capability:** makes another capability or pathway possible;
- **dependent capability:** requires another capability or condition;
- **constrained capability:** exists but is limited by a named constraint;
- **obsolete capability:** no longer fit for the declared objective or conditions;
- **target capability:** required future ability linked to the target state;
- **capability owner:** accountable actor or system, or `UNRESOLVED`;
- **capability evidence:** source-linked support for capability status;
- **capability maturity:** bounded qualitative readiness description;
- **capability risk:** evidence-linked threat to availability, adequacy, or use.

No complex maturity ladder or numeric score is authorized without evidence that
it changes decisions or improves calibration.

## 15. Capability-gap semantics

A capability gap is the evidence-linked difference between capability required
by a target state and capability supported in the current state. A gap record
must identify required capability, observed state, target state, evidence,
owner, dependencies, constraints, consequence, uncertainty, and validation need.

A missing record is not proof of a missing capability. Unknown ownership or
insufficient evidence remains `UNRESOLVED`. Gaps must not silently become projects.

## 16. Current-state semantics

Current state is a dated, scoped, evidence-linked representation of capabilities,
processes, technology, governance, resources, behavior, dependencies, constraints,
and outcomes presently observed. It must distinguish observations from inferences
and identify freshness, source, limitations, unknowns, and contradictions.

Materially absent current-state evidence blocks authoritative transformation or
forecast output.

## 17. Target-state semantics

Target state is a declared desired future condition with scope, owner, horizon,
observable outcomes, constraints, and authorization status. It may originate from
an accepted independent objective or a ZOOS handoff. A target state is not a
forecast that it will occur and not authority to implement it.

## 18. Transformation semantics

Transformation is a governed transition from a current state toward a target state
through one or more of:

- capability changes;
- dependency changes;
- process changes;
- technology changes;
- governance changes;
- resource changes;
- behavioral or organizational changes;
- validation gates.

A transformation recommendation must identify sequencing, dependencies,
constraints, risks, gates, evidence needs, unknowns, and falsification conditions.
It does not authorize implementation.

## 19. Dependency semantics

A dependency is a typed condition, capability, actor, resource, decision, or
external state whose availability, sequence, or failure materially affects a
pathway, scenario, or forecast. Record source, owner, required state, timing,
criticality, uncertainty, and failure consequence. Missing critical dependencies
remain unresolved and may block output.

## 20. Constraint semantics

A constraint is an evidenced or explicitly assumed boundary limiting possible
states or pathways. Classes may include legal, regulatory, financial, technical,
human, organizational, temporal, geographic, security, data, and authority
constraints. Each constraint records source, scope, force, duration, affected
elements, confidence status, and validation need. CTIS must not silently relax it.

## 21. Scenario semantics

A scenario is a bounded alternative future-state pathway used to examine how
different premises affect capabilities and transformation. Each scenario must
identify:

- assumptions;
- dependencies;
- triggers;
- risks;
- expected consequences;
- observable indicators;
- failure conditions;
- horizon and scope.

A scenario is not a forecast unless a distinct falsifiable proposition, horizon,
expected outcome, and evaluation condition are explicitly recorded.

## 22. Forecast semantics

A governed forecast is a dated, falsifiable proposition about an observable future
state over a declared horizon. It must be based on cited evidence, assumptions,
dependencies, indicators, expected outcome, and a falsification condition. A
forecast is not a fact, scenario, aspiration, estimate, recommendation, or
implementation decision. Issuance is not validation.

Forecast types must be bounded by the final standard and may not exist merely to
inflate the platformization threshold. A proposition that is not observable or
falsifiable is ineligible.

## 23. Forecast record

Recommend this minimum record:

```yaml
forecast_id:
ctis_run_id:
proposition:
forecast_type:
issue_date:
observation_horizon:
evidence_basis: []
assumptions: []
dependencies: []
indicators: []
expected_outcome:
falsification_condition:
observation_due_date:
actual_outcome:
evaluation_status:
evaluation_date:
calibration_result:
source_system_version:
authority_status:
```

At issue, outcome and evaluation fields remain unresolved. The final standard
must govern required fields and semantics; this proposal does not create a schema.

## 24. Forecast lifecycle

Minimum statuses:

```text
DRAFT
ISSUED
OBSERVATION_PENDING
OBSERVED
EVALUATED
SUPERSEDED
```

Rules:

- `DRAFT` is editable and ineligible for threshold counting;
- `ISSUED` freezes the proposition, basis, assumptions, horizon, and expected
  outcome;
- `OBSERVATION_PENDING` means the resolution event is not yet available;
- `OBSERVED` links the actual outcome without judging forecast performance;
- `EVALUATED` records governed comparison and calibration result;
- `SUPERSEDED` preserves the immutable forecast and links its successor.

Only governed, recorded, outcome-linked, observed, evaluated, and reviewed
forecasts may count toward the 25-forecast threshold.

## 25. Evidence and assumption distinctions

The final standard must preserve explicit, non-promotable categories:

| Category | Meaning |
|---|---|
| Fact | Claim treated as established under a named authority and context |
| Observation | Dated recorded occurrence or measurement |
| Evidence | Source-linked information assessed for relevance and limitations |
| Assumption | Declared premise not established as evidence |
| Hypothesis | Testable explanatory or causal claim |
| Scenario | Bounded alternative configuration or pathway |
| Estimate | Approximate value produced under declared method and uncertainty |
| Forecast | Falsifiable proposition about an observable future state |
| Recommendation | Proposed course or pathway |
| Implementation decision | Human-authorized commitment outside CTIS authority |
| Observed outcome | Later recorded result linked to a prior proposition or action |

No category may be silently promoted into another. Every material assertion must
carry one class, source or basis, and limitations.

## 26. Confidence and calibration boundaries

Until CTIS has an accepted statistical calibration model, confidence must be
qualitative, stage-based, and marked uncalibrated. Unsupported percentages are
prohibited. Evidence quality, model certainty, forecast confidence, pathway
readiness, and decision authority are distinct.

Calibration compares issued forecasts with outcome-linked observations after the
declared horizon. It must preserve forecast cohort, method version, base-rate
availability, error measure, resolution status, and limitations. It must not
retroactively alter forecasts or validate implementation quality. Statistical
confidence requires a separately accepted calibration method and sufficient
resolved empirical records.

## 27. Historical immutability

Issued forecasts, assessments, scenarios, evidence references, and source versions
are immutable. Later evidence creates an observation, evaluation, reassessment,
or superseding record. A successor links to the prior identifier and records reason,
actor, date, and authority. No correction may erase what was known, assumed, or
predicted at issue time.

## 28. Validation obligations

The final standard must require validation of:

- authority and objective;
- current-state evidence sufficiency and freshness;
- target-state observability;
- capability status, owner, and evidence;
- gap derivation;
- dependency and constraint completeness;
- epistemic classification;
- scenario/forecast separation;
- forecast falsifiability, horizon, and due date;
- evidence and contradictory evidence;
- unresolved conditions;
- historical immutability and supersession links;
- version compatibility;
- professional and security boundaries;
- output completeness and explicit omissions;
- platformization threshold eligibility.

Validation must fail closed on missing required authority or evidence. Model
agreement is not validation.

## 29. Failure model

CTIS must stop, refuse, or mark output unresolved when:

- current-state evidence is materially missing;
- capability ownership is unknown where ownership is consequential;
- dependency data is contradictory;
- a forecast proposition is not falsifiable;
- time horizon is absent;
- expected outcome is not observable;
- evaluation criteria are undefined;
- scenario and forecast categories are confused;
- system authority would be crossed;
- implementation would require unsupported certainty;
- a required version is incompatible;
- professional or security boundaries cannot be satisfied.

Failure returns structured reasons, missing evidence, affected output, and a safe
next action. It never silently repairs data or downgrades required validation.

## 30. Versioning

The final standard must use semantic versioning. Unknown major versions fail
closed. Minor compatibility must be declared. Accepted versions are immutable and
anchored by a commit and acceptance tag. Semantic changes require a versioned
proposal, impact analysis, challenger review, regression validation, ratification,
and accepted-change record. Historical records preserve their source-system and
authority versions.

## 31. Platformization threshold

No CTIS platformization may be authorized before at least 25 forecasts have each
been governed, recorded, outcome-linked, observed, evaluated, and reviewed.
Issuing 25 forecasts does not satisfy the rule. Reaching 25 does not automatically
authorize platformization.

A separate evidence-gated decision must then select exactly one disposition:

- `KEEP MANUAL`;
- `BUILD RECORDING TOOL`;
- `BUILD LIMITED ANALYSIS TOOL`;
- `AUTHORIZE CONTROLLED CTIS RUNTIME`;
- `REJECT PLATFORMIZATION`.

That decision must assess forecast performance, process reliability, authority
violations, operational burden, data requirements, risk, and minimum sufficient
technology. This proposal authorizes none of these outcomes.

## 32. Ecosystem relationships

| System | Preserved boundary |
|---|---|
| ZOOS | Owns opportunity observation, evidence challenge, qualification, and whether action is justified |
| CTIS | Owns capability and transformation assessment within the accepted objective |
| COSMOS | Owns outcome and system modeling where established; CTIS must not duplicate its state-transition modeling authority |
| HCOD | Owns human capability doctrine and responsible advancement where established; CTIS routes material human implications |
| HCIS | Owns constitutional significance and principle governance where established; CTIS cannot resolve constitutional authority |
| IGL | Governs engineering lifecycle discipline where accepted; CTIS recommendations do not bypass lifecycle gates |
| GinzaAIpro | May provide operational evidence or an implementation environment; CTIS cannot authorize its roadmap, deployment, or expenditure |
| SIMYLE | Provides ecosystem context only in this repository; it has no automatic CTIS or coupling authority |

The final standard must cite actual authority where present and mark external or
missing authority unresolved. It must not invent relationships to complete a model.

## 33. Professional boundaries

CTIS must distinguish strategic analysis and technical planning from legal, tax,
accounting, lending, investment, medical, engineering-certification, or other
regulated professional judgment. It may identify a need for qualified verification,
record the boundary, and stop or condition its recommendation. It must not
impersonate a licensed authority, characterize analysis as professional advice,
or treat unverified regulated conclusions as evidence.

## 34. Security and information boundaries

Use minimum sufficient data and governed references. Preserve provenance,
confidentiality, retention, purpose limitation, access authority, and source
versions. Do not expose credentials, secrets, hidden prompts, chain-of-thought,
private deliberation, unrelated personal data, or mutable internal objects.
Referenced evidence requires separate access authorization. Sensitive or
regulated data absence must not be repaired through inference.

## 35. Anti-sprawl laws

Prohibited:

- merged ZOOS-CTIS engine;
- generalized enterprise-architecture platform;
- autonomous transformation execution;
- agent swarms or plugin frameworks;
- monolithic databases;
- broad UI platformization;
- unsupported numerical confidence;
- duplicated ZOOS evidence logic;
- duplicated COSMOS modeling logic;
- automatic implementation authorization;
- platformization before governed forecast evidence;
- complex capability maturity models without decision evidence;
- new output classes, scores, or components without a distinct governing need.

## 36. Knowledge capture

Every future CTIS run should preserve:

- invocation mode, objective, scope, and authority;
- exact system and standard versions;
- current and target states;
- capability inventory, owners, evidence, and gaps;
- dependencies, constraints, unknowns, and contradictions;
- scenario premises and indicators;
- immutable forecast and evaluation links;
- recommendations and authorization status;
- validation results and refusals;
- later reassessment and supersession relationships;
- calibration inputs and outcome observations;
- lessons as operational knowledge, not silent canon.

## 37. Risks and mitigations

| Risk | Consequence | Mitigation |
|---|---|---|
| CTIS judges opportunity merit | ZOOS authority is displaced | Explicit non-goal and coupled handoff boundary |
| Capability opinion becomes fact | False readiness | Evidence-linked status and unresolved state |
| Maturity-model proliferation | Complexity without decision value | Qualitative minimum vocabulary only |
| Scenario becomes forecast | Misleading certainty | Separate required semantics and records |
| Forecast becomes fact | Unsafe action | Falsifier, horizon, lifecycle, and immutable evaluation |
| Transformation recommendation authorizes action | Governance bypass | Explicit human authorization boundary |
| CTIS duplicates COSMOS | Conflicting system models | Relationship boundary and conference trigger |
| Professional advice is simulated | Regulatory and user harm | Mandatory classification, referral, and stop condition |
| Threshold is gamed | Premature platformization | Count only governed, resolved, reviewed forecasts |
| External authority is invented | Invalid ecosystem governance | Cite or mark unresolved; repository evidence has veto |
| Standard grows into platform design | Anti-sprawl failure | Compact authority-only structure and excluded implementation |

## 38. Conference flags

The mandatory conference conditions were assessed:

- CTIS scope does not materially overlap ZOOS when opportunity justification is
  excluded;
- COSMOS, HCOD, HCIS, and IGL boundaries can be preserved by routing and
  non-duplication without inventing their external authority;
- capability semantics do not require a large maturity framework;
- forecast eligibility is definable as governance semantics without runtime;
- the 25-forecast rule is consistent with accepted C0 authority resolution;
- independent CTIS invocation remains complete;
- platformization is neither necessary nor authorized;
- professional boundaries can be stated safely.

**Open conference flags: none.**

Conference becomes required if review finds material overlap, demands a complex
maturity framework, cannot define forecast eligibility without implementation,
finds conflicting higher authority, cannot preserve independent CTIS, requires
premature platformization, would invent ecosystem authority, or cannot maintain
professional boundaries.

## 39. Proposed final-standard structure

The final CTIS Authority Standard v1.0 should remain compact and contain:

1. metadata, authority, purpose, and scope;
2. identity, governing questions, and non-goals;
3. independent and coupled invocation boundaries;
4. input and output authority classes;
5. capability, gap, current-state, target-state, transformation, dependency,
   and constraint semantics;
6. scenario and forecast semantics plus forecast lifecycle;
7. epistemic distinctions, evidence, confidence, and calibration;
8. immutability, versioning, validation, and failure behavior;
9. platformization threshold and decision dispositions;
10. ecosystem, professional, security, anti-sprawl, and knowledge boundaries;
11. open questions, change control, and ratification status.

It must not include runtime architecture, schemas, database design, UI, agents,
coupling contracts, or coordinator specification.

## 40. Acceptance criteria

Authorization to prepare the final standard requires:

- exact canonical identity and authority boundary;
- all 33 required authority domains represented;
- explicit non-promotable epistemic classes;
- minimum capability vocabulary without unsupported maturity complexity;
- bounded transformation and scenario semantics;
- falsifiable forecast semantics, minimum record, and lifecycle;
- qualitative confidence until empirically calibrated;
- append-only history and supersession;
- fail-closed invocation and validation;
- the complete 25-forecast threshold and five platformization dispositions;
- preserved ZOOS, COSMOS, HCOD, HCIS, IGL, GinzaAIpro, and SIMYLE boundaries;
- professional and security boundaries;
- no open mandatory conference flag;
- challenger review and downstream-impact analysis;
- governance, terminology, link, and repository-wide validation;
- explicit owner authorization, separate acceptance record, commit, and
  immutable checkpoint before the standard gains authority.

## 41. Authorization recommendation

**AUTHORIZE CTIS AUTHORITY STANDARD v1.0 PREPARATION**

Reason: the accepted C0 authority-resolution record authorizes this proposal;
the authority can be governed through a compact standard without material overlap,
runtime assumptions, invented ecosystem authority, premature platformization, or
professional-boundary ambiguity. Preparation and acceptance of the final standard
remain separate governance actions. No implementation is authorized.
