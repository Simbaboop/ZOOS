[CmdletBinding()]
param(
    [string]$Root = "C:\SimbaDev\ZOOS"
)

$ErrorActionPreference = "Stop"

if (-not (Test-Path $Root)) {
    throw "ZOOS root does not exist: $Root"
}

Push-Location $Root
try {
    if (-not (Test-Path ".git")) {
        git init
    }

    git add .
    git status
}
finally {
    Pop-Location
}
