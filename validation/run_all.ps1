$ErrorActionPreference='Continue'
$root=Split-Path $PSScriptRoot
$reportDir=Join-Path $PSScriptRoot 'reports'
New-Item -ItemType Directory -Path $reportDir -Force|Out-Null
$stamp=Get-Date -Format 'yyyyMMdd-HHmmss'
$report=Join-Path $reportDir "validation-$stamp.txt"
$categories=@('terminology','metadata','links','invocation','ontology','engines','decisions','evidence','outputs','governance','reference_implementations','calibration','phases','runtime','adapters')
$failures=0
"ZOOS validation $stamp"|Set-Content $report
foreach($category in $categories){
    $script=Get-ChildItem (Join-Path $PSScriptRoot $category) -Filter 'Test-*.ps1'|Select-Object -First 1
    if(-not$script){"WARN [$category] no script";"WARN [$category] no script"|Add-Content $report;continue}
    try{
        $result=& $script.FullName 2>&1
        "PASS [$category] $($result -join ' ')"|Tee-Object -FilePath $report -Append
    }catch{
        $failures++
        "FAIL [$category] $($_.Exception.Message)"|Tee-Object -FilePath $report -Append
    }
}
if($failures){"FAIL: $failures blocking validation failure(s)"|Tee-Object -FilePath $report -Append;exit 1}
"PASS: all blocking checks"|Tee-Object -FilePath $report -Append
