$ErrorActionPreference = 'Stop'
$root = Split-Path $PSScriptRoot
$expected = @{
    'predictions.csv'='prediction_id,run_id,claim,prediction,prediction_date,resolution_event,resolution_criterion,resolution_due_at,elicited_probability_bucket,probability_visibility,evidence_snapshot_ref,followup_eligibility,confidence_stage,status'
    'outcomes.csv'='outcome_id,prediction_id,event_occurred_at,observed_at,recorded_at,observation,resolved_status,evidence_ids,outcome,adjudicated_at,primary_failure_class,adjudication_relation,related_outcome_id,revision_reason'
    'evidence_quality.csv'='quality_id,evidence_id,source_ref,content_sha256,assessed_at,provenance,freshness,independence,directness,methodological_quality,limitations'
    'calibration_assessments.csv'='assessment_id,prediction_id,method_version,assessed_at,probability_calibration,decision_calibration,ranking_calibration,process_calibration,stage'
    'run_calibration_links.csv'='link_id,run_id,prediction_id,created_at,status'
    'record_corrections.csv'='correction_id,target_log,target_record_id,field_name,original_value,corrected_value,corrected_at,reason,actor_ref,correction_kind,status'
}
foreach($name in $expected.Keys){
    $path=Join-Path $root "logs\$name"
    $lines=@(Get-Content -LiteralPath $path)
    if($lines.Count -ne 1){throw "$name must contain a header only"}
    if($lines[0] -ne $expected[$name]){throw "$name header mismatch"}
}

$requiredPredictionFields=@(
    'prediction_id',
    'run_id',
    'claim',
    'prediction',
    'prediction_date',
    'resolution_event',
    'confidence_stage',
    'status'
)

$allowedProbabilityBuckets=@('LT_10','P10_35','P35_65','P65_90','GT_90')
$allowedFollowup=@('REQUIRED','ELIGIBLE','NOT_PRACTICAL','NOT_APPLICABLE')
$probeFields=@(
    'resolution_criterion',
    'resolution_due_at',
    'elicited_probability_bucket',
    'probability_visibility',
    'evidence_snapshot_ref',
    'followup_eligibility'
)

$schema=Get-Content (Join-Path $root 'schemas\prediction_record.schema.yaml') -Raw
function Get-InlineSchemaList {
    param([Parameter(Mandatory)] [string] $Key)
    $match=[regex]::Match($schema,"(?m)^$([regex]::Escape($Key)):\s*\[([^\]]*)\]\s*$")
    if(-not $match.Success){throw "Schema missing deterministic list: $Key"}
    return @($match.Groups[1].Value.Split(',')|ForEach-Object {$_.Trim()})
}

$schemaRequired=Get-InlineSchemaList -Key 'required'
if(($schemaRequired -join ',') -ne ($requiredPredictionFields -join ',')){
    throw 'Schema required fields do not match the legacy-compatible validation contract'
}

$schemaProbeFields=Get-InlineSchemaList -Key 'optional_calibration_probe_fields'
if(($schemaProbeFields -join ',') -ne ($probeFields -join ',')){
    throw 'Schema CalibrationProbe fields do not match the deterministic validation contract'
}

function Test-PredictionFixture {
    param(
        [Parameter(Mandatory)] [string] $Name,
        [Parameter(Mandatory)] [bool] $ExpectedValid
    )

    $record=Get-Content (Join-Path $root "fixtures\$Name") -Raw|ConvertFrom-Json
    $errors=@()

    foreach($field in $requiredPredictionFields){
        if(-not $record.PSObject.Properties[$field] -or [string]::IsNullOrWhiteSpace([string]$record.$field)){
            $errors += "missing $field"
        }
    }

    $observedProbeFields=@($probeFields|Where-Object {
        $record.PSObject.Properties[$_] -and $null -ne $record.$_ -and
        -not [string]::IsNullOrWhiteSpace([string]$record.$_)
    })

    if($observedProbeFields.Count -notin @(0,$probeFields.Count)){
        $errors += 'CalibrationProbe must be entirely observed or entirely missing'
    }

    if($observedProbeFields.Count -eq $probeFields.Count){
        if($record.elicited_probability_bucket -notin $allowedProbabilityBuckets){
            $errors += 'invalid elicited_probability_bucket'
        }
        if($record.probability_visibility -ne 'PRIVATE_EXPERIMENTAL'){
            $errors += 'probability visibility must remain PRIVATE_EXPERIMENTAL'
        }
        if($record.followup_eligibility -notin $allowedFollowup){
            $errors += 'invalid followup_eligibility'
        }
        if($record.confidence_stage -ne 'UNCALIBRATED'){
            $errors += 'CalibrationProbe cannot support a calibrated-confidence claim'
        }
    }

    $actualValid=$errors.Count -eq 0
    if($actualValid -ne $ExpectedValid){
        throw "$Name validity mismatch. Expected=$ExpectedValid Actual=$actualValid Errors=$($errors -join '; ')"
    }
}

Test-PredictionFixture -Name 'valid_prediction.json' -ExpectedValid $true
Test-PredictionFixture -Name 'valid_legacy_prediction.json' -ExpectedValid $true
Test-PredictionFixture -Name 'valid_missing_probe_prediction.json' -ExpectedValid $true
Test-PredictionFixture -Name 'invalid_partial_probe_prediction.json' -ExpectedValid $false
Test-PredictionFixture -Name 'invalid_calibrated_probe_prediction.json' -ExpectedValid $false

foreach($forbidden in @('calibrated_confidence','confidence_percentage','probability_score')){
    if($schema -match "(?m)^\s*$forbidden\s*:"){
        throw "Schema contains prohibited calibrated-confidence field: $forbidden"
    }
}

$outcomeSchema=Get-Content (Join-Path $root 'schemas\outcome_record.schema.yaml') -Raw
$expectedOutcomeRequired='outcome_id,prediction_id,observed_at,recorded_at,observation,resolved_status,evidence_ids'
$requiredMatch=[regex]::Match($outcomeSchema,'(?m)^required:\s*\[([^\]]*)\]\s*$')
if(-not $requiredMatch.Success -or ($requiredMatch.Groups[1].Value -replace '\s','') -ne $expectedOutcomeRequired){
    throw 'Outcome schema required fields do not preserve the observation/adjudication boundary'
}
$statusMatch=[regex]::Match($outcomeSchema,'(?m)^resolved_status_values:\s*\[([^\]]*)\]\s*$')
if(-not $statusMatch.Success -or ($statusMatch.Groups[1].Value -replace '\s','') -ne 'OBSERVED_UNADJUDICATED,ADJUDICATED'){
    throw 'Outcome schema resolved statuses are not deterministic'
}

'PASS: calibration schemas and header-only logs'
