$ErrorActionPreference='Stop'
$root=Split-Path $PSScriptRoot
$predictions=@(Import-Csv (Join-Path $root 'logs\predictions.csv'))
$outcomes=@(Import-Csv (Join-Path $root 'logs\outcomes.csv'))
$links=@(Import-Csv (Join-Path $root 'logs\run_calibration_links.csv'))
$ids=@{};foreach($p in $predictions){$ids[$p.prediction_id]=$true}
foreach($row in $outcomes+$links){if($row.prediction_id -and -not $ids.ContainsKey($row.prediction_id)){throw "Unknown prediction link: $($row.prediction_id)"}}
'PASS: calibration links'
