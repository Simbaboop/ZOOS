param(
    [Parameter(Mandatory)]
    [ValidateSet('predictions','outcomes','evidence_quality','calibration_assessments','run_calibration_links')]
    [string]$Log,
    [Parameter(Mandatory)]
    [string]$JsonPath,
    [string]$LogDirectory
)
$ErrorActionPreference='Stop'
$root=Split-Path $PSScriptRoot
if([string]::IsNullOrWhiteSpace($LogDirectory)){$LogDirectory=Join-Path $root 'logs'}
$record=Get-Content -LiteralPath $JsonPath -Raw|ConvertFrom-Json
$csvPath=Join-Path $LogDirectory "$Log.csv"
$headers=(Get-Content -LiteralPath $csvPath -First 1).Split(',')

$requiredByLog=@{
    predictions=@('prediction_id','run_id','claim','prediction','prediction_date','resolution_event','confidence_stage','status')
    outcomes=@('outcome_id','prediction_id','observed_at','recorded_at','observation','resolved_status','evidence_ids')
    evidence_quality=$headers
    calibration_assessments=$headers
    run_calibration_links=$headers
}
$required=@($requiredByLog[$Log])

foreach($property in $record.PSObject.Properties.Name){
    if($property -notin $headers){throw "Unexpected field for $Log record: $property"}
}
foreach($field in $required){
    if(-not $record.PSObject.Properties[$field] -or
       $null -eq $record.$field -or
       [string]::IsNullOrWhiteSpace([string]$record.$field)){
        throw "Missing field: $field"
    }
}

if($Log -eq 'predictions'){
    $probeFields=@('resolution_criterion','resolution_due_at','elicited_probability_bucket','probability_visibility','evidence_snapshot_ref','followup_eligibility')
    $observedProbeFields=@($probeFields|Where-Object {
        $record.PSObject.Properties[$_] -and $null -ne $record.$_ -and
        -not [string]::IsNullOrWhiteSpace([string]$record.$_)
    })
    if($observedProbeFields.Count -notin @(0,$probeFields.Count)){
        throw 'CalibrationProbe must be entirely observed or entirely missing'
    }
    if($observedProbeFields.Count -eq $probeFields.Count){
        if($record.elicited_probability_bucket -notin @('LT_10','P10_35','P35_65','P65_90','GT_90')){
            throw 'Invalid elicited_probability_bucket'
        }
        if($record.probability_visibility -ne 'PRIVATE_EXPERIMENTAL'){
            throw 'CalibrationProbe probability_visibility must remain PRIVATE_EXPERIMENTAL'
        }
        if($record.followup_eligibility -notin @('REQUIRED','ELIGIBLE','NOT_PRACTICAL','NOT_APPLICABLE')){
            throw 'Invalid followup_eligibility'
        }
        if($record.confidence_stage -ne 'UNCALIBRATED'){
            throw 'Probe-bearing prediction records must remain UNCALIBRATED'
        }
    }
}

if($record.PSObject.Properties['confidence_stage'] -and $record.confidence_stage -eq 'CALIBRATED'){
    throw 'CALIBRATED append requires reviewed method-specific eligibility; automatic append refused'
}

$existing=@(Import-Csv -LiteralPath $csvPath)
$identityField=$headers[0]
if($existing|Where-Object {$_.$identityField -eq [string]$record.$identityField}){
    throw "Duplicate $identityField append refused: $($record.$identityField)"
}
if($Log -eq 'evidence_quality' -and $existing|Where-Object {$_.evidence_id -eq [string]$record.evidence_id}){
    throw "Duplicate evidence_id append refused: $($record.evidence_id)"
}
if($Log -eq 'run_calibration_links' -and $existing|Where-Object {
    $_.run_id -eq [string]$record.run_id -and $_.prediction_id -eq [string]$record.prediction_id
}){
    throw "Duplicate run-to-prediction link append refused: $($record.run_id)/$($record.prediction_id)"
}

if($Log -in @('outcomes','run_calibration_links')){
    $predictionPath=Join-Path $LogDirectory 'predictions.csv'
    $predictionIds=@(Import-Csv -LiteralPath $predictionPath|ForEach-Object {$_.prediction_id})
    if($record.prediction_id -notin $predictionIds){
        throw "Unknown prediction link: $($record.prediction_id)"
    }
}

if($Log -eq 'outcomes'){
    function ConvertTo-OutcomeTime([string]$Field,[bool]$Required){
        $value=if($record.PSObject.Properties[$Field]){[string]$record.$Field}else{''}
        if([string]::IsNullOrWhiteSpace($value)){
            if($Required){throw "Missing field: $Field"}
            return $null
        }
        $parsed=[datetimeoffset]::MinValue
        if(-not [datetimeoffset]::TryParse($value,[Globalization.CultureInfo]::InvariantCulture,[Globalization.DateTimeStyles]::AssumeUniversal,[ref]$parsed)){
            throw "Invalid timestamp: $Field"
        }
        $parsed
    }

    $eventTime=ConvertTo-OutcomeTime 'event_occurred_at' $false
    $observedTime=ConvertTo-OutcomeTime 'observed_at' $true
    $recordedTime=ConvertTo-OutcomeTime 'recorded_at' $true
    $adjudicatedTime=ConvertTo-OutcomeTime 'adjudicated_at' $false
    if($eventTime -and $eventTime -gt $observedTime){throw 'event_occurred_at must not follow observed_at'}
    if($observedTime -gt $recordedTime){throw 'observed_at must not follow recorded_at'}

    if($record.resolved_status -eq 'OBSERVED_UNADJUDICATED'){
        foreach($field in @('outcome','adjudicated_at','primary_failure_class')){
            if($record.PSObject.Properties[$field] -and $null -ne $record.$field -and
               -not [string]::IsNullOrWhiteSpace([string]$record.$field)){
                throw "OBSERVED_UNADJUDICATED record must not contain $field"
            }
        }
    }elseif($record.resolved_status -eq 'ADJUDICATED'){
        foreach($field in @('outcome','adjudicated_at')){
            if(-not $record.PSObject.Properties[$field] -or $null -eq $record.$field -or
               [string]::IsNullOrWhiteSpace([string]$record.$field)){throw "ADJUDICATED record missing $field"}
        }
        if($adjudicatedTime -lt $observedTime){throw 'adjudicated_at must not precede observed_at'}
        if($adjudicatedTime -gt $recordedTime){throw 'adjudicated_at must not follow recorded_at'}
    }else{
        throw "Invalid resolved_status: $($record.resolved_status)"
    }

    $parent=@(Import-Csv -LiteralPath (Join-Path $LogDirectory 'predictions.csv')|Where-Object {$_.prediction_id -eq $record.prediction_id})[0]
    $predictionDate=[datetimeoffset]::ParseExact($parent.prediction_date,'yyyy-MM-dd',[Globalization.CultureInfo]::InvariantCulture)
    if($observedTime -lt $predictionDate){throw 'observed_at must not precede the parent prediction date'}

    $knownEvidence=@(Import-Csv -LiteralPath (Join-Path $LogDirectory 'evidence_quality.csv')|ForEach-Object {$_.evidence_id})
    foreach($evidenceId in @(([string]$record.evidence_ids).Split(';')|Where-Object {-not [string]::IsNullOrWhiteSpace($_)})){
        if($evidenceId -notin $knownEvidence){throw "Unknown evidence reference: $evidenceId"}
    }
}

if($Log -eq 'calibration_assessments' -and $record.stage -eq 'CALIBRATED'){
    throw 'CALIBRATED assessment append requires a separately authorized future calibration process'
}

# Empty CSV cells are the persistence representation of unobserved optional values.
# They are never observations, defaults, or inferred claims.
$values=foreach($header in $headers){
    $value=if($record.PSObject.Properties[$header] -and $null -ne $record.$header){[string]$record.$header}else{''}
    '"'+$value.Replace('"','""')+'"'
}
Add-Content -LiteralPath $csvPath -Value ($values -join ',')
"APPENDED: $Log"
