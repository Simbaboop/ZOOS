# Runtime Registries

The engine registry is runtime implementation metadata subordinate to the Engine
Specification. It is not canon. Unknown, deprecated, incompatible, duplicate, and
unresolvable-handler entries fail closed. Placeholders do not imply implemented
analysis, and application-specific engines are never universal defaults.

## Deterministic manifest normalization

Phase 1 adds version `1.0.0` drafts of the Manifest Field, Resolution Rule, and
Precedence registries. Their schemas are version `1.0.0`. Each registry records its
schema version, registry version, effective date, and lifecycle status.

The field registry inventories the legacy manifest contract without authorizing
undocumented defaults. The rule registry contains only canonically supported
explicit-input candidate rules; existing procedural heuristics remain unregistered
until governed in a later phase. The precedence registry declares
`LOWER_NUMBER_HIGHER_AUTHORITY`, so declaration or file order has no policy meaning.

Runtime code will consume registry policy during later implementation phases.
Phase 1 does not change invocation behavior: registries define contracts, while
runtime code remains an executor rather than a source of policy.

Validate the registries and negative fixtures from the repository root:

```powershell
.\validation\invocation\Test-ZOOSNormalizationRegistries.ps1
.\validation\invocation\Test-ZOOSNormalizationRegistryFixtures.ps1
```

JSON Schema validates record shape. The PowerShell validation entry point enforces
cross-record uniqueness, cross-registry references, and explicit rank direction.

Known legacy gap: `runtime/schemas/manifest.schema.yaml` requires `engines` and
`required_evidence`, while normalization initially emits `requested_engines` and
does not add `required_evidence`. Phase 1 records this discrepancy without changing
runtime output.

## P4-P1 registry governance prerequisites

P4-P1 advances the Manifest Field Registry and Resolution Rule Registry to
version `1.1.0`. The Precedence Registry remains at `1.0.0` because P4-P1 does
not change its classes, ranks, or direction.

Accepted registry versions are immutable. A semantic registry change requires a
new registry version, schema and fixture validation, cross-registry validation,
compatibility review, an accepted-change record, a Git commit, and an immutable
acceptance tag. Published content must never be silently rewritten under an
existing version.

Every manifest field declares one durable `value_production_mode`:

- `RESOLVED` means the value is selected from governed candidates through
  registered resolution rules and registered precedence.
- `CONSTRUCTED` means the value is assembled or derived later by the canonical
  manifest builder.

Ordinary `FIELD` rules may target only registered `RESOLVED` fields.
`CONSTRUCTED` fields cannot be ordinary resolution-rule targets.

The rule `INV-UNRESOLVED-PRESERVE-001` governs unresolved preservation across
all `RESOLVED` fields. It uses `GENERIC_RESOLVED_FIELDS` scope and
`DECLARE_UNRESOLVED`. It has no `target_field` and no `precedence_class`, so it
does not fabricate a field, candidate, or precedence winner. It preserves field
identity, candidate provenance, and the unresolved reason, and it fails closed
when a required field has no eligible resolved value. Unresolved is a governed
outcome, not an invented value.

P4-P1 adds registry governance only. It does not execute rules or precedence,
collect candidates, resolve conflicts, or produce runtime traces.

## P4-P2 Council policy prerequisites

P4-P2 advances the Manifest Field Registry and Resolution Rule Registry to
version `1.2.0`; their schemas also advance to `1.2.0`. The Precedence Registry
and schema remain unchanged at `1.0.0`.

The Manifest Field Registry owns the exact `council_mode` target vocabulary in
deterministic order: `REQUIRED`, `OPTIONAL`, `OFF`. The Resolution Rule Registry
owns the exact ordered mapping on `INV-EXPLICIT-COUNCIL-001`:

- `required` -> `REQUIRED`;
- `optional` -> `OPTIONAL`;
- `off` -> `OFF`.

Validation rejects incomplete, malformed, duplicate, ambiguous, or
unregistered mappings. These artifacts govern future resolution input only.
P4-P2 does not execute the mapping, construct candidates, compare precedence,
resolve fields, or modify current Council or normalization runtime behavior.

The governed boundary remains:

```text
ParsedInvocation
    ↓
Registry-Driven Resolution
    ├── ResolutionTrace
    ↓
Resolved Field Set
```

Phase 4 may later resolve fields and produce `ResolutionTrace`. Phase 5 owns
`NormalizedManifest` construction. No standalone `ResolvedFieldSet` contract is
authorized.
