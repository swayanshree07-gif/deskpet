# PiaPia 🐼

<p align="center">
  <img src="docs/media/hero.png" width="300" alt="PiaPia, looking smug about something you did"/>
</p>

<p align="center"><i>a baby panda that lives on your desktop, judges your terminal,<br/>and cries if you ignore it for twelve minutes. this is a feature.</i></p>

<p align="center">
  <img src="docs/media/hello.gif" width="340" alt="hi. i'm PiaPia. i live here now. you can't stop me."/>
</p>

> **status:** the desktop app is here. PiaPia lives on your actual screen (Godot 4, transparent click-through overlay) with the whole personality: moods, feelings, dancing, following you, sitting on and riding your real windows, and terminal mode. The browser prototype is still where new ideas get tried first.

PiaPia is a desktop pet: 85% mischievous little troublemaker, 15% calm royal gentleman, 100% emotionally dependent on you. It walks around your screen, sits on your windows, falls off them, eats an alarming amount of bamboo, naps right after, and reacts to everything you do to it. That includes things you do in your terminal.

It is not a screensaver. It has a mood. The mood has a timeline. The timeline has consequences.

### stats

| stat | value | notes |
|---|---|---|
| 🐞 Debugging | **100**/100 | reads your stack traces. has notes. |
| 🧘 Patience | **100**/100 | infinite, until minute three |
| 🌪️ Chaos | **100**/100 | purely cosmetic. it will never touch your real windows, cursor or focus. it just *looks* like it would. |
| 🦉 Wisdom | **100**/100 | knows when to say nothing. chooses not to. |
| 🗯️ Snark | **200**/100 | not a typo. we checked. twice. it teases, never insults. |

### the brief (a.k.a. what was actually ordered)

PiaPia was specified by a human who knew *exactly* what they wanted. Some direct quotes from the order, kept for legal reasons:

> "it should be super cute uk... like a baby panda in diapers who thinks he runs the whole house"

> "85 percent mischievous little troublemaker n 15 percent calm royal gentleman... the bow tie stays"

> "debugging 100, patience 100, chaos 100, wisdom 100... snark 200/100. yes 200. he earned it"

> "he should behave like an actual panda... bamboo all day, nap right after eating, waddle slowly, fall over for no reason"

> "if i ignore him he gets annoyed, then throws a tantrum, then cries n cries himself to sleep... n when he wakes up he misses me n just waits for a pat"

> "after i pat him he should be sooo happy... sway n walk with his eyes closed like he's enjoying music"

> "he can tease me, laugh when my build fails or when it's my fault... but never insult okay"

> "m very workaholic... so he should be working with me, on his little laptop with specs on"

> "areee twirling means moving round n round happily... twirling head means chakkar aana"

Most of these are in. The diapers and the little laptop are on their way. The twirl one took three attempts. The panda remembers.

### the mood roller coaster 🎢

Ignore PiaPia and it goes through the five stages of grief, plus a nap, plus a snack. Each step takes **3 minutes**. Touching it in any way (pat, boop, lift, dance) resets the clock, so the descent only happens if you're *really* ignoring it.

| time ignored | mood | what you'll see |
|---|---|---|
| 0:00 | happy 💕 | content little blob. blissfully unaware. |
| 3:00 | wants attention 👋 | waddles towards your cursor. "psst. hey. hiiii." |
| 6:00 | tantrum 😤 | stomping, steam, human-grade snark. "do i look like a screensaver to you?!" |
| 9:00 | sad 🥺 | puppy eyes. wobbly lip. gloom lines. |
| 12:00 | crying 😭 | both tear streams, full flow. "waaaaah!!" |
| 15:00 | cried itself to sleep 😴 | snoring. still sniffling. "goodnight, cruel world." |
| 18:00 | wakes up missing you 🥺💭 | sits and waits. no timeout. it will wait forever. |
| *you pat it* | reunion 🫶 | "i forgive you. i forgive you SO much." |
| +0 to 3 min | happy happy! 🥰 | bouncy victory laps, hearts, music notes |
| +3 to 6 min | snack + chatter 🎋 | eats bamboo while telling you random things you didn't ask about |
| +6 to 9 min | cozy & lovey 💞 | sits close, blushes, blows kisses |
| +9 min | back to normal | timer restarts. it remembers. |

<p align="center">
  <img src="docs/media/rollercoaster-1.gif" width="390" alt="the descent: happy, wants attention, tantrum, sad, crying, cried to sleep, misses you"/>
  <img src="docs/media/rollercoaster-2.gif" width="390" alt="the recovery: pat, reunion, joy, snack and chatter, cozy, back to normal"/>
</p>
<p align="center"><sub>left: the descent. right: the recovery arc (you finally showed up).</sub></p>

<details>
<summary><b>📔 PiaPia's diary</b> (found under the bamboo. we read it. sorry.)</summary>

> **dear diary,**
>
> **00:00** · human is here. life is perfect. bamboo is perfect. i am perfect. nothing could possibly go wrong.<br/>
> **03:00** · human is "working". said psst. said hiii. waved. was ignored. noted.<br/>
> **06:00** · threw a tantrum. a good one. stomping, steam, the works. human did not look up. unbelievable. i was *robbed*.<br/>
> **09:00** · sad now. practising my puppy eyes in the reflection of the terminal. they are very good. nobody is looking.<br/>
> **12:00** · crying. both eyes. this is going on the record.<br/>
> **15:00** · cried myself to sleep. dreamt of bamboo. and of being patted. mostly the patting.<br/>
> **18:00** · woke up. human still here. still not looking. i'll just... wait. i'm good at waiting. i'm a panda.<br/>
> **18:42** · HEAD PAT. HEAD PAT!!! i forgive everything. i forgive SO much.<br/>
> **18:43** · victory laps. hearts everywhere. i'm not even sorry.<br/>
> **21:42** · snack. told the human about my dream while chewing. they didn't ask. they needed to know.<br/>
> **24:42** · sitting very close to the human. not clingy. just... proximate.<br/>
> **27:42** · back to normal. clock restarted. i remember everything.
>
> *p.s. the wall started it.*

</details>

On top of the roller coaster sits a slower layer of **feelings**: joy, love, anger, sadness and fear. Things you do nudge them. Throwing it adds fear and sadness, patting adds love, squishing its window adds anger. The overall feeling is only re-decided **every 10 minutes**, so it doesn't flip-flop like a cheap mood ring. When it does change, PiaPia *thinks about it first* (a little 💭 cloud) and tells you why: "💭 still a bit mad about earlier, honestly. (you threw me)". Quick reactions are still instant; the resting face just drifts back to whatever it's actually feeling.

### things you can do to it (and what it does back)

| you | it |
|---|---|
| **rub / circle its head** → patting | <img src="docs/media/pet.gif" width="300" alt="hearts, love eyes, 'i'm not purring. pandas don't purr. *purrs*'"/> |
| **click it** five times → you've been warned | <img src="docs/media/boop-x5.gif" width="300" alt="boop, boop, boop tax, 'one more boop and i bite. softly. but with intent.'"/> |
| **circle the pointer round its belly** → it dances round and round, both paws up | <img src="docs/media/dance.gif" width="300" alt="dances in a little circle, back view on the far side, 'i'm a ballerina panda!'"/> |
| **click its feet** → a *happy* jump (jumping ≠ falling, as per the brief) | <img src="docs/media/jump.gif" width="300" alt="hup! boing!"/> |
| **double-click, then move slowly** → it follows you, holding your "hand" | <img src="docs/media/follow.gif" width="300" alt="lead the way, captain!"/> |
| **lift it and swing it round and round** → chakkar aana 😵‍💫 | <img src="docs/media/swing-chakkar.gif" width="300" alt="spiral eyes, stars, 'whoa... the room is going round and round...', plops down"/> |
| **throw it** → it tumbles, gets dizzy, then gets *hurt* | <img src="docs/media/throw.gif" width="300" alt="spins in the air, dizzy landing, 'w-why would you throw me...? *sniff*'"/> |

Also: hovering near it for a full minute gets you a hug request. Shaking your cursor at it gets you an eye roll. Dragging the window it's sitting on takes it for a ride ("wheee! faster!", "i'm the captain now."), and shaking that window makes it dizzy.

### panda things (it's a real panda, allegedly)

Each character behaves like its actual species, with the personality on top. Real pandas eat for most of the day, food-coma right after, waddle slowly, are clumsy, and love snow. So does PiaPia.

<p align="center">
  <img src="docs/media/eat.gif" width="300" alt="munching bamboo: 'bamboo. my one true love. sorry, you're second.'"/>
  <img src="docs/media/snore.gif" width="300" alt="snoring: Zzz on every breath, snot bubble grows on the exhale"/>
</p>
<p align="center">
  <img src="docs/media/walk.gif" width="560" alt="slow panda waddle"/>
</p>

Snoring is a real 3-second breath cycle: mouth opens on the inhale, the nose bubble inflates on the exhale, a "Zzz" floats up every breath, and an occasional "*snore~*". The nose bubble is strictly a sleeping thing. Crying pandas do not get a bubble. This was a bug report.

### physics, and windows that betray it

It has gravity, bounce, squash and stretch, and opinions about all of them. It stands on top of your windows, walks to the edges, and sometimes slips off. When it falls off an edge, it's *scared*. When it jumps, it's *happy*. These are different things.

| you | it |
|---|---|
| **lift it and set it down** on a window | <img src="docs/media/place-on-terminal.gif" width="330" alt="lifted off the floor ('ooo i can see my house from here'), set down on the terminal, sits there"/> |
| **drop it** onto a window from up high | <img src="docs/media/drop-on-terminal.gif" width="260" alt="falls, bounces, squashes onto the terminal: 'wasn't me.'"/> |
| **fling it across the screen** | <img src="docs/media/throw-screen.gif" width="330" alt="flies across the screen, bonks the wall ('the wall started it.'), tumbles, lands dizzy"/> |
| nothing. it **wanders off the edge** by itself | <img src="docs/media/edge-slip.gif" width="260" alt="walks to the window edge, wobbles, slips off: '*shaky* ...who moved the edge?!'"/> |

And when you resize the window it's sitting on:

| you | it |
|---|---|
| squeeze the window **fast** | panic sprint to stay on. "the floor is SHRINKING!" then "phew!" |
| squeeze it **slowly** | grumpy stomp, arms crossed. "hmph. make up your mind." |
| make it **taller** | gets carried up wide-eyed, then hops: "whoa, going up!" |
| make it **shorter** | hops down after it. "*plop*" |

<p align="center">
  <img src="docs/media/window-flee.gif" width="260" alt="fast squeeze: panic run"/>
  <img src="docs/media/window-grump.gif" width="260" alt="slow squeeze: grumpy stomp"/>
  <img src="docs/media/window-height.gif" width="260" alt="taller: carried up, boing. shorter: plop"/>
</p>

### terminal mode: it watches you work

While you're in a terminal, PiaPia sees your commands, their exit codes, and your prompts to Claude Code. It reacts accordingly: it laughs at your typos, gasps at danger, shames lazy commits, and throws tantrums when the same build fails three times in a row.

<p align="center">
  <img src="docs/media/terminal.gif" width="420" alt="laughs at 'sl', hides from 'rm -rf', gasps at a Monday force push, snarks at an all-caps prompt"/>
</p>

A small sample of its repertoire:

| you type | PiaPia |
|---|---|
| `sl` | "did you just keyboard-smash? iconic." |
| `rm -rf ...` | hides behind its paws, then peeks: "...did we survive?" |
| `git push --force` | "--force?! on a Monday?! *GASP*" (it checks what day it is) |
| `apt install ...` without sudo, then `sudo !!` | "'sudo !!' HAHAHA i KNEW it. every. single. time." |
| `git commit -m "fix"` | eye roll. "'fix'. that's it? the WHOLE message? future you is going to cry." |
| same build fails 3× | full tantrum, aimed at you |
| finally passes after failing | starstruck. "it compiled. i'll allow it." |
| `why is this STILL not working` (to Claude) | "'still not working.' wow. so specific. the robot's gonna LOVE that." |
| being rude to Claude | "HEY! be nice to the robot! it's trying its best! ...like me!" |

**Work mode.** While you're working in a terminal (or Claude is working for you), PiaPia waddles to the bottom-right corner, puts its specs on and opens its tiny laptop. Then it loops: types away for 3 minutes (keyboard hidden behind the screen, obviously), thinks for 1 (eyes up, paw on chin), nods for 1 ("mm. mm.", arms folded, totally following). While Claude is working, its paws never leave the keys. When you pause for 3 minutes, so does it: either some thinking and nodding, or a drink followed by bamboo. Start typing and it's straight back on the keyboard. Bamboo tea every 25 minutes, a mandatory stretch after an hour nonstop, and after 1 am it tells you to go to bed. Seven quiet minutes (and Claude idle too) and it gets its drink and some bamboo; come back and it blows you a kiss and gets right back to typing. It only ever knows *that* you typed, never *what*. Your commands still get reactions while it works (a gasp at a force push, a laugh at a typo, a proud face when Claude finishes), right there at the laptop.

If your terminal is open but you've been off doing something else for a few minutes, it keeps itself busy: 5 minutes sipping from its cup, 5 minutes of bamboo, two laps all the way across the screen, and then it comes to find you with puppy eyes and a blown kiss.

**Two modes** (right-click it): *work mode* keeps PiaPia in the bottom-right corner, doing all its stuff there; *casual mode* lets it roam, climb and hop around. It remembers which one you picked.

**The plan for the real app:** while you're in a terminal, an AI writes PiaPia's lines and moods on the spot, based on what it actually sees (commands, errors, prompts). Everywhere else on the desktop it sticks to its own hand-written lines. An instant hand-written reaction plays first, the AI line follows, and if the AI is slow or offline, the hand-written lines carry on alone. It's strictly opt-in: secret-looking commands (tokens, passwords, `export SECRET=...`, `.env`) are never sent, everything sent is logged locally, and there's a pause hotkey.

### speech etiquette

It doesn't talk over you. Speech changes **at most once a minute**, and it thinks (💭 . . .) before it speaks, unless you just did something to it:

| what happened | when it talks |
|---|---|
| you click, throw, lift, start patting, or the terminal does something | instantly |
| you keep patting / keep touching | next line after a minute |
| you hover near it | after a minute of hovering |
| its own thoughts, moods, feelings | at most once a minute, thought-bubble first |

### 29 faces, all readable at a glance

<p align="center"><img src="docs/media/faces.png" width="760" alt="neutral, smug, innocent, eyeroll, sideeye, bleh, wink, giggle, love, shocked, annoyed, hmph, puppy, sleepy, asleep, dizzy, royal, proud, confused, starstruck, debugging, gloomy, content, cry, sniffle, kiss, missyou, laugh, pleading"/></p>

Yes, there's an eye roll. Yes, it has white eye-whites now. The first version had dark eyes on dark patches, and nobody could tell if it was judging them. (It was.)

### roadmap

- [x] the panda: rig, 29 faces, behaviours, physics, mood roller coaster, feelings, terminal reactions (browser preview)
- [x] the desktop app in **Godot 4**, part 1: transparent click-through overlay, same art as the prototype, physics, booping, patting, lifting, throwing, chakkar, everyday panda life
- [x] desktop app part 2: mood roller coaster, feelings, belly dance, follow mode, real windows (GNOME bridge, Windows helper), terminal mode (bash / zsh / fish / PowerShell + Claude Code hooks)
- [ ] a tested Windows `.exe`, a Linux AppImage
- [ ] KDE / Sway / Hyprland window bridges
- [ ] the AI brain for terminal mode
- [ ] water reminder: every 45 min, 9am to 11pm, goal 8 glasses. delivered with puppy eyes.
- [x] part 3: the diaper, sideways walks (droopy when sad, swaying with its eyes closed after a pat), work mode, climbing and hopping between windows, standing on auto-hiding taskbars, battery panic, a hello wave
- [ ] a tiny water bottle
- [ ] seasons: snowfall that piles up on idle windows and can be swept off with the cursor
- [ ] seasonal wardrobe for every character: winter shawls, scarves, and whatever summer calls for
- [ ] more characters, each acting like its real species: a **snowy white owl** and a **grey husky**

### repo tour

```
app/                   the desktop app (Godot 4)
  scripts/main.gd      the overlay: transparent, always on top, clicks pass through everything but the panda
  scripts/panda.gd     physics + behaviour brain
  scripts/rig.gd       the body: sprites, faces, blinking, eyelids, eyes that follow you
  scripts/mood.gd      the mood roller coaster + feelings
  scripts/terminal.gd  terminal mode reactions
  scripts/sense.gd     where your windows and cursor are (read-only)
  art/rig/             body parts as sprites (generated, don't hand-edit)
  data/                faces + every line it says (generated from the prototype)
integrations/          GNOME bridge extension, shell + Claude Code hooks, installers
prototype/index.html   the browser prototype: rig, faces, physics, moods, terminal brain (one file, no build)
tools/rig/             exports the prototype's art and lines into the app
tools/media/           records the GIFs in this README, frame by frame, deterministically
docs/media/            everything you see above
```

The prototype is the single source of truth for the art and the lines. Change it there, run the exporter, and the app picks it up.

## System requirements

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


## How to run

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
   - **right-click it** for a menu: feed, nap, dance, fast mood preview, quit
   - `-- --fast` runs the mood roller coaster in seconds instead of 3-minute steps; `-- --debug` shows its state and mood under it

3. **Let it see your windows and your terminal** (optional, once)
   ```bash
   integrations/install.sh            # Linux: GNOME bridge + shell hook + Claude Code hooks
   integrations/install.sh --shell    # ...or pick: --gnome, --shell, --claude  (--remove undoes everything)
   ```
   On Windows: `powershell -ExecutionPolicy Bypass -File integrations\install.ps1` (window riding works there without extra setup).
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

**Troubleshooting**
- *"Chrome did not start"*: point it at your browser, e.g. `CHROME=chromium node tools/media/capture.mjs`.
- *`ffmpeg: not found`*: install ffmpeg (see System requirements).
- *The app window shows a black background instead of being see-through*: your compositor isn't compositing X11 windows (rare on GNOME/KDE). Try `-- --windowed`.
- *It never sits on your windows (Linux)*: the GNOME bridge isn't running. Check `gnome-extensions info piapia-bridge@piapia.github.io`, and log out and back in after installing it.
- *After updating PiaPia, it never goes into work mode or gets covered by your auto-hiding dock (Linux)*: the bridge got new features. Run `integrations/install.sh --gnome` again, then log out and back in.
- *It ignores your terminal*: open a new terminal after installing the hook, and make sure PiaPia is running (the hook stays silent otherwise).
- *The panda is under the control panel* (prototype): drag it out. It doesn't mind. (It minds a little.)
- *It's crying and you don't know why*: you ignored it. Pat its head. Think about what you've done.
