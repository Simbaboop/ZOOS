[CmdletBinding(SupportsShouldProcess=$true, ConfirmImpact='High')]
param(
    [ValidateSet('Assess','Full','Resume','Repair','Verify','Approve','Promote','Rollback','Report')]
    [string]$Mode = 'Assess',
    [string]$SourcePath = (Split-Path -Parent (Split-Path -Parent $PSScriptRoot)),
    [string]$TargetPath = 'C:\SimbaDev\ZOOS-Installed',
    [string]$StatePath = 'C:\SimbaDev\ZOOS-Install-State',
    [string]$RunId,
    [switch]$Offline,
    [switch]$NonInteractive,
    [switch]$StructuredOutput,
    [string]$ApprovingAuthority,
    [ValidateSet('APPROVE','REJECT')][string]$ApprovalDecision,
    [switch]$Force
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

$modulePath = Join-Path $PSScriptRoot 'ZOOS.Installer.psm1'
Import-Module $modulePath -Force

$parameters = @{
    Mode = $Mode
    SourcePath = $SourcePath
    TargetPath = $TargetPath
    StatePath = $StatePath
    Offline = [bool]$Offline
    NonInteractive = [bool]$NonInteractive
    StructuredOutput = [bool]$StructuredOutput
    Force = [bool]$Force
    WhatIfPreference = [bool]$WhatIfPreference
}
if($RunId){$parameters.RunId=$RunId}
if($ApprovingAuthority){$parameters.ApprovingAuthority=$ApprovingAuthority}
if($ApprovalDecision){$parameters.ApprovalDecision=$ApprovalDecision}

$result = Invoke-ZOOSInstaller @parameters
if($StructuredOutput){
    $result | ConvertTo-Json -Depth 20
} else {
    Write-Host ("ZOOS installer state: {0}" -f $result.state)
    Write-Host ("Run ID: {0}" -f $result.run_id)
    Write-Host ("Run directory: {0}" -f $result.run_directory)
    if($result.approval_packet){Write-Host ("Approval packet: {0}" -f $result.approval_packet)}
    if($result.governance_flag){Write-Warning $result.governance_flag}
}

if($result.state -in @('BLOCKED','FAILED_SAFE')){exit 2}

