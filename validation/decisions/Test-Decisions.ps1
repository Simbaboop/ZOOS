$root=Split-Path (Split-Path $PSScriptRoot)
$required=@('REJECT','ROUTE','TEST','MONITOR','SCALE','PARTNER','BUILD','ARCHIVE')
$output=Get-Content "$root\06_Output\ZOOS_Output_Contracts_v1.0.md"-Raw
$schema=Get-Content "$root\01_Applications\GinzaAIpro\opportunity_register\opportunity_record.schema.yaml"-Raw
foreach($d in $required){if($output-notmatch"\b$d\b"-or$schema-notmatch"\b$d\b"){throw "Decision mismatch: $d"}}
'Canonical decision vocabulary valid'
