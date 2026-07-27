---
title: "Accept ZOOS Implementation Program Phase 4 Architecture and Prerequisites"
status: "CONDITIONALLY APPROVED - RUNTIME NOT AUTHORIZED"
last_ratified: "2026-07-26"
ratified_by:
  - "Simba Kanjanda"
effective_date: "2026-07-26"
implementation_program: "ZOOS Implementation Program v1.0"
phase: "4"
baseline_commit: "b787ac6bfa7cdb1f2382e30b8da88cfb508ae5d5"
baseline_tag: "zoos-phase3-invocation-parsing-accepted"
next_authorized_work: "P4-P1 - Registry Governance Prerequisites"
---

# Phase 4 Architecture and Governance-Prerequisite Acceptance

## Decision

**CONDITIONALLY APPROVE IMPLEMENTATION PROGRAM PHASE 4 ARCHITECTURE**

The architecture for ZOOS Implementation Program v1.0 Phase 4,
Registry-Driven Resolution Engine, is conditionally approved.

Runtime implementation remains withheld until Prerequisite Micro-Batch P4-P1 is:

1. specified within this authorization;
2. implemented within its bounded scope;
3. verified through repository-native validation;
4. architecturally reviewed;
5. accepted by the authorized human ratifier;
6. committed; and
7. anchored by an immutable acceptance tag.

This record authorizes P4-P1 only. It does not authorize Batch 4.1, any Phase 4
runtime implementation, or Implementation Program Phase 5.

## Governing baseline and authority

This decision is based on:

- repository branch `feature/phase4-registry-resolution`;
- baseline commit `b787ac6bfa7cdb1f2382e30b8da88cfb508ae5d5`;
- baseline tag `zoos-phase3-invocation-parsing-accepted`;
- accepted Phase 1 registry foundation;
- Phase 2 canonical runtime contracts and schemas;
- accepted Phase 3 modular invocation parsing;
- the Phase 4 Proposal and Architectural Review;
- the ZOOS Constitution and governing execution, invocation, evidence,
  validation, terminology, and governance specifications.

IGL governance applies. Repository evidence and higher canonical authority retain
veto power over assumptions, implementation convenience, and legacy behavior.

The expected `05_Evolution/accepted_changes/README.md` was not present at
ratification preparation time. No replacement or inferred README policy is
created by this record. This record follows the established accepted-change
placement and metadata conventions visible in the repository.

## Governing boundary

Phase 4 shall preserve this boundary:

```text
ParsedInvocation
    ↓
Registry-Driven Resolution
    ├── ResolutionTrace
    ↓
Resolved Field Set
```

Phase 4 must not construct `NormalizedManifest`.

`NormalizedManifest` remains the responsibility of ZOOS Implementation Program
Phase 5. Phase 4 may produce resolution results and their trace, but it may not
assemble, validate, authorize, or execute the final canonical manifest.

---

# Resolved IGL Prerequisites

## IGL-P4-001 — Resolved Field Set contract

### Decision

Do not create a new standalone canonical `ResolvedFieldSet` contract at this
stage.

`ResolutionTrace.field_resolutions` is the canonical Phase 4 resolution result.
A Resolved Field Set may exist only as a deterministic internal projection
derived from `ResolutionTrace`.

The internal projection:

- must be reproducible from the trace;
- must not introduce fields or semantics absent from the trace;
- must not be serialized or presented as a second canonical authority;
- must not acquire independent versioning or compatibility semantics;
- must not be accepted by downstream code as a substitute for the trace;
- must remain replaceable without changing canonical resolution meaning.

### Anti-sprawl rationale

This decision:

- avoids premature eighth-contract proliferation;
- prevents duplicate semantic authority;
- avoids unnecessary schema, fixture, versioning, and compatibility obligations;
- preserves one auditable Phase 4 result;
- keeps Phase 5 responsible for proving whether a separate contract is actually
  required.

A separate contract may be reconsidered only if Phase 5 produces evidence that
the trace-derived projection is insufficient and a new canonical boundary is
necessary.

## IGL-P4-002 — Generic unresolved-preservation rule

### Decision

Authorize creation of a governed generic unresolved-preservation rule in the
Resolution Rule Registry.

The rule must:

- preserve unresolved fields explicitly;
- give every unresolved resolution entry a governed rule ID;
- never invent, infer, default, or select a value;
- preserve candidate provenance and the reason resolution did not occur;
- use the governed `UNRESOLVED` precedence class;
- fail closed wherever downstream execution requires a resolved value;
- remain distinguishable from invalid input, conflict, and explicit null;
- be validated through schema, fixture, and cross-registry checks.

Implementation is assigned exclusively to P4-P1. This acceptance record does not
implement or name the final rule ID. The identifier, trigger representation,
targeting semantics, and compatibility effect must be specified and validated in
P4-P1 without fabricating per-field policy.

## IGL-P4-003 — Field production classification

### Decision

Authorize a durable, phase-independent production classification in the Manifest
Field Registry:

```text
value_production_mode:
  - RESOLVED
  - CONSTRUCTED
```

Definitions:

- `RESOLVED`: the value is selected from governed candidates through registered
  resolution rules and registered precedence.
- `CONSTRUCTED`: the value is assembled or derived later by the canonical
  manifest builder.

The classification must describe how a value is produced, not which temporary
implementation phase happens to produce it. Therefore:

- do not encode `Phase 4` or `Phase 5` in canonical field classifications;
- every active manifest field must receive exactly one valid production mode;
- changes to production mode are semantic registry changes;
- cross-registry validation must prevent resolution rules from targeting
  `CONSTRUCTED` fields unless separately governed;
- Phase 4 must resolve only `RESOLVED` fields;
- the Phase 5 builder must remain responsible for `CONSTRUCTED` fields.

Implementation is assigned exclusively to P4-P1.

## IGL-P4-004 — Legacy heuristic migration matrix

Every policy-bearing behavior in
`runtime/src/Invocation/ConvertTo-ZOOSLegacyInvocationView.ps1` must receive
exactly one governed disposition:

- `REGISTER`;
- `RETAIN_TEMPORARILY`;
- `REJECT`;
- `DEFER`.

The full matrix must be finalized before Batch 4.4.

### Preliminary architectural dispositions

| Legacy behavior | Preliminary disposition | Governing condition |
|---|---|---|
| Named-application recognition | Candidate for `REGISTER` | Requires governed names, target field, trigger, and precedence |
| Domain-to-application interpretation | `REGISTER` only after conflict and precedence rules exist | Domain and request disagreement must not be silently resolved |
| Generic application fallback | Review; do not assume canonical validity | Must be tested against Minimum Sufficient Route |
| Geography phrase recognition | Candidate for `REGISTER` | Vocabulary must be bounded and governed |
| L2 default execution level | `REGISTER` only through an explicit default rule | No procedural fallback |
| Comparative request to L3 | Candidate for `REGISTER` | Trigger vocabulary must be governed |
| Regulated, irreversible, or constitutional request to L4 | Candidate for `REGISTER` | Must carry confirmation and risk semantics |
| Decision-verb recognition | Candidate for `REGISTER` | Requires governed syntactic-to-semantic mappings |
| Higher-risk Council requirement | Candidate for `REGISTER` | Requires registered policy authority |
| Output-contract fallback | `DEFER` to Phase 5 | Unless later evidence establishes it as resolution policy |
| First-declaration-wins behavior | `REJECT` for contradictory equal-precedence values | Equal authority plus contradiction must produce conflict |

Preliminary dispositions are not active rules. They authorize investigation and
governance work only.

Legacy behavior is evidence for review, not automatic canonical law.

## IGL-P4-005 — Registry immutability

### Ratified law

**Once a registry version is accepted, its published content is immutable.**

Any semantic registry change requires:

- a registry-version increment;
- schema validation;
- fixture validation;
- cross-registry validation;
- compatibility review;
- an accepted-change record;
- a Git commit;
- an immutable acceptance tag.

Every `ResolutionTrace` must capture:

- registry name;
- registry version.

The accepted Git commit and acceptance tag anchor the exact accepted registry
contents. Historical accepted registry versions must not be silently rewritten,
reformatted in a semantically ambiguous manner, or reused for different content.

Corrections to an accepted registry require a new version even when the correction
appears operationally small, if accepted semantics or validated structure change.

## IGL-P4-006 — Implementation Phase and Canonical Stage distinction

The following terminology is ratified:

- **Implementation Program Phase 4** means Registry-Driven Resolution Engine
  work within ZOOS Implementation Program v1.0.
- **Canonical Development Stage 4** means the separately governed canonical
  development lifecycle state.

Bare `Stage 4` must not be used where ambiguity is possible.

Runtime identifiers must not encode this temporary implementation-program
distinction unless a canonical runtime requirement explicitly requires it.

Conditional approval of Implementation Program Phase 4 does not authorize entry
into Canonical Development Stage 4.

---

# P4-P1 Authorization

## Authorized work

Authorize only:

**Prerequisite Micro-Batch P4-P1 — Registry Governance Prerequisites**

Permitted future implementation scope:

- add the generic unresolved-preservation resolution rule;
- add `value_production_mode` to the Manifest Field Registry;
- classify every active manifest field as `RESOLVED` or `CONSTRUCTED`;
- increment every affected registry version;
- update affected registry schemas;
- update focused valid and invalid fixtures;
- update cross-registry validation;
- update narrowly related registry documentation;
- validate registry immutability and compatibility;
- produce a P4-P1 implementation report and governance evidence.

## Prohibited work

P4-P1 must not implement:

- resolution-engine runtime code;
- candidate collection runtime;
- precedence execution runtime;
- conflict-resolution runtime;
- `ResolutionTrace` runtime production;
- a standalone `ResolvedFieldSet` contract;
- legacy-adapter migration;
- `NormalizedManifest` construction;
- routing or engine selection;
- Council behavior;
- execution-gate behavior;
- Implementation Program Phase 5 behavior.

P4-P1 authorization does not authorize Batch 4.1.

---

# Staggered Authorization Sequence

The implementation-program sequence is:

```text
P4-G0
Architecture and prerequisite ratification

P4-P1
Registry governance prerequisites

Batch 4.1
Candidate Model and Registry Access

Batch 4.2
Deterministic Field Resolution

Batch 4.3
ResolutionTrace Production

Batch 4.4
Legacy Policy Migration and Phase 4 Acceptance
```

This record completes P4-G0 and authorizes specification and implementation of
P4-P1 only.

No batch is automatically authorized by completion of the prior batch. Every
micro-batch or batch requires:

- a bounded implementation task;
- an implementation report;
- validation evidence;
- architectural review;
- human acceptance;
- knowledge capture;
- an explicit authorization for the next batch.

Commit and tag creation must occur only after the applicable acceptance and
repository review procedure authorizes them.

---

# Risk Record

| Risk | Consequence | Governing control |
|---|---|---|
| Policy duplication | Registry and runtime disagree | Registries own policy; runtime owns mechanism |
| Silent equal-precedence conflict resolution | Contradiction is hidden by ordering | Equal authority plus distinct values produces conflict |
| Registry-version mutation | Historical traces become irreproducible | Accepted registry versions are immutable |
| Legacy heuristic canonization without review | Procedural behavior becomes accidental law | Every heuristic receives one governed disposition |
| Contract sprawl | Duplicate semantic authority and maintenance burden | Use trace-derived internal projection; no new contract now |
| Phase 5 scope leakage | Resolver constructs manifest-owned data | `NormalizedManifest` construction is prohibited |
| Terminology ambiguity | Implementation phase is confused with lifecycle stage | Use fully qualified Phase and Stage terms |
| Compatibility regression | Accepted callers or behavior break silently | Parity tests, intentional-difference records, staggered acceptance |

Additional material risks identified in the Phase 4 proposal remain applicable
unless separately resolved.

---

# Knowledge Capture

The following reusable principles are accepted:

1. **Registries own policy; runtime owns mechanism.**
2. **Equal authority plus contradictory values produces conflict, not a hidden
   winner.**
3. **Unresolved is a governed outcome, not an implementation failure.**
4. **Internal projections must not become duplicate canonical authorities.**
5. **Legacy behavior is evidence for review, not automatic canonical law.**
6. **Accepted registry versions are immutable.**

These principles may inform GinzaAIpro, COSMOS, SIMYLE, and other governed
systems. Their reuse does not authorize copying ZOOS-specific rules, field
semantics, or legacy heuristics.

---

# Deferred Items

The following statuses are preserved:

- `ZOOS-GAP-002` remains unresolved.
- `ZOOS-GAP-003` remains provisional unless an existing canonical record
  explicitly registers it.
- No standalone `ResolvedFieldSet` contract is authorized.
- No Phase 4 runtime implementation is authorized.
- No `NormalizedManifest` construction is authorized.
- No legacy adapter retirement is authorized.
- No Implementation Program Phase 5 work is authorized.
- No Canonical Development Stage 4 entry is authorized.

---

# Acceptance Status

| Dimension | Status |
|---|---|
| Architecture | **CONDITIONALLY APPROVED** |
| Runtime | **NOT AUTHORIZED** |
| P4-G0 | **ACCEPTED BY THIS RECORD** |
| P4-P1 | **AUTHORIZED AS NEXT BOUNDED WORK** |
| Batch 4.1 and later | **NOT AUTHORIZED** |

## Next authorized work

Prepare the P4-P1 task specification and implement P4-P1 only after this
acceptance record has been:

1. reviewed;
2. validated;
3. committed; and
4. tagged with an immutable acceptance tag.

This documentation task does not create the P4-P1 task, implement P4-P1, create
a commit, or create or move a tag.

## Final governance statement

**Phase 4 architecture status: CONDITIONALLY APPROVED**

**Phase 4 runtime status: NOT AUTHORIZED**

**Next authorized implementation-program work: P4-P1 — Registry Governance
Prerequisites, subject to this record's review, commit, and immutable tag.**

