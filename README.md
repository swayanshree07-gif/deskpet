# PiaPia 🐼

<p align="center">
  <img src="docs/media/hero.png" width="280" alt="PiaPia, looking smug about something you did"/>
</p>

<p align="center"><i>a baby panda that lives on your desktop, works next to you in your terminal,<br/>and cries if you ignore it for twelve minutes. this is a feature.</i></p>

<p align="center">
  <img src="docs/media/hello.gif" width="320" alt="hi. i'm PiaPia. i live here now. you can't stop me."/>
</p>

PiaPia is a desktop pet for Linux and Windows: 85% mischievous troublemaker, 15% royal gentleman, 100% emotionally dependent on you. It sits on your windows and hops between them. It opens a tiny laptop and types along while you code, laughs at your typos and gasps at your force pushes. It drinks its tea when you take a break and blows you a kiss when you come back. Ignore it and it sulks, throws a tantrum, cries itself to sleep, then waits for a head pat. Snark: 200/100. It teases, never insults.

<p align="center">
  <img src="docs/media/pet.gif" width="260" alt="head pats: hearts and love eyes"/>
  <img src="docs/media/dance.gif" width="260" alt="circle its belly and it dances"/>
  <img src="docs/media/terminal.gif" width="300" alt="laughs at sl, hides from rm -rf, gasps at a Monday force push"/>
</p>

### it was ordered exactly like this

Real lines from the person who asked for it:

> "when he tries to grab my attention, add that kiss emotions na.."

> "if it needs attention, it will come near my pointer or below it n try to grab attention"

> "m very workholic...so it should also reflect that"

> "while working, once in 3 mins, u nodd ur head as if u understanding things"

> "if i bring the pointer near it, it should stop typing n with that same eyes look at my pointer"

> "it should appear as if typing while the keyboard is not visible right"

> "areee twirling means moving round and round happily at one place...n twirling head means chakkar aana"

> "when throwing the piapia, its like it has no weight...add a little bit weight to it"

> "when i click nap time... it doesnt wake up until i click wake up... i will wake it up myself okay??"

All of these are in. The twirl one took three attempts. The panda remembers.

### shortcut keys

| do this | and PiaPia |
|---|---|
| rub its head | gets patted (and sometimes blows you a kiss) |
| circle the pointer round its belly | dances round and round, paws up |
| click its feet | jumps |
| press, drag, let go | gets picked up, carried, thrown |
| double-click, then move slowly | follows your pointer |
| right-click it, then **F** | feed bamboo |
| right-click it, then **N** | nap time (it sleeps until you press **N** again: wake up) |
| right-click it, then **D** | a dance routine |
| right-click it, then **W** / **C** | work mode (stays put) / casual mode (roams) |
| right-click it, then **Q** | quit |

Everything it does, in detail (moods, faces, work mode, physics, terminal reactions): **[docs/FEATURES.md](docs/FEATURES.md)**

## System requirements

- Linux (GNOME on X11 or Wayland) or Windows 10/11
- [Godot 4.8](https://godotengine.org/download) to run from source (the standard build, not .NET), or the ready-made `PiaPia.exe` on Windows
- optional, for terminal mode: bash, zsh, fish or PowerShell, and Claude Code

## How to run

1. **Get it**
   ```bash
   git clone https://github.com/swayanshree07-gif/piapia.git
   cd piapia
   ```
   On Windows you can skip this and grab `PiaPia.exe` from [Releases](https://github.com/swayanshree07-gif/piapia/releases).

2. **Start it**
   ```bash
   godot --path app
   ```
   PiaPia drops onto your screen and waves hi. Only the panda catches your mouse; the rest of your desktop works as usual.

3. **Let it see your windows and your terminal** (once)
   ```bash
   integrations/install.sh                                              # Linux
   powershell -ExecutionPolicy Bypass -File integrations\install.ps1    # Windows
   ```
   On Linux, log out and back in once so GNOME loads the small bridge extension. Everything stays on your computer, and anything that looks like a password or token is hidden before it's even written down.

Every option, building your own `.exe`, and troubleshooting: **[docs/SETUP.md](docs/SETUP.md)**
