# read-config.ps1 — dot-source for Get-FoundryConfig.
function Get-FoundryConfig {
    param([Parameter(Mandatory)][string]$Root)
    $path = Join-Path $Root "foundry.config"
    if (-not (Test-Path $path)) { throw "foundry.config not found at $path" }
    $cfg = @{}
    Get-Content $path | ForEach-Object {
        $line = $_.Trim()
        if (-not $line -or $line.StartsWith("#")) { return }
        $i = $line.IndexOf("=")
        if ($i -lt 1) { return }
        $key = $line.Substring(0, $i).Trim()
        $val = $line.Substring($i + 1).Trim()
        # strip a trailing inline comment ("value  # note" -> "value")
        $h = $val.IndexOf(" #")
        if ($h -ge 0) { $val = $val.Substring(0, $h).Trim() }
        $cfg[$key] = $val
    }
    return $cfg
}
