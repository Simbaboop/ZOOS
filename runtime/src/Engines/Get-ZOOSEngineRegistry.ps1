. (Join-Path $PSScriptRoot '..\Common\ZOOS.Common.ps1')

function Get-ZOOSEngineRegistry {
    param([string]$Path=(Join-Path $PSScriptRoot '..\..\registry\engine_registry.yaml'))
    $rawEntries=Read-ZOOSDataFile $Path
    $entries=@(); foreach($candidate in $rawEntries){$entries += $candidate}
    $required=@('engine_id','name','canonical_reference','status','purpose','accepted_inputs','emitted_outputs','supported_levels','supported_applications','invocation_triggers','exclusion_conditions','required_evidence','council_relationship','runtime_handler','version','owner','notes')
    $ids=@()
    foreach($entry in $entries){
        foreach($field in $required){if($entry.PSObject.Properties.Name -notcontains $field){throw "Registry entry missing ${field}"}}
        if($entry.status -notin @('ACTIVE','PLACEHOLDER','DEPRECATED')){throw "Invalid engine status: $($entry.status)"}
        if($ids -contains $entry.engine_id){throw "Duplicate engine ID: $($entry.engine_id)"};$ids+=$entry.engine_id
        $root=(Resolve-Path (Join-Path $PSScriptRoot '..\..\..')).Path
        if(-not(Test-Path (Join-Path $root $entry.runtime_handler))){throw "Missing handler: $($entry.runtime_handler)"}
    }
    $entries
}

function Select-ZOOSEngineRoute {
    param([Parameter(Mandatory)]$Registry,[Parameter(Mandatory)][string]$Level,[Parameter(Mandatory)][string]$Application,[string[]]$ExplicitEngines)
    $byId=@{};foreach($entry in $Registry){$byId[$entry.engine_id]=$entry}
    if($ExplicitEngines.Count){
        $selected=@($ExplicitEngines)
    } else {
        $selected=@('manifest-validation','evidence-classification','negation','ecosystem-routing','decision','knowledge-update','supervisor-run-integrity')
        if($Level -in @('L3','L4','L5')){$selected+=@('evidence-balance','falsification','risk-analysis')}
        if($Level -in @('L4','L5')){$selected+='governance-review'}
    }
    foreach($id in $selected){
        if(-not $byId.ContainsKey($id)){throw "Unknown engine: $id"}
        $e=$byId[$id];if($e.status -eq 'DEPRECATED'){throw "Deprecated engine: $id"}
        if($Level -notin @($e.supported_levels)){throw "Engine $id is incompatible with level $Level"}
        if('*' -notin @($e.supported_applications) -and $Application -notin @($e.supported_applications)){throw "Engine $id is incompatible with application $Application"}
    }
    @($selected|Select-Object -Unique)
}
