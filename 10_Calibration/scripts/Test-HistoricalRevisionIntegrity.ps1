$ErrorActionPreference='Stop'
$root=Split-Path $PSScriptRoot
$writer=Join-Path $PSScriptRoot 'Add-CalibrationRecord.ps1'
$temp=Join-Path ([IO.Path]::GetTempPath()) "zoos-p01e-$([guid]::NewGuid())"
$checks=0
function Assert-True([bool]$Condition,[string]$Message){$script:checks++;if(-not $Condition){throw $Message}}
function Assert-Throws([scriptblock]$Action,[string]$Pattern){$script:checks++;try{& $Action|Out-Null;throw "Expected: $Pattern"}catch{if($_.Exception.Message -notmatch [regex]::Escape($Pattern)){throw}}}
function Write-Case([string]$Name,[object]$Record){$path=Join-Path $temp $Name;$Record|ConvertTo-Json -Depth 10|Set-Content $path -Encoding utf8;$path}
function Copy-Record([object]$Record){$Record|ConvertTo-Json -Depth 10|ConvertFrom-Json}
try{
    New-Item -ItemType Directory $temp|Out-Null
    foreach($name in @('predictions.csv','outcomes.csv','evidence_quality.csv','calibration_assessments.csv','run_calibration_links.csv','record_corrections.csv')){
        Get-Content (Join-Path $root "logs\$name") -First 1|Set-Content (Join-Path $temp $name)
    }
    $prediction=Get-Content (Join-Path $root 'fixtures\valid_legacy_prediction.json') -Raw|ConvertFrom-Json
    & $writer -Log predictions -JsonPath (Write-Case 'prediction.json' $prediction) -LogDirectory $temp|Out-Null

    $source=Join-Path $temp 'evidence.txt';'original evidence'|Set-Content $source
    $digest=(Get-FileHash $source -Algorithm SHA256).Hash
    $evidence=[ordered]@{quality_id='E-Q-1';evidence_id='E-1';source_ref=$source;content_sha256=$digest;assessed_at='2026-07-24T12:00:00Z';provenance='FIXTURE';freshness='CURRENT';independence='INDEPENDENT';directness='DIRECT';methodological_quality='NOT_ASSESSED';limitations='original note'}
    & $writer -Log evidence_quality -JsonPath (Write-Case 'evidence.json' $evidence) -LogDirectory $temp|Out-Null
    'altered evidence'|Set-Content $source
    $substitute=Copy-Record $evidence;$substitute.quality_id='E-Q-2';$substitute.evidence_id='E-2'
    Assert-Throws {& $writer -Log evidence_quality -JsonPath (Write-Case 'substitute.json' $substitute) -LogDirectory $temp} 'Evidence content identity mismatch'
    $sameIdentity=Copy-Record $evidence;$sameIdentity.quality_id='E-Q-3'
    Assert-Throws {& $writer -Log evidence_quality -JsonPath (Write-Case 'same-id.json' $sameIdentity) -LogDirectory $temp} 'Duplicate evidence_id append refused'
    Assert-True (@(Import-Csv (Join-Path $temp 'evidence_quality.csv')).Count -eq 1) 'Evidence history changed after substitution attempts'

    $observed=[ordered]@{outcome_id='O-OBS';prediction_id=$prediction.prediction_id;event_occurred_at='2026-07-24T10:00:00Z';observed_at='2026-07-24T12:00:00Z';recorded_at='2026-07-24T12:05:00Z';observation='Observed event';resolved_status='OBSERVED_UNADJUDICATED';evidence_ids='E-1'}
    & $writer -Log outcomes -JsonPath (Write-Case 'observed.json' $observed) -LogDirectory $temp|Out-Null
    $a=Copy-Record $observed;$a.outcome_id='O-A';$a.resolved_status='ADJUDICATED';$a.recorded_at='2026-07-24T12:10:00Z';$a|Add-Member adjudicated_at '2026-07-24T12:09:00Z';$a|Add-Member outcome 'YES';$a|Add-Member adjudication_relation 'INDEPENDENT'
    & $writer -Log outcomes -JsonPath (Write-Case 'a.json' $a) -LogDirectory $temp|Out-Null
    $duplicate=Copy-Record $a;$duplicate.outcome_id='O-A-DUP'
    Assert-Throws {& $writer -Log outcomes -JsonPath (Write-Case 'duplicate.json' $duplicate) -LogDirectory $temp} 'Duplicate independent adjudication conclusion refused'
    $conflict=Copy-Record $a;$conflict.outcome_id='O-B';$conflict.outcome='NO';$conflict.recorded_at='2026-07-24T12:12:00Z';$conflict.adjudicated_at='2026-07-24T12:11:00Z'
    & $writer -Log outcomes -JsonPath (Write-Case 'conflict.json' $conflict) -LogDirectory $temp|Out-Null
    Assert-True (@(Import-Csv (Join-Path $temp 'outcomes.csv')|Where-Object {$_.adjudication_relation -eq 'INDEPENDENT'}).Count -eq 2) 'Independent conflicting adjudication was not preserved as plurality'

    $unlinked=Copy-Record $a;$unlinked.outcome_id='O-UNLINKED';$unlinked.adjudication_relation='SUPERSEDES'
    Assert-Throws {& $writer -Log outcomes -JsonPath (Write-Case 'unlinked.json' $unlinked) -LogDirectory $temp} 'requires related_outcome_id and revision_reason'
    $supersede=Copy-Record $a;$supersede.outcome_id='O-C';$supersede.adjudication_relation='SUPERSEDES';$supersede.recorded_at='2026-07-24T12:14:00Z';$supersede.adjudicated_at='2026-07-24T12:13:00Z';$supersede|Add-Member related_outcome_id 'O-A';$supersede|Add-Member revision_reason 'New review supersedes O-A'
    & $writer -Log outcomes -JsonPath (Write-Case 'supersede.json' $supersede) -LogDirectory $temp|Out-Null
    $withdraw=Copy-Record $conflict;$withdraw.outcome_id='O-D';$withdraw.adjudication_relation='WITHDRAWS';$withdraw.recorded_at='2026-07-24T12:16:00Z';$withdraw.adjudicated_at='2026-07-24T12:15:00Z';$withdraw.outcome=$null;$withdraw|Add-Member related_outcome_id 'O-B';$withdraw|Add-Member revision_reason 'Adjudicator withdrew O-B'
    & $writer -Log outcomes -JsonPath (Write-Case 'withdraw.json' $withdraw) -LogDirectory $temp|Out-Null
    $cycle=Copy-Record $supersede;$cycle.outcome_id='O-CYCLE';$cycle.related_outcome_id='O-CYCLE'
    Assert-Throws {& $writer -Log outcomes -JsonPath (Write-Case 'cycle.json' $cycle) -LogDirectory $temp} 'requires an existing related adjudication'
    Assert-True (@(Import-Csv (Join-Path $temp 'outcomes.csv')|Where-Object {$_.outcome_id -eq 'O-A'}).Count -eq 1) 'Prior adjudication was erased by revision'

    $correction=[ordered]@{correction_id='C-1';target_log='evidence_quality';target_record_id='E-Q-1';field_name='limitations';original_value='original note';corrected_value='corrected note';corrected_at='2026-07-25T00:00:00Z';reason='clerical typo';actor_ref='FIXTURE-ACTOR';correction_kind='ADMINISTRATIVE';status='RECORDED'}
    & $writer -Log record_corrections -JsonPath (Write-Case 'correction.json' $correction) -LogDirectory $temp|Out-Null
    Assert-True (@(Import-Csv (Join-Path $temp 'evidence_quality.csv'))[0].limitations -eq 'original note') 'Administrative correction rewrote original record'
    $substantive=Copy-Record $correction;$substantive.correction_id='C-2';$substantive.field_name='source_ref';$substantive.original_value=$source;$substantive.corrected_value='other-source'
    Assert-Throws {& $writer -Log record_corrections -JsonPath (Write-Case 'substantive.json' $substantive) -LogDirectory $temp} 'not eligible for administrative correction'
    $noReason=Copy-Record $correction;$noReason.correction_id='C-3';$noReason.reason=''
    Assert-Throws {& $writer -Log record_corrections -JsonPath (Write-Case 'no-reason.json' $noReason) -LogDirectory $temp} 'Missing field: reason'
    $badTime=Copy-Record $correction;$badTime.correction_id='C-BAD-TIME';$badTime.corrected_at='not-a-time'
    Assert-Throws {& $writer -Log record_corrections -JsonPath (Write-Case 'bad-time.json' $badTime) -LogDirectory $temp} 'Invalid administrative correction timestamp'
    $noTarget=Copy-Record $correction;$noTarget.correction_id='C-4';$noTarget.target_record_id='MISSING'
    Assert-Throws {& $writer -Log record_corrections -JsonPath (Write-Case 'no-target.json' $noTarget) -LogDirectory $temp} 'target record not found'
    $predictionChange=Copy-Record $correction;$predictionChange.correction_id='C-5';$predictionChange.target_log='predictions';$predictionChange.target_record_id=$prediction.prediction_id;$predictionChange.field_name='evidence_snapshot_ref';$predictionChange.original_value='old';$predictionChange.corrected_value='new'
    Assert-Throws {& $writer -Log record_corrections -JsonPath (Write-Case 'prediction-change.json' $predictionChange) -LogDirectory $temp} 'not eligible for administrative correction'

    $assessment=[ordered]@{assessment_id='A-1';prediction_id=$prediction.prediction_id;method_version='UNAUTHORIZED';assessed_at='2026-07-25T00:00:00Z';probability_calibration='NOT_ASSESSED';decision_calibration='NOT_ASSESSED';ranking_calibration='NOT_ASSESSED';process_calibration='NOT_ASSESSED';stage='CALIBRATED'}
    Assert-Throws {& $writer -Log calibration_assessments -JsonPath (Write-Case 'assessment.json' $assessment) -LogDirectory $temp} 'separately authorized future calibration process'
    "PASS: evidence identity and historical revision integrity ($checks direct checks; direct CSV rewrite remains unenforced)"
}finally{Remove-Item $temp -Recurse -Force -ErrorAction SilentlyContinue}
