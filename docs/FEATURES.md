# Everything PiaPia does

The whole panda, in detail: its character, both modes, every action and animation, every emotion and all 29 faces. The short version is in the [README](../README.md); setup is in [SETUP.md](SETUP.md).

**Contents**
1. [Who PiaPia is](#1-who-piapia-is)
2. [A day with PiaPia](#2-a-day-with-piapia)
3. [The two modes](#3-the-two-modes)
4. [Shortcuts and the menu](#4-shortcuts-and-the-menu)
5. [Things you can do to it](#5-things-you-can-do-to-it)
6. [Everyday panda life](#6-everyday-panda-life)
7. [Working with you](#7-working-with-you)
8. [Terminal reactions](#8-terminal-reactions)
9. [Emotions: the mood roller coaster and feelings](#9-emotions-the-mood-roller-coaster-and-feelings)
10. [Physics, windows and getting around](#10-physics-windows-and-getting-around)
11. [Little rituals: kisses, battery, tea, bedtime](#11-little-rituals-kisses-battery-tea-bedtime)
12. [How it talks](#12-how-it-talks)
13. [All 29 faces](#13-all-29-faces)
14. [Every animation, at a glance](#14-every-animation-at-a-glance)
15. [Privacy](#15-privacy)
16. [Roadmap](#16-roadmap) · [Repo tour](#17-repo-tour)

---

## 1. Who PiaPia is

A baby panda in a diaper and a red bow tie who thinks it runs your desktop. **85% mischievous troublemaker, 15% royal gentleman**, and completely dependent on you emotionally. It teases you constantly and never insults you.

| stat | value | what it means in practice |
|---|---|---|
| 🐞 Debugging | **100**/100 | reads your failing builds and has opinions about them |
| 🧘 Patience | **100**/100 | waits for you forever when it misses you. not forever when you ignore it (3 minutes) |
| 🌪️ Chaos | **100**/100 | purely visual. it never moves, closes or focuses your real windows, and never touches your cursor |
| 🦉 Wisdom | **100**/100 | reminds you about water, stretching and sleep |
| 🗯️ Snark | **200**/100 | not a typo |

**The look.** Round, black and white, eyes with white eye-whites so you can always tell what it's thinking (it's usually judging). It turns sideways to walk, and the walk shows how it feels: a slow droopy waddle when it's sad, a regular little waddle normally, and after a pat a happy sway with its eyes closed and music notes, like it's listening to a song. Specs go on when it works. It's 170 px tall, so it sits next to your work without covering it.

**Its eyes follow your pointer** all the time, except while it's nodding along (eyes closed) or thinking (eyes up and to the right, unless your pointer comes close, then it looks at you).

**First start ever:** it drops in, waves both paws, winks, and introduces itself: *"hiii! i'm PiaPia 🐼 i live here now. you can't stop me."*

---

## 2. A day with PiaPia

What a normal day looks like, start to finish:

| when | what you do | what PiaPia does |
|---|---|---|
| morning | start your computer | drops onto the taskbar, looks around, maybe waves |
| | nothing yet | wanders, munches bamboo, naps, does a little ballet spin, plots something ("hehe. you'll see.") |
| | open a terminal and start typing | drops everything *instantly*, scurries to its spot, specs on, laptop open, types along with you |
| | send Claude Code a prompt | types the whole time Claude is working, paws never leave the keys |
| | `git push --force` | gasps at the laptop: "--force?! on a Monday?! *GASP*" |
| | stop typing for 3 minutes | takes a break too: thinks and nods, or gets its cup and then bamboo |
| | start typing again | straight back on the keyboard |
| | bring the pointer near it | stops typing, keeps its working face, watches your pointer |
| lunch | walk away for a while | after 7 quiet minutes: its drink, then bamboo, then a think-and-nod |
| | come back | blows you a kiss, gets back to work |
| afternoon | terminal open, but you're in a browser | keeps busy: 5 min sipping, 5 min bamboo, two laps across the screen, then sits right under your pointer asking for attention, and blows a kiss |
| | ignore it completely | the roller coaster: wants attention → tantrum → sad → crying → cries itself to sleep → wakes up missing you |
| | pat its head | reunion: forgives you SO much, victory laps, snack + chatter, cozy and lovey |
| evening | battery drops to 20% | a blinking red battery over its head and a little panic |
| | plug in | happy charging dance |
| night | still working after 1 am | tells you to go to bed |
| | right-click → Nap time (or Ctrl+Alt+N) | sleeps until *you* wake it up. nothing else will |

---

## 3. The two modes

Pick one from the menu (right-click it) or with **Ctrl+Alt+W** / **Ctrl+Alt+C**. Every time PiaPia starts (a fresh install, a reboot, opening the laptop) it's in **casual mode**; switch to work mode whenever you want. Your work-mode spot is remembered.

### Work mode: it stays put

For when you want it next to you, not all over your screen.

- **Where it lives:** the bottom-right corner, until you pick a spot. Pick it up and put it down anywhere, and that's its spot from then on, remembered across restarts. Put it on a window and it stays on that window.
- **It never wanders off.** Everything happens right there: working, drinking, eating, thinking, nodding, napping, yawning, ballet spins (no traveling twirls), mischief and royal moments.
- **The one exception:** when it really needs your attention, it walks over and sits under your pointer to beg, then goes back to its spot.
- You can still pick it up, throw it, drop it, and take it for a walk (double-click). Wherever you leave it becomes its new spot.

### Casual mode: it roams

- Wanders the screen, climbs onto windows, hops from window to window, rides windows you drag, slips off edges.
- Does laps across the screen when it's bored.
- **Still sits down to work whenever you're at a terminal**, happy, grumpy or lonely. When work starts it scurries over to its spot in the bottom-right corner and opens the laptop.

| | work mode | casual mode |
|---|---|---|
| walks around by itself | no | yes |
| climbs and hops between windows | no | yes |
| works when you're in a terminal | yes, right where it is | yes, after scurrying to the corner |
| dances | spins on the spot (ballet) | ballet *and* traveling twirls |
| asks for attention | walks to your pointer, then back home | walks to your pointer |
| laps across the screen | no | yes |

---

## 4. Shortcuts and the menu

Once installed (`integrations/install.sh` on Linux; built in on Windows), these work from anywhere, no clicking needed:

| keys | does |
|---|---|
| **Ctrl+Alt+F** | feed bamboo: it eats, then stops on its own |
| **Ctrl+Alt+N** | nap time. press again to wake it up. it does *not* wake up on its own: not for food, not for work, not for you poking it |
| **Ctrl+Alt+B** | a dance: a 4-move routine of twirls and ballet spins (ballet only in work mode) |
| **Ctrl+Alt+W** | work mode |
| **Ctrl+Alt+C** | casual mode |
| **Ctrl+Alt+P** | fast mood preview: the 3-minute mood steps become seconds (press again to go back) |
| **Ctrl+Alt+Q** | quit PiaPia |

The same options are in its right-click menu, with the shortcut shown next to each. "Nap time" turns into "Wake up" while it's sleeping.

---

## 5. Things you can do to it

| you | it |
|---|---|
| **rub / circle its head** → patting | <img src="media/pet.gif" width="300" alt="hearts, love eyes, 'i'm not purring. pandas don't purr. *purrs*'"/> |
| **click it** five times → you've been warned | <img src="media/boop-x5.gif" width="300" alt="boop, boop, boop tax, 'one more boop and i bite. softly. but with intent.'"/> |
| **circle the pointer round its belly** → it dances round and round, both paws up | <img src="media/dance.gif" width="300" alt="dances in a little circle, back view on the far side, 'i'm a ballerina panda!'"/> |
| **click its feet** → a *happy* jump (jumping ≠ falling, as per the brief) | <img src="media/jump.gif" width="300" alt="hup! boing!"/> |
| **double-click, then move slowly** → it follows you, holding your "hand" | <img src="media/follow.gif" width="300" alt="lead the way, captain!"/> |
| **lift it and swing it round and round** → chakkar aana 😵‍💫 | <img src="media/swing-chakkar.gif" width="300" alt="spiral eyes, stars, 'whoa... the room is going round and round...', plops down"/> |
| **throw it** → it tumbles, gets dizzy, then gets *hurt* | <img src="media/throw.gif" width="300" alt="spins in the air, dizzy landing, 'w-why would you throw me...? *sniff*'"/> |

Also: hovering near it for a full minute gets you a hug request. Shaking your cursor at it gets you an eye roll. Dragging the window it's sitting on takes it for a ride ("wheee! faster!", "i'm the captain now."), and shaking that window makes it dizzy.

More things it notices:

| you | it |
|---|---|
| click it 5 times fast | attitude ("boop tax"). 7 times: a tantrum |
| rub its head (pat) | hearts, love eyes. sometimes a kiss after. a pat also ends any sulk or sadness |
| keep your pointer near it for a full minute | asks for a hug: "hug? hug. HUG." |
| shake your pointer at it | eye roll |
| pick it up and hold it | dangles, comments on the view ("ooo i can see my house from here"), complains if you hold on too long |
| let go while moving | it flies with real weight: a chubby panda doesn't fly as far as your hand moved |
| swing it in circles while holding | *chakkar aana*: spiral eyes, stars, wobbles when it lands |
| throw it hard | tumbles, gets dizzy, then hurt: "w-why would you throw me...? *sniff*". throwing it adds fear and sadness to its feelings |
| double-click, then move slowly | it holds your "hand" and follows you; click to let go |
| drag the window it's sitting on | goes for a ride: "wheee! faster!", "i'm the captain now." shake the window and it gets dizzy |

---

## 6. Everyday panda life

When nothing in particular is going on, it lives like a real panda: eating for much of the day, napping right after, waddling slowly, clumsy, sometimes regal. What it picks depends on how it feels:

| feeling | mostly does |
|---|---|
| happy / lovey | walks (the happy sway), eats, sits, dances and ballet spins, naps a little, mischief, rarely a royal moment |
| normal | walks, eats, sits, naps, the odd dance, mischief, rarely royal |
| grumpy | sits, stomps around, eats, naps |
| sad / scared | sits, eats, sleeps, droopy walks |

Each character behaves like its actual species, with the personality on top. Real pandas eat for most of the day, food-coma right after, waddle slowly, are clumsy, and love snow. So does PiaPia.

<p align="center">
  <img src="media/eat.gif" width="300" alt="munching bamboo: 'bamboo. my one true love. sorry, you're second.'"/>
  <img src="media/snore.gif" width="300" alt="snoring: Zzz on every breath, snot bubble grows on the exhale"/>
</p>
<p align="center">
  <img src="media/walk.gif" width="560" alt="slow panda waddle"/>
</p>

Snoring is a real 3-second breath cycle: mouth opens on the inhale, the nose bubble inflates on the exhale, a "Zzz" floats up every breath, and an occasional "*snore~*". The nose bubble is strictly a sleeping thing. Crying pandas do not get a bubble. This was a bug report.

| behaviour | what you see |
|---|---|
| **walk** | turns sideways and waddles; droopy when sad, swaying with eyes closed when happy |
| **eat** | sits, munches bamboo: "bamboo. my one true love. sorry, you're second." |
| **sleep** | a real 3-second breath: mouth opens on the inhale, nose bubble grows on the exhale, a Zzz every breath |
| **yawn** | big yawn, usually before a nap |
| **idle** | sits, blinks, watches your pointer, mutters something that fits its mood |
| **mischief** | sly grin, plotting: "i have a plan. it's bad. i love it." |
| **royal** | the 15% gentleman: straight back, monocle energy: "Good day to you." "Hydration is a gentleman's duty." |
| **ballet** | a happy spin on the spot, arms up |
| **twirl** | dances round and round in a little circle, both paws up (casual mode) |
| **sulk / hmph** | arms crossed, turned away: "i'm ignoring you. loudly." |

---

## 7. Working with you

The moment you start working in **any** terminal, or **any** Claude Code session is working for you, PiaPia drops what it's doing (even a meal, even a sulk), puts on its specs and opens its tiny laptop. It switches fast on purpose, so you can see it's following you: it checks four times a second, scurries when it needs to move, and leaves the laptop about a second after you leave the terminal.

### the work loop

| phase | how long | what you see |
|---|---|---|
| **typing** | 3 min | paws on the keyboard, which you can't see because the laptop screen faces you |
| **thinking** | 1 min | stops typing, paw on chin, eyes up and to the right: "hmm..." |
| **nodding** | 1 min | eyes closed, arms folded, two slow nods: "mm, mm." "yes. yes. ...yes." |
| repeat | | |

While **Claude is working**, it only types: no thinking, no nodding, no breaks. Every Claude session counts, so with two going it keeps typing until both are done.

### what changes it

| what happens | PiaPia |
|---|---|
| your pointer comes close | stops typing, same working face, eyes on your pointer |
| a command finishes / fails / something dangerous | reacts right there at the laptop with a face and a line, then keeps working |
| Claude finishes | proud face: "your robot's done! go look! *taps screen*" |
| 3 min without typing (Claude idle) | **break**: either thinks and nods, or a drink followed by bamboo |
| 7 quiet minutes (Claude idle) | drink time: its cup, then bamboo, then thinking and nodding |
| you start typing again | straight back on the keyboard, instantly |
| you come back after 2+ min away (or 5+ min idle) | blows you a kiss, then back to typing |
| every 25 min of work | bamboo tea: "bamboo tea break. you drink water. that's the deal." |
| an hour nonstop | a mandatory stretch: "one hour nonstop?! stretch. now. both of us." |
| after 1 am | "it's 1:12. go to sleep. i'm yawning FOR you." |

### terminal open, but you're elsewhere

If a terminal is open but you've been doing something else for 3 minutes, it keeps itself busy:

1. **5 minutes** sipping from its cup
2. **5 minutes** of bamboo
3. **two laps** all the way across the screen (casual mode)
4. comes and sits **right under your pointer**, following it if you move, with puppy eyes: "psst. hey. hiiii." and if that doesn't work, it blows you a kiss

It only ever knows *that* you typed, never *what* (outside the terminal hooks below).

---

## 8. Terminal reactions

With the shell hook and Claude Code hooks installed, it sees your commands, their exit codes and your prompts to Claude Code. All its lines are hand-written; no AI involved.

While you're in a terminal, PiaPia sees your commands, their exit codes, and your prompts to Claude Code. It reacts accordingly: it laughs at your typos, gasps at danger, shames lazy commits, and throws tantrums when the same build fails three times in a row.

<p align="center">
  <img src="media/terminal.gif" width="420" alt="laughs at 'sl', hides from 'rm -rf', gasps at a Monday force push, snarks at an all-caps prompt"/>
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

The full list of what it recognises:

| category | triggers |
|---|---|
| **builds** | `cargo`, `make`, `cmake`, `colcon`, `gcc`, `clang`, `python`, `pytest`, `npm/pnpm/yarn run/test`, `go`, `ros2 run`, `dotnet`: soft first failure, annoyed second, tantrum at the third, starstruck when it finally passes |
| **typos** | commands that don't exist ("that's not a command, that's a sneeze") |
| **danger** | `rm -rf`, `chmod 777`, killing things: hides behind its paws, peeks after |
| **git** | force push (checks the day of the week), lazy commit messages, `git status` on repeat |
| **deploying on a Friday** | "DEPLOY?! ON A FRIDAY?! ...i'm not coming to the funeral." |
| **sudo** | "permission denied. the computer said no. and honestly? valid." then laughs when you type `sudo !!` |
| **vim** | "you opened vim. see you never. *waves goodbye*" |
| **segfaults** | "core dumped! like my patience. HAHA." |
| **`clear`, `exit`, Ctrl+C, `ls` on repeat, `npm install`** | a comment each |
| **late night** | notices the time |
| **Claude prompts** | ALL CAPS ("INSIDE VOICE!"), very long prompts ("that's not a prompt, that's a memoir."), "why", "fix it", rudeness ("HEY! be nice to the robot!"), good manners, and when the robot finishes or fails |
| **too many complaints** | its own tantrum about your tantrums |

---

## 9. Emotions: the mood roller coaster and feelings

PiaPia has two layers of emotion: a fast **roller coaster** that tracks whether you're paying attention, and slow **feelings** that build up from how you treat it.

### the roller coaster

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
  <img src="media/rollercoaster-1.gif" width="390" alt="the descent: happy, wants attention, tantrum, sad, crying, cried to sleep, misses you"/>
  <img src="media/rollercoaster-2.gif" width="390" alt="the recovery: pat, reunion, joy, snack and chatter, cozy, back to normal"/>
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

While it's working with you, or busy with its snack routine, it doesn't get lonely. Working together resets the clock.

### feelings

Underneath sit five feelings: **joy, love, anger, sadness and fear**. What you do nudges them:

| you | feeling |
|---|---|
| pat, hug, play, come back | love, joy |
| throw it, ignore it | sadness, fear |
| squeeze its window, boop it too much | anger |

Its overall feeling is only re-decided **every 10 minutes**, so it doesn't flip-flop. When it changes, it thinks first (a 💭 cloud) and tells you why: *"💭 still a bit mad about earlier, honestly. (you threw me)"*. The feeling sets its resting face, how it walks, what it chooses to do, and what it mutters:

| feeling | resting face | idle lines |
|---|---|---|
| lovey | love / content | "*happy sigh* i like it here. with you." · "*hums a little song* ♪" |
| happy | smug / giggle | the usual teasing |
| grumpy | hmph / annoyed | "hmph. don't look at me." · "*glares at your cursor*" |
| sad | gloomy / puppy | "*sniff* ...it's fine." · "*stares at the floor*" |
| scared | shocked / sideeye | "was that noise you? ...it was you, right?" · "i'm not scared. you're scared." |
| calm | neutral / content | "*breathes in bamboo-ly*" · "just vibing. calmly." |

Quick reactions (a boop, a throw, a gasp at your terminal) are always instant; afterwards the face drifts back to the real feeling.

---

## 10. Physics, windows and getting around

It has gravity, bounce, squash and stretch, and opinions about all of them. It stands on top of your windows, walks to the edges, and sometimes slips off. When it falls off an edge, it's *scared*. When it jumps, it's *happy*. These are different things.

| you | it |
|---|---|
| **lift it and set it down** on a window | <img src="media/place-on-terminal.gif" width="330" alt="lifted off the floor ('ooo i can see my house from here'), set down on the terminal, sits there"/> |
| **drop it** onto a window from up high | <img src="media/drop-on-terminal.gif" width="260" alt="falls, bounces, squashes onto the terminal: 'wasn't me.'"/> |
| **fling it across the screen** | <img src="media/throw-screen.gif" width="330" alt="flies across the screen, bonks the wall ('the wall started it.'), tumbles, lands dizzy"/> |
| nothing. it **wanders off the edge** by itself | <img src="media/edge-slip.gif" width="260" alt="walks to the window edge, wobbles, slips off: '*shaky* ...who moved the edge?!'"/> |

And when you resize the window it's sitting on:

| you | it |
|---|---|
| squeeze the window **fast** | panic sprint to stay on. "the floor is SHRINKING!" then "phew!" |
| squeeze it **slowly** | grumpy stomp, arms crossed. "hmph. make up your mind." |
| make it **taller** | gets carried up wide-eyed, then hops: "whoa, going up!" |
| make it **shorter** | hops down after it. "*plop*" |

<p align="center">
  <img src="media/window-flee.gif" width="260" alt="fast squeeze: panic run"/>
  <img src="media/window-grump.gif" width="260" alt="slow squeeze: grumpy stomp"/>
  <img src="media/window-height.gif" width="260" alt="taller: carried up, boing. shorter: plop"/>
</p>

### hopping and climbing (casual mode)

- It stands on your real windows and on the taskbar or dock. When an auto-hiding taskbar slides up, it stands on top of it.
- Walking along a window and it reaches the edge: if there's another window within reach (up to 260 px higher, across a gap, lower down, or overlapping), it **hops** across. *"hup!" "up we go~"*
- Mid-walk, if a higher window is just ahead, it climbs up onto it.
- Only when there's nowhere to hop does it teeter at the edge and drop off, scared: *"oh no—"*, *"tell my bamboo i lov—"*
- When it's sad it doesn't bother hopping. It just drops.

---

## 11. Little rituals: kisses, battery, tea, bedtime

| ritual | when | what |
|---|---|---|
| **kiss** 💋 | after a head pat (about half the time) | kiss face, a heart: "mwah! 💕" |
| | you come back (terminal after 2+ min, computer after 5+ idle min) | a welcome-back kiss |
| | it asked for attention and you didn't respond | blows one anyway: "one kiss. limited edition." |
| **low battery** 🔋 | 20% and unplugged | blinking red battery over its head: "20% battery. i'm scared. hold me. and a charger." |
| **charging** ⚡ | you plug in | a happy dance: "⚡ juice! sweet sweet juice!" |
| **tea** 🍵 | every 25 min of work | sips bamboo tea, reminds you to drink water |
| **stretch** 🙆 | an hour of nonstop work | stretches, paws up: "up, paws up. you too. i'm watching." |
| **bedtime** 🌙 | after 1 am | "1:12. even the bamboo is asleep. close the laptop." |
| **hello** 👋 | very first start | double wave, wink, introduction |

---

## 12. How it talks

It doesn't talk over you. Speech changes **at most once a minute**, and it thinks (💭 . . .) before it speaks, unless you just did something to it:

| what happened | when it talks |
|---|---|
| you click, throw, lift, start patting, or the terminal does something | instantly |
| you keep patting / keep touching | next line after a minute |
| you hover near it | after a minute of hovering |
| its own thoughts, moods, feelings | at most once a minute, thought-bubble first |

The lines always match the moment: a lonely panda doesn't chirp happily, a grumpy one doesn't hum, and its battery panic starts only after its face has changed.

---

## 13. All 29 faces

<p align="center"><img src="media/faces.png" width="760" alt="neutral, smug, innocent, eyeroll, sideeye, bleh, wink, giggle, love, shocked, annoyed, hmph, puppy, sleepy, asleep, dizzy, royal, proud, confused, starstruck, debugging, gloomy, content, cry, sniffle, kiss, missyou, laugh, pleading"/></p>

| face | when you see it |
|---|---|
| **neutral** | resting, nothing going on |
| **smug** | it did something. or is about to |
| **innocent** | right after mischief. it wasn't it |
| **eyeroll** | lazy commit messages, shaking your pointer at it |
| **sideeye** | suspicious of what you're doing |
| **bleh** | tongue out, teasing |
| **wink** | the hello wave, flirting with trouble |
| **giggle** | something you did was funny (to it) |
| **love** | head pats, cozy time |
| **shocked** | `rm -rf`, force pushes, falling |
| **annoyed** | too many boops, failing builds |
| **hmph** | sulking, tantrums, squeezed windows |
| **puppy** | sad, wants attention |
| **sleepy** | yawning, before a nap |
| **asleep** | napping, snoring, nose bubble |
| **dizzy** | after chakkar or a hard throw |
| **royal** | the 15% gentleman |
| **proud** | your build passed, Claude finished |
| **confused** | commands that make no sense |
| **starstruck** | it finally compiled |
| **debugging** | specs on, working |
| **gloomy** | sad, rainy-cloud mood |
| **content** | calm, happy, eating |
| **cry** | both tear streams, full flow |
| **sniffle** | after crying, after being thrown |
| **kiss** | kisses |
| **missyou** | woke up missing you |
| **laugh** | `sudo !!`, segfaults, typos |
| **pleading** | begging for attention under your pointer |

---

## 14. Every animation, at a glance

| group | animations |
|---|---|
| **everyday** | idle, walk (sad / normal / happy sway), eat, sleep, yawn, mischief, royal, face reactions |
| **dancing** | ballet spin, twirl (round and round, paws up), the 4-move dance routine |
| **working** | work (typing / thinking / nodding / watching your pointer), drink, tea, stretch |
| **attention** | attention (comes to your pointer), kiss, hug, reunion, joy (victory laps), cozy |
| **the descent** | annoyed, tantrum, hmph, sulk, sad, cry, sleep (cried to sleep), missing you |
| **touch** | pet, boop, jump, held, lead (follows you), chakkar, dizzy, hurt |
| **physics** | fall, land, edge (teetering), climb / hop, flee (window shrinking fast), grump (shrinking slowly), riding |
| **terminal** | gasp, hide (behind its paws), laugh, eyeroll, proud, starstruck |
| **rituals** | hello wave, low battery, charged, patrol (laps) |

---

## 15. Privacy

- Everything stays on your computer. The hooks write to a local file that only PiaPia reads, and delete events as soon as they're read.
- Anything that looks like a password, token or key is replaced with `[hidden]` before it's even written.
- Outside the terminal hooks, it only knows *that* you typed (idle time), never *what*.
- It never moves, resizes, focuses or closes your windows, and never moves your cursor.

---

## 16. Roadmap

- [x] the panda: rig, 29 faces, behaviours, physics, mood roller coaster, feelings, terminal reactions (browser preview)
- [x] the desktop app in **Godot 4**, part 1: transparent click-through overlay, same art as the prototype, physics, booping, patting, lifting, throwing, chakkar, everyday panda life
- [x] desktop app part 2: mood roller coaster, feelings, belly dance, follow mode, real windows (GNOME bridge, Windows helper), terminal mode (bash / zsh / fish / PowerShell + Claude Code hooks)
- [ ] a tested Windows `.exe`, a Linux AppImage
- [ ] KDE / Sway / Hyprland window bridges
- [ ] the AI brain for terminal mode
- [ ] water reminder: every 45 min, 9am to 11pm, goal 8 glasses. delivered with puppy eyes.
- [x] part 3: the diaper, sideways walks (droopy when sad, swaying with its eyes closed after a pat), work mode, climbing and hopping between windows, standing on auto-hiding taskbars, battery panic, a hello wave, kisses, work/casual modes, menu shortcut keys
- [ ] a tiny water bottle
- [ ] seasons: snowfall that piles up on idle windows and can be swept off with the cursor
- [ ] seasonal wardrobe for every character: winter shawls, scarves, and whatever summer calls for
- [ ] more characters, each acting like its real species: a **snowy white owl** and a **grey husky**

## 17. Repo tour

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
docs/                  FEATURES.md (this), SETUP.md, media/
```

The prototype is the single source of truth for the art and the lines. Change it there, run the exporter, and the app picks it up.
