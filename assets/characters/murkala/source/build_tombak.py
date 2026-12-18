"""Murkala's spear, in his own colours: a knotted black shaft, a long flame-edged blade,
his red sash tied under it and his hand closed round the grip. Kept apart from his sheet,
which is not touched. Writes tombak.aseprite and ../exports/tombak.png.

    python build_tombak.py
"""
import math
import os
import subprocess

from PIL import Image

HERE = os.path.dirname(os.path.abspath(__file__))
ASEPRITE = os.environ.get("ASEPRITE_BIN", r"C:\Aseprite\Aseprite.exe")
W, H = 19, 128
MID = 9
# Where the hand holds it, for whoever places it: see GRIP in castle_encounter.gd.
GRIP = 74


def rgb(code):
    return tuple(int(code[i:i + 2], 16) for i in (0, 2, 4)) + (255,)


INK, SHAFT, LIT = rgb("07050c"), rgb("2a2142"), rgb("56467f")
RED = [rgb(c) for c in ("5a1328", "8a1c36", "b8283f", "e04a5a", "f58a94")]
MASK = [rgb(c) for c in ("7c70a2", "cfc6e6", "ece7f6")]
FLESH = [rgb(c) for c in ("2a2142", "3d3162", "56467f")]

image = Image.new("RGBA", (W, H))
px = image.load()


def put(x, y, colour):
    if 0 <= x < W and 0 <= y < H:
        px[x, y] = colour


# The shaft, three wide, with a knot now and then.
for y in range(30, H - 8):
    for dx, colour in ((-1, INK), (0, LIT if y % 9 < 6 else SHAFT), (1, SHAFT), (2, INK)):
        put(MID + dx, y, colour)
    if y % 23 == 5:
        for dx in (-2, 3):
            put(MID + dx, y, INK)

# The blade: a long leaf with a waved crimson edge and a pale spine.
for y in range(0, 28):
    t = y / 27
    half = max(0, round(4.6 * math.sin(math.pi * min(t * 0.82 + 0.02, 1.0)) + 0.8 * math.sin(y * 0.9)))
    for dx in range(-half - 1, half + 2):
        if abs(dx) > half:
            colour = INK
        elif dx == 0:
            colour = MASK[2] if y < 14 else MASK[1]
        elif abs(dx) == half:
            colour = RED[3] if dx < 0 else RED[2]
        else:
            colour = MASK[0] if dx < 0 else RED[0]
        put(MID + dx, y, colour)

# Collar and the two hooks below the blade.
for y, half in ((28, 4), (29, 5), (30, 3)):
    for dx in range(-half, half + 1):
        put(MID + dx, y, INK if abs(dx) == half else RED[1 if y != 29 else 2])
for side in (-1, 1):
    for x, y in ((5, 28), (6, 27), (7, 26), (7, 25)):
        put(MID + side * x, y, RED[3] if y < 27 else INK)

# His sash, tied under the collar and hanging.
for strand, (start, length, sway) in enumerate(((-2, 26, 2.2), (2, 18, 1.6))):
    for i in range(length):
        x = MID + start + round(math.sin(i * 0.28 + strand * 2) * sway) - i // 9
        put(x, 31 + i, RED[2])
        put(x - 1, 31 + i, RED[3] if i % 5 < 2 else RED[1])

# The butt.
for y, half in ((H - 8, 2), (H - 7, 2), (H - 6, 1), (H - 5, 1), (H - 4, 0), (H - 3, 0)):
    for dx in range(-half - 1, half + 2):
        put(MID + dx, y, INK if abs(dx) > half else RED[1])

# His hand: fingers across the shaft, the knuckles lit.
for row, y in enumerate(range(GRIP - 4, GRIP + 5)):
    reach = (3, 4, 4, 5, 5, 4, 4, 3, 2)[row]
    for dx in range(-reach, 4):
        edge = dx in (-reach, 3) or row in (0, 8)
        put(MID + dx, y, INK if edge or row in (3, 6) else FLESH[2 if dx < -1 else 1 if dx < 2 else 0])

out = os.path.join(HERE, "..", "exports", "tombak.png")
image.save(out)
subprocess.run([ASEPRITE, "-b", out, "--save-as", os.path.join(HERE, "tombak.aseprite")], check=True)
print("tombak", image.size)
