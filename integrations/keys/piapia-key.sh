#!/bin/sh
# PiaPia's keyboard shortcuts (GNOME runs this with one word):
#   start [godot]  Ctrl+Alt+P: bring PiaPia back (starts it if it isn't running)
#   feed | nap | dance | work | casual | preview | quit   Ctrl+Alt+B N D W C F Q: tell a running PiaPia what to do
dir="${XDG_RUNTIME_DIR:-/tmp}/piapia"
[ -n "$XDG_RUNTIME_DIR" ] || dir="/tmp/piapia-$USER"
if [ "$1" = start ]; then
  pid=$(cat "$dir/pid" 2>/dev/null)
  [ -n "$pid" ] && kill -0 "$pid" 2>/dev/null && exit 0            # it's already here
  app="$(cd "$(dirname "$0")/../../app" && pwd)"
  godot="${2:-$(command -v godot || command -v godot4)}"
  [ -x "$godot" ] || exit 1
  cd "$app" && setsid "$godot" --path "$app" >/dev/null 2>&1 &
  exit 0
fi
[ -d "$dir" ] || exit 0                      # PiaPia has never run this session: nothing to tell
printf '{"k":"key","a":"%s","t":%s}\n' "$1" "$(date +%s)" >> "$dir/events.jsonl"
