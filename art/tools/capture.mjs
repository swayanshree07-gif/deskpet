#!/usr/bin/env node
// Records PiaPia's preview into GIFs/PNGs for the README.
// Drives headless Chrome over the DevTools protocol and steps the animation frame by frame,
// so every recording is deterministic (no screen recorder, no "it was laggy on my machine").
//
//   node art/tools/capture.mjs            # all scenes
//   node art/tools/capture.mjs dance jump # only these
//
// Needs: Node 22+ (built-in WebSocket), Google Chrome / Chromium, ffmpeg, python3 + Pillow (face sheet).
import { spawn, execFileSync } from "node:child_process";
import { mkdtempSync, mkdirSync, writeFileSync, rmSync } from "node:fs";
import { tmpdir } from "node:os";
import { join, dirname } from "node:path";
import { fileURLToPath } from "node:url";
import { SCENES, FACES } from "./scenes.mjs";

const here = dirname(fileURLToPath(import.meta.url));
const PAGE = "file://" + join(here, "../preview/index.html");
const OUT = process.env.PIAPIA_MEDIA_OUT || join(here, "../../docs/media");
const CHROME = process.env.CHROME || "google-chrome";
const PORT = 9300 + Math.floor(Math.random() * 500);
const VW = 1200, VH = 760;
mkdirSync(OUT, { recursive: true });

const profile = mkdtempSync(join(tmpdir(), "piapia-cap-"));
const chrome = spawn(CHROME, ["--headless=new", "--disable-gpu", "--hide-scrollbars", `--remote-debugging-port=${PORT}`,
  `--user-data-dir=${profile}`, `--window-size=${VW},${VH}`, "about:blank"], { stdio: "ignore" });
const sleep = ms => new Promise(r => setTimeout(r, ms));

async function connect() {
  for (let i = 0; i < 50; i++) {
    try { const list = await (await fetch(`http://127.0.0.1:${PORT}/json/list`)).json();
          const page = list.find(t => t.type === "page"); if (page) return page.webSocketDebuggerUrl; } catch {}
    await sleep(200);
  }
  throw new Error("Chrome did not start (set CHROME=/path/to/chrome)");
}
const ws = new WebSocket(await connect());
await new Promise(r => ws.addEventListener("open", r, { once: true }));
let id = 0; const waiting = new Map(), events = [];
ws.addEventListener("message", m => { const d = JSON.parse(m.data);
  if (d.id && waiting.has(d.id)) { waiting.get(d.id)(d); waiting.delete(d.id); } else if (d.method) events.push(d.method); });
const cdp = (method, params = {}) => new Promise((res, rej) => { const i = ++id;
  waiting.set(i, d => d.error ? rej(new Error(method + ": " + d.error.message)) : res(d.result)); ws.send(JSON.stringify({ id: i, method, params })); });
const js = async expr => { const r = await cdp("Runtime.evaluate", { expression: expr, returnByValue: true, awaitPromise: true });
  if (r.exceptionDetails) throw new Error(r.exceptionDetails.exception?.description || r.exceptionDetails.text); return r.result.value; };

await cdp("Page.enable");
await cdp("Emulation.setDeviceMetricsOverride", { width: VW, height: VH, deviceScaleFactor: 1, mobile: false });

// helpers injected into the page for every scene
const PRELUDE = `
  document.head.insertAdjacentHTML("beforeend", "<style>#panel{display:none!important} .rz:hover{background:none}" +
    "#cap{position:fixed;z-index:60;font:700 17px/1.2 ui-rounded,system-ui,sans-serif;color:#5B3A55;background:#fff;padding:7px 14px;" +
    "border-radius:999px;box-shadow:0 3px 12px rgba(90,40,80,.18);white-space:nowrap;display:none}" +
    "#fakecur{position:fixed;z-index:70;width:22px;height:30px;pointer-events:none;display:none}</style>");
  document.body.insertAdjacentHTML("beforeend", '<div id="cap"></div><svg id="fakecur" viewBox="0 0 22 30"><path d="M2,2 L2,24 L8,18 L12,28 L16,26 L12,17 L20,17 Z" fill="#fff" stroke="#222" stroke-width="2" stroke-linejoin="round"/></svg>');
  forceSpeech = true; auto = false; setSize(230);
  window.__step = sec => { const n = Math.max(1, Math.round(sec * 60)); for (let i = 0; i < n; i++) { t += 1/60; st += 1/60; update(1/60); pose(1/60); } };
  window.__floor = x => { P.on = "floor"; P.x = x; P.y = floorY(); P.vx = P.vy = 0; };
  window.__win = (show = true) => { winEl.style.display = show ? "" : "none"; };
  window.__onWin = dx => { const w = winRect(); P.on = "win"; P.y = w.t; P.x = w.l + dx; P.vx = P.vy = 0; };
  window.__cur = (x, y) => { const c = document.getElementById("fakecur"); c.style.display = x == null ? "none" : "block"; c.style.left = x + "px"; c.style.top = y + "px"; };
  window.__ptr = (x, y, buttons = 0, el) => { __cur(x, y); (el || window).dispatchEvent(new PointerEvent("pointermove", { clientX: x, clientY: y, buttons, bubbles: true, pointerId: 1 })); };
  window.__cap = (txt, x, y) => { const c = document.getElementById("cap"); c.style.display = txt ? "block" : "none"; c.textContent = txt || ""; if (x != null) { c.style.left = x + "px"; c.style.top = y + "px"; } };
  window.__around = (cx, w, h, bottom = floorY() + 26) => ({ x: Math.round(cx - w / 2), y: Math.round(bottom - h), width: w, height: h });
  __win(false); __floor(600); go("idle"); stDur = 9e9; __step(.1);
`;

async function load() {
  events.length = 0;
  await cdp("Page.navigate", { url: PAGE + "?state=idle&t=0.001" });
  for (let i = 0; i < 100 && !events.includes("Page.loadEventFired"); i++) await sleep(50);
  await sleep(150);
  await js(PRELUDE);
}

async function record(sc) {
  await load();
  const clip = await js(`(() => { ${sc.setup || ""}; return ${sc.clip}; })()`);
  const fps = sc.fps || 12, dir = mkdtempSync(join(tmpdir(), "piapia-f-"));
  let next = Date.now();
  for (let f = 0; f < sc.frames; f++) {
    if (sc.perFrame) await js(`(f => { ${sc.perFrame} })(${f})`);
    await js(`__step(${1 / fps})`);
    next += 1000 / fps; const wait = next - Date.now(); if (wait > 0) await sleep(wait);   // keep CSS particles in real time
    const shot = await cdp("Page.captureScreenshot", { format: "png", clip: { ...clip, scale: 1 } });
    writeFileSync(join(dir, String(f).padStart(4, "0") + ".png"), Buffer.from(shot.data, "base64"));
  }
  const err = await js(`document.getElementById("state").dataset.err || ""`);
  if (err) console.warn(`  ! page error in ${sc.name}: ${err}`);
  if (sc.png) execFileSync("cp", [join(dir, String(sc.frames - 1).padStart(4, "0") + ".png"), join(OUT, sc.name + ".png")]);
  else {
    const w = Math.round(clip.width * (sc.scale || .75) / 2) * 2;
    execFileSync("ffmpeg", ["-y", "-loglevel", "error", "-framerate", String(fps), "-i", join(dir, "%04d.png"), "-vf",
      `scale=${w}:-2:flags=lanczos,split[a][b];[a]palettegen=max_colors=160:stats_mode=diff[p];[b][p]paletteuse=dither=bayer:bayer_scale=4:diff_mode=rectangle`,
      "-loop", "0", join(OUT, sc.name + ".gif")]);
  }
  rmSync(dir, { recursive: true, force: true });
  console.log("  ✓", sc.name + (sc.png ? ".png" : ".gif"));
}

async function faceSheet() {
  await load();
  const names = await js(`Object.keys(EXPR)`);
  const dir = mkdtempSync(join(tmpdir(), "piapia-faces-"));
  for (const n of names) {
    const clip = await js(`(() => { setSize(200); __floor(600); setFace(${JSON.stringify(n)}); go("face"); stDur = 9e9; bubble.classList.remove("on"); __step(.35);
      return { x: P.x - 105, y: P.y - FOOT - 8, width: 210, height: 200 }; })()`);
    const shot = await cdp("Page.captureScreenshot", { format: "png", clip: { ...clip, scale: 1 } });
    writeFileSync(join(dir, n + ".png"), Buffer.from(shot.data, "base64"));
  }
  execFileSync("python3", [join(here, "face_sheet.py"), dir, join(OUT, "faces.png"), ...names]);
  rmSync(dir, { recursive: true, force: true });
  console.log("  ✓ faces.png");
}

const only = process.argv.slice(2);
try {
  for (const sc of SCENES) if (!only.length || only.includes(sc.name)) await record(sc);
  if (!only.length || only.includes(FACES)) await faceSheet();
} finally { ws.close(); chrome.kill(); await sleep(300); rmSync(profile, { recursive: true, force: true }); }
