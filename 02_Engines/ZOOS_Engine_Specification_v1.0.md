---
title: "ZOOS Engine Specification"
system: "ZOOS"
version: "1.0"
status: "Canonical"
authority: "ZOOS Canonical Execution Specification"
supersedes: "none"
depends_on:
  - "01_Execution/ZOOS_Canonical_Execution_Specification_v1.0.md"
  - "04_Evidence/ZOOS_Evidence_and_Validation_Specification_v1.0.md"
owners:
  - "ZOOS Canonical Architecture"
last_ratified: "2026-07-23"
ratified_by:
  - "Simba Kanjanda"
effective_date: "2026-07-23"
change_policy: "Versioned amendment and explicit ratification required"
---

# ZOOS Engine Specification v1.0

## Purpose and scope

Defines permitted engines and their formal contract, not their runtime implementation.

## Authority

Authoritative for engine boundaries and decision authority.

## Governing question

What engines may ZOOS invoke, and what formal contract governs each engine?

## Definitions

Advisory engines produce analysis; gate engines determine gate readiness; routing
engines recommend vehicles; final synthesis engines integrate results. Only the
Decision Engine issues the canonical run decision after required gates pass.

## Required rules

Every engine specification or invocation must instantiate:

```yaml
engine_id:
name:
purpose:
governing_question:
required_inputs:
optional_inputs:
dependencies:
process:
required_outputs:
evidence_rules:
failure_modes:
insufficient_evidence_behavior:
allowed_decisions:
forbidden_actions:
audit_requirements:
next_stage_rules:
knowledge_outputs:
```

Evidence rules reference Evidence & Validation rather than duplicating it.

| # | Engine | Class | Purpose / required output |
|---:|---|---|---|
| 1 | Manifest Validation | gate | Validated manifest and unresolved fields |
| 2 | Observation | advisory | Source-linked observations |
| 3 | Environmental Scan | advisory | Relevant environment and limitations |
| 4 | Signal Detection | advisory | Candidate signals |
| 5 | Pattern Recognition | advisory | Supported patterns and alternatives |
| 6 | Opportunity Discovery | advisory | Opportunity hypotheses |
| 7 | Capability Gap | advisory | Required-versus-available gaps |
| 8 | Indigenous Opportunity | advisory | Locally grounded knowledge when applicable |
| 9 | Cross-Sector Synthesis | advisory | Transferable relationships |
| 10 | Evidence Classification | gate | Tiered, verified evidence records |
| 11 | Evidence Balance | gate | Support, contradiction, unknowns |
| 12 | Negation | gate | Contradictions and competing explanations |
| 13 | Falsification | gate | Measurable falsification design |
| 14 | Founder Fit | advisory | Founder/operator constraints and fit |
| 15 | Capability Mapping | advisory | Capability-to-action mapping |
| 16 | Ecosystem Routing | routing | Existing vehicle/partner routes |
| 17 | Dynamic Council Orchestrator | advisory | Council record and dissent |
| 18 | COSMOS Validation Interface | gate | Measurable state-transition design |
| 19 | Risk Analysis | advisory | Risks, severity basis, mitigations |
| 20 | Scoring | advisory | Explainable ordinal/qualitative comparison |
| 21 | Governance Review | gate | Vetoes, constraints, authorization boundary |
| 22 | Decision | final synthesis | Canonical run decision and rationale |
| 23 | Autonomous Discovery | advisory | Bounded loop records |
| 24 | Calibration | gate | Prediction/calibration record |
| 25 | Knowledge Update | gate | Knowledge update contract |
| 26 | Supervisor / Run Integrity | gate | Stage, dependency, omission, and audit integrity |

Each engine reports `INSUFFICIENT EVIDENCE` when required inputs are absent, records
failure modes and trace, and follows next-stage rules. Advisory engines recommend;
they do not authorize.

## Prohibited behavior

Duplicate evidence doctrine, silent failure, unsupported scoring thresholds, final
decisions outside the Decision Engine, canon mutation, or external execution.

## Interfaces with other specifications

Execution selects and schedules engines. Council, Evidence, Knowledge, and Output
specifications govern their respective contracts.

## Validation requirements

Engine conformance tests must check every contract field, dependency, evidence
reference, insufficient-evidence behavior, authority boundary, audit trace, and
knowledge output.

## Change-control requirements

New engines require a distinct governing decision and a ratified amendment.

## Open questions

- **PROVISIONAL:** Per-engine runtime implementations and adapters remain future work.

## Ratification status

Ratified by Simba Kanjanda on 2026-07-23; effective 2026-07-23.
