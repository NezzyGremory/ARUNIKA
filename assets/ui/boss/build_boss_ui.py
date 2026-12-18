"""Iron-and-gold frames for the boss screen, drawn pixel by pixel.

    python build_boss_ui.py
"""
import os

from PIL import Image, ImageDraw

HERE = os.path.dirname(os.path.abspath(__file__))
INK = (10, 7, 12, 255)
IRON = (74, 62, 72, 255)
LIGHT = (140, 122, 130, 255)
GOLD = (214, 160, 66, 255)
BRIGHT = (255, 214, 110, 255)
BLOOD = (168, 24, 48, 255)
BONE = (222, 214, 232, 255)
BACK = (22, 10, 18, 235)


def new(w, h):
    img = Image.new("RGBA", (w, h))
    return img, ImageDraw.Draw(img)


def rail(d, x0, y, x1, h):
    """A sunk track for a bar whose inside is (x0, y) .. (x1, y + h - 1)."""
    d.rectangle([x0 - 2, y - 2, x1 + 2, y + h + 1], fill=INK)
    d.rectangle([x0 - 1, y - 1, x1 + 1, y + h], fill=IRON)
    d.line([x0 - 1, y - 1, x1 + 1, y - 1], fill=LIGHT)
    d.rectangle([x0, y, x1, y + h - 1], fill=BACK)


def diamond(d, x, y, r, fill):
    d.polygon([(x, y - r - 1), (x + r + 1, y), (x, y + r + 1), (x - r - 1, y)], fill=INK)
    d.polygon([(x, y - r), (x + r, y), (x, y + r), (x - r, y)], fill=fill)


def raka():
    """HP track at (30,6) 110x7 and breath at (30,17) 86x3, with the keris in a medallion."""
    img, d = new(148, 38)
    rail(d, 30, 6, 139, 7)
    rail(d, 30, 17, 115, 3)
    rail(d, 30, 24, 115, 3)
    diamond(d, 143, 9, 3, GOLD)
    diamond(d, 119, 18, 2, IRON)
    diamond(d, 119, 25, 2, GOLD)
    diamond(d, 13, 14, 12, GOLD)
    diamond(d, 13, 14, 10, BACK)
    # The keris: waved blade, gold guard.
    for i, dx in enumerate((0, 1, 0, -1, 0, 1, 0, 0, 0)):
        d.point((13 + dx, 6 + i), fill=BONE)
        d.point((14 + dx, 6 + i), fill=LIGHT)
    d.rectangle([10, 15, 17, 16], fill=BRIGHT)
    d.rectangle([13, 17, 14, 21], fill=GOLD)
    d.point((15, 21), fill=GOLD)
    img.save(os.path.join(HERE, "hud_raka.png"))


def boss():
    """His track at (18,6) 300x6, iron jaws at both ends and a mask over the middle."""
    img, d = new(336, 18)
    rail(d, 18, 6, 317, 6)
    for x, way in ((13, 1), (322, -1)):
        diamond(d, x, 9, 6, IRON)
        diamond(d, x, 9, 3, BLOOD)
        for dy in (-7, 7):
            d.line([x, 9 + dy, x - way * 7, 9 + dy + (2 if dy < 0 else -2)], fill=LIGHT)
        d.line([x - way * 6, 9, x - way * 12, 9], fill=GOLD)
    for x in range(78, 318, 60):
        d.line([x, 4, x, 5], fill=LIGHT)
        d.line([x, 12, x, 13], fill=IRON)
    d.polygon([(163, 0), (172, 0), (171, 6), (168, 8), (167, 8), (164, 6)], fill=INK)
    d.polygon([(164, 1), (171, 1), (170, 5), (168, 7), (167, 7), (165, 5)], fill=BONE)
    d.line([165, 3, 166, 3], fill=BLOOD)
    d.line([169, 3, 170, 3], fill=BLOOD)
    img.save(os.path.join(HERE, "hud_boss.png"))


def gem(name, inside, spark):
    img, d = new(9, 9)
    diamond(d, 4, 4, 3, inside)
    d.point((3, 3), fill=spark)
    img.save(os.path.join(HERE, name + ".png"))


raka()
boss()
gem("gem_on", BLOOD, BRIGHT)
gem("gem_off", IRON, LIGHT)
