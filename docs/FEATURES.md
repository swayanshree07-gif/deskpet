# Using PiaPia

Everything you can do with PiaPia, and what it does back. Setup is in [SETUP.md](SETUP.md).

**Contents**
1. [Starting, quitting, bringing it back](#1-starting-quitting-bringing-it-back)
2. [Keyboard shortcuts and the menu](#2-keyboard-shortcuts-and-the-menu)
3. [Work mode and casual mode](#3-work-mode-and-casual-mode)
4. [With your mouse](#4-with-your-mouse)
5. [With your windows](#5-with-your-windows)
6. [While you work in a terminal](#6-while-you-work-in-a-terminal)
7. [Looking after it](#7-looking-after-it)
8. [Privacy](#8-privacy)

---

## 1. Starting, quitting, bringing it back

| you | PiaPia |
|---|---|
| start it (first time, after a reboot, or with **Ctrl+Alt+P**) | drops onto your screen, waves hello, blows you a kiss, then gets to work if a terminal is open |
| log in to your computer | starts by itself (once the helpers are installed) |
| right-click it → *Quit PiaPia*, or **Ctrl+Alt+Q** | leaves |
| press **Ctrl+Alt+P**, or open *PiaPia* from your app menu | comes back. If it's already on screen, nothing happens: there's only ever one PiaPia |

<p align="center"><img src="media/hello.gif" width="320" alt="waves hello"/></p>

---

## 2. Keyboard shortcuts and the menu

These work from anywhere once the helpers are installed ([SETUP.md](SETUP.md), step 3):

| keys | does |
|---|---|
| **Ctrl+Alt+P** | bring PiaPia back after you quit it |
| **Ctrl+Alt+B** | feed bamboo: it eats, then stops on its own |
| **Ctrl+Alt+N** | nap time: it sleeps until you press it again (wake up). Nothing else wakes it |
| **Ctrl+Alt+R** | dance: a short routine of spins and twirls |
| **Ctrl+Alt+W** | work mode |
| **Ctrl+Alt+C** | casual mode |
| **Ctrl+Alt+F** | fast mood preview: its moods change in seconds instead of minutes. Press again to go back |
| **Ctrl+Alt+Q** | quit |

**Right-click PiaPia** for the same options in a menu. *Nap time* turns into *Wake up* while it's asleep.

---

## 3. Work mode and casual mode

Switch from the menu or with **Ctrl+Alt+W** / **Ctrl+Alt+C**. PiaPia always starts in casual mode.

| | work mode | casual mode |
|---|---|---|
| where it stays | in one spot: the bottom-right corner, or wherever you put it | anywhere: it wanders around |
| to give it a spot | pick it up and put it down anywhere. That's its spot from then on (remembered after a restart) | – |
| climbs and hops between your windows | no | yes |
| works when you're in a terminal | yes, right where it is | yes, after moving to the bottom-right corner |
| dances | spins on the spot | spins and twirls around |

In work mode it only leaves its spot to come and sit under your pointer when it wants your attention, then goes back.

---

## 4. With your mouse

| do this | PiaPia |
|---|---|
| rub or circle its head | gets patted, and sometimes blows you a kiss |
| circle the pointer round its belly | dances round and round, paws up |
| click its feet | jumps |
| click it | boop. Five quick clicks and it gets cheeky |
| press, drag | picks up and carries it |
| drag and let go while moving | throws it (it has weight: it doesn't fly as far as your hand moved) |
| hold it and swing it round and round | gets dizzy |
| double-click it, then move slowly | it holds your "hand" and follows your pointer. Click anywhere to let go |
| keep your pointer near it for a minute | asks for a hug |
| come back after being away | blows you a kiss |

<p align="center">
  <img src="media/pet.gif" width="250" alt="patting"/>
  <img src="media/kiss.gif" width="250" alt="a pat, then a kiss"/>
  <img src="media/dance.gif" width="250" alt="circling its belly"/>
</p>
<p align="center">
  <img src="media/jump.gif" width="230" alt="clicking its feet"/>
  <img src="media/boop-x5.gif" width="250" alt="five boops"/>
  <img src="media/follow.gif" width="330" alt="following the pointer"/>
</p>
<p align="center">
  <img src="media/throw.gif" width="330" alt="throwing it"/>
  <img src="media/throw-screen.gif" width="330" alt="throwing it across the screen"/>
  <img src="media/swing-chakkar.gif" width="270" alt="swinging it round"/>
</p>

It never leaves the screen: throw it at the side and it bounces back.

---

## 5. With your windows

PiaPia stands on your real windows and on your taskbar or dock (including one that hides until you point at it). It never moves, resizes or closes your windows.

| do this | PiaPia |
|---|---|
| put it down on a window | sits on that window |
| drop it from above a window | lands on it |
| drag the window it's sitting on | rides along |
| shake that window | gets dizzy |
| make the window narrower quickly | runs to stay on |
| make it narrower slowly | stomps along with it |
| make the window taller / shorter | gets carried up / hops down after it |
| close or minimise the window | falls to the next thing below |
| leave it alone near other windows (casual mode) | walks along, hops from window to window, climbs onto higher ones, and drops off an edge when there's nowhere to hop |

<p align="center">
  <img src="media/place-on-terminal.gif" width="330" alt="put down on a window"/>
  <img src="media/drop-on-terminal.gif" width="220" alt="dropped onto a window"/>
  <img src="media/hop.gif" width="330" alt="hopping between windows"/>
</p>
<p align="center">
  <img src="media/window-flee.gif" width="250" alt="window narrowed quickly"/>
  <img src="media/window-grump.gif" width="250" alt="window narrowed slowly"/>
  <img src="media/window-height.gif" width="240" alt="window made taller, then shorter"/>
  <img src="media/edge-slip.gif" width="260" alt="walking off an edge"/>
</p>

---

## 6. While you work in a terminal

Needs the terminal helpers ([SETUP.md](SETUP.md), step 3). Every terminal and every Claude Code session counts.

| do this | PiaPia |
|---|---|
| start typing in any terminal, or send Claude Code a prompt | stops what it's doing straight away, puts its specs on and works on its little laptop |
| keep working | it loops: types for 3 minutes, thinks for 1, nods along for 1 |
| let Claude Code work | types the whole time Claude is working |
| bring your pointer close while it works | stops typing and watches your pointer |
| run commands | reacts to them at the laptop: typos, failing and passing builds, `rm -rf`, force pushes, lazy commit messages, forgetting `sudo`, opening `vim`, and more |
| send Claude Code a prompt | reacts to it too: ALL CAPS, very long prompts, rude ones, polite ones |
| stop typing for 3 minutes | takes a break too: thinks and nods, or has a drink and some bamboo |
| stay away for 7 minutes (Claude idle too) | has its drink, then bamboo |
| start typing again | goes straight back to the keyboard |
| leave the terminal | stops working about a second later |
| work for 25 minutes / an hour nonstop | has a cup of bamboo tea / makes you both stretch |
| keep working after 1 am | tells you to go to bed (with the real time) |
| keep a terminal open while you do something else | keeps busy: 5 minutes drinking, 5 minutes eating, two laps across the screen, then comes to sit under your pointer |

<p align="center">
  <img src="media/work.gif" width="330" alt="typing, thinking, nodding, watching the pointer"/>
  <img src="media/terminal.gif" width="330" alt="reacting to commands"/>
</p>

It only ever knows *that* you're typing, never *what*, except for the commands and prompts the terminal helpers show it.

---

## 7. Looking after it

| do this | PiaPia |
|---|---|
| play with it, pat it, work next to it | stays happy |
| ignore it for a while | gets lonely, and it shows: every 3 minutes it gets a little sadder, until it falls asleep and then waits for you |
| pat its head after that | forgives you, celebrates, has a snack and stays close for a while |
| treat it gently or roughly over time | its mood over the next while follows how you've treated it |
| feed it (**Ctrl+Alt+B**) | eats |
| let your laptop battery drop to 20% | shows a blinking red battery with your live battery level over its head |
| plug in the charger | celebrates |

<p align="center">
  <img src="media/eat.gif" width="250" alt="eating"/>
  <img src="media/snore.gif" width="230" alt="napping"/>
  <img src="media/battery.gif" width="250" alt="low battery, then plugged in"/>
</p>
<p align="center">
  <img src="media/walk-sad.gif" width="270" alt="sad walk"/>
  <img src="media/walk.gif" width="270" alt="normal walk"/>
  <img src="media/walk-happy.gif" width="270" alt="happy walk"/>
</p>

---

## 8. Privacy

- Everything stays on your computer. The helpers write to a local file that only PiaPia reads, and it deletes what it read straight away.
- Anything that looks like a password, token or key is replaced with `[hidden]` before it's written.
- Outside the terminal helpers, it only knows *that* you typed, never *what*.
- It never moves, resizes, focuses or closes your windows, and never moves your pointer.
