// PiaPia's extra art: the diaper, the side view (walking) and the work-mode props.
// Same coordinates as the prototype's panda (viewBox 0 0 400 420, feet at y = 400), so every sprite
// lands where it is drawn here. Rendered into app/art/extras/ by tools/rig/export_extras.mjs.

export const DEFS = `
  <radialGradient id="pawG" cx="50%" cy="40%" r="60%"><stop offset="0%" stop-color="#3C3842"/><stop offset="100%" stop-color="#2A2730"/></radialGradient>
  <radialGradient id="sH" gradientUnits="userSpaceOnUse" cx="238" cy="155" r="130"><stop offset="72%" stop-color="#FFF7EC"/><stop offset="100%" stop-color="#F2E4D2"/></radialGradient>
  <radialGradient id="sB" gradientUnits="userSpaceOnUse" cx="195" cy="300" r="100"><stop offset="60%" stop-color="#FFF7EC"/><stop offset="100%" stop-color="#F2E4D2"/></radialGradient>
  <radialGradient id="sI" cx="50%" cy="65%" r="60%"><stop offset="0%" stop-color="#E0A066"/><stop offset="55%" stop-color="#8A5233"/><stop offset="100%" stop-color="#3E2418"/></radialGradient>`;

const LAPTOP_LID = `<rect x="130" y="342" width="140" height="52" rx="9" fill="#D9DDE4" stroke="#4A3A42" stroke-width="4.5"/>
  <rect x="120" y="391" width="160" height="10" rx="5" fill="#BFC5CF" stroke="#4A3A42" stroke-width="3.5"/>
  <g transform="translate(200 369) scale(.72)"><path d="M0,14 Q-18,-4 -4,-16 Q0,-6 0,14Z M0,14 Q18,-4 4,-16 Q0,-6 0,14Z" fill="#8ED17A" stroke="#4E9A45" stroke-width="2.5"/></g>`;

export const PARTS = {
  // ---------------------------------------------------------------- front view
  diaper: `<path d="M118,346 Q200,366 282,346 Q288,376 258,392 Q200,406 142,392 Q112,376 118,346Z" fill="#EAF5FF" stroke="#4A3A42" stroke-width="4.5" stroke-linejoin="round"/>
    <path d="M124,353 Q200,372 276,353" fill="none" stroke="#fff" stroke-width="6" stroke-linecap="round"/>
    <path d="M124,353 Q200,372 276,353" fill="none" stroke="#9FD3F5" stroke-width="2.2" stroke-dasharray="2 6" stroke-linecap="round"/>
    <rect x="118" y="354" width="20" height="15" rx="5" fill="#9FD3F5" stroke="#5FB4E8" stroke-width="2.2"/>
    <rect x="262" y="354" width="20" height="15" rx="5" fill="#9FD3F5" stroke="#5FB4E8" stroke-width="2.2"/>
    <path d="M200,374 q-6,-7 -10,-2 q-3,5 10,11 q13,-6 10,-11 q-4,-5 -10,2Z" fill="#FF9FB2"/>`,
  laptop: LAPTOP_LID,
  type_lines: `<g fill="none" stroke="#8E7CC3" stroke-width="4" stroke-linecap="round"><path d="M112,350 l-14,-6 M110,366 l-16,0 M288,350 l14,-6 M290,366 l16,0"/></g>`,
  arm_chin: `<ellipse cx="170" cy="282" rx="21" ry="40" transform="rotate(48 170 282)" fill="url(#pawG)"/>
    <ellipse cx="196" cy="268" rx="13" ry="11" fill="#2E2B33"/><ellipse cx="197" cy="270" rx="6" ry="5" fill="#F6B8C4"/>`,
  think_bubble: `<g fill="#fff" stroke="#CFC6DA" stroke-width="3"><circle cx="318" cy="98" r="7"/><circle cx="338" cy="74" r="11"/><ellipse cx="366" cy="42" rx="26" ry="20"/></g>
    <text x="356" y="54" font-size="28" font-weight="900" fill="#8E7CC3" font-family="Nunito,Ubuntu,sans-serif">?</text>`,
  arms_folded: `<ellipse cx="166" cy="300" rx="20" ry="52" transform="rotate(78 166 300)" fill="url(#pawG)"/>
    <ellipse cx="234" cy="306" rx="20" ry="52" transform="rotate(-78 234 306)" fill="url(#pawG)"/>
    <ellipse cx="128" cy="304" rx="8" ry="6.5" fill="#F6B8C4"/><ellipse cx="272" cy="298" rx="8" ry="6.5" fill="#F6B8C4"/>`,
  arm_tea: `<ellipse cx="258" cy="292" rx="22" ry="38" transform="rotate(-40 258 292)" fill="url(#pawG)"/>
    <g transform="translate(236 252)"><rect x="-20" y="-6" width="40" height="44" rx="10" fill="#8ED17A" stroke="#4E9A45" stroke-width="3"/>
    <path d="M20,4 q16,0 16,14 q0,14 -16,14" fill="none" stroke="#4E9A45" stroke-width="5"/><rect x="-20" y="8" width="40" height="5" fill="#4E9A45"/>
    <ellipse cx="22" cy="20" rx="10" ry="9" fill="#2E2B33"/></g>`,
  tea_steam: `<g fill="none" stroke="#CFC6DA" stroke-width="4" stroke-linecap="round"><path d="M262,248 q-4,-5 0,-10 q4,-5 0,-10"/><path d="M274,252 q-4,-5 0,-10"/></g>`,
  arms_stretch: `<ellipse cx="74" cy="214" rx="23" ry="64" transform="rotate(-50 74 214)" fill="url(#pawG)"/>
    <ellipse cx="326" cy="214" rx="23" ry="64" transform="rotate(50 326 214)" fill="url(#pawG)"/>
    <ellipse cx="30" cy="176" rx="9" ry="7" transform="rotate(-50 30 176)" fill="#F6B8C4"/><ellipse cx="370" cy="176" rx="9" ry="7" transform="rotate(50 370 176)" fill="#F6B8C4"/>`,
  stretch_lines: `<g fill="none" stroke="#8E7CC3" stroke-width="5" stroke-linecap="round"><path d="M40,60 q10,-12 20,0 q10,12 20,0"/><path d="M320,60 q10,-12 20,0 q10,12 20,0"/></g>`,
  battery_low: `<g transform="translate(300 30)"><rect x="0" y="0" width="74" height="38" rx="9" fill="#fff" stroke="#4A3A42" stroke-width="5"/>
    <rect x="74" y="11" width="9" height="16" rx="3" fill="#4A3A42"/><rect x="8" y="8" width="14" height="22" rx="4" fill="#FF5A6E"/></g>
    <text x="340" y="112" font-size="46" font-weight="900" fill="#FF5A6E" stroke="#fff" stroke-width="5" paint-order="stroke" font-family="Nunito,Ubuntu,sans-serif">!</text>`,
  battery_charge: `<g transform="translate(300 30)"><rect x="0" y="0" width="74" height="38" rx="9" fill="#fff" stroke="#4A3A42" stroke-width="5"/>
    <rect x="74" y="11" width="9" height="16" rx="3" fill="#4A3A42"/><rect x="8" y="8" width="14" height="22" rx="4" fill="#7BD389"/><rect x="25" y="8" width="14" height="22" rx="4" fill="#7BD389"/>
    <path d="M50,4 L40,21 L48,21 L44,35 L58,15 L50,15 L54,4Z" fill="#F2C14E" stroke="#C8922B" stroke-width="2" stroke-linejoin="round"/></g>`,

  // ---------------------------------------------------------------- side view (faces right; mirrored for left)
  side_legFar: `<ellipse cx="164" cy="390" rx="28" ry="17" fill="#211E26"/>`,
  side_armFar: `<ellipse cx="230" cy="322" rx="18" ry="32" fill="#211E26"/>`,
  side_body: `<ellipse cx="195" cy="314" rx="88" ry="68" fill="#4A3A42" stroke="#4A3A42" stroke-width="6"/>
    <ellipse cx="195" cy="314" rx="88" ry="68" fill="url(#sB)"/>
    <path d="M176,252 Q218,234 258,260 Q272,290 262,322 L238,322 Q228,292 204,278 Q184,268 176,252Z" fill="#2E2B33"/>
    <circle cx="108" cy="332" r="12" fill="#FFFDF9" stroke="#4A3A42" stroke-width="4"/>
    <path d="M110,344 Q176,356 244,364 Q248,378 230,386 Q186,394 134,390 Q100,384 102,364 Q103,350 110,344Z" fill="#EAF5FF" stroke="#4A3A42" stroke-width="4.5" stroke-linejoin="round"/>
    <path d="M114,351 Q178,362 238,369" fill="none" stroke="#fff" stroke-width="6" stroke-linecap="round"/>
    <path d="M114,351 Q178,362 238,369" fill="none" stroke="#9FD3F5" stroke-width="2.2" stroke-dasharray="2 6" stroke-linecap="round"/>
    <rect x="192" y="356" width="20" height="14" rx="5" transform="rotate(8 202 363)" fill="#9FD3F5" stroke="#5FB4E8" stroke-width="2.2"/>
    <path d="M128,370 q-6,-7 -10,-2 q-3,5 10,11 q13,-6 10,-11 q-4,-5 -10,2Z" fill="#FF9FB2"/>`,
  side_legNear: `<ellipse cx="224" cy="392" rx="30" ry="17" fill="url(#pawG)"/><g fill="#F6B8C4"><circle cx="247" cy="386" r="4"/><circle cx="251" cy="394" r="4"/></g>`,
  side_armNear: `<ellipse cx="250" cy="318" rx="20" ry="35" fill="url(#pawG)"/><ellipse cx="254" cy="347" rx="8" ry="6" fill="#F6B8C4"/>`,
  side_head: `<circle cx="246" cy="80" r="28" fill="#2E2B33"/>
    <circle cx="176" cy="92" r="32" fill="#2E2B33"/><circle cx="180" cy="96" r="15" fill="#4A4652"/>
    <g transform="rotate(38 170 82)"><rect x="152" y="75" width="36" height="14" rx="7" fill="#F5D9B8" stroke="#C9A27C" stroke-width="1.5"/><rect x="164" y="76" width="11" height="12" fill="#E9C59D"/></g>
    <g fill="#4A3A42" stroke="#4A3A42" stroke-width="7" stroke-linejoin="round"><ellipse cx="236" cy="172" rx="106" ry="94"/><ellipse cx="312" cy="214" rx="32" ry="26"/><path d="M212,84 Q216,54 230,70 Q238,46 248,80Z"/></g>
    <g fill="url(#sH)"><ellipse cx="236" cy="172" rx="106" ry="94"/><ellipse cx="312" cy="214" rx="32" ry="26"/><path d="M212,84 Q216,54 230,70 Q238,46 248,80Z"/></g>
    <ellipse cx="276" cy="178" rx="27" ry="34" transform="rotate(-24 276 178)" fill="#2E2B33"/>`,
  side_muzzle: `<ellipse cx="314" cy="216" rx="27" ry="21" fill="#FFFDF9"/>
    <ellipse cx="335" cy="205" rx="10" ry="8" fill="#2E2B33"/><ellipse cx="332" cy="202" rx="3.5" ry="1.8" fill="#fff" opacity=".75"/>`,
  side_eye_open: `<circle cx="282" cy="176" r="16" fill="#fff"/><circle cx="287" cy="178" r="12.5" fill="url(#sI)"/><circle cx="289" cy="179" r="6" fill="#1D1418"/><circle cx="284" cy="171" r="4.5" fill="#fff"/><circle cx="292" cy="185" r="2" fill="#fff"/>`,
  side_eye_sad: `<circle cx="282" cy="178" r="16" fill="#fff"/><circle cx="286" cy="183" r="12.5" fill="url(#sI)"/><circle cx="287" cy="185" r="6" fill="#1D1418"/><circle cx="283" cy="179" r="4" fill="#fff"/>
    <path d="M262,184 Q266,156 302,160 L302,166 Q280,164 262,184Z" fill="#2E2B33"/>`,
  side_eye_happy: `<path d="M268,184 Q282,164 296,184" fill="none" stroke="#FFF7EC" stroke-width="6.5" stroke-linecap="round"/>`,
  side_eye_closed: `<path d="M268,178 Q282,190 296,178" fill="none" stroke="#FFF7EC" stroke-width="6" stroke-linecap="round"/>`,
  side_tear: `<path d="M297,196 Q291,207 297,212 Q303,207 297,196Z" fill="#A8DEFF" stroke="#5FB4E8" stroke-width="1.5"/>`,
  side_brow_neutral: `<path d="M264,134 Q279,127 294,135" fill="none" stroke="#2E2B33" stroke-width="7" stroke-linecap="round"/>`,
  side_brow_sad: `<path d="M260,128 Q272,140 296,138" fill="none" stroke="#2E2B33" stroke-width="7" stroke-linecap="round"/>`,
  side_brow_happy: `<path d="M264,130 Q279,122 294,130" fill="none" stroke="#2E2B33" stroke-width="7" stroke-linecap="round"/>`,
  side_mouth_smile: `<path d="M316,228 Q322,235 328,228 Q333,234 338,227" fill="none" stroke="#4A3A42" stroke-width="4.2" stroke-linecap="round" stroke-linejoin="round"/>`,
  side_mouth_frown: `<path d="M318,236 Q327,228 336,236" fill="none" stroke="#4A3A42" stroke-width="4.2" stroke-linecap="round"/>`,
  side_mouth_open: `<path d="M312,226 Q326,252 344,222 Q328,230 312,226Z" fill="#7A2E3A" stroke="#4A3A42" stroke-width="3.5" stroke-linejoin="round"/><ellipse cx="329" cy="239" rx="6" ry="3.5" fill="#F27C93"/>`,
  side_blush: `<ellipse cx="290" cy="226" rx="18" ry="10" fill="#FF9FB2"/>`,
  side_blush_lines: `<g stroke="#F07C96" stroke-width="2.6" stroke-linecap="round"><path d="M282,222 l-3,8 M291,222 l-3,8 M300,222 l-3,8"/></g>`,
  side_gloom: `<g fill="none" stroke="#9A8CC0" stroke-width="5" stroke-linecap="round" opacity=".7"><path d="M206,46 v22 M228,40 v30 M250,46 v22"/></g>`,
  side_tie: `<g transform="translate(270 270) rotate(-10)"><path d="M0,0 L-14,-8 Q-18,0 -14,8Z M0,0 L12,-8 Q16,0 12,8Z" fill="#D63A4B" stroke="#8E1F2C" stroke-width="2.5" stroke-linejoin="round"/><circle r="5" fill="#C7303F" stroke="#8E1F2C" stroke-width="2"/></g>`,
};
