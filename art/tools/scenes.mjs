// Scenes recorded by capture.mjs. Each one: page setup (JS run once), clip (JS expression),
// frames, and optional perFrame JS (gets `f`, the frame number). Everything runs inside the preview page,
// so these use the preview's own functions (go, say, setFace, startWalk, runCommand, ...).
export const FACES = "faces";

// timeline helper: [frame, caption, code] — runs code and sets the caption when frame f arrives
const timeline = segs => `window.__segs = [${segs.map(([f, cap, code]) => `[${f}, ${JSON.stringify(cap)}, () => { ${code} }]`).join(",")}];`;
const runTimeline = `const s = __segs.find(x => x[0] === f); if (s) { __cap(s[1], __C.x + 14, __C.y + 12); s[2](); }`;   // caption in the top corner, above the speech bubble
const hold = `stDur = 99;`;

export const SCENES = [
  { name: "hero", frames: 1, png: true,
    setup: `setSize(300); __floor(600); setFace("smug"); go("face"); stDur = 99; __step(.4); window.__C = __around(600, 380, 360)`, clip: "__C" },

  { name: "hello", frames: 40,
    setup: `__floor(600); go("boop"); setFace("giggle"); say("hi. i'm PiaPia. i live here now. you can't stop me.", 3200); window.__C = __around(600, 460, 400)`, clip: "__C" },

  { name: "walk", frames: 60,
    setup: `__floor(400); startWalk(780); window.__C = __around(590, 700, 330)`, clip: "__C" },

  { name: "eat", frames: 60,
    setup: `__floor(600); go("eat"); ${hold} say("bamboo. my one true love. sorry, you're second.", 3600); window.__C = __around(600, 460, 400)`, clip: "__C" },

  { name: "snore", frames: 75,
    setup: `__floor(600); go("sleep"); ${hold} window.__C = __around(600, 420, 340)`, clip: "__C" },

  { name: "pet", frames: 48,
    setup: `__floor(600); go("pet"); ${hold} say("i'm not purring. pandas don't purr. *purrs*", 3600); window.__C = __around(600, 460, 400)`, clip: "__C",
    perFrame: `__cur(P.x + Math.sin(f * .7) * 45, P.y - H * .78 + Math.cos(f * .7) * 12); if (f % 20 === 0) { go("pet"); stDur = 99; }` },

  { name: "boop-x5", frames: 48,
    setup: `__floor(600); window.__C = __around(600, 480, 400)`, clip: "__C",
    perFrame: `__cur(P.x + 10, P.y - H * .45); if ([3, 8, 13, 18, 23].includes(f)) click({ y: P.y - H * .45 });` },

  { name: "dance", frames: 62,           // circling the pointer round its belly (real input, real detector)
    setup: `__floor(600); window.__C = __around(600, 560, 400)`, clip: "__C",
    perFrame: `if (f < 15) { const a = f / 12 * Math.PI * 2; __ptr(P.x + Math.cos(a) * 75, P.y - H * .22 + Math.sin(a) * 55); } else if (f === 15) __cur(P.x + 230, P.y - 40);` },

  { name: "jump", frames: 44,
    setup: `__floor(600); window.__C = __around(600, 420, 420)`, clip: "__C",
    perFrame: `if (f === 3 || f === 25) { __cur(P.x + 4, P.y - 14); click({ y: P.y - 8 }); } if (f === 8 || f === 30) __cur(P.x + 150, P.y - 30);` },

  { name: "follow", frames: 66,          // double-click, then lead it slowly
    setup: `__floor(360); __ptr(360, floorY() - 140); startLead(); window.__C = __around(600, 700, 420)`, clip: "__C",
    perFrame: `__ptr(410 + f * 6, floorY() - 300 + Math.sin(f * .3) * 10);` },

  { name: "swing-chakkar", frames: 96,   // hold it, swing it round and round, put it down -> chakkar
    setup: `__floor(600); startHold({ clientX: 600, clientY: floorY() - 140 }); window.__C = __around(600, 620, 560)`, clip: "__C",
    perFrame: `if (f < 30) { const a = f / 12 * Math.PI * 2; __ptr(600 + Math.cos(a) * 110, floorY() - 260 + Math.sin(a) * 90, 1); }
               if (f === 30) { ptr.vx = ptr.vy = 0; release(); __cur(820, floorY() - 300); }` },

  { name: "throw", frames: 110,          // a spinning throw: tumble -> chakkar -> "why would you throw me"
    setup: `__floor(260); P.on = null; P.y = floorY() - 300; P.thrown = "hard"; P.vx = 430; P.vy = -650; P.spin = 1150; P.rotTotal = 0;
            setFace("shocked"); say("thrown", 1400); go("fall"); window.__C = __around(520, 760, 600)`, clip: "__C" },

  { name: "edge-slip", frames: 54,
    setup: `__win(); winEl.style.left = "40%"; winEl.style.top = "48%"; __step(.02); const w = winRect(); __onWin(w.r - w.l - 75);
            P.flip = 1; P.mustSlip = true; startWalk(w.r + 40); window.__C = { x: Math.round(w.r - 330), y: Math.round(w.t - 300), width: 560, height: Math.round(floorY() + 26 - (w.t - 300)) }`, clip: "__C" },

  { name: "window-flee", frames: 44,     // window squeezed FAST -> panic run
    setup: `__win(); winEl.style.left = "34%"; winEl.style.top = "50%"; winEl.style.width = "420px"; __step(.02); const w = winRect(); __onWin(w.r - w.l - 70);
            rz = { kind: "r" }; window.__w0 = 420; window.__C = { x: Math.round(w.l - 30), y: Math.round(w.t - 300), width: 500, height: 520 }`, clip: "__C",
    perFrame: `if (f >= 4 && f < 10) { winEl.style.width = (__w0 - (f - 3) * 40) + "px"; } if (f === 22) rz = null;` },

  { name: "window-grump", frames: 72,    // window squeezed slowly -> grumpy stomp
    setup: `__win(); winEl.style.left = "34%"; winEl.style.top = "50%"; winEl.style.width = "420px"; __step(.02); const w = winRect(); __onWin(w.r - w.l - 70);
            rz = { kind: "r" }; window.__C = { x: Math.round(w.l - 30), y: Math.round(w.t - 300), width: 500, height: 520 }`, clip: "__C",
    perFrame: `if (f >= 4 && f < 50) winEl.style.width = (420 - (f - 3) * 5) + "px"; if (f === 56) rz = null;` },

  { name: "terminal", frames: 170,       // it watches your terminal
    setup: `__win(); winEl.style.left = "33%"; winEl.style.top = "50%"; winEl.style.width = "440px"; __step(.02); const w = winRect(); __onWin(300);
            window.__C = { x: Math.round(w.l - 40), y: Math.round(w.t - 290), width: 540, height: 560 }`, clip: "__C",
    perFrame: `if (f === 4) runCommand("sl"); if (f === 46) runCommand("rm -rf ~/thesis"); if (f === 90) runCommand("git push --force");
               if (f === 130) { $("#modeBtn").click(); runPrompt("why is this STILL not working"); }` },

  { name: "window-height", frames: 78,   // terminal gets taller (top moves up) -> boing; shorter -> hop down
    setup: `__win(); winEl.style.left = "38%"; winEl.style.top = "56%"; __step(.02); const w = winRect(); __onWin(190); rz = { kind: "t" };
            window.__ph = $("#term").offsetHeight; window.__t0 = winEl.offsetTop;
            window.__C = { x: Math.round(w.l - 120), y: Math.round(w.t - 420), width: 620, height: Math.round(innerHeight - (w.t - 420)) }`, clip: "__C",
    perFrame: `const set = d => { $("#term").style.height = (__ph + d) + "px"; winEl.style.top = (__t0 - d) + "px"; };
               if (f >= 4 && f < 14) set((f - 3) * 12); if (f >= 44 && f < 54) set(120 - (f - 43) * 12); if (f === 70) rz = null;` },

  { name: "place-on-terminal", frames: 66, // lift it off the floor and set it down gently on the terminal
    setup: `__win(); winEl.style.left = "50%"; winEl.style.top = "52%"; __step(.02); const w = winRect(); __floor(w.l - 160);
            window.__W = w; window.__C = { x: Math.round(w.l - 300), y: Math.round(w.t - 330), width: 720, height: Math.round(innerHeight - (w.t - 330)) }`, clip: "__C",
    perFrame: `const gx = P.x, gy0 = floorY() - H * .6;
               if (f < 6) __cur(gx + 120 - f * 20, gy0 - 40 + f * 7);
               if (f === 6) { __cur(P.x, P.y - H * .6); startHold({ clientX: P.x, clientY: P.y - H * .6 }); window.__s = { x: P.x, y: P.y - H * .6 }; }
               if (f > 6 && f <= 34) { const k = (f - 6) / 28, e = k * k * (3 - 2 * k), tx = (__W.l + __W.r) / 2, ty = __W.t - 20 - H * .6;
                 __ptr(__s.x + (tx - __s.x) * e, __s.y + (ty - __s.y) * e - Math.sin(k * Math.PI) * 120, 1); }
               if (f === 36) { ptr.vx = ptr.vy = 0; release(); } if (f === 40) __cur(__W.r + 60, __W.t - 160);` },

  { name: "drop-on-terminal", frames: 60, // dropped from high up onto the terminal: bounce, squash, regain dignity
    setup: `__win(); winEl.style.left = "38%"; winEl.style.top = "56%"; __step(.02); const w = winRect();
            P.on = null; P.x = (w.l + w.r) / 2; P.y = w.t - 330; P.vx = P.vy = 0; P.thrown = false; setFace("shocked"); say("held", 1500); go("fall");
            window.__C = { x: Math.round(w.l - 80), y: Math.round(w.t - 500), width: 540, height: Math.round(innerHeight - (w.t - 500)) }`, clip: "__C" },

  { name: "throw-screen", frames: 120, fps: 12, scale: .55, // a real flick across the whole screen: wall bonk, tumble, landing
    setup: `__win(); __floor(230); window.__C = { x: 0, y: 0, width: innerWidth, height: innerHeight }`, clip: "__C",
    perFrame: `if (f < 4) __cur(P.x + 60 - f * 15, P.y - H * .55);
               if (f === 4) { startHold({ clientX: P.x, clientY: P.y - H * .55 }); window.__s = { x: P.x, y: P.y - H * .55 }; }
               if (f > 4 && f <= 9) __ptr(__s.x + (f - 4) * 170, __s.y - (f - 4) * 55, 1);
               if (f === 10) release(); if (f === 12) __cur(1100, 120);` },

  { name: "rollercoaster-1", frames: 214, fps: 10, scale: .7,
    setup: `__floor(600); ptr.x = 600; window.__C = __around(600, 560, 500, innerHeight); ${timeline([
      [0, "0 min · happy 💕", `go("idle"); setFace("content", { blush: 1 }); ${hold} say("i'm so happy. nothing could possibly go wrong.", 2600)`],
      [22, "3 min ignored · wants attention 👋", `mood.stage = 1; go("attention"); walkTarget = P.x; ${hold}`],
      [52, "6 min · tantrum 😤", `mood.stage = 2; go("tantrum"); ${hold}`],
      [90, "9 min · sad 🥺", `mood.stage = 3; go("sad"); ${hold}`],
      [122, "12 min · crying 😭", `mood.stage = 4; go("cry"); ${hold}`],
      [158, "15 min · cried itself to sleep 😴", `setPhase("cryNap"); go("sleep"); ${hold} setFace("asleep", { fx: ["tear"] }); say("cryAsleep", 3000)`],
      [188, "18 min · wakes up missing you 🥺💭", `setPhase("missing"); go("missing"); ${hold} say("missing", 3000)`],
    ])}`, clip: "__C", perFrame: runTimeline },

  { name: "rollercoaster-2", frames: 176, fps: 10, scale: .7,
    setup: `__floor(600); ptr.x = 600; setPhase("missing"); rndTarget = () => 600 + (Math.random() < .5 ? -120 : 120); window.__C = __around(600, 560, 500, innerHeight); ${timeline([
      [0, "18 min · misses you 🥺💭", `go("missing"); ${hold}`],
      [14, "you finally pat it 🫶", `attend(); ${hold}`],
      [50, "happy happy! 🥰", `setPhase("joy"); go("joy"); walkTarget = P.x + 60; ${hold}`],
      [84, "+3 min · snack + chatter 🎋", `setPhase("snack"); go("eat"); ${hold}`],
      [120, "+6 min · cozy & lovey 💞", `setPhase("cozy"); go("cozy"); ${hold}`],
      [150, "+9 min · back to normal (for now)", `mood.phase = null; say("love", 2600); go("kiss"); ${hold}`],
    ])}`, clip: "__C",
    perFrame: runTimeline + ` if (f >= 8 && f < 50) __cur(P.x + Math.sin(f * .7) * 45, P.y - H * .8 + Math.cos(f * .7) * 12); if (f === 50) __cur(null);` },
];
