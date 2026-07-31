$ErrorActionPreference='Stop'
$root=Split-Path (Split-Path $PSScriptRoot)
. (Join-Path $PSScriptRoot 'Test-ZOOSNormalizationRegistries.ps1')

function Copy-ZOOSDocument($Document) {
    $Document | ConvertTo-Json -Depth 30 | ConvertFrom-Json
}

function Remove-ZOOSProperty($Object,[string]$Name) {
    $Object.PSObject.Properties.Remove($Name)
}

$registryRoot=Join-Path $root 'runtime\registry'
$base=[pscustomobject]@{
    manifest_field=Get-ZOOSJsonDocument (Join-Path $registryRoot 'manifest_field_registry.yaml')
    resolution_rule=Get-ZOOSJsonDocument (Join-Path $registryRoot 'resolution_rule_registry.yaml')
    precedence=Get-ZOOSJsonDocument (Join-Path $registryRoot 'precedence_registry.yaml')
}
$fixtureRoot=Join-Path $root 'validation\fixtures\normalization_registries'
$fixtures=@(Get-ChildItem -LiteralPath $fixtureRoot -Filter '*.json'|Sort-Object Name)
foreach($fixtureFile in $fixtures) {
    $fixture=Get-ZOOSJsonDocument $fixtureFile.FullName
    $set=[pscustomobject]@{
        manifest_field=Copy-ZOOSDocument $base.manifest_field
        resolution_rule=Copy-ZOOSDocument $base.resolution_rule
        precedence=Copy-ZOOSDocument $base.precedence
    }
    switch($fixture.mutation) {
        'NONE' {}
        'DUPLICATE_FIELD_NAME' {$set.manifest_field.fields[1].field_name=$set.manifest_field.fields[0].field_name}
        'DUPLICATE_FIELD_ORDER' {$set.manifest_field.fields[1].field_order=$set.manifest_field.fields[0].field_order}
        'DUPLICATE_RULE_ID' {$set.resolution_rule.rules[1].rule_id=$set.resolution_rule.rules[0].rule_id}
        'UNKNOWN_TARGET_FIELD' {$set.resolution_rule.rules[0].target_field='unknown_field'}
        'UNKNOWN_PRECEDENCE_CLASS' {$set.resolution_rule.rules[0].precedence_class='UNKNOWN_CLASS'}
        'DUPLICATE_PRECEDENCE_RANK' {$set.precedence.precedence[1].precedence_rank=$set.precedence.precedence[0].precedence_rank}
        'INVALID_REGISTRY_STATUS' {$set.manifest_field.status='EMPIRICALLY_VALIDATED'}
        'INVALID_RULE_STATUS' {$set.resolution_rule.rules[0].rule_status='UNKNOWN'}
        'MISSING_REGISTRY_VERSION' {Remove-ZOOSProperty $set.manifest_field 'registry_version'}
        'MISSING_PRECEDENCE_DIRECTION' {Remove-ZOOSProperty $set.precedence 'rank_direction'}
        'MISSING_PRODUCTION_MODE' {Remove-ZOOSProperty $set.manifest_field.fields[0] 'value_production_mode'}
        'INVALID_PRODUCTION_MODE' {$set.manifest_field.fields[0].value_production_mode='PHASE_4'}
        'MULTIPLE_PRODUCTION_MODES' {$set.manifest_field.fields[0].value_production_mode=@('RESOLVED','CONSTRUCTED')}
        'ORDINARY_RULE_TARGETS_CONSTRUCTED' {$set.resolution_rule.rules[0].target_field='run_id'}
        'MISSING_GENERIC_UNRESOLVED_RULE' {$set.resolution_rule.rules=@($set.resolution_rule.rules|Where-Object rule_scope -ne 'GENERIC_RESOLVED_FIELDS')}
        'DUPLICATE_GENERIC_UNRESOLVED_RULE' {$set.resolution_rule.rules+=Copy-ZOOSDocument ($set.resolution_rule.rules|Where-Object rule_scope -eq 'GENERIC_RESOLVED_FIELDS'|Select-Object -First 1);$set.resolution_rule.rules[-1].rule_id='INV-UNRESOLVED-PRESERVE-002'}
        'UNRESOLVED_ASSIGNS_VALUE' {($set.resolution_rule.rules|Where-Object rule_scope -eq 'GENERIC_RESOLVED_FIELDS').resolution_action='ASSIGN_CANDIDATE'}
        'UNRESOLVED_USES_PRECEDENCE' {($set.resolution_rule.rules|Where-Object rule_scope -eq 'GENERIC_RESOLVED_FIELDS')|Add-Member -NotePropertyName precedence_class -NotePropertyValue 'UNRESOLVED'}
        'UNRESOLVED_FABRICATES_TARGET' {($set.resolution_rule.rules|Where-Object rule_scope -eq 'GENERIC_RESOLVED_FIELDS')|Add-Member -NotePropertyName target_field -NotePropertyValue 'request'}
        'UNSAFE_GENERIC_SCOPE' {($set.resolution_rule.rules|Where-Object rule_scope -eq 'GENERIC_RESOLVED_FIELDS').rule_scope='ANY_FIELD'}
        'SEMANTIC_VERSION_NOT_INCREMENTED' {$set.manifest_field.registry_version='1.0.0'}
        'MISSING_COUNCIL_OPTIONAL_MAPPING' {$rule=$set.resolution_rule.rules|Where-Object rule_id -eq 'INV-EXPLICIT-COUNCIL-001';$rule.value_mapping=@($rule.value_mapping|Where-Object source_value -ne 'optional')}
        'DUPLICATE_COUNCIL_SOURCE' {$rule=$set.resolution_rule.rules|Where-Object rule_id -eq 'INV-EXPLICIT-COUNCIL-001';$rule.value_mapping+=Copy-ZOOSDocument ($rule.value_mapping|Where-Object source_value -eq 'optional'|Select-Object -First 1)}
        'AMBIGUOUS_COUNCIL_SOURCE' {$rule=$set.resolution_rule.rules|Where-Object rule_id -eq 'INV-EXPLICIT-COUNCIL-001';($rule.value_mapping|Where-Object source_value -eq 'off').source_value='optional'}
        'DUPLICATE_COUNCIL_TARGET' {$rule=$set.resolution_rule.rules|Where-Object rule_id -eq 'INV-EXPLICIT-COUNCIL-001';($rule.value_mapping|Where-Object source_value -eq 'off').target_value='OPTIONAL'}
        'UNKNOWN_COUNCIL_TARGET' {$rule=$set.resolution_rule.rules|Where-Object rule_id -eq 'INV-EXPLICIT-COUNCIL-001';($rule.value_mapping|Where-Object source_value -eq 'optional').target_value='UNKNOWN'}
        'MALFORMED_COUNCIL_MAPPING' {$rule=$set.resolution_rule.rules|Where-Object rule_id -eq 'INV-EXPLICIT-COUNCIL-001';Remove-ZOOSProperty ($rule.value_mapping|Where-Object source_value -eq 'optional') 'target_value'}
        'INVALID_COUNCIL_RULE_SHAPE' {($set.resolution_rule.rules|Where-Object rule_id -eq 'INV-EXPLICIT-COUNCIL-001').target_field='level'}
        default {throw "Unknown fixture mutation: $($fixture.mutation)"}
    }
    $setBefore=$set|ConvertTo-Json -Depth 30 -Compress
    $result=Test-ZOOSNormalizationRegistries -RepositoryRoot $root -RegistrySet $set
    if(($set|ConvertTo-Json -Depth 30 -Compress)-cne$setBefore){throw "Registry validation mutated fixture input: $($fixture.fixture)"}
    $expectedStatusProperty=$fixture.PSObject.Properties['expected_status']
    $expectedCodeProperty=$fixture.PSObject.Properties['expected_code']
    if ($null -ne $expectedStatusProperty) {
        $expectedStatus="$($expectedStatusProperty.Value)"
        if ($expectedStatus -ne 'VALID') {throw "Fixture $($fixture.fixture) has unsupported expected_status '$expectedStatus'"}
        if ($result.validation_status -ne 'VALID') {throw "Fixture $($fixture.fixture) expected VALID: $($result.errors|ConvertTo-Json -Compress)"}
        $expectedVersionsProperty=$fixture.PSObject.Properties['expected_registry_versions']
        if ($null -ne $expectedVersionsProperty) {
            foreach($registryName in @('manifest_field','resolution_rule','precedence')) {
                $expectedVersionProperty=$expectedVersionsProperty.Value.PSObject.Properties[$registryName]
                if ($null -eq $expectedVersionProperty) {throw "Fixture $($fixture.fixture) is missing expected registry version '$registryName'"}
                if ("$($result.registry_versions[$registryName])" -ne "$($expectedVersionProperty.Value)") {
                    throw "Fixture $($fixture.fixture) expected $registryName version $($expectedVersionProperty.Value), got $($result.registry_versions[$registryName])"
                }
            }
        }
    } elseif ($null -ne $expectedCodeProperty) {
        $expectedCode="$($expectedCodeProperty.Value)"
        if ($expectedCode -notin @($result.errors.code)) {
            throw "Fixture $($fixture.fixture) expected $expectedCode, got $(@($result.errors.code)-join ',')"
        }
    } else {
        throw "Fixture $($fixture.fixture) must define expected_status or expected_code"
    }
}

$forward=[pscustomobject]@{
    manifest_field=Copy-ZOOSDocument $base.manifest_field
    resolution_rule=Copy-ZOOSDocument $base.resolution_rule
    precedence=Copy-ZOOSDocument $base.precedence
}
$reverse=[pscustomobject]@{
    manifest_field=Copy-ZOOSDocument $base.manifest_field
    resolution_rule=Copy-ZOOSDocument $base.resolution_rule
    precedence=Copy-ZOOSDocument $base.precedence
}
[array]::Reverse($reverse.precedence.precedence)
$forwardRanks=@{};$reverseRanks=@{}
foreach($entry in $forward.precedence.precedence){$forwardRanks[$entry.precedence_class]=$entry.precedence_rank}
foreach($entry in $reverse.precedence.precedence){$reverseRanks[$entry.precedence_class]=$entry.precedence_rank}
foreach($class in $forwardRanks.Keys){if($forwardRanks[$class] -ne $reverseRanks[$class]){throw "Declaration order changed precedence for $class"}}
if((Test-ZOOSNormalizationRegistries -RepositoryRoot $root -RegistrySet $reverse).validation_status -ne 'VALID'){throw 'Reordered precedence registry did not validate'}

"PASS: $($fixtures.Count) normalization registry fixtures and declaration-order determinism"
