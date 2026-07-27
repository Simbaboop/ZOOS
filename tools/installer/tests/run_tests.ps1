$ErrorActionPreference='Stop'
Set-StrictMode -Version Latest

$root=Split-Path -Parent $PSScriptRoot
Import-Module (Join-Path $root 'ZOOS.Installer.psm1') -Force
$failures=[Collections.Generic.List[string]]::new()
$passes=0

function Assert-Installer {
    param([bool]$Condition,[string]$Message)
    if($Condition){$script:passes++}else{$script:failures.Add($Message)}
}

$fixture=Get-Content -LiteralPath (Join-Path $root 'fixtures\scenarios.json') -Raw|ConvertFrom-Json
foreach($case in $fixture.cases){
    $actual=Resolve-ZOOSInstallerScenario "$($case.finding)"
    Assert-Installer ($actual-eq"$($case.expected_state)") "Scenario '$($case.name)' expected $($case.expected_state), observed $actual."
}

$packet=[pscustomobject]@{
    run_id='TEST-RUN';source_commit=('a'*40);package_hash=('B'*64);target_path='C:\Test\ZOOS'
}
$approval=[pscustomobject]@{
    schema_version='1.0.0';approving_authority='Test Authority';approved_run_id='TEST-RUN'
    approval_timestamp=[DateTime]::UtcNow.ToString('o');source_commit=('a'*40)
    package_hash=('B'*64);target_path='C:\Test\ZOOS';approval_decision='APPROVE'
}
Assert-Installer (Test-ZOOSApprovalRecord $approval $packet) 'Matching approval record was rejected.'
$approval.package_hash=('C'*64)
Assert-Installer (-not(Test-ZOOSApprovalRecord $approval $packet)) 'Mismatched approval record was accepted.'

$first=@($fixture.cases|ForEach-Object{Resolve-ZOOSInstallerScenario "$($_.finding)"})
$second=@($fixture.cases|ForEach-Object{Resolve-ZOOSInstallerScenario "$($_.finding)"})
Assert-Installer (($first-join'|')-eq($second-join'|')) 'Repeated scenario assessment was not deterministic.'

$policy=Get-Content -LiteralPath (Join-Path $root 'installer.policy.json') -Raw|ConvertFrom-Json
Assert-Installer ($policy.maximum_repair_passes-eq3) 'Maximum repair passes must be 3.'
Assert-Installer ($policy.maximum_transient_retries-eq3) 'Maximum transient retries must be 3.'
Assert-Installer ('REMOVE_VERIFIED_STALE_LOCK'-in@($policy.allowlisted_repairs)) 'Stale-lock repair is not allowlisted.'
Assert-Installer ('WEAKEN_SECURITY_CONTROL'-in@($policy.prohibited_actions)) 'Security weakening is not prohibited.'

# Windows PowerShell 5.1-safe process architecture.
$runtimeArchitecture=Get-ZOOSProcessArchitecture
Assert-Installer ($runtimeArchitecture.value-in@('X64','X86','ARM64','ARM','UNKNOWN')) 'Runtime architecture returned an unsupported value.'
Assert-Installer (-not[string]::IsNullOrWhiteSpace("$($runtimeArchitecture.detection_method)")) 'Runtime architecture detection method was omitted.'
$environmentFallback=Get-ZOOSProcessArchitecture -DisableRuntimeInformation -Is64BitProcess $true -OperatingSystemArchitecture '64-bit'
Assert-Installer ($environmentFallback.value-eq'X64') 'Is64BitProcess fallback did not resolve X64.'
Assert-Installer ($environmentFallback.detection_method-eq'Environment.Is64BitProcess') 'Is64BitProcess fallback method was not recorded.'
$boundedFallback=Get-ZOOSProcessArchitecture -DisableRuntimeInformation -Is64BitProcess $false -OperatingSystemArchitecture '32-bit' -ProcessorArchitecture 'x86'
Assert-Installer ($boundedFallback.value-eq'X86') 'Bounded environment fallback did not resolve X86.'
Assert-Installer ($boundedFallback.detection_method-eq'PROCESSOR_ARCHITECTURE_BOUNDED_FALLBACK') 'Bounded fallback method was not recorded.'
$unknownArchitecture=Get-ZOOSProcessArchitecture -DisableRuntimeInformation -Is64BitProcess $false -OperatingSystemArchitecture 'unknown' -ProcessorArchitecture 'MIPS'
Assert-Installer ($unknownArchitecture.value-eq'UNKNOWN') 'Unknown architecture did not fail safely.'
Assert-Installer ($unknownArchitecture.diagnostic.code-eq'PROCESS_ARCHITECTURE_UNKNOWN' -and -not$unknownArchitecture.diagnostic.blocking) 'Unknown architecture diagnostic is missing or blocking.'
if($PSVersionTable.PSVersion.Major-eq5){
    Assert-Installer (-not$PSVersionTable.PSObject.Properties['ProcessArchitecture']) 'Windows PowerShell 5.1 test environment unexpectedly exposes PSVersionTable.ProcessArchitecture.'
}

# Verification scope selection.
$preScope=Get-ZOOSVerificationScope -StagingExists $true -TargetExists $false -ReceiptValid $false
Assert-Installer ($preScope.state-eq'VERIFIED' -and $preScope.scope-eq'PRE_PROMOTION_STAGING') 'Pre-promotion staging scope was not selected.'
$postScope=Get-ZOOSVerificationScope -StagingExists $false -TargetExists $true -ReceiptValid $true
Assert-Installer ($postScope.state-eq'VERIFIED' -and $postScope.scope-eq'POST_PROMOTION_TARGET') 'Post-promotion target scope was not selected.'
Assert-Installer ((Get-ZOOSVerificationScope $false $true $false).code-eq'TARGET_WITHOUT_VALID_RECEIPT') 'Unknown target was not blocked.'
Assert-Installer ((Get-ZOOSVerificationScope $false $false $false).code-eq'NO_VERIFIABLE_INSTALLATION') 'Missing staging and target was not blocked.'
Assert-Installer ((Get-ZOOSVerificationScope $true $true $true).code-eq'AMBIGUOUS_STAGING_AND_TARGET') 'Ambiguous staging and target was not blocked.'

# Markdown token rejection.
Assert-Installer ((Test-ZOOSGeneratedMarkdown '# Value: actual').valid) 'Evaluated Markdown was rejected.'
Assert-Installer (-not(Test-ZOOSGeneratedMarkdown '# Value: $($x)').valid) 'Literal interpolation token was accepted.'
Assert-Installer (-not(Test-ZOOSGeneratedMarkdown '# Value: System.Object[]').valid) 'Raw PowerShell collection rendering was accepted.'

# Primitive-safe JSON conversion and redaction.
$primitive=[pscustomobject][ordered]@{
    text='value';empty='';false_value=$false;true_value=$true;zero=0;integer=42
    null_value=$null;timestamp=[datetime]'2026-07-27T12:00:00Z'
    path='C:\SimbaDev\ZOOS\failure_record.json';strings=@('a','b')
    nested=@{enabled=$false;count=3};object=[pscustomobject]@{name='governed';active=$true}
    secret_token='sensitive'
}
$safe=ConvertTo-ZOOSJsonSafeValue $primitive @('(?i)secret|token')
$safeRoundTrip=$safe|ConvertTo-Json -Depth 20|ConvertFrom-Json
Assert-Installer ($safeRoundTrip.text -is [string] -and $safeRoundTrip.text-eq'value') 'String primitive was corrupted.'
Assert-Installer ($safeRoundTrip.empty -is [string] -and $safeRoundTrip.empty-eq'') 'Empty string primitive was corrupted.'
Assert-Installer ($safeRoundTrip.false_value -is [bool] -and $safeRoundTrip.false_value-eq$false) 'False Boolean was corrupted.'
Assert-Installer ($safeRoundTrip.true_value -is [bool] -and $safeRoundTrip.true_value-eq$true) 'True Boolean was corrupted.'
Assert-Installer ($safeRoundTrip.zero -is [int] -and $safeRoundTrip.zero-eq0) 'Zero numeric primitive was corrupted.'
Assert-Installer ($safeRoundTrip.integer -is [int] -and $safeRoundTrip.integer-eq42) 'Integer primitive was corrupted.'
Assert-Installer ($null-eq$safeRoundTrip.null_value) 'Null primitive was corrupted.'
Assert-Installer ($safeRoundTrip.timestamp -is [string] -and "$($safeRoundTrip.timestamp)"-match'Z$') 'DateTime was not governed ISO-8601 text.'
Assert-Installer ($safeRoundTrip.path -is [string] -and $safeRoundTrip.path-notmatch'Length') 'Path primitive was corrupted.'
Assert-Installer (@($safeRoundTrip.strings).Count-eq2 -and @($safeRoundTrip.strings|Where-Object{$_ -isnot [string]}).Count-eq0) 'String array was corrupted.'
Assert-Installer ($safeRoundTrip.nested.enabled -is [bool] -and $safeRoundTrip.nested.count -is [int]) 'Nested hashtable primitives were corrupted.'
Assert-Installer ($safeRoundTrip.object.name-eq'governed' -and $safeRoundTrip.object.active -is [bool]) 'PSCustomObject fields were corrupted.'
Assert-Installer ($safeRoundTrip.secret_token-eq'[REDACTED]' -and $safeRoundTrip.false_value -is [bool]) 'Redaction corrupted unrelated scalar types.'
$safeJson=$safe|ConvertTo-Json -Depth 20
Assert-Installer ($safeJson-notmatch'"false_value"\s*:\s*\{\}') 'Boolean serialized as an empty object.'
Assert-Installer ($safeJson-notmatch'"path"\s*:\s*\{\s*"Length"') 'Path serialized through its PSObject surface.'

$manifestPath=Join-Path $root 'installer.package.json'
Assert-Installer (Test-Path $manifestPath) 'Package manifest is missing.'
if(Test-Path $manifestPath){
    $manifest=Get-Content -LiteralPath $manifestPath -Raw|ConvertFrom-Json
    foreach($file in $manifest.package_files){
        $path=Join-Path $root "$($file.path)"
        Assert-Installer (Test-Path $path) "Manifest payload missing: $($file.path)"
        if(Test-Path $path){
            Assert-Installer ((Get-ZOOSInstallerFileHash $path)-eq"$($file.sha256)") "Manifest hash mismatch: $($file.path)"
        }
    }
}

$temp=Join-Path ([IO.Path]::GetTempPath()) ("zoos-installer-tests-{0}"-f[guid]::NewGuid().ToString('N'))
try{
    New-Item -ItemType Directory -Path $temp|Out-Null
    $source=Join-Path $temp 'source';$state=Join-Path $temp 'state';$target=Join-Path $temp 'target'
    New-Item -ItemType Directory -Path $source,$state|Out-Null
    Set-Content -LiteralPath (Join-Path $source 'sample.txt') -Value 'fixture'
    Assert-Installer (Test-Path $state) 'Isolated writable state directory was not created.'
    Assert-Installer (-not(Test-Path $target)) 'Isolated target should not exist before promotion.'
    $stateFile=Join-Path $state 'state.json'
    Set-Content -LiteralPath $stateFile -Value '{"state":"ASSESSED"}' -Encoding UTF8
    Assert-Installer (Test-Path $stateFile) 'Interrupted-run state fixture was not persisted.'
    Remove-Item -LiteralPath $stateFile
    Assert-Installer (-not(Test-Path $stateFile)) 'Installer-owned fixture cleanup failed.'

    # Approval idempotency and conflict protection.
    $approvalState=Join-Path $temp 'approval-state';$approvalRun='APPROVAL-IDEMPOTENCY'
    $approvalRunDir=Join-Path (Join-Path $approvalState 'runs') $approvalRun
    New-Item -ItemType Directory -Path $approvalRunDir -Force|Out-Null
    $approvalTarget=Join-Path $temp 'approval-target'
    $approvalPacket=[pscustomobject][ordered]@{
        run_id=$approvalRun;source_commit=('a'*40);package_hash=('D'*64)
        target_path=$approvalTarget
    }
    $approvalPacket|ConvertTo-Json|Set-Content -LiteralPath (Join-Path $approvalRunDir 'final_approval_packet.json') -Encoding UTF8
    '{}'|Set-Content -LiteralPath (Join-Path $approvalRunDir 'run_state.json') -Encoding UTF8
    $firstApproval=Invoke-ZOOSInstaller -Mode Approve -SourcePath $source -TargetPath $approvalTarget -StatePath $approvalState -RunId $approvalRun -ApprovingAuthority 'Test Authority' -ApprovalDecision APPROVE
    Assert-Installer ($firstApproval.state-eq'VERIFIED') 'Initial approval was not recorded.'
    $approvalRecordPath=Join-Path $approvalRunDir 'approval_record.json'
    $originalApproval=Get-Content $approvalRecordPath -Raw|ConvertFrom-Json
    Start-Sleep -Milliseconds 20
    $secondApproval=Invoke-ZOOSInstaller -Mode Approve -SourcePath $source -TargetPath $approvalTarget -StatePath $approvalState -RunId $approvalRun -ApprovingAuthority 'Test Authority' -ApprovalDecision APPROVE
    $repeatedApproval=Get-Content $approvalRecordPath -Raw|ConvertFrom-Json
    Assert-Installer ($secondApproval.state-eq'VERIFIED' -and $secondApproval.approval_status-eq'APPROVAL_ALREADY_RECORDED') 'Identical duplicate approval was not idempotent.'
    Assert-Installer ($repeatedApproval.approval_timestamp-eq$originalApproval.approval_timestamp) 'Duplicate approval changed the original timestamp.'
    $journalText=Get-Content (Join-Path $approvalRunDir 'journal.jsonl') -Raw
    Assert-Installer ($journalText-match'APPROVAL_ALREADY_RECORDED') 'Duplicate approval journal event was not recorded.'
    $conflictApproval=Invoke-ZOOSInstaller -Mode Approve -SourcePath $source -TargetPath $approvalTarget -StatePath $approvalState -RunId $approvalRun -ApprovingAuthority 'Other Authority' -ApprovalDecision APPROVE
    Assert-Installer ($conflictApproval.state-eq'BLOCKED' -and $conflictApproval.governance_flag-eq'APPROVAL_CONFLICT') 'Conflicting duplicate approval was not blocked.'
    Assert-Installer ((Get-Content $approvalRecordPath -Raw|ConvertFrom-Json).approving_authority-eq'Test Authority') 'Conflicting approval overwrote the existing record.'

    # Structured exception evidence and stable unresolved schema.
    $failureState=Join-Path $temp 'failure-state';$failureRun='FAILURE-EVIDENCE'
    $failureResult=Invoke-ZOOSInstaller -Mode Assess -SourcePath $source -TargetPath (Join-Path $temp 'failure-target') -StatePath $failureState -RunId $failureRun
    $failureRunDir=Join-Path (Join-Path $failureState 'runs') $failureRun
    Assert-Installer ($failureResult.state-in@('FAILED_SAFE','BLOCKED')) 'Isolated invalid source did not fail safely.'
    $failureRecordPath=Join-Path $failureRunDir 'failure_record.json'
    Assert-Installer (Test-Path $failureRecordPath) 'Structured failure_record.json was not created.'
    if(Test-Path $failureRecordPath){
        $failureRecord=Get-Content $failureRecordPath -Raw|ConvertFrom-Json
        Assert-Installer (-not[string]::IsNullOrWhiteSpace("$($failureRecord.exception_message)")) 'Failure record exception message is empty.'
        Assert-Installer ($failureRecord.PSObject.Properties['exception_type'] -and $failureRecord.PSObject.Properties['mode'] -and $failureRecord.PSObject.Properties['checkpoint']) 'Failure record required fields are missing.'
    }
    $failureJournal=Get-Content (Join-Path $failureRunDir 'journal.jsonl') -Raw
    Assert-Installer ($failureJournal-notmatch'"message":""') 'Failure journal contains an empty message.'
    $flags=Get-Content (Join-Path $failureRunDir 'unresolved_flags.json') -Raw|ConvertFrom-Json
    Assert-Installer ($flags.schema_version-eq'1.0.0' -and $flags.run_id-eq$failureRun -and $null-ne$flags.findings) 'unresolved_flags.json does not use the stable envelope.'

    # Historical 1.0.0 state cannot resume under 1.0.2.
    $oldState=Join-Path $temp 'old-state';$oldRun='OLD-PACKAGE-RUN';$oldRunDir=Join-Path (Join-Path $oldState 'runs') $oldRun
    New-Item -ItemType Directory -Path $oldRunDir -Force|Out-Null
    $oldStateFile=Join-Path $oldRunDir 'run_state.json'
    [pscustomobject]@{run_id=$oldRun;installer_version='1.0.0';state='FAILED_SAFE'}|ConvertTo-Json|Set-Content $oldStateFile -Encoding UTF8
    Set-Content "$oldStateFile.sha256" (Get-ZOOSInstallerFileHash $oldStateFile) -Encoding Ascii
    [pscustomobject]@{package_hash=('0'*64)}|ConvertTo-Json|Set-Content (Join-Path $oldRunDir 'final_approval_packet.json') -Encoding UTF8
    $oldBefore=Get-ZOOSInstallerFileHash $oldStateFile
    $resumeOld=Invoke-ZOOSInstaller -Mode Resume -SourcePath $source -TargetPath (Join-Path $temp 'old-target') -StatePath $oldState -RunId $oldRun
    Assert-Installer ($resumeOld.state-eq'BLOCKED' -and $resumeOld.governance_flag-eq'PACKAGE_IDENTITY_CHANGED') 'Installer 1.0.0 run was not blocked from 1.0.2 resume.'
    Assert-Installer ((Get-ZOOSInstallerFileHash $oldStateFile)-eq$oldBefore) 'Historical run state was modified by blocked resume.'

    # Generated rollback and approval Markdown contain evaluated values.
    $module=Get-Module ZOOS.Installer
    $markdownRun=Join-Path $temp 'markdown-run';$markdownStage=Join-Path $markdownRun 'staging\ZOOS'
    New-Item -ItemType Directory -Path $markdownStage -Force|Out-Null
    Set-Content (Join-Path $markdownStage 'payload.txt') 'payload'
    $markdownContext=[pscustomobject]@{
        run_id='MARKDOWN-RUN';run_directory=$markdownRun;target_path=(Join-Path $temp 'markdown-target')
        backup_path=(Join-Path $markdownRun 'backup');redaction_patterns=@();state_path=$temp
        staging_path=$markdownStage;findings=[Collections.Generic.List[object]]::new()
        corrections=[Collections.Generic.List[object]]::new();benchmarks=[ordered]@{}
    }
    $rollbackPlan=& $module {param($c) New-ZOOSRollbackPlan $c} $markdownContext
    $environment=[pscustomobject]@{windows_edition='Test'}
    $identity=[pscustomobject]@{commit=('a'*40);accepted_tag='test-tag';branch='test-branch'}
    $integrity=[pscustomobject]@{package_hash=('E'*64);files=@();manifest=[pscustomobject]@{installer_version='1.0.2'}}
    $validation=[pscustomobject]@{passed=$true;results=@()}
    $approvalPacket=& $module {param($c,$e,$i,$g,$v,$r) New-ZOOSInstallerApprovalPacket $c $e $i $g $v $r 'READY_FOR_FINAL_APPROVAL'} $markdownContext $environment $identity $integrity $validation $rollbackPlan
    $approvalMarkdown=Get-Content $approvalPacket.markdown -Raw
    $rollbackMarkdown=Get-Content (Join-Path $markdownRun 'rollback_plan.md') -Raw
    Assert-Installer ((Test-ZOOSGeneratedMarkdown $approvalMarkdown).valid) 'Approval Markdown contains unevaluated PowerShell tokens.'
    Assert-Installer ((Test-ZOOSGeneratedMarkdown $rollbackMarkdown).valid) 'Rollback Markdown contains unevaluated PowerShell tokens.'
    Assert-Installer (($approvalMarkdown-match'MARKDOWN-RUN') -and ($approvalMarkdown-match[regex]::Escape($markdownContext.target_path))) 'Approval Markdown does not contain actual values.'
    Assert-Installer ($rollbackMarkdown-match'Prior target exists: `False`') 'Rollback Markdown does not contain actual target-existence value.'

    # Rollback-plan scalar types, invariants, and round-trip behavior.
    $persistedPlan=Get-Content (Join-Path $markdownRun 'rollback_plan.json') -Raw|ConvertFrom-Json
    Assert-Installer ((Test-ZOOSRollbackPlan $persistedPlan).valid) 'New-target rollback plan was rejected.'
    Assert-Installer ($persistedPlan.target_existed -is [bool] -and $persistedPlan.target_existed-eq$false) 'New-target target_existed is not Boolean false.'
    Assert-Installer ($persistedPlan.backup_required -is [bool] -and $persistedPlan.backup_required-eq$false) 'New-target backup_required is not Boolean false.'
    Assert-Installer ($persistedPlan.backup_path -is [string]) 'Rollback backup_path is not a string.'
    $replacementPlan=$persistedPlan.PSObject.Copy()
    $replacementPlan.target_existed=$true;$replacementPlan.backup_required=$true
    $replacementPlan.rollback_method='Restore verified same-run backup'
    Assert-Installer ((Test-ZOOSRollbackPlan $replacementPlan).valid) 'Replacement rollback plan with Boolean values was rejected.'
    $badBoolean=$persistedPlan.PSObject.Copy();$badBoolean.target_existed=[pscustomobject]@{}
    Assert-Installer ((Test-ZOOSRollbackPlan $badBoolean).valid -eq $false) 'Object-valued target_existed was accepted.'
    $badPath=$persistedPlan.PSObject.Copy();$badPath.backup_path=[pscustomobject]@{Length=74}
    Assert-Installer ((Test-ZOOSRollbackPlan $badPath).valid -eq $false) 'Object-valued backup_path was accepted.'
    $inconsistent=$persistedPlan.PSObject.Copy();$inconsistent.backup_required=$true
    Assert-Installer ((Test-ZOOSRollbackPlan $inconsistent).valid -eq $false) 'Inconsistent new-target backup requirement was accepted.'

    # Rollback removes only a receipt-owned new target.
    $rollbackTarget=Join-Path $temp 'rollback-new-target'
    New-Item -ItemType Directory -Path $rollbackTarget|Out-Null
    [pscustomobject]@{run_id=$markdownContext.run_id;package_hash=('E'*64);source_commit=('a'*40);target_path=$rollbackTarget}|ConvertTo-Json|Set-Content (Join-Path $rollbackTarget '.zoos-install-receipt.json') -Encoding UTF8
    Set-Content (Join-Path $rollbackTarget 'payload.txt') 'promoted'
    $rollbackContext=$markdownContext.PSObject.Copy();$rollbackContext.target_path=$rollbackTarget
    $persistedPlan.target_path=$rollbackTarget
    $persistedPlan|ConvertTo-Json -Depth 20|Set-Content (Join-Path $markdownRun 'rollback_plan.json') -Encoding UTF8
    $null=& $module {param($c) Invoke-ZOOSInstallerRollback $c} $rollbackContext
    Assert-Installer (-not(Test-Path $rollbackTarget)) 'New installer-owned target was not removed by rollback.'

    # A 1.0.1 approval cannot match a 1.0.2 package packet.
    $oldApproval=$approval.PSObject.Copy();$oldApproval.package_hash=('1'*64)
    $newPacket=$packet.PSObject.Copy();$newPacket.package_hash=('2'*64)
    Assert-Installer (-not(Test-ZOOSApprovalRecord $oldApproval $newPacket)) 'A 1.0.1 package approval was accepted for 1.0.2.'
}finally{
    if(Test-Path $temp){Remove-Item -LiteralPath $temp -Recurse -Force}
}

if($failures.Count){
    $failures|ForEach-Object{Write-Error $_}
    Write-Host "FAIL: $($failures.Count) installer tests failed; $passes passed."
    exit 1
}
Write-Host "PASS: $passes installer assertions across $(@($fixture.cases).Count) governed scenarios"
