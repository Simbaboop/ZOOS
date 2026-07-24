$root=Split-Path (Split-Path $PSScriptRoot)
& "$root\runtime\tests\run_tests.ps1"
