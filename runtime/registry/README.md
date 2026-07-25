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
