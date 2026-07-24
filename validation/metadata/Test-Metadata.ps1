$root=Split-Path (Split-Path $PSScriptRoot)
$specs=@('00_Constitution\ZOOS_Constitution_v1.0.md','01_Execution\ZOOS_Canonical_Execution_Specification_v1.0.md','02_Engines\ZOOS_Engine_Specification_v1.0.md','03_Council\ZOOS_Dynamic_Council_Specification_v1.0.md','04_Evidence\ZOOS_Evidence_and_Validation_Specification_v1.0.md','05_Invocation\ZOOS_Invocation_Standard_v1.0.md','06_Output\ZOOS_Output_Contracts_v1.0.md','07_Knowledge\ZOOS_Knowledge_and_State_Specification_v1.0.md')
foreach($p in $specs){$raw=Get-Content (Join-Path $root $p)-Raw;foreach($v in @('last_ratified: "2026-07-23"','"Simba Kanjanda"','effective_date: "2026-07-23"')){if(-not$raw.Contains($v)){throw "$p metadata invalid"}}}
'Eight canonical metadata blocks valid'
