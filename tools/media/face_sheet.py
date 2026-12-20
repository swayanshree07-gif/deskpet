#!/usr/bin/env python3
"""Stitch individual face captures into one labelled sheet: face_sheet.py <dir> <out.png> name1 name2 ..."""
import sys
from pathlib import Path
from PIL import Image, ImageDraw, ImageFont

src, out, names = Path(sys.argv[1]), sys.argv[2], sys.argv[3:]
cols, cw, ch, lab = 6, 210, 200, 30
rows = (len(names) + cols - 1) // cols
sheet = Image.new("RGB", (cols * cw, rows * (ch + lab)), (251, 244, 250))
draw = ImageDraw.Draw(sheet)
try:
    font = ImageFont.truetype("DejaVuSans-Bold.ttf", 17)
except OSError:
    font = ImageFont.load_default()
for i, n in enumerate(names):
    x, y = (i % cols) * cw, (i // cols) * (ch + lab)
    sheet.paste(Image.open(src / f"{n}.png").convert("RGB"), (x, y))
    w = draw.textlength(n, font=font)
    draw.text((x + (cw - w) / 2, y + ch + 4), n, fill=(120, 60, 105), font=font)
sheet.save(out, optimize=True)
