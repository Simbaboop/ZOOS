param(
    [Parameter(Mandatory)]
    [ValidateSet('predictions','outcomes','evidence_quality','calibration_assessments','run_calibration_links','record_corrections')]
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
    evidence_quality=@('quality_id','evidence_id','assessed_at','provenance','freshness','independence','directness','methodological_quality','limitations')
    calibration_assessments=$headers
    run_calibration_links=$headers
    record_corrections=$headers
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
if($Log -eq 'evidence_quality' -and @($existing|Where-Object {$_.evidence_id -eq [string]$record.evidence_id}).Count){
    throw "Duplicate evidence_id append refused: $($record.evidence_id)"
}

if($Log -eq 'evidence_quality'){
    $hasSource=$record.PSObject.Properties['source_ref'] -and -not [string]::IsNullOrWhiteSpace([string]$record.source_ref)
    $hasDigest=$record.PSObject.Properties['content_sha256'] -and -not [string]::IsNullOrWhiteSpace([string]$record.content_sha256)
    if($hasSource -ne $hasDigest){throw 'Evidence source_ref and content_sha256 must be recorded together'}
    if($hasDigest -and [string]$record.content_sha256 -notmatch '^[A-Fa-f0-9]{64}$'){throw 'Invalid evidence content_sha256'}
    if($hasSource -and (Test-Path -LiteralPath ([string]$record.source_ref) -PathType Leaf)){
        $actual=(Get-FileHash -LiteralPath ([string]$record.source_ref) -Algorithm SHA256).Hash
        if($actual -cne ([string]$record.content_sha256).ToUpperInvariant()){
            throw "Evidence content identity mismatch: expected $($record.content_sha256), actual $actual"
        }
    }
}
if($Log -eq 'run_calibration_links' -and @($existing|Where-Object {
    $_.run_id -eq [string]$record.run_id -and $_.prediction_id -eq [string]$record.prediction_id
}).Count){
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
        foreach($field in @('outcome','adjudicated_at','primary_failure_class','adjudication_relation','related_outcome_id','revision_reason')){
            if($record.PSObject.Properties[$field] -and $null -ne $record.$field -and
               -not [string]::IsNullOrWhiteSpace([string]$record.$field)){
                throw "OBSERVED_UNADJUDICATED record must not contain $field"
            }
        }
    }elseif($record.resolved_status -eq 'ADJUDICATED'){
        foreach($field in @('adjudicated_at','adjudication_relation')){
            if(-not $record.PSObject.Properties[$field] -or $null -eq $record.$field -or
               [string]::IsNullOrWhiteSpace([string]$record.$field)){throw "ADJUDICATED record missing $field"}
        }
        if($adjudicatedTime -lt $observedTime){throw 'adjudicated_at must not precede observed_at'}
        if($adjudicatedTime -gt $recordedTime){throw 'adjudicated_at must not follow recorded_at'}

        $relation=[string]$record.adjudication_relation
        if($relation -notin @('INDEPENDENT','SUPERSEDES','WITHDRAWS')){throw "Invalid adjudication_relation: $relation"}
        $hasRelated=$record.PSObject.Properties['related_outcome_id'] -and -not [string]::IsNullOrWhiteSpace([string]$record.related_outcome_id)
        $hasReason=$record.PSObject.Properties['revision_reason'] -and -not [string]::IsNullOrWhiteSpace([string]$record.revision_reason)
        $hasOutcome=$record.PSObject.Properties['outcome'] -and -not [string]::IsNullOrWhiteSpace([string]$record.outcome)
        if($relation -eq 'INDEPENDENT'){
            if($hasRelated -or $hasReason){throw 'INDEPENDENT adjudication must not claim supersession or withdrawal'}
            if(-not $hasOutcome){throw 'INDEPENDENT adjudication missing outcome'}
            if($existing|Where-Object {$_.prediction_id -eq $record.prediction_id -and $_.resolved_status -eq 'ADJUDICATED' -and $_.adjudication_relation -eq 'INDEPENDENT' -and $_.outcome -eq $record.outcome}){
                throw 'Duplicate independent adjudication conclusion refused'
            }
        }else{
            if(-not $hasRelated -or -not $hasReason){throw "$relation adjudication requires related_outcome_id and revision_reason"}
            $related=@($existing|Where-Object {$_.outcome_id -eq $record.related_outcome_id})[0]
            if(-not $related -or $related.prediction_id -ne $record.prediction_id -or $related.resolved_status -ne 'ADJUDICATED'){
                throw "$relation adjudication requires an existing related adjudication"
            }
            if($relation -eq 'SUPERSEDES' -and -not $hasOutcome){throw 'SUPERSEDES adjudication missing outcome'}
            if($relation -eq 'WITHDRAWS' -and $hasOutcome){throw 'WITHDRAWS adjudication must not contain an outcome conclusion'}
        }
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

if($Log -eq 'record_corrections'){
    if($record.correction_kind -ne 'ADMINISTRATIVE'){throw 'Substantive changes require a revision record, not administrative correction'}
    $correctionTime=[datetimeoffset]::MinValue
    if(-not [datetimeoffset]::TryParse([string]$record.corrected_at,[Globalization.CultureInfo]::InvariantCulture,[Globalization.DateTimeStyles]::AssumeUniversal,[ref]$correctionTime)){
        throw 'Invalid administrative correction timestamp'
    }
    $allowedFields=@{predictions=@('status');outcomes=@();evidence_quality=@('limitations');calibration_assessments=@();run_calibration_links=@('status')}
    if(-not $allowedFields.ContainsKey([string]$record.target_log) -or $record.field_name -notin @($allowedFields[[string]$record.target_log])){
        throw 'Field is not eligible for administrative correction'
    }
    $targetPath=Join-Path $LogDirectory "$($record.target_log).csv"
    $targetHeaders=(Get-Content -LiteralPath $targetPath -First 1).Split(',')
    $target=@(Import-Csv -LiteralPath $targetPath|Where-Object {$_.$($targetHeaders[0]) -eq $record.target_record_id})[0]
    if(-not $target){throw 'Administrative correction target record not found'}
    if([string]$target.($record.field_name) -cne [string]$record.original_value){throw 'Administrative correction original_value does not match preserved record'}
}

# Empty CSV cells are the persistence representation of unobserved optional values.
# They are never observations, defaults, or inferred claims.
$values=foreach($header in $headers){
    $value=if($record.PSObject.Properties[$header] -and $null -ne $record.$header){[string]$record.$header}else{''}
    '"'+$value.Replace('"','""')+'"'
}
Add-Content -LiteralPath $csvPath -Value ($values -join ',')
"APPENDED: $Log"
