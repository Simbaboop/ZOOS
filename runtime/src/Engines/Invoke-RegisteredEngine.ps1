function Invoke-RegisteredEngine {
    param([Parameter(Mandatory)][string]$EngineId,[Parameter(Mandatory)]$Context)
    [pscustomobject]@{engine_id=$EngineId;status='CONTRACT_ACKNOWLEDGED';context=$Context}
}
