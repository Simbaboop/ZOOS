---
title: "Accept ZOOS Implementation Program Phase 4 Batch 4.1 Conference Resolution and Prerequisite Authorization"
status: "ACCEPTED"
last_ratified: "2026-07-27"
ratified_by:
  - "Simba Kanjanda"
effective_date: "2026-07-27"
implementation_program: "ZOOS Implementation Program v1.0"
phase: "4"
governance_gate: "P4-P2"
baseline_commit: "814990dd2349edf14f50d722a23c10bdbed54ac7"
baseline_tag: "zoos-phase4-p4-p1-registry-governance-accepted"
decision: "RESOLVE AND AUTHORIZE PREREQUISITE CORRECTION"
next_authorized_work: "P4-P2 - Candidate Provenance and Explicit Council Mapping Prerequisites"
batch_4_1_runtime_authorized: false
---

# Phase 4 Batch 4.1 Conference Resolution and Prerequisite Authorization

## Decision

**RESOLVE AND AUTHORIZE PREREQUISITE CORRECTION**

This record resolves the architecture of conference flags
`P4-4.1-CF-001` and `P4-4.1-CF-002`.

It authorizes preparation and implementation of the bounded prerequisite
micro-batch `P4-P2 - Candidate Provenance and Explicit Council Mapping
Prerequisites`.

It does not authorize:

- Batch 4.1 runtime implementation;
- Candidate or CandidateSet runtime models;
- registry-loader runtime;
- any later Phase 4 batch;
- Phase 5 behavior.

IGL governance applies. Repository evidence and higher canonical authority
retain veto power over implementation convenience, legacy behavior, and
unstated policy.

## Governing baseline

This decision is based on:

- repository: `C:\SimbaDev\ZOOS`;
- branch: `feature/phase4-registry-resolution`;
- HEAD: `814990dd2349edf14f50d722a23c10bdbed54ac7`;
- baseline tag: `zoos-phase4-p4-p1-registry-governance-accepted`;
- working tree at authorization: the untracked Batch 4.1 architectural
  proposal only;
- Manifest Field Registry: `1.1.0`;
- Resolution Rule Registry: `1.1.0`;
- Precedence Registry: `1.0.0`.

No baseline commit, tag, accepted registry version, or previously accepted
artifact is modified by this record.

## Governing authorities inspected

This record is governed by and must be read with:

- [Batch 4.1 Candidate Model and Registry Access Proposal](../change_proposals/ZOOS_Implementation_Program_Phase_4_Batch_4.1_Candidate_Model_and_Registry_Access_Proposal.md);
- [Phase 4 Architecture and Prerequisites Acceptance](Accept_ZOOS_Implementation_Program_Phase_4_Architecture_and_Prerequisites.md);
- [P4-P1 Registry Governance Prerequisites Acceptance](Accept_ZOOS_Implementation_Program_Phase_4_P4-P1_Registry_Governance_Prerequisites.md);
- [Phase 3 Modular Invocation Parsing Acceptance](Accept_ZOOS_Implementation_Program_Phase_3_Modular_Invocation_Parsing.md);
- [ParsedInvocation contract](../../runtime/contracts/parsed_invocation.contract.yaml);
- [ParsedInvocation schema](../../runtime/schemas/parsed_invocation.schema.yaml);
- [Phase 3 parser](../../runtime/src/Invocation/Parse-ZOOSInvocation.ps1);
- [ParsedInvocation valid fixture](../../validation/fixtures/runtime_contracts/parsed_invocation.valid.json);
- [Phase 3 invocation fixtures](../../validation/fixtures/invocation_parsing/cases.json);
- [Manifest Field Registry](../../runtime/registry/manifest_field_registry.yaml);
- [Resolution Rule Registry](../../runtime/registry/resolution_rule_registry.yaml);
- [Precedence Registry](../../runtime/registry/precedence_registry.yaml);
- [Dynamic Council Specification](../../03_Council/ZOOS_Dynamic_Council_Specification_v1.0.md);
- [Invocation Standard](../../05_Invocation/ZOOS_Invocation_Standard_v1.0.md).

The authorities establish that:

- `ParsedInvocation` is the source contract for explicit declaration data;
- accepted registry versions are immutable;
- field governance owns target-field semantics;
- rule governance owns source-to-target transformation policy;
- runtime implements governed mechanism and must not invent policy;
- Batch 4.1 and later work require separate authorization.

## Conference flag P4-4.1-CF-001

### Finding

`ParsedInvocation.explicit_fields` carries `source_order` but does not carry
`source_location` directly.

The separate top-level `source_locations` collection contains field names and
locations, but it does not contain the declaration's `source_order`. Repeated
declarations therefore cannot be joined one-to-one without using positional,
lexical, or inferred correlation.

Such a join would fabricate provenance and violate deterministic candidate
construction.

### Accepted resolution

`ParsedInvocation` shall advance additively from `1.1.0` to `1.2.0`.

Version `1.2.0` shall:

- add `source_location` directly to every `explicit_fields` declaration;
- preserve `source_order`;
- require every explicit declaration to carry its own location;
- make declaration-level `source_location` authoritative for future candidate
  construction;
- retain the top-level `source_locations` structure only where current
  backward compatibility requires it;
- prohibit positional, lexical, ordinal-array, or inferred joins between
  separate collections;
- preserve compatibility with `ParsedInvocation` `1.0.0` and `1.1.0`
  consumers where currently required.

The declaration is the authoritative provenance boundary. A downstream stage
must not reconstruct declaration provenance from independent collections.

### Required P4-P2 implementation scope

The future bounded prerequisite implementation shall update only what is
directly required for the additive amendment:

- ParsedInvocation contract documentation;
- ParsedInvocation schema;
- parser emission;
- directly affected fixtures;
- parser tests;
- compatibility tests;
- Phase 3 regression validation;
- directly related documentation and acceptance evidence.

The amendment must remain additive within the existing major contract version.
It must not silently coerce older contract versions into `1.2.0`.

## Conference flag P4-4.1-CF-002

### Finding

The registered explicit Council rule maps the parser input
`council_preference` to the manifest target `council_mode`, but the current
governance artifacts do not define the complete target vocabulary or the
source-to-target value transformation.

The parser recognizes:

- `required`;
- `optional`;
- `off`.

The Manifest Field Registry `1.1.0` currently permits:

- `REQUIRED`;
- `OFF`.

The Resolution Rule Registry `1.1.0` identifies the source and target but
contains no governed value mapping. Runtime implementation would therefore
need to invent or duplicate policy, particularly for `optional`.

### Accepted target vocabulary

The governed `council_mode` target vocabulary shall be:

- `REQUIRED`;
- `OPTIONAL`;
- `OFF`.

### Accepted explicit mapping

The governed mapping shall be:

| Explicit source value | Target value |
|---|---|
| `required` | `REQUIRED` |
| `optional` | `OPTIONAL` |
| `off` | `OFF` |

The mapping is exact and case-governed at the applicable contract and rule
boundaries. No additional source value or target value is authorized by this
record.

### Policy ownership

Policy ownership is assigned as follows:

- the Manifest Field Registry owns the permitted `council_mode` target
  vocabulary;
- the Resolution Rule Registry owns the explicit
  `council_preference`-to-`council_mode` value mapping;
- runtime code applies the governed mapping;
- runtime code must not define, expand, infer, or duplicate the mapping;
- an unsupported source value must not be silently transformed, defaulted,
  accepted, or converted into an eligible candidate.

An unsupported source value shall produce:

- no eligible candidate; and
- a governed blocking diagnostic.

The diagnostic code and structured representation must be established through
the bounded P4-P2 implementation and validation process without broadening
runtime policy.

### Required P4-P2 implementation scope

The future bounded prerequisite implementation shall:

- add the governed `council_mode` target domain to the Manifest Field
  Registry;
- add the exact mapping to `INV-EXPLICIT-COUNCIL-001`;
- increment every semantically affected registry version;
- update only directly affected registry schemas;
- update directly affected fixtures and cross-registry validation;
- preserve registry immutability and historical-version requirements;
- produce validation and acceptance evidence.

Registry versions `1.1.0` must not be rewritten in place after acceptance.
Any semantic amendment must be represented by a new version and immutable
checkpoint.

## P4-P2 prerequisite designation

This record authorizes preparation and implementation of:

**P4-P2 - Candidate Provenance and Explicit Council Mapping Prerequisites**

P4-P2 is a governance-prerequisite micro-batch. It is not Batch 4.1 runtime
implementation.

### Authorized P4-P2 scope

P4-P2 is limited to:

1. `ParsedInvocation 1.2.0` declaration-level `source_location`.
2. Parser, schema, fixture, documentation, and compatibility updates directly
   required for that additive amendment.
3. The governed `council_mode` vocabulary.
4. The governed `council_preference`-to-`council_mode` mapping.
5. Directly related registry, registry-schema, fixture, validator, and
   documentation updates.
6. Focused validation, regression validation, implementation reporting, and
   acceptance evidence.

### Explicitly prohibited P4-P2 work

P4-P2 must not implement:

- Candidate or CandidateSet runtime models;
- a standalone Candidate or CandidateSet canonical contract;
- registry-loader runtime;
- RegistrySnapshot runtime production;
- candidate construction;
- candidate identity;
- candidate eligibility processing;
- precedence execution or comparison;
- winner selection;
- conflict resolution;
- unresolved-rule execution;
- inference or default policy execution;
- ResolutionTrace production;
- Resolved Field Set production;
- legacy-adapter migration or replacement;
- NormalizedManifest construction;
- Batch 4.1 runtime;
- Batch 4.2 or later behavior;
- Phase 5 behavior.

No prohibited work becomes authorized merely because it appears convenient
while implementing a prerequisite.

## Authorization status

| Work item | Status |
|---|---|
| `P4-G0` | **ACCEPTED** |
| `P4-P1` | **ACCEPTED** |
| Batch 4.1 architectural proposal | **CONFERENCE FINDINGS RESOLVED ARCHITECTURALLY** |
| P4-P2 prerequisite task preparation | **AUTHORIZED** |
| P4-P2 prerequisite implementation | **AUTHORIZED AS BOUNDED WORK; NOT AUTOMATICALLY ACCEPTED** |
| Batch 4.1 runtime implementation | **NOT AUTHORIZED** |
| Batch 4.2 and later | **NOT AUTHORIZED** |
| Phase 5 | **NOT AUTHORIZED** |

Authorization of P4-P2 implementation does not constitute acceptance of its
future implementation. Acceptance requires:

- a bounded implementation task;
- verified baseline gates;
- an implementation report;
- all required validation evidence;
- architectural and scope review;
- explicit human acceptance;
- knowledge capture;
- an immutable commit and tag only after separately authorized repository
  review.

## Compatibility requirements

P4-P2 shall preserve:

- existing supported `ParsedInvocation 1.0.0` consumers;
- existing supported `ParsedInvocation 1.1.0` consumers;
- the Phase 3 parser's non-policy boundary;
- the Phase 3 legacy-view adapter;
- existing normalization behavior;
- existing runtime contracts not directly amended by P4-P2;
- Phase 1 through Phase 3 regression behavior;
- accepted historical registry versions.

Compatibility must be proved through explicit fixtures and tests. It must not
be claimed through silent coercion or inferred equivalence.

The top-level `source_locations` structure may remain for compatibility, but
future Candidate construction must use declaration-level `source_location`
from `ParsedInvocation 1.2.0`.

## Validation and acceptance gates

P4-P2 implementation may be accepted only if evidence demonstrates:

- every `ParsedInvocation 1.2.0` explicit declaration carries
  `source_location`;
- `source_order` remains deterministic and preserved;
- repeated declarations retain one-to-one value, order, and location
  correlation;
- no positional, lexical, or inferred join is used;
- `ParsedInvocation 1.0.0` and `1.1.0` compatibility remains valid where
  required;
- `council_mode` permits exactly `REQUIRED`, `OPTIONAL`, and `OFF`;
- `INV-EXPLICIT-COUNCIL-001` owns exactly the accepted three-value mapping;
- unsupported source values yield no eligible candidate and a blocking
  diagnostic;
- runtime does not duplicate the mapping;
- every affected registry receives an appropriate semantic version increment;
- accepted registry versions remain immutable;
- registry, schema, fixture, and cross-registry validation pass;
- Phase 3 parser and compatibility regressions pass;
- repository-wide validation passes;
- no Batch 4.1 runtime capability is introduced.

Failure of any gate blocks P4-P2 acceptance and leaves Batch 4.1 runtime
unauthorized.

## Knowledge capture

The following principles are accepted:

1. **Provenance attaches at the declaration boundary.** Downstream stages must
   consume provenance, not reconstruct it.
2. **Repeated declarations require one-to-one correlation.** Value, source
   order, and source location must travel together.
3. **Field vocabularies belong to field governance.** A target field's
   permitted values are governed by the Manifest Field Registry.
4. **Transformations belong to rule governance.** Source-to-target mappings
   are governed by the Resolution Rule Registry.
5. **Runtime applies policy but does not invent it.** Mechanism must not become
   a second policy authority.
6. **Compatibility amendments are versioned and evidenced.** Additive changes
   require explicit versions, fixtures, regression proof, and acceptance.
7. **Accepted registries are immutable.** Semantic correction creates a new
   registry version rather than rewriting accepted history.

These principles may inform other governed systems, but this record authorizes
only the bounded ZOOS P4-P2 prerequisite work.

## Stop conditions

P4-P2 must stop and return for governance review if:

- declaration-level provenance cannot be added without a breaking major
  contract change;
- compatibility requires inferred joins between collections;
- the Council mapping cannot be represented as registry-owned policy;
- an accepted registry version would need in-place mutation;
- runtime source would need to define or duplicate the mapping;
- Candidate, CandidateSet, ResolutionTrace, or resolver runtime becomes
  necessary;
- Batch 4.1 behavior would be activated;
- any protected scope must be modified beyond the directly authorized
  prerequisite artifacts.

No implementation may bypass these stop conditions.

## Deferred and preserved items

The following remain deferred or prohibited:

- Batch 4.1 implementation-task preparation beyond P4-P2;
- Batch 4.1 Candidate Model and Registry Access runtime;
- Batch 4.2 deterministic field resolution;
- Batch 4.3 ResolutionTrace production;
- Batch 4.4 legacy policy migration and Phase 4 acceptance;
- legacy-adapter retirement;
- NormalizedManifest construction;
- Phase 5;
- any unrelated gap, refactor, or compatibility migration.

The Batch 4.1 proposal remains unchanged. Its two conference findings are
resolved architecturally by this record, but its runtime recommendation is not
converted into implementation authorization.

## Next authorized action

After this governance record is reviewed, validated, committed, and tagged
under the applicable repository procedure, the next authorized action is:

**prepare the bounded P4-P2 implementation task.**

The task must reproduce the scope, prohibitions, validation gates, and stop
conditions in this record.

This documentation action does not create that task, implement P4-P2, stage
changes, create a commit, create or move a tag, or push repository state.

## Final governance statement

**Conference flags `P4-4.1-CF-001` and `P4-4.1-CF-002` are resolved
architecturally.**

**P4-P2 task preparation and bounded prerequisite implementation are
authorized, subject to separate implementation review and acceptance.**

**Batch 4.1 runtime implementation, Batch 4.2 and later, and Phase 5 remain
not authorized.**
