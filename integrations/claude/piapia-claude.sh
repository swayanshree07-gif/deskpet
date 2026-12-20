#!/usr/bin/env bash
# PiaPia x Claude Code (Linux/macOS). Claude Code runs this from its hooks with: prompt | done | toolfail
# It passes Claude Code's hook payload (JSON on stdin) to PiaPia through a local file. Nothing else.
dir="${XDG_RUNTIME_DIR:-/tmp}/piapia"
[ -d "$dir" ] || exit 0
payload=$(tr -d '\n\r')
[ -n "$payload" ] || payload='{}'
printf '{"k":"claude","e":"%s","d":%s}\n' "$1" "$payload" >> "$dir/events.jsonl"
exit 0
