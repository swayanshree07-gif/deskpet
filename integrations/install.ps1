# Sets up PiaPia's helpers on Windows: terminal mode in your PowerShell profile, and Claude Code hooks.
#   powershell -ExecutionPolicy Bypass -File integrations\install.ps1            (add)
#   powershell -ExecutionPolicy Bypass -File integrations\install.ps1 -Remove    (undo)
param([switch]$Remove)
$here = Split-Path -Parent $MyInvocation.MyCommand.Path
$mark = '# piapia terminal mode'
$line = ". '" + (Join-Path $here 'shell\piapia.ps1') + "'  $mark"
if (-not (Test-Path $PROFILE)) { New-Item -ItemType File -Force -Path $PROFILE | Out-Null }
$lines = @(Get-Content $PROFILE | Where-Object { $_ -notmatch [regex]::Escape($mark) })
if (-not $Remove) { $lines += $line }
Set-Content -Path $PROFILE -Value $lines

$settings = Join-Path $env:USERPROFILE '.claude\settings.json'
$cfg = if (Test-Path $settings) { Get-Content $settings -Raw | ConvertFrom-Json } else { [pscustomobject]@{} }
if (-not $cfg.PSObject.Properties['hooks']) { $cfg | Add-Member hooks ([pscustomobject]@{}) }
$script = Join-Path $here 'claude\piapia-claude.ps1'
foreach ($pair in @(@('UserPromptSubmit', 'prompt'), @('Stop', 'done'))) {
    $ev = $pair[0]
    $groups = @()
    if ($cfg.hooks.PSObject.Properties[$ev]) { $groups = @($cfg.hooks.$ev | Where-Object { -not ($_.hooks.command -match 'piapia-claude') }) }
    if (-not $Remove) { $groups += [pscustomobject]@{ hooks = @([pscustomobject]@{ type = 'command'; command = "powershell -NoProfile -ExecutionPolicy Bypass -File `"$script`" $($pair[1])" }) } }
    $cfg.hooks | Add-Member -Force $ev $groups
}
New-Item -ItemType Directory -Force -Path (Split-Path $settings) | Out-Null
$cfg | ConvertTo-Json -Depth 10 | Set-Content $settings
if ($Remove) { 'PiaPia helpers removed.' } else { 'Terminal mode + Claude Code hooks added. Open a new PowerShell window.' }
