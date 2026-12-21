# Sets up PiaPia's helpers on Windows: terminal mode in your PowerShell profile, Claude Code hooks,
# and a Start menu shortcut with Ctrl+Alt+P to bring PiaPia back after you quit it.
#   powershell -ExecutionPolicy Bypass -File integrations\install.ps1                         (add)
#   powershell -ExecutionPolicy Bypass -File integrations\install.ps1 -Exe C:\path\PiaPia.exe  (add, using the .exe)
#   powershell -ExecutionPolicy Bypass -File integrations\install.ps1 -Remove                 (undo)
param([switch]$Remove, [string]$Exe = '')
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

# Start menu shortcut: Windows runs it on Ctrl+Alt+P from anywhere (PiaPia makes sure only one panda runs)
$lnk = Join-Path ([Environment]::GetFolderPath('Programs')) 'PiaPia.lnk'
$startup = Join-Path ([Environment]::GetFolderPath('Startup')) 'PiaPia.lnk'
if ($Remove) { Remove-Item $lnk, $startup -ErrorAction SilentlyContinue }
else {
    $repo = Split-Path -Parent $here
    if (-not $Exe) { $Exe = @((Join-Path $repo 'PiaPia.exe'), (Join-Path $repo 'build\windows\PiaPia.exe')) | Where-Object { Test-Path $_ } | Select-Object -First 1 }
    $sc = (New-Object -ComObject WScript.Shell).CreateShortcut($lnk)
    if ($Exe) { $sc.TargetPath = $Exe; $sc.WorkingDirectory = Split-Path $Exe }
    else {
        $godot = (Get-Command godot -ErrorAction SilentlyContinue).Source
        if ($godot) { $sc.TargetPath = $godot; $sc.Arguments = "--path `"$(Join-Path $repo 'app')`""; $sc.WorkingDirectory = Join-Path $repo 'app' }
    }
    if ($sc.TargetPath) {
        $sc.Hotkey = 'CTRL+ALT+P'; $sc.Description = 'PiaPia'; $sc.Save(); 'Start menu shortcut added: Ctrl+Alt+P brings PiaPia back.'
        $boot = (New-Object -ComObject WScript.Shell).CreateShortcut($startup)                # starts with Windows
        $boot.TargetPath = $sc.TargetPath; $boot.Arguments = $sc.Arguments; $boot.WorkingDirectory = $sc.WorkingDirectory; $boot.Save()
        'PiaPia starts by itself every time you sign in.'
    }
    else { 'No PiaPia.exe or godot found: run again with -Exe C:\path\to\PiaPia.exe for the Ctrl+Alt+P shortcut.' }
}
if ($Remove) { 'PiaPia helpers removed.' } else { 'Terminal mode + Claude Code hooks added. Open a new PowerShell window.' }
