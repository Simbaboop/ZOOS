$ErrorActionPreference='Stop'
$root=(Resolve-Path (Join-Path $PSScriptRoot '..\..')).Path
. "$root\runtime\src\Invocation\Parse-ZOOSInvocation.ps1"
. "$root\runtime\src\Invocation\Test-ZOOSParsedInvocation.ps1"
. "$root\runtime\src\Invocation\ConvertTo-ZOOSLegacyInvocationView.ps1"
. "$root\runtime\src\Invocation\Test-ZOOSInvocation.ps1"
. "$root\runtime\src\Engines\Get-ZOOSEngineRegistry.ps1"
. "$root\runtime\Evidence\src\New-ZOOSEvidenceRecord.ps1"
. "$root\runtime\Evidence\src\New-ZOOSAssumptionRecord.ps1"
. "$root\runtime\Evidence\src\New-ZOOSContradictionRecord.ps1"
. "$root\runtime\Evidence\src\Add-ZOOSEvidenceToBundle.ps1"
. "$root\runtime\Evidence\src\Test-ZOOSEvidenceBundle.ps1"
. "$root\runtime\Decision\src\Invoke-ZOOSDecisionEngine.ps1"

function Assert-Throws([scriptblock]$Action,[string]$Pattern){$ok=$false;try{&$Action|Out-Null}catch{$ok=$_.Exception.Message -match $Pattern};if(-not$ok){throw "Expected failure matching: $Pattern"}}
function Copy-Map($Map){$copy=[ordered]@{};foreach($key in $Map.Keys){$copy[$key]=$Map[$key]};$copy}
$p=Parse-ZOOSInvocation -Request 'Find practical AI opportunities for moving companies in Georgia.'
if((Test-ZOOSParsedInvocation $p).validation_status-ne'VALID'){throw 'Canonical parser contract failed'}
if(@($p.parse_metadata.candidate_signals|Where-Object field_name -eq geography).Count-ne1){throw 'Geography candidate signal extraction failed'}
$p=Parse-ZOOSInvocation -Request 'Compare options in Georgia' -Level L1
if('level'-notin@($p.explicit_fields|ForEach-Object field_name)){throw 'Explicit input preservation failed'}
$legacy=ConvertTo-ZOOSLegacyInvocationView $p
if($legacy.selected_level-ne'L1'){throw 'Legacy explicit override failed'}
$p=Parse-ZOOSInvocation -Request 'Find a bounded opportunity'
if($p.PSObject.Properties['selected_level']){throw 'Parser leaked execution-level policy'}
$legacy=ConvertTo-ZOOSLegacyInvocationView (Parse-ZOOSInvocation -Request 'Run GinzaAIpro operational leakage')
if($legacy.application-ne'GinzaAIpro'){throw 'Compatibility application routing failed'}
$legacy=ConvertTo-ZOOSLegacyInvocationView (Parse-ZOOSInvocation -Request 'Review this' -CouncilPreference required)
if($legacy.council_preference-ne'required'){throw 'Compatibility council request failed'}
$malformed=Parse-ZOOSInvocation -Request x -Level L9
if('ZOOS_PARSE_INVALID_EXPLICIT_VALUE'-notin@($malformed.parser_diagnostics.code)){throw 'Malformed explicit value diagnostic missing'}
$conflict=Parse-ZOOSInvocation -Request 'Run GinzaAIpro' -Domain Generic
Assert-Throws {ConvertTo-ZOOSLegacyInvocationView $conflict} 'Conflicting'
$noEngine=Parse-ZOOSInvocation -Request 'Find an opportunity';if('explicit_engines'-in@($noEngine.explicit_fields|ForEach-Object field_name)){throw 'Hidden default engine in parser'}
if(($p|ConvertTo-Json -Depth 20)-match'\d+%'){throw 'Unsupported confidence percentage'}

$registry=@(Get-ZOOSEngineRegistry)
if($registry.Count-ne26){throw "Expected 26 engines, got $($registry.Count)"}
$duplicate=Join-Path $env:TEMP "zoos-reg-$([guid]::NewGuid()).json"
try{@($registry[0],$registry[0])|ConvertTo-Json -Depth 8|Set-Content $duplicate;Assert-Throws {Get-ZOOSEngineRegistry $duplicate} 'Duplicate'}finally{Remove-Item $duplicate -Force -ErrorAction SilentlyContinue}
Assert-Throws {Select-ZOOSEngineRoute $registry L2 Generic @('unknown')} 'Unknown engine'
$deprecated=$registry[0].status;$registry[0].status='DEPRECATED';Assert-Throws {Select-ZOOSEngineRoute $registry L2 Generic @('manifest-validation')} 'Deprecated';$registry[0].status=$deprecated
Assert-Throws {Select-ZOOSEngineRoute $registry L1 Generic @('environmental-scan')} 'incompatible with level'
$apps=$registry[0].supported_applications;$registry[0].supported_applications=@('GinzaAIpro');Assert-Throws {Select-ZOOSEngineRoute $registry L2 Generic @('manifest-validation')} 'incompatible with application';$registry[0].supported_applications=$apps
$handler=$registry[0].runtime_handler;$registry[0].runtime_handler='missing.ps1';$bad=Join-Path $env:TEMP "zoos-handler-$([guid]::NewGuid()).json";try{$registry|ConvertTo-Json -Depth 8|Set-Content $bad;Assert-Throws {Get-ZOOSEngineRegistry $bad} 'Missing handler'}finally{Remove-Item $bad -Force -ErrorAction SilentlyContinue};$registry[0].runtime_handler=$handler
if(@(Select-ZOOSEngineRoute $registry L2 Generic @()).Count-ne7){throw 'Minimum sufficient selection failed'}

$run='ZOOS-TEST';$e=New-ZOOSEvidenceRecord -RunId $run -SourceType USER_SUPPLIED -SourceReference fixture -ObservedContent observed -Provenance FIXTURE
$b=Add-ZOOSEvidenceToBundle -RunId $run -Evidence $e;$b=Test-ZOOSEvidenceBundle $b
if($b.validation_status-ne'VALID'){throw 'Valid observed evidence failed'}
$missing=New-ZOOSEvidenceRecord -RunId $run -SourceType USER_SUPPLIED -ObservedContent observed -ReliabilityLabel HIGH
$b2=Add-ZOOSEvidenceToBundle -RunId $run -Evidence $missing;Assert-Throws {Test-ZOOSEvidenceBundle $b2} 'provenance'
Assert-Throws {New-ZOOSEvidenceRecord -RunId $run -SourceType ASSUMPTION -ObservedContent guessed} 'assumption'
$c=New-ZOOSContradictionRecord -RunId $run -EvidenceIds @($e.evidence_id) -Description conflict
$b3=Add-ZOOSEvidenceToBundle -Bundle $b -Contradiction $c;Assert-Throws {Test-ZOOSEvidenceBundle $b3} 'Unresolved material contradiction'

$manifest=[pscustomobject]@{run_id=$run};$base=[ordered]@{manifest=$manifest;selected_route='Generic';validated_evidence_bundle=$b;unresolved_assumptions=@();material_contradictions=@();required_evidence=@();application_context='Generic';council_result=$null;execution_constraints=[pscustomobject]@{council_required=$false};requested_decision='TEST';test_or_next_action=[pscustomobject]@{test='bounded test';owner='owner';deadline='date';expected_evidence=@('result');falsification_criteria='no effect'};rationale='fixture'}
$d=Invoke-ZOOSDecisionEngine ([pscustomobject]$base);if($d.decision-ne'TEST'){throw 'Valid TEST failed'}
$badAction=Copy-Map $base;$badAction.test_or_next_action=[pscustomobject]@{test='x';owner='x';deadline='x';expected_evidence=@('x')};Assert-Throws {Invoke-ZOOSDecisionEngine ([pscustomobject]$badAction)} 'falsification'
$route=Copy-Map $base;$route.requested_decision='ROUTE';$route.test_or_next_action=[pscustomobject]@{};Assert-Throws {Invoke-ZOOSDecisionEngine ([pscustomobject]$route)} 'destination'
$monitor=Copy-Map $base;$monitor.requested_decision='MONITOR';$monitor.test_or_next_action=[pscustomobject]@{condition='x';review_date='x'};Assert-Throws {Invoke-ZOOSDecisionEngine ([pscustomobject]$monitor)} 'trigger'
$unknown=Copy-Map $base;$unknown.requested_decision='GO';Assert-Throws {Invoke-ZOOSDecisionEngine ([pscustomobject]$unknown)} 'Unknown decision'
$insufficient=Copy-Map $base;$insufficient.required_evidence=@('source');Assert-Throws {Invoke-ZOOSDecisionEngine ([pscustomobject]$insufficient)} 'Insufficient evidence'
$council=Copy-Map $base;$council.execution_constraints=[pscustomobject]@{council_required=$true};Assert-Throws {Invoke-ZOOSDecisionEngine ([pscustomobject]$council)} 'Council'

$temp=Join-Path $env:TEMP "zoos-runtime-$([guid]::NewGuid())";New-Item -ItemType Directory $temp|Out-Null
try{
 $result=& "$root\runtime\src\Invoke-ZOOS.ps1" -InputPath "$root\runtime\examples\generic.yaml" -OutputDirectory $temp
 if($result.Manifest.application-ne'Generic'-or$result.Decision.confidence_state-ne'UNCALIBRATED'){throw 'Generic runtime independence failed'}
 $regulated=& "$root\runtime\src\Invoke-ZOOS.ps1" -InputPath "$root\runtime\examples\chisimbiso_core.yaml" -ValidationOnly
 if($regulated.Manifest.level-ne'L4'-or$regulated.Manifest.council_mode-ne'REQUIRED'-or$regulated.Decision.decision-ne'ROUTE'){throw 'Chisimbiso regulated-review routing failed'}
 Assert-Throws {& "$root\runtime\src\Invoke-ZOOS.ps1" -Request 'test this' -ExplicitEngines invented -OutputDirectory $temp} 'Unknown engine'
 if(Get-ChildItem $temp -File|Select-String '\b[0-9]{1,3}%\b'){throw 'Unsupported percentage found'}
}finally{Remove-Item $temp -Recurse -Force}
'PASS: Stage 3 runtime tests'
