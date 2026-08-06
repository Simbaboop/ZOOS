---
title: "ZOOS-CTIS C0 Authority Resolution Proposal"
system: "ZOOS"
version: "1.0"
status: "PROPOSED - NON-CANONICAL"
authority: "ZOOS Constitution and accepted ZOOS-CTIS Canonical Coupling Architecture Phase C0"
baseline_branch: "feature/zoos-ctis-coupling"
baseline_commit: "74cf67ae8cb9662ac10164b678ffd1336d1effb7"
baseline_tag: "zoos-ctis-coupling-c0-architecture-accepted"
proposal_date: "2026-08-06"
scope: "C0-A1 CTIS canonical authority and C0-A2 coupling coordination authority"
implementation_authorized: false
---

# ZOOS-CTIS C0 Authority Resolution Proposal v1.0

## 1. Status and control metadata

This is a tracked Level 2 governance and architecture proposal. It has no
canonical force and creates no runtime, contract, schema, adapter, router,
forecast record, storage system, or implementation authority.

| Control | Value |
|---|---|
| Repository | `C:\SimbaDev\ZOOS` |
| Branch | `feature/zoos-ctis-coupling` |
| Baseline commit | `74cf67ae8cb9662ac10164b678ffd1336d1effb7` |
| Baseline tag | `zoos-ctis-coupling-c0-architecture-accepted` |
| Starting tree | Clean |
| Proposal status | `PROPOSED - NON-CANONICAL` |
| C0-A1 status | Resolution proposed; conference and ratification required |
| C0-A2 status | Resolution proposed; conference and ratification required |
| Coupling implementation | Not authorized |

## 2. Baseline

The branch, full commit, annotated baseline tag, synchronized remote state, and
clean working tree were supplied as verified and the local branch, commit, tag,
and clean tree were reverified before drafting. The sole authorized repository
change is this proposal.

The accepted C0 architecture is authoritative for the ZOOS-side separation of
concerns, but explicitly blocks interface and implementation work until C0-A1
and C0-A2 receive separate governance resolution.

## 3. Governing authorities

The following tracked authorities and records were inspected:

1. [ZOOS Constitution v1.0](../../00_Constitution/ZOOS_Constitution_v1.0.md) -
   highest ZOOS authority for evidence, minimum complexity, human governance,
   routing, and separation of governance;
2. [ZOOS Canonical Execution Specification v1.0](../../01_Execution/ZOOS_Canonical_Execution_Specification_v1.0.md) -
   run orchestration, gates, fail-closed behavior, and HCOD/HCIS/COSMOS
   interface boundaries;
3. [ZOOS Dynamic Council Specification v1.0](../../03_Council/ZOOS_Dynamic_Council_Specification_v1.0.md) -
   multidisciplinary review, dissent preservation, and non-authorizing advice;
4. [ZOOS Invocation Standard v1.0](../../05_Invocation/ZOOS_Invocation_Standard_v1.0.md) -
   natural-language invocation, minimum sufficient routing, and auditable
   inference;
5. [ZOOS Output Contracts v1.0](../../06_Output/ZOOS_Output_Contracts_v1.0.md) -
   decision delivery and explicit evidence/unknown status;
6. [ZOOS Evidence and Validation Specification v1.0](../../04_Evidence/ZOOS_Evidence_and_Validation_Specification_v1.0.md) -
   evidence classes, falsification, qualitative confidence, and calibration;
7. [ZOOS Knowledge and State Specification v1.0](../../07_Knowledge/ZOOS_Knowledge_and_State_Specification_v1.0.md) -
   append-only decisions, supersession, provenance, and storage neutrality;
8. [Routing Rules](../../00_Canonical/Routing_Rules.md),
   [Anti-Sprawl Laws](../../00_Canonical/Anti_Sprawl_Laws.md), and
   [Controlled Self-Evolution](../../00_Canonical/Controlled_Self_Evolution.md) -
   preserved legacy routing and controlled change;
9. [Canonical Freeze Policy](../../08_Governance/ZOOS_Canonical_Freeze_Policy_v1.0.md),
   [Amendment Process](../../08_Governance/ZOOS_Amendment_Process_v1.0.md), and
   [Regression Policy](../../08_Governance/ZOOS_Regression_Policy_v1.0.md) -
   authority order, versioning, review, and validation;
10. [ZOOS-CTIS Canonical Coupling Architecture Proposal v1.0](ZOOS_CTIS_Canonical_Coupling_Architecture_Proposal_v1.0.md) -
    accepted architecture source but not CTIS canon;
11. [C0 Acceptance Record](../accepted_changes/Accept_ZOOS_CTIS_Canonical_Coupling_Architecture_C0_v1.0.md) -
    accepted ZOOS-side architecture with blocking prerequisites C0-A1 and C0-A2;
12. [SIMYLE Reference Demonstration](../../09_Reference_Implementations/SIMYLE/README.md),
    [SIMYLE manifest](../../09_Reference_Implementations/SIMYLE/manifest.yaml), and
    [reference implementation notice](../../09_Reference_Implementations/README.md) -
    explicitly non-canonical routing demonstrations;
13. [Phase 4 Architecture and Prerequisite Acceptance](../accepted_changes/Accept_ZOOS_Implementation_Program_Phase_4_Architecture_and_Prerequisites.md) -
    repository evidence for IGL usage, minimum sufficient artifacts, immutable
    accepted versions, and the rule that runtime implements mechanism rather
    than policy.

No standalone tracked CTIS, HCOD, HCIS, COSMOS, IGL, or SIMYLE Ecosystem Router
constitution or canonical authority was found in this repository. Their ZOOS-side
relationships are therefore bounded by the cited ZOOS Constitution, Execution,
Council, routing, and accepted-change records. This proposal does not invent
their external authority.

## 4. Naming discovery

| Expansion or usage | Source | Authority status | Date | Finding |
|---|---|---|---|---|
| Capability and Transformation Intelligence System (CTIS) | [C0 architecture proposal](ZOOS_CTIS_Canonical_Coupling_Architecture_Proposal_v1.0.md) | Accepted proposal source; not standalone CTIS canon | 2026-08-03 | Current accepted coupling-document usage |
| Capability and Transformation Intelligence System (CTIS) | [C0 acceptance record](../accepted_changes/Accept_ZOOS_CTIS_Canonical_Coupling_Architecture_C0_v1.0.md) | Accepted ZOOS-side cross-system record; expressly disclaims creating CTIS authority | 2026-08-03 | Strongest candidate canonical name |
| CTIS, without expansion | [legacy Routing Rules](../../00_Canonical/Routing_Rules.md) | Preserved legacy canon, subordinate where modular canon supersedes it | 2026-07-23 | Historical acronym-only usage; long-horizon transition forecasts route to CTIS |
| Constitutional Transformation Intelligence System | No tracked occurrence found | None | Not applicable | No repository support |
| Continuous Transformation Intelligence System | No tracked occurrence found | None | Not applicable | No repository support |

The repository contains no competing expanded CTIS name. Candidate canonical
naming is therefore **Capability and Transformation Intelligence System (CTIS)**,
consistent with current accepted coupling usage. The unresolved conflict is not
between names; it is between accepted ZOOS-side naming and the absence of a
standalone CTIS authority capable of ratifying that identity. Naming does not by
itself require a conference flag, but the broader missing forecast authority does.

## 5. Authority conflict inventory

| ID | Conflict | Evidence | Required disposition |
|---|---|---|---|
| `C0-AR-001` | Accepted coupling usage names CTIS but explicitly does not establish CTIS canon | C0 acceptance, sections on terminology and C0-A1 | Ratify a minimum CTIS authority artifact before C1 |
| `C0-AR-002` | The 25-forecast rule is accepted as a coupling constraint, but no CTIS authority governs forecast record semantics | C0 acceptance, evidence and forecast semantics | Conference review and CTIS authority ratification |
| `C0-AR-003` | SIMYLE appears suitable as a router in architecture discussion but exists only as a non-canonical reference demonstration | C0 proposal, C0 acceptance, SIMYLE reference notice | Do not assign SIMYLE authority; choose a local narrow coordinator or external responsibility |
| `C0-AR-004` | CTIS capability/transformation scope could overlap COSMOS state-transition design, HCOD human capability, or HCIS constitutional review | ZOOS Constitution, Execution, and Council specifications | Preserve explicit boundaries in CTIS authority; conference if owners dispute them |
| `C0-AR-005` | External HCOD, HCIS, COSMOS, IGL, SIMYLE, and CTIS authorities are not tracked here | Repository search and cited ZOOS-side records | Treat only ZOOS-side relationship statements as authoritative |
| `C0-AR-006` | A coordinator could become an unauthorized third reasoning authority | C0 accepted authority boundaries and anti-sprawl law | Mechanically constrain and independently validate the coordinator |

## 6. Problem statement

The accepted C0 architecture cannot progress to interface or implementation work
until CTIS identity and forecast authority are governed and coupling coordination
has legitimate, bounded ownership. Assigning either by architectural convenience
would create hidden authority, undermine independent modes, and risk a third
reasoning system. The required resolution is the smallest governance package that
defines CTIS safely and sequences two complete systems without merging them.

## 7. C0-A1 objective

C0-A1 must establish sufficient CTIS authority to govern identity, purpose,
inputs, outputs, capability and transformation semantics, dependencies,
scenarios, forecasts, evidence, calibration, validation, immutability,
versioning, invocation, relationships, and platformization. It must not duplicate
ZOOS opportunity reasoning or broad ecosystem constitutions.

## 8. CTIS canonical identity options

| Option | Sufficiency | Complexity | Duplication risk | Assessment |
|---|---|---|---|---|
| Standalone CTIS Constitution | High | High | High while CTIS remains pre-platform | Too broad for the present evidence level |
| CTIS Canonical Specification | High | Medium-high | Medium | Viable later if operational scope expands |
| Compact CTIS Authority Standard | Sufficient for C0-A1 | Low | Lowest | Preferred minimum sufficient artifact |
| Coupling proposal alone | Insufficient | Low | Low | Rejected; it lacks independent CTIS authority |

## 9. Recommended CTIS canonical identity

Subject to conference resolution and explicit ratification, recommend:

- **Full canonical name:** Capability and Transformation Intelligence System;
- **Acronym:** CTIS;
- **Identity:** an independently invocable, evidence-governed capability,
  dependency, transformation, scenario, and forecast intelligence system;
- **Decision authority:** assessment and pathway recommendation only;
- **Non-authority:** opportunity justification, ZOOS decision revision, and
  implementation authorization.

The name is supported by accepted coupling usage. The identity becomes canonical
only through the future CTIS authority artifact and its ratification.

## 10. CTIS purpose and governing questions

Purpose: determine what capabilities, dependencies, transformations, scenarios,
and governed forecasts are required to move from an evidenced current state toward
an accepted target state.

Primary questions:

1. What is the current capability state and its evidence basis?
2. What target state is requested or accepted?
3. What capability gaps and dependencies constrain movement?
4. What transformations and sequences are plausible?
5. What scenarios describe materially different possible conditions?
6. What falsifiable forecasts follow from declared evidence and assumptions?
7. What indicators, gates, and observations would validate, revise, or defeat
   the assessment?
8. What remains unknown, unauthorized, or unready?

## 11. CTIS authority boundaries

CTIS may assess capabilities, gaps, dependencies, current and target states,
transformation pathways, scenarios, forecast propositions, readiness, sequencing,
indicators, and validation obligations. It may recommend pathways.

CTIS must not determine whether an opportunity is justified, override or reinterpret
a ZOOS decision, create opportunity evidence, authorize implementation, silently
repair missing inputs, convert assumptions into evidence, convert scenarios into
forecasts, convert forecasts into facts, or treat estimates as validated outcomes.
Required evidence or capability-state absence causes fail-closed output.

## 12. CTIS inputs

Governed input classes should be:

- accepted transformation objective or explicit counterfactual objective;
- evidenced current-state observations;
- desired or target-state definition;
- capability inventory and capability-state data;
- constraints, dependencies, risks, and unresolved conditions;
- evidence references with provenance and limitations;
- scenario premises and external conditions;
- ZOOS handoff references only in Coupled Mode;
- requested depth, horizon, and output need;
- system, authority, and contract versions.

Inputs remain typed as observed fact, sourced fact, assumption, hypothesis,
scenario premise, estimate, forecast input, or unresolved condition.

## 13. CTIS outputs

Governed output classes should be:

- capability-state assessment;
- capability-gap assessment;
- dependency map;
- transformation pathway options;
- scenario set;
- forecast records;
- sequencing and milestone recommendations;
- readiness and risk-reduction gates;
- indicators and observation obligations;
- unknowns and refusal diagnostics;
- later forecast-evaluation records.

Outputs are assessments and recommendations, not implementation authorization.

## 14. Capability semantics

A **capability** is an evidenced ability of an actor, organization, vehicle, or
system to perform a bounded function under stated conditions. Capability state
must distinguish present, partial, absent, planned, assumed, and unverified states.
Human capability belongs to HCOD review where responsible advancement or human
impact is material; CTIS may reference that review but cannot replace it.

## 15. Transformation semantics

A **transformation** is a proposed, governed sequence of state changes intended to
move from a defined current state toward a defined target state. It is not a claim
that change will occur and not authorization to execute. CTIS owns pathway analysis;
COSMOS retains the ZOOS-side authority for measurable state-transition design in
TEST, BUILD, and SCALE. Material constitutional implications route to HCIS and
human-capability implications route to HCOD.

## 16. Dependency semantics

A **dependency** is a typed condition whose satisfaction, availability, sequence,
or failure materially affects a capability, pathway, scenario, or forecast.
Dependencies must record source, owner when known, required state, timing,
criticality, uncertainty, and consequence of failure. A missing critical dependency
must remain unresolved and may block a pathway; it must never be inferred away.

## 17. Scenario semantics

A **scenario** is a coherent, explicitly assumed configuration used to explore
possible conditions. It is neither a prediction nor a forecast. Each scenario
must identify assumptions, variables, horizon, dependencies, boundary conditions,
and indicators that distinguish it from alternatives. Scenario comparison must
preserve uncertainty and must not imply probability without calibration authority.

## 18. Forecast semantics

A **forecast** is a dated, falsifiable proposition about an observable future
outcome over a declared horizon, grounded in cited evidence, assumptions, and
dependencies. A forecast is distinct from a scenario, aspiration, estimate,
recommendation, or fact. It must carry an observation due date, falsification
condition, and later outcome evaluation. No unsupported numeric confidence may be
reported. Issuance never counts as validation.

## 19. Forecast record

The minimum governed forecast record must contain:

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

`actual_outcome`, `evaluation_date`, and `calibration_result` remain unresolved
until observation and evaluation. Evaluation appends or links an immutable
evaluation record; it does not rewrite the issued forecast.

## 20. Evidence, confidence, and calibration

Evidence must preserve provenance, date, directness, limitations, supporting or
contradictory role, verification state, and source authority. Assumptions and
unknowns remain separate. Forecast confidence is qualitative or stage-based and
explicitly uncalibrated until sufficient resolved history supports statistical
calibration. Percentages are prohibited without an approved model, relevant base
rate, validation history, and documented error measurement.

Calibration evaluates forecast performance against outcome-linked observations.
It must remain distinct from opportunity-decision calibration, implementation
quality, and evidence quality. The CTIS authority artifact must define validation
obligations and fail closed when evidence or capability-state data is insufficient.

## 21. Historical immutability

Issued forecasts, assessments, scenarios, and their source-version references are
immutable. Later evidence produces new observations, evaluations, reassessments,
or superseding records. It never edits the earlier proposition, assumptions,
horizon, or expected outcome. Every supersession preserves the prior identifier,
reason, actor, date, and relationship.

## 22. Versioning

CTIS authority, output records, and future interfaces must use explicit semantic
versions. Unknown major versions fail closed. Minor compatibility must be declared,
not assumed. Accepted versions are immutable and anchored by a commit and accepted
checkpoint. Semantic corrections require a new version when meaning or accepted
structure changes. Cross-system envelopes preserve each system and contract version
independently.

## 23. Platformization boundary

No CTIS platformization may be considered before at least **25 governed forecasts**
have each been:

1. recorded;
2. linked to a defined outcome;
3. observed through the declared horizon or resolution event;
4. evaluated against the actual outcome; and
5. reviewed under the governed forecast method.

Merely issuing 25 forecasts does not satisfy the threshold. Scenarios, estimates,
duplicate propositions, unevaluated forecasts, or retrospectively relabeled records
do not count. Reaching 25 permits an empirical governance review only; it does not
authorize a platform. Platformization requires a separate evidence-gated proposal,
impact analysis, human ratification, and immutable checkpoint.

## 24. Relationship to ecosystem systems

| System | Relationship boundary |
|---|---|
| ZOOS | ZOOS determines whether an opportunity is supported and action is justified; CTIS cannot alter its decision |
| COSMOS | COSMOS governs measurable state-transition design on the ZOOS side; CTIS may use or propose transformation pathways without replacing COSMOS validation |
| HCOD | HCOD governs human capability and responsible advancement; CTIS routes material human-capability implications rather than adjudicating them |
| HCIS | HCIS governs constitutional significance; CTIS cannot authorize constitutionally material transformation |
| IGL | IGL principle in accepted records gives repository evidence and higher authority veto over convenience; no standalone IGL authority is created here |
| GinzaAIpro | Possible execution vehicle or subject of capability analysis; CTIS cannot authorize roadmap or expenditure |
| SIMYLE | Possible ecosystem vehicle; its reference demonstration creates no router authority |

No relationship permits shared mutable state or silent cross-system authority.

## 25. Minimum CTIS authority artifact

Recommend a **compact CTIS Authority Standard v1.0** as the smallest sufficient
artifact. It should govern only the identity, questions, authority boundaries,
input/output classes, semantics, evidence and forecast rules, validation,
immutability, versioning, invocation modes, ecosystem relationships, 25-forecast
rule, and platformization boundary listed in this proposal.

It must not duplicate the ZOOS Constitution, create a broad CTIS platform
specification, prescribe runtime, or define coupling contracts. This task does not
create that standard. Preparation requires conference resolution of forecast
authority, then separate proposal, challenger review, owner decision, validation,
acceptance record, commit, and tag.

## 26. C0-A2 objective

C0-A2 must assign legitimate responsibility for selecting and sequencing ZOOS
Mode, CTIS Mode, and Coupled Mode without creating shared reasoning or a generalized
orchestrator.

## 27. Coordination options

| Criterion | SIMYLE Ecosystem Router | Narrow ZOOS-CTIS Coupling Coordinator | External Invocation Responsibility |
|---|---|---|---|
| Authority legitimacy | Not established in tracked canon | Can receive explicit local authority through a bounded standard | Legitimate only for caller-controlled invocation; no shared internal authority |
| Scope | Potentially ecosystem-wide | Only ZOOS-CTIS mode validation and sequence | Caller selects and invokes systems |
| Complexity | High and presently unjustified | Low | Lowest internally, higher burden on every caller |
| Coupling to ecosystem internals | High | Low; reference and version boundaries only | Low, but repeated integration logic likely |
| Testability | Unclear without router contract | High through deterministic permission/prohibition tests | Fragmented across callers |
| Third reasoning authority risk | High if expanded prematurely | Low when mechanically constrained | Low centrally; semantic drift across callers remains |
| Independent modes | Could preserve but not evidenced | Explicitly preserved | Preserved |
| Future extensibility | Broad but premature | Deliberately narrow; extend only by new governance | Weak consistency as callers multiply |
| Anti-sprawl | Fails current minimum-sufficiency test | Best fit | Avoids component but risks duplicated orchestration |
| Auditability | Not established | High with versioned execution references and refusal diagnostics | Variable and caller-dependent |
| Implementation burden | High | Bounded | Low initially, cumulative later |

## 28. SIMYLE Router authority assessment

The only tracked SIMYLE material is explicitly a non-canonical reference
demonstration. The [reference notice](../../09_Reference_Implementations/README.md)
calls SIMYLE a master-brand ecosystem-routing demonstration; the
[SIMYLE README](../../09_Reference_Implementations/SIMYLE/README.md) and
[manifest](../../09_Reference_Implementations/SIMYLE/manifest.yaml) demonstrate a
route but establish no constitution, accepted router contract, owner, interface,
or ZOOS-CTIS sequencing authority.

Therefore:

- no exact accepted SIMYLE Router governing artifact exists here;
- its accepted status is absent;
- its authority does not include ZOOS-CTIS sequencing;
- no amendment can safely extend an authority that has not first been established.

SIMYLE authority is absent rather than silently inferred. Broad router expansion
is not the minimum sufficient response.

## 29. Recommended coordination authority

Recommend a **Narrow ZOOS-CTIS Coupling Coordinator** with local, mechanical,
versioned authority only. It is preferred because SIMYLE has no accepted router
authority here and external invocation would duplicate eligibility, compatibility,
and audit behavior across callers.

The coordinator is not a system, engine, Council, decision-maker, evidence owner,
forecast owner, or ecosystem-wide router. Its future specification requires a
separate governance artifact after C0-A1 authority is ratified. No coordinator is
created by this proposal.

## 30. Coordinator permissions

The coordinator may only:

- receive an invocation;
- validate requested mode;
- validate system and contract versions;
- assess coupling eligibility from the immutable ZOOS decision;
- sequence ZOOS and CTIS;
- validate handoff completeness;
- record execution references;
- assemble a reference envelope;
- stop on authority, evidence-reference, or compatibility failure.

## 31. Coordinator prohibitions

The coordinator must not:

- alter ZOOS decisions or CTIS assessments;
- create evidence or forecasts;
- infer missing values or repair unresolved fields;
- resolve opportunity or capability conflicts;
- rewrite historical records;
- select semantic conclusions;
- expose hidden reasoning or internal mutable state;
- become an ecosystem-wide orchestration framework;
- become a new reasoning authority.

## 32. Independent invocation

- **ZOOS Mode:** the ZOOS Invocation Standard and ZOOS Run Controller validate
  invocation and execute ZOOS. CTIS is not invoked.
- **CTIS Mode:** the future CTIS Authority Standard and CTIS-owned intake validate
  an accepted capability or transformation objective. ZOOS is not invoked and no
  ZOOS decision is implied.

Independent modes remain complete and preferred when coupling adds no material
value. A coordinator may validate the declared mode syntactically but has no role
inside an independent system's reasoning.

## 33. Coupled invocation

Coupled Mode must be explicit at invocation or explicitly accepted after a ZOOS
decision. The narrow coordinator validates mode, versions, eligibility, and handoff
completeness; sequences the two independently governed runs; and assembles only a
reference envelope. It must stop rather than infer or repair. Coupling is never
automatic merely because both systems are available.

## 34. Decision activation matrix

| ZOOS decision | Coupled Mode control | Permitted CTIS response |
|---|---|---|
| `REJECT` | Stop | Explicit, separately requested counterfactual analysis only |
| `ROUTE` | Eligible when handoff is complete | Capability requirements for the routed destination |
| `TEST` | Eligible when handoff is complete | Bounded test-enablement requirements |
| `MONITOR` | Eligible when handoff is complete | Scenarios, indicators, dependencies, and watch conditions |
| `SCALE` | Eligible only with required ZOOS evidence and authorization status | Scaling-capability and transformation requirements |

Missing, unsupported, incompatible, or unresolved activation inputs fail closed.

## 35. Counterfactual analysis boundary

CTIS analysis after `REJECT` must be explicitly requested, labeled
`COUNTERFACTUAL - NON-ACTIVATING`, reference the unchanged ZOOS rejection, and state
that no implementation pathway is authorized. It may explore hypothetical
capability requirements but cannot reverse, upgrade, reinterpret, or obscure the
ZOOS decision.

## 36. Data and storage boundary

- Google Drive is excluded from ZOOS and CTIS storage architecture.
- Git/GitHub govern specifications, schemas, fixtures, and accepted records.
- Local governed storage may support development.
- Structured operational and calibration data should use PostgreSQL or another
  separately approved dedicated database.
- Evidence packages and immutable exports may use governed filesystem or object
  storage.
- No database, storage service, data migration, or storage implementation is
  authorized by this proposal.

## 37. Compatibility

Every coupled invocation must name exact ZOOS, CTIS, authority, and contract
versions. Unknown major versions fail closed. Minor compatibility requires an
explicit compatibility rule. No silent coercion, lossy downgrade, field invention,
or default repair is permitted. The reference envelope preserves component
versions and compatibility results without normalizing conclusions.

## 38. Failure model

Fail closed when mode is absent or invalid; a required authority is unratified;
the ZOOS decision is absent or ineligible; required evidence or capability-state
data is unavailable; handoff fields are unresolved; versions are incompatible;
epistemic classes are conflated; independent operation cannot be preserved; the
coordinator would need semantic discretion; or history would be mutated.

Failure returns structured diagnostics and one safe disposition: remain
independent, request governed evidence, request capability-state data, request
compatible versions, route for governance review, or stop.

## 39. Security and information boundaries

Exchange minimum sufficient, access-controlled references. Authenticate system
identity and verify versions. Never transmit credentials, secrets, hidden prompts,
chain-of-thought, private deliberation, unrelated personal data, or direct mutable
internal objects. Access to a handoff does not automatically authorize access to
referenced evidence. Audit identifiers, hashes, versions, eligibility results,
refusals, and outcomes without duplicating sensitive payloads.

## 40. Anti-sprawl laws

Prohibited:

- merged ZOOS-CTIS engine;
- generalized ecosystem orchestrator;
- agent swarm or plugin framework;
- monolithic database or shared mutable state;
- broad CTIS platform or premature UI;
- duplicated ZOOS evidence logic;
- duplicated CTIS capability/transformation logic;
- platformization before governed forecast evidence and separate authorization;
- automatic coupling without explicit invocation or accepted policy;
- a coordinator field, service, or rule without a demonstrated coupling need.

## 41. Risks and mitigations

| Risk | Consequence | Mitigation |
|---|---|---|
| Provisional CTIS semantics become de facto canon | Hidden authority | Compact authority standard plus explicit ratification |
| Forecasts become facts | False certainty | Mandatory epistemic class, falsifier, due date, and immutable evaluation |
| Coordinator reasons | Third authority | Exhaustive permission/prohibition contract and negative tests later |
| SIMYLE authority is assumed | Unauthorized ecosystem expansion | Treat reference material as non-canonical; choose local coordinator |
| CTIS overlaps COSMOS/HCOD/HCIS | Conflicting governance | Explicit relationship boundaries and conference escalation |
| External callers duplicate coupling policy | Semantic drift | One narrow local coordinator standard |
| History is rewritten | Lost calibration integrity | Append-only evaluation and supersession |
| Threshold gaming | Premature platformization | Count only recorded, outcome-linked, observed, evaluated, reviewed forecasts |
| Storage choice drives architecture | Premature infrastructure | Storage-neutral authority and separate approval |

## 42. Conference flags

### `ZOOS-CTIS-CF-A1-001` - Forecast authority absent

No accepted standalone CTIS authority in this repository can presently govern
forecast semantics, evaluation, calibration boundaries, or the 25-forecast record
eligibility rule. The accepted C0 record ratifies a ZOOS-side coupling constraint
while expressly disclaiming CTIS canonical authority.

**Status: CONFERENCE REQUIRED.**

The conference must decide whether the proposed compact CTIS Authority Standard
may ratify these semantics and identify the authorized CTIS owner/ratifier.

### `ZOOS-CTIS-CF-A2-001` - Coordination authority selection

SIMYLE Router authority is absent, not established. The narrow coordinator is the
minimum sufficient recommendation, but its local authority and owner require
explicit cross-system confirmation before a coordinator standard is prepared.

**Status: CONFERENCE REQUIRED.**

### Conditional conference triggers retained

Conference remains mandatory if later review finds a competing CTIS expansion;
material overlap with COSMOS, HCIS, or HCOD; a conflicting forecast threshold;
inability to preserve independent CTIS operation; any need to change ZOOS decision
authority; shared mutable state; or a need for generalized orchestration.

## 43. Knowledge capture

Preserve:

- every CTIS naming source and authority status;
- conference decisions and dissent;
- exact authority and contract versions;
- mode and eligibility results;
- forecast issue and evaluation links;
- evidence, assumptions, dependencies, scenarios, estimates, and forecasts as
  separate classes;
- coordinator refusals and compatibility failures;
- append-only reassessments and supersessions;
- lessons as operational knowledge until separately ratified.

## 44. Proposed next artifacts

No artifact below is created or authorized for implementation by this proposal.
The governed sequence should be:

1. conference decision record resolving `ZOOS-CTIS-CF-A1-001` and
   `ZOOS-CTIS-CF-A2-001`;
2. compact **CTIS Authority Standard v1.0** proposal, review, ratification, and
   immutable checkpoint;
3. narrow **ZOOS-CTIS Coupling Coordinator Authority Standard** proposal only
   after CTIS authority is accepted;
4. C0-A1/C0-A2 acceptance record confirming both prerequisites are resolved;
5. only then, a separate decision on whether C1 interface-contract preparation
   may begin.

No CTIS Constitution, broad canonical specification, coordinator implementation,
coupling contract, implementation task, database, runtime, fixture, or test is
proposed as immediate work.

## 45. Acceptance criteria

This authority-resolution proposal may advance only when:

- all naming evidence and authority status are verified;
- the conference identifies the authorized CTIS owner and ratifier;
- the conference accepts, revises, or rejects the compact Authority Standard
  recommendation;
- forecast, scenario, evidence, confidence, calibration, immutability, and
  25-record semantics are explicitly decided;
- ecosystem-system overlaps are bounded without assuming external authority;
- SIMYLE Router is not assigned authority absent a canonical source;
- the narrow coordinator is confirmed as non-reasoning and locally scoped, or a
  documented alternative is selected;
- ZOOS, CTIS, and Coupled modes remain independently valid;
- the activation matrix and counterfactual label are preserved;
- platformization and implementation remain unauthorized;
- challenger review, downstream impact, validation, ratifier, and immutable
  acceptance evidence are recorded;
- governance, terminology, Markdown links, repository-wide validation, and
  `git diff --check` pass.

## 46. Authorization recommendation

**CONFERENCE REQUIRED**

Reason: repository evidence supports the candidate CTIS name, compact authority
artifact, and narrow coordinator recommendation, but no accepted CTIS authority
currently governs forecast semantics and no accepted SIMYLE Router authority
governs ZOOS-CTIS sequencing. Those conditions meet the mandatory conference
threshold. Coupling implementation remains prohibited.
