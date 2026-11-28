# find-stale-flags.ps1
# Read-only: finds ACTIVE flags with no overrides (fully on or fully off for everyone).
# Archived flags are skipped. Saves candidates to stale-candidates.json. Deletes nothing.

$ErrorActionPreference = "Stop"

# 1. Active flags (not archived) from the feature list
$activeNames = @(flagsmith feature list | ForEach-Object {
    if ($_ -match '^(\S+)\s+\d+\s+') { $matches[1] }
})

# 2. Every flag's live state as JSON
$raw = (flagsmith flag list --json) -join "`n"
$flags = ConvertFrom-Json -InputObject $raw
if ($flags -isnot [array]) { $flags = @($flags) }

# 3. Keep active flags with no overrides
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

# 4. Summary
Write-Host ""
Write-Host "Flags found:        $($flags.Count)"
Write-Host "Archived (skipped): $($skipped.Count)"
Write-Host "Removal candidates: $($candidates.Count)"
Write-Host ""

if ($candidates.Count -gt 0) {
    $candidates | Format-Table -AutoSize
}

# 5. Save candidates for the approval step
if ($candidates.Count -gt 0) {
    ConvertTo-Json -InputObject @($candidates) | Set-Content -Path "stale-candidates.json" -Encoding UTF8
} else {
    "[]" | Set-Content -Path "stale-candidates.json" -Encoding UTF8
}
Write-Host "Saved to stale-candidates.json"