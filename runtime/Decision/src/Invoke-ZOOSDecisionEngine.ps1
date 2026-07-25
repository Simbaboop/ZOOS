. (Join-Path $PSScriptRoot 'Test-ZOOSDecisionInput.ps1')
. (Join-Path $PSScriptRoot 'New-ZOOSDecisionRecord.ps1')
function Invoke-ZOOSDecisionEngine {
    param([Parameter(Mandatory)]$DecisionInput)
    Test-ZOOSDecisionInput $DecisionInput | Out-Null
    New-ZOOSDecisionRecord $DecisionInput
}
