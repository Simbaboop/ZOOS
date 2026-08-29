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

## EA-P0.1A Experimental CalibrationProbe

Status: Experimental empirical-accountability instrumentation; not canon.

For eligible forward claims, the decision-time prediction record may additionally
capture prospective probability elicitation and resolution controls before the
eventual outcome is observed.

The probe is optional. A prediction record with no probe observation remains valid,
and missing or null probe values must remain missing or null. The runtime must not
invent values to complete a probe. When a probe observation is captured, the complete
experimental field set is:

- resolution_criterion - the prospectively declared rule for resolving the prediction.
- resolution_due_at - the prospectively declared resolution deadline.
- elicited_probability_bucket - the private decision-time probability bucket.
- probability_visibility - fixed to PRIVATE_EXPERIMENTAL for this phase.
- evidence_snapshot_ref - reference to the evidence state frozen at decision time.
- followup_eligibility - whether later outcome follow-up is required, eligible,
  impractical, or not applicable.

Permitted probability buckets are:

- LT_10
- P10_35
- P35_65
- P65_90
- GT_90

These buckets are experimental elicitation observations only. They have no universal
numeric midpoint, must not be converted into calibrated confidence, and must not drive
ZOOS routing, ranking, Phase 4 resolution behavior, external reporting, or CTIS authority.

The probe captures only prospectively observable decision-time inputs and the minimum
governance metadata needed to interpret them. It contains no calibration formula,
confidence percentage, score, routing signal, inferred probability, or outcome state.

The probability bucket, resolution criterion, resolution deadline, and evidence
snapshot reference must be recorded prospectively. Later evidence or outcomes must not
rewrite the decision-time record.

Actual outcomes remain recorded through the existing outcome record and linkage
mechanism. This instrumentation therefore adds prospective accountability without
duplicating outcome state or altering the existing calibration-stage model.

Promotion of any CalibrationProbe field or rule into canon requires separate empirical
evidence, review, and explicit canonical approval.

## EA-P0.1C Prospective record lifecycle

A prediction record is an append-only statement of the information available when the
prediction is made. Its prediction text, evidence snapshot reference, and any observed
CalibrationProbe values are prediction-time facts. Outcome fields, later evidence,
adjudication results, falsification results, and calibration assessments are prohibited
from the prediction record and belong in their separately linked records.

Omitted and null probe fields persist as empty CSV cells, which mean unobserved. An
empty cell is not an observation, category, default, inference, or claim. Prediction
text, evidence-strength language, and confidence language must never populate it.

The append path rejects duplicate prediction identifiers rather than treating a later
row as a correction or replacement. Administrative corrections require a future,
explicitly audited mechanism; direct retrospective rewriting remains prohibited.

## EA-P0.1D Temporal evidence and outcome boundary

An outcome record distinguishes an underlying event time when known, observation time,
record/write time, the observation itself, and any later adjudication. An event may
predate its prediction when it was not observed until afterward; the observation may
not predate the parent prediction. Adjudication requires a supporting observation and
must occur no earlier than observation and no later than record/write time.

Contradictory observations append as new outcome records with unique identities. They
must not replace the prediction or earlier observations. Evidence identifiers used by
outcomes must already exist in the governed evidence-quality log, but that linkage does
not prove the evidence content existed at the claimed time or remained immutable.

Prediction evidence snapshot references remain reference strings. Their existence,
content identity, and immutability are not mechanically guaranteed in this checkpoint.
Likewise, no audited administrative-correction mechanism exists; correction-shaped
fields and duplicate identities remain rejected rather than silently rewriting history.

## EA-P0.1E Evidence identity and historical revision boundary

Evidence identity may optionally bind a source reference to a captured SHA-256 content
identity. This detects changed local contents when the governed validator can read the
source; it does not prove authenticity, existence at an earlier time, or immutability of
external sources. Evidence IDs remain unique and do not become truth claims.

Adjudications explicitly declare INDEPENDENT, SUPERSEDES, or WITHDRAWS. Supersession and
withdrawal require an existing related adjudication and a reason. Earlier rows remain
preserved. Conflicting independent adjudications remain legitimate historical plurality,
so current effective state may remain ambiguous rather than being inferred from recency.

Administrative corrections append a separate overlay record and never mutate the target.
Only narrowly allowed non-epistemic fields qualify. Identity, evidence reference,
prediction-time state, observation, outcome, adjudication, and chronology changes are
substantive revisions and cannot masquerade as clerical corrections.

## EA-P0.1F Read-time historical reconstruction boundary

A read-only reconstruction preserves original records, subsequent history, explicit
revision relationships, structural current state, ambiguity, and administrative overlays.
ACTIVE, SUPERSEDED, WITHDRAWN, and AMBIGUOUS are structural descriptions only; they do
not mean true, preferred, correct, higher quality, accepted, ranked, or actionable.

Reconstruction is ordered by governed identity, timestamp, and relationship fields—not
physical CSV row position. Duplicate identities, broken or cross-prediction predecessors,
invalid chronology, malformed evidence identity, invalid corrections, unknown links, and
unauthorized calibration claims produce an INVALID reconstruction. The reader does not
discard, repair, normalize, or choose among corrupt or ambiguous records.

## EA-P0.1G-R1 Append-history tamper feasibility reproduction

Append-history integrity is bounded by three distinct controls. Structural and historical
reconstruction checks detect broken identities, relationships, chronology, corrections,
and current evidence-content mismatches. Repository state detects uncommitted changes.
Internally coherent rewrites, deletions, insertions, or committed evidence-and-hash changes
cannot be identified as unauthorized from the calibration records alone; they require
comparison with a retained accepted commit or tag.

This boundary does not justify a new integrity architecture. The accepted repository
checkpoint remains the trusted external comparison mechanism for this feasibility phase.
The result does not claim that a clean working tree proves authenticity, and it does not
authorize hash chains, signing, ledgers, event sourcing, or another persistence layer.
