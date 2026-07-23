---
title: "ZOOS Canonical Execution Specification"
system: "ZOOS"
version: "1.0"
status: "Canonical"
authority: "ZOOS Constitution v1.0"
supersedes: "Execution portions of 00_Canonical/ZOOS_Canonical_Specification.md"
depends_on:
  - "00_Constitution/ZOOS_Constitution_v1.0.md"
owners:
  - "ZOOS Canonical Architecture"
last_ratified: "2026-07-23"
ratified_by:
  - "Simba Kanjanda"
effective_date: "2026-07-23"
change_policy: "Versioned amendment and explicit ratification required"
---

# ZOOS Canonical Execution Specification v1.0

## Purpose and scope

Defines deterministic execution for every ZOOS run. It does not redefine evidence,
engine, Council, state, invocation, or output contracts.

## Authority

Subordinate to the Constitution; authoritative for run orchestration.

## Governing question

How must every ZOOS run execute?

## Definitions

- **Execution Level:** Required analytical depth, L1 through L5.
- **Execution Profile:** Orchestration strategy.
- **Reasoning depth:** Analysis intensity within the selected level and profile.
- **Run Controller:** Supervisor enforcing the manifest, stages, gates, and trace.

## Required rules

### Run Manifest

```yaml
run_id:
requested_at:
zoos_version:
execution_level:
execution_profile:
reasoning_depth:
geography:
sector:
focus:
objective:
decision_requested:
constraints:
assumptions:
evidence_target:
council_policy:
autonomy_policy:
output_contract:
stop_conditions:
knowledge_capture_required:
field_resolution:
  user_supplied: []
  inferred: []
  defaulted: []
  unresolved: []
  overridden: []
```

Every user-supplied, inferred, defaulted, unresolved, or overridden value must be
labeled and auditable. Every inference or default must include its basis. Unresolved
required fields must be reported, never hidden.

### Execution levels

- **L1 — Triage:** Manifest, observation, evidence label, basic negation, and
  preliminary decision.
- **L2 — Focused Screen:** L1 plus founder/operator and capability fit, routing,
  risks, and falsification criteria for one defined hypothesis.
- **L3 — Standard Run:** L2 plus environmental scan, signal detection, evidence
  verification, pattern recognition, capability gap, scoring, evidence balance,
  and execution recommendation.
- **L4 — Deep Run:** L3 plus expanded evidence search, competing explanations,
  scenarios, Dynamic Council unless waived with recorded justification, COSMOS
  validation design, governance review, and calibration record.
- **L5 — Full Autonomous Cycle:** The complete cycle below.

L5 stages:

```text
00 Run Manifest
01 Execution Profile
02 Observation
03 Environmental Scan
04 Evidence Classification
05 Signal Detection
06 Pattern Recognition
07 Capability Gap Analysis
08 Opportunity Discovery
09 Indigenous Opportunity Analysis when applicable
10 Cross-Sector Synthesis when applicable
11 Dynamic Council when triggered or required
12 Negation
13 Falsification
14 Evidence Balance
15 Risk Analysis
16 Scoring
17 Governance Review
18 Decision Protocol
19 Autonomous Discovery Loop
20 Calibration Record
21 Execution Plan
22 Knowledge Update
23 Canonical Run Summary
```

Each stage must return a result, `NOT APPLICABLE — [reason]`, or `INSUFFICIENT
EVIDENCE — [what is missing]`.

### Execution profiles

Rapid, Standard, Council, Autonomous, Research, Validation, Comparative, and Custom
remain internal orchestration mechanisms. Level controls depth; profile controls
orchestration; reasoning depth controls analysis intensity; output contract controls
delivery format. The Invocation Standard makes Level the only standard visible
control; explicit profile values are optional expert overrides.

### Run Controller

The controller validates and resolves the manifest; selects engines; schedules
stages; enforces dependencies, evidence gates, and stop conditions; invokes Council;
records omissions; persists the audit trace; generates output; and triggers
knowledge capture.

### Decision gates

| Gate | Purpose and inputs | Pass criterion | Fail/escalation and audit |
|---|---|---|---|
| Scope | Bound objective and constraints | Actionable scope | Clarify or stop; record unresolved fields |
| Observation | Establish source observation | Traceable observation | Insufficient evidence; record provenance gap |
| Evidence Sufficiency | Test decision support | Required evidence present | Search, downgrade, route, or stop |
| Negation | Seek contradiction | Material objections addressed | Refine, reject, or escalate |
| Falsification | Define defeater | Measurable falsifier exists | No validation claim |
| Capability | Test execution fit | Capable owner or vehicle | Route or reject |
| Council | Govern triggered complexity | Council completed or waiver justified | Escalate or stop |
| COSMOS Validation | Design measurable TEST/BUILD/SCALE | State transition and metrics defined | Decision incomplete |
| Governance | Apply HCOD/HCIS/human controls | No veto; authorization boundary clear | Route, veto, or stop |
| Decision | Synthesize passed gates | Auditable decision and reason | `INSUFFICIENT EVIDENCE` |
| Calibration | Preserve prediction inputs | Calibration record complete | Mark unresolved |
| Knowledge Capture | Persist learning | Update contract emitted | Run incomplete |

Each gate records inputs, result, evidence, actor, timestamp, and escalation.

### Stop conditions

Objective satisfied; opportunity rejected; evidence ceiling reached; further search
unjustified; user, time, or scope boundary reached; duplicate detected; route
identified; falsification threshold met; governance veto; marginal information value
below a supported threshold; or recursion limit reached. Unsupported numeric values
remain `TBD`.

### Autonomous Discovery Loop

Observe → Deduce → Hypothesize → Search → Classify evidence → Negate → Falsify →
Re-score → Decide whether another loop is justified.

Every loop states the new question, justification, expected evidence, stop condition,
and knowledge gained.

## Prohibited behavior

Silent stage omission, unrecorded inference, treating profile as level, bypassing a
gate, recursive search without a stop condition, and automated external authorization.

## Interfaces with other specifications

Engine scheduling follows the Engine Specification; Council triggers follow the
Council Specification; evidence gates follow Evidence & Validation; persistence
follows Knowledge & State; the Invocation Standard normalizes user intent into this
manifest; outputs follow the selected Output Contract.

## Validation requirements

Tests must verify manifest completeness, L1–L5 stage inclusion, gate traces, explicit
non-applicability, stop enforcement, and knowledge capture.

## Change-control requirements

Versioned, evidence-gated, regression-tested, explicitly ratified amendment.

## Open questions

- **OPEN QUESTION:** Default recursion and information-value thresholds remain `TBD`.

## Ratification status

Ratified by Simba Kanjanda on 2026-07-23; effective 2026-07-23.
