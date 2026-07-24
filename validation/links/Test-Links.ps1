$root=Split-Path (Split-Path $PSScriptRoot)
$broken=@()
Get-ChildItem $root -Recurse -Filter '*.md'|Where-Object{$_.FullName -notlike '*\.git\*' -and $_.FullName -notlike '*\codex_scripts\*'}|ForEach-Object{
 $f=$_;$raw=Get-Content $f.FullName-Raw
 foreach($m in [regex]::Matches($raw,'\[[^\]]+\]\(([^)#]+)(?:#[^)]+)?\)')){
  $t=$m.Groups[1].Value;if($t -notmatch '^[a-z]+://'){
   $r=[IO.Path]::GetFullPath((Join-Path $f.DirectoryName $t));if(-not(Test-Path $r)){$broken+="$($f.FullName) -> $t"}
  }
 }
}
if($broken){throw ($broken -join '; ')}
'Relative Markdown links valid'
