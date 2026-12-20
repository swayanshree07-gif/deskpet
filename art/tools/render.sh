#!/usr/bin/env bash
# Render an SVG to PNG with headless Chrome (isolated profile).
# Usage: render.sh in.svg out.png WIDTH HEIGHT
set -euo pipefail
in=$(realpath "$1"); out=$(realpath -m "$2"); w=$3; h=$4
prof=${PIAPIA_CHROME_PROFILE:-${TMPDIR:-/tmp}/piapia-chrome}
mkdir -p "$prof"
google-chrome --headless=new --disable-gpu --hide-scrollbars --user-data-dir="$prof" \
  --default-background-color=00000000 --window-size="$w,$h" \
  --screenshot="$out" "file://$in" >/dev/null 2>&1
echo "$out"
