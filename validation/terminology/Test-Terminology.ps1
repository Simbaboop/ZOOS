$root=Split-Path (Split-Path $PSScriptRoot)
if(-not(Test-Path "$root\05_Invocation\ZOOS_Invocation_Standard_v1.0.md")){throw 'Invocation Standard missing'}
if(Test-Path "$root\05_Run_Calls"){throw 'Active 05_Run_Calls authority exists'}
$legacy=Get-Content "$root\00_Canonical\Run_Call_Registry.md" -Raw
if($legacy -notmatch 'SUPERSEDED'){throw 'Historical registry not superseded'}
'Invocation authority and terminology valid'
