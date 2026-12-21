#!/usr/bin/env node
// Exports PiaPia's art and data from the prototype (the single source of truth) into the Godot app:
//   app/art/rig/*.png   one transparent sprite per rig part, rendered at 2x, trimmed
//   app/art/rig/rig.json  where each sprite sits, in the prototype's SVG units (viewBox 0 0 400 420)
//   app/data/face.json    expressions, brow presets, mouths, eye kinds
//   app/data/lines.json   everything PiaPia says
//
//   node tools/rig/export_rig.mjs
//
// Needs: Node 22+, Google Chrome / Chromium, python3 + Pillow.
import { execFileSync } from "node:child_process";
import { mkdtempSync, mkdirSync, writeFileSync, rmSync } from "node:fs";
import { tmpdir } from "node:os";
import { join, dirname } from "node:path";
import { fileURLToPath } from "node:url";
import { openChrome } from "../lib/chrome.mjs";

const here = dirname(fileURLToPath(import.meta.url));
const PAGE = "file://" + join(here, "../../prototype/index.html");
const APP = join(here, "../../app");
const SCALE = 2;
const OX = 100, OY = 60;                      // where the 400x420 svg sits on the page (css px)

const SIDES = ["L", "R"];
const MOUTHS = ["w", "smirk", "open", "o", "gasp", "pout", "flat", "wobble", "squiggle", "whistle", "yawn", "bleh", "kiss", "wail", "chomp"];
const FX = ["vein", "excl", "q", "sweat", "tear", "gloom", "steam", "streams", "sparkle"];

// [sprite name, css selectors, optional setup JS run before the shot]
const PARTS = [
  ["shadow", "#shadow"], ["body", "#body"], ["legL", "#legL"], ["legR", "#legR"],
  ["earL", "#earL"], ["earR", "#earR"], ["head", "#headOutline, #headFill"],
  ["head_puff", "#headOutline, #headFill", `cheeks.forEach(c => { const l = +c.getAttribute("cx") < 200; c.setAttribute("rx", 56); c.setAttribute("cx", l ? 101.2 : 298.8); })`],
  ["patches", "#head > ellipse.ff[transform]"],
  ["muzzle", '#head > ellipse.ff[cx="200"], #head > path.ff, #head > ellipse.ff[cx="195"]'],
  ["blush", "#blush"], ["glasses", "#glasses"], ["monocle", "#monocle"],
  ["tie", "#tie"], ["bamboo", "#bamboo"], ["armL", "#armL"], ["armR", "#armR"],
  ["star", "#stars > path:first-child", `parts.stars.style.display = ""; parts.stars.firstElementChild.setAttribute("transform", "translate(200 210)")`],
  ...FX.map(k => ["fx_" + k, "#fx-" + k]),
  ...MOUTHS.map(m => ["mouth_" + m, `[data-m="${m}"]`]),
  ...SIDES.flatMap(s => [
    ["eye_sclera_" + s, `#eye${s} .e-open > circle`],
    ["eye_pupil_" + s, `#eye${s} .pupil`, `document.querySelector("#eye${s} .xhl").setAttribute("r", 2)`],
    ["eye_pupilsp_" + s, `#eye${s} .pupil`, `document.querySelector("#eye${s} .xhl").setAttribute("r", 4.5)`],
    ["eye_pool_" + s, `#eye${s} .pool`],
    ...["happy", "closed", "squint", "heart", "star", "spiral"].map(k => [`eye_${k}_${s}`, `#eye${s} .e-${k}`]),
    ["eye_rollsc_" + s, `#eye${s} .e-roll > circle`], ["eye_rolliris_" + s, `#eye${s} .rolliris`],
    ["eye_shocksc_" + s, `#eye${s} .e-shock > circle`], ["eye_shockpupil_" + s, `#eye${s} .shockpupil`],
  ]),
];

const NEUTRAL = `
  document.head.insertAdjacentHTML("beforeend", "<style>#stage{background:none!important} html,body{background:transparent!important}" +
    "#panel,#bubble,.win,#taskbar,.p{display:none!important} #pia svg > :not(defs), #pia svg > :not(defs) *{visibility:hidden!important}" +
    "#pia svg .xon, #pia svg .xon *{visibility:visible!important}</style>");
  auto = false; go("face"); stDur = 9e9; setFace("neutral"); setSize(400);
  piaEl.style.left = "${OX}px"; piaEl.style.top = "${OY}px"; piaEl.style.transform = ""; svg.style.transform = "";
  for (const id of ["root", "legL", "legR", "armL", "armR", "head", "earL", "earR"]) parts[id].removeAttribute("transform");
  document.querySelectorAll(".pupil, .rolliris, .e-spiral, .e-heart, .e-star, .shockpupil, #fx-steam, #fx-sweat").forEach(e => e.removeAttribute("transform"));
  parts["fx-vein"].setAttribute("transform", "translate(296,124)");
  parts["fx-streams"].removeAttribute("stroke-dasharray"); parts["fx-streams"].removeAttribute("stroke-dashoffset");
  cheeks.forEach(c => { const l = +c.getAttribute("cx") < 200; c.setAttribute("rx", 50); c.setAttribute("cx", l ? 106 : 294); });
  parts.snot.setAttribute("r", 0); parts.bambooClipRect.setAttribute("y", "0"); parts.blush.style.opacity = 1;
  document.querySelectorAll(".lid, .lash").forEach(e => e.setAttribute("d", ""));
  window.__only = sel => {
    document.querySelectorAll(".xon").forEach(e => e.classList.remove("xon"));
    const els = [...svg.querySelectorAll(sel)]; if (!els.length) throw new Error("no match: " + sel);
    for (const el of els) { el.classList.add("xon"); for (let n = el; n && n !== svg; n = n.parentNode) if (n.style && n.style.display === "none") n.style.display = ""; }
  };`;

const raw = mkdtempSync(join(tmpdir(), "piapia-rig-"));
const chrome = await openChrome({ width: 700, height: 600, scale: SCALE, transparent: true });
try {
  await chrome.load(PAGE + "?state=idle&t=0.001");
  await chrome.js(NEUTRAL);
  const clip = { x: OX, y: OY, width: 400, height: 420 };
  const brows = await chrome.js("Object.keys(BROWS).filter(k => k !== 'none')");
  const all = [...PARTS, ...brows.map(b => ["brows_" + b, "#browL, #browR",
    `parts.browL.setAttribute("d", BROWS.${b}[0]); parts.browR.setAttribute("d", BROWS.${b}[1])`])];
  for (const [name, sel, setup] of all) {
    await chrome.js(`(() => { ${setup || ""}; __only(${JSON.stringify(sel)}); })()`);
    writeFileSync(join(raw, name + ".png"), await chrome.shot(clip));
  }
  // data: one source of truth for faces and lines
  mkdirSync(join(APP, "data"), { recursive: true });
  const face = await chrome.js(`({ expressions: EXPR, brows: Object.keys(BROWS), mouths: ${JSON.stringify(MOUTHS)}, eyes: EYE_KINDS, fx: FX })`);
  writeFileSync(join(APP, "data/face.json"), JSON.stringify(face, null, 1) + "\n");
  writeFileSync(join(APP, "data/lines.json"), JSON.stringify(await chrome.js("LINES"), null, 1) + "\n");
  console.log(`  ✓ ${all.length} sprites rendered, face.json + lines.json written`);
} finally { await chrome.close(); }

execFileSync("python3", [join(here, "trim.py"), raw, join(APP, "art/rig"), String(SCALE)], { stdio: "inherit" });
rmSync(raw, { recursive: true, force: true });
