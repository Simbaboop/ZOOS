param([Parameter(Mandatory)][string]$InputPath,[string]$OutputDirectory=(Join-Path $PSScriptRoot '..\outputs'),[switch]$ValidationOnly)
$ErrorActionPreference='Stop'
. (Join-Path $PSScriptRoot '..\..\..\src\Common\ZOOS.Common.ps1')
. (Join-Path $PSScriptRoot 'ConvertFrom-GinzaAIproRequest.ps1')
. (Join-Path $PSScriptRoot 'ConvertTo-GinzaAIproResponse.ps1')
$request=Read-ZOOSDataFile (Resolve-Path -LiteralPath $InputPath).Path
$mapped=ConvertFrom-GinzaAIproRequest $request
$temp=Join-Path ([IO.Path]::GetTempPath()) ("ginzaaipro-$([guid]::NewGuid()).json")
try{
    $mapped|ConvertTo-Json -Depth 8|Set-Content -LiteralPath $temp -Encoding utf8
    $runtime=Join-Path $PSScriptRoot '..\..\..\src\Invoke-ZOOS.ps1'
    $result=& $runtime -InputPath $temp -OutputDirectory $OutputDirectory -ValidationOnly:$ValidationOnly
    ConvertTo-GinzaAIproResponse -Request $request -RuntimeResult $result
}finally{if(Test-Path $temp){Remove-Item -LiteralPath $temp -Force}}
