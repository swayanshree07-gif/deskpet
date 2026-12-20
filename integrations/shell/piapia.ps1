# PiaPia terminal mode for PowerShell (Windows, or pwsh anywhere). Add to your $PROFILE:
#   . C:\path\to\piapia\integrations\shell\piapia.ps1
# After each command it tells PiaPia (a local file, read by PiaPia only) what ran and how it ended.
# Secret-looking commands are reduced to "<first word> [hidden]". Does nothing while PiaPia isn't running.
$global:__piapiaDir = if ($env:LOCALAPPDATA) { Join-Path $env:LOCALAPPDATA 'PiaPia' } elseif ($env:XDG_RUNTIME_DIR) { Join-Path $env:XDG_RUNTIME_DIR 'piapia' } else { '/tmp/piapia' }
$global:__piapiaLastId = 0
$global:__piapiaPrompt = $function:prompt
function global:prompt {
    $ok = $?; $code = $global:LASTEXITCODE
    try {
        $h = Get-History -Count 1
        if ($h -and $h.Id -ne $global:__piapiaLastId -and (Test-Path $global:__piapiaDir)) {
            $global:__piapiaLastId = $h.Id
            $c = $h.CommandLine
            if ($c -match '(?i)(pass(wd|word)?|token|secret|api[_-]?key|auth|bearer|private|credential|\.env|ConvertTo-SecureString)' -or $c -match '^\$env:\w+\s*=') {
                $c = ($c -split '\s', 2)[0] + ' [hidden]'
            }
            $x = if ($ok) { 0 } elseif ($code) { $code } else { 1 }
            $line = @{ k = 'cmd'; c = $c; x = [int]$x } | ConvertTo-Json -Compress
            Add-Content -Path (Join-Path $global:__piapiaDir 'events.jsonl') -Value $line -Encoding utf8
        }
    } catch { }
    & $global:__piapiaPrompt
}
