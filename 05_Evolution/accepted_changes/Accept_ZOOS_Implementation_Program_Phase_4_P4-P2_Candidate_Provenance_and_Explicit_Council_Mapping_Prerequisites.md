---
title: "Accept ZOOS Implementation Program Phase 4 P4-P2 Candidate Provenance and Explicit Council Mapping Prerequisites"
status: "ACCEPTED"
last_ratified: "2026-07-31"
ratified_by:
  - "Simba Kanjanda"
effective_date: "2026-07-31"
implementation_program: "ZOOS Implementation Program v1.0"
phase: "4"
micro_batch: "P4-P2"
baseline_commit: "98bab60c02dc24c593dc09ee49df74ce1c32de07"
baseline_tag: "zoos-phase4-batch4-1-conference-resolved"
decision: "ACCEPT P4-P2 CANDIDATE PROVENANCE AND EXPLICIT COUNCIL MAPPING PREREQUISITES"
next_possible_work: "Separately reviewed Batch 4.1 implementation-task preparation"
batch_4_1_runtime_authorized: false
---

# Phase 4 P4-P2 Candidate Provenance and Explicit Council Mapping Prerequisites Acceptance

## Decision

**P4-P2 — Candidate Provenance and Explicit Council Mapping Prerequisites:
ACCEPTED**

This record accepts only the bounded P4-P2 prerequisite implementation. It
does not automatically authorize Batch 4.1 runtime, any later Phase 4 batch,
or Phase 5.

IGL governance applies. Repository evidence and higher canonical authority
retain veto power over implementation convenience, legacy behavior, and
unstated policy.

## Governing baseline and authority

This decision is based on:

- repository `C:\SimbaDev\ZOOS`;
- branch `feature/phase4-registry-resolution`;
- starting commit `98bab60c02dc24c593dc09ee49df74ce1c32de07`;
- baseline tag `zoos-phase4-batch4-1-conference-resolved`;
- the accepted Batch 4.1 conference-resolution and prerequisite authorization;
- the Batch 4.1 Candidate Model and Registry Access architectural proposal;
- accepted Phase 3 modular invocation parsing;
- accepted Phase 4 architecture and prerequisites;
- accepted P4-P1 Registry Governance Prerequisites;
- the bounded P4-P2 task, implementation, validation evidence, and
  implementation report;
- the ZOOS Constitution and governing invocation, Council, execution,
  validation, terminology, and governance specifications.

This acceptance does not amend any authority outside the bounded P4-P2
prerequisite corrections.

## ParsedInvocation acceptance

The following versions are accepted:

| Artifact | Accepted version |
|---|---:|
| ParsedInvocation contract | `1.2.0` |
| ParsedInvocation schema | `1.2.0` |
| Parser implementation | `1.1.0` |

Supported ParsedInvocation object versions remain:

- `1.0.0`;
- `1.1.0`;
- `1.2.0`.

Every `ParsedInvocation 1.2.0` explicit declaration contains:

```text
field_name
value
source_order
source_location
```

The following provenance rules are ratified:

1. Declaration-level `source_location` is authoritative for future candidate
   construction.
2. Value, source order, and source location are correlated on the same
   declaration at parser-emission time.
3. Repeated and contradictory declarations remain separate declaration
   objects.
4. Duplicate values at distinct locations remain distinguishable.
5. No positional, lexical, field-only, diagnostic-derived, or inferred
   provenance join is permitted.
6. Top-level `source_locations` remains a compatibility projection and is not
   authoritative for `1.2.0` declarations.
7. Existing conforming `1.0.0` and `1.1.0` objects remain valid without silent
   relabeling or coercion.
8. The legacy adapter and production normalizer remain unchanged.

The amendment is additive within the accepted major contract version.

## Council vocabulary and mapping

The accepted `council_mode` target vocabulary is exactly, in deterministic
order:

```text
REQUIRED
OPTIONAL
OFF
```

The accepted mapping owned by `INV-EXPLICIT-COUNCIL-001` is exactly:

| Source value | Target value |
|---|---|
| `required` | `REQUIRED` |
| `optional` | `OPTIONAL` |
| `off` | `OFF` |

Policy ownership is ratified as follows:

- the Manifest Field Registry owns the target vocabulary;
- the Resolution Rule Registry owns the transformation mapping;
- runtime may apply governed policy but must not define, expand, infer, or
  duplicate the mapping;
- unsupported source values fail closed;
- unsupported values must not be silently accepted, uppercased, defaulted,
  inferred, or coerced.

P4-P2 governs future resolution input. It does not execute this mapping or
redirect current production execution.

## Accepted registry and schema versions

| Registry or schema | Accepted version | Disposition |
|---|---:|---|
| Manifest Field Registry | `1.2.0` | Accepted |
| Resolution Rule Registry | `1.2.0` | Accepted |
| Precedence Registry | `1.0.0` | Unchanged |
| Manifest Field Registry schema | `1.2.0` | Accepted |
| Resolution Rule Registry schema | `1.2.0` | Accepted |
| Precedence Registry schema | `1.0.0` | Unchanged |

After the P4-P2 acceptance commit and immutable acceptance tag, these accepted
contents are immutable. Any later semantic change requires a version increment,
validation evidence, compatibility review, a governed acceptance record, and a
new immutable checkpoint.

## Validation evidence

| Validation | Result |
|---|---|
| Runtime contracts | **PASS — seven contracts** |
| Runtime contract fixtures | **PASS — 40 cases** |
| Normalization registries | **PASS — 1.2.0 / 1.2.0 / 1.0.0** |
| Registry fixtures | **PASS — 29 fixtures** |
| Invocation parsing | **PASS — eight fixtures** |
| Invocation validation | **PASS** |
| Runtime tests | **PASS** |
| Repository-wide validation | **PASS** |
| Blocking categories | **PASS — all 15** |
| `git diff --check` | **PASS** |
| Windows PowerShell 5.1 strict-mode compatibility | **PASS** |
| Registry validation input immutability | **PASS** |

Repository-wide validation produced no unintended tracked change.

## Fixture and diagnostic evidence

### ParsedInvocation diagnostics

- `ZOOS_PARSED_SOURCE_LOCATION_REQUIRED` — a `1.2.0` declaration omits
  `source_location`;
- `ZOOS_PARSED_SOURCE_LOCATION_EMPTY` — a `1.2.0` declaration supplies an
  empty location.

### Council registry diagnostics

- `ZOOS-REG-027` — missing optional mapping or incomplete exact mapping;
- `ZOOS-REG-028` — duplicate source mapping;
- `ZOOS-REG-029` — ambiguous source mapping;
- `ZOOS-REG-030` — duplicate target mapping;
- `ZOOS-REG-031` — unknown target;
- `ZOOS-REG-032` — malformed mapping entry;
- `ZOOS-REG-033` — invalid Council rule shape.

Focused negative fixtures demonstrated that each malformed condition fails
closed for its intended diagnostic.

## Scope confirmation

P4-P2 implemented prerequisite governance and parser provenance only.

Explicitly:

- no Candidate runtime was implemented;
- no CandidateSet runtime was implemented;
- no RegistrySnapshot runtime was implemented;
- no registry-loader runtime was implemented;
- no candidate construction or candidate identity was implemented;
- no precedence execution occurred;
- no winner selection or conflict resolution was implemented;
- no unresolved-rule execution occurred;
- no ResolutionTrace producer was implemented;
- no Resolved Field Set was produced;
- no legacy-adapter migration occurred;
- no NormalizedManifest construction occurred;
- no Batch 4.1 runtime was implemented;
- no Batch 4.2 or later behavior was implemented;
- no Phase 5 behavior was introduced;
- `ZOOS-GAP-002` remains unchanged;
- `ZOOS-GAP-003` remains unchanged.

Protected precedence artifacts, ResolutionTrace artifacts, NormalizedManifest
artifacts, the legacy adapter, and the production normalizer remained unchanged.

## Knowledge capture

The following reusable principles are accepted:

1. Provenance belongs on the declaration that produced the value.
2. Downstream correlation must not reconstruct evidence that the parser could
   preserve directly.
3. Compatibility projections may remain while stronger authoritative
   structures are introduced additively.
4. Field vocabularies and source-to-target transformations have separate
   governance ownership.
5. Runtime applies policy but does not define it.
6. Registry validation must reject incomplete, ambiguous, duplicate,
   malformed, or unregistered transformations.
7. Accepted versioned artifacts are immutable.

These principles do not authorize Candidate runtime, resolution runtime, or
copying ZOOS-specific semantics into another governed system.

## Authorization status

| Work item | Status |
|---|---|
| P4-G0 | **ACCEPTED** |
| P4-P1 | **ACCEPTED** |
| P4-P2 | **ACCEPTED** |
| Batch 4.1 conference flags | **RESOLVED** |
| Batch 4.1 implementation-task preparation | **ELIGIBLE FOR SEPARATE REVIEW** |
| Batch 4.1 runtime implementation | **NOT YET AUTHORIZED** |
| Batch 4.2 and later | **NOT AUTHORIZED** |
| Phase 5 | **NOT AUTHORIZED** |

Eligibility for task preparation is not implementation authorization. Batch
4.1 requires its own bounded task, verified baseline, implementation report,
validation evidence, architectural review, and explicit authorization.

## Acceptance result

**P4-P2 — Candidate Provenance and Explicit Council Mapping Prerequisites:
ACCEPTED**
