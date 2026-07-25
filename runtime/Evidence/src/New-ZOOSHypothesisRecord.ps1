. (Join-Path $PSScriptRoot '..\..\src\Common\ZOOS.Common.ps1')
function New-ZOOSHypothesisRecord {
    param([string]$RunId,[string]$Statement,[string[]]$SupportingEvidenceIds=@(),[string[]]$ContradictingEvidenceIds=@(),[string[]]$AssumptionIds=@(),[string]$FalsificationCriteria,[string]$ExpectedResolutionDate='UNRESOLVED',[string]$Status='PROPOSED',[string]$Owner='UNRESOLVED',[string]$Notes='')
    if(-not $Statement){throw 'statement is required'};if(-not $FalsificationCriteria){throw 'falsification_criteria is required'}
    [pscustomobject][ordered]@{hypothesis_id=New-ZOOSId 'HYP';run_id=$RunId;statement=$Statement;supporting_evidence_ids=@($SupportingEvidenceIds);contradicting_evidence_ids=@($ContradictingEvidenceIds);assumption_ids=@($AssumptionIds);falsification_criteria=$FalsificationCriteria;expected_resolution_date=$ExpectedResolutionDate;status=$Status;owner=$Owner;notes=$Notes}
}
