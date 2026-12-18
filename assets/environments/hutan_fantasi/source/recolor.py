"""The woods of the other world are the woods of Lereng Kabut seen at dusk under another sky:
the same trees, rocks and growth (drawn by ../../lereng_kabut/source/build_lereng.lua), every
colour carried over to this place's ramps by what it is (leaf, bark, stone, haze) and how light
it is. Colour for colour, pixel for pixel; nothing is redrawn or smoothed.
  python -I recolor.py      writes ../exports/fantasi_*.png (and the slice table for the sheet)"""
import colorsys, json, os, shutil
from PIL import Image

HERE = os.path.dirname(os.path.abspath(__file__))
SRC = os.path.join(HERE, "..", "..", "lereng_kabut", "exports")
OUT = os.path.join(HERE, "..", "exports")

def ramp(*cs): return [tuple(int(c[i:i + 2], 16) for i in (0, 2, 4)) for c in cs]

# After the reference: deep greens going to olive in the light, violet-grey stone, warm bark,
# and blue-violet haze over everything far off.
LEAF = ramp("0e1a1e", "15282a", "1d3a31", "28503a", "376a40", "4c8446", "689e4e", "8cb85a", "b4d070")
BARK = ramp("1a1420", "2b2030", "3f2e3a", "58403f", "735548", "8f6c52")
STONE = ramp("17142a", "231e38", "322b4a", "433a5c", "574d70", "6e6386", "8c80a0")
HAZE = ramp("2a2a52", "36345f", "443f6e", "534a7c", "62568a", "736498", "8673a6")

def lum(c): return (0.3 * c[0] + 0.59 * c[1] + 0.11 * c[2]) / 255.0

def pick(r, t):
    t = min(0.999, max(0.0, t))
    return r[int(t * len(r))]

def convert(name, out, haze=0.0, lift=0.0):
    im = Image.open(os.path.join(SRC, name + ".png")).convert("RGBA")
    px = im.load()
    cache = {}
    for y in range(im.height):
        for x in range(im.width):
            c = px[x, y]
            if c[3] == 0:
                continue
            key = c[:3]
            if key not in cache:
                h, s, v = colorsys.rgb_to_hsv(*(k / 255.0 for k in key))
                l = lum(key) + lift
                if s > 0.12 and 0.2 < h < 0.5:
                    r = LEAF
                elif s > 0.12 and (h < 0.12 or h > 0.9):
                    r = BARK
                else:
                    r = STONE
                col = pick(r, l * 1.15)
                if haze > 0:
                    hz = pick(HAZE, l)
                    col = tuple(int(a + (b - a) * haze) for a, b in zip(col, hz))
                cache[key] = col
            px[x, y] = cache[key] + (c[3],)
    im.save(os.path.join(OUT, out + ".png"))

convert("lereng_benda", "fantasi_benda")
shutil.copy(os.path.join(SRC, "lereng_benda.json"), os.path.join(OUT, "fantasi_benda.json"))
convert("lereng_hutan2", "fantasi_hutan2", haze=0.25)
convert("lereng_hutan1", "fantasi_hutan1", haze=0.6, lift=0.05)
convert("lereng_bukit3", "fantasi_bukit3", haze=0.75, lift=0.08)
convert("lereng_bukit2", "fantasi_bukit2", haze=0.85, lift=0.12)
print("RECOLOR=OK")
