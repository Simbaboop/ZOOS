$ErrorActionPreference='Stop'
$root=Split-Path $PSScriptRoot
$writer=Join-Path $PSScriptRoot 'Add-CalibrationRecord.ps1'
$temp=Join-Path ([System.IO.Path]::GetTempPath()) "zoos-p01d-$([guid]::NewGuid())"
$checks=0

function Assert-True([bool]$Condition,[string]$Message){$script:checks++;if(-not $Condition){throw $Message}}
function Assert-Throws([scriptblock]$Action,[string]$Pattern){
    $script:checks++
    try{& $Action|Out-Null;throw "Expected failure containing: $Pattern"}catch{
        if($_.Exception.Message -notmatch [regex]::Escape($Pattern)){throw}
    }
}
function Write-Case([string]$Name,[object]$Record){
    $path=Join-Path $temp $Name
    $Record|ConvertTo-Json -Depth 10|Set-Content -LiteralPath $path -Encoding utf8
    $path
}
function Copy-Record([object]$Record){$Record|ConvertTo-Json -Depth 10|ConvertFrom-Json}

try{
    New-Item -ItemType Directory -Path $temp|Out-Null
    foreach($name in @('predictions.csv','outcomes.csv','evidence_quality.csv','calibration_assessments.csv','run_calibration_links.csv')){
        Get-Content -LiteralPath (Join-Path $root "logs\$name") -First 1|Set-Content -LiteralPath (Join-Path $temp $name)
    }

    $prediction=Get-Content (Join-Path $root 'fixtures\valid_legacy_prediction.json') -Raw|ConvertFrom-Json
    & $writer -Log predictions -JsonPath (Write-Case 'prediction.json' $prediction) -LogDirectory $temp|Out-Null
    Assert-True (@(Import-Csv (Join-Path $temp 'outcomes.csv')).Count -eq 0) 'Unresolved prediction did not remain unresolved'

    foreach($number in 1,2){
        $evidence=[ordered]@{
            quality_id="TEMP-Q-$number";evidence_id="TEMP-E-$number";assessed_at="2026-07-24T12:0$number`:00Z"
            provenance='TEMPORAL_FIXTURE';freshness='CURRENT';independence='INDEPENDENT';directness='DIRECT'
            methodological_quality='NOT_ASSESSED';limitations='Synthetic temporal fixture'
        }
        & $writer -Log evidence_quality -JsonPath (Write-Case "evidence-$number.json" $evidence) -LogDirectory $temp|Out-Null
    }
    $duplicateEvidence=[ordered]@{
        quality_id='TEMP-Q-DUPLICATE';evidence_id='TEMP-E-1';assessed_at='2026-07-24T12:03:00Z'
        provenance='CONFLICTING_FIXTURE';freshness='CURRENT';independence='UNKNOWN';directness='INDIRECT'
        methodological_quality='NOT_ASSESSED';limitations='Conflicting duplicate identity'
    }
    Assert-Throws {& $writer -Log evidence_quality -JsonPath (Write-Case 'duplicate-evidence.json' $duplicateEvidence) -LogDirectory $temp} 'Duplicate evidence_id append refused'

    $predictionHash=(Get-FileHash (Join-Path $temp 'predictions.csv')).Hash
    $observed=[ordered]@{
        outcome_id='TEMP-O-1';prediction_id=$prediction.prediction_id;event_occurred_at='2026-07-22T12:00:00Z'
        observed_at='2026-07-24T12:00:00Z';recorded_at='2026-07-24T12:05:00Z'
        observation='Evidence observed after prediction for an earlier event';resolved_status='OBSERVED_UNADJUDICATED'
        evidence_ids='TEMP-E-1'
    }
    & $writer -Log outcomes -JsonPath (Write-Case 'observed.json' $observed) -LogDirectory $temp|Out-Null
    Assert-True ((Get-FileHash (Join-Path $temp 'predictions.csv')).Hash -eq $predictionHash) 'Outcome observation mutated prediction state'
    Assert-True (@(Import-Csv (Join-Path $temp 'outcomes.csv'))[0].outcome -eq '') 'Unadjudicated observation acquired an outcome judgment'

    $contradiction=Copy-Record $observed;$contradiction.outcome_id='TEMP-O-2';$contradiction.evidence_ids='TEMP-E-2'
    $contradiction.observed_at='2026-07-24T12:02:00Z';$contradiction.recorded_at='2026-07-24T12:06:00Z'
    $contradiction.observation='Contradictory evidence observed later'
    & $writer -Log outcomes -JsonPath (Write-Case 'contradiction.json' $contradiction) -LogDirectory $temp|Out-Null
    $history=@(Import-Csv (Join-Path $temp 'outcomes.csv'))
    Assert-True ($history.Count -eq 2 -and $history[0].outcome_id -eq 'TEMP-O-1') 'Contradiction replaced prior observation'

    $adjudicated=Copy-Record $observed;$adjudicated.outcome_id='TEMP-O-3';$adjudicated.resolved_status='ADJUDICATED'
    $adjudicated.observed_at='2026-07-24T12:00:00Z'
    $adjudicated|Add-Member -NotePropertyName adjudicated_at -NotePropertyValue '2026-07-24T12:07:00Z'
    $adjudicated.recorded_at='2026-07-24T12:08:00Z'
    $adjudicated|Add-Member -NotePropertyName outcome -NotePropertyValue 'NO'
    $adjudicated|Add-Member -NotePropertyName adjudication_relation -NotePropertyValue 'INDEPENDENT'
    & $writer -Log outcomes -JsonPath (Write-Case 'adjudicated.json' $adjudicated) -LogDirectory $temp|Out-Null
    Assert-True (@(Import-Csv (Join-Path $temp 'outcomes.csv')).Count -eq 3) 'Valid adjudication was not appended separately'

    $noObservation=Copy-Record $adjudicated;$noObservation.outcome_id='TEMP-O-NO-OBS';$noObservation.observation=''
    Assert-Throws {& $writer -Log outcomes -JsonPath (Write-Case 'no-observation.json' $noObservation) -LogDirectory $temp} 'Missing field: observation'

    $duplicate=Copy-Record $observed
    Assert-Throws {& $writer -Log outcomes -JsonPath (Write-Case 'duplicate.json' $duplicate) -LogDirectory $temp} 'Duplicate outcome_id append refused'

    $unknown=Copy-Record $observed;$unknown.outcome_id='TEMP-O-UNKNOWN';$unknown.prediction_id='UNKNOWN-PREDICTION'
    Assert-Throws {& $writer -Log outcomes -JsonPath (Write-Case 'unknown.json' $unknown) -LogDirectory $temp} 'Unknown prediction link'

    $unknownEvidence=Copy-Record $observed;$unknownEvidence.outcome_id='TEMP-O-NO-EVIDENCE';$unknownEvidence.evidence_ids='DOES-NOT-EXIST'
    Assert-Throws {& $writer -Log outcomes -JsonPath (Write-Case 'unknown-evidence.json' $unknownEvidence) -LogDirectory $temp} 'Unknown evidence reference'

    $badEvent=Copy-Record $observed;$badEvent.outcome_id='TEMP-O-BAD-EVENT';$badEvent.event_occurred_at='2026-07-25T00:00:00Z'
    Assert-Throws {& $writer -Log outcomes -JsonPath (Write-Case 'bad-event.json' $badEvent) -LogDirectory $temp} 'event_occurred_at must not follow observed_at'

    $badRecord=Copy-Record $observed;$badRecord.outcome_id='TEMP-O-BAD-RECORD';$badRecord.recorded_at='2026-07-23T00:00:00Z'
    Assert-Throws {& $writer -Log outcomes -JsonPath (Write-Case 'bad-record.json' $badRecord) -LogDirectory $temp} 'observed_at must not follow recorded_at'

    $prePrediction=Copy-Record $observed;$prePrediction.outcome_id='TEMP-O-PRE-PREDICTION';$prePrediction.observed_at='2026-07-22T13:00:00Z'
    Assert-Throws {& $writer -Log outcomes -JsonPath (Write-Case 'pre-prediction.json' $prePrediction) -LogDirectory $temp} 'observed_at must not precede the parent prediction date'

    $badAdjudication=Copy-Record $adjudicated;$badAdjudication.outcome_id='TEMP-O-BAD-ADJ';$badAdjudication.adjudicated_at='2026-07-23T00:00:00Z'
    Assert-Throws {& $writer -Log outcomes -JsonPath (Write-Case 'bad-adjudication.json' $badAdjudication) -LogDirectory $temp} 'adjudicated_at must not precede observed_at'

    $blankStatus=Copy-Record $observed;$blankStatus.outcome_id='TEMP-O-BLANK';$blankStatus.resolved_status=''
    Assert-Throws {& $writer -Log outcomes -JsonPath (Write-Case 'blank-status.json' $blankStatus) -LogDirectory $temp} 'Missing field: resolved_status'

    $correction=Copy-Record $observed;$correction.outcome_id='TEMP-O-CORRECTION'
    $correction|Add-Member -NotePropertyName corrected_at -NotePropertyValue '2026-07-25T00:00:00Z'
    Assert-Throws {& $writer -Log outcomes -JsonPath (Write-Case 'correction.json' $correction) -LogDirectory $temp} 'Unexpected field for outcomes record: corrected_at'

    $assessment=[ordered]@{
        assessment_id='TEMP-A-1';prediction_id=$prediction.prediction_id;method_version='UNAUTHORIZED'
        assessed_at='2026-07-25T00:00:00Z';probability_calibration='NOT_ASSESSED';decision_calibration='NOT_ASSESSED'
        ranking_calibration='NOT_ASSESSED';process_calibration='NOT_ASSESSED';stage='CALIBRATED'
    }
    Assert-Throws {& $writer -Log calibration_assessments -JsonPath (Write-Case 'assessment.json' $assessment) -LogDirectory $temp} 'separately authorized future calibration process'

    $mutableEvidence=Join-Path $temp 'mutable-evidence.txt'
    'version one'|Set-Content $mutableEvidence
    $firstHash=(Get-FileHash $mutableEvidence).Hash
    'version two'|Set-Content $mutableEvidence
    Assert-True ((Get-FileHash $mutableEvidence).Hash -ne $firstHash) 'Evidence mutation limitation was not demonstrated'

    "PASS: temporal evidence and outcome linkage integrity ($checks direct checks; evidence immutability remains unenforced)"
}finally{
    Remove-Item -LiteralPath $temp -Recurse -Force -ErrorAction SilentlyContinue
}
