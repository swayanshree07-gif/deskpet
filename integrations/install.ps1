# Sets up PiaPia's helpers on Windows: terminal mode in your PowerShell profile, Swan hooks,
# and a Start menu shortcut with Ctrl+Alt+P to bring PiaPia back after you quit it.
#   powershell -ExecutionPolicy Bypass -File integrations\install.ps1                         (add)
#   powershell -ExecutionPolicy Bypass -File integrations\install.ps1 -Exe C:\path\PiaPia.exe  (add, using the .exe)
#   powershell -ExecutionPolicy Bypass -File integrations\install.ps1 -Remove                 (undo)
param([switch]$Remove, [string]$Exe = '')
$here = Split-Path -Parent $MyInvocation.MyCommand.Path
$mark = '# piapia terminal mode'
$line = ". '" + (Join-Path $here 'shell\piapia.ps1') + "'  $mark"
# Windows PowerShell 5.1 and PowerShell 7 keep separate profiles: add terminal mode to both (7 only if it's installed).
# Saved as UTF-8 with a BOM, the one encoding both read correctly.
$docs = [Environment]::GetFolderPath('MyDocuments')
$profiles = @(Join-Path $docs 'WindowsPowerShell\Microsoft.PowerShell_profile.ps1')
if ((Get-Command pwsh -ErrorAction SilentlyContinue) -or (Test-Path (Join-Path $docs 'PowerShell'))) { $profiles += Join-Path $docs 'PowerShell\Microsoft.PowerShell_profile.ps1' }
foreach ($prof in $profiles) {
    if ($Remove -and -not (Test-Path $prof)) { continue }
    if (-not (Test-Path $prof)) { New-Item -ItemType File -Force -Path $prof | Out-Null }
    $lines = @(Get-Content $prof | Where-Object { $_ -notmatch [regex]::Escape($mark) })
    if (-not $Remove) { $lines += $line }
    [IO.File]::WriteAllLines($prof, [string[]]$lines, (New-Object Text.UTF8Encoding $true))
}

$settings = Join-Path $env:USERPROFILE '.claude\settings.json'
$raw = if (Test-Path $settings) { [IO.File]::ReadAllText($settings) } else { '' }
$cfg = if ($raw.Trim()) { $raw | ConvertFrom-Json } else { [pscustomobject]@{} }
if (-not $cfg.PSObject.Properties['hooks']) { $cfg | Add-Member hooks ([pscustomobject]@{}) }
$script = Join-Path $here 'swan\piapia-swan.ps1'
foreach ($pair in @(@('UserPromptSubmit', 'prompt'), @('Stop', 'done'))) {
    $ev = $pair[0]
    $groups = @()
    if ($cfg.hooks.PSObject.Properties[$ev]) { $groups = @($cfg.hooks.$ev | Where-Object { -not ($_.hooks.command -match 'piapia-swan') }) }
    if (-not $Remove) { $groups += [pscustomobject]@{ hooks = @([pscustomobject]@{ type = 'command'; command = "powershell -NoProfile -ExecutionPolicy Bypass -File `"$script`" $($pair[1])" }) } }
    if ($groups.Count) { $cfg.hooks | Add-Member -Force $ev $groups }
    elseif ($cfg.hooks.PSObject.Properties[$ev]) { $cfg.hooks.PSObject.Properties.Remove($ev) }   # don't leave empty lists behind
}
if (-not @($cfg.hooks.PSObject.Properties).Count) { $cfg.PSObject.Properties.Remove('hooks') }
New-Item -ItemType Directory -Force -Path (Split-Path $settings) | Out-Null
# UTF-8 without a BOM, like Claude Code writes it (Set-Content would use the system code page and garble non-ASCII text)
[IO.File]::WriteAllText($settings, ($cfg | ConvertTo-Json -Depth 20), (New-Object Text.UTF8Encoding $false))

# Start menu shortcut: Windows runs it on Ctrl+Alt+P from anywhere (PiaPia makes sure only one panda runs)
$lnk = Join-Path ([Environment]::GetFolderPath('Programs')) 'PiaPia.lnk'
$startup = Join-Path ([Environment]::GetFolderPath('Startup')) 'PiaPia.lnk'
if ($Remove) { Remove-Item $lnk, $startup -ErrorAction SilentlyContinue }
else {
    $repo = Split-Path -Parent $here
    # PiaPia.exe: next to this folder (the release zip), in the repo, in its build folder, or where you keep it
    if (-not $Exe) {
        $Exe = @((Join-Path $repo 'PiaPia.exe'), (Join-Path $repo 'build\windows\PiaPia.exe'),
                 (Join-Path $env:LOCALAPPDATA 'PiaPia\PiaPia.exe'), (Join-Path ([Environment]::GetFolderPath('UserProfile')) 'Downloads\PiaPia.exe')) |
            Where-Object { Test-Path $_ } | Select-Object -First 1
    }
    elseif (-not (Test-Path $Exe)) { "No file at $Exe"; exit 1 }
    if ($Exe) { $Exe = (Resolve-Path $Exe).Path }
    $sc = (New-Object -ComObject WScript.Shell).CreateShortcut($lnk)
    if ($Exe) { $sc.TargetPath = $Exe; $sc.WorkingDirectory = Split-Path $Exe }
    else {
        $godot = @('godot', 'godot4', 'Godot_v4.8-stable_win64') | ForEach-Object { (Get-Command $_ -ErrorAction SilentlyContinue).Source } | Select-Object -First 1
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
if ($Remove) { 'PiaPia helpers removed.' } else { 'Terminal mode + Swan hooks added. Open a new PowerShell window.' }
