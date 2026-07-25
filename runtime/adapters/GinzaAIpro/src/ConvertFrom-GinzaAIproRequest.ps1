. (Join-Path $PSScriptRoot '..\..\..\src\Common\ZOOS.Common.ps1')
function ConvertFrom-GinzaAIproRequest {
    param([Parameter(Mandatory)]$Request)
    if(-not(Get-ZOOSProperty $Request 'business_context')){throw 'business_context is required'}
    $decision=Get-ZOOSProperty $Request 'desired_decision' 'TEST'
    if($decision -notin @('REJECT','ROUTE','TEST','MONITOR','SCALE','PARTNER','BUILD','ARCHIVE')){throw "Unsupported desired decision: $decision"}
    [ordered]@{
        request="GinzaAIpro: evaluate $($Request.suspected_operational_leakage) within $($Request.business_context)"
        domain='GinzaAIpro';geography=Get-ZOOSProperty $Request 'geography';direction='operational leakage'
        council_preference=Get-ZOOSProperty $Request 'council_preference' 'optional'
        output_preference=Get-ZOOSProperty $Request 'output_preference' 'L2'
        evidence=@(Get-ZOOSProperty $Request 'available_evidence' @());assumptions=@(Get-ZOOSProperty $Request 'known_assumptions' @())
        decision=$decision;owner=Get-ZOOSProperty $Request 'owner' 'UNRESOLVED';deadline=Get-ZOOSProperty $Request 'time_horizon' 'UNRESOLVED'
        test='One bounded handoff-integrity observation';expected_evidence=@('Timestamped handoff observations from the bounded test')
        falsification_criteria='No measurable handoff discrepancy in the preregistered bounded observation set.'
    }
}
