$root=Split-Path $PSScriptRoot
$predictions=@(Import-Csv (Join-Path $root 'logs\predictions.csv'))
$outcomes=@(Import-Csv (Join-Path $root 'logs\outcomes.csv'))
[pscustomobject]@{
    predictions=$predictions.Count
    outcomes=$outcomes.Count
    stage=if($outcomes.Count){'OUTCOME_OBSERVED'}else{'UNCALIBRATED'}
    eligible=$false
    reason='Method-specific minimum resolved records is TBD; manual review required.'
}
