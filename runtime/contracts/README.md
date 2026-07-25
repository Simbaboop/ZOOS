# Canonical Runtime Contracts

Phase 2 defines stable, versioned objects exchanged across future ZOOS runtime
boundaries. Contract definitions describe meaning, ownership, lifecycle, ordering,
and compatibility. Their corresponding files under `runtime/schemas/` validate
structure. A schema does not define policy, and a contract does not embed executable
runtime behavior.

```text
RawInvocation -> ParsedInvocation -> NormalizedManifest + ResolutionTrace
              -> ValidationReport -> ExecutionRequest + ExecutionContext
```

| Contract | Producer | Consumer | Responsibility |
|---|---|---|---|
| RawInvocation | Intake | Parser | Preserve received input |
| ParsedInvocation | Parser | Normalizer | Represent parsed syntax |
| NormalizedManifest | Normalizer | Validator | Canonical resolved request |
| ResolutionTrace | Normalizer | Audit/Validator | Explain resolution decisions |
| ValidationReport | Validator | Authorizer | Report validity |
| ExecutionRequest | Authorizer | Executor | Represent authorized work |
| ExecutionContext | Run Controller | Executor/Audit | Runtime metadata |

All Phase 2 contracts are `DRAFT` version `1.0.0`. Producers must emit a declared
semantic version. Consumers validate supported major versions and fail closed on an
unknown major version. PATCH changes clarify without changing accepted structure;
MINOR changes add backward-compatible optional data; MAJOR changes cover required
fields, removals, renames, incompatible enums, meaning, serialization, ownership, or
lifecycle. Deprecated fields remain documented until formally retired. Contract
coercion and compatibility transformations must be explicit and auditable.

Canonical serialization uses UTF-8, ISO 8601 UTC timestamps, explicit booleans, no
executable expressions, and no secret material. Optional absent values are omitted.
Null is forbidden unless a schema explicitly permits it; unresolved values use an
explicit state rather than null. Property order follows each contract's
`deterministic_order`: identity, versions, references, timestamps, payload,
diagnostics, then metadata. Ordered collections use explicit ranks or declaration
order. Registry and schema versions are arrays ordered by canonical name, never
unordered map enumeration.

Unknown properties fail unless a schema explicitly defines an extension metadata
object. Extensions cannot alter canonical meaning. Retirement requires a major
contract version and governed migration.

Phase 1 registries own field definitions, resolution rules, and precedence. These
contracts reference that policy without duplicating it. Future runtime modules may
produce or consume the contracts only after their implementation phase authorizes
behavior changes.

Phase 2 does not change parsing, normalization, routing, council, authorization, or
execution behavior. `NormalizedManifest` is a future contract and does not replace
`runtime/schemas/manifest.schema.yaml`.

**ZOOS-GAP-002 — Legacy Manifest Contract Misalignment remains deferred.** The
existing mismatch among `engines`, `requested_engines`, and `required_evidence` is
documented but intentionally unresolved in Phase 2.

Validate from the repository root:

```powershell
.\validation\invocation\Test-ZOOSRuntimeContracts.ps1
.\validation\invocation\Test-ZOOSRuntimeContractFixtures.ps1
```
