---
title: "ZOOS Knowledge and State Specification"
system: "ZOOS"
version: "1.0"
status: "Canonical"
authority: "ZOOS Constitution and Canonical Execution Specification"
supersedes: "Operational-state portions of 00_Canonical/Definitions_and_Ontology.md"
depends_on:
  - "00_Constitution/ZOOS_Constitution_v1.0.md"
  - "04_Evidence/ZOOS_Evidence_and_Validation_Specification_v1.0.md"
owners:
  - "ZOOS Canonical Architecture"
last_ratified: "2026-07-23"
ratified_by:
  - "Simba Kanjanda"
effective_date: "2026-07-23"
change_policy: "Versioned amendment and explicit ratification required"
---

# ZOOS Knowledge & State Specification v1.0

## Purpose and scope

Defines persistent opportunity state, history, knowledge domains, relationships,
duplicate handling, and run updates without prescribing a database.

## Authority

Authoritative for cross-run persistence and state transitions.

## Governing question

How does ZOOS preserve opportunity state, evidence, decisions, outcomes, and learning
across runs?

## Definitions

- **State:** The current auditable lifecycle position of an opportunity.
- **Transition:** An append-only event changing current state.
- **Supersession:** Replacement without deletion of prior history.
- **Knowledge update:** Structured additions or revisions produced by a run.

## Required rules

Canonical states:

```text
OBSERVED
SIGNAL_IDENTIFIED
HYPOTHESIZED
EVIDENCE_GATHERING
NEGATION_IN_PROGRESS
FALSIFICATION_DEFINED
COUNCIL_REVIEW
EVIDENCE_BALANCED
DECISION_PENDING
REJECTED
ROUTED
TEST_AUTHORIZED
TESTING
MONITORED
VALIDATED
BUILD_CANDIDATE
BUILD_AUTHORIZED
SCALING
PARTNERED
ARCHIVED
SUPERSEDED
```

An opportunity need not visit every state. Analysis states may advance, return to
evidence gathering, or proceed to decision pending when required gates pass.
Decision transitions are:

- `REJECT` → `REJECTED`
- `ROUTE` → `ROUTED`
- `TEST` → `TEST_AUTHORIZED`, then `TESTING`
- `MONITOR` → `MONITORED`
- `BUILD` → `BUILD_CANDIDATE`; only human authorization → `BUILD_AUTHORIZED`
- `SCALE` → `SCALING` only from validated evidence and human authorization
- `PARTNER` → `PARTNERED` only after authorization
- `ARCHIVE` → `ARCHIVED`

`ROUTE` may coexist with `TEST`, represented as linked transition events. Reopening
`REJECTED`, `ARCHIVED`, or `SUPERSEDED` requires a new evidence event and explicit
superseding decision. Direct transitions to `VALIDATED`, `BUILD_AUTHORIZED`, or
`SCALING` without their evidence/governance gates are prohibited.

Decisions are append-only. Later decisions may supersede, reverse, refine, escalate,
or downgrade, but never overwrite prior history.

Knowledge domains include opportunities, signals, evidence, claims, patterns, risks,
constraints, capabilities, vehicles, Council records, decisions, tests, outcomes,
failures, predictions, calibration, regional and sector intelligence, indigenous
knowledge, and ecosystem lessons.

Core knowledge-graph nodes are Opportunity, Signal, Claim, Evidence, Region, Sector,
Beneficiary, PainPoint, Capability, Vehicle, Risk, Constraint, Council, Decision,
ValidationRun, Metric, Outcome, FailureCause, Regulation, Partner, Prediction, and
CalibrationRecord. Relationships must be typed, source-linked, directional where
material, and timestamped; examples include `SUPPORTS`, `CONTRADICTS`, `DERIVED_FROM`,
`ROUTED_TO`, `TESTED_BY`, `RESULTED_IN`, `SUPERSEDES`, and `CALIBRATES`.

Duplicate classification is exact duplicate, semantic duplicate, regional variant,
sector variant, superseding opportunity, related opportunity, or bundled opportunity.
Update or link an existing record when it represents the same opportunity.

Each run emits:

```yaml
new_records:
updated_records:
superseded_records:
new_evidence:
new_unknowns:
new_patterns:
new_predictions:
calibration_updates:
decision_updates:
follow_up_events:
```

## Prohibited behavior

History overwrite, unsupported state jumps, duplicate records instead of links,
operational learning presented as canon, or semantic similarity treated as proof.

## Interfaces with other specifications

Execution triggers capture; Evidence governs evidence and claims; Council records
retain dissent; Decision and Output contracts emit transition inputs; calibration
records remain in the existing `03_Calibration` layer.

## Validation requirements

Validate identifiers, transition provenance, gate prerequisites, append-only history,
duplicate classification, evidence links, and complete update contracts.

## Change-control requirements

Operational memory may update automatically and audibly. State semantics require a
versioned, evidence-gated, explicitly ratified amendment.

## Open questions

- **PROVISIONAL:** Storage technology and physical graph schema remain runtime choices.

## Ratification status

Ratified by Simba Kanjanda on 2026-07-23; effective 2026-07-23.
