$ErrorActionPreference='Stop'
$root=Split-Path (Split-Path $PSScriptRoot)
. (Join-Path $PSScriptRoot 'Test-ZOOSRuntimeContracts.ps1')

function Copy-ZOOSRuntimeFixture($Document){$Document|ConvertTo-Json -Depth 40|ConvertFrom-Json}
function Remove-ZOOSRuntimeProperty($Object,[string]$Name){$Object.PSObject.Properties.Remove($Name)}
function Add-ZOOSRuntimeProperty($Object,[string]$Name,$Value){$Object|Add-Member -NotePropertyName $Name -NotePropertyValue $Value -Force}
function New-ZOOSFixtureError([string]$Code,[string]$Message,[string]$Path){[pscustomobject][ordered]@{code=$Code;message=$Message;path=$Path}}

function Test-ZOOSRuntimeSchemaNode {
    param($Value,$Schema,[string]$Path='$')
    $errors=[System.Collections.Generic.List[object]]::new()
    $types = @()
    if ($Schema.PSObject.Properties['type']) {
        $types = @($Schema.type)
    }
    if($types.Count){
        $actual=if($null-eq$Value){'null'}elseif($Value-is[string]){'string'}elseif($Value-is[bool]){'boolean'}elseif($Value-is[byte]-or$Value-is[int16]-or$Value-is[int32]-or$Value-is[int64]){'integer'}elseif($Value-is[decimal]-or$Value-is[double]-or$Value-is[single]){'number'}elseif($Value-is[System.Array]){'array'}elseif($Value-is[pscustomobject]-or$Value-is[System.Collections.IDictionary]){'object'}else{'unknown'}
        if($actual-eq'integer'-and'number'-in$types){$actual='number'}
        if($actual-notin$types){$errors.Add((New-ZOOSFixtureError 'SCHEMA_TYPE' "Expected $($types-join'|'), got $actual" $Path));return $errors}
    }
    if($null-eq$Value){return $errors}
    if($Schema.PSObject.Properties['const']-and$Value-ne$Schema.const){$errors.Add((New-ZOOSFixtureError 'SCHEMA_CONST' "Expected '$($Schema.const)'" $Path))}
    if($Schema.PSObject.Properties['enum']-and $Value -notin @($Schema.enum)){$errors.Add((New-ZOOSFixtureError 'SCHEMA_ENUM' "Unknown value '$Value'" $Path))}
    if($Value-is[string]){
        if($Schema.PSObject.Properties['minLength']-and$Value.Length-lt$Schema.minLength){$errors.Add((New-ZOOSFixtureError 'SCHEMA_MIN_LENGTH' 'Value is empty or too short' $Path))}
        if($Schema.PSObject.Properties['pattern']-and$Value-notmatch$Schema.pattern){$errors.Add((New-ZOOSFixtureError 'SCHEMA_PATTERN' "Value does not match $($Schema.pattern)" $Path))}
        if($Schema.format-eq'date-time'-and$Value-notmatch'^\d{4}-\d{2}-\d{2}T\d{2}:\d{2}:\d{2}(?:\.\d+)?Z$'){$errors.Add((New-ZOOSFixtureError 'TIMESTAMP_INVALID' 'Expected ISO 8601 UTC timestamp' $Path))}
    }
    if($Value-is[System.Array]){
        if($Schema.PSObject.Properties['minItems']-and$Value.Count-lt$Schema.minItems){$errors.Add((New-ZOOSFixtureError 'SCHEMA_MIN_ITEMS' "Expected at least $($Schema.minItems) items" $Path))}
        if($Schema.uniqueItems-eq$true){
            $serialized=@($Value|ForEach-Object{$_|ConvertTo-Json -Depth 20 -Compress})
            if(@($serialized|Group-Object|Where-Object Count -gt 1).Count){$errors.Add((New-ZOOSFixtureError 'SCHEMA_UNIQUE_ITEMS' 'Array items must be unique' $Path))}
        }
        if($Schema.PSObject.Properties['items']){for($i=0;$i-lt$Value.Count;$i++){foreach($issue in @(Test-ZOOSRuntimeSchemaNode $Value[$i] $Schema.items "$Path[$i]")){$errors.Add($issue)}}}
    }
    if($Value-is[byte]-or$Value-is[int16]-or$Value-is[int32]-or$Value-is[int64]){
        if($Schema.PSObject.Properties['minimum']-and$Value-lt$Schema.minimum){$errors.Add((New-ZOOSFixtureError 'SCHEMA_MINIMUM' "Value is less than $($Schema.minimum)" $Path))}
    }
    if($Value-is[pscustomobject]-or$Value-is[System.Collections.IDictionary]){
        $names=@($Value.PSObject.Properties.Name)
        foreach($required in @($Schema.required)){if($required -notin $names){$errors.Add((New-ZOOSFixtureError 'SCHEMA_REQUIRED' "Missing required property '$required'" "$Path.$required"))}}
        if($Schema.additionalProperties-eq$false-and$Schema.PSObject.Properties['properties']){
            $known=@($Schema.properties.PSObject.Properties.Name)
            foreach($name in $names){if($name -notin $known){$errors.Add((New-ZOOSFixtureError 'SCHEMA_UNKNOWN_PROPERTY' "Unexpected property '$name'" "$Path.$name"))}}
        }
        if($Schema.PSObject.Properties['properties']){
            foreach($property in $Schema.properties.PSObject.Properties){if($property.Name -in $names){foreach($issue in @(Test-ZOOSRuntimeSchemaNode $Value.($property.Name) $property.Value "$Path.$($property.Name)")){$errors.Add($issue)}}}
        }
    }
    $errors
}

function Test-ZOOSRuntimeContractObject {
    param($Document,$Schema,[string]$RepositoryRoot=$root)
    $errors=[System.Collections.Generic.List[object]]::new()
    foreach($issue in @(Test-ZOOSRuntimeSchemaNode $Document $Schema)){$errors.Add($issue)}
    if($Document.PSObject.Properties.Name-match'(?i)(secret|password|api_key|access_token)'){$errors.Add((New-ZOOSFixtureError 'SECRET_PROPERTY_PROHIBITED' 'Secret-like top-level property is prohibited' '$'))}
    $contractBase=switch($Document.contract_name){'RawInvocation'{'raw_invocation'}'ParsedInvocation'{'parsed_invocation'}'NormalizedManifest'{'normalized_manifest'}'ResolutionTrace'{'resolution_trace'}'ValidationReport'{'validation_report'}'ExecutionRequest'{'execution_request'}'ExecutionContext'{'execution_context'}}
    if($contractBase){
        $contract=Read-ZOOSRuntimeContractJson (Join-Path $RepositoryRoot "runtime\contracts\$contractBase.contract.yaml")
        $actualOrder=@($Document.PSObject.Properties.Name)
        $expectedOrder=@($contract.deterministic_order|Where-Object{$_ -in $actualOrder})
        if(($actualOrder-join'|')-ne($expectedOrder-join'|')){$errors.Add((New-ZOOSFixtureError 'PROPERTY_ORDER_INVALID' 'Top-level properties do not follow deterministic_order' '$'))}
    }
    switch($Document.contract_name){
        'ParsedInvocation' {
            if((@($Document.explicit_fields.source_order)-join'|')-ne(@($Document.explicit_fields.source_order|Sort-Object)-join'|')){$errors.Add((New-ZOOSFixtureError 'SOURCE_ORDER_INVALID' 'Explicit fields are not in source order' '$.explicit_fields'))}
            if((@($Document.unresolved_tokens.source_order)-join'|')-ne(@($Document.unresolved_tokens.source_order|Sort-Object)-join'|')){$errors.Add((New-ZOOSFixtureError 'SOURCE_ORDER_INVALID' 'Unresolved tokens are not in source order' '$.unresolved_tokens'))}
            if($Document.contract_version-eq'1.2.0'){
                foreach($field in @($Document.explicit_fields)){
                    if(-not$field.PSObject.Properties['source_location']){$errors.Add((New-ZOOSFixtureError 'ZOOS_PARSED_SOURCE_LOCATION_REQUIRED' 'ParsedInvocation 1.2.0 declaration requires source_location' '$.explicit_fields.source_location'))}
                    elseif([string]::IsNullOrWhiteSpace("$($field.source_location)")){$errors.Add((New-ZOOSFixtureError 'ZOOS_PARSED_SOURCE_LOCATION_EMPTY' 'ParsedInvocation 1.2.0 declaration source_location must be non-empty' '$.explicit_fields.source_location'))}
                }
            }
        }
        'NormalizedManifest' {
            $fieldRegistry=Read-ZOOSRuntimeContractJson (Join-Path $RepositoryRoot 'runtime\registry\manifest_field_registry.yaml')
            $fieldMap=@{};foreach($field in $FieldRegistry.fields){$fieldMap[$field.field_name]=$field.field_order}
            foreach($field in @($Document.fields)){
                if(-not$fieldMap.ContainsKey("$($field.field_name)")){$errors.Add((New-ZOOSFixtureError 'FIELD_UNKNOWN' "Unknown canonical field '$($field.field_name)'" '$.fields'))}
                elseif($field.declaration_order-ne$fieldMap[$field.field_name]){$errors.Add((New-ZOOSFixtureError 'FIELD_ORDER_INVALID' "Incorrect declaration order for '$($field.field_name)'" '$.fields'))}
                if($field.resolution_status-eq'UNRESOLVED'-and$field.PSObject.Properties['value']){$errors.Add((New-ZOOSFixtureError 'UNRESOLVED_HAS_VALUE' 'Unresolved field must omit value' '$.fields'))}
            }
            foreach($duplicate in @($Document.fields.field_name|Group-Object|Where-Object Count -gt 1)){$errors.Add((New-ZOOSFixtureError 'FIELD_DUPLICATE' "Duplicate field '$($duplicate.Name)'" '$.fields'))}
            if((@($Document.fields.declaration_order)-join'|')-ne(@($Document.fields.declaration_order|Sort-Object)-join'|')){$errors.Add((New-ZOOSFixtureError 'FIELD_ORDER_INVALID' 'Fields are not in declaration order' '$.fields'))}
        }
        'ResolutionTrace' {
            $ruleRegistry=Read-ZOOSRuntimeContractJson (Join-Path $RepositoryRoot 'runtime\registry\resolution_rule_registry.yaml')
            $precedenceRegistry=Read-ZOOSRuntimeContractJson (Join-Path $RepositoryRoot 'runtime\registry\precedence_registry.yaml')
            $ruleIds=@($ruleRegistry.rules.rule_id);$classes=@($precedenceRegistry.precedence.precedence_class)
            foreach($entry in @($Document.field_resolutions)){
                if($entry.resolution_rule_id-notin$ruleIds){$errors.Add((New-ZOOSFixtureError 'RULE_UNKNOWN' "Unknown rule '$($entry.resolution_rule_id)'" '$.field_resolutions'))}
                if($entry.precedence_class-notin$classes){$errors.Add((New-ZOOSFixtureError 'PRECEDENCE_UNKNOWN' "Unknown precedence '$($entry.precedence_class)'" '$.field_resolutions'))}
                $candidateKeys=@($entry.candidate_values|ForEach-Object{'{0:D8}|{1:D8}|{2:D8}'-f $_.precedence_rank,$_.source_order,$_.declaration_order})
                if(($candidateKeys-join'|')-ne(@($candidateKeys|Sort-Object)-join'|')){$errors.Add((New-ZOOSFixtureError 'CANDIDATE_ORDER_INVALID' 'Candidates are not ordered by precedence, source, and declaration order' '$.field_resolutions.candidate_values'))}
            }
            foreach($duplicate in @($Document.field_resolutions.field_name|Group-Object|Where-Object Count -gt 1)){$errors.Add((New-ZOOSFixtureError 'FIELD_RESOLUTION_DUPLICATE' "Duplicate resolution '$($duplicate.Name)'" '$.field_resolutions'))}
            if((@($Document.field_resolutions.declaration_order)-join'|')-ne(@($Document.field_resolutions.declaration_order|Sort-Object)-join'|')){$errors.Add((New-ZOOSFixtureError 'FIELD_RESOLUTION_ORDER_INVALID' 'Field resolutions are not in declaration order' '$.field_resolutions'))}
            if((@($Document.registry_versions.registry_name)-join'|')-ne(@($Document.registry_versions.registry_name|Sort-Object)-join'|')){$errors.Add((New-ZOOSFixtureError 'VERSION_ORDER_INVALID' 'Registry versions are not in canonical-name order' '$.registry_versions'))}
            foreach($conflict in @($Document.conflicts)){
                $resolution=@($Document.field_resolutions|Where-Object field_name -eq $conflict.field_name|Select-Object -First 1)
                $candidateIds=@($resolution.candidate_values.candidate_id)
                foreach($id in @($conflict.candidate_ids)){if($id -notin $candidateIds){$errors.Add((New-ZOOSFixtureError 'CONFLICT_CANDIDATE_MISSING' "Conflict candidate '$id' is not retained" '$.conflicts'))}}
            }
        }
        'ValidationReport' {
            $findings=@($Document.findings)
            $counts=@{info=0;warning=0;error=0;fatal=0;blocking=0}
            foreach($finding in $findings){if($counts.ContainsKey("$($finding.severity)")){$counts[$finding.severity]++};if($finding.blocking){$counts.blocking++}}
            if($Document.summary.total-ne$findings.Count-or$Document.summary.info-ne$counts.info-or$Document.summary.warning-ne$counts.warning-or$Document.summary.error-ne$counts.error-or$Document.summary.fatal-ne$counts.fatal-or$Document.summary.blocking-ne$counts.blocking){$errors.Add((New-ZOOSFixtureError 'SUMMARY_COUNT_MISMATCH' 'Summary does not equal findings' '$.summary'))}
            $blockingErrors=@($findings|Where-Object{$_.blocking -and $_.severity -in @('error','fatal')})
            if($Document.status-eq'invalid'-and$blockingErrors.Count-eq0){$errors.Add((New-ZOOSFixtureError 'INVALID_REQUIRES_BLOCKING' 'Invalid report requires a blocking error or fatal finding' '$.status'))}
            if($Document.status-eq'valid' -and @($findings|Where-Object blocking).Count){$errors.Add((New-ZOOSFixtureError 'VALID_PROHIBITS_BLOCKING' 'Valid report cannot contain a blocking finding' '$.status'))}
            $severityRank=@{info=1;warning=2;error=3;fatal=4}
            $findingKeys=@($findings|ForEach-Object{"$($severityRank[$_.severity])|$($_.field_path)|$($_.finding_id)"})
            if(($findingKeys-join'|')-ne(@($findingKeys|Sort-Object)-join'|')){$errors.Add((New-ZOOSFixtureError 'FINDING_ORDER_INVALID' 'Findings are not deterministically ordered' '$.findings'))}
        }
        'ExecutionRequest' {
            if($Document.authorization_status-eq'authorized' -and $Document.validation_status -in @('invalid','indeterminate')){$errors.Add((New-ZOOSFixtureError 'AUTHORIZED_REQUIRES_VALIDATION' 'Authorized request requires valid or warning-only validation' '$.validation_status'))}
            foreach($duplicate in @($Document.requested_operations.operation_order|Group-Object|Where-Object Count -gt 1)){$errors.Add((New-ZOOSFixtureError 'OPERATION_ORDER_DUPLICATE' "Duplicate operation order '$($duplicate.Name)'" '$.requested_operations'))}
            if((@($Document.requested_operations.operation_order)-join'|')-ne(@($Document.requested_operations.operation_order|Sort-Object)-join'|')){$errors.Add((New-ZOOSFixtureError 'OPERATION_ORDER_INVALID' 'Operations are not in declared order' '$.requested_operations'))}
        }
        'ExecutionContext' {
            if((@($Document.registry_versions.registry_name)-join'|')-ne(@($Document.registry_versions.registry_name|Sort-Object)-join'|')){$errors.Add((New-ZOOSFixtureError 'VERSION_ORDER_INVALID' 'Registry versions are not in canonical-name order' '$.registry_versions'))}
            if((@($Document.schema_versions.schema_name)-join'|')-ne(@($Document.schema_versions.schema_name|Sort-Object)-join'|')){$errors.Add((New-ZOOSFixtureError 'VERSION_ORDER_INVALID' 'Schema versions are not in canonical-name order' '$.schema_versions'))}
        }
    }
    @($errors)
}

function Invoke-ZOOSFixtureMutation {
    param($Document,[string]$Mutation)
    switch($Mutation){
        'REMOVE_INVOCATION_ID'{Remove-ZOOSRuntimeProperty $Document 'invocation_id'}
        'INVALID_RECEIVED_AT'{$Document.received_at='not-a-time'}
        'UNSUPPORTED_SOURCE_TYPE'{$Document.source_type='EMAIL'}
        'ADD_UNEXPECTED_PROPERTY'{Add-ZOOSRuntimeProperty $Document 'unexpected' 'value'}
        'REMOVE_PARSER_VERSION'{Remove-ZOOSRuntimeProperty $Document 'parser_version'}
        'INVALID_EXPLICIT_FIELDS'{Remove-ZOOSRuntimeProperty $Document.explicit_fields[0] 'field_name'}
        'MALFORMED_DIAGNOSTIC'{$Document.parser_diagnostics=@([pscustomobject]@{diagnostic_id='D-1';severity='CRITICAL';code='BAD';message='bad'})}
        'INVALID_DUPLICATE_DECLARATION'{$Document|Add-Member duplicate_declarations @([pscustomobject]@{field_name='level';declarations=@([pscustomobject]@{value='L2';source_order=1})}) -Force}
        'REMOVE_EXPLICIT_SOURCE_LOCATION'{Remove-ZOOSRuntimeProperty $Document.explicit_fields[0] 'source_location'}
        'EMPTY_EXPLICIT_SOURCE_LOCATION'{$Document.explicit_fields[0].source_location=''}
        'REMOVE_MANIFEST_VERSION'{Remove-ZOOSRuntimeProperty $Document 'manifest_version'}
        'UNKNOWN_CANONICAL_FIELD'{$Document.fields[0].field_name='invented_field'}
        'INVALID_FIELD_PROVENANCE'{$Document.fields[0].value_state='PLAUSIBLE'}
        'REMOVE_TRACE_REFERENCE'{Remove-ZOOSRuntimeProperty $Document 'resolution_trace_reference'}
        'UNKNOWN_RULE_ID'{$Document.field_resolutions[0].resolution_rule_id='INV-UNKNOWN-999'}
        'UNKNOWN_PRECEDENCE_CLASS'{$Document.field_resolutions[0].precedence_class='UNKNOWN_CLASS'}
        'DUPLICATE_FIELD_RESOLUTION'{$Document.field_resolutions=@($Document.field_resolutions[0],(Copy-ZOOSRuntimeFixture $Document.field_resolutions[0]))}
        'INVALID_REGISTRY_VERSION'{Remove-ZOOSRuntimeProperty $Document.registry_versions[0] 'registry_version'}
        'OMIT_CONFLICT_CANDIDATE'{$Document.field_resolutions[0].resolution_status='CONFLICT';$Document.field_resolutions[0].candidate_values[0].disposition='CONFLICT';$Document.conflicts=@([pscustomobject]@{field_name='request';candidate_ids=@('CAND-001','CAND-MISSING');reason='Equal precedence'})}
        'INVALID_REPORT_STATUS'{$Document.status='accepted'}
        'INVALID_FINDING_SEVERITY'{$Document.findings=@([pscustomobject]@{finding_id='F-1';severity='critical';code='BAD';message='bad';field_path='$';blocking=$false});$Document.summary.total=1}
        'SUMMARY_COUNT_MISMATCH'{$Document.summary.total=1}
        'INVALID_WITHOUT_BLOCKING'{$Document.status='invalid'}
        'VALID_WITH_BLOCKING'{$Document.findings=@([pscustomobject]@{finding_id='F-1';severity='error';code='BLOCK';message='blocking';field_path='$';blocking=$true});$Document.summary.total=1;$Document.summary.error=1;$Document.summary.blocking=1}
        'AUTHORIZED_INVALID_REPORT'{$Document.validation_status='invalid'}
        'REMOVE_CONTEXT_REFERENCE'{Remove-ZOOSRuntimeProperty $Document 'execution_context_reference'}
        'EMPTY_OPERATIONS'{$Document.requested_operations=@()}
        'INVALID_AUTHORIZATION_STATUS'{$Document.authorization_status='ready'}
        'UNSUPPORTED_ENVIRONMENT'{$Document.environment='LOCAL'}
        'REMOVE_RUNTIME_VERSION'{Remove-ZOOSRuntimeProperty $Document 'runtime_version'}
        'MALFORMED_REGISTRY_VERSION'{Remove-ZOOSRuntimeProperty $Document.registry_versions[0] 'registry_version'}
        'ADD_SECRET_FIELD'{Add-ZOOSRuntimeProperty $Document 'api_secret' 'prohibited'}
        'INVALID_CREATED_AT'{$Document.created_at='yesterday'}
        default{throw "Unknown runtime fixture mutation: $Mutation"}
    }
}

$fixtureRoot=Join-Path $root 'validation\fixtures\runtime_contracts'
$invalidSets=@(Get-ChildItem -LiteralPath $fixtureRoot -Filter '*.invalid.json'|Sort-Object Name)
$validFiles=@(Get-ChildItem -LiteralPath $fixtureRoot -Filter '*.valid.json'|Sort-Object Name)
$executed=0
foreach($validFile in $validFiles){
    $document=Read-ZOOSRuntimeContractJson $validFile.FullName
    $schemaName=($validFile.BaseName-replace'\.valid$','')+'.schema.yaml'
    $schema=Read-ZOOSRuntimeContractJson (Join-Path $root "runtime\schemas\$schemaName")
    $errors=@(Test-ZOOSRuntimeContractObject $document $schema)
    if($errors.Count){throw "Fixture=$($validFile.Name) Contract=$($document.contract_name) Expected=VALID Actual=INVALID ValidationError=$($errors|ConvertTo-Json -Compress)"}
    if($document.contract_name-eq'ParsedInvocation'){
        foreach($compatibleVersion in @('1.0.0','1.1.0')){
            $compatible=Copy-ZOOSRuntimeFixture $document
            $compatible.contract_version=$compatibleVersion
            Remove-ZOOSRuntimeProperty $compatible.explicit_fields[0] 'source_location'
            $compatibilityErrors=@(Test-ZOOSRuntimeContractObject $compatible $schema)
            if($compatibilityErrors.Count){throw "Contract=ParsedInvocation Version=$compatibleVersion Expected=VALID Actual=INVALID ValidationError=$($compatibilityErrors|ConvertTo-Json -Compress)"}
        }
    }
    $executed++
}
foreach($setFile in $invalidSets){
    $set=Read-ZOOSRuntimeContractJson $setFile.FullName
    $schema=Read-ZOOSRuntimeContractJson (Join-Path $root $set.schema)
    foreach($case in @($set.cases)){
        $document=Copy-ZOOSRuntimeFixture (Read-ZOOSRuntimeContractJson (Join-Path $fixtureRoot $set.base_fixture))
        Invoke-ZOOSFixtureMutation $document $case.mutation
        $errors=@(Test-ZOOSRuntimeContractObject $document $schema)
        if(-not$errors.Count){throw "Fixture=$($setFile.Name) Case=$($case.case) Contract=$($set.contract) Expected=INVALID Actual=VALID ValidationError=none"}
        if($case.expected_code -notin @($errors.code)){throw "Fixture=$($setFile.Name) Case=$($case.case) Contract=$($set.contract) Expected=$($case.expected_code) Actual=$(@($errors.code)-join',') ValidationError=$($errors|ConvertTo-Json -Compress)"}
        $executed++
    }
}
if($validFiles.Count-ne7-or$invalidSets.Count-ne7){throw "Fixture discovery incomplete: valid=$($validFiles.Count) invalid_sets=$($invalidSets.Count)"}
"PASS: $executed runtime contract fixture cases ($($validFiles.Count) valid, $($executed-$validFiles.Count) invalid)"
