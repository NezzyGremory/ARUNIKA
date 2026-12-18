"""Pixel effects for the duel, drawn here: slashes, sparks and the slam. Horizontal strips.

    python build_combat_vfx.py
"""
import math
import os
import random

from PIL import Image, ImageDraw

HERE = os.path.dirname(os.path.abspath(__file__))
random.seed(5)
GOLD = [(255, 255, 255, 255), (255, 236, 150, 255), (242, 166, 58, 230), (150, 70, 30, 190)]
CRIMSON = [(255, 240, 244, 255), (255, 110, 130, 255), (210, 24, 60, 235), (90, 6, 40, 200)]
STEEL = [(255, 255, 255, 255), (220, 236, 255, 255), (130, 160, 220, 230), (60, 70, 130, 180)]


def arc(w, h, frames, centre, radius, start, end, thick, ramp, squash=1.0):
    """A crescent: its head races from start to end, its tail follows, then it breaks up."""
    out = []
    for f in range(frames):
        t = (f + 1) / frames
        head = start + (end - start) * min(1.0, 1 - (1 - min(t * 1.8, 1.0)) ** 3)
        tail = start + (end - start) * max(0.0, (t - 0.3) / 0.7) ** 1.4
        img = Image.new("RGBA", (w, h))
        px = img.load()
        for y in range(h):
            for x in range(w):
                dx, dy = x - centre[0], (y - centre[1]) / squash
                angle = math.atan2(dy, dx)
                along = (angle - tail) / (head - tail) if head != tail else -1
                if not 0.0 <= along <= 1.0:
                    continue
                width = thick * along ** 0.8 * (1 - 0.35 * t)
                deep = radius - math.hypot(dx, dy)
                if not 0 <= deep <= width:
                    continue
                # Dithered away from the tail as it dies.
                if t > 0.55 and (x * 3 + y * 5) % 7 < (t - 0.55) * 12 * (1.2 - along):
                    continue
                share = deep / max(width, 1)
                level = 0 if share < 0.28 and along > 0.45 else 1 if share < 0.5 else 2 if share < 0.8 else 3
                px[x, y] = ramp[level]
        out.append(img)
    return out


def streak(w, h, frames, ramp, thick):
    """A thrust: a long sharp line that shoots out and thins away."""
    out = []
    for f in range(frames):
        t = (f + 1) / frames
        img = Image.new("RGBA", (w, h))
        d = ImageDraw.Draw(img)
        tip = w * min(1.0, t * 2.2) - 2
        tail = w * max(0.0, t - 0.35) * 1.2
        half = thick * (1 - t * 0.75)
        for level, share in ((3, 1.0), (2, 0.7), (1, 0.42), (0, 0.16)):
            d.polygon([(tail, h / 2), (tip - 14, h / 2 - half * share), (tip, h / 2), (tip - 14, h / 2 + half * share)],
                      fill=ramp[level])
        for i in range(10):
            x = random.uniform(tail, max(tip - 4, tail + 1))
            y = h / 2 + random.choice((-1, 1)) * random.uniform(half * 0.8, half + 4)
            d.line([(x, y), (x + random.uniform(4, 12), y)], fill=ramp[1 + i % 2])
        out.append(img)
    return out


def burst(size, frames, ramp, rays, ring=False):
    out = []
    angles = [random.uniform(0, math.tau) for _ in range(rays)]
    reach = [random.uniform(0.6, 1.0) for _ in range(rays)]
    c = size / 2
    for f in range(frames):
        t = (f + 1) / frames
        img = Image.new("RGBA", (size, size))
        d = ImageDraw.Draw(img)
        far = c * (1 - (1 - t) ** 2.5)
        for a, r in zip(angles, reach):
            p0 = (c + math.cos(a) * far * r * t, c + math.sin(a) * far * r * t)
            p1 = (c + math.cos(a) * far * r, c + math.sin(a) * far * r)
            d.line([p0, p1], fill=ramp[min(int(t * 4), 3)], width=2 if t < 0.5 else 1)
        if t < 0.45:
            core = c * (0.34 - t * 0.6)
            if core > 0:
                d.polygon([(c - core * 2, c), (c, c - core * 0.5), (c + core * 2, c), (c, c + core * 0.5)], fill=ramp[0])
                d.polygon([(c, c - core * 2), (c + core * 0.5, c), (c, c + core * 2), (c - core * 0.5, c)], fill=ramp[0])
        if ring:
            r = far * 0.92
            d.ellipse([c - r, c - r, c + r, c + r], outline=ramp[min(int(t * 4), 3)], width=2 if t < 0.6 else 1)
        out.append(img)
    return out


def slam(w, h, frames):
    out = []
    spikes = [(random.uniform(-1, 1), random.uniform(0.4, 1.0)) for _ in range(34)]
    for f in range(frames):
        t = (f + 1) / frames
        img = Image.new("RGBA", (w, h))
        d = ImageDraw.Draw(img)
        half = w / 2 * (1 - (1 - t) ** 3) - 2
        for at, tall in spikes:
            x = w / 2 + at * half
            high = h * tall * math.sin(math.pi * min(t * 1.15, 1.0)) * (1 - abs(at) * 0.45)
            if high < 2:
                continue
            d.polygon([(x - 4, h), (x, h - high), (x + 4, h)], fill=CRIMSON[3 if t > 0.6 else 2])
            d.polygon([(x - 1, h), (x, h - high * 0.7), (x + 2, h)], fill=CRIMSON[1 if t < 0.6 else 2])
        d.arc([w / 2 - half, h - 12, w / 2 + half, h + 12], 180, 360, fill=CRIMSON[0 if t < 0.4 else 1], width=2)
        out.append(img)
    return out


def save(name, frames):
    w, h = frames[0].size
    strip = Image.new("RGBA", (w * len(frames), h))
    for i, frame in enumerate(frames):
        strip.alpha_composite(frame, (i * w, 0))
    strip.save(os.path.join(HERE, name + ".png"))
    print(name, w, h, len(frames))


# Raka's three, drawn for him facing right, round a point at his chest.
save("tebas_1", arc(72, 64, 6, (24, 34), 40, -2.3, 1.1, 14, GOLD))
save("tebas_2", arc(72, 64, 6, (24, 32), 40, 1.3, -1.9, 13, GOLD))
save("tebas_3", streak(84, 22, 6, GOLD, 8))
# His: a wide sweep round his skirts and a long lunge, for facing right.
save("sapu", arc(176, 70, 7, (88, 26), 84, 3.5, -0.4, 24, CRIMSON, squash=0.42))
save("tusuk", streak(160, 30, 6, CRIMSON, 11))
save("percik", burst(56, 6, GOLD, 14))
save("tangkis", burst(48, 5, STEEL, 12))
save("tepis", burst(84, 7, STEEL, 20, ring=True))
save("luka", burst(52, 6, CRIMSON, 12))
save("banting", slam(150, 56, 8))
