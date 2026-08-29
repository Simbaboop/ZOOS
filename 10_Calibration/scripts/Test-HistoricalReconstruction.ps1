$ErrorActionPreference='Stop'
$root=Split-Path $PSScriptRoot
$writer=Join-Path $PSScriptRoot 'Add-CalibrationRecord.ps1'
$reader=Join-Path $PSScriptRoot 'Get-CalibrationHistory.ps1'
$temp=Join-Path ([IO.Path]::GetTempPath()) "zoos-p01f-$([guid]::NewGuid())"
$checks=0
function Assert-True([bool]$Condition,[string]$Message){$script:checks++;if(-not $Condition){throw $Message}}
function Write-Case([string]$Name,[object]$Record){$path=Join-Path $temp $Name;$Record|ConvertTo-Json -Depth 10|Set-Content $path -Encoding utf8;$path}
function Copy-Record([object]$Record){$Record|ConvertTo-Json -Depth 10|ConvertFrom-Json}
function Invoke-History([string]$Id,[string]$Directory=$temp){& $reader -PredictionId $Id -LogDirectory $Directory}
function Add-Record([string]$Log,[string]$Name,[object]$Record){& $writer -Log $Log -JsonPath (Write-Case $Name $Record) -LogDirectory $temp|Out-Null}
function Copy-History([string]$Name){
    $path=Join-Path $temp $Name;New-Item -ItemType Directory $path|Out-Null
    foreach($file in Get-ChildItem $temp -Filter '*.csv') {Copy-Item $file.FullName $path}
    $path
}
function Set-Rows([string]$Directory,[string]$Name,[object[]]$Rows){$Rows|Export-Csv (Join-Path $Directory "$Name.csv") -NoTypeInformation}
try{
    New-Item -ItemType Directory $temp|Out-Null
    foreach($name in @('predictions.csv','outcomes.csv','evidence_quality.csv','calibration_assessments.csv','run_calibration_links.csv','record_corrections.csv')){Get-Content (Join-Path $root "logs\$name") -First 1|Set-Content (Join-Path $temp $name)}

    foreach($id in 'P-1','P-2','P-CLEAN','P-EVID','P-SINGLE','P-WITH'){
        $fixture=if($id -eq 'P-EVID'){'valid_prediction.json'}else{'valid_legacy_prediction.json'}
        $p=Get-Content (Join-Path $root "fixtures\$fixture") -Raw|ConvertFrom-Json;$p.prediction_id=$id;$p.run_id="R-$id";Add-Record predictions "$id.json" $p
    }
    $source=Join-Path $temp 'source.txt';'evidence current'|Set-Content $source;$digest=(Get-FileHash $source).Hash
    $e1=[ordered]@{quality_id='Q-1';evidence_id='E-1';source_ref=$source;content_sha256=$digest;assessed_at='2026-07-24T12:00:00Z';provenance='FIXTURE';freshness='CURRENT';independence='INDEPENDENT';directness='DIRECT';methodological_quality='NOT_ASSESSED';limitations='orig'};Add-Record evidence_quality 'e1.json' $e1
    $legacy=[ordered]@{quality_id='Q-LEGACY';evidence_id='E-LEGACY';assessed_at='2026-07-24T12:00:00Z';provenance='FIXTURE';freshness='CURRENT';independence='UNKNOWN';directness='INDIRECT';methodological_quality='NOT_ASSESSED';limitations='legacy'};Add-Record evidence_quality 'legacy.json' $legacy
    $unavailable=Copy-Record $e1;$unavailable.quality_id='Q-U';$unavailable.evidence_id='E-U';$unavailable.source_ref=(Join-Path $temp 'missing.txt');Add-Record evidence_quality 'unavailable.json' $unavailable

    function New-Outcome([string]$Id,[string]$Prediction,[string]$Conclusion,[string]$Relation='INDEPENDENT',[string]$Related='',[string]$Reason=''){
        $o=[ordered]@{outcome_id=$Id;prediction_id=$Prediction;event_occurred_at='2026-07-24T10:00:00Z';observed_at='2026-07-24T12:00:00Z';recorded_at='2026-07-24T12:10:00Z';observation="Observation $Id";resolved_status='ADJUDICATED';evidence_ids='E-1';outcome=$Conclusion;adjudicated_at='2026-07-24T12:09:00Z';adjudication_relation=$Relation}
        if($Related){$o.related_outcome_id=$Related};if($Reason){$o.revision_reason=$Reason};$o
    }
    $obs=[ordered]@{outcome_id='OBS-1';prediction_id='P-1';event_occurred_at='2026-07-24T10:00:00Z';observed_at='2026-07-24T12:00:00Z';recorded_at='2026-07-24T12:05:00Z';observation='Observed only';resolved_status='OBSERVED_UNADJUDICATED';evidence_ids='E-1;E-U;E-LEGACY'};Add-Record outcomes 'obs.json' $obs
    Add-Record outcomes 'a.json' (New-Outcome 'A' 'P-1' 'YES')
    Add-Record outcomes 'b.json' (New-Outcome 'B' 'P-1' 'NO')
    Add-Record outcomes 'c.json' (New-Outcome 'C' 'P-1' 'YES' 'SUPERSEDES' 'A' 'review')
    Add-Record outcomes 'e.json' (New-Outcome 'E' 'P-1' 'YES' 'SUPERSEDES' 'C' 'second review')
    $withdraw=New-Outcome 'D' 'P-1' $null 'WITHDRAWS' 'B' 'withdrawn';Add-Record outcomes 'd.json' $withdraw
    Add-Record outcomes 'p2a.json' (New-Outcome 'P2-A' 'P-2' 'YES')
    Add-Record outcomes 'p2b.json' (New-Outcome 'P2-B' 'P-2' 'NO')
    Add-Record outcomes 'single.json' (New-Outcome 'S-A' 'P-SINGLE' 'YES')
    Add-Record outcomes 'with-a.json' (New-Outcome 'W-A' 'P-WITH' 'YES')
    Add-Record outcomes 'with-b.json' (New-Outcome 'W-B' 'P-WITH' 'NO' 'SUPERSEDES' 'W-A' 'review')
    Add-Record outcomes 'with-c.json' (New-Outcome 'W-C' 'P-WITH' $null 'WITHDRAWS' 'W-B' 'withdrawn after review')

    $correction=[ordered]@{correction_id='COR-1';target_log='evidence_quality';target_record_id='Q-1';field_name='limitations';original_value='orig';corrected_value='corrected one';corrected_at='2026-07-25T00:00:00Z';reason='typo';actor_ref='ACTOR';correction_kind='ADMINISTRATIVE';status='RECORDED'};Add-Record record_corrections 'cor1.json' $correction
    $correction2=Copy-Record $correction;$correction2.correction_id='COR-2';$correction2.corrected_value='corrected two';$correction2.corrected_at='2026-07-25T00:01:00Z';Add-Record record_corrections 'cor2.json' $correction2

    $before=@{};foreach($file in Get-ChildItem $temp -Filter '*.csv'){$before[$file.Name]=(Get-FileHash $file.FullName).Hash}
    $p1=Invoke-History 'P-1';$p2=Invoke-History 'P-2';$clean=Invoke-History 'P-CLEAN';$evid=Invoke-History 'P-EVID';$single=Invoke-History 'P-SINGLE';$with=Invoke-History 'P-WITH'
    Assert-True ($p1.reconstruction_status -eq 'VALID') 'Valid history reconstructed invalid'
    Assert-True ($clean.observations.Count -eq 0 -and $clean.adjudications.Count -eq 0) 'Clean prediction acquired later history'
    Assert-True ($evid.original_prediction.evidence_snapshot_ref -and $evid.observations.Count -eq 0 -and $evid.adjudications.Count -eq 0) 'Prediction-time evidence snapshot without outcome was not preserved'
    Assert-True ($p1.observations.Count -eq 1) 'Observed-unadjudicated history missing'
    Assert-True ($single.structural_current_state -eq 'UNIQUE' -and $single.active_adjudication_ids -contains 'S-A') 'Single adjudication not reconstructed'
    Assert-True ($p1.active_adjudication_ids -contains 'E' -and $p1.active_adjudication_ids.Count -eq 1) 'Supersession/withdrawal active head incorrect'
    Assert-True (($p1.adjudications|Where-Object outcome_id -eq 'A').structural_state -eq 'SUPERSEDED') 'A not superseded'
    Assert-True (($p1.adjudications|Where-Object outcome_id -eq 'B').structural_state -eq 'WITHDRAWN') 'B not withdrawn'
    Assert-True (($p1.adjudications|Where-Object outcome_id -eq 'C').structural_state -eq 'SUPERSEDED') 'Multi-step supersession chain not reconstructed'
    Assert-True ($with.structural_current_state -eq 'NONE' -and (($with.adjudications|Where-Object outcome_id -eq 'W-B').structural_state -eq 'WITHDRAWN')) 'Withdrawal after supersession not reconstructed'
    Assert-True ($p2.structural_current_state -eq 'AMBIGUOUS' -and $p2.active_adjudication_ids.Count -eq 2) 'Conflicting independent heads not ambiguous'
    Assert-True ($p1.structural_state_has_no_epistemic_authority) 'Structural state acquired epistemic authority'
    Assert-True ($p1.correction_state -eq 'AMBIGUOUS' -and $p1.corrections.Count -eq 2) 'Conflicting corrections not preserved as ambiguous'
    Assert-True ($p1.corrections[0].original_value -eq 'orig') 'Correction hid original value'
    $singleCorrectionDir=Copy-History 'single-correction';$singleCorrectionRows=@(Import-Csv (Join-Path $singleCorrectionDir 'record_corrections.csv')|Where-Object correction_id -eq 'COR-1');Set-Rows $singleCorrectionDir record_corrections $singleCorrectionRows;$singleCorrection=Invoke-History 'P-1' $singleCorrectionDir
    Assert-True ($singleCorrection.correction_state -eq 'DETERMINATE' -and $singleCorrection.corrections.Count -eq 1 -and $singleCorrection.corrections[0].corrected_value -eq 'corrected one') 'Single administrative correction overlay not reconstructed'
    Assert-True (($p1.evidence|Where-Object evidence_id -eq 'E-1').identity_state -eq 'VERIFIED_CURRENT_MATCH') 'Matching evidence not verified'
    Assert-True (($p1.evidence|Where-Object evidence_id -eq 'E-U').identity_state -eq 'SOURCE_UNAVAILABLE') 'Unavailable source not surfaced'
    Assert-True (($p1.evidence|Where-Object evidence_id -eq 'E-LEGACY').identity_state -eq 'NO_CONTENT_IDENTITY') 'Legacy evidence not represented'
    foreach($file in Get-ChildItem $temp -Filter '*.csv'){Assert-True ((Get-FileHash $file.FullName).Hash -eq $before[$file.Name]) "Reader mutated $($file.Name)"}

    $canonical=$p1|ConvertTo-Json -Depth 20 -Compress
    Assert-True ((((Invoke-History 'P-1')|ConvertTo-Json -Depth 20 -Compress) -ceq $canonical)) 'Repeated reconstruction changed output'
    foreach($name in @('predictions','outcomes','evidence_quality','calibration_assessments','run_calibration_links','record_corrections')){$rows=@(Import-Csv (Join-Path $temp "$name.csv"));if($rows.Count){Set-Rows $temp $name @($rows[($rows.Count-1)..0])}}
    Assert-True (((Invoke-History 'P-1')|ConvertTo-Json -Depth 20 -Compress) -ceq $canonical) 'Row permutation changed relational reconstruction'

    'altered'|Set-Content $source
    Assert-True (((Invoke-History 'P-1').evidence|Where-Object evidence_id -eq 'E-1').identity_state -eq 'CURRENT_CONTENT_MISMATCH') 'Evidence mismatch not surfaced'

    $cases=@(
        @{name='duplicate-prediction';log='predictions';mutate={param($r)$r+@($r[0])};code='DUPLICATE_PREDICTION_ID'},
        @{name='duplicate-evidence';log='evidence_quality';mutate={param($r)$x=$r[0].PSObject.Copy();$x.quality_id='Q-DUP';$r+@($x)};code='DUPLICATE_EVIDENCE_ID'},
        @{name='duplicate-outcome';log='outcomes';mutate={param($r)$r+@($r[0])};code='DUPLICATE_OUTCOME_ID'},
        @{name='unknown-prediction';log='outcomes';mutate={param($r)$r[0].prediction_id='UNKNOWN';$r};code='UNKNOWN_PREDICTION_LINK'},
        @{name='broken-predecessor';log='outcomes';mutate={param($r)($r|Where-Object outcome_id -eq 'C').related_outcome_id='MISSING';$r};code='BROKEN_ADJUDICATION_PREDECESSOR'},
        @{name='cross-prediction';log='outcomes';mutate={param($r)($r|Where-Object outcome_id -eq 'C').related_outcome_id='P2-A';$r};code='CROSS_PREDICTION_ADJUDICATION'},
        @{name='invalid-predecessor';log='outcomes';mutate={param($r)($r|Where-Object outcome_id -eq 'C').related_outcome_id='OBS-1';$r};code='INVALID_ADJUDICATION_PREDECESSOR'},
        @{name='invalid-withdrawal-predecessor';log='outcomes';mutate={param($r)($r|Where-Object outcome_id -eq 'D').related_outcome_id='OBS-1';$r};code='INVALID_ADJUDICATION_PREDECESSOR'},
        @{name='adjudication-cycle';log='outcomes';mutate={param($r)($r|Where-Object outcome_id -eq 'C').related_outcome_id='E';$r};code='ADJUDICATION_CYCLE'},
        @{name='chronology';log='outcomes';mutate={param($r)$r[0].recorded_at='2026-01-01T00:00:00Z';$r};code='CHRONOLOGY_VIOLATION'},
        @{name='unknown-evidence';log='outcomes';mutate={param($r)$r[0].evidence_ids='MISSING';$r};code='UNKNOWN_EVIDENCE_LINK'},
        @{name='bad-digest';log='evidence_quality';mutate={param($r)$r[0].content_sha256='bad';$r};code='INVALID_CONTENT_DIGEST'},
        @{name='bad-correction-target';log='record_corrections';mutate={param($r)$r[0].target_record_id='MISSING';$r};code='INVALID_CORRECTION_TARGET'},
        @{name='bad-correction-original';log='record_corrections';mutate={param($r)$r[0].original_value='WRONG';$r};code='CORRECTION_ORIGINAL_MISMATCH'},
        @{name='substantive-correction';log='record_corrections';mutate={param($r)$r[0].field_name='provenance';$r[0].original_value='FIXTURE';$r};code='SUBSTANTIVE_CORRECTION'}
    )
    foreach($case in $cases){$dir=Copy-History $case.name;$rows=@(Import-Csv (Join-Path $dir "$($case.log).csv"));Set-Rows $dir $case.log (& $case.mutate $rows);$result=Invoke-History 'P-1' $dir;Assert-True ($result.reconstruction_status -eq 'INVALID' -and $case.code -in @($result.integrity_errors.code)) "Corruption not failed closed: $($case.name)"}

    $calDir=Copy-History 'unauthorized-calibrated';$assess=[pscustomobject]@{assessment_id='BAD-A';prediction_id='P-1';method_version='BAD';assessed_at='2026-07-25T00:00:00Z';probability_calibration='X';decision_calibration='X';ranking_calibration='X';process_calibration='X';stage='CALIBRATED'};Set-Rows $calDir calibration_assessments @($assess);$cal=Invoke-History 'P-1' $calDir;Assert-True ($cal.reconstruction_status -eq 'INVALID' -and 'UNAUTHORIZED_CALIBRATED' -in @($cal.integrity_errors.code)) 'Unauthorized CALIBRATED history normalized'
    "PASS: read-time historical reconstruction ($checks structural assertions; 25 adversarial scenarios)"
}finally{Remove-Item $temp -Recurse -Force -ErrorAction SilentlyContinue}
