"""Turns the effect sheets in asli/ (aurora, campfire, waterfall: smooth, painted, far too big)
into pixel art at the scale of this game: frames thinned out, shrunk to the size they stand at
beside Raka, colours held to a short ramp from the forest's palette, and alpha cut into steps.
Run from anywhere:  python -I adapt_sheets.py
Writes ../exports/fantasi_<name>.png, one row of frames each, and prints the frame size."""
import os
from PIL import Image

Image.MAX_IMAGE_PIXELS = None
HERE = os.path.dirname(os.path.abspath(__file__))
OUT = os.path.join(HERE, "..", "exports")

def hexes(*cs):
    return [tuple(int(c[i:i + 2], 16) for i in (0, 2, 4)) for c in cs]

# name: file, grid, frames used, take every n-th, crop box in the cell, scale, ramp, alpha
# steps (a 0 step drops what is fainter than halfway to the next: the glow is the game's to add),
# brightness before the ramp
SHEETS = {
    "aurora": ("pixel-art-aurora-sky-loop-sheet.png", (14, 13), 180, 4, (12, 20, 465, 190), 0.5,
               hexes("1f3a4a", "205a5c", "1f7d6c", "2aa07c", "56c69a", "8ee6c0", "c6f4e2", "3c3a7a", "5a4a9e", "8064c0"),
               (0.0, 0.3, 0.55, 0.8), 1.0),
    "unggun": ("cozy-campfire-sheet.png", (11, 11), 120, 5, (90, 150, 330, 600), 0.2,
               hexes("1c1218", "3a2420", "5e3a26", "8a5a2e", "c0461c", "e8702a", "f6a03a", "ffd36a", "fff0b0", "4a4450", "6e6674"),
               (0.0, 0.0, 1.0), 1.0),
    "air_terjun": ("looping-waterfall-sheet.png", (8, 8), 60, 3, (110, 30, 660, 520), 0.24,
                   hexes("23345a", "2c4c78", "3a6a96", "4f8cb0", "6eaec8", "98cede", "bfe2ea", "6c7a9a", "8e9cb8"),
                   (0.0, 0.35, 0.7, 1.0), 0.82),
}

def stepped(a, steps):
    a = a / 255.0
    best = min(steps, key=lambda s: abs(s - a)) if steps[1] > 0 else (1.0 if a > 0.6 else 0.0)
    return int(best * 255)

for name, (file, grid, count, every, box, scale, ramp, steps, light) in SHEETS.items():
    sheet = Image.open(os.path.join(HERE, "asli", file)).convert("RGBA")
    cw, ch = sheet.width // grid[0], sheet.height // grid[1]
    pal = Image.new("P", (1, 1))
    flat = [v for c in ramp for v in c]
    pal.putpalette(flat + flat[:3] * (256 - len(ramp)))
    frames = []
    for n in range(0, count, every):
        i, j = n % grid[0], n // grid[0]
        cell = sheet.crop((i * cw + box[0], j * ch + box[1], i * cw + box[2], j * ch + box[3]))
        w, h = round(cell.width * scale), round(cell.height * scale)
        small = cell.resize((w, h), Image.BOX)
        rgb = small.convert("RGB").point(lambda v: int(v * light)).quantize(palette=pal, dither=Image.Dither.NONE).convert("RGB")
        alpha = small.getchannel("A").point(lambda a: stepped(a, steps))
        rgb.putalpha(alpha)
        frames.append(rgb)
    w, h = frames[0].size
    strip = Image.new("RGBA", (w * len(frames), h), (0, 0, 0, 0))
    for k, f in enumerate(frames):
        strip.paste(f, (k * w, 0))
    strip.save(os.path.join(OUT, "fantasi_%s.png" % name))
    print(name, "frames", len(frames), "size", w, h)
