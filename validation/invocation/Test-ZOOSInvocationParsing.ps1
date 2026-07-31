$ErrorActionPreference='Stop'
$root=Split-Path (Split-Path $PSScriptRoot)
. "$root\runtime\src\Invocation\New-ZOOSRawInvocation.ps1"
. "$root\runtime\src\Invocation\Test-ZOOSRawInvocation.ps1"
. "$root\runtime\src\Invocation\Parse-ZOOSInvocation.ps1"
. "$root\runtime\src\Invocation\Test-ZOOSParsedInvocation.ps1"
. "$root\runtime\src\Invocation\ConvertTo-ZOOSDeterministicContractView.ps1"

function Assert-Parsing($Condition,[string]$Message){if(-not$Condition){throw $Message}}
$fixture=Get-Content "$root\validation\fixtures\invocation_parsing\cases.json" -Raw -Encoding utf8|ConvertFrom-Json
Assert-Parsing ($fixture.fixture_type-eq'SYNTHETIC_VALIDATION') 'Fixtures must identify their synthetic status.'
$executed=0
foreach($case in $fixture.cases){
    $raw=New-ZOOSRawInvocation -RawContent $case.raw_content -SourceType DIRECT -InvocationId 'INV-FIXTURE' -ReceivedAt '2026-07-26T12:00:00Z'
    Assert-Parsing ($raw.raw_content-ceq$case.raw_content) "Raw content not preserved: $($case.id)"
    $rawBefore=$raw|ConvertTo-Json -Depth 20 -Compress
    $rawValidation=Test-ZOOSRawInvocation $raw
    Assert-Parsing ($rawValidation.validation_status-eq'VALID') "Raw contract invalid: $($case.id)"
    Assert-Parsing (($raw|ConvertTo-Json -Depth 20 -Compress)-ceq$rawBefore) "Raw validator mutated input: $($case.id)"
    $parsed=Parse-ZOOSInvocation $raw
    Assert-Parsing ($parsed.contract_version-eq'1.2.0') "Parser did not emit ParsedInvocation 1.2.0: $($case.id)"
    Assert-Parsing ($parsed.parser_version-eq'1.1.0') "Parser version did not record additive provenance emission: $($case.id)"
    $parsedBefore=$parsed|ConvertTo-Json -Depth 30 -Compress
    $parsedValidation=Test-ZOOSParsedInvocation $parsed
    Assert-Parsing ($parsedValidation.validation_status-eq'VALID') "Parsed contract invalid: $($case.id): $($parsedValidation.errors|ConvertTo-Json -Compress)"
    Assert-Parsing (($parsed|ConvertTo-Json -Depth 30 -Compress)-ceq$parsedBefore) "Parsed validator mutated input: $($case.id)"
    Assert-Parsing ((@($parsed.explicit_fields|ForEach-Object{$_.field_name})-join'|')-eq(@($case.expected_explicit_fields)-join'|')) "Explicit field mismatch: $($case.id)"
    Assert-Parsing ((@($parsed.explicit_fields|ForEach-Object{$_.source_location})-join'|')-eq(@($case.expected_source_locations)-join'|')) "Declaration source-location mismatch: $($case.id)"
    foreach($field in @($parsed.explicit_fields)){
        Assert-Parsing ($field.PSObject.Properties['source_location']-and-not[string]::IsNullOrWhiteSpace("$($field.source_location)")) "Declaration source location absent: $($case.id)"
    }
    foreach($code in @($case.expected_diagnostic_codes)){Assert-Parsing ($code-in@($parsed.parser_diagnostics.code)) "Missing diagnostic ${code}: $($case.id)"}
    foreach($assertion in @($case.semantic_assertions)){
        switch($assertion){
            'no_policy_fields' {
                foreach($name in @('selected_level','level','application','route','candidate_route','council_mode','council_preference','output_contract','requested_output_contract','precedence','field_resolution','inferred_fields','engines')){
                    Assert-Parsing ($name-notin@($parsed.PSObject.Properties.Name)) "Policy leakage '$name': $($case.id)"
                }
            }
            'candidate_signals_unaccepted' {Assert-Parsing (@($parsed.parse_metadata.candidate_signals).Count-gt0-and@($parsed.parse_metadata.candidate_signals|Where-Object accepted).Count-eq0) "Candidate accepted: $($case.id)"}
            'unresolved_retained' {Assert-Parsing (@($parsed.unresolved_tokens).Count-gt0) "Unresolved token lost: $($case.id)"}
            'duplicates_retained' {Assert-Parsing (@($parsed.duplicate_declarations).Count-eq1) "Duplicate declaration lost: $($case.id)"}
            'duplicate_locations_distinct' {Assert-Parsing (@($parsed.explicit_fields|Where-Object field_name -eq 'level'|Select-Object -ExpandProperty source_location|Select-Object -Unique).Count-eq2) "Duplicate declaration locations collapsed: $($case.id)"}
            'unknown_retained' {Assert-Parsing ('invented_field'-in@($parsed.unknown_fields)) "Unknown field lost: $($case.id)"}
            'blocking_diagnostic' {Assert-Parsing (@($parsed.parser_diagnostics|Where-Object blocking).Count-gt0) "Blocking diagnostic absent: $($case.id)"}
            'malformed_not_accepted' {Assert-Parsing (@($parsed.parse_metadata.candidate_signals|Where-Object accepted).Count-eq0) "Malformed input accepted: $($case.id)"}
        }
    }
    $view1=ConvertTo-ZOOSDeterministicContractView $parsed|ConvertTo-Json -Depth 30 -Compress
    $parsed2=Parse-ZOOSInvocation (New-ZOOSRawInvocation -RawContent $case.raw_content -SourceType DIRECT)
    $view2=ConvertTo-ZOOSDeterministicContractView $parsed2|ConvertTo-Json -Depth 30 -Compress
    Assert-Parsing ($view1-ceq$view2) "Repeatability failure: $($case.id)"
    $executed++
}
$invalid=[pscustomobject]@{contract_name='RawInvocation'}
$invalidBefore=$invalid|ConvertTo-Json -Compress
$invalidResult=Test-ZOOSRawInvocation $invalid
Assert-Parsing ($invalidResult.validation_status-eq'INVALID') 'Invalid RawInvocation was accepted.'
Assert-Parsing (($invalid|ConvertTo-Json -Compress)-ceq$invalidBefore) 'Raw validator mutated invalid input.'
$invalidParsed=Parse-ZOOSInvocation $invalid
Assert-Parsing ('ZOOS_PARSE_INVALID_INPUT'-in@($invalidParsed.parser_diagnostics.code)) 'Invalid raw diagnostic missing.'
Assert-Parsing ($invalidParsed.contract_version-eq'1.2.0') 'Invalid raw path did not emit ParsedInvocation 1.2.0.'
Assert-Parsing ((Test-ZOOSParsedInvocation $invalidParsed).validation_status-eq'VALID') 'Invalid raw path did not emit a contract-valid ParsedInvocation.'

$legacy=Parse-ZOOSInvocation -Request 'Review this' -Level L1
Assert-Parsing ($legacy.contract_name-eq'ParsedInvocation') 'Legacy parser call shape is not callable.'
Assert-Parsing ('level'-in@($legacy.explicit_fields|ForEach-Object{$_.field_name})) 'Legacy explicit parameter was not preserved.'
Assert-Parsing (@($legacy.explicit_fields|Where-Object{-not$_.PSObject.Properties['source_location']-or[string]::IsNullOrWhiteSpace("$($_.source_location)")}).Count-eq0) 'Legacy declarations lack exact source locations.'

$ordered=New-ZOOSRawInvocation -RawContent '{"request":"Review","level":"L1"}' -InvocationId INV-A -ReceivedAt '2026-07-26T12:00:00Z'
$reordered=New-ZOOSRawInvocation -RawContent '{"level":"L1","request":"Review"}' -InvocationId INV-B -ReceivedAt '2026-07-26T12:01:00Z'
$a=Parse-ZOOSInvocation $ordered;$b=Parse-ZOOSInvocation $reordered
$mapA=@{};foreach($field in $a.explicit_fields){$mapA[$field.field_name]="$($field.value)"}
$mapB=@{};foreach($field in $b.explicit_fields){$mapB[$field.field_name]="$($field.value)"}
Assert-Parsing (($mapA.Keys|Sort-Object)-join'|' -eq ($mapB.Keys|Sort-Object)-join'|') 'Property ordering changed field meaning.'
foreach($key in $mapA.Keys){Assert-Parsing ($mapA[$key]-ceq$mapB[$key]) 'Property ordering changed a value.'}

$paraphraseSignals=@()
foreach($text in $fixture.equivalent_paraphrases){
    $item=Parse-ZOOSInvocation (New-ZOOSRawInvocation -RawContent $text -InvocationId INV-P -ReceivedAt '2026-07-26T12:00:00Z')
    $paraphraseSignals+=,@($item.parse_metadata.candidate_signals|ForEach-Object{$_.field_name}|Sort-Object -Unique)
}
Assert-Parsing (($paraphraseSignals[0]-join'|')-eq($paraphraseSignals[1]-join'|')) 'Equivalent paraphrases did not yield equivalent candidate-signal fields.'

"PASS: $executed invocation parsing fixtures plus contract, determinism, ordering, paraphrase, and compatibility assertions"
