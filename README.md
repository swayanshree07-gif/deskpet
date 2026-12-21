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

### the brief, more or less

> "it should be super cute uk... a baby panda in diapers n a red bow tie who thinks he owns the whole desktop"

> "85% mischievous little troublemaker n 15% royal gentleman... the bow tie stays. always"

> "snark 200/100. yes 200. he can tease me, laugh when my build fails... but never ever insult okay"

> "m a workaholic so he works with me...specs on, tiny laptop, typing when i type, thinking n nodding like he gets it"

> "if i ignore him he gets grumpy, throws a tantrum, cries himself to sleep... n then just waits for me to come back n pat him"

> "n when i come back he blows me a kiss na...he missed me"

> "he's a real panda... bamboo all day, nap right after, waddles slowly, falls off things for no reason"

> "throw him n he gets chakkar...circle his belly n he twirls happily...he has feelings ok, treat him nicely"

### do this, it will do that

| do this | and PiaPia |
|---|---|
| rub its head | gets patted (and sometimes blows you a kiss) |
| circle the pointer round its belly | dances round and round, paws up |
| click its feet | jumps |
| click it five times | attitude. seven: a tantrum |
| press, drag, let go | gets picked up, carried, thrown (it's chubby, it has weight) |
| swing it round and round | chakkar aana 😵‍💫 |
| double-click, then move slowly | follows your pointer |
| start typing in a terminal | puts its specs on and works with you |
| ignore it | regrets. yours. |

### shortcut keys

Work from anywhere, no clicking:

| keys | |
|---|---|
| **Ctrl+Alt+F** | feed bamboo |
| **Ctrl+Alt+N** | nap time / wake up (it sleeps until *you* wake it) |
| **Ctrl+Alt+B** | dance |
| **Ctrl+Alt+W** | work mode: stays exactly where you put it |
| **Ctrl+Alt+C** | casual mode: roams, climbs, hops between windows |
| **Ctrl+Alt+P** | fast mood preview |
| **Ctrl+Alt+Q** | quit |

All of them are in its right-click menu too.

Everything it does, in detail (both modes, every action, emotion, animation and all 29 faces): **[docs/FEATURES.md](docs/FEATURES.md)**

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
   This also sets up the Ctrl+Alt shortcuts. On Linux, log out and back in once so GNOME loads the small bridge extension. Everything stays on your computer, and anything that looks like a password or token is hidden before it's even written down.

Every option, building your own `.exe`, and troubleshooting: **[docs/SETUP.md](docs/SETUP.md)**
