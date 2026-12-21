#!/bin/sh
# PiaPia's keyboard shortcuts (GNOME runs this with one word):
#   start [godot]  Ctrl+Alt+P: bring PiaPia back (starts it if it isn't running)
#   feed | nap | dance | work | casual | preview | quit   Ctrl+Alt+B N R W C F Q: tell a running PiaPia what to do
dir="${XDG_RUNTIME_DIR:-/tmp}/piapia"
[ -n "$XDG_RUNTIME_DIR" ] || dir="/tmp/piapia-$USER"
mkdir -p "$dir"
echo "$(date '+%F %T') key: $1" >> "$dir/start.log"                 # every shortcut press, to see which ones arrive
if [ "$1" = start ]; then
  mkdir -p "$dir"
  log="$dir/start.log"                                             # why the last starts did or didn't happen
  pid=$(cat "$dir/pid" 2>/dev/null)
  if [ -n "$pid" ] && kill -0 "$pid" 2>/dev/null && grep -qa -- "--path" "/proc/$pid/cmdline" 2>/dev/null; then
    echo "$(date '+%F %T') already running ($pid)" >> "$log"; exit 0
  fi
  app="$(cd "$(dirname "$0")/../../app" && pwd)"
  godot="${2:-$(command -v godot || command -v godot4)}"
  if [ ! -x "$godot" ]; then echo "$(date '+%F %T') godot not found: '$godot'" >> "$log"; exit 1; fi
  cd "$app" && setsid "$godot" --path "$app" >/dev/null 2>&1 &
  echo "$(date '+%F %T') started $!" >> "$log"
  tail -n 50 "$log" > "$log.tmp" 2>/dev/null && mv "$log.tmp" "$log"
  exit 0
fi
printf '{"k":"key","a":"%s","t":%s}\n' "$1" "$(date +%s)" >> "$dir/events.jsonl"
