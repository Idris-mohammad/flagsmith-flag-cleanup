

$ErrorActionPreference = "Stop"


$activeNames = @(flagsmith feature list | ForEach-Object {
    if ($_ -match '^(\S+)\s+\d+\s+') { $matches[1] }
})


$raw = (flagsmith flag list --json) -join "`n"
$flags = ConvertFrom-Json -InputObject $raw
if ($flags -isnot [array]) { $flags = @($flags) }


$candidates = @()
$skipped = @()
foreach ($flag in $flags) {
    if ($activeNames -notcontains $flag.feature) {
        $skipped += $flag.feature
        continue
    }
    $hasOverrides = ([int]$flag.segment_overrides -gt 0) -or ([int]$flag.identity_overrides -gt 0)
    if (-not $hasOverrides) {
        $state = if ($flag.enabled) { "fully on" } else { "fully off" }
        $candidates += [PSCustomObject]@{
            feature         = $flag.feature
            state           = $state
            code_references = [int]$flag.code_references
        }
    }
}


Write-Host ""
Write-Host "Flags found:        $($flags.Count)"
Write-Host "Archived (skipped): $($skipped.Count)"
Write-Host "Removal candidates: $($candidates.Count)"
Write-Host ""

if ($candidates.Count -gt 0) {
    $candidates | Format-Table -AutoSize
}


if ($candidates.Count -gt 0) {
    ConvertTo-Json -InputObject @($candidates) | Set-Content -Path "stale-candidates.json" -Encoding UTF8
} else {
    "[]" | Set-Content -Path "stale-candidates.json" -Encoding UTF8
}
Write-Host "Saved to stale-candidates.json"
