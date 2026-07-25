. (Join-Path $PSScriptRoot '..\..\src\Common\ZOOS.Common.ps1')
function New-ZOOSContradictionRecord {
    param([string]$RunId,[string[]]$EvidenceIds,[string]$Description,[string]$Materiality='MATERIAL',[string]$ResolutionStatus='OPEN',[string]$ResolutionMethod='UNRESOLVED',[string]$Reviewer='UNRESOLVED',[string]$Notes='')
    [pscustomobject][ordered]@{contradiction_id=New-ZOOSId 'CON';run_id=$RunId;evidence_ids=@($EvidenceIds);description=$Description;materiality=$Materiality;resolution_status=$ResolutionStatus;resolution_method=$ResolutionMethod;reviewer=$Reviewer;notes=$Notes}
}
