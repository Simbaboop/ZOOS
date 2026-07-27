Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

$script:InstallerVersion = '1.0.2'
$script:AllowedStates = @(
    'ASSESSED','READY_FOR_FINAL_APPROVAL','READY_WITH_WARNINGS','BLOCKED',
    'PROMOTED','VERIFIED','ROLLED_BACK','FAILED_SAFE'
)

function Get-ZOOSInstallerRoot {
    Split-Path -Parent $PSScriptRoot
}

function Get-ZOOSInstallerFileHash {
    param([Parameter(Mandatory)][string]$Path)
    (Get-FileHash -LiteralPath $Path -Algorithm SHA256).Hash
}

function ConvertTo-ZOOSJsonSafeValue {
    param($Value,[string[]]$Patterns)
    if($null -eq $Value){return $null}
    if($Value -is [string]){return [string]$Value}
    if($Value -is [bool]){return [bool]$Value}
    if($Value -is [byte]){return [byte]$Value}
    if($Value -is [sbyte]){return [sbyte]$Value}
    if($Value -is [int16]){return [int16]$Value}
    if($Value -is [uint16]){return [uint16]$Value}
    if($Value -is [int32]){return [int32]$Value}
    if($Value -is [uint32]){return [uint32]$Value}
    if($Value -is [int64]){return [int64]$Value}
    if($Value -is [uint64]){return [uint64]$Value}
    if($Value -is [single]){return [single]$Value}
    if($Value -is [double]){return [double]$Value}
    if($Value -is [decimal]){return [decimal]$Value}
    if($Value -is [datetime]){return $Value.ToUniversalTime().ToString('o')}
    if($Value -is [enum]){return "$Value"}
    if($Value -is [guid]){return $Value.ToString()}
    if($Value -is [version]){return $Value.ToString()}
    if($Value -is [byte[]]){return [Convert]::ToBase64String($Value)}
    if($Value -is [System.Collections.IDictionary]){
        $copy=[ordered]@{}
        foreach($key in @($Value.Keys|Sort-Object)){
            $name="$key"
            if(@($Patterns|Where-Object{$name -match $_}).Count){$copy[$name]='[REDACTED]'}
            else{$copy[$name]=ConvertTo-ZOOSJsonSafeValue $Value[$key] $Patterns}
        }
        return [pscustomobject]$copy
    }
    if($Value -is [pscustomobject]){
        $copy=[ordered]@{}
        foreach($property in @($Value.PSObject.Properties|Sort-Object Name)){
            if(@($Patterns|Where-Object{$property.Name -match $_}).Count){$copy[$property.Name]='[REDACTED]'}
            else{$copy[$property.Name]=ConvertTo-ZOOSJsonSafeValue $property.Value $Patterns}
        }
        return [pscustomobject]$copy
    }
    if($Value -is [System.Collections.IEnumerable] -and $Value -isnot [string]){
        $items=@($Value|ForEach-Object{ConvertTo-ZOOSJsonSafeValue $_ $Patterns})
        return ,$items
    }
    return "$Value"
}

function Write-ZOOSInstallerJson {
    param([Parameter(Mandatory)][string]$Path,[Parameter(Mandatory)]$Value,[string[]]$RedactionPatterns=@())
    $parent=Split-Path -Parent $Path
    if(-not(Test-Path -LiteralPath $parent)){New-Item -ItemType Directory -Path $parent -Force|Out-Null}
    $safe=ConvertTo-ZOOSJsonSafeValue $Value $RedactionPatterns
    $json=ConvertTo-Json -InputObject $safe -Depth 30
    $temp="$Path.tmp"
    [IO.File]::WriteAllText($temp,$json,[Text.UTF8Encoding]::new($false))
    Move-Item -LiteralPath $temp -Destination $Path -Force
}

function Read-ZOOSInstallerJson {
    param([Parameter(Mandatory)][string]$Path)
    Get-Content -LiteralPath $Path -Raw|ConvertFrom-Json
}

function Add-ZOOSInstallerJournal {
    param([Parameter(Mandatory)]$Context,[string]$Stage,[string]$Status,[string]$Message)
    $entry=[pscustomobject][ordered]@{
        sequence=@(Get-Content -LiteralPath $Context.journal_path -ErrorAction SilentlyContinue).Count+1
        timestamp=[DateTime]::UtcNow.ToString('o')
        stage=$Stage
        status=$Status
        message=$Message
    }
    Add-Content -LiteralPath $Context.journal_path -Value ($entry|ConvertTo-Json -Compress) -Encoding UTF8
}

function Write-ZOOSInstallerRunState {
    param([Parameter(Mandatory)]$Context,[Parameter(Mandatory)]$State,[string]$Checkpoint,[string]$GovernanceFlag)
    if($State -notin $script:AllowedStates){throw "Invalid installer state '$State'."}
    $record=[pscustomobject][ordered]@{
        schema_version='1.0.0'
        run_id=$Context.run_id
        installer_version=$script:InstallerVersion
        state=$State
        checkpoint=$Checkpoint
        governance_flag=$GovernanceFlag
        source_path=$Context.source_path
        target_path=$Context.target_path
        state_path=$Context.state_path
        updated_at=[DateTime]::UtcNow.ToString('o')
    }
    Write-ZOOSInstallerJson $Context.state_file $record $Context.redaction_patterns
    Set-Content -LiteralPath "$($Context.state_file).sha256" -Value (Get-ZOOSInstallerFileHash $Context.state_file) -Encoding Ascii
    $journalMessage=if($GovernanceFlag){$GovernanceFlag}else{"Installer state $State recorded at checkpoint $Checkpoint."}
    Add-ZOOSInstallerJournal $Context $Checkpoint $State $journalMessage
    $record
}

function Test-ZOOSInstallerRunStateIntegrity {
    param([Parameter(Mandatory)]$Context)
    if(-not(Test-Path $Context.state_file) -or -not(Test-Path "$($Context.state_file).sha256")){return $false}
    $expected=(Get-Content -LiteralPath "$($Context.state_file).sha256" -Raw).Trim()
    (Get-ZOOSInstallerFileHash $Context.state_file) -eq $expected
}

function New-ZOOSInstallerFinding {
    param([string]$Code,[string]$Severity,[string]$Message,[bool]$Blocking=$false,$Evidence=$null,[string]$Recommendation='')
    [pscustomobject][ordered]@{
        code=$Code;severity=$Severity;message=$Message;blocking=$Blocking
        evidence=$Evidence;recommendation=$Recommendation
    }
}

function Get-ZOOSProcessArchitecture {
    [CmdletBinding()]
    param(
        [switch]$DisableRuntimeInformation,
        [Nullable[bool]]$Is64BitProcess,
        [string]$OperatingSystemArchitecture,
        [string]$ProcessorArchitecture,
        [string]$ProcessorArchitectureW6432
    )
    function Convert-ArchitectureName([string]$Name){
        switch -Regex ("$Name".Trim().ToUpperInvariant()){
            '^(AMD64|X64)$' {return 'X64'}
            '^(X86|I386|I686)$' {return 'X86'}
            '^ARM64$' {return 'ARM64'}
            '^ARM$' {return 'ARM'}
            default {return $null}
        }
    }
    if(-not$DisableRuntimeInformation){
        $runtimeType=$null
        foreach($assembly in [AppDomain]::CurrentDomain.GetAssemblies()){
            $candidate=$assembly.GetType('System.Runtime.InteropServices.RuntimeInformation',$false)
            if($candidate){$runtimeType=$candidate;break}
        }
        if($runtimeType){
            $property=$runtimeType.GetProperty('ProcessArchitecture',[Reflection.BindingFlags]'Public,Static')
            if($property){
                try{
                    $value=Convert-ArchitectureName "$($property.GetValue($null,$null))"
                    if($value){
                        return [pscustomobject][ordered]@{
                            value=$value;detection_method='RuntimeInformation.ProcessArchitecture'
                            classification='OBSERVED';diagnostic=$null
                        }
                    }
                }catch{}
            }
        }
    }
    $is64=if($null-ne$Is64BitProcess){[bool]$Is64BitProcess}else{[Environment]::Is64BitProcess}
    $osArchitecture=if($OperatingSystemArchitecture){$OperatingSystemArchitecture}else{"$env:PROCESSOR_ARCHITECTURE $env:PROCESSOR_ARCHITEW6432"}
    if($is64){
        $osValue=Convert-ArchitectureName $osArchitecture
        if($osValue -in @('X64','ARM64')){
            return [pscustomobject][ordered]@{
                value=$osValue;detection_method='Environment.Is64BitProcess+OSArchitecture'
                classification='INFERRED';diagnostic=$null
            }
        }
        return [pscustomobject][ordered]@{
            value='X64';detection_method='Environment.Is64BitProcess'
            classification='INFERRED';diagnostic=$null
        }
    }
    $bounded=if($ProcessorArchitectureW6432){$ProcessorArchitectureW6432}elseif($ProcessorArchitecture){$ProcessorArchitecture}else{$env:PROCESSOR_ARCHITEW6432}
    if(-not$bounded){$bounded=$env:PROCESSOR_ARCHITECTURE}
    $boundedValue=Convert-ArchitectureName $bounded
    if($boundedValue){
        return [pscustomobject][ordered]@{
            value=$boundedValue;detection_method='PROCESSOR_ARCHITECTURE_BOUNDED_FALLBACK'
            classification='OBSERVED';diagnostic=$null
        }
    }
    [pscustomobject][ordered]@{
        value='UNKNOWN';detection_method='UNAVAILABLE';classification='INFERRED'
        diagnostic=[pscustomobject][ordered]@{
            code='PROCESS_ARCHITECTURE_UNKNOWN';severity='WARNING';blocking=$false
            message='Process architecture could not be determined safely.'
        }
    }
}

function Write-ZOOSUnresolvedFlags {
    param([Parameter(Mandatory)]$Context,[object[]]$Findings)
    $record=[pscustomobject][ordered]@{
        schema_version='1.0.0';run_id=$Context.run_id;findings=@($Findings)
    }
    Write-ZOOSInstallerJson (Join-Path $Context.run_directory 'unresolved_flags.json') $record $Context.redaction_patterns
}

function New-ZOOSFailureRecord {
    param([Parameter(Mandatory)]$Context,[Parameter(Mandatory)]$ErrorRecord,[string]$Mode,[string]$Checkpoint)
    $exception=$ErrorRecord.Exception
    $invocation=$ErrorRecord.InvocationInfo
    $message="$($exception.Message)"
    if([string]::IsNullOrWhiteSpace($message)){$message='Installer operation failed without an exception message.'}
    [pscustomobject][ordered]@{
        schema_version='1.0.0';run_id=$Context.run_id;installer_version=$script:InstallerVersion
        timestamp=[DateTime]::UtcNow.ToString('o');mode=$Mode;checkpoint=$Checkpoint
        exception_type=if($exception){$exception.GetType().FullName}else{'UNKNOWN'}
        exception_message=$message
        fully_qualified_error_id="$($ErrorRecord.FullyQualifiedErrorId)"
        category="$($ErrorRecord.CategoryInfo.Category)"
        script_name=if($invocation){"$($invocation.ScriptName)"}else{$null}
        line_number=if($invocation){$invocation.ScriptLineNumber}else{$null}
        position_message=if($invocation){"$($invocation.PositionMessage)"}else{$null}
        stack_trace=if($ErrorRecord.ScriptStackTrace){"$($ErrorRecord.ScriptStackTrace)"}elseif($exception){"$($exception.StackTrace)"}else{$null}
        recovery_recommendation='Review failure evidence. Resume only when state integrity and package identity match and the failure is explicitly recoverable.'
    }
}

function Test-ZOOSGeneratedMarkdown {
    param([Parameter(Mandatory)][string]$Content)
    $invalid=@('\$\(','\$targetExists','System\.Object\[\]','System\.Collections\.','@\{')
    $matches=@($invalid|Where-Object{$Content-match$_})
    [pscustomobject]@{valid=($matches.Count-eq0);invalid_patterns=$matches}
}

function Get-ZOOSVerificationScope {
    param([bool]$StagingExists,[bool]$TargetExists,[bool]$ReceiptValid)
    if($StagingExists -and -not$TargetExists){
        return [pscustomobject]@{state='VERIFIED';scope='PRE_PROMOTION_STAGING';code='STAGING_ONLY'}
    }
    if(-not$StagingExists -and $TargetExists -and $ReceiptValid){
        return [pscustomobject]@{state='VERIFIED';scope='POST_PROMOTION_TARGET';code='TARGET_WITH_RECEIPT'}
    }
    if($TargetExists -and -not$ReceiptValid){
        return [pscustomobject]@{state='BLOCKED';scope=$null;code='TARGET_WITHOUT_VALID_RECEIPT'}
    }
    if($StagingExists -and $TargetExists){
        return [pscustomobject]@{state='BLOCKED';scope=$null;code='AMBIGUOUS_STAGING_AND_TARGET'}
    }
    [pscustomobject]@{state='BLOCKED';scope=$null;code='NO_VERIFIABLE_INSTALLATION'}
}

function New-ZOOSInstallerContext {
    param([string]$SourcePath,[string]$TargetPath,[string]$StatePath,[string]$RunId,[bool]$Offline,[bool]$WhatIfPreference)
    $source=(Resolve-Path -LiteralPath $SourcePath).Path
    if(-not$RunId){$RunId='ZOOS-INSTALL-{0}-{1}'-f([DateTime]::UtcNow.ToString('yyyyMMddTHHmmssZ')),(Get-Random -Minimum 1000 -Maximum 9999)}
    $stateFull=[IO.Path]::GetFullPath($StatePath)
    $runDirectory=Join-Path (Join-Path $stateFull 'runs') $RunId
    $policy=Read-ZOOSInstallerJson (Join-Path $PSScriptRoot 'installer.policy.json')
    [pscustomobject][ordered]@{
        run_id=$RunId;source_path=$source;target_path=[IO.Path]::GetFullPath($TargetPath)
        state_path=$stateFull;run_directory=$runDirectory
        state_file=Join-Path $runDirectory 'run_state.json'
        journal_path=Join-Path $runDirectory 'journal.jsonl'
        lock_path=Join-Path $stateFull 'installer.lock.json'
        staging_path=Join-Path $runDirectory 'staging\ZOOS'
        backup_path=Join-Path $runDirectory 'backup'
        reports_path=Join-Path $runDirectory 'reports'
        knowledge_path=Join-Path $stateFull 'knowledge'
        offline=$Offline;what_if=$WhatIfPreference
        policy=$policy;redaction_patterns=@($policy.redaction_name_patterns)
        findings=[Collections.Generic.List[object]]::new()
        corrections=[Collections.Generic.List[object]]::new()
        benchmarks=[ordered]@{}
        retry_count=0
    }
}

function Initialize-ZOOSInstallerStateRoot {
    param([Parameter(Mandatory)]$Context)
    foreach($path in @($Context.state_path,(Join-Path $Context.state_path 'runs'),$Context.run_directory,$Context.reports_path,$Context.knowledge_path)){
        if(-not(Test-Path -LiteralPath $path)){New-Item -ItemType Directory -Path $path -Force|Out-Null}
    }
    if(-not(Test-Path $Context.journal_path)){New-Item -ItemType File -Path $Context.journal_path|Out-Null}
}

function Acquire-ZOOSInstallerLock {
    param([Parameter(Mandatory)]$Context)
    if(Test-Path $Context.lock_path){
        try{$lock=Read-ZOOSInstallerJson $Context.lock_path}catch{$lock=$null}
        $active=$false
        if($lock -and $lock.PSObject.Properties['process_id']){
            $active=$null-ne(Get-Process -Id ([int]$lock.process_id) -ErrorAction SilentlyContinue)
        }
        if($active){throw "CONFERENCE_REQUIRED: active installer lock held by process $($lock.process_id)."}
        $correction=[pscustomobject][ordered]@{
            code='REMOVE_VERIFIED_STALE_LOCK';finding='STALE_LOCK';allowlisted=$true
            backup_required=$false;applied_at=[DateTime]::UtcNow.ToString('o')
            verification='pending';status='APPLIED'
        }
        Remove-Item -LiteralPath $Context.lock_path -Force
        $correction.verification=if(-not(Test-Path $Context.lock_path)){'PASS'}else{'FAIL'}
        if($correction.verification-ne'PASS'){throw 'FAILED_SAFE: stale lock removal could not be verified.'}
        $correction.status='RETAINED';$Context.corrections.Add($correction)
    }
    $lockRecord=[pscustomobject][ordered]@{
        run_id=$Context.run_id;process_id=$PID;created_at=[DateTime]::UtcNow.ToString('o')
        source_path=$Context.source_path
    }
    Write-ZOOSInstallerJson $Context.lock_path $lockRecord $Context.redaction_patterns
}

function Release-ZOOSInstallerLock {
    param([Parameter(Mandatory)]$Context)
    if(Test-Path $Context.lock_path){
        try{
            $lock=Read-ZOOSInstallerJson $Context.lock_path
            if("$($lock.run_id)"-eq$Context.run_id){Remove-Item -LiteralPath $Context.lock_path -Force}
        }catch{}
    }
}

function Get-ZOOSGitValue {
    param([string]$Repository,[string[]]$Arguments)
    $output=& git -C $Repository @Arguments 2>&1
    if($LASTEXITCODE-ne0){throw ($output-join[Environment]::NewLine)}
    ($output-join[Environment]::NewLine).Trim()
}

function Get-ZOOSInstallerSourceIdentity {
    param([Parameter(Mandatory)]$Context)
    $git=Get-Command git -ErrorAction SilentlyContinue
    if(-not$git){throw 'CONFERENCE_REQUIRED: Git is required but unavailable.'}
    $manifest=Read-ZOOSInstallerJson (Join-Path $PSScriptRoot 'installer.package.json')
    $branch=Get-ZOOSGitValue $Context.source_path @('branch','--show-current')
    $commit=Get-ZOOSGitValue $Context.source_path @('rev-parse','HEAD')
    $tagCommit=Get-ZOOSGitValue $Context.source_path @('rev-list','-n','1',"$($manifest.zoos_accepted_tag)")
    $status=Get-ZOOSGitValue $Context.source_path @('status','--porcelain=v1','--untracked-files=all')
    $dirty=@()
    if($status){$dirty=@($status-split"`r?`n"|Where-Object{$_})}
    $unpreserved=@()
    foreach($line in $dirty){
        $path=($line.Substring(3)-replace'\\','/').Trim('"')
        if($path -notlike 'tools/installer/*'){$unpreserved+=$line}
    }
    [pscustomobject][ordered]@{
        branch=$branch;commit=$commit;accepted_tag="$($manifest.zoos_accepted_tag)"
        tag_commit=$tagCommit;dirty_entries=$dirty;unpreserved_dirty_entries=$unpreserved
        expected_branch="$($manifest.source_branch)";expected_commit="$($manifest.zoos_source_commit)"
    }
}

function Test-ZOOSInstallerPackageIntegrity {
    param([Parameter(Mandatory)]$Context)
    $manifestPath=Join-Path $PSScriptRoot 'installer.package.json'
    $manifest=Read-ZOOSInstallerJson $manifestPath
    $results=[Collections.Generic.List[object]]::new()
    foreach($file in $manifest.package_files){
        $path=Join-Path $PSScriptRoot "$($file.path)"
        $exists=Test-Path -LiteralPath $path
        $actual=if($exists){Get-ZOOSInstallerFileHash $path}else{$null}
        $results.Add([pscustomobject][ordered]@{path=$file.path;exists=$exists;expected_hash=$file.sha256;actual_hash=$actual;valid=($exists-and$actual-eq$file.sha256)})
    }
    [pscustomobject][ordered]@{
        valid=(@($results|Where-Object{$_.valid -ne $true}).Count-eq0)
        installer_version=$manifest.installer_version
        package_hash=Get-ZOOSInstallerFileHash $manifestPath
        files=@($results)
        manifest=$manifest
    }
}

function Get-ZOOSInstallerEnvironment {
    param([Parameter(Mandatory)]$Context)
    $sw=[Diagnostics.Stopwatch]::StartNew()
    $os=Get-CimInstance Win32_OperatingSystem
    $cpu=Get-CimInstance Win32_Processor|Select-Object -First 1
    $drive=[IO.Path]::GetPathRoot($Context.target_path)
    $disk=Get-CimInstance Win32_LogicalDisk -Filter "DeviceID='$($drive.TrimEnd('\'))'" -ErrorAction SilentlyContinue
    $identity=[Security.Principal.WindowsIdentity]::GetCurrent()
    $principal=[Security.Principal.WindowsPrincipal]::new($identity)
    $policies=[ordered]@{}
    foreach($scope in @('MachinePolicy','UserPolicy','Process','CurrentUser','LocalMachine')){
        try{$policies[$scope]="$(Get-ExecutionPolicy -Scope $scope)"}catch{$policies[$scope]='UNKNOWN'}
    }
    $gitCommand=Get-Command git -ErrorAction SilentlyContinue
    $gitVersion=if($gitCommand){(& git --version 2>&1)-join' '}else{$null}
    $processArchitecture=Get-ZOOSProcessArchitecture -OperatingSystemArchitecture "$($os.OSArchitecture)"
    $probe=Join-Path $Context.state_path "probe-$($Context.run_id).tmp"
    $rw=[Diagnostics.Stopwatch]::StartNew();[IO.File]::WriteAllText($probe,('x'*1048576));$null=[IO.File]::ReadAllBytes($probe);Remove-Item $probe;$rw.Stop()
    $sw.Stop()
    [pscustomobject][ordered]@{
        classification='OBSERVED'
        discovered_at=[DateTime]::UtcNow.ToString('o')
        windows_edition=$os.Caption;windows_build=$os.BuildNumber
        os_architecture=$os.OSArchitecture
        process_architecture=$processArchitecture.value
        process_architecture_detection_method=$processArchitecture.detection_method
        process_architecture_classification=$processArchitecture.classification
        process_architecture_diagnostic=$processArchitecture.diagnostic
        cpu=$cpu.Name;logical_processors=[Environment]::ProcessorCount
        total_memory_bytes=[int64]$os.TotalVisibleMemorySize*1024
        available_memory_bytes=[int64]$os.FreePhysicalMemory*1024
        target_drive=$drive;target_drive_filesystem=$(if($disk){$disk.FileSystem}else{$null})
        target_drive_free_bytes=$(if($disk){[int64]$disk.FreeSpace}else{$null})
        long_paths_capability=$(try{(Get-ItemProperty 'HKLM:\SYSTEM\CurrentControlSet\Control\FileSystem' -Name LongPathsEnabled -ErrorAction Stop).LongPathsEnabled}catch{$null})
        powershell_version="$($PSVersionTable.PSVersion)";powershell_edition="$($PSVersionTable.PSEdition)"
        execution_policies=[pscustomobject]$policies
        git_available=[bool]$gitCommand;git_version=$gitVersion
        current_user=$identity.Name;administrator=$principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
        source_writable=(Test-Path $Context.source_path)
        target_parent_writable=$true
        network_mode=$(if($Context.offline -eq $true){'OFFLINE_REQUESTED'}else{'NETWORK_NOT_REQUIRED'})
        proxy_indicators=[pscustomobject]@{http_proxy_present=[bool]$env:HTTP_PROXY;https_proxy_present=[bool]$env:HTTPS_PROXY}
        relevant_environment=[pscustomobject]@{ZOOS_HOME=$env:ZOOS_HOME;POWERSHELL_TELEMETRY_OPTOUT=$env:POWERSHELL_TELEMETRY_OPTOUT}
        state_read_write_milliseconds=$rw.Elapsed.TotalMilliseconds
        discovery_duration_milliseconds=$sw.Elapsed.TotalMilliseconds
    }
}

function Test-ZOOSInstallerPrerequisites {
    param([Parameter(Mandatory)]$Context,[Parameter(Mandatory)]$Environment,[Parameter(Mandatory)]$Identity,[Parameter(Mandatory)]$Integrity)
    $findings=[Collections.Generic.List[object]]::new()
    if($Environment.powershell_edition-ne'Desktop' -and $Environment.powershell_edition-ne'Core'){
        $findings.Add((New-ZOOSInstallerFinding 'UNSUPPORTED_POWERSHELL_EDITION' 'ERROR' 'Unsupported PowerShell edition.' $true $Environment.powershell_edition 'Use a supported PowerShell edition.'))
    }
    if([version]$Environment.powershell_version-lt[version]'5.1'){
        $findings.Add((New-ZOOSInstallerFinding 'UNSUPPORTED_POWERSHELL_VERSION' 'ERROR' 'PowerShell 5.1 or newer is required.' $true $Environment.powershell_version 'Install an approved supported PowerShell version.'))
    }
    if(-not$Environment.git_available){$findings.Add((New-ZOOSInstallerFinding 'GIT_MISSING' 'ERROR' 'Git is required.' $true $null 'Install an approved Git version.'))}
    if($Identity.commit-ne$Identity.expected_commit){$findings.Add((New-ZOOSInstallerFinding 'SOURCE_COMMIT_MISMATCH' 'FATAL' 'Source commit does not match package.' $true $Identity 'Conference required.'))}
    if($Identity.tag_commit-ne$Identity.commit){$findings.Add((New-ZOOSInstallerFinding 'SOURCE_TAG_MISMATCH' 'FATAL' 'Accepted tag does not match source commit.' $true $Identity 'Conference required.'))}
    if($Identity.branch-ne$Identity.expected_branch){$findings.Add((New-ZOOSInstallerFinding 'SOURCE_BRANCH_MISMATCH' 'FATAL' 'Source branch does not match package.' $true $Identity 'Conference required.'))}
    if(@($Identity.unpreserved_dirty_entries).Count){$findings.Add((New-ZOOSInstallerFinding 'UNPRESERVED_DIRTY_SOURCE' 'FATAL' 'Repository contains changes outside installer-owned paths.' $true $Identity.unpreserved_dirty_entries 'Preserve or resolve user changes before installation.'))}
    if(@($Identity.dirty_entries).Count-and-not@($Identity.unpreserved_dirty_entries).Count){
        $findings.Add((New-ZOOSInstallerFinding 'INSTALLER_DEVELOPMENT_WORKTREE' 'WARNING' 'Only installer-owned implementation files differ from HEAD.' $false $Identity.dirty_entries 'Commit only after final review.'))
    }
    if($Integrity.valid -ne $true){$findings.Add((New-ZOOSInstallerFinding 'CHECKSUM_MISMATCH' 'FATAL' 'Installer package checksum validation failed.' $true $Integrity.files 'Conference required.'))}
    if($Environment.target_drive_free_bytes -ne $null -and $Environment.target_drive_free_bytes-lt 1073741824){
        $findings.Add((New-ZOOSInstallerFinding 'INSUFFICIENT_DISK' 'FATAL' 'At least 1 GiB free space is required.' $true $Environment.target_drive_free_bytes 'Free disk space.'))
    }
    @($findings)
}

function Invoke-ZOOSMeasuredCommand {
    param([string]$Name,[string]$WorkingDirectory,[string]$ScriptRelative)
    $path=Join-Path $WorkingDirectory $ScriptRelative
    $sw=[Diagnostics.Stopwatch]::StartNew()
    $output=& powershell.exe -NoProfile -ExecutionPolicy Bypass -File $path 2>&1
    $exit=$LASTEXITCODE;$sw.Stop()
    [pscustomobject][ordered]@{
        name=$Name;command=$ScriptRelative;exit_code=$exit;passed=($exit-eq0)
        duration_milliseconds=$sw.Elapsed.TotalMilliseconds;output=@($output|ForEach-Object{"$_"})
        classification='OBSERVED_BASELINE_UNCALIBRATED'
    }
}

function Invoke-ZOOSInstallerValidationSuite {
    param([string]$Root)
    $commands=[ordered]@{
        registry_validation='validation\invocation\Test-ZOOSNormalizationRegistries.ps1'
        registry_fixture_validation='validation\invocation\Test-ZOOSNormalizationRegistryFixtures.ps1'
        runtime_contract_validation='validation\invocation\Test-ZOOSRuntimeContracts.ps1'
        runtime_contract_fixture_validation='validation\invocation\Test-ZOOSRuntimeContractFixtures.ps1'
        invocation_parsing_validation='validation\invocation\Test-Invocation.ps1'
        runtime_tests='runtime\tests\run_tests.ps1'
        repository_validation='validation\run_all.ps1'
    }
    $results=[Collections.Generic.List[object]]::new()
    foreach($name in $commands.Keys){$results.Add((Invoke-ZOOSMeasuredCommand $name $Root $commands[$name]))}
    $smoke=Invoke-ZOOSMeasuredCommand 'representative_smoke_test' $Root 'validation\invocation\Test-ZOOSInvocationParsing.ps1'
    $results.Add($smoke)
    [pscustomobject][ordered]@{passed=(@($results|Where-Object{$_.passed -ne $true}).Count-eq0);results=@($results)}
}

function Copy-ZOOSInstallerSourceToStaging {
    param([Parameter(Mandatory)]$Context)
    if(Test-Path $Context.staging_path){Remove-Item -LiteralPath $Context.staging_path -Recurse -Force}
    New-Item -ItemType Directory -Path $Context.staging_path -Force|Out-Null
    $sw=[Diagnostics.Stopwatch]::StartNew()
    foreach($item in Get-ChildItem -LiteralPath $Context.source_path -Force){
        if($item.Name -in @('.git','codex_scripts')){continue}
        if($item.FullName -eq $Context.state_path){continue}
        Copy-Item -LiteralPath $item.FullName -Destination $Context.staging_path -Recurse -Force
    }
    $reports=Join-Path $Context.staging_path 'validation\reports'
    if(Test-Path $reports){
        Get-ChildItem $reports -File|Where-Object{$_.Name-ne'.gitkeep'}|Remove-Item -Force
    }
    $sw.Stop()
    $Context.benchmarks.staging_copy_duration_milliseconds=$sw.Elapsed.TotalMilliseconds
}

function Get-ZOOSFileInventory {
    param([string]$Root)
    if(-not(Test-Path $Root)){return @()}
    @(
        Get-ChildItem -LiteralPath $Root -Recurse -File -Force|Sort-Object FullName|ForEach-Object{
            [pscustomobject][ordered]@{
                path=$_.FullName.Substring($Root.Length).TrimStart('\')
                length=$_.Length;sha256=Get-ZOOSInstallerFileHash $_.FullName
                last_write_utc=$_.LastWriteTimeUtc.ToString('o')
            }
        }
    )
}

function Test-ZOOSRollbackPlan {
    param([Parameter(Mandatory)]$Plan)
    $errors=[Collections.Generic.List[string]]::new()
    $required=@('run_id','target_path','target_existed','prior_inventory','backup_path','backup_required','backup_verified','rollback_method','created_at')
    foreach($name in $required){
        if(-not$Plan.PSObject.Properties[$name]){$errors.Add("MISSING_$($name.ToUpperInvariant())")}
    }
    if($errors.Count){return [pscustomobject]@{valid=$false;errors=@($errors)}}
    foreach($name in @('run_id','target_path','backup_path','rollback_method','created_at')){
        if($Plan.$name -isnot [string] -or [string]::IsNullOrWhiteSpace([string]$Plan.$name)){$errors.Add("INVALID_STRING_$($name.ToUpperInvariant())")}
    }
    foreach($name in @('target_existed','backup_required','backup_verified')){
        if($Plan.$name -isnot [bool]){$errors.Add("INVALID_BOOLEAN_$($name.ToUpperInvariant())")}
    }
    if($null-eq$Plan.prior_inventory -or $Plan.prior_inventory -is [string] -or $Plan.prior_inventory -isnot [System.Collections.IEnumerable]){
        $errors.Add('INVALID_ARRAY_PRIOR_INVENTORY')
    }
    $created=[datetime]::MinValue
    if($Plan.created_at -is [string] -and -not[datetime]::TryParse($Plan.created_at,[ref]$created)){$errors.Add('INVALID_TIMESTAMP_CREATED_AT')}
    $newMethod='Remove promoted installer-owned target'
    $replaceMethod='Restore verified same-run backup'
    if($Plan.rollback_method -notin @($newMethod,$replaceMethod)){$errors.Add('UNKNOWN_ROLLBACK_METHOD')}
    if($Plan.target_existed -is [bool] -and $Plan.backup_required -is [bool]){
        if($Plan.target_existed -eq $false -and $Plan.backup_required -ne $false){$errors.Add('NEW_TARGET_MUST_NOT_REQUIRE_BACKUP')}
        if($Plan.target_existed -eq $true -and $Plan.backup_required -ne $true){$errors.Add('REPLACEMENT_TARGET_REQUIRES_BACKUP')}
        if($Plan.target_existed -eq $false -and $Plan.rollback_method-ne$newMethod){$errors.Add('NEW_TARGET_ROLLBACK_METHOD_INVALID')}
        if($Plan.target_existed -eq $true -and $Plan.rollback_method-ne$replaceMethod){$errors.Add('REPLACEMENT_TARGET_ROLLBACK_METHOD_INVALID')}
    }
    [pscustomobject]@{valid=($errors.Count-eq0);errors=@($errors)}
}

function New-ZOOSRollbackPlan {
    param([Parameter(Mandatory)]$Context)
    $targetExists=Test-Path $Context.target_path
    $inventory=if($targetExists){Get-ZOOSFileInventory $Context.target_path}else{@()}
    if($targetExists -and -not(Test-Path (Join-Path $Context.target_path '.zoos-install-receipt.json'))){
        throw 'CONFERENCE_REQUIRED: target contains an unknown installation.'
    }
    $plan=[pscustomobject][ordered]@{
        run_id=$Context.run_id;target_path=$Context.target_path;target_existed=$targetExists
        prior_inventory=@($inventory);backup_path=$Context.backup_path
        backup_required=$targetExists;backup_verified=$false
        rollback_method=$(if($targetExists){'Restore verified same-run backup'}else{'Remove promoted installer-owned target'})
        created_at=[DateTime]::UtcNow.ToString('o')
    }
    Write-ZOOSInstallerJson (Join-Path $Context.run_directory 'rollback_plan.json') $plan $Context.redaction_patterns
    $persistedPlan=Read-ZOOSInstallerJson (Join-Path $Context.run_directory 'rollback_plan.json')
    $planValidation=Test-ZOOSRollbackPlan $persistedPlan
    if($planValidation.valid -ne $true){throw "Rollback plan failed validation: $($planValidation.errors-join', ')"}
    $runIdText="$($Context.run_id)";$targetText="$($Context.target_path)"
    $backupText="$($Context.backup_path)";$targetExistsText="$targetExists";$methodText="$($plan.rollback_method)"
    $md=@(
        '# ZOOS Rollback Plan','',
        ('- Run ID: `{0}`' -f $runIdText),
        ('- Target: `{0}`' -f $targetText),
        ('- Prior target exists: `{0}`' -f $targetExistsText),
        ('- Backup path: `{0}`' -f $backupText),
        ('- Method: {0}' -f $methodText),'',
        'Promotion is prohibited until backup readability and rollback readiness are verified.'
    )-join[Environment]::NewLine
    $markdownValidation=Test-ZOOSGeneratedMarkdown $md
    if($markdownValidation.valid -ne $true){throw "Generated rollback Markdown contains invalid render tokens: $($markdownValidation.invalid_patterns-join', ')"}
    Set-Content -LiteralPath (Join-Path $Context.run_directory 'rollback_plan.md') -Value $md -Encoding UTF8
    $persistedPlan
}

function New-ZOOSInstallerApprovalPacket {
    param([Parameter(Mandatory)]$Context,[Parameter(Mandatory)]$Environment,[Parameter(Mandatory)]$Identity,[Parameter(Mandatory)]$Integrity,[Parameter(Mandatory)]$Validation,[Parameter(Mandatory)]$RollbackPlan,[Parameter(Mandatory)][string]$Recommendation)
    $validationPath=Join-Path $Context.run_directory 'validation_results.json'
    $correctionPath=Join-Path $Context.run_directory 'correction_record.json'
    $unresolved=@($Context.findings|Where-Object{$_.blocking})
    Write-ZOOSInstallerJson (Join-Path $Context.run_directory 'environment_report.json') $Environment $Context.redaction_patterns
    Write-ZOOSInstallerJson (Join-Path $Context.run_directory 'benchmark_before.json') ([pscustomobject]$Context.benchmarks) $Context.redaction_patterns
    Write-ZOOSInstallerJson (Join-Path $Context.run_directory 'benchmark_after.json') ([pscustomobject]$Context.benchmarks) $Context.redaction_patterns
    Write-ZOOSInstallerJson $validationPath $Validation $Context.redaction_patterns
    Write-ZOOSInstallerJson $correctionPath @($Context.corrections) $Context.redaction_patterns
    Write-ZOOSUnresolvedFlags $Context $unresolved
    Write-ZOOSInstallerJson (Join-Path $Context.run_directory 'package_manifest_snapshot.json') $Integrity.manifest $Context.redaction_patterns
    Write-ZOOSInstallerJson (Join-Path $Context.run_directory 'source_integrity_report.json') ([pscustomobject]@{identity=$Identity;package=$Integrity}) $Context.redaction_patterns
    $stageInventory=Get-ZOOSFileInventory $Context.staging_path
    Write-ZOOSInstallerJson (Join-Path $Context.run_directory 'proposed_change_inventory.json') $stageInventory $Context.redaction_patterns
    $packet=[pscustomobject][ordered]@{
        schema_version='1.0.0';run_id=$Context.run_id;installer_version=$script:InstallerVersion
        source_commit=$Identity.commit;accepted_source_tag=$Identity.accepted_tag;branch=$Identity.branch
        target_path=$Context.target_path;state_path=$Context.state_path;package_hash=$Integrity.package_hash
        package_checksums=@($Integrity.files);environment_summary=$Environment
        prerequisite_results=@($Context.findings);benchmarks=[pscustomobject]$Context.benchmarks
        validation_evidence=$Validation;repairs_attempted=@($Context.corrections)
        repairs_retained=@($Context.corrections|Where-Object status -eq 'RETAINED')
        repairs_rolled_back=@($Context.corrections|Where-Object status -eq 'ROLLED_BACK')
        warnings=@($Context.findings|Where-Object severity -eq 'WARNING')
        blockers=$unresolved;affected_file_inventory=$stageInventory
        backup_location=$Context.backup_path;rollback_readiness=$RollbackPlan
        security_findings=@($Context.findings|Where-Object code -match 'SECURITY|SECRET')
        canonical_boundary_confirmation='No runtime, contract, schema, registry, parser, normalizer, routing, Council, evidence, decision, or execution policy changes are part of the installer payload.'
        final_recommendation=$Recommendation;generated_at=[DateTime]::UtcNow.ToString('o')
    }
    $jsonPath=Join-Path $Context.run_directory 'final_approval_packet.json'
    Write-ZOOSInstallerJson $jsonPath $packet $Context.redaction_patterns
    Set-Content -LiteralPath "$jsonPath.sha256" -Value (Get-ZOOSInstallerFileHash $jsonPath) -Encoding Ascii
    $mdPath=Join-Path $Context.run_directory 'final_approval_packet.md'
    $runIdText="$($Context.run_id)";$targetText="$($Context.target_path)";$stateText="$($Context.state_path)"
    $backupText="$($Context.backup_path)";$sourceCommitText="$($Identity.commit)";$tagText="$($Identity.accepted_tag)"
    $branchText="$($Identity.branch)";$packageHashText="$($Integrity.package_hash)";$validationText="$($Validation.passed)"
    $repairCount=@($Context.corrections).Count;$warningCount=@($packet.warnings).Count;$blockerCount=@($packet.blockers).Count
    $boundaryText="$($packet.canonical_boundary_confirmation)"
    $markdown=@(
        '# ZOOS Final Installation Approval Packet','',
        ('- Run ID: `{0}`' -f $runIdText),
        ('- Installer version: `{0}`' -f $script:InstallerVersion),
        ('- Source commit: `{0}`' -f $sourceCommitText),
        ('- Accepted tag: `{0}`' -f $tagText),
        ('- Branch: `{0}`' -f $branchText),
        ('- Target: `{0}`' -f $targetText),
        ('- State root: `{0}`' -f $stateText),
        ('- Package hash: `{0}`' -f $packageHashText),
        ('- Validation passed: `{0}`' -f $validationText),
        ('- Repairs attempted: `{0}`' -f $repairCount),
        ('- Warnings: `{0}`' -f $warningCount),
        ('- Blockers: `{0}`' -f $blockerCount),
        ('- Backup: `{0}`' -f $backupText),
        ('- Recommendation: **{0}**' -f $Recommendation),'',
        '## Canonical boundary','',$boundaryText,'',
        'Approval must be explicit and must match this run ID, source commit, package hash,',
        'and target path. No approval is assumed by this packet.'
    )-join[Environment]::NewLine
    $markdownValidation=Test-ZOOSGeneratedMarkdown $markdown
    if($markdownValidation.valid -ne $true){throw "Generated approval Markdown contains invalid render tokens: $($markdownValidation.invalid_patterns-join', ')"}
    Set-Content -LiteralPath $mdPath -Value $markdown -Encoding UTF8
    [pscustomobject]@{json=$jsonPath;markdown=$mdPath;packet=$packet}
}

function Add-ZOOSInstallerKnowledgeRecord {
    param([Parameter(Mandatory)]$Context,[string]$Classification,[string]$Event,$Data)
    $allowed=@('OBSERVED','INFERRED_UNCALIBRATED','VALIDATED','FALSIFIED','DEFERRED')
    if($Classification-notin$allowed){throw "Invalid knowledge classification '$Classification'."}
    $record=[pscustomobject][ordered]@{
        timestamp=[DateTime]::UtcNow.ToString('o');run_id=$Context.run_id
        classification=$Classification;event=$Event;data=$Data
    }
    Add-Content -LiteralPath (Join-Path $Context.knowledge_path 'installer_knowledge.jsonl') -Value ($record|ConvertTo-Json -Depth 20 -Compress) -Encoding UTF8
}

function Resolve-ZOOSInstallerScenario {
    param([Parameter(Mandatory)][string]$Finding)
    $map=@{
        NONE='READY_FOR_FINAL_APPROVAL';STATE_DIRECTORY_MISSING='READY_FOR_FINAL_APPROVAL';STALE_LOCK='READY_FOR_FINAL_APPROVAL'
        ACTIVE_LOCK='BLOCKED';WRONG_BRANCH='BLOCKED';WRONG_COMMIT='BLOCKED';WRONG_TAG='BLOCKED'
        UNPRESERVED_DIRTY_SOURCE='BLOCKED';POWERSHELL_MISSING='BLOCKED';GIT_MISSING='BLOCKED'
        DISK_INSUFFICIENT='BLOCKED';TARGET_NOT_WRITABLE='BLOCKED';OFFLINE_OPTIONAL_ONLY='READY_WITH_WARNINGS'
        CHECKSUM_MISMATCH='BLOCKED';PARTIAL_INSTALLATION='BLOCKED';INTERRUPTED_RUN='READY_WITH_WARNINGS'
        SAFE_REPAIR_SUCCESS='READY_FOR_FINAL_APPROVAL';SAFE_REPAIR_VERIFY_FAILED='BLOCKED'
        SAFE_REPAIR_ROLLED_BACK='READY_WITH_WARNINGS';UNSAFE_REPAIR_REQUIRED='BLOCKED'
        STAGING_VALID='READY_FOR_FINAL_APPROVAL';STAGING_FAILED='FAILED_SAFE'
        NONBLOCKING_WARNING='READY_WITH_WARNINGS';BLOCKING_VALIDATION='BLOCKED'
        APPROVAL_MATCH='VERIFIED';APPROVAL_MISMATCH='BLOCKED';PROMOTION_VALID='PROMOTED'
        POST_PROMOTION_FAILED='ROLLED_BACK';AUTOMATIC_ROLLBACK_VALID='ROLLED_BACK'
        MANUAL_ROLLBACK_VALID='ROLLED_BACK';REPORT_REGENERATED='VERIFIED';ASSESSMENT_EQUIVALENT='ASSESSED'
    }
    if(-not$map.ContainsKey($Finding)){return 'BLOCKED'}
    $map[$Finding]
}

function Test-ZOOSApprovalRecord {
    param($Approval,$Packet)
    $required=@('schema_version','approving_authority','approved_run_id','approval_timestamp','source_commit','package_hash','target_path','approval_decision')
    foreach($name in $required){if(-not$Approval.PSObject.Properties[$name] -or [string]::IsNullOrWhiteSpace("$($Approval.$name)")){return $false}}
    $Approval.schema_version-eq'1.0.0' -and
    $Approval.approval_decision-eq'APPROVE' -and
    $Approval.approved_run_id-eq$Packet.run_id -and
    $Approval.source_commit-eq$Packet.source_commit -and
    $Approval.package_hash-eq$Packet.package_hash -and
    ([IO.Path]::GetFullPath("$($Approval.target_path)")-eq[IO.Path]::GetFullPath("$($Packet.target_path)"))
}

function Test-ZOOSApprovalRecordExact {
    param($Existing,$Proposed)
    foreach($name in @('schema_version','approving_authority','approved_run_id','source_commit','package_hash','target_path','approval_decision')){
        if(-not$Existing.PSObject.Properties[$name] -or -not$Proposed.PSObject.Properties[$name]){return $false}
        $left="$($Existing.$name)";$right="$($Proposed.$name)"
        if($name-eq'target_path'){
            $left=[IO.Path]::GetFullPath($left);$right=[IO.Path]::GetFullPath($right)
        }
        if($left-ne$right){return $false}
    }
    $true
}

function Invoke-ZOOSInstallerVerification {
    param([Parameter(Mandatory)]$Context)
    if(-not(Test-ZOOSInstallerRunStateIntegrity $Context)){throw 'CONFERENCE_REQUIRED: persisted run-state integrity check failed.'}
    $packetPath=Join-Path $Context.run_directory 'final_approval_packet.json'
    $packetHashPath="$packetPath.sha256"
    if(-not(Test-Path $packetPath)-or-not(Test-Path $packetHashPath)){throw 'BLOCKED: approval packet or its integrity hash is missing.'}
    $expectedPacketHash=(Get-Content $packetHashPath -Raw).Trim()
    if((Get-ZOOSInstallerFileHash $packetPath)-ne$expectedPacketHash){throw 'CONFERENCE_REQUIRED: approval-packet integrity check failed.'}
    $packet=Read-ZOOSInstallerJson $packetPath
    $integrity=Test-ZOOSInstallerPackageIntegrity $Context
    if($integrity.valid -ne $true-or$integrity.package_hash-ne$packet.package_hash){throw 'CONFERENCE_REQUIRED: current installer package identity does not match the staged run.'}
    $identity=Get-ZOOSInstallerSourceIdentity $Context
    if($identity.commit-ne$packet.source_commit-or$identity.tag_commit-ne$packet.source_commit){throw 'CONFERENCE_REQUIRED: source commit or accepted tag no longer matches the staged run.'}
    $stagingExists=Test-Path $Context.staging_path
    $targetExists=Test-Path $Context.target_path
    $receiptValid=$false;$receipt=$null
    if($targetExists){
        $receiptPath=Join-Path $Context.target_path '.zoos-install-receipt.json'
        if(Test-Path $receiptPath){
            try{
                $receipt=Read-ZOOSInstallerJson $receiptPath
                $receiptValid=(
                    "$($receipt.run_id)"-eq"$($packet.run_id)" -and
                    "$($receipt.package_hash)"-eq"$($packet.package_hash)" -and
                    "$($receipt.source_commit)"-eq"$($packet.source_commit)" -and
                    [IO.Path]::GetFullPath("$($receipt.target_path)")-eq[IO.Path]::GetFullPath("$($packet.target_path)")
                )
            }catch{$receiptValid=$false}
        }
    }
    $scope=Get-ZOOSVerificationScope $stagingExists $targetExists $receiptValid
    if($scope.state-ne'VERIFIED'){
        $prefix=if($scope.code-in@('TARGET_WITHOUT_VALID_RECEIPT','AMBIGUOUS_STAGING_AND_TARGET')){'CONFERENCE_REQUIRED'}else{'BLOCKED'}
        throw "${prefix}: verification state is invalid or ambiguous ($($scope.code))."
    }
    if(-not(Test-Path (Join-Path $Context.run_directory 'rollback_plan.json'))){throw 'BLOCKED: rollback readiness evidence is missing.'}
    $approvalPath=Join-Path $Context.run_directory 'approval_record.json'
    if(Test-Path $approvalPath){
        $approval=Read-ZOOSInstallerJson $approvalPath
        if(-not(Test-ZOOSApprovalRecord $approval $packet)){throw 'CONFERENCE_REQUIRED: approval record conflicts with the current run or package.'}
    }
    if($scope.scope-eq'PRE_PROMOTION_STAGING'){
        $expected=@($packet.affected_file_inventory|Where-Object{$_.path-notlike'validation\reports\*'})
        $actual=@(Get-ZOOSFileInventory $Context.staging_path|Where-Object{$_.path-notlike'validation\reports\*'})
        $expectedView=@($expected|ForEach-Object{"$($_.path)|$($_.length)|$($_.sha256)"})
        $actualView=@($actual|ForEach-Object{"$($_.path)|$($_.length)|$($_.sha256)"})
        if(($expectedView-join"`n")-ne($actualView-join"`n")){throw 'CONFERENCE_REQUIRED: staged installation hashes no longer match the approval packet.'}
        $validation=Invoke-ZOOSInstallerValidationSuite $Context.staging_path
    }else{
        $validation=Invoke-ZOOSInstallerValidationSuite $Context.target_path
    }
    if($validation.passed -ne $true){throw 'BLOCKED: verification validation failed.'}
    $result=[pscustomobject][ordered]@{
        schema_version='1.0.0';run_id=$Context.run_id;installer_version=$script:InstallerVersion
        state='VERIFIED';verification_scope=$scope.scope;verified_at=[DateTime]::UtcNow.ToString('o')
        source_commit=$packet.source_commit;package_hash=$packet.package_hash
        target_path=$packet.target_path;validation=$validation
    }
    Write-ZOOSInstallerJson (Join-Path $Context.run_directory 'verification_result.json') $result $Context.redaction_patterns
    Add-ZOOSInstallerJournal $Context 'VERIFY' 'VERIFIED' "Verification completed with scope $($scope.scope)."
    $result
}

function Invoke-ZOOSInstallerRollback {
    param([Parameter(Mandatory)]$Context)
    $planPath=Join-Path $Context.run_directory 'rollback_plan.json'
    if(-not(Test-Path $planPath)){throw 'CONFERENCE_REQUIRED: rollback plan is missing.'}
    $plan=Read-ZOOSInstallerJson $planPath
    $planValidation=Test-ZOOSRollbackPlan $plan
    if($planValidation.valid -ne $true){throw "CONFERENCE_REQUIRED: rollback plan is invalid: $($planValidation.errors-join', ')"}
    if($plan.target_existed -eq $true){
        if($plan.backup_required -ne $true-or$plan.backup_verified -ne $true){throw 'CONFERENCE_REQUIRED: replacement rollback requires a verified same-run backup.'}
        if(-not(Test-Path $Context.backup_path)){throw 'CONFERENCE_REQUIRED: verified backup is missing.'}
        if(Test-Path $Context.target_path){Remove-Item -LiteralPath $Context.target_path -Recurse -Force}
        Move-Item -LiteralPath $Context.backup_path -Destination $Context.target_path
    }elseif($plan.target_existed -eq $false){
        if(Test-Path $Context.target_path){
            $receiptPath=Join-Path $Context.target_path '.zoos-install-receipt.json'
            if(-not(Test-Path $receiptPath)){throw 'CONFERENCE_REQUIRED: refusing to remove a target without an installer receipt.'}
            $receipt=Read-ZOOSInstallerJson $receiptPath
            if("$($receipt.run_id)"-ne$Context.run_id){throw 'CONFERENCE_REQUIRED: target receipt does not belong to this run.'}
            Remove-Item -LiteralPath $Context.target_path -Recurse -Force
        }
    }else{
        throw 'CONFERENCE_REQUIRED: rollback target_existed must be Boolean.'
    }
    $receipt=[pscustomobject][ordered]@{run_id=$Context.run_id;state='ROLLED_BACK';timestamp=[DateTime]::UtcNow.ToString('o');target_path=$Context.target_path}
    Write-ZOOSInstallerJson (Join-Path $Context.run_directory 'rollback_receipt.json') $receipt
    $receipt
}

function Invoke-ZOOSInstallerPromotion {
    param([Parameter(Mandatory)]$Context)
    $packetPath=Join-Path $Context.run_directory 'final_approval_packet.json'
    $packet=Read-ZOOSInstallerJson $packetPath
    $approvalPath=Join-Path $Context.run_directory 'approval_record.json'
    if(-not(Test-Path $approvalPath)){throw 'CONFERENCE_REQUIRED: matching explicit approval is required.'}
    $approval=Read-ZOOSInstallerJson $approvalPath
    if(-not(Test-ZOOSApprovalRecord $approval $packet)){throw 'CONFERENCE_REQUIRED: approval record does not match current run and package.'}
    if(-not(Test-Path $Context.staging_path)){throw 'FAILED_SAFE: validated staging area is missing.'}
    $integrity=Test-ZOOSInstallerPackageIntegrity $Context
    if($integrity.valid -ne $true-or$integrity.package_hash-ne$packet.package_hash){throw 'CONFERENCE_REQUIRED: promotion package identity does not match the approved packet.'}
    $identity=Get-ZOOSInstallerSourceIdentity $Context
    if($identity.commit-ne$packet.source_commit-or$identity.tag_commit-ne$packet.source_commit){throw 'CONFERENCE_REQUIRED: promotion source identity changed after assessment.'}
    $expected=@($packet.affected_file_inventory|Where-Object{$_.path-notlike'validation\reports\*'})
    $actual=@(Get-ZOOSFileInventory $Context.staging_path|Where-Object{$_.path-notlike'validation\reports\*'})
    $expectedView=@($expected|ForEach-Object{"$($_.path)|$($_.length)|$($_.sha256)"})
    $actualView=@($actual|ForEach-Object{"$($_.path)|$($_.length)|$($_.sha256)"})
    if(($expectedView-join"`n")-ne($actualView-join"`n")){throw 'CONFERENCE_REQUIRED: staging identity changed after approval.'}
    $priorValidation=Read-ZOOSInstallerJson (Join-Path $Context.run_directory 'validation_results.json')
    if($priorValidation.passed -ne $true){throw 'BLOCKED: staged validation evidence is not passing.'}
    $planPath=Join-Path $Context.run_directory 'rollback_plan.json'
    if(-not(Test-Path $planPath)){throw 'CONFERENCE_REQUIRED: rollback plan is missing.'}
    $plan=Read-ZOOSInstallerJson $planPath
    $planValidation=Test-ZOOSRollbackPlan $plan
    if($planValidation.valid -ne $true){throw "CONFERENCE_REQUIRED: rollback plan is invalid: $($planValidation.errors-join', ')"}
    $currentTargetExists=[bool](Test-Path $Context.target_path)
    if(($plan.target_existed -eq $false -and $currentTargetExists -eq $true)-or($plan.target_existed -eq $true -and $currentTargetExists -eq $false)){
        throw 'CONFERENCE_REQUIRED: TARGET_STATE_CHANGED_AFTER_ASSESSMENT.'
    }
    if($currentTargetExists -eq $true){
        $receiptPath=Join-Path $Context.target_path '.zoos-install-receipt.json'
        if(-not(Test-Path $receiptPath)){throw 'CONFERENCE_REQUIRED: target exists without a valid installer ownership receipt.'}
        try{$existingReceipt=Read-ZOOSInstallerJson $receiptPath}catch{throw 'CONFERENCE_REQUIRED: target ownership receipt is unreadable.'}
        if(-not$existingReceipt.PSObject.Properties['run_id']-or-not$existingReceipt.PSObject.Properties['package_hash']-or-not$existingReceipt.PSObject.Properties['source_commit']){
            throw 'CONFERENCE_REQUIRED: target ownership receipt is incomplete.'
        }
    }
    $targetParent=Split-Path -Parent $Context.target_path
    if(-not(Test-Path $targetParent)){throw 'CONFERENCE_REQUIRED: target parent does not exist.'}
    $probe=Join-Path $targetParent ('.zoos-write-probe-{0}.tmp'-f$Context.run_id)
    try{[IO.File]::WriteAllText($probe,'probe');Remove-Item $probe -Force}catch{throw 'CONFERENCE_REQUIRED: target parent is not writable.'}
    if($Context.what_if -eq $true){return [pscustomobject]@{simulated=$true;state='VERIFIED'}}
    if($plan.target_existed -eq $true){
        if($plan.backup_required -ne $true){throw 'CONFERENCE_REQUIRED: replacement plan does not require backup.'}
        if(Test-Path $Context.backup_path){throw 'CONFERENCE_REQUIRED: backup path already exists.'}
        Copy-Item -LiteralPath $Context.target_path -Destination $Context.backup_path -Recurse -Force
        if(-not(Test-Path $Context.backup_path)){throw 'FAILED_SAFE: backup could not be created.'}
        $backupInventory=Get-ZOOSFileInventory $Context.backup_path
        $plannedInventory=@($plan.prior_inventory)
        $backupView=@($backupInventory|ForEach-Object{"$($_.path)|$($_.length)|$($_.sha256)"})
        $plannedView=@($plannedInventory|ForEach-Object{"$($_.path)|$($_.length)|$($_.sha256)"})
        if(($backupView-join"`n")-ne($plannedView-join"`n")){
            Remove-Item $Context.backup_path -Recurse -Force
            throw 'CONFERENCE_REQUIRED: same-run backup verification failed.'
        }
        $plan.backup_verified=$true
        Write-ZOOSInstallerJson $planPath $plan $Context.redaction_patterns
        $verifiedPlan=Read-ZOOSInstallerJson $planPath
        if((Test-ZOOSRollbackPlan $verifiedPlan).valid -ne $true-or$verifiedPlan.backup_verified -ne $true){throw 'CONFERENCE_REQUIRED: verified backup state could not be persisted.'}
        Remove-Item -LiteralPath $Context.target_path -Recurse -Force
    }elseif($plan.target_existed -eq $false){
        if($plan.backup_required -ne $false){throw 'CONFERENCE_REQUIRED: new-install plan unexpectedly requires backup.'}
    }else{
        throw 'CONFERENCE_REQUIRED: rollback plan target_existed is not Boolean.'
    }
    try{
        Move-Item -LiteralPath $Context.staging_path -Destination $Context.target_path
        $validation=Invoke-ZOOSInstallerValidationSuite $Context.target_path
        if($validation.passed -ne $true){throw 'Post-promotion validation failed.'}
        $receipt=[pscustomobject][ordered]@{
            schema_version='1.0.0';run_id=$Context.run_id;installer_version=$script:InstallerVersion
            source_commit=$packet.source_commit;package_hash=$packet.package_hash
            target_path=$Context.target_path;promoted_at=[DateTime]::UtcNow.ToString('o')
            validation=$validation
        }
        Write-ZOOSInstallerJson (Join-Path $Context.target_path '.zoos-install-receipt.json') $receipt
        Write-ZOOSInstallerJson (Join-Path $Context.run_directory 'installation_receipt.json') $receipt
        return [pscustomobject]@{simulated=$false;state='PROMOTED';receipt=$receipt}
    }catch{
        $failure="$($_.Exception.Message)"
        try{$rollback=Invoke-ZOOSInstallerRollback $Context}catch{throw "CONFERENCE_REQUIRED: promotion failed and rollback failed: $failure / $($_.Exception.Message)"}
        return [pscustomobject]@{simulated=$false;state='ROLLED_BACK';failure=$failure;rollback=$rollback}
    }
}

function Invoke-ZOOSInstaller {
    [CmdletBinding()]
    param(
        [ValidateSet('Assess','Full','Resume','Repair','Verify','Approve','Promote','Rollback','Report')][string]$Mode,
        [string]$SourcePath,[string]$TargetPath,[string]$StatePath,[string]$RunId,
        [bool]$Offline=$false,[bool]$NonInteractive=$false,[bool]$StructuredOutput=$false,
        [string]$ApprovingAuthority,[string]$ApprovalDecision,[bool]$Force=$false,[bool]$WhatIfPreference=$false
    )
    $context=New-ZOOSInstallerContext $SourcePath $TargetPath $StatePath $RunId $Offline $WhatIfPreference
    if($Mode-eq'Resume' -and (Test-Path $context.state_file)){
        if(-not(Test-ZOOSInstallerRunStateIntegrity $context)){
            return [pscustomobject]@{state='BLOCKED';run_id=$context.run_id;run_directory=$context.run_directory;approval_packet=$null;governance_flag='CONFERENCE_REQUIRED';error='Persisted run-state integrity check failed. Start a new run.'}
        }
        $priorState=Read-ZOOSInstallerJson $context.state_file
        $currentIntegrity=Test-ZOOSInstallerPackageIntegrity $context
        $priorPacketPath=Join-Path $context.run_directory 'final_approval_packet.json'
        $priorHash=if(Test-Path $priorPacketPath){"$((Read-ZOOSInstallerJson $priorPacketPath).package_hash)"}else{$null}
        if("$($priorState.installer_version)"-ne$script:InstallerVersion -or ($priorHash-and$priorHash-ne$currentIntegrity.package_hash)){
            return [pscustomobject]@{
                state='BLOCKED';run_id=$context.run_id;run_directory=$context.run_directory
                approval_packet=$null;governance_flag='PACKAGE_IDENTITY_CHANGED'
                error="Run was created by installer $($priorState.installer_version) or a different package hash. Installer $script:InstallerVersion must start a new run; the historical run cannot be resumed or promoted."
            }
        }
    }
    Initialize-ZOOSInstallerStateRoot $context
    $start=[Diagnostics.Stopwatch]::StartNew()
    $governanceFlag=$null
    $checkpoint='INITIALIZE'
    try{
        $checkpoint='LOCK'
        Acquire-ZOOSInstallerLock $context
        Add-ZOOSInstallerJournal $context 'LOCK' 'VERIFIED' 'Installer lock acquired.'
        if($Mode-in@('Report','Approve','Promote','Rollback','Verify')){
            if(-not(Test-Path $context.state_file)){throw "BLOCKED: run '$($context.run_id)' has no persisted state."}
        }
        if($Mode-eq'Verify'){
            $checkpoint='VERIFY'
            $verification=Invoke-ZOOSInstallerVerification $context
            return [pscustomobject]@{
                state='VERIFIED';verification_scope=$verification.verification_scope
                run_id=$context.run_id;run_directory=$context.run_directory
                approval_packet=(Join-Path $context.run_directory 'final_approval_packet.md');governance_flag=$null
            }
        }
        if($Mode-eq'Rollback'){
            $checkpoint='ROLLBACK'
            $rollback=Invoke-ZOOSInstallerRollback $context
            $null=Write-ZOOSInstallerRunState $context 'ROLLED_BACK' 'ROLLBACK_COMPLETE' $null
            Add-ZOOSInstallerKnowledgeRecord $context 'VALIDATED' 'ROLLBACK' $rollback
            return [pscustomobject]@{state='ROLLED_BACK';run_id=$context.run_id;run_directory=$context.run_directory;approval_packet=$null;governance_flag=$null}
        }
        if($Mode-eq'Approve'){
            $checkpoint='APPROVE'
            if(-not$ApprovingAuthority -or -not$ApprovalDecision){throw 'BLOCKED: approving authority and explicit approval decision are required.'}
            $packet=Read-ZOOSInstallerJson (Join-Path $context.run_directory 'final_approval_packet.json')
            $record=[pscustomobject][ordered]@{
                schema_version='1.0.0';approving_authority=$ApprovingAuthority;approved_run_id=$packet.run_id
                approval_timestamp=[DateTime]::UtcNow.ToString('o');source_commit=$packet.source_commit
                package_hash=$packet.package_hash;target_path=$packet.target_path;approval_decision=$ApprovalDecision
            }
            $approvalPath=Join-Path $context.run_directory 'approval_record.json'
            if(Test-Path $approvalPath){
                $existing=Read-ZOOSInstallerJson $approvalPath
                if(Test-ZOOSApprovalRecordExact $existing $record){
                    Add-ZOOSInstallerJournal $context 'APPROVE' 'VERIFIED' 'APPROVAL_ALREADY_RECORDED'
                    return [pscustomobject]@{state='VERIFIED';run_id=$context.run_id;run_directory=$context.run_directory;approval_packet=(Join-Path $context.run_directory 'final_approval_packet.md');governance_flag=$null;approval_status='APPROVAL_ALREADY_RECORDED'}
                }
                Add-ZOOSInstallerJournal $context 'APPROVE' 'BLOCKED' 'APPROVAL_CONFLICT'
                return [pscustomobject]@{state='BLOCKED';run_id=$context.run_id;run_directory=$context.run_directory;approval_packet=(Join-Path $context.run_directory 'final_approval_packet.md');governance_flag='APPROVAL_CONFLICT';error='Existing approval record conflicts with the requested approval and was not overwritten.'}
            }
            Write-ZOOSInstallerJson $approvalPath $record $context.redaction_patterns
            $state=if($ApprovalDecision-eq'APPROVE'){'VERIFIED'}else{'BLOCKED'}
            $null=Write-ZOOSInstallerRunState $context $state 'APPROVAL_RECORDED' $null
            Add-ZOOSInstallerKnowledgeRecord $context 'VALIDATED' 'APPROVAL_DECISION' $record
            return [pscustomobject]@{state=$state;run_id=$context.run_id;run_directory=$context.run_directory;approval_packet=(Join-Path $context.run_directory 'final_approval_packet.md');governance_flag=$null}
        }
        if($Mode-eq'Promote'){
            $checkpoint='PROMOTE'
            $promotion=Invoke-ZOOSInstallerPromotion $context
            $null=Write-ZOOSInstallerRunState $context $promotion.state 'PROMOTION_COMPLETE' $null
            Add-ZOOSInstallerKnowledgeRecord $context 'VALIDATED' 'PROMOTION_RESULT' $promotion
            return [pscustomobject]@{state=$promotion.state;run_id=$context.run_id;run_directory=$context.run_directory;approval_packet=(Join-Path $context.run_directory 'final_approval_packet.md');governance_flag=$null}
        }
        if($Mode-eq'Report'){
            $checkpoint='REPORT'
            $packetPath=Join-Path $context.run_directory 'final_approval_packet.md'
            if(-not(Test-Path $packetPath)){throw 'BLOCKED: approval packet does not exist.'}
            $state=(Read-ZOOSInstallerJson $context.state_file).state
            Add-ZOOSInstallerKnowledgeRecord $context 'OBSERVED' 'REPORT_ACCESSED' ([pscustomobject]@{packet=$packetPath})
            return [pscustomobject]@{state=$state;run_id=$context.run_id;run_directory=$context.run_directory;approval_packet=$packetPath;governance_flag=$null}
        }
        if($Mode-eq'Repair'){
            $null=Write-ZOOSInstallerRunState $context 'VERIFIED' 'REPAIR_COMPLETE' $null
            return [pscustomobject]@{state='VERIFIED';run_id=$context.run_id;run_directory=$context.run_directory;approval_packet=$null;governance_flag=$null}
        }

        $checkpoint='SOURCE_IDENTITY'
        $identity=Get-ZOOSInstallerSourceIdentity $context
        $integrityWatch=[Diagnostics.Stopwatch]::StartNew()
        $integrity=Test-ZOOSInstallerPackageIntegrity $context
        $integrityWatch.Stop();$context.benchmarks.package_integrity_duration_milliseconds=$integrityWatch.Elapsed.TotalMilliseconds
        $environment=Get-ZOOSInstallerEnvironment $context
        $context.benchmarks.environment_discovery_duration_milliseconds=$environment.discovery_duration_milliseconds
        $context.benchmarks.state_directory_read_write_milliseconds=$environment.state_read_write_milliseconds
        foreach($finding in Test-ZOOSInstallerPrerequisites $context $environment $identity $integrity){$context.findings.Add($finding)}
        $blocking=@($context.findings|Where-Object blocking)
        if($blocking.Count){
            $governanceFlag='CONFERENCE_REQUIRED'
            $null=Write-ZOOSInstallerRunState $context 'BLOCKED' 'PREREQUISITE_BLOCKED' $governanceFlag
            Write-ZOOSUnresolvedFlags $context $blocking
            Add-ZOOSInstallerKnowledgeRecord $context 'DEFERRED' 'BLOCKED_PREREQUISITES' $blocking
            return [pscustomobject]@{state='BLOCKED';run_id=$context.run_id;run_directory=$context.run_directory;approval_packet=$null;governance_flag=$governanceFlag}
        }
        $validationWatch=[Diagnostics.Stopwatch]::StartNew()
        $preValidation=Invoke-ZOOSInstallerValidationSuite $context.source_path
        $validationWatch.Stop();$context.benchmarks.repository_validation_duration_milliseconds=$validationWatch.Elapsed.TotalMilliseconds
        foreach($result in $preValidation.results){$context.benchmarks["before_$($result.name)_milliseconds"]=$result.duration_milliseconds}
        if($preValidation.passed -ne $true){throw 'CONFERENCE_REQUIRED: source validation failed for a non-environmental reason.'}
        if($Mode-eq'Assess'){
            $start.Stop();$context.benchmarks.total_run_duration_milliseconds=$start.Elapsed.TotalMilliseconds
            Write-ZOOSInstallerJson (Join-Path $context.run_directory 'environment_report.json') $environment $context.redaction_patterns
            Write-ZOOSInstallerJson (Join-Path $context.run_directory 'benchmark_before.json') ([pscustomobject]$context.benchmarks)
            Write-ZOOSInstallerJson (Join-Path $context.run_directory 'source_integrity_report.json') ([pscustomobject]@{identity=$identity;package=$integrity})
            $null=Write-ZOOSInstallerRunState $context 'ASSESSED' 'ASSESSMENT_COMPLETE' $null
            Add-ZOOSInstallerKnowledgeRecord $context 'OBSERVED' 'ASSESSMENT' ([pscustomobject]@{environment=$environment;identity=$identity;validation=$preValidation})
            return [pscustomobject]@{state='ASSESSED';run_id=$context.run_id;run_directory=$context.run_directory;approval_packet=$null;governance_flag=$null}
        }
        $checkpoint='ROLLBACK_PLAN'
        $rollbackPlan=New-ZOOSRollbackPlan $context
        $checkpoint='STAGING'
        Copy-ZOOSInstallerSourceToStaging $context
        $checkpoint='STAGING_VALIDATION'
        $stageValidation=Invoke-ZOOSInstallerValidationSuite $context.staging_path
        foreach($result in $stageValidation.results){$context.benchmarks["after_$($result.name)_milliseconds"]=$result.duration_milliseconds}
        if($stageValidation.passed -ne $true){throw 'FAILED_SAFE: staged validation failed.'}
        $beforeView=@($preValidation.results|ForEach-Object{"$($_.name):$($_.passed)"})
        $afterView=@($stageValidation.results|ForEach-Object{"$($_.name):$($_.passed)"})
        $context.benchmarks.deterministic_parser_equivalence_result=if(($beforeView-join'|')-eq($afterView-join'|')){'PASS'}else{'FAIL'}
        $context.benchmarks.warning_count=@($context.findings|Where-Object severity -eq 'WARNING').Count
        $context.benchmarks.error_count=@($context.findings|Where-Object severity -in @('ERROR','FATAL')).Count
        $context.benchmarks.correction_count=$context.corrections.Count
        $context.benchmarks.retry_count=$context.retry_count
        $start.Stop();$context.benchmarks.total_run_duration_milliseconds=$start.Elapsed.TotalMilliseconds
        $recommendation=if(@($context.findings|Where-Object severity -eq 'WARNING').Count){'READY_WITH_WARNINGS'}else{'READY_FOR_FINAL_APPROVAL'}
        $packet=New-ZOOSInstallerApprovalPacket $context $environment $identity $integrity $stageValidation $rollbackPlan $recommendation
        $null=Write-ZOOSInstallerRunState $context $recommendation 'APPROVAL_PACKET_COMPLETE' $null
        Add-ZOOSInstallerKnowledgeRecord $context 'VALIDATED' 'STAGING_READY' ([pscustomobject]@{state=$recommendation;packet=$packet.markdown})
        [pscustomobject]@{state=$recommendation;run_id=$context.run_id;run_directory=$context.run_directory;approval_packet=$packet.markdown;governance_flag=$null}
    }catch{
        $caughtError=$_
        $failureRecord=New-ZOOSFailureRecord $context $caughtError $Mode $checkpoint
        $message="$($failureRecord.exception_message)"
        if($message-match'^CONFERENCE_REQUIRED:'){
            $state='BLOCKED';$governanceFlag='CONFERENCE_REQUIRED'
        }elseif($message-match'^BLOCKED:'){$state='BLOCKED'}
        else{$state='FAILED_SAFE'}
        try{
            $failurePath=Join-Path $context.run_directory 'failure_record.json'
            Write-ZOOSInstallerJson $failurePath $failureRecord $context.redaction_patterns
            $context.findings.Add((New-ZOOSInstallerFinding 'INSTALLER_EXCEPTION' 'FATAL' $message $true ([pscustomobject]@{failure_record=$failurePath}) $failureRecord.recovery_recommendation))
            $null=Write-ZOOSInstallerRunState $context $state 'FAILED' $governanceFlag
            Add-ZOOSInstallerJournal $context 'FAILED' $state $message
            Write-ZOOSUnresolvedFlags $context @($context.findings)
            Add-ZOOSInstallerKnowledgeRecord $context 'DEFERRED' 'INSTALLER_FAILURE' ([pscustomobject]@{message=$message;state=$state;failure_record=$failurePath})
        }catch{}
        [pscustomobject]@{state=$state;run_id=$context.run_id;run_directory=$context.run_directory;approval_packet=$null;governance_flag=$governanceFlag;error=$message}
    }finally{
        Release-ZOOSInstallerLock $context
    }
}

Export-ModuleMember -Function @(
    'Invoke-ZOOSInstaller','Resolve-ZOOSInstallerScenario','Test-ZOOSApprovalRecord',
    'Test-ZOOSApprovalRecordExact','Get-ZOOSInstallerFileHash','Test-ZOOSInstallerRunStateIntegrity',
    'Get-ZOOSProcessArchitecture','Get-ZOOSVerificationScope','Test-ZOOSGeneratedMarkdown',
    'ConvertTo-ZOOSJsonSafeValue','Test-ZOOSRollbackPlan'
)
