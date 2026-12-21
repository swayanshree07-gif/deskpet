# PiaPia 🐼

<p align="center">
  <img src="docs/media/hero.png" width="280" alt="PiaPia, looking smug about something you did"/>
</p>

<p align="center"><i>a baby panda that lives on your desktop, works next to you in your terminal,<br/>and cries if you ignore it for twelve minutes. this is a feature.</i></p>

<p align="center">
  <img src="docs/media/hello.gif" width="320" alt="hi. i'm PiaPia. i live here now. you can't stop me."/>
</p>

PiaPia is a desktop pet for Linux and Windows: 85% mischievous troublemaker, 15% royal gentleman, 100% emotionally dependent on you. It sits on your windows and hops between them. It opens a tiny laptop and types along while you code, laughs at your typos and gasps at your force pushes. It takes a break when you take a break and blows you a kiss when you come back. Ignore it and it'll let you know. Snark: 200/100. It teases, never insults.

<p align="center">
  <img src="docs/media/pet.gif" width="260" alt="head pats: hearts and love eyes"/>
  <img src="docs/media/dance.gif" width="260" alt="circle its belly and it dances"/>
  <img src="docs/media/terminal.gif" width="300" alt="laughs at sl, hides from rm -rf, gasps at a Monday force push"/>
</p>

### PiaPia, in my words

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
| click it three times | attitude. seven: a tantrum |
| press, drag, let go | gets picked up, carried, thrown (it's chubby, it has weight) |
| swing it round and round | chakkar aana 😵‍💫 |
| double-click, then move slowly | follows your pointer |
| start typing in a terminal | puts its specs on and works with you |
| ignore it | rides the mood roller coaster 🎢 regrets. yours. |
| come back and pat it | forgiven. SO forgiven. |

### the mood roller coaster 🎢

PiaPia doesn't just sit there. It *feels* things. Mostly about you.

You're right there at your computer, clicking around, and you haven't looked at it once. It starts out happy, humming along. Then it waddles over and plops down right under your pointer, staring up at you. Nothing? It stomps, it huffs, it throws a full baby-panda tantrum. Still nothing? Those big eyes go wet, and the tears start. And in the end it cries itself to sleep, sniffling.

When it wakes up, it doesn't sulk. It just sits there, missing you.

Then you come back and pat its head, and its whole world lights up. Forgiven. SO forgiven. It bounces around happy-happy, munches a snack while chattering about everything you missed, then goes all cozy and lovey before it's back to its usual mischief.

It never holds a grudge. It just wants to be noticed. (Working together in a terminal counts.)

Press **Ctrl+Alt+F** to watch the whole ride sped up.

<p align="center">
  <img src="docs/media/rollercoaster-1.gif" width="300" alt="left alone: from happy all the way to crying itself to sleep"/>
  <img src="docs/media/rollercoaster-2.gif" width="300" alt="you come back and pat it: forgiven"/>
</p>

*It disappeared*: it's not lost, just hiding. Press Ctrl+Alt+P.

Everything you can do with it (both modes, keyboard shortcuts, mouse, windows, terminal): **[docs/FEATURES.md](docs/FEATURES.md)**

## System requirements

- Linux (GNOME on X11 or Wayland) or Windows 10/11
- [Godot 4.8](https://godotengine.org/download) to run from source (the standard build, not .NET), or the ready-made `PiaPia.exe` on Windows
- optional, for terminal mode: bash, zsh, fish or PowerShell, and Swan

## How to run

### Windows (no Godot needed)

1. Download **`PiaPia-windows.zip`** from [Releases](https://github.com/swayanshree07-gif/deskpet/releases) and unzip it anywhere you'll keep it, for example `Documents\PiaPia`.
2. Double-click **`PiaPia.exe`**. Windows may say *"Windows protected your PC"* because the app isn't signed: click **More info → Run anyway**. You only need to do this once.
3. **Set up the shortcuts and terminal mode** (once): in that folder, open PowerShell and run
   ```powershell
   powershell -ExecutionPolicy Bypass -File integrations\install.ps1
   ```
   Open a new PowerShell window afterwards. From now on **Ctrl+Alt+P** brings PiaPia back, and it starts by itself when you sign in.

### Linux, or Windows from source

1. **Get Godot 4.8** (the standard build, not .NET) from [godotengine.org](https://godotengine.org/download). Its download is named like `Godot_v4.8-stable_linux.x86_64` or `Godot_v4.8-stable_win64.exe`: rename it to `godot` (`godot.exe` on Windows) and put it somewhere on your PATH, so the `godot` command works. Distro packages are often an older version.

2. **Get it**
   ```bash
   git clone https://github.com/swayanshree07-gif/deskpet.git
   cd deskpet
   ```

3. **Start it**
   ```bash
   godot --path app
   ```
   PiaPia drops onto your screen, waves hello and blows you a kiss. Only the panda catches your mouse; the rest of your desktop works as usual.

4. **Let it see your windows and your terminal** (once)
   ```bash
   integrations/install.sh                                              # Linux
   powershell -ExecutionPolicy Bypass -File integrations\install.ps1    # Windows
   ```
   This also sets up its keyboard shortcuts, and PiaPia starts by itself every time you log in. On Linux, log out and back in once so GNOME loads the small bridge extension (GNOME 45 or newer).

Everything stays on your computer, and anything that looks like a password or token is hidden before it's even written down.

Shortcuts, options, quitting and bringing it back, and troubleshooting: **[docs/SETUP.md](docs/SETUP.md)**
