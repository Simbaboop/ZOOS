param(
    [Parameter(Mandatory,ParameterSetName='File')][string]$InputPath,
    [Parameter(Mandatory,ParameterSetName='NaturalLanguage')][string]$Request,
    [string]$Level,[string]$Geography,[string]$Domain,[string]$Direction,[string]$Depth,
    [string]$CouncilPreference,[string[]]$ExplicitEngines,[string]$OutputPreference,
    [string]$OutputDirectory=(Join-Path $PSScriptRoot '..\outputs'),[switch]$ValidationOnly
)
$ErrorActionPreference='Stop'
. (Join-Path $PSScriptRoot 'Common\ZOOS.Common.ps1')
. (Join-Path $PSScriptRoot 'Invocation\New-ZOOSRawInvocation.ps1')
. (Join-Path $PSScriptRoot 'Invocation\Test-ZOOSRawInvocation.ps1')
. (Join-Path $PSScriptRoot 'Invocation\Parse-ZOOSInvocation.ps1')
. (Join-Path $PSScriptRoot 'Invocation\Test-ZOOSParsedInvocation.ps1')
. (Join-Path $PSScriptRoot 'Invocation\ConvertTo-ZOOSLegacyInvocationView.ps1')
. (Join-Path $PSScriptRoot 'Invocation\Normalize-ZOOSManifest.ps1')
. (Join-Path $PSScriptRoot 'Invocation\Test-ZOOSInvocation.ps1')
. (Join-Path $PSScriptRoot 'Engines\Get-ZOOSEngineRegistry.ps1')
. (Join-Path $PSScriptRoot '..\Evidence\src\New-ZOOSEvidenceRecord.ps1')
. (Join-Path $PSScriptRoot '..\Evidence\src\New-ZOOSAssumptionRecord.ps1')
. (Join-Path $PSScriptRoot '..\Evidence\src\Add-ZOOSEvidenceToBundle.ps1')
. (Join-Path $PSScriptRoot '..\Evidence\src\Test-ZOOSEvidenceBundle.ps1')
. (Join-Path $PSScriptRoot '..\Decision\src\Invoke-ZOOSDecisionEngine.ps1')

$resolvedInputPath=if($PSCmdlet.ParameterSetName-eq'File'){(Resolve-Path -LiteralPath $InputPath).Path}else{$null}
$input=if($resolvedInputPath){Read-ZOOSDataFile $resolvedInputPath}else{[pscustomobject]@{request=$Request}}
if(-not(Get-ZOOSProperty $input 'request')){throw 'request is required'}
foreach($name in @('Level','Geography','Domain','Direction','Depth','CouncilPreference','OutputPreference')){
    $inputName=($name -creplace '([A-Z])','_$1').TrimStart('_').ToLowerInvariant()
    if(-not(Get-Variable $name -ValueOnly -ErrorAction SilentlyContinue)){$value=Get-ZOOSProperty $input $inputName;if($value){Set-Variable $name $value}}
}
if(-not $ExplicitEngines){$ExplicitEngines=@(Get-ZOOSProperty $input 'explicit_engines' @())}
$rawContent=if($resolvedInputPath){Get-Content -LiteralPath $resolvedInputPath -Raw -Encoding utf8}else{
    $received=[ordered]@{request=$Request}
    foreach($pair in @(@('level',$Level),@('geography',$Geography),@('domain',$Domain),@('direction',$Direction),@('depth',$Depth),@('council_preference',$CouncilPreference),@('output_preference',$OutputPreference))){
        if(-not[string]::IsNullOrWhiteSpace("$($pair[1])")){$received[$pair[0]]=$pair[1]}
    }
    if($ExplicitEngines){$received.explicit_engines=@($ExplicitEngines)}
    $received|ConvertTo-Json -Depth 8 -Compress
}
$rawInvocation=New-ZOOSRawInvocation -RawContent $rawContent -SourceType $(if($resolvedInputPath){'FILE'}else{'DIRECT'}) -SourceReference $resolvedInputPath -ContentType $(if($resolvedInputPath){'application/yaml'}else{'application/json'}) -Encoding UTF-8
$rawValidation=Test-ZOOSRawInvocation $rawInvocation
if($rawValidation.validation_status-ne'VALID'){throw "RawInvocation contract invalid: $(@($rawValidation.errors.code)-join',')"}
$canonicalParsed=Parse-ZOOSInvocation $rawInvocation
$parsedValidation=Test-ZOOSParsedInvocation $canonicalParsed
if($parsedValidation.validation_status-ne'VALID'){throw "ParsedInvocation contract invalid: $(@($parsedValidation.errors.code)-join',')"}
$parsed=ConvertTo-ZOOSLegacyInvocationView $canonicalParsed
Test-ZOOSInvocation $parsed|Out-Null
$manifest=Normalize-ZOOSManifest $parsed
$registry=@(Get-ZOOSEngineRegistry)
$engines=@(Select-ZOOSEngineRoute -Registry $registry -Level $manifest.level -Application $manifest.application -ExplicitEngines $manifest.requested_engines)
if($manifest.council_mode -eq 'REQUIRED' -and 'dynamic-council-orchestrator' -notin $engines){$engines+='dynamic-council-orchestrator'}
$manifest|Add-Member -NotePropertyName engines -NotePropertyValue @($engines)

$bundle=Add-ZOOSEvidenceToBundle -RunId $manifest.run_id
foreach($text in @(Get-ZOOSProperty $input 'evidence' @())){
    $record=New-ZOOSEvidenceRecord -RunId $manifest.run_id -SourceType 'USER_SUPPLIED' -SourceReference $(if($InputPath){$InputPath}else{'direct invocation'}) -ObservedContent $text -Provenance 'USER_SUPPLIED_INPUT' -Application $manifest.application
    $bundle=Add-ZOOSEvidenceToBundle -Bundle $bundle -Evidence $record
}
foreach($text in @(Get-ZOOSProperty $input 'assumptions' @())){
    $record=New-ZOOSAssumptionRecord -RunId $manifest.run_id -Statement $text -Basis 'USER_SUPPLIED'
    $bundle=Add-ZOOSEvidenceToBundle -Bundle $bundle -Assumption $record
}
$bundle=Test-ZOOSEvidenceBundle -Bundle $bundle -AllowEmpty
$decision=Get-ZOOSProperty $input 'decision' $manifest.decision_requested
if(-not $decision){$decision='MONITOR'}
$requiredEvidence=if(@($bundle.evidence).Count){@()}else{@('Source-linked evidence relevant to the request')}
$owner=Get-ZOOSProperty $input 'owner' 'UNRESOLVED';$deadline=Get-ZOOSProperty $input 'deadline' 'UNRESOLVED'
$falsifier=Get-ZOOSProperty $input 'falsification_criteria'
$action=switch($decision){
    'TEST' {[pscustomobject]@{test=(Get-ZOOSProperty $input 'test' 'One bounded minimum sufficient test');owner=$owner;deadline=$deadline;expected_evidence=@(Get-ZOOSProperty $input 'expected_evidence' @('Observed result from preregistered test'));falsification_criteria=$falsifier}}
    'ROUTE' {[pscustomobject]@{destination=(Get-ZOOSProperty $input 'destination' $manifest.route);owner=$owner}}
    'REJECT' {[pscustomobject]@{reason=(Get-ZOOSProperty $input 'reason' 'Evidence does not justify progression');reconsideration_condition=(Get-ZOOSProperty $input 'reconsideration_condition' 'Material new evidence')}}
    default {[pscustomobject]@{condition=(Get-ZOOSProperty $input 'monitor_condition' 'Evidence state remains unresolved');trigger=(Get-ZOOSProperty $input 'monitor_trigger' 'Material new evidence');review_date=(Get-ZOOSProperty $input 'review_date' 'NEXT_RELEVANT_EVENT');owner=$owner}}
}
$decisionInput=[pscustomobject]@{manifest=$manifest;selected_route=$manifest.route;validated_evidence_bundle=$bundle;unresolved_assumptions=@($bundle.assumptions|Where-Object{$_.status -eq 'OPEN'});material_contradictions=@($bundle.contradictions);required_evidence=$requiredEvidence;application_context=$manifest.application;council_result=$null;execution_constraints=[pscustomobject]@{council_required=($manifest.council_mode -eq 'REQUIRED')};requested_decision=$decision;test_or_next_action=$action;rationale='Deterministic Stage 3 synthesis from the normalized manifest and validated local evidence bundle.'}
if($manifest.council_mode -eq 'REQUIRED'){$decisionInput.council_result=[pscustomobject]@{reference='LOCAL-COUNCIL-REQUIREMENT-ACKNOWLEDGED';status='REQUIRES_HUMAN_DELIBERATION'}}
$decisionRecord=Invoke-ZOOSDecisionEngine $decisionInput
if($ValidationOnly){return [pscustomobject]@{Manifest=$manifest;Engines=$engines;EvidenceBundle=$bundle;Decision=$decisionRecord;ValidationOnly=$true}}

New-Item -ItemType Directory -Path $OutputDirectory -Force|Out-Null
$jsonPath=Join-Path $OutputDirectory "$($manifest.run_id).json";$markdownPath=Join-Path $OutputDirectory "$($manifest.run_id).md"
$result=[ordered]@{manifest=$manifest;selected_engines=$engines;evidence_bundle=$bundle;decision=$decisionRecord;calibration=[ordered]@{status='UNCALIBRATED';prediction_draft_status='DRAFT_NOT_APPENDED'}}
$result|ConvertTo-Json -Depth 12|Set-Content -LiteralPath $jsonPath -Encoding utf8
@"
# ZOOS Run $($manifest.run_id)

- Level: $($manifest.level)
- Route: $($manifest.route)
- Council: $($manifest.council_mode)
- Decision: $($decisionRecord.decision)
- Confidence: UNCALIBRATED
- Calibration: UNCALIBRATED

## Request

$($manifest.request)

## Evidence

$(if($bundle.evidence.Count){$bundle.evidence.observed_content -join "`n"}else{'INSUFFICIENT EVIDENCE - source-linked evidence is required.'})

## Rationale

$($decisionRecord.rationale)

## Next action

$($decisionRecord.test_or_next_action|ConvertTo-Json -Compress)
"@|Set-Content -LiteralPath $markdownPath -Encoding utf8
[pscustomobject]@{Manifest=$manifest;Engines=$engines;EvidenceBundle=$bundle;Decision=$decisionRecord;JsonPath=$jsonPath;MarkdownPath=$markdownPath;PredictionDraft=[pscustomobject]@{status='DRAFT_NOT_APPENDED';confidence_state='UNCALIBRATED'}}
