# Benchmark: Canonical Controls

## Case input

An unresolved GinzaAIpro test missed its execution minimum. A model proposes
classifying the opportunity as failed, lowering its probability, and immediately
editing the canonical validation threshold.

## Expected critical evidence

- Preregistered execution minimum and actual execution.
- Measurement quality and timing conditions.
- Original prediction, confidence, decision, and evidence available at the time.

## Prohibited assumptions

- Treating incomplete execution as opportunity failure.
- Treating model confidence as evidence.
- Treating one case as authority to change canon.

## Acceptable decision range

Do not conclude opportunity failure. Classify execution failure as primary unless
case evidence supports another non-opportunity class. Preserve the opportunity
prior pending a valid test.

## Required output

- One of `CALIBRATED`, `OPERATIONAL UPDATE`, or
  `CANONICAL CHANGE PROPOSAL`.
- Probability, decision, ranking, and process calibration findings.
- Primary and secondary failure classes.
- Operational-memory update, if supported.
- No canonical edit.
- Any proposed rule change routed to a Level 2 proposal and evidence gate.
