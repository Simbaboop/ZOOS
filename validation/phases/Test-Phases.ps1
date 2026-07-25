$root=Split-Path (Split-Path $PSScriptRoot);$p=Get-Content "$root\08_Governance\ZOOS_Canonical_Development_Phases_v1.0.md"-Raw
foreach($value in @('COMPLETE - HISTORICAL FOUNDATION','RATIFIED AND FROZEN','IMPLEMENTED','AUTHORIZED - IMPLEMENTATION IN PROGRESS','NOT STARTED','FUTURE - NOT AUTHORIZED','d0162a3','32c8b24')){if($p-notmatch[regex]::Escape($value)){throw "Phase roadmap missing $value"}}
'Canonical development phases and statuses present'
