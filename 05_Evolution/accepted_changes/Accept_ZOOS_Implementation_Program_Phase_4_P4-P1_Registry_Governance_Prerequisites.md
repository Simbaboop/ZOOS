---
title: "Accept ZOOS Implementation Program Phase 4 P4-P1 Registry Governance Prerequisites"
status: "ACCEPTED"
last_ratified: "2026-07-27"
ratified_by:
  - "Simba Kanjanda"
effective_date: "2026-07-27"
implementation_program: "ZOOS Implementation Program v1.0"
phase: "4"
micro_batch: "P4-P1"
baseline_commit: "7d88da35edcb921d49d1d99713be0a244b0e1878"
baseline_tag: "zoos-phase4-architecture-prerequisites-approved"
next_possible_work: "Separately reviewed Batch 4.1 Candidate Model and Registry Access specification"
---

# Phase 4 P4-P1 Registry Governance Prerequisites Acceptance

## Decision

**P4-P1 — REGISTRY GOVERNANCE PREREQUISITES: ACCEPTED**

This record accepts the completed P4-P1 prerequisite semantics only.

It does not automatically authorize Phase 4 Batch 4.1 runtime implementation,
any later Phase 4 batch, or Phase 5.

## Governing baseline and authority

This decision is based on:

- repository `C:\SimbaDev\ZOOS`;
- branch `feature/phase4-registry-resolution`;
- starting commit `7d88da35edcb921d49d1d99713be0a244b0e1878`;
- baseline tag `zoos-phase4-architecture-prerequisites-approved`;
- the accepted Phase 4 Architecture and Governance-Prerequisite record;
- accepted Phase 1 registry foundation;
- Phase 2 canonical runtime contracts and schemas;
- accepted Phase 3 modular invocation parsing;
- P4-P1 implementation and validation evidence;
- the ZOOS Constitution and governing execution, invocation, terminology,
  validation, evidence, and governance specifications.

IGL governance applies. Repository evidence and higher canonical authority
retain veto power over assumptions, implementation convenience, and legacy
behavior.

## Accepted registry versions

| Registry | Accepted version | Disposition |
|---|---:|---|
| Manifest Field Registry | `1.1.0` | Accepted |
| Resolution Rule Registry | `1.1.0` | Accepted |
| Precedence Registry | `1.0.0` | Unchanged |

After the P4-P1 acceptance commit and immutable acceptance tag, the contents of
these accepted registry versions are immutable.

Any later semantic modification requires:

- a registry-version increment;
- validation evidence;
- compatibility review;
- an accepted-change record;
- a new immutable Git checkpoint.

This documentation task does not change any registry lifecycle-status field.

## Generic unresolved-preservation rule

The following rule is accepted:

| Property | Accepted value |
|---|---|
| Rule ID | `INV-UNRESOLVED-PRESERVE-001` |
| Scope | `GENERIC_RESOLVED_FIELDS` |
| Trigger | `NO_ELIGIBLE_VALUE` |
| Action | `DECLARE_UNRESOLVED` |
| `target_field` | Absent |
| `precedence_class` | Absent |
| Candidate participation | None |
| Fabricated value | None |
| Fail-closed requirement | Enabled |

The rule preserves:

- field identity;
- candidate provenance;
- unresolved reason.

It fails closed when a later required operation needs a resolved value.

### Ratified principle

**Unresolved is a governed resolution outcome, not a default, invented value,
hidden winner, or implementation exception.**

The generic rule does not create a wildcard field, fake candidate, or fake
precedence participant.

## Production-mode semantics

Two production modes are accepted.

### `RESOLVED`

A field whose value or unresolved outcome is selected from governed candidates
using registered rules, provenance, precedence, and conflict handling.

### `CONSTRUCTED`

A field assembled, derived, aggregated, versioned, or generated later by the
canonical manifest-construction process.

## Accepted manifest-field classification

| Manifest field | Production mode |
|---|---|
| `run_id` | `CONSTRUCTED` |
| `request` | `RESOLVED` |
| `field_resolution` | `CONSTRUCTED` |
| `explicit_fields` | `CONSTRUCTED` |
| `inferred_fields` | `CONSTRUCTED` |
| `unresolved_fields` | `CONSTRUCTED` |
| `assumptions` | `CONSTRUCTED` |
| `ambiguity_notices` | `CONSTRUCTED` |
| `normalization_warnings` | `CONSTRUCTED` |
| `level` | `RESOLVED` |
| `geography` | `RESOLVED` |
| `application` | `RESOLVED` |
| `route` | `RESOLVED` |
| `council_mode` | `RESOLVED` |
| `requested_engines` | `RESOLVED` |
| `engines` | `CONSTRUCTED` |
| `required_evidence` | `CONSTRUCTED` |
| `output_contract` | `RESOLVED` |
| `decision_requested` | `RESOLVED` |
| `confidence_state` | `CONSTRUCTED` |
| `calibration_status` | `CONSTRUCTED` |

All 21 manifest fields have exactly one accepted production mode.

## Accepted invariants

Validation now requires:

- every manifest field has exactly one valid production mode;
- ordinary rules target only registered `RESOLVED` fields;
- `CONSTRUCTED` fields cannot be ordinary resolution-rule targets;
- ordinary field rules require governed target and precedence references;
- exactly one active generic unresolved-preservation rule exists;
- the generic unresolved rule has no target field or precedence class;
- unresolved preservation cannot assign or fabricate a value;
- rule IDs remain valid and unique;
- manifest-field names and ordering remain valid and unique;
- precedence references remain registered;
- registry versions remain valid;
- fixture isolation remains preserved;
- Windows PowerShell strict-mode safety remains preserved;
- precedence declaration order does not change authority.

## Validation evidence

Accepted evidence records:

- Normalization Registry validation: **PASS**;
- Manifest Field Registry: `1.1.0`;
- Resolution Rule Registry: `1.1.0`;
- Precedence Registry: `1.0.0`;
- registry fixtures: **PASS — 22 fixtures**;
- declaration-order determinism: **PASS**;
- runtime contracts: **PASS — seven contracts**;
- runtime contract fixtures: **PASS — 38 cases**;
- invocation validation: **PASS**;
- Phase 3 runtime tests: **PASS**;
- repository-wide validation: **PASS**;
- all 15 blocking categories: **PASS**;
- `git diff --check`: **PASS**;
- Windows PowerShell 5.1 strict-mode compatibility: **PASS**.

## Scope confirmation

P4-P1 made no change to runtime mechanisms:

- no `runtime/src` file changed;
- no runtime contract changed;
- no candidate-collection runtime was implemented;
- no rule-matching runtime was implemented;
- no precedence execution was implemented;
- no conflict-resolution runtime was implemented;
- no `ResolutionTrace` runtime producer was implemented;
- no legacy-adapter migration occurred;
- no `NormalizedManifest` construction occurred;
- no standalone `ResolvedFieldSet` contract was created;
- no Phase 5 behavior was introduced.

Deferred status is preserved:

- `ZOOS-GAP-002` remains unresolved;
- `ZOOS-GAP-003` remains provisional unless separately accepted.

## Governing boundary

The accepted prerequisite preserves:

```text
ParsedInvocation
    ↓
Registry-Driven Resolution
    ├── ResolutionTrace
    ↓
Resolved Field Set
```

P4-P1 establishes governance prerequisites only. Runtime resolution remains
unauthorized. `NormalizedManifest` construction remains Phase 5 work.

## Knowledge capture

The following reusable principles are accepted:

1. Registries own policy; runtime owns mechanism.
2. Unresolved must preserve evidence rather than invent resolution.
3. Resolved and constructed values require distinct governance.
4. Generic policy needs an explicit governed scope rather than wildcard-field
   invention.
5. Equal-authority contradiction remains conflict, not first-declaration
   victory.
6. Accepted registry versions are immutable.
7. Legacy behavior does not become canonical merely because it exists.

Reuse of these principles does not authorize copying ZOOS-specific field,
registry, or rule semantics into another system without its own governance.

## Phase 4 authorization status

| Work item | Status |
|---|---|
| P4-G0 — Architecture and prerequisite ratification | **ACCEPTED** |
| P4-P1 — Registry Governance Prerequisites | **ACCEPTED** |
| Batch 4.1 — Candidate Model and Registry Access | **NOT YET AUTHORIZED** |
| Batch 4.2 — Deterministic Field Resolution | **NOT AUTHORIZED** |
| Batch 4.3 — ResolutionTrace Production | **NOT AUTHORIZED** |
| Batch 4.4 — Legacy Policy Migration and Phase 4 Acceptance | **NOT AUTHORIZED** |
| Phase 5 — Canonical Manifest Builder | **NOT AUTHORIZED** |

The next possible action is a separately reviewed Batch 4.1 Candidate Model and
Registry Access specification.

Completion of P4-P1 does not itself authorize that specification or its runtime
implementation.

## Acceptance result

**P4-P1 — Registry Governance Prerequisites: ACCEPTED**
