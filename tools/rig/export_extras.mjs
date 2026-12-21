#!/usr/bin/env node
// Renders PiaPia's extra art (tools/rig/extras.mjs) into the Godot app:
//   app/art/extras/*.png + rig.json   one trimmed sprite per part, positions in SVG units (like app/art/rig/)
//
//   node tools/rig/export_extras.mjs
//
// Needs: Node 22+, Google Chrome / Chromium, python3 + Pillow.
import { execFileSync } from "node:child_process";
import { mkdtempSync, writeFileSync, rmSync } from "node:fs";
import { tmpdir } from "node:os";
import { join, dirname } from "node:path";
import { fileURLToPath } from "node:url";
import { openChrome } from "../lib/chrome.mjs";
import { DEFS, PARTS } from "./extras.mjs";

const here = dirname(fileURLToPath(import.meta.url));
const SCALE = 2;
const raw = mkdtempSync(join(tmpdir(), "piapia-extras-"));
const chrome = await openChrome({ width: 400, height: 420, scale: SCALE, transparent: true });
try {
  await chrome.load("about:blank");
  for (const [name, markup] of Object.entries(PARTS)) {
    await chrome.js(`document.documentElement.innerHTML = ${JSON.stringify(
      `<body style="margin:0;background:transparent"><svg width="400" height="420" viewBox="0 0 400 420" xmlns="http://www.w3.org/2000/svg"><defs>${DEFS}</defs>${markup}</svg></body>`)}`);
    await chrome.js("document.fonts.ready.then(() => true)");
    writeFileSync(join(raw, name + ".png"), await chrome.shot({ x: 0, y: 0, width: 400, height: 420 }));
  }
  console.log(`  ✓ ${Object.keys(PARTS).length} extra sprites rendered`);
} finally { await chrome.close(); }

execFileSync("python3", [join(here, "trim.py"), raw, join(here, "../../app/art/extras"), String(SCALE)], { stdio: "inherit" });
rmSync(raw, { recursive: true, force: true });
