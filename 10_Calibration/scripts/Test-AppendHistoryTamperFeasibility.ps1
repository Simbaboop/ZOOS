$ErrorActionPreference='Stop'
$root=Split-Path $PSScriptRoot
$writer=Join-Path $PSScriptRoot 'Add-CalibrationRecord.ps1'
$reader=Join-Path $PSScriptRoot 'Get-CalibrationHistory.ps1'
$temp=Join-Path ([IO.Path]::GetTempPath()) "zoos-p01g-r1-$([guid]::NewGuid())"
$checks=0

function Assert-True([bool]$Condition,[string]$Message){$script:checks++;if(-not $Condition){throw $Message}}
function Write-Json([string]$Directory,[string]$Name,[object]$Value){$path=Join-Path $Directory $Name;$Value|ConvertTo-Json -Depth 10|Set-Content -LiteralPath $path -Encoding utf8;$path}
function Set-Rows([string]$Directory,[string]$Name,[object[]]$Rows){$Rows|Export-Csv -LiteralPath (Join-Path $Directory "$Name.csv") -NoTypeInformation}
function Read-Rows([string]$Directory,[string]$Name){@((Import-Csv -LiteralPath (Join-Path $Directory "$Name.csv")))}
function Invoke-History([string]$Directory,[string]$PredictionId='P-1'){& $reader -PredictionId $PredictionId -LogDirectory $Directory}
function Copy-Fixture([string]$Name){
    $destination=Join-Path $temp $Name;New-Item -ItemType Directory -Path $destination|Out-Null
    foreach($item in Get-ChildItem -LiteralPath $script:pristine -Force){Copy-Item -LiteralPath $item.FullName -Destination $destination -Recurse}
    $evidence=Read-Rows $destination evidence_quality
    foreach($row in $evidence){if($row.source_ref){$row.source_ref=Join-Path $destination 'source.txt'}}
    Set-Rows $destination evidence_quality $evidence
    & git -C $destination init -q
    & git -C $destination -c core.autocrlf=false add .
    & git -C $destination -c core.autocrlf=false -c user.name=ZOOS -c user.email=zoos@example.invalid commit -q -m baseline
    if($LASTEXITCODE){throw "Unable to establish repository baseline for $Name"}
    $destination
}
function Test-GitDirty([string]$Directory){-not [string]::IsNullOrWhiteSpace([string](& git -C $Directory status --porcelain))}
function Get-Classes([bool]$Historical,[bool]$Git,[bool]$TrustedOnly){
    $classes=[Collections.Generic.List[string]]::new()
    if($Historical){$classes.Add('DETECTED BY HISTORICAL RECONSTRUCTION')}
    if($Git){$classes.Add('DETECTED BY GIT/REPOSITORY STATE')}
    if($TrustedOnly){$classes.Add('DETECTED ONLY AGAINST TRUSTED BASELINE')}
    if(-not $classes.Count){$classes.Add('NOT DETECTABLE WITH CURRENT CONTROLS')}
    @($classes)
}
function Record-Case([int]$Id,[string]$Name,[string]$Directory,[bool]$Historical,[bool]$CommitTamper=$false){
    $gitDirty=Test-GitDirty $Directory
    $changed=$gitDirty
    if($CommitTamper){
        & git -C $Directory -c core.autocrlf=false add .;& git -C $Directory -c core.autocrlf=false -c user.name=ZOOS -c user.email=zoos@example.invalid commit -q -m tamper
        if($LASTEXITCODE){throw "Unable to commit tamper fixture: $Name"}
        $gitDirty=Test-GitDirty $Directory
        & git -C $Directory diff --quiet HEAD~1 HEAD
        $changed=$LASTEXITCODE -eq 1
    }
    $trustedOnly=$changed -and -not $Historical -and -not $gitDirty
    $classes=Get-Classes $Historical $gitDirty $trustedOnly
    Assert-True $changed "Tamper case did not change accepted bytes: $Name"
    if($CommitTamper){Assert-True (-not $gitDirty) "Committed tamper left a dirty working tree: $Name";Assert-True ($trustedOnly) "Committed coherent tamper was not bounded by trusted baseline: $Name"}
    $script:results.Add([pscustomobject][ordered]@{id=$Id;name=$Name;classes=$classes})
}

try{
    New-Item -ItemType Directory -Path $temp|Out-Null
    $pristine=Join-Path $temp 'pristine';New-Item -ItemType Directory -Path $pristine|Out-Null
    foreach($name in @('predictions.csv','outcomes.csv','evidence_quality.csv','calibration_assessments.csv','run_calibration_links.csv','record_corrections.csv')){
        Get-Content -LiteralPath (Join-Path $root "logs\$name") -First 1|Set-Content -LiteralPath (Join-Path $pristine $name)
    }
    function Add-Record([string]$Log,[string]$Name,[object]$Record){& $writer -Log $Log -JsonPath (Write-Json $pristine $Name $Record) -LogDirectory $pristine|Out-Null;Remove-Item -LiteralPath (Join-Path $pristine $Name)}
    function New-Prediction([string]$Id){[ordered]@{prediction_id=$Id;run_id="R-$Id";claim="Claim $Id";prediction="Prediction $Id";prediction_date='2026-07-24';resolution_event="Resolve $Id";confidence_stage='UNCALIBRATED';status='OPEN'}}
    function New-Outcome([string]$Id,[string]$Prediction,[string]$Conclusion,[string]$Relation='INDEPENDENT',[string]$Related='',[string]$Reason=''){
        $row=[ordered]@{outcome_id=$Id;prediction_id=$Prediction;event_occurred_at='2026-07-24T10:00:00Z';observed_at='2026-07-24T12:00:00Z';recorded_at='2026-07-24T12:10:00Z';observation="Observation $Id";resolved_status='ADJUDICATED';evidence_ids='E-1';outcome=$Conclusion;adjudicated_at='2026-07-24T12:09:00Z';adjudication_relation=$Relation}
        if($Related){$row.related_outcome_id=$Related};if($Reason){$row.revision_reason=$Reason};$row
    }
    foreach($id in @('P-1','P-2','P-FAB')){Add-Record predictions "$id.json" (New-Prediction $id)}
    $source=Join-Path $pristine 'source.txt';[IO.File]::WriteAllText($source,"accepted evidence`n",[Text.UTF8Encoding]::new($false));$digest=(Get-FileHash -LiteralPath $source -Algorithm SHA256).Hash
    Add-Record evidence_quality 'evidence.json' ([ordered]@{quality_id='Q-1';evidence_id='E-1';source_ref=$source;content_sha256=$digest;assessed_at='2026-07-24T12:00:00Z';provenance='FIXTURE';freshness='CURRENT';independence='INDEPENDENT';directness='DIRECT';methodological_quality='NOT_ASSESSED';limitations='original'})
    Add-Record outcomes 'a.json' (New-Outcome 'A' 'P-1' 'YES')
    Add-Record outcomes 'b.json' (New-Outcome 'B' 'P-1' 'NO' 'SUPERSEDES' 'A' 'review')
    Add-Record outcomes 'p2.json' (New-Outcome 'P2-A' 'P-2' 'YES')
    Add-Record outcomes 'u.json' (New-Outcome 'U' 'P-FAB' 'YES')
    Add-Record record_corrections 'correction.json' ([ordered]@{correction_id='COR-1';target_log='evidence_quality';target_record_id='Q-1';field_name='limitations';original_value='original';corrected_value='corrected';corrected_at='2026-07-25T00:00:00Z';reason='typo';actor_ref='ACTOR';correction_kind='ADMINISTRATIVE';status='RECORDED'})
    $results=[Collections.Generic.List[object]]::new()

    $case=Copy-Fixture '01-modified-prediction';$rows=Read-Rows $case predictions;($rows|Where-Object prediction_id -eq 'P-1').prediction='Rewritten prediction';Set-Rows $case predictions $rows;Record-Case 1 'Modification of an existing prediction' $case $false
    $case=Copy-Fixture '02-deleted-prediction';$rows=@(Read-Rows $case predictions|Where-Object prediction_id -ne 'P-1');Set-Rows $case predictions $rows;$history=Invoke-History $case;Record-Case 2 'Deletion of a referenced prediction' $case ($history.reconstruction_status -eq 'INVALID')
    $case=Copy-Fixture '03-fabricated-prediction';$rows=Read-Rows $case predictions;$fabricated=$rows[0].PSObject.Copy();$fabricated.prediction_id='P-NEW';$fabricated.run_id='R-NEW';$fabricated.prediction='Fabricated';Set-Rows $case predictions @($rows+$fabricated);Record-Case 3 'Insertion of a fabricated but internally valid prediction' $case $false
    $case=Copy-Fixture '04-modified-outcome';$rows=Read-Rows $case outcomes;($rows|Where-Object outcome_id -eq 'B').outcome='YES';Set-Rows $case outcomes $rows;$history=Invoke-History $case;Record-Case 4 'Modification of an internally valid outcome' $case ($history.reconstruction_status -eq 'INVALID')
    $case=Copy-Fixture '05-deleted-referenced-outcome';$rows=@(Read-Rows $case outcomes|Where-Object outcome_id -ne 'A');Set-Rows $case outcomes $rows;$history=Invoke-History $case;Record-Case 5 'Deletion of a referenced outcome' $case ($history.reconstruction_status -eq 'INVALID')
    $case=Copy-Fixture '06-deleted-unreferenced-outcome';$rows=@(Read-Rows $case outcomes|Where-Object outcome_id -ne 'U');Set-Rows $case outcomes $rows;$history=Invoke-History $case;Record-Case 6 'Deletion of an unreferenced outcome' $case ($history.reconstruction_status -eq 'INVALID')
    $case=Copy-Fixture '07-replaced-evidence';[IO.File]::WriteAllText((Join-Path $case 'source.txt'),"replacement evidence`n",[Text.UTF8Encoding]::new($false));$history=Invoke-History $case;$mismatch=@($history.evidence|Where-Object identity_state -eq 'CURRENT_CONTENT_MISMATCH').Count -eq 1;Record-Case 7 'Replacement of evidence content' $case $mismatch
    $case=Copy-Fixture '08-modified-evidence-hash';$rows=Read-Rows $case evidence_quality;($rows|Where-Object evidence_id -eq 'E-1').content_sha256=('0'*64);Set-Rows $case evidence_quality $rows;$history=Invoke-History $case;$mismatch=@($history.evidence|Where-Object identity_state -eq 'CURRENT_CONTENT_MISMATCH').Count -eq 1;Record-Case 8 'Modification of evidence hash metadata' $case $mismatch
    $case=Copy-Fixture '09-cross-prediction';$rows=Read-Rows $case outcomes;($rows|Where-Object outcome_id -eq 'B').related_outcome_id='P2-A';Set-Rows $case outcomes $rows;$history=Invoke-History $case;Record-Case 9 'Cross-prediction adjudication alteration' $case ('CROSS_PREDICTION_ADJUDICATION' -in @($history.integrity_errors.code))
    $case=Copy-Fixture '10-remove-supersession';$rows=@(Read-Rows $case outcomes|Where-Object outcome_id -ne 'B');Set-Rows $case outcomes $rows;$history=Invoke-History $case;Record-Case 10 'Coherent removal of supersession' $case ($history.reconstruction_status -eq 'INVALID')
    $case=Copy-Fixture '11-modified-correction';$rows=Read-Rows $case record_corrections;$rows[0].corrected_value='different correction';$rows[0].reason='different administrative reason';Set-Rows $case record_corrections $rows;$history=Invoke-History $case;Record-Case 11 'Coherent modification of administrative correction values' $case ($history.reconstruction_status -eq 'INVALID')
    $case=Copy-Fixture '12-correction-original-mismatch';$rows=Read-Rows $case record_corrections;$rows[0].original_value='wrong';Set-Rows $case record_corrections $rows;$history=Invoke-History $case;Record-Case 12 'Correction original-value mismatch' $case ('CORRECTION_ORIGINAL_MISMATCH' -in @($history.integrity_errors.code))
    $case=Copy-Fixture '13-coherent-multirow';$rows=Read-Rows $case predictions;($rows|Where-Object prediction_id -eq 'P-1').prediction='Coherent rewrite';Set-Rows $case predictions $rows;$rows=Read-Rows $case outcomes;foreach($row in @($rows|Where-Object prediction_id -eq 'P-1')){$row.observation='Coherent rewritten observation'};Set-Rows $case outcomes $rows;$history=Invoke-History $case;Record-Case 13 'Internally coherent multi-row tampering' $case ($history.reconstruction_status -eq 'INVALID')
    $case=Copy-Fixture '14-coherent-reordered';$rows=Read-Rows $case predictions;($rows|Where-Object prediction_id -eq 'P-1').prediction='Coherent reordered rewrite';Set-Rows $case predictions @($rows[($rows.Count-1)..0]);$rows=Read-Rows $case outcomes;foreach($row in @($rows|Where-Object prediction_id -eq 'P-1')){$row.observation='Coherent reordered observation'};Set-Rows $case outcomes @($rows[($rows.Count-1)..0]);$history=Invoke-History $case;Record-Case 14 'Coherent tampering plus CSV-row reordering' $case ($history.reconstruction_status -eq 'INVALID')
    $case=Copy-Fixture '15-evidence-and-hash-commit';$evidencePath=Join-Path $case 'source.txt';[IO.File]::WriteAllText($evidencePath,"coherently replaced evidence`n",[Text.UTF8Encoding]::new($false));$rows=Read-Rows $case evidence_quality;($rows|Where-Object evidence_id -eq 'E-1').content_sha256=(Get-FileHash -LiteralPath $evidencePath -Algorithm SHA256).Hash;Set-Rows $case evidence_quality $rows;$history=Invoke-History $case;Assert-True (@($history.evidence|Where-Object identity_state -eq 'VERIFIED_CURRENT_MATCH').Count -eq 1) 'Coherent evidence/hash replacement did not remain internally valid';Record-Case 15 'Evidence-content and matching-hash modification followed by commit' $case $false $true

    Assert-True ($results.Count -eq 15) 'Required tamper matrix is incomplete'
    foreach($result in $results){"CASE $($result.id): $($result.name) => $($result.classes -join ' + ')"}
    'VERDICT: NO NEW INTEGRITY ARCHITECTURE JUSTIFIED'
    "PASS: append-history tamper feasibility reproduction ($checks assertions; 15 tamper classes)"
}finally{Remove-Item -LiteralPath $temp -Recurse -Force -ErrorAction SilentlyContinue}
