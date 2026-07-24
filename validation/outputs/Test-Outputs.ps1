$root=Split-Path (Split-Path $PSScriptRoot)
$raw=Get-Content "$root\06_Output\ZOOS_Output_Contracts_v1.0.md"-Raw
foreach($v in @('NOT APPLICABLE','INSUFFICIENT EVIDENCE','knowledge_update','authorization_status')){if(-not$raw.Contains($v)){throw "Output contract missing $v"}}
'Output contracts valid'
