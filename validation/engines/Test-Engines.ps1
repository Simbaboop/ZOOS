$root=Split-Path (Split-Path $PSScriptRoot)
$json=Get-Content "$root\runtime\src\engine_registry.json"-Raw|ConvertFrom-Json
$names=@($json.PSObject.Properties.Name)
if($names.Count-ne 26){throw "Expected 26 engine IDs, got $($names.Count)"}
if(($names|Select-Object -Unique).Count-ne$names.Count){throw 'Duplicate engine ID'}
'Engine registry has 26 unique canonical IDs'
