$root=Split-Path (Split-Path $PSScriptRoot)
$files=@('README.md','input.yaml','invocation.yaml','manifest.yaml','evidence.yaml','decision.yaml','output.md','validation.md','lessons.md')
foreach($case in @('_template','GinzaAIpro','Chisimbiso_Core','SIMYLE','Generic')){foreach($f in $files){if(-not(Test-Path "$root\09_Reference_Implementations\$case\$f")){throw "$case missing $f"}}}
$rootReadme=Get-Content "$root\09_Reference_Implementations\README.md"-Raw
if($rootReadme-notmatch'non-canonical'-or$rootReadme-notmatch'never be mixed'){throw 'Reference boundary missing'}
'Five complete non-canonical reference sets present'
