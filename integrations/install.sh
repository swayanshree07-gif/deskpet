#!/usr/bin/env bash
# Sets up PiaPia's helpers on Linux. Run with no options for all of them, or pick:
#   --gnome    window + cursor bridge (GNOME Shell extension; active after you log out and back in)
#   --shell    terminal mode for your shell (bash / zsh / fish)
#   --claude   PiaPia reacts to your Claude Code prompts
#   --keys     keyboard shortcuts: Ctrl+Alt+P bring PiaPia back, Ctrl+Alt+B feed, N nap/wake, R dance, W work mode, C casual mode, F preview, Q quit
#   --autostart  start PiaPia every time you log in (after a reboot too)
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

keys() {   # $1 = add | remove   (GNOME custom shortcuts; they work right away, no re-login)
  command -v gsettings >/dev/null || { echo "(no gsettings: skipping keyboard shortcuts)"; return; }
  python3 - "$1" "$here/keys/piapia-key.sh" "$(command -v godot || command -v godot4 || true)" <<'PY2'
import ast, os, subprocess, sys
mode, script, godot = sys.argv[1], sys.argv[2], os.path.realpath(sys.argv[3]) if sys.argv[3] else ""
base = "org.gnome.settings-daemon.plugins.media-keys"
root = "/org/gnome/settings-daemon/plugins/media-keys/custom-keybindings/"
keys = {"start": "p", "feed": "b", "nap": "n", "dance": "r", "work": "w", "casual": "c", "preview": "f", "quit": "q"}
def gs(*a): return subprocess.run(["gsettings", *a], capture_output=True, text=True, check=True).stdout.strip()
cur = gs("get", base, "custom-keybindings").replace("@as", "").strip()
paths = [p for p in (ast.literal_eval(cur) if cur else []) if "/piapia-" not in p]
if mode == "add":
    for action, k in keys.items():
        path = f"{root}piapia-{action}/"
        rel = f"{base}.custom-keybinding:{path}"
        q = lambda v: '"' + v.replace("\\", "\\\\").replace('"', '\\"') + '"'   # as a GVariant string
        gs("set", rel, "name", q(f"PiaPia: {action}"))
        extra = f" '{godot}'" if action == "start" and godot else ""   # the shortcut runs without your shell's PATH
        gs("set", rel, "command", q(f"'{script}' {action}{extra}"))
        gs("set", rel, "binding", q(f"<Control><Alt>{k}"))
        paths.append(path)
else:
    for action in keys:
        subprocess.run(["gsettings", "reset-recursively", f"{base}.custom-keybinding:{root}piapia-{action}/"], capture_output=True)
gs("set", base, "custom-keybindings", str(paths))
if mode == "add":
    for schema in ("org.gnome.desktop.wm.keybindings", "org.gnome.settings-daemon.plugins.media-keys"):
        for line in gs("list-recursively", schema).splitlines():
            for action, k in keys.items():
                if f"'<Control><Alt>{k}'" in line or f"'<Primary><Alt>{k}'" in line:
                    print(f"  note: Ctrl+Alt+{k.upper()} is also GNOME's '{line.split()[1]}'; change one of them in Settings -> Keyboard")
PY2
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
  keys remove
  rm -f "$HOME/.config/autostart/piapia.desktop" "$HOME/.local/share/applications/piapia.desktop"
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
if want --keys; then
  keys add
  echo "✓ keyboard shortcuts: Ctrl+Alt+P bring PiaPia back · Ctrl+Alt+B feed · N nap/wake · R dance · W work mode · C casual mode · F preview · Q quit"
fi
if want --autostart; then
  godot="$(command -v godot || command -v godot4 || true)"
  [ -n "$godot" ] && godot="$(readlink -f "$godot")"
  mkdir -p "$HOME/.config/autostart"
  cat > "$HOME/.config/autostart/piapia.desktop" <<DESK
[Desktop Entry]
Type=Application
Name=PiaPia
Comment=A baby panda that lives on your desktop
Exec=sh -c "sleep 4; '$here/keys/piapia-key.sh' start '$godot'"
X-GNOME-Autostart-enabled=true
NoDisplay=false
DESK
  mkdir -p "$HOME/.local/share/applications"                         # and in your app menu: Super, type PiaPia
  sed -e 's/^Exec=sh -c "sleep 4; /Exec=sh -c "/' -e '/X-GNOME-Autostart-enabled/d' \
    "$HOME/.config/autostart/piapia.desktop" > "$HOME/.local/share/applications/piapia.desktop"
  echo "✓ PiaPia starts by itself every time you log in, and it's in your app menu (Super, type PiaPia)"
fi
