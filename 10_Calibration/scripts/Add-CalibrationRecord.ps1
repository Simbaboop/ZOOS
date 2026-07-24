param([Parameter(Mandatory)][ValidateSet('predictions','outcomes','evidence_quality','calibration_assessments','run_calibration_links')][string]$Log,
      [Parameter(Mandatory)][string]$JsonPath)
$ErrorActionPreference='Stop'
$root=Split-Path $PSScriptRoot
$record=Get-Content -LiteralPath $JsonPath -Raw|ConvertFrom-Json
$csvPath=Join-Path $root "logs\$Log.csv"
$headers=(Get-Content $csvPath -First 1).Split(',')
foreach($h in $headers){if($null -eq $record.$h){throw "Missing field: $h"}}
if($record.confidence_stage -eq 'CALIBRATED'){throw 'CALIBRATED append requires reviewed method-specific eligibility; automatic append refused'}
$values=foreach($h in $headers){'"'+([string]$record.$h).Replace('"','""')+'"'}
Add-Content -LiteralPath $csvPath -Value ($values -join ',')
"APPENDED: $Log"
