---
title: "Accept ZOOS Implementation Program Phase 3 - Modular Invocation Parsing"
status: "ACCEPTED WITH CANONICAL ADDENDUM"
last_ratified: "2026-07-26"
ratified_by:
  - "Simba Kanjanda"
effective_date: "2026-07-26"
implementation_program: "ZOOS Implementation Program v1.0"
phase: "3"
accepted_implementation_commits:
  - "fe8287cfa2eb7ce832f075285e7ecbba6a528f5d"
  - "1032f00c2d2ff1c64a96a30faad30ffd4282b77c"
implementation_tag: "zoos-phase3-modular-invocation-parsing"
phase_2_baseline_tag: "zoos-phase2-runtime-contracts"
---

# Phase 3 Acceptance and Canonical Addendum

## Decision

**ACCEPT PHASE 3 WITH CANONICAL ADDENDUM**

ZOOS Implementation Program v1.0 Phase 3 - Modular Invocation Parsing is
accepted subject to the amendments, migration debt, limitations, evidence, and
deferred gaps recorded below.

This record governs the implementation-program phase. It does not advance the
separately governed ZOOS Canonical Development Stage 4, which remains subject to
its own entry conditions and recorded authorization.

## Accepted implementation

- Commit `fe8287c` (`fe8287cfa2eb7ce832f075285e7ecbba6a528f5d`) - modular invocation parsing.
- Commit `1032f00` (`1032f00c2d2ff1c64a96a30faad30ffd4282b77c`) - validation harness correction.
- Implementation tag: `zoos-phase3-modular-invocation-parsing`.
- Phase 2 baseline tag: `zoos-phase2-runtime-contracts`.

## ParsedInvocation v1.1 amendment

`ParsedInvocation` advances from version `1.0.0` to `1.1.0` through an additive
minor-version amendment.

The following optional diagnostic fields are approved:

- `blocking`
- `source_location`
- `affected_field`
- `basis`

The schema accepts `1.0.0` and `1.1.0`. The major version remains unchanged. The
change is backward-compatible for conforming consumers. Consumers must continue
to validate supported major versions. Silent coercion between contract versions
or representations is prohibited.

## Parser boundary

The canonical compatibility transformation is:

```text
RawInvocation
    ->
ParsedInvocation
    ->
Legacy compatibility adapter
    ->
Existing normalization pipeline
```

Parsing now preserves:

- explicit declarations;
- source order;
- duplicates;
- unresolved tokens;
- unknown fields;
- source locations;
- structured diagnostics;
- unaccepted candidate signals.

The parser recognizes syntax and produces governed contract objects. It does not
make candidate signals authoritative or silently convert syntax into canonical
policy.

## Temporary migration debt

`ConvertTo-ZOOSLegacyInvocationView` is accepted as temporary compatibility
infrastructure.

It currently contains policy-resolution behavior, including:

- application inference;
- geography inference;
- execution-level inference or defaulting;
- requested-decision inference;
- council-preference inference;
- output-contract fallback.

The adapter is not a canonical policy authority. Its behavior is migration debt,
not permission for future policy to remain embedded in compatibility code.

Replacement ownership is assigned to:

- ZOOS Implementation Program Phase 4 - Registry-Driven Resolution Engine;
- ZOOS Implementation Program Phase 5 - Canonical Manifest Builder.

The adapter may be retired only after registry-driven resolution and canonical
manifest construction reproduce required legacy compatibility behavior and pass
regression validation.

## Parsing limitations

The bounded JSON parsing implementation has known limitations for:

- nested objects;
- arrays containing complex objects;
- complex escaped strings;
- multiline or recursively structured values.

These limitations are accepted for the currently governed invocation shape. They
must not be silently generalized to broader JSON or arbitrary structured-input
support. Any expansion requires explicit contract, parser, fixture, and regression
coverage.

## Determinism evidence

Two independent parse executions from the same `RawInvocation` produced equivalent
deterministic contract views.

The following observational fields were excluded from deterministic semantic
comparison:

- `invocation_id`;
- `received_at`;
- `parsed_at`;
- `raw_invocation_reference`, where applicable.

Deterministic semantic equivalence does not require identical observational
timestamps or invocation identities. Consequential parsed content must remain
equivalent.

## Validation evidence

The accepted implementation evidence records:

- 11 normalization registry fixtures passed;
- 38 runtime contract fixture cases passed;
- public invocation shape passed;
- Stage 3 runtime tests passed;
- all 15 repository blocking checks passed;
- `git diff --check` passed.

## Validation correction

Commit `1032f00` corrected:

- strict-mode scalar/array handling for schema types;
- optional `expected_status` and `expected_code` fixture metadata handling.

The correction changed no runtime, contract, schema, parser, normalization,
routing, Council, or execution behavior.

## Knowledge capture

### Pattern

**Parser Boundary Before Semantic Migration**

### Governing lesson

Syntax recognition must be separated from policy resolution before canonical
semantic migration.

### Applicability

- ZOOS;
- GinzaAIpro command parsing;
- COSMOS experiment invocation;
- SIMYLE ecosystem routing;
- future governed runtime pipelines.

This pattern is reusable knowledge, not permission to copy implementation-specific
heuristics into other systems.

## Deferred gaps

- `ZOOS-GAP-002` remains unresolved.
- `ZOOS-GAP-003` remains provisional unless and until an existing canonical record
  explicitly registers it.

Neither gap is resolved or promoted by this acceptance record.

## Acceptance result

**Phase 3 status: ACCEPTED**

**Next authorized implementation-program milestone: Phase 4 - Registry-Driven
Resolution Engine**

This authorization is bounded to the ZOOS Implementation Program. It does not, by
itself, authorize entry into ZOOS Canonical Development Stage 4 - Empirical
Validation and Calibration.

## Governance conditions

Future Phase 4 work must:

- consume the registered resolution policy rather than embed new policy in code;
- preserve the accepted parser boundary;
- retain field-level traceability and determinism;
- keep the temporary adapter visible until its retirement conditions are met;
- preserve all deferred-gap status unless separately governed;
- pass repository regression validation before acceptance.