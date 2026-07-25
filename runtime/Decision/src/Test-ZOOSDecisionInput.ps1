function Test-ZOOSDecisionInput {
    param([Parameter(Mandatory)]$DecisionInput)
    $allowed=@('REJECT','ROUTE','TEST','MONITOR','SCALE','PARTNER','BUILD','ARCHIVE')
    if($DecisionInput.requested_decision -notin $allowed){throw "Unknown decision: $($DecisionInput.requested_decision)"}
    if($DecisionInput.validated_evidence_bundle.validation_status -ne 'VALID'){throw 'Decision requires a validated evidence bundle'}
    if(@($DecisionInput.material_contradictions|Where-Object{$_.materiality -eq 'MATERIAL' -and $_.resolution_status -ne 'RESOLVED'}).Count -and $DecisionInput.requested_decision -in @('TEST','BUILD','SCALE','PARTNER')){throw 'Unresolved material contradiction blocks positive decision'}
    if(@($DecisionInput.required_evidence).Count -and $DecisionInput.requested_decision -in @('TEST','BUILD','SCALE')){throw 'Insufficient evidence for requested decision'}
    if($DecisionInput.execution_constraints.council_required -and -not $DecisionInput.council_result){throw 'Council result is required'}
    $true
}
