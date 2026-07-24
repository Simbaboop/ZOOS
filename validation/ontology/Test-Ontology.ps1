$root=Split-Path (Split-Path $PSScriptRoot)
$raw=Get-Content "$root\07_Knowledge\ZOOS_Knowledge_and_State_Specification_v1.0.md"-Raw
foreach($v in @('OBSERVED','REJECTED','ROUTED','TEST_AUTHORIZED','VALIDATED','ARCHIVED','SUPERSEDED','append-only')){if(-not$raw.Contains($v)){throw "Ontology missing $v"}}
'Opportunity ontology present'
