$ErrorActionPreference='Stop'
$adapter=Join-Path $PSScriptRoot '..\src\Invoke-GinzaAIproZOOSAdapter.ps1'
$examples=Join-Path $PSScriptRoot '..\examples';$temp=Join-Path $env:TEMP "ginza-tests-$([guid]::NewGuid())";New-Item -ItemType Directory $temp|Out-Null
function Assert-Throws([scriptblock]$Action,[string]$Pattern){$ok=$false;try{&$Action|Out-Null}catch{$ok=$_.Exception.Message-match$Pattern};if(-not$ok){throw "Expected failure: $Pattern"}}
try{
 $before=(Get-FileHash (Join-Path $PSScriptRoot '..\..\..\..\10_Calibration\logs\predictions.csv')).Hash
 $r=& $adapter -InputPath (Join-Path $examples 'operational_leakage_discovery.yaml') -OutputDirectory $temp
 if($r.decision-ne'TEST'-or-not$r.falsification_criteria-or-not$r.owner-or-not$r.deadline){throw 'TEST completeness failed'}
 if($r.evidence_summary.Count-ne1-or$r.assumptions.Count-ne1){throw 'Evidence/assumption separation failed'}
 if($r.confidence_state-ne'UNCALIBRATED'-or$r.calibration_status-ne'UNCALIBRATED'){throw 'Unsupported calibration status'}
 if($r.output_references.prediction-ne'DRAFT_NOT_APPENDED'){throw 'Live calibration append exposed'}
 $r2=& $adapter -InputPath (Join-Path $examples 'handoff_integrity_test.yaml') -OutputDirectory $temp
 if($r2.normalized_manifest.application-ne'GinzaAIpro'){throw 'Application routing failed'}
 $after=(Get-FileHash (Join-Path $PSScriptRoot '..\..\..\..\10_Calibration\logs\predictions.csv')).Hash;if($before-ne$after){throw 'Live calibration log changed'}
 $bad=Join-Path $temp bad.json;@{request_id='bad';desired_decision='TEST'}|ConvertTo-Json|Set-Content $bad;Assert-Throws {& $adapter -InputPath $bad -OutputDirectory $temp} 'business_context'
 $badDecision=Join-Path $temp bad-decision.json;@{request_id='bad';business_context='x';suspected_operational_leakage='x';desired_decision='GO'}|ConvertTo-Json|Set-Content $badDecision;Assert-Throws {& $adapter -InputPath $badDecision -OutputDirectory $temp} 'Unsupported desired decision'
 'PASS: GinzaAIpro adapter tests'
}finally{Remove-Item $temp -Recurse -Force}
