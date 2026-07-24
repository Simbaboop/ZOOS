$root=Split-Path (Split-Path $PSScriptRoot)
$raw=Get-Content "$root\04_Evidence\ZOOS_Evidence_and_Validation_Specification_v1.0.md"-Raw
foreach($v in @('supporting','contradictory evidence','unknowns','falsifying_observation','confidence_status')){if($raw-notmatch[regex]::Escape($v)){throw "Evidence contract missing $v"}}
$bad=Get-ChildItem "$root\09_Reference_Implementations" -Recurse -Filter evidence.yaml|Select-String -Pattern 'status: (?!REFERENCE_FIXTURE_ONLY|FIXTURE_ONLY)'
if($bad){throw 'Reference evidence status invalid'}
'Evidence separation and falsification support valid'
