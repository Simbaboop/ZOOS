---
title: "ZOOS Output Contracts"
system: "ZOOS"
version: "1.0"
status: "Canonical"
authority: "ZOOS Canonical Execution Specification"
supersedes: "Output portions of 00_Canonical/Decision_Protocol.md"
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

# ZOOS Output Contracts v1.0

## Purpose and scope

Defines mandatory human- and machine-readable run deliverables.

## Authority

Authoritative for what every ZOOS run returns.

## Governing question

What must every ZOOS run return?

## Definitions

- **Output Contract:** Required result structure selected in the manifest.
- **Decision:** `REJECT`, `ROUTE`, `TEST`, `MONITOR`, `SCALE`, `PARTNER`, `BUILD`,
  or `ARCHIVE`.
- **Explicit omission:** `NOT APPLICABLE — [reason]` or `INSUFFICIENT EVIDENCE —
  [what is missing]`.

## Required rules

Every run returns run metadata, declared level and profile, assumptions, constraints,
evidence status, key observations, decision, reason, next action, unknowns, and
knowledge-update status.

- **L1:** Run Metadata; Observation; Evidence Status; Basic Negation; Preliminary
  Decision; Next Action.
- **L2:** L1 plus Founder/Operator Fit; Capability Fit; Risks; Falsification
  Criteria; Routing.
- **L3:** L2 plus Environmental Scan; Signals; Patterns; Opportunity Hypotheses;
  Evidence Verification; Negation; Evidence Balance; Scoring; Routing; Execution
  Recommendation.
- **L4:** L3 plus Competing Explanations; Council Deliberation; Dissent; Scenario
  Analysis; COSMOS Validation; Calibration Record; Governance Review.
- **L5:** Run Manifest; Execution Profile; Observation; Environmental Scan; Evidence
  Classification; Signals; Patterns; Capability Gaps; Opportunity Discovery;
  Indigenous Opportunity Analysis when applicable; Cross-Sector Synthesis when
  applicable; Council Deliberation when triggered or required; Negation;
  Falsification; Evidence Balance; Risk Analysis; Scoring; Governance; Decision;
  Autonomous Discovery Loop Record; Calibration; Execution Plan; Stop Conditions;
  Knowledge Update; Canonical Summary.

No required section is silently omitted. A non-applicable section reports `NOT
APPLICABLE — [reason]`; missing evidence reports `INSUFFICIENT EVIDENCE — [what is
missing]`.

Decision rules: BUILD remains a candidate recommendation until human authorization;
SCALE requires validated evidence and human authorization; ROUTE may coexist with
TEST; MONITOR requires a trigger or review condition; ARCHIVE preserves reasoning.

Reference machine-readable contract:

```yaml
run:
  run_id:
  zoos_version:
  execution_level:
  execution_profile:
  output_contract:
resolution:
  assumptions: []
  constraints: []
  unresolved_fields: []
analysis:
  stages:
    - stage_id:
      status: COMPLETE | NOT_APPLICABLE | INSUFFICIENT_EVIDENCE
      reason:
      evidence_ids: []
evidence:
  status:
  supporting: []
  contradictory: []
  unknowns: []
  confidence_status: uncalibrated
decision:
  primary:
  concurrent: []
  reason:
  authorization_status:
  next_action:
  owner:
  review_trigger:
validation:
  cosmos_design:
calibration:
  prediction_id:
knowledge_update:
  status:
  contract:
audit:
  gate_results: []
  omissions: []
```

## Prohibited behavior

Silent omissions, invented percentages, decisions outside the vocabulary, BUILD or
SCALE represented as autonomous authorization, missing evidence balance, or lost
archive reasoning.

## Interfaces with other specifications

Execution determines required sections; Evidence governs evidence and confidence;
Council supplies deliberation/dissent; Knowledge consumes update contracts; the
Invocation Standard may accept an explicit expert output override, while the Run
Controller normally selects the contract.

## Validation requirements

Validate universal fields, level-specific sections, explicit omission status, exact
decision vocabulary, authorization status, COSMOS design for TEST/BUILD/SCALE, and
knowledge update.

## Change-control requirements

Versioned evidence-gated amendment and explicit ratification.

## Open questions

- **PROVISIONAL:** Serialization format may be YAML or equivalent JSON.

## Ratification status

Ratified by Simba Kanjanda on 2026-07-23; effective 2026-07-23.
