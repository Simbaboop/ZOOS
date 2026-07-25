. (Join-Path $PSScriptRoot '..\..\src\Common\ZOOS.Common.ps1')
function Add-ZOOSEvidenceToBundle {
    param($Bundle,$Evidence,$Assumption,$Hypothesis,$Contradiction,[string]$RunId)
    if(-not $Bundle){$Bundle=[pscustomobject][ordered]@{bundle_id=New-ZOOSId 'BND';run_id=$RunId;evidence=@();assumptions=@();hypotheses=@();contradictions=@();validation_status='UNVALIDATED';warnings=@()}}
    if($Evidence){$Bundle.evidence=@($Bundle.evidence)+@($Evidence)}
    if($Assumption){$Bundle.assumptions=@($Bundle.assumptions)+@($Assumption)}
    if($Hypothesis){$Bundle.hypotheses=@($Bundle.hypotheses)+@($Hypothesis)}
    if($Contradiction){$Bundle.contradictions=@($Bundle.contradictions)+@($Contradiction)}
    $Bundle
}
