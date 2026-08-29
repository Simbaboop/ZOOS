param(
    [Parameter(Mandatory)][string]$PredictionId,
    [string]$LogDirectory
)
$ErrorActionPreference='Stop'
$root=Split-Path $PSScriptRoot
if([string]::IsNullOrWhiteSpace($LogDirectory)){$LogDirectory=Join-Path $root 'logs'}

function Read-Log([string]$Name){@((Import-Csv -LiteralPath (Join-Path $LogDirectory "$Name.csv")))}
function Add-IntegrityError([string]$Code,[string]$RecordId,[string]$Message){
    $script:errors.Add([pscustomobject][ordered]@{code=$Code;record_id=$RecordId;message=$Message})
}
function Test-Unique([object[]]$Rows,[string]$Field,[string]$Code){
    foreach($group in @($Rows|Group-Object $Field|Where-Object {$_.Name -and $_.Count -gt 1})){
        Add-IntegrityError $Code $group.Name "Duplicate $Field"
    }
}
function Parse-Time([string]$Value,[string]$RecordId,[string]$Field){
    $parsed=[datetimeoffset]::MinValue
    if(-not [datetimeoffset]::TryParse($Value,[Globalization.CultureInfo]::InvariantCulture,[Globalization.DateTimeStyles]::AssumeUniversal,[ref]$parsed)){
        Add-IntegrityError 'INVALID_TIMESTAMP' $RecordId "Invalid $Field"
        return $null
    }
    $parsed
}

$predictions=Read-Log 'predictions'
$outcomes=Read-Log 'outcomes'
$evidence=Read-Log 'evidence_quality'
$assessments=Read-Log 'calibration_assessments'
$links=Read-Log 'run_calibration_links'
$corrections=Read-Log 'record_corrections'
$errors=[Collections.Generic.List[object]]::new()

Test-Unique $predictions 'prediction_id' 'DUPLICATE_PREDICTION_ID'
Test-Unique $outcomes 'outcome_id' 'DUPLICATE_OUTCOME_ID'
Test-Unique $evidence 'quality_id' 'DUPLICATE_QUALITY_ID'
Test-Unique $evidence 'evidence_id' 'DUPLICATE_EVIDENCE_ID'
Test-Unique $assessments 'assessment_id' 'DUPLICATE_ASSESSMENT_ID'
Test-Unique $links 'link_id' 'DUPLICATE_LINK_ID'
Test-Unique $corrections 'correction_id' 'DUPLICATE_CORRECTION_ID'

$predictionRows=@($predictions|Where-Object {$_.prediction_id -eq $PredictionId})
$originalPrediction=if($predictionRows.Count -eq 1){$predictionRows[0]}else{$null}
if($predictionRows.Count -eq 0){Add-IntegrityError 'UNKNOWN_PREDICTION' $PredictionId 'Prediction not found'}
if($originalPrediction -and $originalPrediction.confidence_stage -eq 'CALIBRATED'){Add-IntegrityError 'UNAUTHORIZED_CALIBRATED' $PredictionId 'Prediction claims CALIBRATED'}

$predictionIds=@{};foreach($row in $predictions){$predictionIds[$row.prediction_id]=$true}
$evidenceIds=@{};foreach($row in $evidence){$evidenceIds[$row.evidence_id]=$true}
$outcomeIds=@{};foreach($row in $outcomes){$outcomeIds[$row.outcome_id]=$row}

foreach($row in @($outcomes+$links+$assessments)){
    if($row.prediction_id -and -not $predictionIds.ContainsKey($row.prediction_id)){Add-IntegrityError 'UNKNOWN_PREDICTION_LINK' ($row.outcome_id+$row.link_id+$row.assessment_id) 'Later record links unknown prediction'}
}
foreach($row in $assessments){if($row.stage -eq 'CALIBRATED'){Add-IntegrityError 'UNAUTHORIZED_CALIBRATED' $row.assessment_id 'Assessment claims CALIBRATED'}}

$relatedOutcomes=@($outcomes|Where-Object {$_.prediction_id -eq $PredictionId})
# Validate the complete governed history before projecting one prediction. A
# corrupt row elsewhere in the same history must not be normalized away merely
# because the caller selected a different prediction.
foreach($row in $outcomes){
    $observed=Parse-Time $row.observed_at $row.outcome_id 'observed_at'
    $recorded=Parse-Time $row.recorded_at $row.outcome_id 'recorded_at'
    $event=if($row.event_occurred_at){Parse-Time $row.event_occurred_at $row.outcome_id 'event_occurred_at'}else{$null}
    $adjudicated=if($row.adjudicated_at){Parse-Time $row.adjudicated_at $row.outcome_id 'adjudicated_at'}else{$null}
    if($event -and $observed -and $event -gt $observed){Add-IntegrityError 'CHRONOLOGY_VIOLATION' $row.outcome_id 'Event follows observation'}
    if($observed -and $recorded -and $observed -gt $recorded){Add-IntegrityError 'CHRONOLOGY_VIOLATION' $row.outcome_id 'Observation follows record time'}
    if($adjudicated -and $observed -and $adjudicated -lt $observed){Add-IntegrityError 'CHRONOLOGY_VIOLATION' $row.outcome_id 'Adjudication precedes observation'}
    if($adjudicated -and $recorded -and $adjudicated -gt $recorded){Add-IntegrityError 'CHRONOLOGY_VIOLATION' $row.outcome_id 'Adjudication follows record time'}
    foreach($id in @($row.evidence_ids.Split(';')|Where-Object {$_})){if(-not $evidenceIds.ContainsKey($id)){Add-IntegrityError 'UNKNOWN_EVIDENCE_LINK' $row.outcome_id "Unknown evidence: $id"}}
    if($row.resolved_status -eq 'ADJUDICATED'){
        if($row.adjudication_relation -notin @('INDEPENDENT','SUPERSEDES','WITHDRAWS')){Add-IntegrityError 'INVALID_ADJUDICATION_RELATION' $row.outcome_id 'Missing or invalid adjudication relation'}
        if($row.adjudication_relation -in @('SUPERSEDES','WITHDRAWS')){
            if(-not $row.related_outcome_id -or -not $outcomeIds.ContainsKey($row.related_outcome_id)){Add-IntegrityError 'BROKEN_ADJUDICATION_PREDECESSOR' $row.outcome_id 'Related adjudication missing'}
            elseif($outcomeIds[$row.related_outcome_id].prediction_id -ne $row.prediction_id){Add-IntegrityError 'CROSS_PREDICTION_ADJUDICATION' $row.outcome_id 'Related adjudication belongs to another prediction'}
            elseif($outcomeIds[$row.related_outcome_id].resolved_status -ne 'ADJUDICATED'){Add-IntegrityError 'INVALID_ADJUDICATION_PREDECESSOR' $row.outcome_id 'Related outcome is not an adjudication'}
            if(-not $row.revision_reason){Add-IntegrityError 'MISSING_REVISION_REASON' $row.outcome_id 'Revision reason missing'}
        }
    }
}

# Explicit predecessor edges must be acyclic; physical row order has no meaning.
foreach($start in @($outcomes|Where-Object {$_.adjudication_relation -in @('SUPERSEDES','WITHDRAWS')})){
    $seen=@{};$cursor=$start
    while($cursor -and $cursor.related_outcome_id){
        if($seen.ContainsKey($cursor.outcome_id)){Add-IntegrityError 'ADJUDICATION_CYCLE' $start.outcome_id 'Circular adjudication relation';break}
        $seen[$cursor.outcome_id]=$true;$cursor=$outcomeIds[$cursor.related_outcome_id]
    }
}

$states=@{};foreach($row in @($relatedOutcomes|Where-Object {$_.resolved_status -eq 'ADJUDICATED'})){$states[$row.outcome_id]=if($row.adjudication_relation -eq 'WITHDRAWS'){'REVISION_ACTION'}else{'ACTIVE'}}
foreach($row in @($relatedOutcomes|Where-Object {$_.adjudication_relation -in @('SUPERSEDES','WITHDRAWS')})){
    if($states.ContainsKey($row.related_outcome_id)){$states[$row.related_outcome_id]=if($row.adjudication_relation -eq 'SUPERSEDES'){'SUPERSEDED'}else{'WITHDRAWN'}}
}
$adjudicationView=@($relatedOutcomes|Where-Object {$_.resolved_status -eq 'ADJUDICATED'}|ForEach-Object {
    [pscustomobject][ordered]@{outcome_id=$_.outcome_id;outcome=$_.outcome;relation=$_.adjudication_relation;related_outcome_id=$_.related_outcome_id;revision_reason=$_.revision_reason;structural_state=$states[$_.outcome_id];adjudicated_at=$_.adjudicated_at}
}|Sort-Object outcome_id)
$active=@($adjudicationView|Where-Object {$_.structural_state -eq 'ACTIVE'})

$relatedEvidenceIds=@{};foreach($row in $relatedOutcomes){foreach($id in @($row.evidence_ids.Split(';')|Where-Object {$_})){$relatedEvidenceIds[$id]=$true}}
$evidenceView=@($evidence|Where-Object {$relatedEvidenceIds.ContainsKey($_.evidence_id)}|ForEach-Object {
    $identityState=if(-not $_.content_sha256){'NO_CONTENT_IDENTITY'}elseif($_.content_sha256 -notmatch '^[A-Fa-f0-9]{64}$'){'INVALID_CONTENT_DIGEST'}elseif(-not (Test-Path -LiteralPath $_.source_ref -PathType Leaf)){'SOURCE_UNAVAILABLE'}elseif((Get-FileHash -LiteralPath $_.source_ref -Algorithm SHA256).Hash -ceq $_.content_sha256.ToUpperInvariant()){'VERIFIED_CURRENT_MATCH'}else{'CURRENT_CONTENT_MISMATCH'}
    if($identityState -eq 'INVALID_CONTENT_DIGEST'){Add-IntegrityError 'INVALID_CONTENT_DIGEST' $_.evidence_id 'Malformed content digest'}
    [pscustomobject][ordered]@{evidence_id=$_.evidence_id;quality_id=$_.quality_id;source_ref=$_.source_ref;content_sha256=$_.content_sha256;identity_state=$identityState}
}|Sort-Object evidence_id,quality_id)

$targetTables=@{predictions=$predictions;outcomes=$outcomes;evidence_quality=$evidence;calibration_assessments=$assessments;run_calibration_links=$links}
$targetIdFields=@{predictions='prediction_id';outcomes='outcome_id';evidence_quality='quality_id';calibration_assessments='assessment_id';run_calibration_links='link_id'}
$correctionView=@()
foreach($row in $corrections|Sort-Object correction_id){
    $table=$targetTables[$row.target_log];$idField=$targetIdFields[$row.target_log];$target=@(if($table -and $idField){$table|Where-Object {$_.PSObject.Properties[$idField].Value -eq $row.target_record_id}})
    $valid=$true
    if($target.Count -ne 1){Add-IntegrityError 'INVALID_CORRECTION_TARGET' $row.correction_id 'Correction target missing or ambiguous';$valid=$false}
    elseif([string]$target[0].($row.field_name) -cne [string]$row.original_value){Add-IntegrityError 'CORRECTION_ORIGINAL_MISMATCH' $row.correction_id 'Correction original value mismatch';$valid=$false}
    $allowed=@{predictions=@('status');outcomes=@();evidence_quality=@('limitations');calibration_assessments=@();run_calibration_links=@('status')}
    if(-not $allowed.ContainsKey($row.target_log) -or $row.field_name -notin @($allowed[$row.target_log])){Add-IntegrityError 'SUBSTANTIVE_CORRECTION' $row.correction_id 'Correction field is substantive';$valid=$false}
    $correctionView+= [pscustomobject][ordered]@{correction_id=$row.correction_id;target_log=$row.target_log;target_record_id=$row.target_record_id;field_name=$row.field_name;original_value=$row.original_value;corrected_value=$row.corrected_value;corrected_at=$row.corrected_at;reason=$row.reason;actor_ref=$row.actor_ref;valid=$valid}
}
$correctionAmbiguity=@($correctionView|Where-Object {$_.valid}|Group-Object target_log,target_record_id,field_name|Where-Object {$_.Count -gt 1})

$sortedErrors=@($errors|Sort-Object code,record_id,message)
[pscustomobject][ordered]@{
    prediction_id=$PredictionId
    reconstruction_status=if($sortedErrors.Count){'INVALID'}else{'VALID'}
    original_prediction=$originalPrediction
    evidence=$evidenceView
    observations=@($relatedOutcomes|Where-Object {$_.resolved_status -eq 'OBSERVED_UNADJUDICATED'}|Sort-Object observed_at,outcome_id)
    adjudications=$adjudicationView
    active_adjudication_ids=@($active.outcome_id|Sort-Object)
    structural_current_state=if($active.Count -eq 0){'NONE'}elseif($active.Count -eq 1){'UNIQUE'}else{'AMBIGUOUS'}
    structural_state_has_no_epistemic_authority=$true
    corrections=@($correctionView|Sort-Object correction_id)
    correction_state=if($correctionAmbiguity.Count){'AMBIGUOUS'}else{'DETERMINATE'}
    integrity_errors=$sortedErrors
}
