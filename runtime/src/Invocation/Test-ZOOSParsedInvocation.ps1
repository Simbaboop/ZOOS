function Test-ZOOSParsedInvocation {
    [CmdletBinding()]
    param([Parameter(Mandatory)]$ParsedInvocation)
    $findings=[System.Collections.Generic.List[object]]::new()
    function Add-ParsedFinding([string]$Code,[string]$Path,[string]$Message){
        $findings.Add([pscustomobject][ordered]@{code=$Code;path=$Path;message=$Message})
    }
    $names=@($ParsedInvocation.PSObject.Properties.Name)
    foreach($name in @('contract_name','contract_version','invocation_id','parser_version','parsed_at','explicit_fields','unresolved_tokens','parser_diagnostics')){
        if($name-notin$names){Add-ParsedFinding 'ZOOS_PARSED_REQUIRED_FIELD_MISSING' "`$.$name" "Required field '$name' is absent."}
    }
    if('contract_name'-in$names-and$ParsedInvocation.contract_name-ne'ParsedInvocation'){Add-ParsedFinding 'ZOOS_PARSED_CONTRACT_NAME_INVALID' '$.contract_name' 'Contract name must be ParsedInvocation.'}
    if('contract_version'-in$names-and$ParsedInvocation.contract_version-notin@('1.0.0','1.1.0','1.2.0')){Add-ParsedFinding 'ZOOS_PARSED_CONTRACT_VERSION_UNSUPPORTED' '$.contract_version' 'Supported ParsedInvocation versions are 1.0.0, 1.1.0, and 1.2.0.'}
    if('parser_version'-in$names-and$ParsedInvocation.parser_version-notmatch'^\d+\.\d+\.\d+$'){Add-ParsedFinding 'ZOOS_PARSED_PARSER_VERSION_INVALID' '$.parser_version' 'Parser version must be semantic.'}
    if('parsed_at'-in$names-and"$($ParsedInvocation.parsed_at)"-notmatch'^\d{4}-\d{2}-\d{2}T\d{2}:\d{2}:\d{2}(?:\.\d+)?Z$'){Add-ParsedFinding 'ZOOS_PARSED_AT_INVALID' '$.parsed_at' 'Parse time must be ISO 8601 UTC.'}
    $previous=0
    foreach($field in @($ParsedInvocation.explicit_fields)){
        if(-not$field.PSObject.Properties['field_name']-or-not$field.PSObject.Properties['value']-or-not$field.PSObject.Properties['source_order']){Add-ParsedFinding 'ZOOS_PARSED_EXPLICIT_FIELD_INVALID' '$.explicit_fields' 'Explicit field structure is incomplete.';continue}
        if($ParsedInvocation.contract_version-eq'1.2.0'){
            if(-not$field.PSObject.Properties['source_location']){Add-ParsedFinding 'ZOOS_PARSED_SOURCE_LOCATION_REQUIRED' '$.explicit_fields.source_location' 'ParsedInvocation 1.2.0 requires declaration-level source_location.'}
            elseif([string]::IsNullOrWhiteSpace("$($field.source_location)")){Add-ParsedFinding 'ZOOS_PARSED_SOURCE_LOCATION_EMPTY' '$.explicit_fields.source_location' 'Declaration-level source_location must be non-empty.'}
        }
        if($field.source_order-le$previous){Add-ParsedFinding 'ZOOS_PARSED_SOURCE_ORDER_INVALID' '$.explicit_fields' 'Explicit fields must retain increasing source order.'}
        $previous=$field.source_order
        if($field.PSObject.Properties['accepted']-and$field.accepted){Add-ParsedFinding 'ZOOS_PARSED_POLICY_LEAKAGE' '$.explicit_fields' 'Explicit parser values cannot be marked accepted.'}
    }
    $previous=0
    foreach($token in @($ParsedInvocation.unresolved_tokens)){
        if(-not$token.PSObject.Properties['token']-or-not$token.PSObject.Properties['source_order']-or-not$token.PSObject.Properties['reason']){Add-ParsedFinding 'ZOOS_PARSED_UNRESOLVED_TOKEN_INVALID' '$.unresolved_tokens' 'Unresolved token structure is incomplete.';continue}
        if($token.source_order-lt$previous){Add-ParsedFinding 'ZOOS_PARSED_SOURCE_ORDER_INVALID' '$.unresolved_tokens' 'Unresolved tokens must retain source order.'};$previous=$token.source_order
    }
    foreach($diagnostic in @($ParsedInvocation.parser_diagnostics)){
        foreach($name in @('diagnostic_id','severity','code','message','blocking')){if(-not$diagnostic.PSObject.Properties[$name]){Add-ParsedFinding 'ZOOS_PARSED_DIAGNOSTIC_INVALID' '$.parser_diagnostics' "Diagnostic field '$name' is absent."}}
        if($diagnostic.severity-notin@('INFO','WARNING','ERROR')){Add-ParsedFinding 'ZOOS_PARSED_DIAGNOSTIC_INVALID' '$.parser_diagnostics' 'Diagnostic severity is invalid.'}
    }
    foreach($signal in @($ParsedInvocation.parse_metadata.candidate_signals)){
        if(-not$signal.PSObject.Properties['accepted']-or$signal.accepted-ne$false){Add-ParsedFinding 'ZOOS_PARSED_CANDIDATE_ACCEPTED' '$.parse_metadata.candidate_signals' 'Candidate signals must remain explicitly unaccepted.'}
    }
    $prohibited=@('selected_level','level','application','candidate_route','route','council_mode','council_preference','requested_output_contract','output_contract','precedence','field_resolution','inferred_fields','engines')
    foreach($name in $prohibited){if($name-in$names){Add-ParsedFinding 'ZOOS_PARSED_POLICY_LEAKAGE' "`$.$name" "Policy field '$name' is prohibited in ParsedInvocation."}}
    [pscustomobject][ordered]@{
        validation_status=$(if($findings.Count){'INVALID'}else{'VALID'})
        error_count=$findings.Count
        errors=@($findings)
    }
}
