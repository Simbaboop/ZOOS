. (Join-Path $PSScriptRoot 'Parse-ZOOSInvocation.ps1')

function Normalize-ZOOSManifest {
    param([Parameter(Mandatory)]$ParsedInvocation)
    $resolution=[ordered]@{}
    foreach($name in $ParsedInvocation.explicit_fields.Keys){$resolution[$name]='USER-SUPPLIED'}
    foreach($item in $ParsedInvocation.inferred_fields){$resolution[$item.field]='INFERRED'}
    foreach($name in $ParsedInvocation.unresolved_fields){$resolution[$name]='UNRESOLVED'}
    [pscustomobject][ordered]@{
        run_id=New-ZOOSId 'ZOOS'; request=$ParsedInvocation.normalized_request
        field_resolution=$resolution; explicit_fields=@($ParsedInvocation.explicit_fields.Keys)
        inferred_fields=@($ParsedInvocation.inferred_fields); unresolved_fields=@($ParsedInvocation.unresolved_fields)
        assumptions=@($ParsedInvocation.assumptions); ambiguity_notices=@($ParsedInvocation.ambiguity_notices)
        normalization_warnings=@($ParsedInvocation.normalization_warnings); level=$ParsedInvocation.selected_level
        geography=$ParsedInvocation.geography; application=$ParsedInvocation.application
        route=$ParsedInvocation.candidate_route; council_mode=$(if($ParsedInvocation.council_preference -eq 'required'){'REQUIRED'}else{'OFF'})
        requested_engines=@($ParsedInvocation.explicit_engines); output_contract=$ParsedInvocation.requested_output_contract
        decision_requested=$ParsedInvocation.decision_requested; confidence_state='UNCALIBRATED'; calibration_status='UNCALIBRATED'
    }
}
