$ErrorActionPreference = 'Stop'
$root = Split-Path $PSScriptRoot
$expected = @{
    'predictions.csv'='prediction_id,run_id,claim,prediction,prediction_date,resolution_event,resolution_criterion,resolution_due_at,elicited_probability_bucket,probability_visibility,evidence_snapshot_ref,followup_eligibility,confidence_stage,status'
    'outcomes.csv'='outcome_id,prediction_id,observed_at,outcome,resolved_status,evidence_ids,primary_failure_class'
    'evidence_quality.csv'='quality_id,evidence_id,assessed_at,provenance,freshness,independence,directness,methodological_quality,limitations'
    'calibration_assessments.csv'='assessment_id,prediction_id,method_version,assessed_at,probability_calibration,decision_calibration,ranking_calibration,process_calibration,stage'
    'run_calibration_links.csv'='link_id,run_id,prediction_id,created_at,status'
}
foreach($name in $expected.Keys){
    $path=Join-Path $root "logs\$name"
    $lines=@(Get-Content -LiteralPath $path)
    if($lines.Count -ne 1){throw "$name must contain a header only"}
    if($lines[0] -ne $expected[$name]){throw "$name header mismatch"}
}

$fixture=Get-Content (Join-Path $root 'fixtures\valid_prediction.json') -Raw|ConvertFrom-Json

$requiredPredictionFields=@(
    'prediction_id',
    'run_id',
    'claim',
    'prediction',
    'prediction_date',
    'resolution_event',
    'resolution_criterion',
    'resolution_due_at',
    'elicited_probability_bucket',
    'probability_visibility',
    'evidence_snapshot_ref',
    'followup_eligibility',
    'confidence_stage',
    'status'
)

foreach($field in $requiredPredictionFields){
    if(-not $fixture.$field){throw "Fixture missing $field"}
}

$allowedProbabilityBuckets=@('LT_10','P10_35','P35_65','P65_90','GT_90')
if($fixture.elicited_probability_bucket -notin $allowedProbabilityBuckets){
    throw 'Fixture has invalid elicited_probability_bucket'
}

if($fixture.probability_visibility -ne 'PRIVATE_EXPERIMENTAL'){
    throw 'Fixture probability visibility must remain PRIVATE_EXPERIMENTAL'
}

$allowedFollowup=@('REQUIRED','ELIGIBLE','NOT_PRACTICAL','NOT_APPLICABLE')
if($fixture.followup_eligibility -notin $allowedFollowup){
    throw 'Fixture has invalid followup_eligibility'
}

if($fixture.confidence_stage -ne 'UNCALIBRATED'){
    throw 'Fixture makes unsupported calibration claim'
}

'PASS: calibration schemas and header-only logs'
