#!/bin/sh
# A PiaPia keyboard shortcut (Ctrl+Alt+F, N, B, W, C, P, Q): tells a running PiaPia what to do.
# GNOME runs this with one word: feed | nap | dance | work | casual | preview | quit
dir="${XDG_RUNTIME_DIR:-/tmp}/piapia"
[ -n "$XDG_RUNTIME_DIR" ] || dir="/tmp/piapia-$USER"
[ -d "$dir" ] || exit 0                      # PiaPia has never run this session: nothing to tell
printf '{"k":"key","a":"%s","t":%s}\n' "$1" "$(date +%s)" >> "$dir/events.jsonl"
