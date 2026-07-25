. (Join-Path $PSScriptRoot '..\..\src\Common\ZOOS.Common.ps1')
function New-ZOOSAssumptionRecord {
    param([string]$RunId,[string]$Statement,[string]$Basis='UNRESOLVED',[string]$Materiality='MATERIAL',[string]$Testability='TESTABLE',[string]$Status='OPEN',[string]$Owner='UNRESOLVED',[string]$ResolutionRequirement='Evidence required',[string]$Notes='')
    if(-not $Statement){throw 'statement is required'}
    [pscustomobject][ordered]@{assumption_id=New-ZOOSId 'ASM';run_id=$RunId;statement=$Statement;basis=$Basis;materiality=$Materiality;testability=$Testability;status=$Status;owner=$Owner;resolution_requirement=$ResolutionRequirement;notes=$Notes}
}
