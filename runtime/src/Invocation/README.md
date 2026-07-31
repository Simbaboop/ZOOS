# Invocation Parsing Runtime

Phase 3 implements the bounded `RawInvocation -> ParsedInvocation` boundary.
`New-ZOOSRawInvocation` preserves received content and intake metadata without
semantic interpretation. `Parse-ZOOSInvocation` extracts explicit declarations,
literal candidate signals, unknown fields, duplicate declarations, unresolved
tokens, source locations, and structured diagnostics. Candidate signals are always
marked `accepted: false`.

The parser may normalize request whitespace for comparison metadata. It does not
apply canonical defaults, accept inference, choose execution levels, applications,
routes, council behavior, output contracts, engines, or precedence winners. It
does not build a manifest, authorize work, or execute anything. Candidate
normalization, registry-driven resolution, `NormalizedManifest`,
`ResolutionTrace`, authorization, and the execution gate remain deferred.

`Invoke-ZOOS.ps1` remains the public runtime entry point. It now constructs and
validates a `RawInvocation`, parses and validates a canonical
`ParsedInvocation`, and then derives the historical internal view through
`ConvertTo-ZOOSLegacyInvocationView`. That boundary adapter preserves existing
runtime behavior while keeping legacy policy out of the canonical parser. The
legacy parameter shape of `Parse-ZOOSInvocation` remains callable as an input
adapter, but its output is now the canonical `ParsedInvocation` contract rather
than the former policy-bearing object.

`ConvertTo-ZOOSDeterministicContractView` removes only generated invocation
identifiers, timestamps, and the identifier-derived raw reference. All
consequential values, declaration order, candidate signals, unresolved tokens,
and diagnostics remain. Hashtable keys in extension values are sorted.

`ParsedInvocation` 1.2.0 attaches a non-empty `source_location` directly to
every explicit declaration beside its value and `source_order`. That
declaration-level location is authoritative provenance. The top-level
`source_locations` collection remains only as a backward-compatible projection;
downstream code must not join it to declarations by position, lexical order,
field name alone, diagnostics, or inference. Versions 1.0.0 and 1.1.0 remain
accepted where previously valid, without silent relabeling.

Stable parser diagnostic codes are:

- `ZOOS_PARSE_INVALID_INPUT`
- `ZOOS_PARSE_UNKNOWN_FIELD`
- `ZOOS_PARSE_DUPLICATE_DECLARATION`
- `ZOOS_PARSE_INVALID_EXPLICIT_VALUE`
- `ZOOS_PARSE_UNRESOLVED_TOKEN`
- `ZOOS_PARSE_CONTRADICTORY_EXPLICIT_INPUT`
- `ZOOS_PARSE_CONTRACT_INVALID` (reserved for contract emission failure)

Every emitted diagnostic records an ID, severity, code, message, and blocking
status. Source location, affected field, and structured basis are included when
available. `ParsedInvocation` 1.2.0 is an additive minor extension. Existing
1.0.0 and 1.1.0 objects remain accepted; 1.2.0 declarations require their own
source location. Parser version 1.1.0 records the consequential additive output
shape change.

`ZOOS-GAP-002` remains deferred and is not touched by parsing.
`ZOOS-GAP-P3-001` is a proposed bounded compatibility gap: direct callers that
consumed the old policy-bearing parser output must migrate to the canonical
contract or explicitly use the legacy boundary adapter. This proposed identifier
is documentation only and is not a canonical gap registration.
