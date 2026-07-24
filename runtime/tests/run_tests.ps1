$ErrorActionPreference = 'Stop'
$runtime = Join-Path $PSScriptRoot '..\src\Invoke-ZOOS.ps1'
$fixtureDir = Join-Path $PSScriptRoot '..\examples'
$temp = Join-Path ([IO.Path]::GetTempPath()) ('zoos-runtime-' + [guid]::NewGuid())
New-Item -ItemType Directory -Path $temp | Out-Null
try {
    $result = & $runtime -InputPath (Join-Path $fixtureDir 'generic.yaml') -OutputDirectory $temp
    if ($result.Manifest.level -ne 'L2') { throw 'Default minimum level was not inferred as L2' }
    if ($result.Manifest.field_resolution.level -ne 'INFERRED') { throw 'Inference label missing' }
    if ($result.Manifest.council_mode -ne 'OFF') { throw 'Council default is not OFF' }
    if ($result.Manifest.confidence_state -ne 'UNCALIBRATED') { throw 'Unsupported confidence state' }
    if (-not(Test-Path $result.JsonPath) -or -not(Test-Path $result.MarkdownPath)) { throw 'Output generation failed' }
    $badEngine = Join-Path $temp 'bad-engine.yaml'
    @("request: Test unknown engine","explicit_engines:","  - invented-engine") | Set-Content $badEngine
    $failed = $false
    try { & $runtime -InputPath $badEngine -OutputDirectory $temp | Out-Null } catch { $failed = $_.Exception.Message -match 'Unknown engine' }
    if (-not $failed) { throw 'Unknown engine did not fail safely' }
    $badConfidence = Get-ChildItem $temp -File | Select-String -Pattern '\b[0-9]{1,3}%\b'
    if ($badConfidence) { throw 'Unsupported percentage found' }
    'PASS: runtime tests'
} finally {
    Remove-Item -LiteralPath $temp -Recurse -Force
}
