#!/usr/bin/env python3
"""Trim rig sprites to their visible pixels and record where each one sits.

trim.py <raw_dir> <out_dir> <scale>
Writes <out_dir>/<name>.png and <out_dir>/rig.json: {name: [x, y]} = top-left corner in SVG units.
"""
import json
import sys
from pathlib import Path
from PIL import Image

raw, out, scale = Path(sys.argv[1]), Path(sys.argv[2]), float(sys.argv[3])
out.mkdir(parents=True, exist_ok=True)
for old in out.glob("*.png"):
    old.unlink()
rig = {}
for f in sorted(raw.glob("*.png")):
    im = Image.open(f).convert("RGBA")
    box = im.getchannel("A").getbbox()
    if not box:
        print(f"  ! {f.stem} is empty, skipped")
        continue
    pad = 2
    box = (max(0, box[0] - pad), max(0, box[1] - pad), min(im.width, box[2] + pad), min(im.height, box[3] + pad))
    im.crop(box).save(out / f.name, optimize=True)
    rig[f.stem] = [round(box[0] / scale, 2), round(box[1] / scale, 2)]
(out / "rig.json").write_text(json.dumps({"scale": scale, "parts": rig}, indent=1) + "\n")
print(f"  ✓ {len(rig)} sprites trimmed into {out}")
