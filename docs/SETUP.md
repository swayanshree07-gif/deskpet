# Setting up PiaPia

Everything, in detail. The short version is in the [README](../README.md); what it does is in [FEATURES.md](FEATURES.md).

**Just want it running on Windows?** Grab `PiaPia.exe` from the [Releases](https://github.com/swayanshree07-gif/piapia/releases) page, run it, and then do step 3 below for terminal mode.

## Requirements

**To run the desktop app:**
- [Godot **4.8**](https://godotengine.org/download) (the standard build, not .NET)
- Linux with X11 or XWayland (GNOME on Wayland works; the app runs through XWayland), and a GPU that does OpenGL 3.3
- Windows 10/11 (PowerShell 5.1, which Windows already has)
- **for window riding on Linux:** GNOME 45 or newer (it needs the small bridge extension in `integrations/`). Without it PiaPia still works, it just only knows about the floor.
- **for terminal mode:** bash, zsh, fish or PowerShell; Claude Code if you want it reacting to your prompts

**To run the browser prototype** (all the moods, today):
- any modern browser: Chrome / Chromium / Edge / Firefox, on Linux, Windows or macOS
- that's it. no install, no build, no npm, no node_modules black hole.

**To re-export art from the prototype, or regenerate the README media** (optional):
- Node.js **22+** (uses the built-in `WebSocket`)
- Google Chrome or Chromium
- `ffmpeg` (Ubuntu: `sudo apt install ffmpeg`)
- Python 3 with Pillow (`pip install pillow`, or `sudo apt install python3-pil`)


## Setup, step by step

1. **Clone it**
   ```bash
   git clone git@github.com:swayanshree07-gif/piapia.git
   cd piapia
   ```

2. **Run the desktop app**
   ```bash
   godot --path app
   ```
   PiaPia drops in from the top of your screen and lands on the taskbar edge. The overlay covers the screen, but only the panda catches the mouse, so the rest of your desktop works as usual.
   - **press + drag** lifts it, let go while moving to throw it (spin it hard enough and it gets chakkar)
   - **click** boops; five fast clicks earns attitude, seven a tantrum
   - **click its feet** to make it jump
   - **rub its head** to pat it
   - **double-click it, then move slowly** and it follows you; click anywhere to stop
   - **circle the pointer round its belly** and it dances
   - **right-click it** for a menu: feed, nap / wake up, dance, work mode, casual mode, fast mood preview, quit. Each also has a keyboard shortcut that works from anywhere: **Ctrl+Alt+F / N / B / W / C / P / Q** (set up in step 3).
   - `-- --fast` runs the mood roller coaster in seconds instead of 3-minute steps; `-- --debug` shows its state and mood under it

3. **Let it see your windows and your terminal** (optional, once)
   ```bash
   integrations/install.sh            # Linux: GNOME bridge + shell hook + Claude Code hooks
   integrations/install.sh --shell    # ...or pick: --gnome, --shell, --claude, --keys  (--remove undoes everything)
   ```
   On Windows: `powershell -ExecutionPolicy Bypass -File integrations\install.ps1` (window riding and the Ctrl+Alt shortcuts work there without extra setup).
   Log out and back in once so GNOME loads the bridge, and open a new terminal for the shell hook.
   Everything stays on your computer: the hooks write to a local file that only PiaPia reads, and anything that looks like a password, token or key is replaced with `[hidden]` before it's written.


4. **Open the browser prototype** (where new ideas get tried first)
   ```bash
   xdg-open prototype/index.html        # Linux
   start prototype\index.html           # Windows
   open prototype/index.html            # macOS
   ```
   You should see PiaPia drop in from the top of the screen (shocked, it wasn't consulted), a fake terminal window, and a control panel on the left.

5. **Play with the prototype.** The controls are also written at the top of the panel:
   - **press + drag** lifts it; let go while moving to throw it
   - **click** boops; five clicks fast gets you attitude; seven gets a tantrum
   - **click its feet** to make it jump
   - **double-click, then move slowly** and it follows you
   - **circle the pointer round its belly** to make it dance; **round its head** to pat it
   - **lift it and swing in circles** for chakkar
   - drag the terminal's **title bar** while it's sitting on top; drag the terminal's **edges** to resize it
   - type commands into the terminal (try `sl`, `git push --force`, `cargo build` a few times); the **mode** button switches to "Claude prompt" mode

6. **Watch the mood roller coaster without waiting 18 minutes.** Tick **"fast preview"** in the panel: each 3-minute step becomes a few seconds. Untick it to go back to real time.

7. **Prototype debug shortcuts** (add to the URL):
   - `?face=smug`: show one face (any of the 29 names in the face sheet)
   - `?state=sleep`: hold one behaviour
   - `?sim=60`: fast-forward 60 simulated seconds on load (uses fast-preview timings)
   - `?do=$sl`: run a terminal command on load; `?do=>why%20STILL` sends a prompt instead

8. **Re-export the art into the app** after changing the prototype (optional):
   ```bash
   node tools/rig/export_rig.mjs              # sprites + faces + lines, about 5 seconds
   godot --headless --path app --import       # let Godot pick up the new sprites
   ```

9. **Build a standalone app** (optional; needs Godot's export templates: Editor → Manage Export Templates)
   ```bash
   godot --headless --path app --export-release Windows ../build/windows/PiaPia.exe
   godot --headless --path app --export-release Linux ../build/linux/PiaPia.x86_64
   ```

10. **Regenerate the GIFs** (optional):
   ```bash
   node tools/media/capture.mjs               # everything (about 2 minutes)
   node tools/media/capture.mjs dance throw   # just these scenes
   ```
   Output goes to `docs/media/`. Scene names are in `tools/media/scenes.mjs`.

## Troubleshooting
- *"Chrome did not start"*: point it at your browser, e.g. `CHROME=chromium node tools/media/capture.mjs`.
- *`ffmpeg: not found`*: install ffmpeg (see Requirements).
- *The app window shows a black background instead of being see-through*: your compositor isn't compositing X11 windows (rare on GNOME/KDE). Try `-- --windowed`.
- *It never sits on your windows (Linux)*: the GNOME bridge isn't running. Check `gnome-extensions info piapia-bridge@piapia.github.io`, and log out and back in after installing it.
- *After updating PiaPia, it never goes into work mode or gets covered by your auto-hiding dock (Linux)*: the bridge got new features. Run `integrations/install.sh --gnome` again, then log out and back in.
- *It ignores your terminal*: open a new terminal after installing the hook, and make sure PiaPia is running (the hook stays silent otherwise).
- *The panda is under the control panel* (prototype): drag it out. It doesn't mind. (It minds a little.)
- *It's crying and you don't know why*: you ignored it. Pat its head. Think about what you've done.
- *A Ctrl+Alt shortcut does nothing*: on Linux run `integrations/install.sh --keys` again (they show up in Settings → Keyboard → Custom Shortcuts); on Windows another app may already own that combination.
