$root=Split-Path (Split-Path $PSScriptRoot)
foreach($p in @('08_Governance\ZOOS_Canonical_Freeze_Policy_v1.0.md','08_Governance\ZOOS_Amendment_Process_v1.0.md','08_Governance\ZOOS_Regression_Policy_v1.0.md','05_Evolution\accepted_changes\Enter_ZOOS_Stage_2_Operational_Validation.md')){if(-not(Test-Path(Join-Path $root $p))){throw "Missing $p"}}
'Governance and accepted-change records present'
