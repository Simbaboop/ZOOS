$root=Split-Path (Split-Path $PSScriptRoot)
$json=Get-Content "$root\runtime\registry\engine_registry.yaml"-Raw|ConvertFrom-Json
$names=@($json.engine_id)
if($names.Count-ne 26){throw "Expected 26 engine IDs, got $($names.Count)"}
if(($names|Select-Object -Unique).Count-ne$names.Count){throw 'Duplicate engine ID'}
foreach($entry in $json){if(-not(Test-Path (Join-Path $root $entry.runtime_handler))){throw "Missing handler: $($entry.engine_id)"}}
'Governed engine registry has 26 unique IDs and resolved handlers'
