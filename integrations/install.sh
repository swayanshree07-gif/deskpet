#!/usr/bin/env bash
# Sets up PiaPia's helpers on Linux. Run with no options for all of them, or pick:
#   --gnome    window + cursor bridge (GNOME Shell extension; active after you log out and back in)
#   --shell    terminal mode for your shell (bash / zsh / fish)
#   --claude   PiaPia reacts to your Claude Code prompts
#   --remove   undo all of the above
set -euo pipefail
here="$(cd "$(dirname "$0")" && pwd)"
uuid="piapia-bridge@piapia.github.io"
ext_dir="$HOME/.local/share/gnome-shell/extensions/$uuid"
mark="# piapia terminal mode"
all=0; [ $# -eq 0 ] && all=1
want() { [ $all = 1 ] || [[ "$args" == *" $1 "* ]]; }
args=" $* "

rcfile() {
  case "$(basename "${SHELL:-bash}")" in
    zsh) echo "$HOME/.zshrc piapia.zsh" ;;
    fish) echo "$HOME/.config/fish/config.fish piapia.fish" ;;
    *) echo "$HOME/.bashrc piapia.bash" ;;
  esac
}

claude_hooks() {   # $1 = add | remove
  python3 - "$1" "$here/claude/piapia-claude.sh" <<'PY'
import json, os, sys
mode, script = sys.argv[1], sys.argv[2]
path = os.path.expanduser("~/.claude/settings.json")
cfg = json.load(open(path)) if os.path.exists(path) else {}
hooks = cfg.setdefault("hooks", {})
for event, arg in (("UserPromptSubmit", "prompt"), ("Stop", "done")):
    groups = [g for g in hooks.get(event, []) if not any("piapia-claude" in h.get("command", "") for h in g.get("hooks", []))]
    if mode == "add":
        groups.append({"hooks": [{"type": "command", "command": f"'{script}' {arg}"}]})
    if groups: hooks[event] = groups
    else: hooks.pop(event, None)
if not hooks: cfg.pop("hooks", None)
os.makedirs(os.path.dirname(path), exist_ok=True)
json.dump(cfg, open(path, "w"), indent=2)
PY
}

if [[ "$args" == *" --remove "* ]]; then
  gnome-extensions disable "$uuid" 2>/dev/null || true
  cur=$(gsettings get org.gnome.shell enabled-extensions 2>/dev/null || true)
  [[ "$cur" == *"$uuid"* ]] && gsettings set org.gnome.shell enabled-extensions \
    "$(echo "$cur" | sed -e "s/, '$uuid'//; s/'$uuid', //; s/'$uuid'//")"
  rm -rf "$ext_dir"
  read -r rc _ <<< "$(rcfile)"
  [ -f "$rc" ] && sed -i "/$mark/d" "$rc"
  claude_hooks remove
  echo "PiaPia helpers removed."
  exit 0
fi

if want --gnome; then
  mkdir -p "$ext_dir"
  cp "$here/gnome/$uuid/"* "$ext_dir/"
  # A running Shell only sees new extensions after a re-login, so enable it by name for next time.
  gnome-extensions enable "$uuid" 2>/dev/null || python3 - "$uuid" <<'PY'
import ast, subprocess, sys
cur = subprocess.run(["gsettings", "get", "org.gnome.shell", "enabled-extensions"], capture_output=True, text=True).stdout
cur = cur.replace("@as", "").strip()
names = ast.literal_eval(cur) if cur else []
if sys.argv[1] not in names:
    subprocess.run(["gsettings", "set", "org.gnome.shell", "enabled-extensions", str(names + [sys.argv[1]])], check=True)
PY
  echo "✓ GNOME bridge installed. Log out and back in once, then check: gnome-extensions info $uuid"
fi
if want --shell; then
  read -r rc hook <<< "$(rcfile)"
  mkdir -p "$(dirname "$rc")"; touch "$rc"
  if ! grep -q "$mark" "$rc"; then
    echo "source '$here/shell/$hook'  $mark" >> "$rc"
  fi
  echo "✓ terminal mode added to $rc (open a new terminal)"
fi
if want --claude; then
  claude_hooks add
  echo "✓ Claude Code hooks added to ~/.claude/settings.json"
fi
