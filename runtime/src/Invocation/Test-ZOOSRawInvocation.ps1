function Test-ZOOSRawInvocation {
    [CmdletBinding()]
    param([Parameter(Mandatory)]$RawInvocation)
    $findings=[System.Collections.Generic.List[object]]::new()
    function Add-RawFinding([string]$Code,[string]$Path,[string]$Message){
        $findings.Add([pscustomobject][ordered]@{code=$Code;path=$Path;message=$Message})
    }
    $names=if($null-eq$RawInvocation){@()}else{@($RawInvocation.PSObject.Properties.Name)}
    foreach($name in @('contract_name','contract_version','invocation_id','received_at','source_type','raw_content')){
        if($name-notin$names){Add-RawFinding 'ZOOS_RAW_REQUIRED_FIELD_MISSING' "`$.$name" "Required field '$name' is absent."}
    }
    if('contract_name'-in$names-and$RawInvocation.contract_name-ne'RawInvocation'){Add-RawFinding 'ZOOS_RAW_CONTRACT_NAME_INVALID' '$.contract_name' 'Contract name must be RawInvocation.'}
    if('contract_version'-in$names-and$RawInvocation.contract_version-notmatch '^1\.\d+\.\d+$'){Add-RawFinding 'ZOOS_RAW_CONTRACT_VERSION_UNSUPPORTED' '$.contract_version' 'Only RawInvocation major version 1 is supported.'}
    if('invocation_id'-in$names-and[string]::IsNullOrWhiteSpace("$($RawInvocation.invocation_id)")){Add-RawFinding 'ZOOS_RAW_INVOCATION_ID_INVALID' '$.invocation_id' 'Invocation ID must be non-empty.'}
    if('received_at'-in$names-and"$($RawInvocation.received_at)"-notmatch'^\d{4}-\d{2}-\d{2}T\d{2}:\d{2}:\d{2}(?:\.\d+)?Z$'){Add-RawFinding 'ZOOS_RAW_RECEIVED_AT_INVALID' '$.received_at' 'Receipt time must be ISO 8601 UTC.'}
    if('source_type'-in$names-and$RawInvocation.source_type-notin@('DIRECT','FILE','ADAPTER','API','SYSTEM')){Add-RawFinding 'ZOOS_RAW_SOURCE_TYPE_INVALID' '$.source_type' 'Source type is unsupported.'}
    if('raw_content'-in$names-and$RawInvocation.raw_content-isnot[string]){Add-RawFinding 'ZOOS_RAW_CONTENT_INVALID' '$.raw_content' 'Raw content must be a string.'}
    $allowed=@('contract_name','contract_version','invocation_id','correlation_id','received_at','source_type','source_reference','submitted_by','content_type','encoding','raw_content','transport_metadata')
    foreach($name in $names){if($name-notin$allowed){Add-RawFinding 'ZOOS_RAW_UNKNOWN_PROPERTY' "`$.$name" "Unknown RawInvocation property '$name'."}}
    [pscustomobject][ordered]@{
        validation_status=$(if($findings.Count){'INVALID'}else{'VALID'})
        error_count=$findings.Count
        errors=@($findings)
    }
}
