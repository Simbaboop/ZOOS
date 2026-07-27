---
title: "ZOOS Implementation Program Phase 4 Batch 4.1 Candidate Model and Registry Access Proposal"
status: "PROPOSED - IMPLEMENTATION BLOCKED"
last_reviewed: "2026-07-27"
implementation_program: "ZOOS Implementation Program v1.0"
phase: "4"
batch: "4.1"
baseline_commit: "814990dd2349edf14f50d722a23c10bdbed54ac7"
baseline_tag: "zoos-phase4-p4-p1-registry-governance-accepted"
runtime_authorized: false
implementation_task_authorized: false
---

# ZOOS Implementation Program Phase 4 Batch 4.1
## Candidate Model and Registry Access Proposal

## 1. Status and control metadata

This is an architectural proposal only.

It does not authorize or implement:

- Batch 4.1 runtime code;
- a Batch 4.1 implementation task;
- a new canonical contract;
- any later Phase 4 batch;
- Phase 5.

IGL governance applies. Repository evidence and higher canonical authority retain
veto power over this proposal, legacy behavior, convenience, and inferred
policy.

The proposal identifies two stop-level prerequisites that must be resolved
before implementation-task preparation:

1. duplicate explicit declarations cannot be deterministically correlated with
   their source locations under the current `ParsedInvocation` shape;
2. the registered explicit Council rule does not govern transformation from the
   parser vocabulary to the target manifest-field vocabulary.

## 2. Baseline

Verified baseline:

- repository: `C:\SimbaDev\ZOOS`;
- branch: `feature/phase4-registry-resolution`;
- HEAD: `814990dd2349edf14f50d722a23c10bdbed54ac7`;
- baseline tag: `zoos-phase4-p4-p1-registry-governance-accepted`;
- working tree: clean;
- Manifest Field Registry: `1.1.0`;
- Resolution Rule Registry: `1.1.0`;
- Precedence Registry: `1.0.0`.

## 3. Governing authorities

The proposal is governed by:

- [Phase 4 Architecture and Prerequisite Acceptance](../accepted_changes/Accept_ZOOS_Implementation_Program_Phase_4_Architecture_and_Prerequisites.md);
- [P4-P1 Registry Governance Acceptance](../accepted_changes/Accept_ZOOS_Implementation_Program_Phase_4_P4-P1_Registry_Governance_Prerequisites.md);
- [ParsedInvocation contract](../../runtime/contracts/parsed_invocation.contract.yaml);
- [ParsedInvocation schema](../../runtime/schemas/parsed_invocation.schema.yaml);
- [ResolutionTrace contract](../../runtime/contracts/resolution_trace.contract.yaml);
- [ResolutionTrace schema](../../runtime/schemas/resolution_trace.schema.yaml);
- [Manifest Field Registry](../../runtime/registry/manifest_field_registry.yaml);
- [Resolution Rule Registry](../../runtime/registry/resolution_rule_registry.yaml);
- [Precedence Registry](../../runtime/registry/precedence_registry.yaml);
- [Phase 3 parser](../../runtime/src/Invocation/Parse-ZOOSInvocation.ps1);
- [temporary legacy-view adapter](../../runtime/src/Invocation/ConvertTo-ZOOSLegacyInvocationView.ps1);
- [Invocation runtime conventions](../../runtime/src/Invocation/README.md);
- [runtime test conventions](../../runtime/tests/run_tests.ps1);
- [repository validation](../../validation/run_all.ps1);
- [Anti-Sprawl Laws](../../00_Canonical/Anti_Sprawl_Laws.md).

The accepted P4-P1 boundary remains:

```text
ParsedInvocation
        ↓
Candidate Collection
        ↓
Registry-Driven Resolution
        ├── ResolutionTrace
        ↓
Resolved Field Set internal projection
```

## 4. Problem statement

Phase 3 produces syntax-preserving `ParsedInvocation` objects. P4-P1 now
governs:

- which fields are `RESOLVED` or `CONSTRUCTED`;
- which explicit-input rules are registered;
- one generic unresolved-preservation outcome;
- registry identity and immutability.

The runtime still lacks a bounded mechanism that can:

- load the exact accepted registries without mutating them;
- prove the registry snapshot used;
- transform already-parsed explicit declarations into deterministic candidate
  records;
- preserve duplicates, contradictions, order, diagnostics, and provenance;
- reject candidate construction for unknown or `CONSTRUCTED` fields.

Without a candidate boundary, deterministic field resolution would either
consume parser-specific objects directly or duplicate registry policy in
runtime code.

## 5. Batch 4.1 objective

Batch 4.1 should establish only:

1. an internal deterministic Candidate representation;
2. an internal deterministic CandidateSet projection;
3. read-only access to the three accepted registries;
4. deterministic RegistrySnapshot identity;
5. construction of candidates from already-parsed explicit declarations;
6. internal validation and fixtures.

Preferred output:

```text
ParsedInvocation
        ↓
Candidate Construction
        ├── CandidateSet internal projection
        └── RegistrySnapshot internal projection
```

Batch 4.1 stops at this boundary.

## 6. Explicit non-goals

Batch 4.1 must not:

- select a winning candidate;
- compare precedence ranks;
- resolve conflicts;
- execute the unresolved-preservation rule;
- execute inference or default policy;
- generate inferred, inherited, policy, or default candidates unless separately
  governed and authorized;
- produce `ResolutionTrace`;
- produce a Resolved Field Set;
- migrate or replace the legacy adapter;
- construct `NormalizedManifest`;
- modify existing canonical contracts;
- redirect production normalization through the new path;
- implement Phase 5.

## 7. Current-state findings

### 7.1 Parsed invocation

`ParsedInvocation 1.1.0` preserves:

- explicit declarations with `field_name`, `value`, and `source_order`;
- duplicate declarations;
- unresolved tokens;
- unknown fields;
- parser diagnostics;
- source locations;
- unaccepted candidate signals.

However, each `explicit_fields` entry does not contain its own
`source_location`. Locations are stored separately as `field_name` and
`location`, without `source_order`, and the parser sorts them by location.

Consequently, repeated declarations of the same field cannot always be joined
back to their exact locations deterministically. Lexical location sorting can
also differ from source order, such as `line:10` sorting before `line:2`.

### 7.2 Explicit rule attachment

Six active explicit-input rules exist. Each now uses `rule_scope: FIELD` and
identifies its parser input through `trigger_conditions.input`.

The following mappings are structurally available:

| Parsed input | Target field |
|---|---|
| `request` | `request` |
| `level` | `level` |
| `geography` | `geography` |
| `council_preference` | `council_mode` |
| `output_preference` | `output_contract` |
| `explicit_engines` | `requested_engines` |

The Council mapping is semantically incomplete. Parser values include
`required`, `optional`, and `off`, while `council_mode` permits `REQUIRED` and
`OFF`. No registered transformation defines case conversion or the disposition
of `optional`.

Candidate construction must not invent that mapping.

### 7.3 Production modes

Candidate construction is permitted only for fields registered as `RESOLVED`.
`CONSTRUCTED` fields must not receive ordinary candidates.

The generic unresolved-preservation rule is not candidate-producing and has no
candidate precedence.

### 7.4 Compatibility

The temporary legacy adapter still contains application, geography, level,
decision, Council, and fallback policy. Batch 4.1 must not execute, migrate, or
canonize these heuristics.

## 8. Architectural options considered

### Option A — New canonical Candidate and CandidateSet contracts

Rejected for Batch 4.1.

There is no demonstrated cross-system or persistence boundary requiring new
canonical contracts. Creating them would introduce schema, versioning,
compatibility, migration, and acceptance obligations before the internal model
has operational evidence.

### Option B — Schema-governed internal contracts

Not recommended initially.

Dedicated schemas would look canonical and risk creating duplicate authority.
Internal validators and fixture-driven tests are sufficient for the bounded
runtime representation.

### Option C — Untyped hashtables passed between functions

Rejected.

Untyped structures would weaken deterministic ordering, validation,
immutability, and auditability.

### Option D — Deterministic internal models with private validation

Recommended.

Use ordered, immutable-by-convention internal projections constructed and
validated by bounded functions. They remain subordinate to existing canonical
contracts and registries and are not serialized as new canonical artifacts.

## 9. Recommended architecture

The minimum architecture is:

```text
ParsedInvocation 1.0/1.1
        ↓ validate
Read-only Registry Loader
        ├── Manifest Field Registry 1.1.0
        ├── Resolution Rule Registry 1.1.0
        └── Precedence Registry 1.0.0
        ↓
RegistrySnapshot internal projection
        ↓
Explicit Candidate Constructor
        ↓
CandidateSet internal projection
        ↓ validate and return
```

No resolver consumes CandidateSet during Batch 4.1. Existing production
normalization remains unchanged.

Implementation-task preparation must wait until the conference flags in section
24 are resolved.

## 10. Candidate model

Candidate should remain an internal ordered object.

### 10.1 Minimum proposed fields

| Field | Purpose | Source |
|---|---|---|
| `candidate_id` | Deterministic internal identity | Constructed |
| `field_name` | Canonical registered target | Resolution Rule Registry |
| `value` | Original parsed explicit value | `ParsedInvocation.explicit_fields` |
| `candidate_kind` | `EXPLICIT` for Batch 4.1 | Constructor |
| `source_kind` | `PARSED_EXPLICIT_FIELD` | Constructor |
| `source_reference` | Stable declaration reference, not a path | Constructed from source order and parsed contract |
| `source_order` | Declaration ordering | ParsedInvocation |
| `source_location` | Exact declaration location | ParsedInvocation, once correlation is governed |
| `originating_rule_id` | Governing explicit rule | Resolution Rule Registry |
| `precedence_class` | Reference only; not compared | Resolution Rule Registry |
| `explicitness` | `EXPLICIT` | Constructor |
| `provenance` | Parsed contract version and declaration identity | Constructed |
| `diagnostics` | Relevant parser and construction diagnostics | ParsedInvocation and validator |
| `eligibility_state` | Construction eligibility, not resolution status | Validator |

### 10.2 Fields excluded

Do not include:

- selected/winning status;
- precedence rank;
- losing disposition;
- conflict status;
- resolved value;
- resolution rule outcome;
- unresolved outcome;
- resolution reason;
- timestamps;
- runtime machine identity;
- random IDs.

Those belong to later batches or observational telemetry.

### 10.3 Data ownership

- Copied from ParsedInvocation: `value`, `source_order`, exact source location,
  applicable parser diagnostics.
- Attached from registries: canonical `field_name`, `originating_rule_id`,
  `precedence_class`.
- Constructed internally: deterministic identity, source reference,
  explicitness, provenance envelope, eligibility state.
- Prohibited until resolution: winner, rank comparison, conflict disposition,
  resolved value, unresolved declaration.

## 11. Candidate identity

Candidate identity must be deterministic and content-addressed.

### 11.1 Canonical identity tuple

Recommended tuple:

```text
candidate-model-version
canonical-field-name
candidate-kind
source-kind
source-order
originating-rule-id
canonical-value-representation
```

Do not include:

- timestamps;
- random GUIDs;
- `invocation_id` when it is randomly generated;
- absolute paths;
- machine identity;
- dictionary enumeration order.

### 11.2 Canonical value representation

Use a deterministic, type-preserving representation:

- explicit type tag;
- invariant numeric representation;
- lower-case JSON Boolean and null tokens;
- UTF-8 strings with governed escaping;
- arrays retaining source order;
- objects ordered by property name only where the ParsedInvocation contract
  permits objects.

Batch 4.1 must not normalize semantic values, change case, trim meaning-bearing
content, or map aliases while creating identity.

### 11.3 Candidate ID

Recommended form:

```text
CAND-<uppercase SHA-256 of canonical identity tuple>
```

The full hash should be retained internally. Truncation is unnecessary and
increases collision risk.

### 11.4 Collision handling

If two different canonical identity tuples produce the same candidate ID:

- stop;
- return a blocking identity-collision diagnostic;
- preserve both source declarations in diagnostic evidence;
- do not add a suffix, random value, or first-wins discriminator.

Identical repeated declarations remain separate because `source_order` differs.

## 12. CandidateSet internal projection

CandidateSet remains an internal deterministic projection, not a canonical
contract.

Minimum fields:

```text
model_name
model_version
parsed_contract_version
registry_snapshot_id
candidates
diagnostics
```

Requirements:

- candidates ordered by `source_order`, then canonical field name, then
  candidate ID;
- diagnostics ordered by blocking class, code, field, source order;
- no timestamps or random identifiers;
- no winner or field-resolution projection;
- no implicit deduplication;
- no persistence as a canonical repository artifact.

Repeated and contradictory declarations remain distinct candidates. Duplicate
values from different locations remain distinct. CandidateSet must never apply
first-declaration-wins.

## 13. Registry-access layer

Use a small read-only loader, not a registry-service framework.

### 13.1 Responsibilities

- load the three configured repository-relative registry files;
- validate them through the existing registry validator before use;
- enforce supported versions;
- expose deterministic lookups;
- preserve declaration order;
- reject duplicate or ambiguous lookup results;
- return deep read-only copies or fresh immutable projections;
- capture exact snapshot identity.

### 13.2 Supported versions

Batch 4.1 should support exactly:

- Manifest Field Registry `1.1.0`;
- Resolution Rule Registry `1.1.0`;
- Precedence Registry `1.0.0`.

Unknown major, minor, or content identity should fail closed unless a later
compatibility policy explicitly expands support.

### 13.3 Lookups

Minimum deterministic lookups:

- manifest field by exact canonical name;
- active FIELD rules by exact `trigger_conditions.input`;
- rule by exact rule ID;
- precedence class by exact name.

Zero and multiple matches must remain distinguishable. Multiple results where
one is required are blocking ambiguity, not declaration-order selection.

### 13.4 Mutation prohibition

The loader must not expose mutable references to parsed registry objects. A
consumer must not be able to change the snapshot or affect a later lookup.

No cache, database, plugin, dependency-injection container, or long-lived
service is justified.

## 14. RegistrySnapshot identity

RegistrySnapshot is an internal identity projection.

### 14.1 Per-registry fields

| Field | Purpose |
|---|---|
| `registry_name` | Stable canonical registry name |
| `registry_version` | Accepted semantic version |
| `schema_version` | Governing schema version |
| `lifecycle_status` | Registry lifecycle state |
| `source_relative_path` | Repository-relative identity |
| `content_sha256` | Hash of exact UTF-8 file bytes |

### 14.2 Set identity

Sort registry entries by `registry_name`. Compute:

```text
REGSET-<SHA-256 of canonical ordered registry identity lines>
```

Each line should include:

```text
registry_name|registry_version|schema_version|lifecycle_status|source_relative_path|content_sha256
```

### 14.3 Excluded observational metadata

Do not include:

- load timestamp;
- absolute path;
- host;
- process ID;
- current user;
- working directory;
- file last-write time.

Observational telemetry may be logged separately later but cannot affect
snapshot identity.

## 15. Explicit-candidate construction

### 15.1 Input validation

Accept only a valid `ParsedInvocation` major version currently supported by the
runtime. Preserve compatibility with `1.0.0` and `1.1.0` where the existing
validator requires it.

Blocking parser diagnostics prevent candidate construction for affected
declarations. They do not authorize silent deletion of evidence.

### 15.2 Rule association

For each explicit declaration:

1. retain its source order and original value;
2. locate active `FIELD` rules whose `trigger_conditions.input` exactly matches
   the parsed field name;
3. require one unambiguous registered rule before constructing a candidate;
4. use the rule's canonical `target_field`;
5. verify that the target exists and is `RESOLVED`;
6. attach the rule ID and precedence-class reference;
7. preserve relevant parser diagnostics;
8. construct deterministic identity;
9. append without deduplication.

This is exact registry association, not precedence execution or semantic
inference.

### 15.3 Declarations without a registered explicit rule

Known parsed fields without an active explicit candidate rule should produce a
deferred diagnostic and no candidate. Unknown fields should produce a blocking
or governed deferred diagnostic according to existing parser validity; they
must not become canonical targets.

Batch 4.1 must not create rules at runtime.

### 15.4 Duplicate preservation

- repeated declarations remain separate;
- contradictory values remain separate;
- identical values at different positions remain separate;
- source order is preserved;
- parser contradiction diagnostics remain attached;
- no winner is selected.

### 15.5 Unresolved tokens and signals

Retain unresolved tokens and unaccepted candidate signals as CandidateSet
diagnostic/provenance context only. They do not become candidates in Batch 4.1.

## 16. Production-mode enforcement

Before constructing a candidate:

- target field must exist;
- target field must be `RESOLVED`;
- ordinary rule scope must be `FIELD`;
- rule action must be candidate-producing and authorized for explicit input;
- rule and precedence references must exist;
- `CONSTRUCTED` targets must fail closed;
- unknown fields must fail closed.

`INV-UNRESOLVED-PRESERVE-001` is excluded from candidate-producing lookup
because:

- its scope is `GENERIC_RESOLVED_FIELDS`;
- its action is `DECLARE_UNRESOLVED`;
- it has no target or candidate precedence.

## 17. Rule and precedence attachment

Batch 4.1 should attach:

- the exact active explicit-input rule ID;
- the rule's precedence-class name as an opaque validated reference.

Batch 4.1 must not:

- look up or attach precedence rank to candidates;
- compare precedence;
- execute rule semantics beyond exact explicit-input association;
- select a candidate;
- declare conflict or unresolved outcome.

This gives Batch 4.2 sufficient deterministic input without duplicating policy.
Batch 4.2 will later load precedence ranks from the same pinned snapshot.

The Council value-mapping gap must be resolved before implementing this
attachment for `council_preference`.

## 18. Error and diagnostic model

Use deterministic internal diagnostics with:

```text
code
severity
blocking
message
field_name
source_order
source_reference
evidence
```

Recommended codes:

| Code | Classification | Meaning |
|---|---|---|
| `ZOOS-CAND-001` | Blocking | Unsupported registry version |
| `ZOOS-CAND-002` | Blocking | Invalid registry snapshot |
| `ZOOS-CAND-003` | Blocking | Unknown manifest field |
| `ZOOS-CAND-004` | Blocking | Candidate targets `CONSTRUCTED` field |
| `ZOOS-CAND-005` | Deferred or blocking by field obligation | Missing registered explicit rule |
| `ZOOS-CAND-006` | Blocking | Invalid precedence reference |
| `ZOOS-CAND-007` | Blocking | Nondeterministic candidate identity |
| `ZOOS-CAND-008` | Blocking | Candidate identity collision |
| `ZOOS-CAND-009` | Blocking | Invalid ParsedInvocation shape |
| `ZOOS-CAND-010` | Blocking | Ambiguous explicit-rule association |
| `ZOOS-CAND-011` | Blocking | Source location cannot be correlated |
| `ZOOS-CAND-012` | Blocking | Explicit value transformation is ungoverned |
| `ZOOS-CAND-013` | Nonblocking | Parser diagnostic preserved |
| `ZOOS-CAND-014` | Deferred | Parsed signal is not candidate-authorized |

Severity must not change ordering, candidate identity, or policy outcome.

## 19. Public and private runtime surface

### 19.1 Public surface

Keep the public surface minimal.

If implementation is later authorized, expose at most one additive,
non-production entry point that accepts a validated ParsedInvocation and
repository root and returns CandidateSet plus RegistrySnapshot.

Do not redirect existing production parsing or normalization.

### 19.2 Private helpers

Likely private helpers:

- registry file loading;
- snapshot construction;
- deterministic value encoding;
- candidate identity calculation;
- rule lookup;
- candidate validation;
- CandidateSet validation;
- deterministic comparison view.

### 19.3 Internal projections

Candidate, CandidateSet, and RegistrySnapshot remain internal. They do not gain
canonical schemas, independent lifecycle governance, or persistence authority.

## 20. Compatibility strategy

Batch 4.1 must be additive.

Preserve:

- ParsedInvocation `1.0.0` and `1.1.0` compatibility where currently required;
- Phase 3 parser behavior;
- the legacy adapter;
- current normalization behavior;
- current runtime contracts and schemas;
- existing fixtures and tests;
- public invocation behavior.

No existing production caller should consume CandidateSet until later
authorization. Candidate construction tests should invoke the additive boundary
directly.

The provenance and Council-mapping conference items require governance before a
compatible implementation can be specified.

## 21. Files likely to be created or modified

This is planning only.

If later authorized, the minimum likely implementation footprint is:

### Potential new files

- `runtime/src/Resolution/Get-ZOOSRegistrySnapshot.ps1`
- `runtime/src/Resolution/New-ZOOSExplicitCandidateSet.ps1`
- `runtime/src/Resolution/Test-ZOOSCandidateSet.ps1`
- `runtime/src/Resolution/ConvertTo-ZOOSDeterministicCandidateValue.ps1`
- `runtime/src/Resolution/README.md`
- focused fixtures under `runtime/tests/fixtures/candidates/`
- focused Batch 4.1 test entry point under `runtime/tests/`

### Potential narrow modifications

- `runtime/tests/run_tests.ps1` to invoke focused Batch 4.1 tests;
- runtime documentation only where necessary to describe the additive boundary.

### Prohibited modifications

- existing runtime contracts and schemas;
- accepted registries unless separately versioned and governed;
- Phase 3 parser or legacy adapter without a prerequisite amendment;
- existing normalization behavior;
- canonical specifications;
- routing, Council, evidence, decision, engine, or execution behavior.

Because this proposal identifies missing provenance and mapping authority,
the final implementation footprint cannot be authorized yet.

## 22. Validation and fixture strategy

Focused tests should cover:

### Registry access

- supported-version acceptance;
- unsupported-version rejection;
- structural validation before use;
- deterministic lookup;
- duplicate lookup rejection;
- declaration-order preservation;
- deterministic snapshot hashes;
- snapshot change on content change;
- immunity to observational metadata;
- mutation isolation.

### Candidate identity

- repeated construction produces identical IDs;
- equivalent parsed inputs produce identical consequential candidates;
- timestamps and random invocation IDs do not affect candidate identity;
- value types remain distinct;
- arrays preserve order;
- object properties serialize deterministically;
- identity collisions fail closed.

### Declaration preservation

- repeated declarations remain distinct;
- contradictory declarations remain distinct;
- duplicate values at different locations remain distinct;
- source order is preserved;
- exact location is retained after the provenance prerequisite is resolved;
- parser diagnostics remain attached.

### Governance enforcement

- unknown field rejected;
- `CONSTRUCTED` target rejected;
- missing explicit rule diagnosed;
- ambiguous rule mapping rejected;
- generic unresolved rule excluded from candidate production;
- explicit rule ID attached;
- precedence-class reference validated but not ranked;
- no winner, conflict, unresolved outcome, inference, or default appears.

### Compatibility and platform

- ParsedInvocation `1.0.0` and `1.1.0` behavior;
- existing Phase 1–3 regressions;
- repository-wide validation;
- Windows PowerShell 5.1 strict mode;
- PowerShell 7 compatibility where available.

No Candidate or CandidateSet canonical schema fixture is justified.

## 23. Risks and mitigations

| Risk | Consequence | Mitigation |
|---|---|---|
| Candidate model becomes accidental canon | Contract sprawl | Keep internal and unpersisted |
| Registry policy duplicated in code | Divergent decisions | Exact lookup; registries remain authority |
| Random or observational identity | Nonrepeatable candidates | Content-addressed canonical tuple |
| Duplicate declarations collapsed | Conflict evidence lost | Preserve every source-ordered declaration |
| Precedence used too early | Hidden winner | Attach name only; no rank lookup |
| Constructed field receives candidate | Phase 5 boundary violation | Enforce production mode |
| Generic unresolved rule treated as candidate | Fake value or precedence | Exclude non-FIELD and non-candidate action |
| Source location miscorrelated | False provenance | Conference prerequisite before implementation |
| Council value transformed procedurally | Policy duplication | Govern mapping before implementation |
| Registry mutation after load | Snapshot identity invalid | Deep-copy read-only projections |
| Framework expansion | Maintenance burden | No service, cache, DI, plugin, or database |

## 24. Conference flags

### P4-4.1-CF-001 — Explicit source-location correlation

**Status: STOP-LEVEL**

`ParsedInvocation.explicit_fields` carries `source_order` but no
`source_location`. `source_locations` carries location but no `source_order` and
is sorted independently.

For repeated declarations, Batch 4.1 cannot always prove which location belongs
to which explicit value. Implementing a positional or lexical join would invent
provenance.

Smallest required governance decision:

- approve an additive ParsedInvocation amendment that places
  `source_location` on each explicit declaration, or adds `source_order` to
  each location record with a one-to-one invariant;
- update the contract, schema, parser, fixtures, and acceptance evidence through
  a separately authorized prerequisite.

### P4-4.1-CF-002 — Explicit Council value mapping

**Status: STOP-LEVEL**

The explicit Council rule maps parser input `council_preference` to target field
`council_mode`, but no registered rule data defines how:

- `required` becomes `REQUIRED`;
- `off` becomes `OFF`;
- `optional` is represented or rejected.

Copying the original value may violate the target field vocabulary. Transforming
it in runtime code would duplicate policy.

Smallest required governance decision:

- govern exact explicit-value transformation or target vocabulary in a
  versioned registry amendment;
- define the disposition of `optional`;
- add validation and compatibility evidence.

### Other stop conditions assessed

- Candidate identity can be deterministic: no conference needed.
- Read-only registry access does not require policy duplication: no conference
  needed.
- Production modes do not conflict with existing accepted contracts: no
  conference needed.
- Candidate and CandidateSet do not require canonical contracts: no conference
  needed.
- ResolutionTrace production is not required in Batch 4.1: no conference needed.
- The legacy adapter need not be replaced: no conference needed.

Implementation-task preparation must stop until both active conference flags are
resolved or explicitly accepted with bounded deviations.

## 25. Knowledge capture

Reusable principles:

1. Candidate construction preserves evidence; it does not decide.
2. Deterministic identity must exclude observational and random state.
3. Duplicate declarations are evidence, not noise.
4. Registry attachment is not registry execution.
5. A precedence reference may be carried before ranks are compared.
6. Internal models should remain internal until a real boundary proves a
   canonical contract necessary.
7. Provenance must be joined by governed identity, never positional guesswork.
8. Value transformation is policy and belongs in governed registries, not
   convenience code.
9. Production modes protect the resolution/manifest-construction boundary.
10. Registry snapshots require content identity, not merely version labels.

## 26. Proposed implementation batches

These subdivisions are planning only.

### 4.1-P — Prerequisite resolution

- resolve explicit source-location correlation;
- govern explicit Council value mapping;
- validate and accept any required versioned amendments.

### 4.1-A — Registry loader and snapshot identity

- bounded read-only registry loading;
- supported-version gate;
- deterministic lookup;
- RegistrySnapshot identity;
- mutation-isolation tests.

### 4.1-B — Candidate internal model and identity

- internal Candidate and CandidateSet projections;
- deterministic value representation;
- content-addressed candidate IDs;
- internal validation.

### 4.1-C — Explicit candidate construction

- exact explicit-rule association;
- production-mode enforcement;
- duplicate and contradiction preservation;
- diagnostic preservation.

### 4.1-D — Validation, fixtures, and compatibility

- focused registry and candidate fixtures;
- determinism and collision tests;
- PowerShell strict-mode testing;
- Phase 1–3 and repository regression validation.

No subdivision is authorized by this proposal.

## 27. Acceptance criteria

Batch 4.1 architecture may proceed to implementation-task preparation only
when:

- P4-4.1-CF-001 is resolved by governed provenance correlation;
- P4-4.1-CF-002 is resolved by registered value-mapping policy;
- Candidate and CandidateSet remain internal;
- no new canonical contract is required;
- registry versions and content hashes can be pinned;
- registry access is read-only and mutation-isolated;
- candidate identity is deterministic and collision-safe;
- candidates are created only for `RESOLVED` fields;
- duplicate and contradictory declarations remain separate;
- source order and exact source location are preserved;
- only registered explicit-input rules create Batch 4.1 candidates;
- precedence class is attached only as a validated reference;
- no rank comparison or winner selection occurs;
- generic unresolved preservation produces no candidate;
- existing normalization and legacy adapter behavior remain unchanged;
- all focused and existing validations pass;
- protected contracts, schemas, registries, and production runtime remain
  unchanged except through separately accepted prerequisites.

## 28. Authorization recommendation

Batch 4.1 is architecturally viable using deterministic internal Candidate,
CandidateSet, and RegistrySnapshot projections with a small read-only registry
loader.

Implementation-task preparation is not yet safe because exact declaration
provenance and Council value transformation are not fully governed. Proceeding
would require either invented provenance or duplicated policy, both of which
violate the accepted Phase 4 controls.

**CONFERENCE REQUIRED**
