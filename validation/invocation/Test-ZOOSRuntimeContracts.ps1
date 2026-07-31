$ErrorActionPreference='Stop'

function Read-ZOOSRuntimeContractJson {
    param([Parameter(Mandatory)][string]$Path)
    Get-Content -LiteralPath $Path -Raw -Encoding utf8 | ConvertFrom-Json
}

function New-ZOOSContractFinding {
    param([string]$Code,[string]$Message,[string]$Path)
    [pscustomobject][ordered]@{code=$Code;message=$Message;path=$Path}
}

function Test-ZOOSRuntimeContracts {
    [CmdletBinding()]
    param([string]$RepositoryRoot=(Split-Path (Split-Path $PSScriptRoot)))
    $contractRoot=Join-Path $RepositoryRoot 'runtime\contracts'
    $schemaRoot=Join-Path $RepositoryRoot 'runtime\schemas'
    $definitions=@(
        @{Base='raw_invocation';Name='RawInvocation'},
        @{Base='parsed_invocation';Name='ParsedInvocation'},
        @{Base='normalized_manifest';Name='NormalizedManifest'},
        @{Base='resolution_trace';Name='ResolutionTrace'},
        @{Base='validation_report';Name='ValidationReport'},
        @{Base='execution_request';Name='ExecutionRequest'},
        @{Base='execution_context';Name='ExecutionContext'}
    )
    $requiredSections=@('contract_name','contract_version','schema_version','schema_file','status','purpose','producer','consumers','ownership','lifecycle','serialization','deterministic_order','required_fields','optional_fields','field_semantics','invariants','compatibility','prohibited_responsibilities')
    $findings=[System.Collections.Generic.List[object]]::new()
    $names=[System.Collections.Generic.List[string]]::new()
    foreach($definition in $definitions) {
        $contractFile="$($definition.Base).contract.yaml"
        $schemaFile="$($definition.Base).schema.yaml"
        $contractPath=Join-Path $contractRoot $contractFile
        $schemaPath=Join-Path $schemaRoot $schemaFile
        if(-not(Test-Path -LiteralPath $contractPath)){$findings.Add((New-ZOOSContractFinding 'ZOOS-CON-001' 'Contract file missing' $contractPath));continue}
        if(-not(Test-Path -LiteralPath $schemaPath)){$findings.Add((New-ZOOSContractFinding 'ZOOS-CON-002' 'Schema file missing' $schemaPath));continue}
        try{$contract=Read-ZOOSRuntimeContractJson $contractPath}catch{$findings.Add((New-ZOOSContractFinding 'ZOOS-CON-003' "Contract parse failure: $($_.Exception.Message)" $contractFile));continue}
        try{$schema=Read-ZOOSRuntimeContractJson $schemaPath}catch{$findings.Add((New-ZOOSContractFinding 'ZOOS-CON-004' "Schema parse failure: $($_.Exception.Message)" $schemaFile));continue}
        $names.Add("$($contract.contract_name)")
        foreach($section in $requiredSections){
            if(-not $contract.PSObject.Properties[$section]){$findings.Add((New-ZOOSContractFinding 'ZOOS-CON-005' "Required semantic section missing: $section" $contractFile))}
        }
        if($contract.contract_name -ne $definition.Name){$findings.Add((New-ZOOSContractFinding 'ZOOS-CON-006' "Expected contract name $($definition.Name)" $contractFile))}
        if($contract.contract_version -notmatch '^\d+\.\d+\.\d+$'){$findings.Add((New-ZOOSContractFinding 'ZOOS-CON-007' 'Invalid semantic contract version' $contractFile))}
        if($contract.schema_version -notmatch '^\d+\.\d+\.\d+$'){$findings.Add((New-ZOOSContractFinding 'ZOOS-CON-008' 'Invalid schema version' $contractFile))}
        $expectedVersion=if($definition.Name-eq'ParsedInvocation'){'1.2.0'}else{'1.0.0'}
        if($contract.contract_version-ne$expectedVersion){$findings.Add((New-ZOOSContractFinding 'ZOOS-CON-021' "Expected contract version $expectedVersion" $contractFile))}
        if($contract.schema_version-ne$expectedVersion){$findings.Add((New-ZOOSContractFinding 'ZOOS-CON-022' "Expected schema version $expectedVersion" $contractFile))}
        if($contract.status -notin @('DRAFT','ACTIVE','DEPRECATED','RETIRED')){$findings.Add((New-ZOOSContractFinding 'ZOOS-CON-009' "Invalid status: $($contract.status)" $contractFile))}
        $expectedSchema="runtime/schemas/$schemaFile"
        if($contract.schema_file -ne $expectedSchema){$findings.Add((New-ZOOSContractFinding 'ZOOS-CON-010' "Expected schema reference $expectedSchema" $contractFile))}
        if($schema.contract_name -ne $contract.contract_name){$findings.Add((New-ZOOSContractFinding 'ZOOS-CON-011' 'Contract-schema name mismatch' $schemaFile))}
        if($schema.schema_version -ne $contract.schema_version){$findings.Add((New-ZOOSContractFinding 'ZOOS-CON-012' 'Contract-schema version mismatch' $schemaFile))}
        $overlap=@($contract.required_fields|Where-Object{$_ -in @($contract.optional_fields)})
        if($overlap.Count){$findings.Add((New-ZOOSContractFinding 'ZOOS-CON-013' "Required/optional overlap: $($overlap-join ',')" $contractFile))}
        foreach($field in @($contract.required_fields)+@($contract.optional_fields)){
            if($field -notin @($contract.deterministic_order)){$findings.Add((New-ZOOSContractFinding 'ZOOS-CON-014' "Field missing from deterministic order: $field" $contractFile))}
        }
        if(@($contract.prohibited_responsibilities).Count -eq 0){$findings.Add((New-ZOOSContractFinding 'ZOOS-CON-015' 'Prohibited responsibilities must be declared' $contractFile))}
        if(@($contract.compatibility).Count -eq 0){$findings.Add((New-ZOOSContractFinding 'ZOOS-CON-016' 'Compatibility guarantees must be declared' $contractFile))}
        if([string]::IsNullOrWhiteSpace("$($contract.ownership)") -or -not $contract.lifecycle.PSObject.Properties['begins'] -or -not $contract.lifecycle.PSObject.Properties['ends']){$findings.Add((New-ZOOSContractFinding 'ZOOS-CON-017' 'Lifecycle ownership is incomplete' $contractFile))}
        if(@($contract.deterministic_order).Count -eq 0){$findings.Add((New-ZOOSContractFinding 'ZOOS-CON-018' 'Deterministic ordering is not declared' $contractFile))}
        $schemaRequired=(@($schema.required|Sort-Object)-join'|')
        $contractRequired=(@($contract.required_fields|Sort-Object)-join'|')
        if($schemaRequired-ne$contractRequired){$findings.Add((New-ZOOSContractFinding 'ZOOS-CON-019' 'Contract required fields do not align with schema' $contractFile))}
    }
    foreach($duplicate in @($names|Group-Object|Where-Object Count -gt 1)){$findings.Add((New-ZOOSContractFinding 'ZOOS-CON-020' "Duplicate contract name: $($duplicate.Name)" 'runtime/contracts'))}
    [pscustomobject][ordered]@{validation_status=$(if($findings.Count){'INVALID'}else{'VALID'});contract_count=$names.Count;error_count=$findings.Count;errors=@($findings)}
}

if($MyInvocation.InvocationName -ne '.'){
    $result=Test-ZOOSRuntimeContracts
    if($result.validation_status -ne 'VALID'){
        $result.errors|ForEach-Object{"$($_.code) $($_.message) [$($_.path)]"}|Write-Error
        exit 1
    }
    "PASS: $($result.contract_count) canonical runtime contract definitions"
}
