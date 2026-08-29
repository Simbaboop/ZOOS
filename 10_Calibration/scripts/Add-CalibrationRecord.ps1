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
    outcomes=$headers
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

if($Log -in @('outcomes','run_calibration_links')){
    $predictionPath=Join-Path $LogDirectory 'predictions.csv'
    $predictionIds=@(Import-Csv -LiteralPath $predictionPath|ForEach-Object {$_.prediction_id})
    if($record.prediction_id -notin $predictionIds){
        throw "Unknown prediction link: $($record.prediction_id)"
    }
}

# Empty CSV cells are the persistence representation of unobserved optional values.
# They are never observations, defaults, or inferred claims.
$values=foreach($header in $headers){
    $value=if($record.PSObject.Properties[$header] -and $null -ne $record.$header){[string]$record.$header}else{''}
    '"'+$value.Replace('"','""')+'"'
}
Add-Content -LiteralPath $csvPath -Value ($values -join ',')
"APPENDED: $Log"
