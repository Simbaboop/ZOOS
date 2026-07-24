$root=Split-Path (Split-Path $PSScriptRoot)
$raw=Get-Content "$root\05_Invocation\ZOOS_Invocation_Standard_v1.0.md"-Raw
foreach($v in @('Run ZOOS','Level','Intent Before Configuration','Inference Transparency','Minimum Sufficient Route','USER-SUPPLIED','INFERRED','DEFAULTED','UNRESOLVED','OVERRIDDEN')){if(-not$raw.Contains($v)){throw "Invocation missing $v"}}
if($raw -match '(?m)^\| Call family'){throw 'Public call-family menu found'}
'Public invocation shape valid'
