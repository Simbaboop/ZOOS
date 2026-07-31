. (Join-Path $PSScriptRoot 'New-ZOOSRawInvocation.ps1')
. (Join-Path $PSScriptRoot 'Test-ZOOSRawInvocation.ps1')

function Parse-ZOOSInvocation {
    [CmdletBinding(DefaultParameterSetName='Contract')]
    param(
        [Parameter(Mandatory,Position=0,ParameterSetName='Contract')]$RawInvocation,
        [Parameter(Mandatory,Position=0,ParameterSetName='Legacy')][string]$Request,
        [Parameter(ParameterSetName='Legacy')][string]$Level,
        [Parameter(ParameterSetName='Legacy')][string]$Geography,
        [Parameter(ParameterSetName='Legacy')][string]$Domain,
        [Parameter(ParameterSetName='Legacy')][string]$OpportunityType,
        [Parameter(ParameterSetName='Legacy')][string]$Direction,
        [Parameter(ParameterSetName='Legacy')][string]$Depth,
        [Parameter(ParameterSetName='Legacy')][string]$CouncilPreference,
        [Parameter(ParameterSetName='Legacy')][string[]]$ExplicitEngines,
        [Parameter(ParameterSetName='Legacy')][string]$OutputPreference
    )
    if($PSCmdlet.ParameterSetName-eq'Legacy'){
        $legacy=[ordered]@{request=$Request}
        foreach($pair in @(@('level',$Level),@('geography',$Geography),@('domain',$Domain),@('opportunity_type',$OpportunityType),@('direction',$Direction),@('depth',$Depth),@('council_preference',$CouncilPreference),@('output_preference',$OutputPreference))){
            if(-not[string]::IsNullOrWhiteSpace("$($pair[1])")){$legacy[$pair[0]]=$pair[1]}
        }
        if($ExplicitEngines){$legacy.explicit_engines=@($ExplicitEngines)}
        $RawInvocation=New-ZOOSRawInvocation -RawContent ($legacy|ConvertTo-Json -Depth 8 -Compress) -SourceType DIRECT -ContentType application/json -Encoding UTF-8
    }

    $rawValidation=Test-ZOOSRawInvocation $RawInvocation
    $diagnostics=[System.Collections.Generic.List[object]]::new()
    $explicit=[System.Collections.Generic.List[object]]::new()
    $unresolved=[System.Collections.Generic.List[object]]::new()
    $duplicates=[System.Collections.Generic.List[object]]::new()
    $unknown=[System.Collections.Generic.List[string]]::new()
    $locations=[System.Collections.Generic.List[object]]::new()
    $directives=[System.Collections.Generic.List[string]]::new()
    $candidateSignals=[System.Collections.Generic.List[object]]::new()

    function Add-ParseDiagnostic {
        param([string]$Severity,[string]$Code,[string]$Message,[bool]$Blocking,[string]$Field,[string]$Location,$Basis)
        $diagnosticSequence=$diagnostics.Count+1
        $item=[ordered]@{
            diagnostic_id=('PARSE-{0:D4}'-f$diagnosticSequence)
            severity=$Severity
            code=$Code
            message=$Message
            blocking=$Blocking
        }
        if($Location){$item.source_location=$Location}
        if($Field){$item.affected_field=$Field;$item.field_path="$.explicit_fields.$Field"}
        if($null-ne$Basis){$item.basis=$Basis}
        $diagnostics.Add([pscustomobject]$item)
    }

    if($rawValidation.validation_status-ne'VALID'){
        foreach($error in $rawValidation.errors){
            Add-ParseDiagnostic 'ERROR' 'ZOOS_PARSE_INVALID_INPUT' 'RawInvocation failed contract validation.' $true $null $error.path ([pscustomobject]@{validation_code=$error.code})
        }
        return [pscustomobject][ordered]@{
            contract_name='ParsedInvocation';contract_version='1.2.0'
            invocation_id=$(if($RawInvocation.PSObject.Properties['invocation_id']){"$($RawInvocation.invocation_id)"}else{'INVALID-INVOCATION'})
            raw_invocation_reference=$(if($RawInvocation.PSObject.Properties['invocation_id']){"$($RawInvocation.invocation_id)"}else{'INVALID-INVOCATION'})
            parser_version='1.1.0';parsed_at=[DateTime]::UtcNow.ToString('o')
            explicit_fields=@();unresolved_tokens=@();parser_diagnostics=@($diagnostics)
            parse_metadata=[pscustomobject][ordered]@{normalized_request='';candidate_signals=@()}
        }
    }

    $content="$($RawInvocation.raw_content)"
    $known=@('request','level','geography','domain','opportunity_type','direction','depth','council_preference','explicit_engines','output_preference')
    $allowedLevels=@('L1','L2','L3','L4','L5')
    $allowedCouncil=@('required','optional','off')
    $declarations=[System.Collections.Generic.List[object]]::new()
    $sourceOrder=0
    $trimmed=$content.TrimStart()
    if([string]::IsNullOrWhiteSpace($content)){
        Add-ParseDiagnostic 'ERROR' 'ZOOS_PARSE_INVALID_INPUT' 'Invocation content is empty.' $true 'request' 'raw_content' ([pscustomobject]@{reason='EMPTY_CONTENT'})
    } elseif($trimmed.StartsWith('{')){
        try{
            $pairs=[regex]::Matches($content,'(?s)"(?<key>[^"\\]+)"\s*:\s*(?<value>"(?:\\.|[^"])*"|\[(?:.*?)\]|true|false|null|-?\d+(?:\.\d+)?)')
            if(-not$pairs.Count){throw 'No JSON declarations were recognized.'}
            foreach($pair in $pairs){
                $sourceOrder++;$key=$pair.Groups['key'].Value;$token=$pair.Groups['value'].Value
                try{$value=("{`"v`":$token}"|ConvertFrom-Json).v}catch{$value=$token}
                $declarations.Add([pscustomobject]@{field_name=$key;value=$value;source_order=$sourceOrder;location="json:$($pair.Index)"})
            }
        }catch{
            Add-ParseDiagnostic 'ERROR' 'ZOOS_PARSE_INVALID_INPUT' 'JSON invocation could not be parsed.' $true $null 'raw_content' ([pscustomobject]@{reason='MALFORMED_JSON'})
        }
    } elseif($content-match'(?m)^[A-Za-z_][A-Za-z0-9_]*\s*:'){
        $lineNumber=0;$activeList=$null
        foreach($line in ($content-split"`r?`n")){
            $lineNumber++
            if([string]::IsNullOrWhiteSpace($line)-or$line-match'^\s*#'){continue}
            if($line-match'^([A-Za-z_][A-Za-z0-9_]*):\s*(.*)$'){
                $key=$Matches[1];$value=$Matches[2].Trim().Trim('"').Trim("'");$sourceOrder++
                if($value-eq''){$value=@();$activeList=$key}else{$activeList=$null}
                $declarations.Add([pscustomobject]@{field_name=$key;value=$value;source_order=$sourceOrder;location="line:$lineNumber"})
            }elseif($activeList-and$line-match'^\s*-\s*(.+)$'){
                $entry=$declarations[$declarations.Count-1];$entry.value=@($entry.value)+$Matches[1].Trim().Trim('"').Trim("'")
            }else{
                $sourceOrder++;$unresolved.Add([pscustomobject]@{token=$line.Trim();source_order=$sourceOrder;reason='Unsupported invocation syntax'})
                Add-ParseDiagnostic 'WARNING' 'ZOOS_PARSE_UNRESOLVED_TOKEN' 'Invocation token was not recognized.' $false $null "line:$lineNumber" ([pscustomobject]@{token=$line.Trim()})
            }
        }
    } else {
        $declarations.Add([pscustomobject]@{field_name='request';value=$content;source_order=1;location='raw_content'})
    }

    foreach($declaration in $declarations){
        $field="$($declaration.field_name)"
        if($field-notin$known){
            $unknown.Add($field)
            Add-ParseDiagnostic 'WARNING' 'ZOOS_PARSE_UNKNOWN_FIELD' "Unknown explicit field '$field' was retained." $false $field $declaration.location ([pscustomobject]@{value=$declaration.value})
        }
        $explicit.Add([pscustomobject][ordered]@{field_name=$field;value=$declaration.value;source_order=$declaration.source_order;source_location="$($declaration.location)"})
        $locations.Add([pscustomobject][ordered]@{field_name=$field;location=$declaration.location})
        if($field-in$known){$directives.Add($field)}
        if($field-eq'level'-and"$($declaration.value)"-notin$allowedLevels){
            Add-ParseDiagnostic 'ERROR' 'ZOOS_PARSE_INVALID_EXPLICIT_VALUE' 'Explicit level is malformed.' $true $field $declaration.location ([pscustomobject]@{allowed_values=$allowedLevels;observed_value=$declaration.value})
        }
        if($field-eq'council_preference'-and"$($declaration.value)"-notin$allowedCouncil){
            Add-ParseDiagnostic 'ERROR' 'ZOOS_PARSE_INVALID_EXPLICIT_VALUE' 'Explicit council preference is malformed.' $true $field $declaration.location ([pscustomobject]@{allowed_values=$allowedCouncil;observed_value=$declaration.value})
        }
    }
    foreach($group in @($declarations|Group-Object field_name|Where-Object Count -gt 1|Sort-Object{$_.Group[0].source_order})){
        $items=@($group.Group|Sort-Object source_order|ForEach-Object{[pscustomobject][ordered]@{value=$_.value;source_order=$_.source_order}})
        $duplicates.Add([pscustomobject][ordered]@{field_name=$group.Name;declarations=$items})
        Add-ParseDiagnostic 'WARNING' 'ZOOS_PARSE_DUPLICATE_DECLARATION' "Field '$($group.Name)' was declared more than once." $false $group.Name $group.Group[0].location ([pscustomobject]@{declaration_count=$group.Count})
        if(@($items.value|ForEach-Object{"$_"}|Select-Object -Unique).Count -gt 1){
            Add-ParseDiagnostic 'ERROR' 'ZOOS_PARSE_CONTRADICTORY_EXPLICIT_INPUT' "Field '$($group.Name)' has contradictory explicit declarations." $true $group.Name $group.Group[0].location ([pscustomobject]@{values=@($items.value)})
        }
    }

    $requestDeclaration=@($declarations|Where-Object field_name -eq 'request'|Select-Object -First 1)
    $requestText=if($requestDeclaration.Count){"$($requestDeclaration[0].value)"}else{''}
    if(-not$requestDeclaration.Count){
        Add-ParseDiagnostic 'ERROR' 'ZOOS_PARSE_INVALID_INPUT' 'An explicit request is required.' $true 'request' 'raw_content' ([pscustomobject]@{reason='REQUEST_OMITTED'})
    }
    $signalPatterns=[ordered]@{
        geography='\b(Georgia|Zimbabwe|United States|USA|UK|United Kingdom|Africa)\b'
        application='\b(GinzaAIpro|Chisimbiso(?:\s+Core)?|SIMYLE|Generic(?:\s+(?:runtime|application|ZOOS))?)\b'
        decision_requested='\b(test|validate|experiment|reject|decline|route|refer|monitor|watch)\b'
        complexity='\b(regulated|irreversible|constitutional|compare|comparative|cross-sector)\b'
    }
    foreach($field in $signalPatterns.Keys){
        foreach($match in [regex]::Matches($requestText,$signalPatterns[$field],[Text.RegularExpressions.RegexOptions]::IgnoreCase)){
            $candidateSignals.Add([pscustomobject][ordered]@{field_name=$field;literal=$match.Value;source_order=$candidateSignals.Count+1;accepted=$false;source_location="request:$($match.Index)"})
        }
    }
    $metadata=[ordered]@{
        normalized_request=($requestText.Trim()-replace'\s+',' ')
        candidate_signals=@($candidateSignals)
    }
    [pscustomobject][ordered]@{
        contract_name='ParsedInvocation'
        contract_version='1.2.0'
        invocation_id="$($RawInvocation.invocation_id)"
        raw_invocation_reference="$($RawInvocation.invocation_id)"
        parser_version='1.1.0'
        parsed_at=[DateTime]::UtcNow.ToString('o')
        explicit_fields=@($explicit|Sort-Object source_order)
        unresolved_tokens=@($unresolved|Sort-Object source_order)
        recognized_directives=@($directives|Select-Object -Unique)
        duplicate_declarations=@($duplicates)
        unknown_fields=@($unknown|Select-Object -Unique)
        source_locations=@($locations|Sort-Object {$_.location},field_name)
        parser_diagnostics=@($diagnostics|Sort-Object @{Expression={switch($_.severity){'ERROR'{1}'WARNING'{2}default{3}}}},code,affected_field,diagnostic_id)
        parse_metadata=[pscustomobject]$metadata
    }
}
