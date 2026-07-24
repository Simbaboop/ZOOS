param(
    [Parameter(Mandatory)][string]$InputPath,
    [string]$OutputDirectory = (Join-Path $PSScriptRoot '..\outputs')
)

$ErrorActionPreference = 'Stop'

function Read-SimpleYaml {
    param([string]$Path)
    $data = [ordered]@{}
    $currentList = $null
    foreach ($line in Get-Content -LiteralPath $Path -Encoding utf8) {
        if ($line -match '^\s*#' -or [string]::IsNullOrWhiteSpace($line)) { continue }
        if ($line -match '^([A-Za-z_][A-Za-z0-9_]*):\s*(.*)$') {
            $key = $Matches[1]; $value = $Matches[2].Trim()
            if ($value -eq '') { $data[$key] = @(); $currentList = $key }
            else { $data[$key] = $value.Trim('"'); $currentList = $null }
        } elseif ($currentList -and $line -match '^\s*-\s*(.+)$') {
            $data[$currentList] += $Matches[1].Trim().Trim('"')
        } else { throw "Unsupported input YAML line: $line" }
    }
    return $data
}

$resolvedInput = (Resolve-Path -LiteralPath $InputPath).Path
$input = Read-SimpleYaml $resolvedInput
if (-not $input.request) { throw 'request is required' }

$registryPath = Join-Path $PSScriptRoot 'engine_registry.json'
$registryObject = Get-Content -LiteralPath $registryPath -Raw | ConvertFrom-Json
$registry = @{}
$registryObject.PSObject.Properties | ForEach-Object { $registry[$_.Name] = $_.Value }
$allowedLevels = @('L1','L2','L3','L4','L5')
$allowedDecisions = @('REJECT','ROUTE','TEST','MONITOR','SCALE','PARTNER','BUILD','ARCHIVE')

$level = if ($input.level) { $input.level }
    elseif ($input.direction -match 'regulated|irreversible|constitutional') { 'L4' }
    elseif ($input.direction -match 'comparative|cross-sector') { 'L3' }
    else { 'L2' }
if ($level -notin $allowedLevels) { throw "Unknown level: $level" }

$defaultEngines = @('manifest-validation','observation','evidence-classification','negation','ecosystem-routing','decision','knowledge-update','supervisor-run-integrity')
if ($level -in @('L3','L4','L5')) { $defaultEngines += @('environmental-scan','signal-detection','pattern-recognition','opportunity-discovery','evidence-balance','falsification','risk-analysis','scoring','calibration') }
if ($level -in @('L4','L5')) { $defaultEngines += @('governance-review','cosmos-validation-interface') }
if ($level -eq 'L5') { $defaultEngines += 'autonomous-discovery' }

$engines = if ($input.explicit_engines.Count) { @($input.explicit_engines) } else { @($defaultEngines) }
foreach ($engine in $engines) {
    if (-not $registry.ContainsKey($engine)) { throw "Unknown engine: $engine" }
}

$councilRequested = $input.council_preference -eq 'required'
$councilRequired = $level -in @('L4','L5') -and $input.direction -match 'regulated|irreversible|constitutional'
$councilMode = if ($councilRequested -or $councilRequired) { 'REQUIRED' } else { 'OFF' }
if ($councilMode -eq 'REQUIRED' -and 'dynamic-council-orchestrator' -notin $engines) { $engines += 'dynamic-council-orchestrator' }

$decision = if ($input.decision) { $input.decision } else { 'MONITOR' }
if ($decision -notin $allowedDecisions) { throw "Unknown decision: $decision" }

$route = if ($input.domain -match 'GinzaAIpro|SMB') { 'GinzaAIpro' }
    elseif ($input.domain -match 'compliance') { 'QUALIFIED_PROFESSIONAL_REVIEW' }
    elseif ($input.domain -match 'SIMYLE') { 'SIMYLE' }
    else { 'GENERIC_DISCOVERY' }

$fieldResolution = [ordered]@{
    request = 'USER-SUPPLIED'
    level = if ($input.level) { 'USER-SUPPLIED' } else { 'INFERRED' }
    geography = if ($input.geography) { 'USER-SUPPLIED' } else { 'UNRESOLVED' }
    domain = if ($input.domain) { 'USER-SUPPLIED' } else { 'INFERRED' }
    engines = if ($input.explicit_engines.Count) { 'OVERRIDDEN' } else { 'DEFAULTED' }
    council_mode = if ($input.council_preference) { 'USER-SUPPLIED' } else { 'DEFAULTED' }
}

$evidence = @($input.evidence)
$assumptions = @($input.assumptions)
$requiredEvidence = if ($evidence.Count) { @() } else { @('Source-linked evidence relevant to the request') }
$runId = 'ZOOS-' + [guid]::NewGuid().ToString('N').Substring(0,12).ToUpperInvariant()

$manifest = [ordered]@{
    run_id = $runId
    request = $input.request
    field_resolution = $fieldResolution
    explicit_fields = @($fieldResolution.Keys | Where-Object { $fieldResolution[$_] -in @('USER-SUPPLIED','OVERRIDDEN') })
    inferred_fields = @($fieldResolution.Keys | Where-Object { $fieldResolution[$_] -in @('INFERRED','DEFAULTED') })
    level = $level
    route = $route
    engines = @($engines | Select-Object -Unique)
    council_mode = $councilMode
    evidence = $evidence
    assumptions = $assumptions
    required_evidence = $requiredEvidence
    decision = $decision
    output_contract = $level
    confidence_state = 'UNCALIBRATED'
    calibration_status = 'UNCALIBRATED'
    falsification_criteria = if ($input.falsification_criteria) { $input.falsification_criteria } else { 'TBD — measurable falsifier required before TEST, BUILD, or SCALE' }
    owner = if ($input.owner) { $input.owner } else { 'UNRESOLVED' }
    deadline = if ($input.deadline) { $input.deadline } else { 'UNRESOLVED' }
}

if ($decision -in @('TEST','BUILD','SCALE') -and $manifest.falsification_criteria -like 'TBD*') {
    throw "$decision requires explicit falsification_criteria"
}

New-Item -ItemType Directory -Path $OutputDirectory -Force | Out-Null
$jsonPath = Join-Path $OutputDirectory "$runId.json"
$markdownPath = Join-Path $OutputDirectory "$runId.md"
$manifest | ConvertTo-Json -Depth 8 | Set-Content -LiteralPath $jsonPath -Encoding utf8

$markdown = @"
# ZOOS Run $runId

- Level: $level
- Route: $route
- Council: $councilMode
- Decision: $decision
- Confidence: UNCALIBRATED
- Calibration: UNCALIBRATED

## Request

$($input.request)

## Interpretation

Field resolution is recorded in the machine-readable manifest.

## Evidence

$(if($evidence.Count){$evidence -join "`n"}else{'INSUFFICIENT EVIDENCE — source-linked evidence is required.'})

## Assumptions

$(if($assumptions.Count){$assumptions -join "`n"}else{'None recorded.'})

## Rationale

The deterministic reference router selected the minimum configured route. This is a
reference output, not an autonomous real-world authorization.

## Next action

Collect required evidence and obtain human authorization for consequential action.

## Falsification criteria

$($manifest.falsification_criteria)

## Owner and deadline

- Owner: $($manifest.owner)
- Deadline: $($manifest.deadline)

## Expected evidence

$($requiredEvidence -join "`n")
"@
$markdown | Set-Content -LiteralPath $markdownPath -Encoding utf8

$predictionDraft = $null
if ($input.observable_prediction) {
    $predictionDraft = [ordered]@{
        prediction_id = 'DRAFT-' + $runId
        run_id = $runId
        prediction = $input.observable_prediction
        confidence_stage = 'UNCALIBRATED'
        status = 'DRAFT_NOT_APPENDED'
    }
}

[pscustomobject]@{ Manifest=$manifest; JsonPath=$jsonPath; MarkdownPath=$markdownPath; PredictionDraft=$predictionDraft }
