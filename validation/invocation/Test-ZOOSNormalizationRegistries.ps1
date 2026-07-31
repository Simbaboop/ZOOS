$ErrorActionPreference = 'Stop'

function New-ZOOSRegistryError {
    param([string]$Code,[string]$Message,[string]$Path)
    [pscustomobject][ordered]@{ code=$Code; message=$Message; path=$Path }
}

function Get-ZOOSJsonDocument {
    param([Parameter(Mandatory)][string]$Path)
    Get-Content -LiteralPath $Path -Raw -Encoding utf8 | ConvertFrom-Json
}

function Test-ZOOSJsonSchemaNode {
    param($Value,$Schema,[string]$Path='$')
    $issues = [System.Collections.Generic.List[string]]::new()
    $types = @($Schema.type)
    if ($types.Count) {
        $actual = if ($null -eq $Value) {'null'}
            elseif ($Value -is [string]) {'string'}
            elseif ($Value -is [bool]) {'boolean'}
            elseif ($Value -is [byte] -or $Value -is [int16] -or $Value -is [int32] -or $Value -is [int64]) {'integer'}
            elseif ($Value -is [decimal] -or $Value -is [double] -or $Value -is [single]) {'number'}
            elseif ($Value -is [System.Array]) {'array'}
            elseif ($Value -is [pscustomobject] -or $Value -is [System.Collections.IDictionary]) {'object'}
            else {'unknown'}
        if ($actual -eq 'integer' -and 'number' -in $types) {$actual='number'}
        if ($actual -notin $types) {
            $issues.Add("$Path expected $($types -join '|'), got $actual")
            return $issues
        }
    }
    if ($null -eq $Value) { return $issues }
    if ($Schema.PSObject.Properties['enum'] -and $Value -notin @($Schema.enum)) {$issues.Add("$Path has unknown value '$Value'")}
    if ($Value -is [string]) {
        if ($Schema.PSObject.Properties['minLength'] -and $Value.Length -lt $Schema.minLength) {$issues.Add("$Path is shorter than $($Schema.minLength)")}
        if ($Schema.PSObject.Properties['pattern'] -and $Value -notmatch $Schema.pattern) {$issues.Add("$Path does not match $($Schema.pattern)")}
    }
    if ($Value -is [System.Array]) {
        if ($Schema.PSObject.Properties['minItems'] -and $Value.Count -lt $Schema.minItems) {$issues.Add("$Path has fewer than $($Schema.minItems) items")}
        if ($Schema.PSObject.Properties['items']) {
            for($i=0;$i -lt $Value.Count;$i++) {
                foreach($issue in @(Test-ZOOSJsonSchemaNode $Value[$i] $Schema.items "$Path[$i]")) {$issues.Add($issue)}
            }
        }
    }
    if ($Value -is [int16] -or $Value -is [int32] -or $Value -is [int64] -or $Value -is [byte]) {
        if ($Schema.PSObject.Properties['minimum'] -and $Value -lt $Schema.minimum) {$issues.Add("$Path is less than $($Schema.minimum)")}
    }
    if ($Value -is [pscustomobject] -or $Value -is [System.Collections.IDictionary]) {
        $names = @($Value.PSObject.Properties.Name)
        foreach($required in @($Schema.required)) {
            if ($required -notin $names) {$issues.Add("$Path is missing '$required'")}
        }
        if ($Schema.additionalProperties -eq $false -and $Schema.PSObject.Properties['properties']) {
            $known = @($Schema.properties.PSObject.Properties.Name)
            foreach($name in $names) {if ($name -notin $known) {$issues.Add("$Path has undocumented property '$name'")}}
        }
        if ($Schema.PSObject.Properties['properties']) {
            foreach($property in $Schema.properties.PSObject.Properties) {
                if ($property.Name -in $names) {
                    foreach($issue in @(Test-ZOOSJsonSchemaNode $Value.($property.Name) $property.Value "$Path.$($property.Name)")) {$issues.Add($issue)}
                }
            }
        }
    }
    $issues
}

function Test-ZOOSNormalizationRegistries {
    [CmdletBinding()]
    param(
        [string]$RepositoryRoot=(Split-Path (Split-Path $PSScriptRoot)),
        $RegistrySet
    )
    $errors = [System.Collections.Generic.List[object]]::new()
    $registryRoot = Join-Path $RepositoryRoot 'runtime\registry'
    $schemaRoot = Join-Path $RepositoryRoot 'runtime\schemas'
    $definitions = @(
        @{Name='manifest_field';File='manifest_field_registry.yaml';Schema='manifest_field_registry.schema.yaml'},
        @{Name='resolution_rule';File='resolution_rule_registry.yaml';Schema='resolution_rule_registry.schema.yaml'},
        @{Name='precedence';File='precedence_registry.yaml';Schema='precedence_registry.schema.yaml'}
    )
    $loaded = [ordered]@{}
    foreach($definition in $definitions) {
        $registryPath = Join-Path $registryRoot $definition.File
        $schemaPath = Join-Path $schemaRoot $definition.Schema
        if ($null -ne $RegistrySet) {
            $document = $RegistrySet.($definition.Name)
        } elseif (-not (Test-Path -LiteralPath $registryPath)) {
            $errors.Add((New-ZOOSRegistryError 'ZOOS-REG-001' 'Registry file missing' $registryPath))
            continue
        } else {
            try {$document=Get-ZOOSJsonDocument $registryPath} catch {$errors.Add((New-ZOOSRegistryError 'ZOOS-REG-002' "Registry cannot be parsed: $($_.Exception.Message)" $registryPath));continue}
        }
        if (-not (Test-Path -LiteralPath $schemaPath)) {
            $errors.Add((New-ZOOSRegistryError 'ZOOS-REG-001' 'Registry schema file missing' $schemaPath))
            continue
        }
        try {$schema=Get-ZOOSJsonDocument $schemaPath} catch {$errors.Add((New-ZOOSRegistryError 'ZOOS-REG-002' "Schema cannot be parsed: $($_.Exception.Message)" $schemaPath));continue}
        $schemaIssues=@(Test-ZOOSJsonSchemaNode $document $schema)
        foreach($issue in $schemaIssues) {$errors.Add((New-ZOOSRegistryError 'ZOOS-REG-002' $issue $definition.File))}
        $loaded[$definition.Name]=$document
        foreach($metadata in @('schema_version','registry_version','effective_date','status')) {
            if (-not $document.PSObject.Properties[$metadata] -or [string]::IsNullOrWhiteSpace("$($document.$metadata)")) {
                $code=if($metadata -eq 'registry_version'){'ZOOS-REG-012'}else{'ZOOS-REG-003'}
                $errors.Add((New-ZOOSRegistryError $code "Registry metadata missing: $metadata" $definition.File))
            }
        }
        if ($document.PSObject.Properties['status'] -and $document.status -notin @('DRAFT','ACTIVE','DEPRECATED')) {
            $errors.Add((New-ZOOSRegistryError 'ZOOS-REG-010' "Invalid registry status: $($document.status)" $definition.File))
        }
    }
    if ($loaded.manifest_field) {
        $fieldNames=@($loaded.manifest_field.fields.field_name)
        $fieldOrders=@($loaded.manifest_field.fields.field_order)
        foreach($duplicate in @($fieldNames|Group-Object|Where-Object Count -gt 1)) {$errors.Add((New-ZOOSRegistryError 'ZOOS-REG-004' "Duplicate field name: $($duplicate.Name)" 'manifest_field_registry.yaml'))}
        foreach($duplicate in @($fieldOrders|Group-Object|Where-Object Count -gt 1)) {$errors.Add((New-ZOOSRegistryError 'ZOOS-REG-005' "Duplicate field order: $($duplicate.Name)" 'manifest_field_registry.yaml'))}
        foreach($field in @($loaded.manifest_field.fields)) {
            if (-not $field.PSObject.Properties['value_production_mode']) {
                $errors.Add((New-ZOOSRegistryError 'ZOOS-REG-015' "Field is missing value_production_mode: $($field.field_name)" "fields.$($field.field_name)"))
            } elseif ($field.value_production_mode -notin @('RESOLVED','CONSTRUCTED')) {
                $errors.Add((New-ZOOSRegistryError 'ZOOS-REG-016' "Invalid value_production_mode for $($field.field_name): $($field.value_production_mode)" "fields.$($field.field_name)"))
            }
        }
        $councilFields=@($loaded.manifest_field.fields|Where-Object field_name -eq 'council_mode')
        if($councilFields.Count-ne1-or(@($councilFields[0].allowed_values)-join'|')-ne'REQUIRED|OPTIONAL|OFF'){
            $errors.Add((New-ZOOSRegistryError 'ZOOS-REG-026' 'council_mode must own exactly REQUIRED, OPTIONAL, and OFF in deterministic order' 'fields.council_mode.allowed_values'))
        }
        if ($loaded.manifest_field.PSObject.Properties['registry_version'] -and
            -not [string]::IsNullOrWhiteSpace("$($loaded.manifest_field.registry_version)") -and
            [version]$loaded.manifest_field.registry_version -lt [version]'1.2.0') {
            $errors.Add((New-ZOOSRegistryError 'ZOOS-REG-024' 'Council target-vocabulary semantics require Manifest Field Registry version 1.2.0 or newer' 'manifest_field_registry.yaml'))
        }
    }
    if ($loaded.precedence) {
        $classes=@($loaded.precedence.precedence.precedence_class)
        $ranks=@($loaded.precedence.precedence.precedence_rank)
        foreach($duplicate in @($classes|Group-Object|Where-Object Count -gt 1)) {$errors.Add((New-ZOOSRegistryError 'ZOOS-REG-014' "Duplicate precedence class: $($duplicate.Name)" 'precedence_registry.yaml'))}
        foreach($duplicate in @($ranks|Group-Object|Where-Object Count -gt 1)) {$errors.Add((New-ZOOSRegistryError 'ZOOS-REG-009' "Duplicate precedence rank: $($duplicate.Name)" 'precedence_registry.yaml'))}
        if (-not $loaded.precedence.PSObject.Properties['rank_direction'] -or $loaded.precedence.rank_direction -ne 'LOWER_NUMBER_HIGHER_AUTHORITY') {
            $errors.Add((New-ZOOSRegistryError 'ZOOS-REG-013' 'Precedence direction undefined or unsupported' 'precedence_registry.yaml'))
        }
    }
    if ($loaded.resolution_rule) {
        $ruleIds=@($loaded.resolution_rule.rules.rule_id)
        foreach($duplicate in @($ruleIds|Group-Object|Where-Object Count -gt 1)) {$errors.Add((New-ZOOSRegistryError 'ZOOS-REG-006' "Duplicate rule identifier: $($duplicate.Name)" 'resolution_rule_registry.yaml'))}
        $activeGenericRules=@($loaded.resolution_rule.rules|Where-Object{$_.rule_status -eq 'ACTIVE' -and $_.rule_scope -eq 'GENERIC_RESOLVED_FIELDS'})
        if ($activeGenericRules.Count -ne 1) {
            $errors.Add((New-ZOOSRegistryError 'ZOOS-REG-018' "Exactly one active generic unresolved-preservation rule is required; found $($activeGenericRules.Count)" 'resolution_rule_registry.yaml'))
        }
        foreach($rule in @($loaded.resolution_rule.rules)) {
            if ($rule.rule_status -notin @('ACTIVE','DEPRECATED','SUPERSEDED','RETIRED')) {$errors.Add((New-ZOOSRegistryError 'ZOOS-REG-011' "Invalid rule status: $($rule.rule_status)" "rules.$($rule.rule_id)"))}
            if ($rule.rule_scope -eq 'FIELD') {
                if (-not $rule.PSObject.Properties['target_field'] -or [string]::IsNullOrWhiteSpace("$($rule.target_field)")) {
                    $errors.Add((New-ZOOSRegistryError 'ZOOS-REG-019' "FIELD rule is missing target_field: $($rule.rule_id)" "rules.$($rule.rule_id)"))
                } elseif ($loaded.manifest_field -and $rule.target_field -notin @($loaded.manifest_field.fields.field_name)) {
                    $errors.Add((New-ZOOSRegistryError 'ZOOS-REG-007' "Unknown target field: $($rule.target_field)" "rules.$($rule.rule_id)"))
                } elseif ($loaded.manifest_field) {
                    $target=@($loaded.manifest_field.fields|Where-Object field_name -eq $rule.target_field|Select-Object -First 1)
                    if ($target.Count -and $target[0].value_production_mode -ne 'RESOLVED') {
                        $errors.Add((New-ZOOSRegistryError 'ZOOS-REG-017' "Ordinary rule targets CONSTRUCTED field: $($rule.target_field)" "rules.$($rule.rule_id)"))
                    }
                }
                if (-not $rule.PSObject.Properties['precedence_class'] -or [string]::IsNullOrWhiteSpace("$($rule.precedence_class)")) {
                    $errors.Add((New-ZOOSRegistryError 'ZOOS-REG-020' "FIELD rule is missing candidate precedence: $($rule.rule_id)" "rules.$($rule.rule_id)"))
                } elseif ($loaded.precedence -and $rule.precedence_class -notin @($loaded.precedence.precedence.precedence_class)) {
                    $errors.Add((New-ZOOSRegistryError 'ZOOS-REG-008' "Unknown precedence class: $($rule.precedence_class)" "rules.$($rule.rule_id)"))
                }
            } elseif ($rule.rule_scope -eq 'GENERIC_RESOLVED_FIELDS') {
                if ($rule.PSObject.Properties['target_field']) {
                    $errors.Add((New-ZOOSRegistryError 'ZOOS-REG-021' "Generic unresolved rule must not fabricate target_field: $($rule.rule_id)" "rules.$($rule.rule_id)"))
                }
                if ($rule.PSObject.Properties['precedence_class']) {
                    $errors.Add((New-ZOOSRegistryError 'ZOOS-REG-022' "Generic unresolved rule must not use candidate precedence: $($rule.rule_id)" "rules.$($rule.rule_id)"))
                }
                $requiredPreservation=@('FIELD_IDENTITY','CANDIDATE_PROVENANCE','UNRESOLVED_REASON')
                $actualPreservation=@()
                if ($rule.PSObject.Properties['preserves']) {$actualPreservation=@($rule.preserves)}
                $genericValid=(
                    $rule.resolution_action -eq 'DECLARE_UNRESOLVED' -and
                    $rule.trigger_conditions.operator -eq 'NO_ELIGIBLE_VALUE' -and
                    $rule.trigger_conditions.input -eq 'current_field' -and
                    $rule.PSObject.Properties['fail_closed_when_required'] -and
                    $rule.fail_closed_when_required -eq $true -and
                    (@($requiredPreservation|Where-Object{$_ -notin $actualPreservation}).Count -eq 0) -and
                    $actualPreservation.Count -eq $requiredPreservation.Count
                )
                if (-not $genericValid) {
                    $errors.Add((New-ZOOSRegistryError 'ZOOS-REG-023' "Generic unresolved rule does not preserve the governed unresolved outcome: $($rule.rule_id)" "rules.$($rule.rule_id)"))
                }
            } else {
                $errors.Add((New-ZOOSRegistryError 'ZOOS-REG-025' "Unknown or unsafe rule_scope: $($rule.rule_scope)" "rules.$($rule.rule_id)"))
            }
        }
        $councilRules=@($loaded.resolution_rule.rules|Where-Object rule_id -eq 'INV-EXPLICIT-COUNCIL-001')
        if($councilRules.Count-ne1){
            $errors.Add((New-ZOOSRegistryError 'ZOOS-REG-027' "Exactly one INV-EXPLICIT-COUNCIL-001 rule is required; found $($councilRules.Count)" 'rules.INV-EXPLICIT-COUNCIL-001'))
        } else {
            $councilRule=$councilRules[0]
            if($councilRule.rule_scope-ne'FIELD'-or$councilRule.target_field-ne'council_mode'-or$councilRule.trigger_conditions.input-ne'council_preference'-or$councilRule.resolution_action-ne'ASSIGN_CANDIDATE'-or$councilRule.precedence_class-ne'VALID_USER_SUPPLIED'){
                $errors.Add((New-ZOOSRegistryError 'ZOOS-REG-033' 'Explicit Council rule shape differs from the governed FIELD mapping boundary' 'rules.INV-EXPLICIT-COUNCIL-001'))
            }
            $mappingProperty=$councilRule.PSObject.Properties['value_mapping']
            $mappings=@()
            if($null-eq$mappingProperty){
                $errors.Add((New-ZOOSRegistryError 'ZOOS-REG-027' 'Explicit Council rule is missing value_mapping' 'rules.INV-EXPLICIT-COUNCIL-001.value_mapping'))
            } else {
                $mappings=@($mappingProperty.Value)
            }
            $wellFormed=[System.Collections.Generic.List[object]]::new()
            foreach($mapping in $mappings){
                if(-not$mapping.PSObject.Properties['source_value']-or-not$mapping.PSObject.Properties['target_value']-or[string]::IsNullOrWhiteSpace("$($mapping.source_value)")-or[string]::IsNullOrWhiteSpace("$($mapping.target_value)")){
                    $errors.Add((New-ZOOSRegistryError 'ZOOS-REG-032' 'Council mapping item requires non-empty source_value and target_value' 'rules.INV-EXPLICIT-COUNCIL-001.value_mapping'))
                } else {
                    $wellFormed.Add($mapping)
                }
            }
            foreach($duplicate in @($wellFormed|Group-Object source_value|Where-Object Count -gt 1)){
                $targets=@($duplicate.Group.target_value|Select-Object -Unique)
                $code=if($targets.Count-gt1){'ZOOS-REG-029'}else{'ZOOS-REG-028'}
                $message=if($targets.Count-gt1){"Ambiguous Council source mapping: $($duplicate.Name)"}else{"Duplicate Council source mapping: $($duplicate.Name)"}
                $errors.Add((New-ZOOSRegistryError $code $message 'rules.INV-EXPLICIT-COUNCIL-001.value_mapping'))
            }
            foreach($duplicate in @($wellFormed|Group-Object target_value|Where-Object Count -gt 1)){
                $errors.Add((New-ZOOSRegistryError 'ZOOS-REG-030' "Council mapping is not one-to-one at target: $($duplicate.Name)" 'rules.INV-EXPLICIT-COUNCIL-001.value_mapping'))
            }
            $councilField=@($loaded.manifest_field.fields|Where-Object field_name -eq 'council_mode'|Select-Object -First 1)
            if($councilField.Count){
                foreach($mapping in $wellFormed){
                    if($mapping.target_value-notin@($councilField[0].allowed_values)){
                        $errors.Add((New-ZOOSRegistryError 'ZOOS-REG-031' "Council mapping target is not registered: $($mapping.target_value)" 'rules.INV-EXPLICIT-COUNCIL-001.value_mapping'))
                    }
                }
            }
            $actualMapping=@($wellFormed|ForEach-Object{"$($_.source_value)->$($_.target_value)"})
            $expectedMapping=@('required->REQUIRED','optional->OPTIONAL','off->OFF')
            if(($actualMapping-join'|')-ne($expectedMapping-join'|')){
                $errors.Add((New-ZOOSRegistryError 'ZOOS-REG-027' 'Explicit Council mapping must contain the complete exact ordered three-value mapping' 'rules.INV-EXPLICIT-COUNCIL-001.value_mapping'))
            }
        }
        if ($loaded.resolution_rule.PSObject.Properties['registry_version'] -and
            -not [string]::IsNullOrWhiteSpace("$($loaded.resolution_rule.registry_version)") -and
            [version]$loaded.resolution_rule.registry_version -lt [version]'1.2.0') {
            $errors.Add((New-ZOOSRegistryError 'ZOOS-REG-024' 'Explicit Council mapping semantics require Resolution Rule Registry version 1.2.0 or newer' 'resolution_rule_registry.yaml'))
        }
    }
    [pscustomobject][ordered]@{
        validation_status=$(if($errors.Count){'INVALID'}else{'VALID'})
        error_count=$errors.Count
        errors=@($errors)
        registry_versions=[ordered]@{
            manifest_field=$loaded.manifest_field.registry_version
            resolution_rule=$loaded.resolution_rule.registry_version
            precedence=$loaded.precedence.registry_version
        }
    }
}

if ($MyInvocation.InvocationName -ne '.') {
    $result=Test-ZOOSNormalizationRegistries
    if ($result.validation_status -ne 'VALID') {
        $result.errors | ForEach-Object {"$($_.code) $($_.message) [$($_.path)]"} | Write-Error
        exit 1
    }
    "PASS: normalization registries valid (manifest_field=$($result.registry_versions.manifest_field), resolution_rule=$($result.registry_versions.resolution_rule), precedence=$($result.registry_versions.precedence))"
}
