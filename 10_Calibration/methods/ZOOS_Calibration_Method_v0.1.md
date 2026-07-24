# ZOOS Calibration Method v0.1

Status: Provisional operational method; not canon.

Each measurable forward claim receives an append-only prediction record linked to a
run. Evidence quality is assessed separately. Outcomes record the resolution event,
measurement quality, timing, and canonical failure class. Falsification results are
preserved even when ambiguous.

Use relevant base rates when available and source them. Back-testing may reveal
process errors but must not rewrite the evidence available at decision time. Small
samples do not support universal percentages or a claim of statistical calibration.

Stages:

```text
UNCALIBRATED
EARLY_EVIDENCE
TEST_READY
OUTCOME_OBSERVED
CALIBRATION_ELIGIBLE
CALIBRATED
```

Stages have no universal percentage mapping. `CALIBRATED` requires a declared
method-version-specific minimum, linked resolved predictions, evidence-quality
records, and reviewed probability, decision, ranking, and process calibration.
Thresholds are `TBD` until separately validated.
