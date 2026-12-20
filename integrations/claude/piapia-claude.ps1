# PiaPia x Claude Code (Windows). Claude Code runs this from its hooks with: prompt | done | toolfail
# It passes Claude Code's hook payload (JSON on stdin) to PiaPia through a local file. Nothing else.
param([string]$Event = 'done')
$dir = Join-Path $env:LOCALAPPDATA 'PiaPia'
if (-not (Test-Path $dir)) { exit 0 }
$payload = ([Console]::In.ReadToEnd() -replace "[\r\n]", '')
if (-not $payload) { $payload = '{}' }
Add-Content -Path (Join-Path $dir 'events.jsonl') -Value ('{"k":"claude","e":"' + $Event + '","d":' + $payload + '}') -Encoding utf8
exit 0
