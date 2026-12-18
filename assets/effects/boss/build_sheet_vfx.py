"""Cuts the two sheets the user supplied down to the game's pixel size.

originals/parry_sheet.png (5 x 7, cells 200 x 112)          -> hantam.png, the hit and parry burst
originals/gate_of_blades_sheet.png (10 x 9, 720 x 606)     -> gerbang.png, Raka's finishing art

    python build_sheet_vfx.py
"""
import json
import os

import numpy as np
from PIL import Image

HERE = os.path.dirname(os.path.abspath(__file__))


def pixelled(cell, size):
    """Shrunk, its alpha and colour stepped so it reads as drawn pixels."""
    small = np.array(cell.resize(size, Image.BOX).convert("RGBA")).astype(np.int32)
    alpha = small[..., 3]
    alpha = np.where(alpha < 14, 0, np.minimum((alpha + 25) // 51 * 51, 255))
    small[..., :3] = np.minimum((small[..., :3] + 16) // 32 * 32, 255)
    small[..., 3] = alpha
    return Image.fromarray(small.astype(np.uint8), "RGBA")


def cut(source, grid, picks, size, columns, name):
    sheet = Image.open(os.path.join(HERE, "originals", source)).convert("RGBA")
    w, h = sheet.width // grid[0], sheet.height // grid[1]
    out = Image.new("RGBA", (size[0] * columns, size[1] * ((len(picks) + columns - 1) // columns)))
    for i, n in enumerate(picks):
        cell = sheet.crop((n % grid[0] * w, n // grid[0] * h, (n % grid[0] + 1) * w, (n // grid[0] + 1) * h))
        out.paste(pixelled(cell, size), (i % columns * size[0], i // columns * size[1]))
    out.save(os.path.join(HERE, name + ".png"))
    print(name, size, len(picks), "frames")


cut("parry_sheet.png", (5, 7), list(range(0, 12)) + [13, 15, 17, 20], (170, 95), 4, "hantam")
def crescent(name, flipped):
    """The rising cut. Turned over it is the falling one, without the line along the ground."""
    sheet = Image.open(os.path.join(HERE, "originals", "rising_uppercut_sheet.png")).convert("RGBA")
    w, h, size = sheet.width // 6, sheet.height // 5, (134, 170)
    picks = range(2, 10)
    out = Image.new("RGBA", (size[0] * len(picks), size[1]))
    for i, n in enumerate(picks):
        cell = np.array(sheet.crop((n % 6 * w, n // 6 * h, (n % 6 + 1) * w, (n // 6 + 1) * h))).copy()
        # Only the gold and white of the blade; the grey grit goes.
        r, b = cell[..., 0].astype(np.int32), cell[..., 2].astype(np.int32)
        cell[..., 3] = np.where((r > 150) & (r - b > -20), cell[..., 3], 0)
        if flipped:
            cell[262:, :, 3] = 0
        part = pixelled(Image.fromarray(cell), size)
        out.paste(part.transpose(Image.FLIP_TOP_BOTTOM) if flipped else part, (i * size[0], 0))
    out.save(os.path.join(HERE, name + ".png"))
    print(name, size, len(picks), "frames")


crescent("sabit_naik", False)
crescent("sabit_turun", True)
GATE = list(range(16, 60, 3)) + list(range(60, 72)) + list(range(72, 90, 3))
cut("gate_of_blades_sheet.png", (10, 9), GATE, (288, 242), 8, "gerbang")
with open(os.path.join(HERE, "sheet_vfx.json"), "w") as f:
    json.dump({"gerbang_impact": GATE.index(64)}, f)
print("impact frame", GATE.index(64))
