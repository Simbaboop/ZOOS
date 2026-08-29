$ErrorActionPreference='Stop'
$root=Split-Path $PSScriptRoot
$writer=Join-Path $PSScriptRoot 'Add-CalibrationRecord.ps1'
$temp=Join-Path ([System.IO.Path]::GetTempPath()) "zoos-p01c-$([guid]::NewGuid())"

function Assert-Throws([scriptblock]$Action,[string]$Pattern){
    try{& $Action;throw "Expected failure containing: $Pattern"}catch{
        if($_.Exception.Message -notmatch [regex]::Escape($Pattern)){throw}
    }
}
function Write-Fixture([string]$Name,[object]$Record){
    $path=Join-Path $temp $Name
    $Record|ConvertTo-Json -Depth 10|Set-Content -LiteralPath $path -Encoding utf8
    $path
}

try{
    New-Item -ItemType Directory -Path $temp|Out-Null
    foreach($name in @('predictions.csv','outcomes.csv','evidence_quality.csv','calibration_assessments.csv','run_calibration_links.csv')){
        Get-Content -LiteralPath (Join-Path $root "logs\$name") -First 1|Set-Content -LiteralPath (Join-Path $temp $name)
    }

    $legacy=Get-Content (Join-Path $root 'fixtures\valid_legacy_prediction.json') -Raw|ConvertFrom-Json
    $legacy.claim='Evidence is described as strong'
    $legacy.prediction='The author uses high-confidence language about the event'
    $legacyPath=Write-Fixture 'legacy.json' $legacy
    & $writer -Log predictions -JsonPath $legacyPath -LogDirectory $temp|Out-Null
    $legacyPersisted=@(Import-Csv (Join-Path $temp 'predictions.csv'))[0]
    foreach($field in @('resolution_criterion','resolution_due_at','elicited_probability_bucket','probability_visibility','evidence_snapshot_ref','followup_eligibility')){
        if($legacyPersisted.$field -ne ''){throw "Missing probe field was inferred or fabricated: $field"}
    }

    $nullProbe=Get-Content (Join-Path $root 'fixtures\valid_missing_probe_prediction.json') -Raw|ConvertFrom-Json
    $nullPath=Write-Fixture 'null-probe.json' $nullProbe
    & $writer -Log predictions -JsonPath $nullPath -LogDirectory $temp|Out-Null
    $nullPersisted=@(Import-Csv (Join-Path $temp 'predictions.csv'))[1]
    foreach($field in @('resolution_criterion','resolution_due_at','elicited_probability_bucket','probability_visibility','evidence_snapshot_ref','followup_eligibility')){
        if($nullPersisted.$field -ne ''){throw "Null probe field became an observation: $field"}
    }

    $complete=Get-Content (Join-Path $root 'fixtures\valid_prediction.json') -Raw|ConvertFrom-Json
    $completePath=Write-Fixture 'complete.json' $complete
    & $writer -Log predictions -JsonPath $completePath -LogDirectory $temp|Out-Null
    $completePersisted=@(Import-Csv (Join-Path $temp 'predictions.csv'))[2]
    foreach($field in @('resolution_criterion','resolution_due_at','elicited_probability_bucket','probability_visibility','evidence_snapshot_ref','followup_eligibility')){
        if($completePersisted.$field -cne [string]$complete.$field){throw "Observed probe field changed during persistence: $field"}
    }

    $partialPath=Join-Path $root 'fixtures\invalid_partial_probe_prediction.json'
    Assert-Throws {& $writer -Log predictions -JsonPath $partialPath -LogDirectory $temp} 'CalibrationProbe must be entirely observed or entirely missing'

    $calibratedPath=Join-Path $root 'fixtures\invalid_calibrated_probe_prediction.json'
    Assert-Throws {& $writer -Log predictions -JsonPath $calibratedPath -LogDirectory $temp} 'must remain UNCALIBRATED'

    $contaminated=$legacy.PSObject.Copy()
    $contaminated.prediction_id='FIXTURE-CONTAMINATED-P-001'
    $contaminated|Add-Member -NotePropertyName outcome -NotePropertyValue 'YES'
    $contaminatedPath=Write-Fixture 'contaminated.json' $contaminated
    Assert-Throws {& $writer -Log predictions -JsonPath $contaminatedPath -LogDirectory $temp} 'Unexpected field for predictions record: outcome'

    $rewrite=$complete.PSObject.Copy()
    $rewrite.elicited_probability_bucket='GT_90'
    $rewritePath=Write-Fixture 'rewrite.json' $rewrite
    Assert-Throws {& $writer -Log predictions -JsonPath $rewritePath -LogDirectory $temp} 'Duplicate prediction_id append refused'

    $correction=$legacy.PSObject.Copy()
    $correction.prediction_id='FIXTURE-CORRECTION-P-001'
    $correction|Add-Member -NotePropertyName corrected_at -NotePropertyValue '2026-09-02T00:00:00Z'
    $correctionPath=Write-Fixture 'correction.json' $correction
    Assert-Throws {& $writer -Log predictions -JsonPath $correctionPath -LogDirectory $temp} 'Unexpected field for predictions record: corrected_at'

    $predictionHashBefore=(Get-FileHash (Join-Path $temp 'predictions.csv')).Hash
    if(@(Import-Csv (Join-Path $temp 'outcomes.csv')).Count -ne 0){throw 'Unresolved predictions acquired outcome state'}
    $evidence=[ordered]@{
        quality_id='FIXTURE-Q-001';evidence_id='E-LATER-001';assessed_at='2026-09-01T00:00:30Z'
        provenance='FIXTURE';freshness='CURRENT';independence='INDEPENDENT';directness='DIRECT'
        methodological_quality='NOT_ASSESSED';limitations='Synthetic persistence fixture'
    }
    $evidencePath=Write-Fixture 'evidence.json' $evidence
    & $writer -Log evidence_quality -JsonPath $evidencePath -LogDirectory $temp|Out-Null
    $outcome=[ordered]@{
        outcome_id='FIXTURE-O-001';prediction_id=$legacy.prediction_id;event_occurred_at='2026-08-31T23:00:00Z'
        observed_at='2026-09-01T00:00:00Z';recorded_at='2026-09-01T00:01:00Z'
        observation='Contradictory later evidence observed';resolved_status='OBSERVED_UNADJUDICATED';evidence_ids='E-LATER-001'
    }
    $outcomePath=Write-Fixture 'outcome.json' $outcome
    & $writer -Log outcomes -JsonPath $outcomePath -LogDirectory $temp|Out-Null
    if((Get-FileHash (Join-Path $temp 'predictions.csv')).Hash -ne $predictionHashBefore){
        throw 'Later outcome mutated the original prediction log'
    }

    $unknown=$outcome|ConvertTo-Json|ConvertFrom-Json
    $unknown.outcome_id='FIXTURE-O-UNKNOWN';$unknown.prediction_id='UNKNOWN-PREDICTION'
    $unknownPath=Write-Fixture 'unknown-outcome.json' $unknown
    Assert-Throws {& $writer -Log outcomes -JsonPath $unknownPath -LogDirectory $temp} 'Unknown prediction link'

    if(@(Import-Csv (Join-Path $temp 'outcomes.csv')).Count -ne 1){throw 'Rejected or unresolved outcomes changed persisted outcome count'}
    'PASS: prospective prediction formation and persistence integrity (13 adversarial cases)'
}finally{
    Remove-Item -LiteralPath $temp -Recurse -Force -ErrorAction SilentlyContinue
}
