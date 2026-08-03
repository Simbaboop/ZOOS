---
title: "ZOOS–CTIS Canonical Coupling Architecture Proposal"
system: "ZOOS"
version: "1.0"
status: "PROPOSED - NON-CANONICAL"
authority: "ZOOS Constitution and Canonical Execution Specification"
baseline_branch: "feature/zoos-ctis-coupling"
baseline_commit: "d94b57cdb7955afa565e65d0faf9b2d0af2a1bcd"
baseline_tag: "zoos-phase4-p4-p2-prerequisites-accepted"
proposal_date: "2026-08-03"
scope: "Independent and coupled ZOOS–CTIS operation"
change_policy: "Explicit cross-system governance acceptance required before contracts or implementation"
---

# ZOOS–Capability and Transformation Intelligence System (CTIS) Canonical Coupling Architecture Proposal v1.0

## 1. Status and control metadata

This document is an architecture and governance proposal only. It is not canon,
an interface contract, an adapter specification, implementation authority, or a
runtime coupling mechanism.

| Control | Value |
|---|---|
| Repository | `C:\SimbaDev\ZOOS` |
| Branch | `feature/zoos-ctis-coupling` |
| Baseline commit | `d94b57cdb7955afa565e65d0faf9b2d0af2a1bcd` |
| Baseline tag | `zoos-phase4-p4-p2-prerequisites-accepted` |
| Starting tree | Clean |
| Proposal status | `PROPOSED - NON-CANONICAL` |
| Runtime implementation | Not authorized |

### CTIS terminology and naming

- **Canonical full name:** Capability and Transformation Intelligence System
- **Canonical acronym:** CTIS
- **Short functional description:** capability, transformation, dependency,
  scenario, and governed forecasting intelligence
- **First-reference rule:** governing artifacts must use the full name followed
  by the acronym at first occurrence; subsequent references may use CTIS.

This naming clarification does not constitute the missing CTIS canonical
authority required by C0-A1. It does not resolve:

- CTIS identity authority;
- CTIS constitutional purpose;
- CTIS output contracts;
- CTIS forecast governance;
- CTIS validation rules;
- CTIS versioning;
- the 25-governed-forecast requirement.

## 2. Baseline

The branch, commit, annotated starting tag, and clean working tree were verified
before drafting. The proposal is the only authorized repository change.

The ZOOS repository contains:

- the ZOOS Constitution and modular canonical family;
- one preserved legacy routing rule: long-horizon transition forecasts route to
  CTIS;
- SIMYLE reference demonstrations and generic ecosystem routing language;
- no tracked CTIS canonical specification, contract, schema, adapter, or runtime.

Therefore this proposal may define the ZOOS-side coupling boundary and proposed
cross-system agreement, but it may not represent unverified CTIS internals as
already ratified CTIS canon.

## 3. Governing authorities

Inspected completely:

1. `00_Constitution/ZOOS_Constitution_v1.0.md`;
2. `01_Execution/ZOOS_Canonical_Execution_Specification_v1.0.md`;
3. `02_Engines/ZOOS_Engine_Specification_v1.0.md`;
4. `04_Evidence/ZOOS_Evidence_and_Validation_Specification_v1.0.md`;
5. `05_Invocation/ZOOS_Invocation_Standard_v1.0.md`;
6. `06_Output/ZOOS_Output_Contracts_v1.0.md`;
7. `07_Knowledge/ZOOS_Knowledge_and_State_Specification_v1.0.md`;
8. Freeze, Amendment, and Regression governance;
9. `00_Canonical/Routing_Rules.md`;
10. SIMYLE reference implementation and current routing evidence.

Authority order is Constitution, accepted system canon, accepted cross-system
agreement, subordinate contracts, thin adapters, then reports. A router or adapter
never becomes a reasoning authority.

The stated CTIS capability ownership and the rule prohibiting platformization
before 25 governed forecasts are treated as proposed cross-system premises pending
exact CTIS-side authority citation during C0 acceptance preparation.

## 4. Problem statement

ZOOS can determine whether an opportunity deserves action, while a justified
opportunity may still lack the capabilities and transformation design required
for realization. CTIS can address that second question, but naïve coupling could:

- merge two complete systems;
- let CTIS override opportunity decisions;
- let ZOOS prescribe transformation conclusions;
- convert forecasts into facts;
- leak hidden internal state;
- create shared mutable authority;
- mutate historical runs through feedback;
- produce a generalized orchestration platform before evidence supports one.

The problem is to define the smallest versioned, auditable, fail-closed handoff
between two independently complete systems.

## 5. Canonical system identities

### ZOOS identity

ZOOS is independently complete and separately invocable. It owns:

- opportunity observation and discovery;
- evidence assessment;
- structured negation and falsification;
- qualification;
- opportunity decisions;
- `REJECT`, `ROUTE`, `TEST`, `MONITOR`, and `SCALE`.

### CTIS identity

CTIS remains independently complete and separately invocable from a user-defined
capability or transformation objective. Its proposed coupling ownership is:

- capability assessment and gap analysis;
- systemic transformation analysis;
- current- and future-state modeling;
- dependency mapping;
- scenarios and governed forecasts;
- transformation sequencing;
- implementation-readiness planning.

CTIS independence means it does not require a ZOOS run when the user begins with
a capability or transformation question rather than an opportunity decision.

## 6. Separation-of-concerns decision

The governing distinction is:

> ZOOS determines whether action is justified.

> CTIS determines what capabilities and transformations would be required to
> realize an authorized opportunity or objective.

Neither system may silently assume the authority of the other. Coupling adds a
typed exchange, not a merged intelligence system.

## 7. Independent invocation modes

### ZOOS Mode

Input is an opportunity, observation, geography, market, prospect, or decision
question. Output remains a ZOOS record and decision. CTIS is not invoked.

### CTIS Mode

Input is a user-defined capability, transformation, future-state, dependency,
scenario, or implementation-readiness objective. CTIS performs its own governed
intake and produces a CTIS assessment. No ZOOS decision is implied or fabricated.

Independent modes remain the defaults when coupling adds no material value.

## 8. Coupled invocation mode

`Coupled Mode: ZOOS + CTIS` is explicit, versioned, and conditional. It may be
requested at invocation or proposed after a ZOOS decision, but it activates only
after coupling eligibility passes.

Coupled Mode does not:

- change the ZOOS decision;
- make CTIS mandatory for all ZOOS runs;
- make ZOOS mandatory for independent CTIS work;
- authorize implementation;
- create shared memory.

## 9. Decision activation matrix

| ZOOS decision | Default coupling behavior | Permitted CTIS scope | Prohibition |
|---|---|---|---|
| `REJECT` | Stop | Explicitly requested counterfactual analysis only, clearly labeled non-activation | No implementation pathway presented as authorized |
| `ROUTE` | Eligible | Capabilities required by the named destination and routing conditions | CTIS cannot change destination or declare the opportunity accepted |
| `TEST` | Eligible | Bounded test-enablement capabilities, dependencies, resources, gates, and measures | No full transformation program unless a later decision authorizes it |
| `MONITOR` | Eligible | Indicators, scenarios, dependencies, capability watch conditions, trigger readiness | Forecasts cannot become observed facts or activation authority |
| `SCALE` | Eligible | Scaling capabilities, constraints, sequencing, risk-reduction gates, transformation requirements | CTIS cannot declare validation or scaling authority absent ZOOS evidence |

Missing, unsupported, or incompatible decisions fail closed.

## 10. Coupling sequence

```text
Invocation
  → ZOOS observation and qualification
  → ZOOS decision
  → coupling-eligibility assessment
  → versioned OpportunityCapabilityHandoff
  → CTIS capability and transformation assessment
  → separately referenced CoupledIntelligenceReport
  → implementation observations
  → later feedback submitted to a new ZOOS run or explicit reassessment
```

Each arrow is a contract boundary. Historical records are referenced, never
rewritten.

## 11. Handoff architecture

Propose a versioned `OpportunityCapabilityHandoff` with only:

```yaml
handoff_id:
contract_version:
created_at:
opportunity_id:
zoos_run_id:
zoos_decision:
decision_rationale:
evidence_package_reference:
supporting_evidence_references: []
contradictory_evidence_references: []
evidence_balance:
confidence_or_calibration_state:
assumptions: []
constraints: []
risks: []
unresolved_questions: []
falsification_conditions: []
success_criteria: []
required_outcomes: []
validation_obligations: []
requested_ctis_depth:
source_system:
source_system_version:
source_contract_versions:
```

Minimum-sufficiency rules:

- references point to immutable source records;
- rationale is a bounded decision explanation, not hidden chain-of-thought;
- unresolved fields remain explicit and may block coupling;
- evidence payloads are not duplicated when stable references suffice;
- hidden engine state, internal prompts, private deliberation, credentials, and
  unrelated personal data are prohibited;
- requested depth constrains cost and scope but cannot prescribe CTIS conclusions.

## 12. CTIS response architecture

Propose a versioned `CapabilityTransformationAssessment`:

```yaml
assessment_id:
contract_version:
handoff_reference:
ctis_run_id:
source_system:
source_system_version:
current_state:
target_state:
capability_inventory: []
capability_gaps: []
dependencies: []
constraints: []
scenarios: []
forecast_records: []
resource_requirements: []
implementation_pathways: []
sequencing: []
milestones: []
risk_reduction_gates: []
validation_measures: []
unknowns: []
feedback_observations: []
```

Every material assertion carries one epistemic class:

- observed fact;
- sourced fact;
- assumption;
- hypothesis;
- scenario;
- estimate;
- forecast;
- unresolved condition.

Forecasts identify forecast ID, issue date, horizon, assumptions, falsifier,
expected resolution event, outcome link when resolved, and calibration status.

## 13. Coupled-report boundary

`CoupledIntelligenceReport` is a reference envelope, not a new reasoning
authority. It may reference:

- the ZOOS Opportunity Record;
- the `OpportunityCapabilityHandoff`;
- the CTIS `CapabilityTransformationAssessment`.

It may add identifiers, versions, timestamps, status, compatibility result, and a
human-readable navigation summary. It must not paraphrase in a way that changes,
merges, reconciles, or overwrites either system's conclusion. Conflicts remain
visible as separately attributed conclusions.

## 14. Authority model

- ZOOS cannot prescribe CTIS conclusions.
- CTIS cannot override a ZOOS opportunity decision.
- A coordinator/router cannot rewrite either output.
- CTIS cannot silently repair missing ZOOS evidence.
- ZOOS cannot treat CTIS forecasts, estimates, or scenarios as observed facts.
- CTIS implementation observations do not retrospectively validate a ZOOS claim.
- Feedback cannot mutate historical runs.
- Changed evidence creates a new run or explicitly versioned reassessment.
- Every handoff names exact system and contract versions.
- Human authorization remains required wherever either system requires it.

## 15. Routing ownership

Options assessed:

| Option | Assessment |
|---|---|
| SIMYLE Ecosystem Router | Correct ecosystem-level policy owner if its authority and interface are canonically established |
| Narrow coupling coordinator | Minimum sufficient physical mechanism; stateless and version-aware |
| New orchestration framework | Rejected as premature and duplicative |

Recommendation: routing policy belongs to the SIMYLE Ecosystem Router, subject to
exact authority verification. Physical exchange should use a narrow, stateless
ZOOS–CTIS coupling coordinator registered under that router. If router authority
is not available at C1, the coordinator may be specified as an isolated boundary
component but may not claim ecosystem-wide routing authority.

The coordinator may validate eligibility and versions, transmit immutable
references, invoke an explicitly selected system, and assemble the reference
envelope. It cannot reason, infer missing values, select decisions, or transform
semantic content.

## 16. Evidence and forecast semantics

ZOOS evidence retains its ZOOS classification and provenance. CTIS receives
references and declared balance; it cannot upgrade evidence status.

CTIS forecasts remain forecasts. Each must be traceable, falsifiable, linked to a
resolution event, and later linked to an observed outcome without rewriting the
original forecast. Calibration separates forecast quality from opportunity
decision quality.

Preserve the CTIS empirical rule:

> No CTIS platformization before at least 25 governed forecasts have been
> recorded and evaluated.

The 25 records must be eligible forecasts under one governed method, not scenarios
or estimates relabeled after the fact. The threshold permits empirical review; it
does not automatically authorize platformization.

## 17. Feedback and historical immutability

Implementation observations are new records with provenance, time, source,
limitations, and links to the assessment and originating handoff. They may trigger:

- a new ZOOS run when opportunity evidence changed;
- a CTIS reassessment when capability conditions changed;
- both, with separate identifiers.

No feedback endpoint edits an old ZOOS decision, handoff, CTIS assessment, or
forecast. Supersession is append-only and explicit.

## 18. Compatibility and versioning

- Contracts use semantic versions.
- Unknown major versions fail closed.
- Minor versions are accepted only under declared backward compatibility.
- Producers emit exact system, runtime, and contract versions.
- Consumers preserve the received source version.
- Adapters are version-pair-specific and auditable.
- No silent coercion, field invention, or lossy downgrade is allowed.
- Reference envelopes declare all component versions independently.
- Compatibility matrices belong to the interface-contract phase, not this
  proposal.

## 19. Failure model

Coupling fails closed when:

- the ZOOS decision is missing, unsupported, or not coupling-eligible;
- required evidence references are absent or unavailable;
- contract or system versions are incompatible;
- a required handoff field is unresolved;
- CTIS would need to invent opportunity evidence;
- either system's authority would be crossed;
- facts, assumptions, scenarios, estimates, and forecasts cannot be distinguished;
- feedback would mutate history;
- the router/coordinator would need semantic discretion;
- confidentiality or authorization boundaries cannot be satisfied.

Failure returns structured diagnostics and a safe result such as remain
independent, request missing evidence, route for governance review, or monitor. It
does not silently fall back to a coupled run.

## 20. Security and information boundaries

- Exchange minimum sufficient fields and stable references.
- Do not expose hidden prompts, chain-of-thought, credentials, secrets, or
  unrelated internal state.
- Authenticate system identity and preserve source versions.
- Authorize access to referenced evidence independently from handoff access.
- Apply confidentiality and retention classifications end to end.
- Log identifiers, hashes, versions, outcomes, and diagnostic codes rather than
  duplicating sensitive payloads.
- Reject confused-deputy requests that ask one system to exercise the other's
  authority.
- Treat external links and forecasts as untrusted until governed validation.

## 21. Anti-sprawl laws

Prohibited:

- merging ZOOS and CTIS;
- shared mutable internal state;
- direct internal-object access;
- duplicated opportunity logic in CTIS;
- duplicated capability/transformation logic in ZOOS;
- monolithic cross-system databases;
- agent swarms;
- plugin frameworks;
- generalized orchestration platforms;
- autonomous coupling by default;
- a second evidence or calibration authority;
- platformization before governed forecast evidence;
- contract fields without a demonstrated coupling need.

## 22. Validation cases

| Case | ZOOS focus | CTIS focus | Required challenge |
|---|---|---|---|
| Zimbabwe AI procurement-compliance software | Evidence, regulatory opportunity, TEST/ROUTE decision | Procurement, data, compliance, deployment capabilities | Missing/contradictory regulatory evidence must block invention |
| SME operational leakage | Leakage hypothesis and bounded TEST | Test instrumentation, workflow, skills, data-enablement | CTIS must not expand a bounded test into transformation authority |
| Executive employment acquisition | Opportunity qualification and route/test decision | Candidate-market, networking, positioning, transition capabilities | Personal data minimization and estimate/fact separation |
| SADC data acquisition infrastructure | Strategic opportunity, evidence, route/monitor/scale | Cross-border capabilities, dependencies, scenarios, sequencing | Forecast uncertainty, sovereignty, and incompatible versions |
| GinzaAIpro capability planning | Product opportunity decision | Current/target capabilities, gaps, milestones, gates | No circular use of CTIS forecasts as ZOOS evidence |

Each case must also test independent ZOOS, independent CTIS, eligible coupling,
ineligible coupling, incompatible versions, missing references, and immutable
feedback.

## 23. Implementation phases

These phases are proposed, not authorized:

### C0 — Canonical architecture

Accept system identities, authority distinction, modes, sequence, ownership,
forecast boundary, and conference resolutions.

### C1 — Interface contracts

Define and validate the handoff, assessment, and reference-envelope contracts.
No adapters or runtime.

### C2 — Invocation and activation semantics

Define explicit mode selection, eligibility matrix, refusal diagnostics, depth,
and human-authorization boundaries.

### C3 — Thin adapters and reference-envelope assembly

Implement version-pair-specific, stateless adapters and the minimum coordinator.
No semantic reasoning in routing.

### C4 — Controlled case validation

Execute the five bounded cases, negative cases, authority-crossing tests, and
independent-mode regressions.

### C5 — Calibration and empirical review

Evaluate coupling outcomes and CTIS forecasts. Platformization remains prohibited
until at least 25 governed forecasts are recorded and evaluated and a separate
governance decision is accepted.

Every phase needs a separate proposal/task, exact baseline, allowlist, validation,
acceptance record, and owner authorization.

## 24. Risks and mitigations

| Risk | Mitigation |
|---|---|
| CTIS overrides ZOOS decision | Immutable decision reference and activation matrix |
| ZOOS dictates transformation | Outcome request only; CTIS conclusions remain independent |
| Forecast presented as fact | Mandatory epistemic class and forecast record |
| Missing evidence silently repaired | Fail-closed handoff validation |
| Router becomes reasoning authority | Stateless mechanical coordinator contract |
| Shared mutable state creates hidden coupling | Reference exchange and separate stores |
| Feedback rewrites history | Append-only new-run/reassessment rule |
| Version drift | Exact versions and compatibility matrix |
| Sensitive internal state leaks | Minimum fields, references, access control |
| Coupling becomes default | Independent modes remain complete and preferred |
| Premature platformization | 25 evaluated governed forecasts plus separate approval |
| Architecture sprawl | Six gated phases and no framework authority |
| CTIS premises lack tracked authority here | Resolve exact CTIS canon at C0 acceptance preparation |

## 25. Conference flags

### `ZOOS-CTIS-CF-001` — CTIS authority citation

The ZOOS repository does not contain tracked CTIS canon. Before C0 acceptance can
claim a bilateral canonical agreement, governance must identify the exact CTIS
canonical source, version, owner, and acceptance evidence, or explicitly ratify
the listed CTIS identity and empirical rule through an authorized cross-system
record.

Status: **OPEN — acceptance-preparation requirement; not a drafting blocker**.

### `ZOOS-CTIS-CF-002` — SIMYLE router authority

SIMYLE exists here as a reference routing demonstration, not a canonical router
contract. C0 acceptance must identify its governing authority or assign the narrow
coordinator only local coupling scope.

Status: **OPEN — must resolve before C2/C3; not a C0 proposal blocker**.

No implementation-level conference is resolved by this proposal.

## 26. Knowledge capture

Each future coupled case records:

- invocation mode and eligibility result;
- exact ZOOS, CTIS, and contract versions;
- immutable source references and hashes;
- decision and activation rule;
- handoff and assessment IDs;
- evidence balance and unresolved conditions;
- scenario/estimate/forecast classifications;
- coordinator diagnostics;
- implementation observations;
- later run or reassessment links;
- outcome and forecast-resolution links;
- authority violations and refusals;
- lessons without promoting operational learning into canon.

## 27. Acceptance criteria

C0 governance acceptance requires:

- explicit recognition that both systems are independently complete;
- ratification of the governing distinction;
- three invocation modes and fail-closed activation matrix;
- minimum handoff and assessment boundaries;
- reference-envelope status for the coupled report;
- historical immutability and epistemic separation;
- resolution or accepted disposition of both conference flags;
- exact CTIS authority and forecast-rule provenance;
- routing ownership bounded without a new framework;
- independent-mode regression requirements;
- explicit statement that C1–C5 remain unauthorized;
- governance, terminology, link, and full repository validation;
- owner acceptance through a tracked record.

## 28. Authorization recommendation

**AUTHORIZE C0 GOVERNANCE ACCEPTANCE PREPARATION**
