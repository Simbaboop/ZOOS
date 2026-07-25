. (Join-Path $PSScriptRoot '..\..\src\Common\ZOOS.Common.ps1')
function New-ZOOSDecisionRecord {
    param([Parameter(Mandatory)]$DecisionInput)
    $m=$DecisionInput.manifest;$d=$DecisionInput.requested_decision;$action=$DecisionInput.test_or_next_action
    if($d -eq 'TEST'){
        foreach($field in @('test','owner','deadline','expected_evidence','falsification_criteria')){if(-not(Get-ZOOSProperty $action $field)){throw "TEST requires $field"}}
    }
    if($d -eq 'ROUTE' -and -not(Get-ZOOSProperty $action 'destination')){throw 'ROUTE requires destination or reviewer'}
    if($d -eq 'MONITOR'){foreach($field in @('condition','trigger','review_date')){if(-not(Get-ZOOSProperty $action $field)){throw "MONITOR requires $field"}}}
    if($d -eq 'REJECT' -and -not(Get-ZOOSProperty $action 'reason')){throw 'REJECT requires reason'}
    [pscustomobject][ordered]@{
        decision_id=New-ZOOSId 'DEC';run_id=$m.run_id;decision=$d;rationale=$DecisionInput.rationale
        evidence_ids=@($DecisionInput.validated_evidence_bundle.evidence|ForEach-Object{$_.evidence_id})
        assumption_ids=@($DecisionInput.unresolved_assumptions|ForEach-Object{$_.assumption_id})
        contradiction_ids=@($DecisionInput.material_contradictions|ForEach-Object{$_.contradiction_id})
        route=$DecisionInput.selected_route;test_or_next_action=$action
        falsification_criteria=$(Get-ZOOSProperty $action 'falsification_criteria' 'NOT APPLICABLE - no test decision')
        owner=$(Get-ZOOSProperty $action 'owner' 'UNRESOLVED');deadline=$(Get-ZOOSProperty $action 'deadline' 'UNRESOLVED')
        expected_evidence=@(Get-ZOOSProperty $action 'expected_evidence' @());confidence_state='UNCALIBRATED';calibration_status='UNCALIBRATED'
        council_used=[bool]$DecisionInput.council_result;council_result_reference=$(if($DecisionInput.council_result){Get-ZOOSProperty $DecisionInput.council_result 'reference' 'RECORDED'}else{'NOT APPLICABLE - Council not invoked'})
        created_at=(Get-Date).ToUniversalTime().ToString('o');status='DRAFT_REQUIRES_HUMAN_AUTHORIZATION'
    }
}
