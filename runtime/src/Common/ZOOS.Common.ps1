Set-StrictMode -Version Latest

function Read-ZOOSDataFile {
    param([Parameter(Mandatory)][string]$Path)
    $raw = Get-Content -LiteralPath $Path -Raw -Encoding utf8
    if ($raw.TrimStart().StartsWith('{') -or $raw.TrimStart().StartsWith('[')) {
        return $raw | ConvertFrom-Json
    }
    $data = [ordered]@{}; $currentList = $null
    foreach ($line in ($raw -split "`r?`n")) {
        if ($line -match '^\s*#' -or [string]::IsNullOrWhiteSpace($line)) { continue }
        if ($line -match '^([A-Za-z_][A-Za-z0-9_]*):\s*(.*)$') {
            $key=$Matches[1]; $value=$Matches[2].Trim()
            if ($value -eq '') { $data[$key]=@(); $currentList=$key }
            elseif ($value -match '^\[(.*)\]$') {
                $data[$key]=@($Matches[1] -split ',' | ForEach-Object {$_.Trim().Trim('"').Trim("'")}); $currentList=$null
            } else { $data[$key]=$value.Trim('"').Trim("'"); $currentList=$null }
        } elseif ($currentList -and $line -match '^\s*-\s*(.+)$') {
            $data[$currentList] += $Matches[1].Trim().Trim('"').Trim("'")
        } else { throw "Unsupported YAML line in ${Path}: $line" }
    }
    [pscustomobject]$data
}

function Get-ZOOSProperty {
    param($Object,[string]$Name,$Default=$null)
    if ($null -ne $Object -and $null -ne $Object.PSObject.Properties[$Name]) { return $Object.$Name }
    $Default
}

function New-ZOOSId {
    param([string]$Prefix)
    "$Prefix-$([guid]::NewGuid().ToString('N').Substring(0,12).ToUpperInvariant())"
}
