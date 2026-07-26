. (Join-Path $PSScriptRoot '..\Common\ZOOS.Common.ps1')

function New-ZOOSRawInvocation {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)][AllowEmptyString()][string]$RawContent,
        [ValidateSet('DIRECT','FILE','ADAPTER','API','SYSTEM')][string]$SourceType='DIRECT',
        [string]$InvocationId,
        [string]$ReceivedAt,
        [string]$SourceReference,
        [string]$SubmittedBy,
        [string]$ContentType,
        [ValidateSet('UTF-8')][string]$Encoding,
        [System.Collections.IDictionary]$TransportMetadata,
        [string]$CorrelationId
    )
    if([string]::IsNullOrWhiteSpace($InvocationId)){$InvocationId=New-ZOOSId 'INV'}
    if([string]::IsNullOrWhiteSpace($ReceivedAt)){$ReceivedAt=[DateTime]::UtcNow.ToString('o')}
    $result=[ordered]@{
        contract_name='RawInvocation'
        contract_version='1.0.0'
        invocation_id=$InvocationId
    }
    if($CorrelationId){$result.correlation_id=$CorrelationId}
    $result.received_at=$ReceivedAt
    $result.source_type=$SourceType
    if($SourceReference){$result.source_reference=$SourceReference}
    if($SubmittedBy){$result.submitted_by=$SubmittedBy}
    if($ContentType){$result.content_type=$ContentType}
    if($Encoding){$result.encoding=$Encoding}
    $result.raw_content=$RawContent
    if($null-ne$TransportMetadata){
        $metadata=[ordered]@{}
        foreach($key in @($TransportMetadata.Keys|ForEach-Object{"$_"}|Sort-Object)){$metadata[$key]=$TransportMetadata[$key]}
        $result.transport_metadata=[pscustomobject]$metadata
    }
    [pscustomobject]$result
}
