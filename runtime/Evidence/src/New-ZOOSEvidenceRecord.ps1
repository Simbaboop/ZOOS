. (Join-Path $PSScriptRoot '..\..\src\Common\ZOOS.Common.ps1')
function New-ZOOSEvidenceRecord {
    param([string]$RunId,[string]$SourceType,[string]$SourceReference,[string]$ObservedContent,[string]$Provenance,[string]$Application='Generic',[string]$Domain='UNRESOLVED',[string]$Geography='UNRESOLVED',[string]$Directness='UNVERIFIED',[string]$Recency='UNVERIFIED',[string]$Independence='UNVERIFIED',[string]$ReliabilityLabel='UNVERIFIED',[string]$ContradictionStatus='NONE',[string]$Reviewer='UNRESOLVED',[string]$Notes='')
    if(-not $ObservedContent){throw 'observed_content is required'}
    if($SourceType -eq 'ASSUMPTION'){throw 'An assumption cannot be stored as observed evidence'}
    [pscustomobject][ordered]@{evidence_id=New-ZOOSId 'EVD';run_id=$RunId;source_type=$SourceType;source_reference=$SourceReference;captured_at=(Get-Date).ToUniversalTime().ToString('o');observed_content=$ObservedContent;provenance=$Provenance;directness=$Directness;recency=$Recency;independence=$Independence;reliability_label=$ReliabilityLabel;contradiction_status=$ContradictionStatus;application=$Application;domain=$Domain;geography=$Geography;reviewer=$Reviewer;notes=$Notes}
}
