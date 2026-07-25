function Test-ZOOSInvocation {
    param([Parameter(Mandatory)]$Invocation)
    if(-not $Invocation.request){throw 'request is required'}
    if($Invocation.selected_level -notin @('L1','L2','L3','L4','L5')){throw 'Invalid normalized level'}
    foreach($item in $Invocation.inferred_fields){
        if($item.confidence_state -notin @('INFERRED_STRONG','INFERRED_WEAK')){throw 'Unsupported inference label'}
        if("$($item.confidence_state)" -match '\d+%'){throw 'Numerical confidence is prohibited'}
    }
    $true
}
