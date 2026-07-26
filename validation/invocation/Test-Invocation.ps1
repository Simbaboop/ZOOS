$root=Split-Path (Split-Path $PSScriptRoot)
$raw=Get-Content "$root\05_Invocation\ZOOS_Invocation_Standard_v1.0.md"-Raw
foreach($v in @('Run ZOOS','Level','Intent Before Configuration','Inference Transparency','Minimum Sufficient Route','USER-SUPPLIED','INFERRED','DEFAULTED','UNRESOLVED','OVERRIDDEN')){if(-not$raw.Contains($v)){throw "Invocation missing $v"}}
if($raw -match '(?m)^\| Call family'){throw 'Public call-family menu found'}
& (Join-Path $PSScriptRoot 'Test-ZOOSNormalizationRegistries.ps1') | Out-Null
& (Join-Path $PSScriptRoot 'Test-ZOOSNormalizationRegistryFixtures.ps1') | Out-Null
& (Join-Path $PSScriptRoot 'Test-ZOOSRuntimeContracts.ps1') | Out-Null
& (Join-Path $PSScriptRoot 'Test-ZOOSRuntimeContractFixtures.ps1') | Out-Null
& (Join-Path $PSScriptRoot 'Test-ZOOSInvocationParsing.ps1') | Out-Null
'Public invocation shape valid'
