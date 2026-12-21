# Setting up PiaPia

The short version is in the [README](../README.md); what it does is in [FEATURES.md](FEATURES.md).

## Requirements

- **Linux:** X11 or Wayland (GNOME on Wayland works; PiaPia runs through XWayland) and a GPU with OpenGL 3.3
  - to sit on your windows: GNOME 45 or newer (a small bridge extension, installed in step 3). Without it PiaPia still works, it just only knows about the floor.
- **Windows:** 10 or 11 (PowerShell 5.1, which Windows already has)
- [Godot **4.8**](https://godotengine.org/download), the standard build (not .NET), unless you use the ready-made Windows `PiaPia.exe`
- **for terminal mode** (optional): bash, zsh, fish or PowerShell, and Claude Code if you want it reacting to your prompts

## Setup, step by step

1. **Get it**
   ```bash
   git clone https://github.com/swayanshree07-gif/piapia.git
   cd piapia
   ```
   On Windows you can grab `PiaPia.exe` from [Releases](https://github.com/swayanshree07-gif/piapia/releases) instead.

2. **Start it**
   ```bash
   godot --path app
   ```
   (or double-click `PiaPia.exe`). PiaPia drops onto your screen and waves hi. Only the panda catches your mouse; the rest of your desktop works as usual. It always starts in casual mode.

3. **Let it see your windows and your terminal, and set up the shortcuts** (once)
   ```bash
   integrations/install.sh                                              # Linux: everything
   integrations/install.sh --keys                                       # ...or pick: --gnome, --shell, --claude, --keys
   powershell -ExecutionPolicy Bypass -File integrations\install.ps1    # Windows
   powershell -ExecutionPolicy Bypass -File integrations\install.ps1 -Exe C:\path\to\PiaPia.exe   # Windows, with the .exe
   ```
   - **Linux:** log out and back in once so GNOME loads the bridge, and open a new terminal for the shell hook. The keyboard shortcuts work straight away.
   - **Windows:** open a new PowerShell window for the shell hook. Window riding needs no extra setup.
   - Everything stays on your computer: the hooks write to a local file that only PiaPia reads, and anything that looks like a password, token or key is replaced with `[hidden]` before it's written.

4. **Play.** Rub its head, circle its belly, click its feet, throw it, double-click it and lead it around, or right-click it for the menu. Every action is in [FEATURES.md](FEATURES.md).

## Keyboard shortcuts

| keys | |
|---|---|
| **Ctrl+Alt+P** | bring PiaPia back after you quit it (does nothing if it's already here) |
| **Ctrl+Alt+B** | feed bamboo |
| **Ctrl+Alt+N** | nap time / wake up |
| **Ctrl+Alt+D** | dance |
| **Ctrl+Alt+W** | work mode |
| **Ctrl+Alt+C** | casual mode |
| **Ctrl+Alt+F** | fast mood preview |
| **Ctrl+Alt+Q** | quit |

## Quitting and bringing it back

- **Quit:** right-click PiaPia → *Quit PiaPia*, or **Ctrl+Alt+Q**.
- **Bring it back:** **Ctrl+Alt+P**. You can also start it the same way as the first time: `godot --path app` from the `piapia` folder, *PiaPia* in the Start menu (Windows), or double-click `PiaPia.exe`.
- Only one PiaPia runs at a time, so pressing Ctrl+Alt+P while it's already on screen is safe.

## Options

Add these after `--` when starting it, e.g. `godot --path app -- --fast`:

| option | |
|---|---|
| `--fast` | the mood roller coaster in seconds instead of 3-minute steps |
| `--windowed` | a small normal window instead of the whole screen |
| `--debug` | shows what it's doing and feeling under it |

## Build your own app (optional)

Needs Godot's export templates (Godot editor → Editor → Manage Export Templates).
```bash
godot --headless --path app --export-release Windows ../build/windows/PiaPia.exe
godot --headless --path app --export-release Linux ../build/linux/PiaPia.x86_64
```

## Removing the helpers

```bash
integrations/install.sh --remove                                              # Linux
powershell -ExecutionPolicy Bypass -File integrations\install.ps1 -Remove     # Windows
```

## Troubleshooting

- *The screen goes black instead of see-through*: your desktop isn't compositing X11 windows (rare on GNOME/KDE). Start it with `-- --windowed`.
- *It never sits on your windows (Linux)*: the GNOME bridge isn't running. Check `gnome-extensions info piapia-bridge@piapia.github.io`, and log out and back in after installing it.
- *After updating PiaPia, it never starts working or hides behind your auto-hiding dock (Linux)*: run `integrations/install.sh --gnome` again, then log out and back in.
- *It ignores your terminal*: open a new terminal after installing the hook, and make sure PiaPia is running.
- *Ctrl+Alt+D shows the desktop instead of dancing (Linux)*: some setups use Ctrl+Alt+D for "show desktop". The installer warns about it; remove that shortcut in Settings → Keyboard → View and Customise Shortcuts → Navigation → Hide all normal windows (Super+D still works).
- *A Ctrl+Alt shortcut does nothing*: on Linux run `integrations/install.sh --keys` again (they're listed in Settings → Keyboard → Custom Shortcuts); on Windows another app may already use that combination.
- *It's crying and you don't know why*: you ignored it. Pat its head.
