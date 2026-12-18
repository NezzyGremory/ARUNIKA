"""Turns generated_originals/ into layer PNGs for build_ase.lua.

Unifies the palette, slices the prop sheets, splits the birdcage, derives the floor
tiles and parallax strips from generated art and renders the hand-made effects.
Usage: python build_castle.py <work_dir>
"""
import colorsys, json, math, random, sys
from pathlib import Path
from PIL import Image, ImageDraw

ROOT = Path(__file__).resolve().parent.parent
SRC = ROOT / "generated_originals"
WORK = Path(sys.argv[1])
WORK.mkdir(parents=True, exist_ok=True)
CLEAR = (0, 0, 0, 0)


def rgb(h):
    return tuple(int(h[i:i + 2], 16) for i in (0, 2, 4))


def ramp(s):
    return [rgb(h) for h in s.split()]


STONE = ramp("0d0a12 1a1420 2a1f2e 3b2b40 4f3a55 68506b 857087 a493a0 c4b2b8")
FIRE = ramp("2b0b16 4a0f1f 6e1524 981f28 c4302b e2532a f58a2c ffc14a ffe39a fff6d8")
WOOD = ramp("0d0a12 1a1410 33261e 4f3a28 6b4c34 8a6440")
MOSS = ramp("0d0a12 1e2418 33381f 4a4a2c 66603a")
IRON = ramp("0d0a12 1a1620 2a2632 3d3a48 56546a 767488 9a98aa")
SKY = ramp("0d0a12 1a1420 2a1028 2b0b16 3d0e1c 4a0f1f 6e1524 981f28 c4302b e2532a")


def lum(c):
    return 0.299 * c[0] + 0.587 * c[1] + 0.114 * c[2]


def nearest_l(r, value):
    return min(r, key=lambda c: abs(lum(c) - value))


def recolor(im, kind, gain=1.0):
    out = Image.new("RGBA", im.size, CLEAR)
    src, dst = im.load(), out.load()
    for y in range(im.height):
        for x in range(im.width):
            r, g, b, a = src[x, y]
            if a < 128:
                continue
            h, s, v = colorsys.rgb_to_hsv(r / 255, g / 255, b / 255)
            h *= 360
            value = lum((r, g, b))
            warm = (h < 38 or h > 345) and s > 0.6 and v > 0.5
            if kind == "banner":
                c = nearest_l(FIRE[:6], value * gain) if (h < 30 or h > 330) and s > 0.4 else nearest_l(IRON, value)
            elif kind == "tree":
                c = nearest_l(FIRE[:5], value * gain) if s > 0.5 and v > 0.25 else nearest_l(STONE[:4], value)
            elif warm:
                c = nearest_l(FIRE[2:5] if kind == "rim" else FIRE, value * 1.05)
            elif 60 < h < 170 and s > 0.2:
                c = nearest_l(MOSS, value * 0.85)
            elif kind == "wood" and 12 < h < 48 and s > 0.3:
                c = nearest_l(WOOD, value * gain)
            elif kind in ("iron", "wood") and s < 0.35:
                c = nearest_l(IRON, value * gain)
            else:
                c = nearest_l(STONE, value * gain)
            dst[x, y] = c + (255,)
    return out


def components(im, gap=2):
    """Bounding boxes of the separate objects in a sheet."""
    px = im.load()
    solid = {(x, y) for y in range(im.height) for x in range(im.width) if px[x, y][3] > 0}
    found = []
    while solid:
        stack = [solid.pop()]
        pts = []
        while stack:
            x, y = stack.pop()
            pts.append((x, y))
            for dx in range(-gap, gap + 1):
                for dy in range(-gap, gap + 1):
                    n = (x + dx, y + dy)
                    if n in solid:
                        solid.remove(n)
                        stack.append(n)
        if len(pts) < 40:
            continue
        xs, ys = [p[0] for p in pts], [p[1] for p in pts]
        obj = Image.new("RGBA", (max(xs) - min(xs) + 1, max(ys) - min(ys) + 1), CLEAR)
        for x, y in pts:
            obj.putpixel((x - min(xs), y - min(ys)), px[x, y])
        found.append(((min(ys) + max(ys)) // 2, min(xs), obj))
    return found


def load(name):
    return Image.open(SRC / f"{name}.png").convert("RGBA")


ASSETS = []  # (category, name, [(layer, image, visible)], frame_count, ms)


def add(category, name, layers, ms=100):
    """layers: list of (layer_name, [frames]) or (layer_name, image)."""
    norm = [(n, f if isinstance(f, list) else [f]) for n, f in layers]
    ASSETS.append((category, name, norm, ms))


def still(category, name, image, original=None):
    add(category, name, [("art", image)])


def trim(im):
    return im.crop(im.getbbox())


# ---------------------------------------------------------------- architecture
still("architecture", "arcade_ruin", trim(recolor(load("arcade_ruin"), "rim")))
still("architecture", "tower_spire", trim(recolor(load("tower_spire"), "stone", 0.85)))
still("architecture", "bridge_collapsed", trim(recolor(load("bridge_collapsed"), "stone", 0.8)))

keep = trim(recolor(load("keep_cathedral"), "stone"))
glow = Image.new("RGBA", keep.size, CLEAR)
for y in range(keep.height):
    for x in range(keep.width):
        p = keep.getpixel((x, y))
        if p[3] and p[:3] in FIRE[3:]:
            glow.putpixel((x, y), p)
add("architecture", "keep_cathedral", [("art", keep), ("emission_windows", glow)])


def split_sheet(sheet, kind, names, category, gain=1.0, gap=2):
    objs = components(load(sheet), gap)
    objs.sort(key=lambda o: (o[0] // 56, o[1]))
    print(sheet, len(objs), [o[2].size for o in objs])
    out = {}
    for i, (_, _, obj) in enumerate(objs):
        name = names[i] if i < len(names) else f"{sheet}_extra_{i}"
        out[name] = recolor(obj, kind, gain)
        if category:
            still(category, name, out[name])
    return out


walls = split_sheet("wall_gate_stairs_sheet", "stone",
                    ["wall_broken", "gate_portcullis", "stairs_rail", "stairs_low"], "architecture", 0.9, 1)
split_sheet("column_window_balcony_sheet", "stone",
            ["column_intact", "column_broken", "window_lancet_balcony"], "architecture", 0.68)

# ---------------------------------------------------------------- decorations
EMBLEM = [  # original mark: a broken eclipse ring, a four-point star, three falling drops
    "...XXXXX...",
    ".XX.....XX.",
    ".X...X...X.",
    "X....X....X",
    "X..XXXXX..X",
    "X....X.....",
    ".X...X...X.",
    ".XX.....XX.",
    "...XXXXX...",
    "...........",
    ".X...X...X.",
    ".X...X...X.",
    ".....X.....",
]
banners = split_sheet("banners_sheet", "banner", ["banner_a", "banner_b", "banner_c"], None)
for name, im in banners.items():
    emblem = Image.new("RGBA", im.size, CLEAR)
    # centre of the cloth: average x of the red pixels in the upper half
    reds = [x for y in range(im.height // 5, im.height // 2) for x in range(im.width)
            if im.getpixel((x, y))[:3] in FIRE[:6] and im.getpixel((x, y))[3]]
    cx, top = sum(reds) // len(reds), im.height // 5
    for dy, row in enumerate(EMBLEM):
        for dx, ch in enumerate(row):
            x, y = cx - 5 + dx, top + dy
            if ch == "X" and 0 <= x < im.width and y < im.height and im.getpixel((x, y))[3] \
                    and im.getpixel((x, y))[:3] in FIRE[:6]:
                shade = FIRE[7] if lum(im.getpixel((x, y))) > lum(FIRE[3]) else FIRE[6]
                emblem.putpixel((x, y), shade + (255,))
    add("decorations", name, [("cloth", im), ("emblem", emblem)])
    # Hung version for walls: rod and cloth without the standing pole, so nothing floats.
    both = im.copy()
    both.alpha_composite(emblem)
    red = {(x, y) for y in range(both.height) for x in range(both.width)
           if both.getpixel((x, y))[3] and both.getpixel((x, y))[:3] in FIRE}
    hung = Image.new("RGBA", both.size, CLEAR)
    for y in range(both.height):
        for x in range(both.width):
            if y < 12 or any((x + dx, y + dy) in red for dx in (-1, 0, 1) for dy in (-1, 0, 1)):
                hung.putpixel((x, y), both.getpixel((x, y)))
    add("decorations", f"{name}_hung", [("art", trim(hung))])

split_sheet("dead_trees_sheet", "tree", ["tree_dead_a", "tree_dead_b"], "decorations")
split_sheet("ground_props_sheet", "stone",
            ["rubble_pile", "rubble_gravel", "stone_blocks", "grass_dead_a", "grass_dead_b",
             "soil_dark", "ash_mound"], "courtyard", 0.55)

# ---------------------------------------------------------------- fire props (unlit)
holder_names = ["brazier_pillar", "torch_wall", "firewood_a", "fire_bowl", "torch_stand", "firewood_b"]
objs = components(load("fire_holders_sheet"))
objs.sort(key=lambda o: (o[0] // 56, o[1]))
for name, (_, _, src) in zip(holder_names, objs):
    im = recolor(src, "wood" if name.startswith("firewood") else "iron", 0.7 if name.startswith("firewood") else 0.9)
    if name in ("brazier_pillar", "torch_wall"):
        # the generator drew flames anyway: remove them so the animated fire can sit on top
        for y in range(im.height):
            for x in range(im.width):
                r, g, b, a = src.getpixel((x, y))
                if not a:
                    continue
                hue, sat, val = colorsys.rgb_to_hsv(r / 255, g / 255, b / 255)
                flame = val > 0.6 and sat > 0.35 and hue < 0.18
                if name == "torch_wall" and y < 17:
                    im.putpixel((x, y), CLEAR)
                elif name == "brazier_pillar" and (flame or (val > 0.85 and hue < 0.18 and sat > 0.15)):
                    im.putpixel((x, y), STONE[1] + (255,))
        im = trim(im)
    still("fire_props", name, im)

# ---------------------------------------------------------------- birdcage
cage = recolor(load("birdcage"), "iron", 0.95)
w, h = cage.size
box = cage.getbbox()
parts = {k: Image.new("RGBA", cage.size, CLEAR) for k in
         ("back_bars", "base", "front_bars", "dome", "door")}
original = load("birdcage")
base_top, dome_bottom = 144, 62
door = (71, 111, 108, 160)
for y in range(h):
    for x in range(w):
        p = cage.getpixel((x, y))
        if not p[3]:
            continue
        r, g, b, _ = original.getpixel((x, y))
        hue, sat, val = colorsys.rgb_to_hsv(r / 255, g / 255, b / 255)
        interior = 0.75 < hue < 0.95 and sat > 0.3 and val < 0.45
        if y >= base_top:
            key = "base"
        elif interior:
            key = "back_bars"
        elif y < dome_bottom:
            key = "dome"
        elif door[0] <= x < door[2] and door[1] <= y < door[3]:
            key = "door"
        else:
            key = "front_bars"
        parts[key].putpixel((x, y), p)
def shorten(im):  # drops 20 plain rows of bars so the cage fits a 240 px screen
    out = Image.new("RGBA", (im.width, im.height - 20), CLEAR)
    out.paste(im.crop((0, 0, im.width, 74)), (0, 0))
    out.paste(im.crop((0, 94, im.width, im.height)), (0, 74))
    return out


keys = ("back_bars", "base", "front_bars", "door", "dome")
both = Image.new("RGBA", cage.size, CLEAR)
for k in keys:
    both.alpha_composite(parts[k])
left_, top_, right_, bottom_ = shorten(both).getbbox()
add("birdcage", "birdcage", [(k, shorten(parts[k]).crop((left_, top_, right_, bottom_))) for k in keys])

# Gantry, widened and heightened so the cage fits: the two halves move apart, the beam
# gets a plain stretch of timber, the posts get a repeated slice and one chain is re-hung.
g = recolor(load("gantry"), "wood", 0.85)
chain = g.crop((63, 34, 114, 108))
for y in range(36, 190):
    for x in range(63, 114):
        g.putpixel((x, y), CLEAR)
CUT, TALL = 72, 8
tall = Image.new("RGBA", (g.width, g.height + TALL), CLEAR)
tall.paste(g.crop((0, 0, g.width, CUT + TALL)), (0, 0))
tall.paste(g.crop((0, CUT, g.width, g.height)), (0, CUT + TALL))
g = tall
EXTRA = 112
wide = Image.new("RGBA", (g.width + EXTRA, g.height), CLEAR)
mid = g.width // 2
beam = g.crop((66, 0, 81, 34))
for x in range(mid - 6, mid + EXTRA + 6, beam.width):
    wide.alpha_composite(beam, (x, 0))
wide.alpha_composite(g.crop((0, 0, mid - 6, g.height)), (0, 0))
wide.alpha_composite(g.crop((mid + 6, 0, g.width, g.height)), (mid + EXTRA + 6, 0))
floor_top = 195 + TALL
strip = g.crop((66, floor_top, 98, g.height))
for x in range(mid - 6, mid + EXTRA + 6, strip.width):
    wide.alpha_composite(strip.crop((0, 0, min(strip.width, mid + EXTRA + 6 - x), strip.height)), (x, floor_top))
wide.alpha_composite(chain, (wide.width // 2 - chain.width // 2, 34))
clean = Image.new("RGBA", wide.size, CLEAR)
for _, x0, obj in components(wide, 1):  # drops the specks left by clearing the old chains
    pts = [(x, y) for y in range(obj.height) for x in range(obj.width) if obj.getpixel((x, y))[3]]
    top = next(y for y in range(wide.height - obj.height + 1)
               if all(wide.getpixel((x0 + x, y + py)) == obj.getpixel((x, py)) for x, py in pts))
    clean.alpha_composite(obj, (x0, top))
still("birdcage", "gantry_chains", trim(clean))

# Stepped plinth: four courses cut from the generated masonry, each with a lit lip.
wall = recolor(load("bridge_collapsed"), "stone", 0.7).crop((0, 8, 64, 72))
for y in range(wall.height):
    for x in range(wall.width):
        if not wall.getpixel((x, y))[3] or wall.getpixel((x, y))[:3] in MOSS[1:]:
            wall.putpixel((x, y), STONE[3] + (255,))
STEPS, RISE = 3, 8
plinth = Image.new("RGBA", (208, STEPS * RISE), CLEAR)
for i in range(STEPS):
    width, y0 = 208 - (STEPS - 1 - i) * 24, i * RISE
    x0 = (208 - width) // 2
    for x in range(x0, x0 + width):
        for y in range(RISE):
            edge = x in (x0, x0 + width - 1)
            joint = (x - x0 + i * 11) % 22 == 0
            tone = STONE[0] if edge else STONE[6] if y == 0 else STONE[5] if y == 1 else \
                STONE[1] if y == RISE - 1 or joint else wall.getpixel((x % 64, (y0 + y) % 64))[:3]
            plinth.putpixel((x, y0 + y), tone + (255,))
still("birdcage", "plinth_steps", plinth)

# ---------------------------------------------------------------- hand-drawn masonry
# Drawn to match the generated stone: near-black joints, lit top/left edge, worn specks.
def block(im, x, y, w, h, base, seed, wrap=0):
    """One stone of w x h including its right and bottom joint."""
    r = random.Random(seed)

    def put(px_, py_, tone):
        if wrap:
            px_ %= wrap
        if 0 <= px_ < im.width and 0 <= py_ < im.height:
            im.putpixel((px_, py_), STONE[max(0, tone)] + (255,))

    for j in range(h):
        for i in range(w):
            if i == w - 1 or j == h - 1:
                tone = 0
            elif j == 0:
                tone = base + 1
            elif i == 0:
                tone = base + 1 if j < h * 0.7 else base
            elif j == h - 2 or i == w - 2:
                tone = base - 1
            else:
                tone = base
            put(x + i, y + j, tone)
    for i, j in ((0, 0), (w - 2, 0), (0, h - 2)):  # worn corners
        put(x + i, y + j, base - 1)
    for _ in range(max(1, w * h // 40)):
        if w > 5 and h > 4:
            i, j = r.randrange(1, w - 3), r.randrange(1, h - 2)
            tone = base + r.choice((-1, -1, 1))
            put(x + i, y + j, tone)
            put(x + i + 1, y + j + r.choice((0, 0, -1 if j > 1 else 0)), tone)


def course(im, y, h, cuts, base, seed, wrap):
    """Stones between the given joint positions, wrapping round the tile."""
    for k, x in enumerate(cuts):
        nxt = cuts[(k + 1) % len(cuts)] + (wrap if k == len(cuts) - 1 else 0)
        block(im, x, y, nxt - x, h, base, seed + k, wrap)


def surface_tile(cuts, seed):
    t = Image.new("RGBA", (16, 16), STONE[0] + (255,))
    course(t, 0, 6, cuts[0], 5, seed, 16)
    course(t, 6, 5, cuts[1], 3, seed + 20, 16)
    course(t, 11, 5, cuts[2], 3, seed + 40, 16)
    for x in range(16):  # walked-on lip
        if t.getpixel((x, 0))[:3] != STONE[0]:
            t.putpixel((x, 0), STONE[7] + (255,))
    return t


def fill_tile(cuts, seed):
    t = Image.new("RGBA", (16, 16), STONE[0] + (255,))
    course(t, 0, 8, cuts[0], 3, seed, 16)
    course(t, 8, 8, cuts[1], 2, seed + 20, 16)
    return t


def line(t, points, tone):
    t = t.copy()
    for x, y in points:
        t.putpixel((x, y), tone + (255,))
    return t


def tufts(t, spots, colors, seed):
    r = random.Random(seed)
    t = t.copy()
    for x, y in spots:
        for dx, dy in ((0, 0), (1, 0), (-1, 1), (0, 1), (1, 1), (2, 1), (0, 2)):
            if 0 <= x + dx < 16 and 0 <= y + dy < 16 and r.random() < 0.8:
                t.putpixel((x + dx, y + dy), r.choice(colors) + (255,))
    return t


CUTS = [([2, 11], [6, 14], [1, 9]), ([4, 12], [0, 9], [5, 13]),
        ([1, 8], [4, 11], [7, 15]), ([5, 14], [2, 10], [0, 8])]
top = [surface_tile(c, 100 + i) for i, c in enumerate(CUTS)]
low = [fill_tile(((2, 10), (6, 14)), 200), fill_tile(((5, 13), (1, 9)), 300),
       fill_tile(((0, 9), (4, 12)), 400), fill_tile(((7, 15), (3, 11)), 500)]
crack_pts = [(7, 0), (7, 1), (8, 2), (8, 3), (7, 4), (7, 5), (8, 6), (9, 7), (9, 8), (8, 9), (9, 10)]
broken_top = top[1].copy()
for x, depth in zip(range(4, 13), (1, 2, 4, 5, 5, 3, 4, 2, 1)):
    for y in range(depth):
        broken_top.putpixel((x, y), CLEAR)
    broken_top.putpixel((x, depth), STONE[0] + (255,))
burnt = tufts(top[2], [(2, 0), (6, 0), (9, 1), (12, 0)], [STONE[0], STONE[1], STONE[2]], 4)
tiles = [top[0], top[1], line(top[0], crack_pts, STONE[0]), broken_top,
         tufts(top[3], [(1, 0), (7, 0), (12, 0), (3, 2)], MOSS[1:4], 3),
         line(burnt, [(5, 1), (10, 2)], FIRE[4]),
         tufts(top[3], [(2, 0), (5, 0), (10, 0)], [STONE[6], STONE[7], STONE[8]], 6), top[2],
         low[0], low[1], low[2], line(low[3], crack_pts, STONE[0]),
         tufts(low[0], [(3, 3), (10, 9)], MOSS[1:3], 7),
         tufts(low[1], [(2, 2), (7, 7), (11, 11), (4, 12)], WOOD[1:3], 8),
         line(low[2], crack_pts[2:8], STONE[0]),
         line(low[3], [(3, 4), (4, 4), (11, 10)], FIRE[3])]
sheet = Image.new("RGBA", (128, 32), CLEAR)
for i, t in enumerate(tiles):
    sheet.paste(t, ((i % 8) * 16, (i // 8) * 16))
still("courtyard", "floor_tiles_16", sheet)

# ---------------------------------------------------------------- background
sky = load("sky_blood_moon")
px = sky.load()
for _ in range(2):  # the generator added stars; replace small bright dots by their surround
    for y in range(3, sky.height - 3):
        for x in range(3, sky.width - 3):
            around = [px[x + dx, y + dy] for dx, dy in
                      ((-3, 0), (3, 0), (0, -3), (0, 3), (-2, -2), (2, 2), (-2, 2), (2, -2))]
            med = sorted(around, key=lum)[3]
            if lum(px[x, y]) - lum(med) > 45 and sum(lum(a) > lum(px[x, y]) - 30 for a in around) <= 1:
                px[x, y] = med
skyc = Image.new("RGBA", sky.size)
for y in range(sky.height):
    for x in range(sky.width):
        p = px[x, y]
        c = min(SKY, key=lambda s: sum((s[i] - p[i]) ** 2 for i in range(3)))
        skyc.putpixel((x, y), c + (255,))
still("background", "sky_blood_moon", skyc)


def layer_of(name):
    for _, n, layers, _ in ASSETS:
        if n == name:
            return layers[0][1][0]
    raise KeyError(name)


def strip_of(width, height, pieces, fill):
    out = Image.new("RGBA", (width, height), CLEAR)
    for name, x, drop, flip in pieces:
        im = layer_of(name)
        if flip:
            im = im.transpose(Image.FLIP_LEFT_RIGHT)
        for wx in (x - width, x, x + width):  # wraps, so the strip repeats seamlessly
            if -im.width < wx < width:
                out.alpha_composite(im, (max(wx, 0), height - im.height + drop), (max(-wx, 0), 0))
    for y in range(height - 16, height):
        for x in range(width):
            out.putpixel((x, y), fill + (255,))
    return out


# Far skyline: three hazy tones, lit from the left (the moon).
FAR_D, FAR_M, FAR_L, FAR_E = rgb("38101f") + (255,), rgb("4a1426") + (255,), rgb("641c2e") + (255,), FIRE[5] + (255,)
SKY_W, SKY_H = 512, 176
far = Image.new("RGBA", (SKY_W * 3, SKY_H), CLEAR)
d = ImageDraw.Draw(far)


def body(x, y, w, seed):
    r = random.Random(seed)
    d.rectangle([x, y, x + w - 1, SKY_H], fill=FAR_M)
    d.line([x, y, x, SKY_H], fill=FAR_L)
    d.rectangle([x + w - max(2, w // 4), y, x + w - 1, SKY_H], fill=FAR_D)
    for yy in range(y + 4, SKY_H - 18, 7):  # masonry courses
        for xx in range(x + 2, x + w - w // 4 - 2, 5):
            if r.random() < 0.35:
                d.line([xx, yy, xx + 2, yy], fill=FAR_D)


def lancet(x, y, h, lit):
    c = FAR_E if lit else FAR_D
    d.rectangle([x, y + 2, x + 2, y + h], fill=c)
    d.point([(x + 1, y), (x, y + 1), (x + 1, y + 1), (x + 2, y + 1)], fill=c)


def cone(cx, y, half, h):
    d.polygon([(cx - half, y), (cx, y - h), (cx, y)], fill=FAR_L)
    d.polygon([(cx, y - h), (cx + half, y), (cx, y)], fill=FAR_D)
    for yy in range(y - 3, y - h + 4, -4):
        span = int(half * (yy - (y - h)) / h)
        d.line([cx - span, yy, cx + span, yy], fill=FAR_M)
    d.line([cx, y - h - 6, cx, y - h], fill=FAR_M)
    d.line([cx - 2, y - h - 4, cx + 2, y - h - 4], fill=FAR_M)


def battlements(x, y, w):
    for xx in range(x, x + w - 2, 6):
        d.rectangle([xx, y - 4, xx + 2, y], fill=FAR_M)
        d.point((xx, y - 4), fill=FAR_L)


def tower(x, y, w, roof, lit, seed):
    body(x, y, w, seed)
    d.rectangle([x - 2, y, x + w + 1, y + 3], fill=FAR_M)
    d.line([x - 2, y, x + w + 1, y], fill=FAR_L)
    if roof:
        cone(x + w // 2, y, w // 2 + 2, roof)
    else:
        battlements(x - 2, y, w + 4)
    for row, yy in enumerate(range(y + 10, SKY_H - 34, 22)):
        lancet(x + w // 2 - 1, yy, 8, lit and row == 0)


def broken(x, y, w, seed):
    r = random.Random(seed)
    body(x, y, w, seed)
    for xx in range(x, x + w, 3):
        d.rectangle([xx, y, xx + 2, y + r.randrange(1, 16)], fill=CLEAR)
    lancet(x + w // 2 - 1, y + 22, 9, False)


def hall(x, y, w, gable, seed):
    body(x, y, w, seed)
    d.polygon([(x - 1, y), (x + w // 2, y - gable), (x + w // 2, y)], fill=FAR_L)
    d.polygon([(x + w // 2, y - gable), (x + w, y), (x + w // 2, y)], fill=FAR_M)
    d.line([x - 1, y, x + w // 2, y - gable, x + w, y], fill=FAR_L)
    cx, cy = x + w // 2, y - gable // 3
    d.ellipse([cx - 5, cy - 5, cx + 5, cy + 5], fill=FAR_D)
    for dx, dy in ((0, -3), (0, 3), (-3, 0), (3, 0), (0, 0), (-2, -2), (2, 2), (-2, 2), (2, -2)):
        d.point((cx + dx, cy + dy), fill=FAR_E)
    for k, xx in enumerate(range(x + 6, x + w - 8, 10)):
        lancet(xx, y + 10, 14, k % 3 == 1)
        d.polygon([(xx - 4, SKY_H), (xx - 4, y + 34), (xx - 2, y + 30), (xx - 2, SKY_H)], fill=FAR_L)


for off in (0, SKY_W, SKY_W * 2):
    for x in range(off, off + SKY_W, 64):  # curtain wall behind everything
        body(x, 136, 64, 7)
        battlements(x, 136, 64)
    broken(off + 8, 96, 22, 1)
    tower(off + 46, 82, 18, 30, True, 2)
    hall(off + 66, 104, 54, 26, 3)
    tower(off + 120, 66, 14, 36, False, 4)
    tower(off + 158, 114, 30, 0, False, 5)
    broken(off + 206, 108, 30, 6)
    tower(off + 262, 90, 12, 24, False, 8)
    tower(off + 280, 58, 24, 40, True, 9)
    hall(off + 306, 98, 62, 30, 10)
    tower(off + 368, 78, 16, 28, False, 11)
    broken(off + 414, 92, 18, 12)
    tower(off + 446, 102, 26, 0, True, 13)
    tower(off + 484, 80, 13, 32, False, 14)
still("background", "skyline_far", far.crop((SKY_W, 0, SKY_W * 2, SKY_H)))

# Mid walls: the same stones as the foreground, two steps darker.
MW, MH = 512, 160


def wall(canvas, x0, x1, profile, base, seed):
    """Courses of stones from the ground up to a ragged top."""
    r = random.Random(seed)
    for row, y in enumerate(range(MH - 8, 0, -8)):
        x = x0 - (row % 2) * 7
        while x < x1:
            w = r.randrange(11, 18)
            left, right = max(x, x0), min(x + w, x1)
            if right - left > 3 and y >= profile((left + right) // 2):
                tone = base - (1 if r.random() < 0.2 else 0)
                block(canvas, left, y, right - left, 8, tone, r.randrange(1 << 30))
            x += w


def arch(canvas, cx, spring, half, base):
    """A pointed opening with a ring of voussoirs."""
    dr = ImageDraw.Draw(canvas)

    def shape(grow):
        hw, rise = half + grow, int(half * 1.25) + grow
        pts = [(cx - hw, MH)]
        for k in range(9):
            t = k / 8
            pts.append((cx - round(hw * (1 - t ** 1.7)), spring - round(rise * t ** 0.75)))
        pts += [(2 * cx - px_, py_) for px_, py_ in reversed(pts)]
        return pts

    ring = shape(6)
    dr.polygon(ring, fill=STONE[base] + (255,), outline=STONE[0] + (255,))
    dr.line(ring[1:10], fill=STONE[base + 1] + (255,))
    inner = shape(0)
    for k in range(2, len(ring) - 1, 2):
        dr.line([ring[k], inner[k]], fill=STONE[0] + (255,))
    dr.polygon(inner, fill=CLEAR, outline=STONE[0] + (255,))


def jagged(points, seed):
    r = random.Random(seed)
    steps = {x: r.choice((0, 0, 8, -8)) for x in range(-32, MW + 32, 12)}

    def height(x):
        for (ax, ay), (bx, by) in zip(points, points[1:]):
            if ax <= x <= bx:
                return ay + (by - ay) * (x - ax) / max(1, bx - ax) + steps.get(x // 12 * 12, 0)
        return MH

    return height


walls = Image.new("RGBA", (MW, MH), CLEAR)
wall(walls, 0, MW, jagged([(0, 126), (MW, 126)], 1), 2, 11)
wall(walls, 6, 132, jagged([(6, 72), (50, 46), (96, 54), (132, 104)], 2), 3, 12)
arch(walls, 44, 108, 17, 3)
arch(walls, 94, 112, 13, 3)
for k in range(9):  # stairs climbing to the gatehouse
    wall(walls, 140 + k * 9, 222, lambda x, k=k: 142 - k * 6, 2, 30 + k)
wall(walls, 222, 306, lambda x: 58, 3, 13)
for x in range(222, 300, 20):
    block(walls, x, 50, 12, 14, 3, x)
arch(walls, 264, 106, 19, 3)
wall(walls, 306, 322, jagged([(306, 30), (322, 36)], 4), 3, 14)
wall(walls, 338, 500, jagged([(338, 112), (372, 70), (420, 84), (470, 60), (500, 118)], 5), 3, 15)
for cx in (382, 426, 470):
    arch(walls, cx, 116, 13, 3)
for x, height in ((128, 92), (330, 108)):  # lone columns
    for y in range(MH - 8, MH - height, -8):
        block(walls, x, y, 14, 8, 3, y * 7 + x)
    block(walls, x - 3, MH - height - 2, 20, 8, 4, x)
r = random.Random(21)
solid = [(x, y) for x in range(2, MW - 6) for y in range(2, MH - 6)
         if walls.getpixel((x, y))[3] and not walls.getpixel((x, y - 2))[3]]
for x, y in r.sample(solid, 46):  # dead ivy hanging from the broken tops
    for k in range(r.randrange(4, 16)):
        xx, yy = x + (k // 3 % 2), y + k
        if xx < MW and yy < MH and walls.getpixel((xx, yy))[3]:
            walls.putpixel((xx, yy), MOSS[1 + (k % 4 == 0)] + (255,))
for y in range(MH - 8, MH):
    for x in range(MW):
        walls.putpixel((x, y), STONE[1] + (255,))
still("background", "walls_mid", walls)


def flatten(im, dark, mid, light):
    """Atmospheric perspective: collapse an asset to three hazy tones."""
    out = Image.new("RGBA", im.size, CLEAR)
    for y in range(im.height):
        for x in range(im.width):
            p = im.getpixel((x, y))
            if p[3]:
                v = lum(p)
                out.putpixel((x, y), (dark if v < 45 else (mid if v < 90 else light)) + (255,))
    return out


still("background", "trees_far", flatten(strip_of(384, 144, [("tree_dead_a", 20, 4, False),
      ("tree_dead_b", 190, 20, True), ("tree_dead_a", 300, 40, True)], STONE[1]),
      STONE[0], STONE[1], STONE[2]))

# ---------------------------------------------------------------- hand-made effects
BAYER = [[0, 8, 2, 10], [12, 4, 14, 6], [3, 11, 1, 9], [15, 7, 13, 5]]


def dither(x, y, level):
    return level > (BAYER[y % 4][x % 4] + 0.5) / 16


def puff(im, cx, cy, r, color, alpha, density):
    for y in range(int(cy - r), int(cy + r) + 1):
        for x in range(int(cx - r), int(cx + r) + 1):
            d = math.hypot(x - cx, y - cy) / max(r, 0.1)
            if d <= 1 and 0 <= x < im.width and 0 <= y < im.height:
                if d < 0.62 or dither(x, y, density * (1.6 - d)):
                    im.putpixel((x, y), color + (alpha,))


def smoke(w, h, n_frames, count, radius, alpha, seed):
    r = random.Random(seed)
    seeds = [(i / count, r.uniform(-1, 1), r.uniform(0.8, 1.2)) for i in range(count)]
    frames = []
    for f in range(n_frames):
        im = Image.new("RGBA", (w, h), CLEAR)
        for phase, side, size in seeds:
            t = (phase + f / n_frames) % 1
            x = w / 2 + side * w * 0.16 * t + math.sin(t * 5 + side * 3) * 3
            y = h - 6 - t * (h - 14)
            rr = (2 + radius * t) * size
            fade = max(0.0, 1 - t)
            puff(im, x, y, rr, STONE[5 if t < 0.45 else 6], int(alpha * min(1, fade * 1.4)), fade)
        frames.append(im)
    return frames


def particles(w, h, n_frames, count, colors, direction, seed, sway=3.0, long=False):
    """Looping drifting specks; each travels a whole number of canvas heights."""
    r = random.Random(seed)
    ps = [(r.randrange(w), r.randrange(h), r.choice((1, 1, 2)), r.uniform(0, 6.3), r.choice(colors))
          for _ in range(count)]
    frames = []
    for f in range(n_frames):
        t = f / n_frames
        im = Image.new("RGBA", (w, h), CLEAR)
        for x0, y0, k, ph, c in ps:
            y = int(y0 + direction * k * h * t) % h
            x = int(round(x0 + math.sin(t * math.tau + ph) * sway)) % w
            if math.sin(t * math.tau * 3 + ph * 2) < -0.75:
                continue
            a = 255 if direction > 0 else int(255 * min(1, y / (h * 0.5) + 0.15))
            im.putpixel((x, y), c + (a,))
            if long and k == 2 and y + 1 < h:
                im.putpixel((x, y + 1), c + (a // 2,))
        frames.append(im)
    return frames


def sparks(n_frames, seed):
    r = random.Random(seed)
    ps = [(r.uniform(-1.3, 1.3), r.uniform(-3.4, -1.2)) for _ in range(14)]
    frames = []
    for f in range(n_frames):
        im = Image.new("RGBA", (48, 48), CLEAR)
        for vx, vy in ps:
            for tail, c in ((0, FIRE[8]), (1, FIRE[5])):
                t = f - tail * 0.7
                if t < 0:
                    continue
                x, y = int(24 + vx * t * 1.6), int(34 + vy * t + 0.22 * t * t)
                if 0 <= x < 48 and 0 <= y < 48 and f < n_frames - 1:
                    im.putpixel((x, y), c + (255,))
        frames.append(im)
    return frames


def glow(size_w, size_h, color, peak, n_frames, amount, seed):
    """Stepped, dithered light pool; 'amount' is how much it flickers."""
    r = random.Random(seed)
    frames = []
    for f in range(n_frames):
        k = 1 - amount * (0.5 + 0.5 * math.sin(f / n_frames * math.tau * 2)) - r.uniform(0, amount / 2)
        im = Image.new("RGBA", (size_w, size_h), CLEAR)
        for y in range(size_h):
            for x in range(size_w):
                d = math.hypot((x - size_w / 2) / (size_w / 2 * k), (y - size_h / 2) / (size_h / 2 * k))
                if d >= 1:
                    continue
                level = (1 - d) * 4
                step = int(level) + (1 if dither(x, y, level - int(level)) else 0)
                if step:
                    im.putpixel((x, y), color + (int(peak * step / 4),))
        frames.append(im)
    return frames


def haze(n_frames):
    r = random.Random(12)
    blobs = [(r.randrange(192), r.uniform(20, 34), r.uniform(5, 11)) for _ in range(22)]
    frames = []
    for f in range(n_frames):
        im = Image.new("RGBA", (192, 40), CLEAR)
        for x0, y0, rr in blobs:
            x = (x0 + 192 * f / n_frames) % 192
            for wx in (x - 192, x, x + 192):
                puff(im, wx, y0, rr, STONE[5], 46, 0.35)
        frames.append(im)
    return frames


def rays(n_frames):
    frames = []
    for f in range(n_frames):
        k = 0.8 + 0.2 * math.sin(f / n_frames * math.tau)
        im = Image.new("RGBA", (96, 128), CLEAR)
        for y in range(128):
            for x in range(96):
                u = x - y * 0.32
                band = 1 if 8 < u < 18 or 30 < u < 36 or 46 < u < 60 else 0
                level = (1 - y / 128) * k
                if band and dither(x, y, level):
                    im.putpixel((x, y), FIRE[5] + (38,))
        frames.append(im)
    return frames


def fx(category, name, frames, ms, layer="art"):
    add(category, name, [(layer, frames)], ms)


fx("vfx/smoke", "smoke_rising", smoke(40, 80, 16, 8, 6, 190, 1), 110)
fx("vfx/smoke", "smoke_thick", smoke(56, 80, 16, 14, 9, 235, 2), 120)
fx("vfx/smoke", "haze_ground_loop", haze(48), 160)
fx("vfx/embers", "embers_rising", particles(64, 96, 24, 22, [FIRE[6], FIRE[7], FIRE[5]], -1, 3, long=True), 90, "emission")
fx("vfx/embers", "sparks_burst", sparks(12, 4), 60, "emission")
fx("vfx/embers", "ash_falling", particles(128, 128, 48, 46, [STONE[6], STONE[7], STONE[5]], 1, 5, 5.0), 120)
fx("vfx/atmosphere", "motes_supernatural", particles(64, 64, 32, 14, [FIRE[4], rgb("b06ac4"), FIRE[9]], -1, 6, 6.0), 130, "emission")
fx("vfx/atmosphere", "glow_red_pulse", glow(96, 96, FIRE[4], 90, 16, 0.14, 7), 130, "emission")
fx("vfx/atmosphere", "glow_fire_flicker", glow(112, 80, FIRE[6], 96, 8, 0.1, 8), 90, "emission")
fx("vfx/atmosphere", "light_rays_red", rays(16), 140, "emission")

# ---------------------------------------------------------------- VfxSmith fire sheets
for name in ("torch", "brazier", "campfire", "candle"):
    base = SRC / "vfxsmith" / f"vfxsmith_{name}"
    sheet = Image.open(f"{base}.png").convert("RGBA")
    meta = json.load(open(f"{base}.json"))["frames"]
    body, light, hot = [], [], []
    for fr in meta[::2]:  # 30 fps -> 15 fps
        r = fr["frame"]
        cell = sheet.crop((r["x"], r["y"], r["x"] + r["w"], r["y"] + r["h"]))
        b, l, e = (Image.new("RGBA", cell.size, CLEAR) for _ in range(3))
        for y in range(cell.height):
            for x in range(cell.width):
                p = cell.getpixel((x, y))
                if p[3] >= 200:
                    b.putpixel((x, y), p[:3] + (255,))
                    if p[0] > 200 and p[0] - p[2] > 60:
                        e.putpixel((x, y), p[:3] + (255,))
                elif p[3] > 12:
                    # smooth halo and smoke, stepped to a few alpha levels
                    l.putpixel((x, y), p[:3] + (min(180, (p[3] + 12) // 24 * 24),))
        body.append(b)
        light.append(l)
        hot.append(e)
    add("vfx/fire", f"fire_{name}", [("glow_smoke", light), ("body", body), ("emission", hot)], 66)
    if name == "torch":  # flame without the bracket, to stand on the torch stand
        top = lambda frames: [f.crop((0, 0, 72, 74)) for f in frames]
        add("vfx/fire", "fire_flame_small", [("body", top(body)), ("emission", top(hot))], 66)
    if name == "brazier":  # flame without the tripod, to stand on the unlit braziers and bowls
        cut = lambda frames: [f.crop((0, 0, 112, 106)) for f in frames]
        halo = cut(light)
        for f in halo:  # fade the halo out in steps so the crop leaves no straight edge
            for y in range(70, 106):
                for x in range(112):
                    r, g, b, a = f.getpixel((x, y))
                    if a:
                        f.putpixel((x, y), (r, g, b, int(a * (105 - y) / 36) // 12 * 12))
        add("vfx/fire", "fire_flame_open", [("glow_smoke", halo), ("body", cut(body)),
                                            ("emission", cut(hot))], 66)

# ---------------------------------------------------------------- write layer PNGs
manifest = []
for category, name, layers, ms in ASSETS:
    d = WORK / name
    d.mkdir(exist_ok=True)
    for lname, frames in layers:
        for i, im in enumerate(frames):
            im.save(d / f"{lname}_{i}.png")
    size = layers[0][1][0].size
    manifest.append({"category": category, "name": name, "w": size[0], "h": size[1],
                     "frames": len(layers[0][1]), "ms": ms, "layers": [l for l, _ in layers]})
(WORK / "manifest.tsv").write_text("".join(
    f"{m['category']}\t{m['name']}\t{m['w']}\t{m['h']}\t{m['frames']}\t{m['ms']}\t{','.join(m['layers'])}\n"
    for m in manifest))
(ROOT / "exports").mkdir(exist_ok=True)
(ROOT / "exports" / "manifest.json").write_text(json.dumps(manifest, indent=1))
print(len(manifest), "assets")
