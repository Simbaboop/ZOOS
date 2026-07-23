# Decision: Adopt Modular ZOOS Canonical Specification Family

## Status

Accepted and ratified.

- Authorized Ratifier: Simba Kanjanda
- Ratification Date: 2026-07-23
- Effective Date: 2026-07-23

## Context

The repository previously held a small canonical file set in `00_Canonical`.
The supplied implementation directive identifies the next milestones as ratified
and requires a modular, versioned family. No `DECISIONS.md`, ADR sequence, decisions
directory, or ZOOS v3 specification exists in the repository, so no ADR number is
invented.

## Problem

The prior compact specification distributes useful doctrine across files but does
not define deterministic L1–L5 execution, Dynamic Council, formal engine contracts,
evidence tiers, the expanded opportunity state model, normalized calls, or
level-specific output contracts.

## Decision

Adopt eight authoritative specifications: Constitution, Execution, Dynamic Council,
Engines, Evidence & Validation, Knowledge & State, Invocation Standard, and Output
Contracts. Dynamic Council is a first-class subsystem. Constitutional, execution,
evidence, knowledge, invocation, output, and future runtime concerns remain separate.

## Consequences

Future runtime work has explicit contracts. Existing canonical files remain
preserved as legacy source material. Cross-document consistency and regression tests
become mandatory. More documentation must be versioned together when shared
terminology changes.

## Migration implications

Consumers should use the new versioned specifications as the authoritative family
and consult `MIGRATION_FROM_LEGACY_CANON.md`. Existing applications, evidence,
calibration, knowledge, evolution, prompts, and evaluations retain their operational
locations.

## Superseded documents

No ZOOS v3 document was found. The new documents supersede only the concerns
explicitly named in each metadata block; legacy files are preserved for history and
unmigrated details.

## Ratification

Authorized by Simba Kanjanda on 2026-07-23 and effective 2026-07-23.
