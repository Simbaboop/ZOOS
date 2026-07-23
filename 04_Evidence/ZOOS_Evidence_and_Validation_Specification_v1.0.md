---
title: "ZOOS Evidence and Validation Specification"
system: "ZOOS"
version: "1.0"
status: "Canonical"
authority: "ZOOS Constitution v1.0"
supersedes: "00_Canonical/Validation_Rules.md where this specification is more specific"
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

# ZOOS Evidence & Validation Specification v1.0

## Purpose and scope

Governs evidence, claims, negation, falsification, confidence, validation, and
calibration. It does not define engine orchestration.

## Authority

Authoritative for what may change a belief, decision, or opportunity state.

## Governing question

What evidence justifies changing a ZOOS belief, decision, or opportunity state?

## Definitions

Evidence tiers: **A Primary Authority**, **B Empirical Evidence**, **C Industry
Evidence**, **D Operational Evidence**, and **E Exploratory Signals**. Tier alone
does not determine truth. Assess provenance, freshness, independence, directness,
methodological quality, conflict of interest, applicability, and reproducibility.

## Required rules

Evidence record:

```yaml
evidence_id:
claim_id:
source:
source_type:
evidence_tier:
date_published:
date_observed:
geography:
sector:
direct_or_indirect:
supporting_or_contradictory:
summary:
limitations:
freshness_status:
independence_status:
verification_status:
confidence_status:
```

Every material claim has a claim ID, supporting and contradictory evidence,
unknowns, status, and decision relevance.

Negation is evidence-led contradiction search. Ask what contradicts the hypothesis,
what alternative explains observations, what historical cases failed, what
incumbent/stakeholder pressure or regulation opposes it, what buyer behavior defeats
urgency, what capability limitation prevents execution, and what simpler
alternative already solves the problem.

Every opportunity hypothesis defines:

```yaml
hypothesis:
observable_prediction:
falsifying_observation:
measurement_method:
minimum_test:
test_window:
data_required:
success_threshold: TBD
failure_threshold: TBD
ambiguous_result_handling:
```

Every decision reports supporting and contradictory evidence, relative strength,
unresolved unknowns, limitations, and decision rationale.

Until statistically calibrated, confidence is qualitative or stage-based and marked
uncalibrated. Permitted labels are low, moderate, high, verified, stage-based, and
uncalibrated. Store calibration inputs; never invent percentages.

Minimum calibration record:

```yaml
prediction_id:
run_id:
claim:
prediction:
prediction_date:
resolution_date:
resolution_event:
initial_confidence_status:
evidence_quality:
base_rate_available:
negation_result:
falsification_test:
outcome:
resolved_status:
calibration_error:
lessons:
```

Calibration distinguishes probability, decision, ranking, and process calibration,
and preserves the five canonical failure classes.

For TEST, BUILD, or SCALE, send COSMOS the initial state, desired state, state
transition, metrics, leading and lagging indicators, minimum test, falsification
criteria, and evidence-capture plan. Without this design, the decision is incomplete.

## Prohibited behavior

Model agreement as evidence, guessed percentages, hidden contradictory evidence,
post-hoc thresholds, validation from an unexecuted test, or learning opportunity
failure from execution, measurement, or timing failure.

## Interfaces with other specifications

The Constitution supplies Evidence Supremacy. Engines apply this contract. Execution
enforces gates. Knowledge persists records. Outputs expose evidence balance and
confidence status. COSMOS receives validation designs but retains its own authority.

## Validation requirements

Check provenance, claim linkage, contradiction search, falsifier measurability,
threshold support, confidence labeling, failure classification, and COSMOS fields.

## Change-control requirements

Evidence may update operational memory automatically; only an evidence-gated,
explicitly ratified amendment may change canon.

## Open questions

- **OPEN QUESTION:** Quantitative tier weights and calibration bands remain `TBD`.

## Ratification status

Ratified by Simba Kanjanda on 2026-07-23; effective 2026-07-23.
