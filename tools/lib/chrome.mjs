// Tiny headless-Chrome driver over the DevTools protocol (Node 22+, no dependencies).
// Used by tools/media/capture.mjs (README GIFs) and tools/rig/export_rig.mjs (Godot sprites).
import { spawn } from "node:child_process";
import { mkdtempSync, rmSync } from "node:fs";
import { tmpdir } from "node:os";
import { join } from "node:path";

export const sleep = ms => new Promise(r => setTimeout(r, ms));

export async function openChrome({ width = 1200, height = 760, scale = 1, transparent = false } = {}) {
  const port = 9300 + Math.floor(Math.random() * 500);
  const profile = mkdtempSync(join(tmpdir(), "piapia-chrome-"));
  const proc = spawn(process.env.CHROME || "google-chrome", ["--headless=new", "--disable-gpu", "--hide-scrollbars",
    `--remote-debugging-port=${port}`, `--user-data-dir=${profile}`, `--window-size=${width},${height}`, "about:blank"], { stdio: "ignore" });

  let url = null;
  for (let i = 0; i < 50 && !url; i++) {
    try { const list = await (await fetch(`http://127.0.0.1:${port}/json/list`)).json();
          url = list.find(t => t.type === "page")?.webSocketDebuggerUrl; } catch {}
    if (!url) await sleep(200);
  }
  if (!url) { proc.kill(); throw new Error("Chrome did not start (set CHROME=/path/to/chrome)"); }

  const ws = new WebSocket(url);
  await new Promise(r => ws.addEventListener("open", r, { once: true }));
  let id = 0; const waiting = new Map(), events = [];
  ws.addEventListener("message", m => { const d = JSON.parse(m.data);
    if (d.id && waiting.has(d.id)) { waiting.get(d.id)(d); waiting.delete(d.id); } else if (d.method) events.push(d.method); });
  const cdp = (method, params = {}) => new Promise((res, rej) => { const i = ++id;
    waiting.set(i, d => d.error ? rej(new Error(method + ": " + d.error.message)) : res(d.result)); ws.send(JSON.stringify({ id: i, method, params })); });

  await cdp("Page.enable");
  await cdp("Emulation.setDeviceMetricsOverride", { width, height, deviceScaleFactor: scale, mobile: false });
  if (transparent) await cdp("Emulation.setDefaultBackgroundColorOverride", { color: { r: 0, g: 0, b: 0, a: 0 } });

  const js = async expr => { const r = await cdp("Runtime.evaluate", { expression: expr, returnByValue: true, awaitPromise: true });
    if (r.exceptionDetails) throw new Error(r.exceptionDetails.exception?.description || r.exceptionDetails.text); return r.result.value; };
  const load = async pageUrl => { events.length = 0; await cdp("Page.navigate", { url: pageUrl });
    for (let i = 0; i < 100 && !events.includes("Page.loadEventFired"); i++) await sleep(50); await sleep(150); };
  const shot = async clip => Buffer.from((await cdp("Page.captureScreenshot", { format: "png", clip: { ...clip, scale: 1 } })).data, "base64");
  const close = async () => { ws.close(); proc.kill(); await sleep(300); rmSync(profile, { recursive: true, force: true }); };
  return { cdp, js, load, shot, close };
}
