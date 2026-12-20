#!/usr/bin/env python3
"""PiaPia concept art generator: draws the baby panda as layered SVG.

Each expression is a dict of face parameters, so the same parts feed the
Godot rig later. Run: python3 gen_concept.py <out_dir>
"""
import sys
from pathlib import Path

# palette
CREAM = "#FFF7EC"
CREAM_SHADE = "#F1E4D3"
MUZZLE = "#FFFDF9"
INK = "#2E2B33"        # fur black (soft charcoal)
INK_LIGHT = "#4A4652"
LINE = "#3B3238"       # outline
EYE = "#120D10"
IRIS = "#8A5A3C"
BLUSH = "#FF9FB2"
CRIMSON = "#C7303F"
CRIMSON_DK = "#8E1F2C"
GOLD = "#F2C14E"
GOLD_DK = "#C8922B"
BAMBOO = "#7CC46A"
BAMBOO_DK = "#4E9A45"
PAD = "#F6B8C4"

DEFS = f"""
<defs>
  <radialGradient id="headShade" gradientUnits="userSpaceOnUse" cx="200" cy="150" r="150">
    <stop offset="70%" stop-color="{CREAM}"/>
    <stop offset="100%" stop-color="{CREAM_SHADE}"/>
  </radialGradient>
  <radialGradient id="bodyShade" gradientUnits="userSpaceOnUse" cx="200" cy="300" r="105">
    <stop offset="60%" stop-color="{CREAM}"/>
    <stop offset="100%" stop-color="{CREAM_SHADE}"/>
  </radialGradient>
  <radialGradient id="irisGlow" cx="50%" cy="85%" r="70%">
    <stop offset="0%" stop-color="{IRIS}"/>
    <stop offset="70%" stop-color="{EYE}"/>
  </radialGradient>
  <linearGradient id="bambooG" x1="0" x2="1">
    <stop offset="0%" stop-color="{BAMBOO}"/>
    <stop offset="100%" stop-color="{BAMBOO_DK}"/>
  </linearGradient>
  <linearGradient id="tieG" x1="0" y1="0" x2="0" y2="1">
    <stop offset="0%" stop-color="#E04656"/>
    <stop offset="100%" stop-color="{CRIMSON}"/>
  </linearGradient>
</defs>
"""


def eye(cx, cy, r, lid, look=(0, 0), closed=False, happy=False, roll=False):
    """One eye. lid: 0 open .. 1 shut (patch-coloured upper lid)."""
    if closed:  # calm / sleeping: soft downward arc
        return (f'<path d="M{cx-r},{cy} Q{cx},{cy+r*0.75} {cx+r},{cy}" '
                f'fill="none" stroke="{EYE}" stroke-width="5" stroke-linecap="round"/>')
    if happy:  # ^ ^
        return (f'<path d="M{cx-r},{cy+4} Q{cx},{cy-r*0.9} {cx+r},{cy+4}" '
                f'fill="none" stroke="{EYE}" stroke-width="5.5" stroke-linecap="round"/>')
    lx, ly = look
    if roll:
        return (f'<circle cx="{cx}" cy="{cy}" r="{r+2}" fill="#F3EEF4" stroke="#5A5560" stroke-width="2.5"/>'
                f'<clipPath id="c{cx}"><circle cx="{cx}" cy="{cy}" r="{r+1}"/></clipPath>'
                f'<g clip-path="url(#c{cx})"><circle cx="{cx+2}" cy="{cy-r*0.85}" r="{r*0.62}" fill="url(#irisGlow)"/>'
                f'<circle cx="{cx+6}" cy="{cy-r*0.95}" r="{r*0.18}" fill="#fff"/></g>'
                f'<path d="M{cx-r-4},{cy-r*0.55} Q{cx},{cy-r*0.9} {cx+r+4},{cy-r*0.55}" fill="none" stroke="{EYE}" stroke-width="3"/>')
    s = [f'<circle cx="{cx}" cy="{cy}" r="{r+2.5}" fill="#5A5560"/>',  # rim
         f'<circle cx="{cx+lx}" cy="{cy+ly}" r="{r}" fill="url(#irisGlow)"/>',
         f'<circle cx="{cx+lx+r*0.32}" cy="{cy+ly-r*0.36}" r="{r*0.36}" fill="#fff"/>',
         f'<circle cx="{cx+lx-r*0.38}" cy="{cy+ly+r*0.34}" r="{r*0.16}" fill="#fff" opacity=".9"/>']
    if lid > 0:
        top = cy - r - 4
        edge = cy - r + 2 * r * lid
        s.append(f'<path d="M{cx-r-5},{top} L{cx+r+5},{top} L{cx+r+5},{edge-2} '
                 f'Q{cx},{edge+r*0.25} {cx-r-5},{edge-2} Z" fill="{INK}"/>')
        s.append(f'<path d="M{cx-r-1},{edge-1} Q{cx},{edge+r*0.25} {cx+r+1},{edge-1}" '
                 f'fill="none" stroke="{EYE}" stroke-width="3" stroke-linecap="round"/>')
    return "\n".join(s)


def mouth(kind):
    x, y = 200, 236
    st = f'fill="none" stroke="{LINE}" stroke-width="4" stroke-linecap="round" stroke-linejoin="round"'
    if kind == "smirk":
        return (f'<path d="M{x},{y-6} L{x},{y}" {st}/>'
                f'<path d="M{x-16},{y+2} Q{x-8},{y+8} {x},{y}" {st}/>'
                f'<path d="M{x},{y} Q{x+14},{y+12} {x+26},{y-4}" {st}/>'
                f'<path d="M{x+9},{y+5} l3,8 l4,-7 Z" fill="#fff" stroke="{LINE}" stroke-width="1.5" stroke-linejoin="round"/>')
    if kind == "bleh":
        return (f'<path d="M{x},{y-6} L{x},{y}" {st}/>'
                f'<path d="M{x-18},{y} Q{x},{y+12} {x+18},{y}" {st}/>'
                f'<path d="M{x-7},{y+5} Q{x-8},{y+22} {x+1},{y+22} Q{x+9},{y+22} {x+8},{y+5}" fill="#F27C93" stroke="{LINE}" stroke-width="3"/>'
                f'<path d="M{x},{y+8} L{x},{y+16}" stroke="#D85A74" stroke-width="2" stroke-linecap="round"/>')
    if kind == "innocent":  # tiny o, whistling
        return (f'<path d="M{x},{y-6} L{x},{y-1}" {st}/>'
                f'<ellipse cx="{x+3}" cy="{y+7}" rx="5" ry="6" fill="{LINE}"/>')
    if kind == "calm":
        return (f'<path d="M{x},{y-6} L{x},{y}" {st}/>'
                f'<path d="M{x-12},{y+1} Q{x-6},{y+6} {x},{y}" {st}/>'
                f'<path d="M{x},{y} Q{x+6},{y+6} {x+12},{y+1}" {st}/>')
    if kind == "grin":
        return (f'<path d="M{x},{y-6} L{x},{y}" {st}/>'
                f'<path d="M{x-20},{y-1} Q{x},{y+26} {x+20},{y-1} Z" fill="#7A2E3A" stroke="{LINE}" stroke-width="3.5" stroke-linejoin="round"/>'
                f'<path d="M{x-9},{y+13} Q{x},{y+20} {x+9},{y+13} Q{x},{y+9} {x-9},{y+13}" fill="#F27C93"/>')
    if kind == "pout":  # puffed cheeks
        return (f'<path d="M{x},{y-6} L{x},{y}" {st}/>'
                f'<path d="M{x-10},{y+8} Q{x},{y+2} {x+10},{y+8}" {st}/>')
    return ""


def panda(face, x=0, y=0, scale=1.0, label=""):
    """Full front pose. face: dict of expression parameters."""
    f = dict(lidL=0.42, lidR=0.18, brow=True, mouth="smirk", blush=0.65,
             closed=False, happy=False, roll=False, monocle=False, look=(3, 2),
             tilt=-6, hearts=False, pout=False, sparkle=False, bamboo=True,
             zzz=False, sweat=False)
    f.update(face)
    g = [f'<g transform="translate({x},{y}) scale({scale})">']

    # shadow
    g.append(f'<ellipse cx="200" cy="418" rx="92" ry="12" fill="#000" opacity=".10"/>')

    # bamboo hidden behind back (peeks over right shoulder)
    if f["bamboo"]:
        g.append('<g transform="rotate(28 300 300)">'
                 f'<rect x="290" y="150" width="20" height="170" rx="9" fill="url(#bambooG)" stroke="{BAMBOO_DK}" stroke-width="2"/>'
                 f'<rect x="288" y="200" width="24" height="7" rx="3" fill="{BAMBOO_DK}"/>'
                 f'<rect x="288" y="255" width="24" height="7" rx="3" fill="{BAMBOO_DK}"/>'
                 f'<path d="M310,170 Q345,150 352,120 Q322,128 310,160 Z" fill="{BAMBOO}" stroke="{BAMBOO_DK}" stroke-width="2"/>'
                 '</g>')

    # ears (behind head); right ear has a band-aid, slight flop
    g.append(f'<circle cx="104" cy="90" r="40" fill="{INK}"/>'
             f'<circle cx="108" cy="94" r="20" fill="{INK_LIGHT}"/>')
    g.append(f'<g transform="rotate(18 300 86)"><ellipse cx="300" cy="86" rx="40" ry="37" fill="{INK}"/>'
             f'<ellipse cx="296" cy="90" rx="19" ry="17" fill="{INK_LIGHT}"/>'
             f'<g transform="rotate(-35 302 80)"><rect x="282" y="72" width="40" height="15" rx="7" fill="#F5D9B8" stroke="#C9A27C" stroke-width="1.5"/>'
             f'<rect x="296" y="73" width="12" height="13" fill="#E9C59D"/>'
             f'<circle cx="299" cy="77" r="1.1" fill="#C9A27C"/><circle cx="305" cy="82" r="1.1" fill="#C9A27C"/></g></g>')

    # legs
    for lx in (158, 242):
        g.append(f'<ellipse cx="{lx}" cy="392" rx="34" ry="26" fill="{INK}"/>'
                 f'<ellipse cx="{lx}" cy="398" rx="15" ry="10" fill="{PAD}"/>'
                 + "".join(f'<circle cx="{lx+dx}" cy="384" r="4.5" fill="{PAD}"/>' for dx in (-14, 0, 14)))

    # body: outline pass then fill pass (union outline)
    body = '<ellipse cx="200" cy="322" rx="86" ry="76"/>'
    g.append(f'<g fill="{LINE}" stroke="{LINE}" stroke-width="7">{body}</g>')
    g.append(f'<g fill="url(#bodyShade)">{body}</g>')
    g.append(f'<ellipse cx="200" cy="338" rx="50" ry="42" fill="{MUZZLE}" opacity=".7"/>')  # belly
    # shoulder band + arms
    g.append(f'<path d="M122,290 Q200,250 278,290 Q262,262 200,256 Q138,262 122,290 Z" fill="{INK}"/>')
    g.append(f'<ellipse cx="124" cy="330" rx="27" ry="48" transform="rotate(14 124 330)" fill="{INK}"/>')  # left arm down
    g.append(f'<ellipse cx="282" cy="314" rx="24" ry="40" transform="rotate(-38 282 314)" fill="{INK}"/>')  # right arm behind back

    # head
    hg = [f'<g transform="rotate({f["tilt"]} 200 175)">']
    head = ('<ellipse cx="200" cy="170" rx="130" ry="112"/>'
            '<ellipse cx="112" cy="214" rx="46" ry="40"/>'   # puffy cheeks
            '<ellipse cx="288" cy="214" rx="46" ry="40"/>'
            '<path d="M178,70 Q186,40 200,58 Q206,30 220,62 Q236,48 230,76 Z"/>')  # cowlick
    if f["pout"]:
        head += '<ellipse cx="104" cy="222" rx="50" ry="40"/><ellipse cx="296" cy="222" rx="50" ry="40"/>'
    hg.append(f'<g fill="{LINE}" stroke="{LINE}" stroke-width="7" stroke-linejoin="round">{head}</g>')
    hg.append(f'<g fill="url(#headShade)">{head}</g>')

    hg.append('<g transform="translate(0,8)">')
    # eye patches (teardrop, gently tilted)
    hg.append(f'<ellipse cx="146" cy="184" rx="37" ry="46" transform="rotate(32 146 184)" fill="{INK}"/>')
    hg.append(f'<ellipse cx="254" cy="184" rx="37" ry="46" transform="rotate(-32 254 184)" fill="{INK}"/>')

    # eyes
    hg.append(eye(152, 176, 21, f["lidL"], f["look"], f["closed"], f["happy"], f["roll"]))
    hg.append(eye(248, 176, 21, f["lidR"], f["look"], f["closed"], f["happy"], f["roll"]))

    # mischievous raised brow (right)
    if f["brow"]:
        hg.append(f'<path d="M232,120 Q252,104 274,116" fill="none" stroke="{INK}" stroke-width="6" stroke-linecap="round"/>')

    # monocle (royal moments) on right eye
    if f["monocle"]:
        hg.append(f'<circle cx="248" cy="176" r="29" fill="#fff" fill-opacity=".18" stroke="{GOLD}" stroke-width="5"/>'
                  f'<circle cx="248" cy="176" r="29" fill="none" stroke="{GOLD_DK}" stroke-width="1.5"/>'
                  f'<path d="M262,201 Q280,250 262,290" fill="none" stroke="{GOLD}" stroke-width="2.5"/>'
                  f'<path d="M236,158 Q242,152 250,152" fill="none" stroke="#fff" stroke-width="3" stroke-linecap="round" opacity=".8"/>')

    # muzzle, nose, mouth
    hg.append(f'<ellipse cx="200" cy="236" rx="44" ry="30" fill="{MUZZLE}"/>')
    hg.append(f'<path d="M186,214 Q200,208 214,214 Q212,226 200,230 Q188,226 186,214 Z" fill="{INK}"/>'
              f'<ellipse cx="195" cy="214" rx="5" ry="2.6" fill="#fff" opacity=".7"/>')
    hg.append(mouth(f["mouth"]))

    # blush
    if f["blush"]:
        for bx in (104, 296):
            hg.append(f'<ellipse cx="{bx}" cy="232" rx="24" ry="13" fill="{BLUSH}" opacity="{f["blush"]}"/>')
        hg.append('<circle cx="96" cy="227" r="2.4" fill="#fff"/><circle cx="288" cy="227" r="2.4" fill="#fff"/>')
    if f.get("vein"):
        hg.append('<g transform="translate(286,118)" stroke="#E0405A" stroke-width="4" stroke-linecap="round" fill="none">'
                  '<path d="M-10,-4 Q-4,-4 -4,-10"/><path d="M4,-10 Q4,-4 10,-4"/><path d="M10,4 Q4,4 4,10"/><path d="M-4,10 Q-4,4 -10,4"/></g>')
    hg.append('</g>')
    hg.append('</g>')
    g += hg

    # royal bow tie, crooked
    g.append('<g transform="translate(0,26) rotate(12 200 268)">'
             f'<path d="M200,268 L164,250 Q154,268 164,286 Z" fill="url(#tieG)" stroke="{CRIMSON_DK}" stroke-width="3" stroke-linejoin="round"/>'
             f'<path d="M200,268 L236,250 Q246,268 236,286 Z" fill="url(#tieG)" stroke="{CRIMSON_DK}" stroke-width="3" stroke-linejoin="round"/>'
             f'<path d="M172,258 L184,266 M172,278 L184,270 M228,258 L216,266 M228,278 L216,270" stroke="{CRIMSON_DK}" stroke-width="2" stroke-linecap="round"/>'
             f'<rect x="189" y="257" width="22" height="22" rx="7" fill="{CRIMSON}" stroke="{CRIMSON_DK}" stroke-width="3"/>'
             f'<path d="M200,262 Q208,266 200,275 Q192,266 200,262 Z" fill="{GOLD}" stroke="{GOLD_DK}" stroke-width="1.5"/>'
             '</g>')

    # extras
    if f["sparkle"]:
        g.append(f'<path d="M318,118 l5,-14 l5,14 l14,5 l-14,5 l-5,14 l-5,-14 l-14,-5 Z" fill="{GOLD}"/>')
    if f["hearts"]:
        for hx, hy, s in ((330, 40, 1.6), (365, 5, 1.1), (60, 30, 1.2)):
            g.append(f'<path transform="translate({hx},{hy}) scale({s})" d="M0,8 C-14,-6 -8,-18 0,-10 C8,-18 14,-6 0,8 Z" fill="#FF6F91"/>')
    if f["zzz"]:
        g.append(f'<text x="250" y="44" font-family="Comic Sans MS, cursive" font-weight="bold" font-size="34" fill="{INK_LIGHT}">z</text>'
                 f'<text x="282" y="18" font-family="Comic Sans MS, cursive" font-weight="bold" font-size="24" fill="{INK_LIGHT}">z</text>'
                 f'<circle cx="214" cy="226" r="9" fill="#BFE6FF" opacity=".8" stroke="#8CCBEF" stroke-width="1.5"/>')
    if f["sweat"]:
        g.append('<path d="M320,140 Q312,156 320,162 Q328,156 320,140 Z" fill="#9FD8FF" stroke="#5FB4E8" stroke-width="1.5"/>')
    if label:
        g.append(f'<text x="200" y="455" text-anchor="middle" font-family="Nunito, Quicksand, sans-serif" '
                 f'font-size="26" font-weight="700" fill="#5A4E58">{label}</text>')
    g.append("</g>")
    return "\n".join(g)


EXPRESSIONS = [
    ("plotting (default)", dict(sparkle=True)),
    ("wasn't me", dict(lidL=0, lidR=0, brow=False, mouth="innocent", look=(-6, -6))),
    ("bleh :P", dict(lidL=0.55, lidR=0.0, mouth="bleh", brow=False, look=(0, 0))),
    ("eye roll", dict(lidL=0.2, lidR=0.2, roll=True, brow=False, mouth="calm")),
    ("royal calm", dict(lidL=1.0, lidR=0.45, brow=False, mouth="calm", monocle=True, tilt=4, bamboo=False, blush=0.4, look=(0, 3))),
    ("petted", dict(happy=True, brow=False, mouth="grin", hearts=True, blush=0.9)),
    ("annoyed", dict(vein=True, lidL=0.5, lidR=0.5, brow=False, mouth="pout", pout=True, look=(8, 0), blush=0.85)),
    ("food coma", dict(closed=True, brow=False, mouth="calm", zzz=True, tilt=10)),
]


def main(out):
    out = Path(out)
    out.mkdir(parents=True, exist_ok=True)
    hero = (f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 400 470" width="800" height="940">'
            f'{DEFS}{panda({})}</svg>')
    (out / "piapia_hero.svg").write_text(hero)

    cols, cw, ch = 4, 420, 490
    rows = (len(EXPRESSIONS) + cols - 1) // cols
    W, H = cols * cw, rows * ch + 90
    parts = [f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 {W} {H}" width="{W}" height="{H}">', DEFS,
             f'<rect width="{W}" height="{H}" fill="#FDF6F0"/>',
             f'<text x="{W/2}" y="58" text-anchor="middle" font-family="Nunito, Quicksand, sans-serif" font-size="40" '
             f'font-weight="800" fill="#5A4E58">PiaPia: expression sheet (concept v1)</text>']
    for i, (name, face) in enumerate(EXPRESSIONS):
        cx, cy = (i % cols) * cw + 10, (i // cols) * ch + 80
        parts.append(panda(face, cx, cy, 1.0, name))
    parts.append("</svg>")
    (out / "piapia_expressions.svg").write_text("\n".join(parts))
    print("wrote", out)


if __name__ == "__main__":
    main(sys.argv[1] if len(sys.argv) > 1 else ".")
