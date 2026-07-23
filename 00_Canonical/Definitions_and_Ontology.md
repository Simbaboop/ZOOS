# Definitions and Ontology

> **Legacy canonical notice:** Preserved for history. Decision vocabulary and
> opportunity-state semantics are superseded by
> `../06_Output/ZOOS_Output_Contracts_v1.0.md` and
> `../07_Knowledge/ZOOS_Knowledge_and_State_Specification_v1.0.md`.

## Opportunity

A potentially actionable configuration of actor, unmet need, evidence, timing, capability, and expected consequence that may justify attention, routing, testing, or rejection.

## Evidence classes

### Confirmed
Directly observed, reliably documented, or independently verified.

### Inferred
Reasonably deduced from available evidence but not directly established.

### Unknown
Material information required for confidence or action that has not yet been obtained.

## Decision states

### REJECT
The opportunity should not consume further active resources under current conditions.

### ROUTE
The opportunity is potentially material but belongs to another vehicle, owner, engine, time horizon, or validation process.

### TEST
The opportunity merits a bounded, falsifiable experiment.

## Calibration outcomes

### CALIBRATED
The original judgment and confidence were sufficiently aligned with observed reality.

### OPERATIONAL UPDATE
The case produced reusable knowledge but does not justify changing canonical rules.

### CANONICAL CHANGE PROPOSAL
Evidence suggests a formal rule, definition, threshold, or protocol may require amendment.

## Memory classes

### Canonical memory
Protected definitions, laws, protocols, routing rules, validation rules, and decision semantics.

### Operational memory
Cases, patterns, outcomes, observations, domain knowledge, and calibration findings.

### Working memory
Temporary context used during a specific run.

## Opportunity status lifecycle

- observed
- qualified
- routed
- rejected
- test_planned
- testing
- validated
- invalidated
- scaled
- dormant
- superseded
- archived
