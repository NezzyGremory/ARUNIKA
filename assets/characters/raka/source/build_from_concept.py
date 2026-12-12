"""Seed art: cuts the frames from the concept sheet and reduces them to native pixel size.

Usage: python build_from_concept.py <concept.png> <empty output folder>
Writes one 48x64 PNG per frame. build_aseprite.lua then assembles raka.aseprite.
After that the .aseprite file is the source of truth; edit it, not these frames.
Needs numpy, Pillow and scipy.
"""
import sys

import numpy as np
from PIL import Image
from scipy import ndimage

SHEET = sys.argv[1]
OUT = sys.argv[2]
TARGET_H = 52  # standing height in pixels on the 64 px canvas

sheet = np.asarray(Image.open(SHEET).convert("RGB")).astype(float)

# name: (box, frame count). Boxes stop above each row's grey ground line.
ROWS = {
    "idle": ((515, 128, 818, 283), 4),
    "walk": ((895, 128, 1496, 283), 8),
    "run": ((518, 368, 1022, 503), 6),
    "jump": ((1083, 358, 1408, 505), 3),
    "fall": ((525, 588, 750, 746), 2),
    "interact": ((1225, 596, 1430, 747), 2),
}


def silhouette(crop):
    """Everything that is not the flat backdrop or the soft grey ground line."""
    hi, lo = crop.max(axis=2), crop.min(axis=2)
    backdrop = (lo > 180) & (hi - lo < 22)
    shadow = (lo > 110) & (hi < 185) & (hi - lo < 30)
    outside = ndimage.label(backdrop | shadow)[0]
    border = set(np.concatenate([outside[0], outside[-1], outside[:, 0], outside[:, -1]])) - {0}
    return ~np.isin(outside, list(border))


def split(name):
    (x0, y0, x1, y1), count = ROWS[name]
    crop = sheet[y0:y1, x0:x1]
    mask = silhouette(crop)
    labels, total = ndimage.label(mask, structure=np.ones((3, 3)))
    sizes = ndimage.sum(mask, labels, range(1, total + 1))
    keep = [i + 1 for i in np.argsort(sizes)[::-1][:count]]
    boxes = ndimage.find_objects(labels)
    keep.sort(key=lambda i: boxes[i - 1][1].start)
    frames = []
    for i in keep:
        ys, xs = boxes[i - 1]
        frames.append((crop[ys, xs], labels[ys, xs] == i))
    return frames


frames = {name: split(name) for name in ROWS}
scale = TARGET_H / np.median([f[0].shape[0] for f in frames["idle"]])

# One shared palette for every frame, so colours cannot flicker between them.
pixels = np.concatenate([rgb[m] for fs in frames.values() for rgb, m in fs]).astype(np.uint8)
quantised = Image.fromarray(pixels[None, :, :]).quantize(colors=22, method=Image.Quantize.MEDIANCUT, kmeans=4)
palette = np.array(quantised.getpalette()[: 22 * 3], float).reshape(-1, 3)
palette = np.vstack([palette, [[236,236,236],[190,192,200],[244,198,158],[24,22,30]]])
luma = palette @ [0.299, 0.587, 0.114]
ink = int(np.argmin(luma))


def nearest(rgb):
    return ((rgb[..., None, :] - palette) ** 2).sum(axis=-1).argmin(axis=-1)


def reduce(rgb, mask):
    """Each output pixel takes the commonest palette colour of its source block."""
    h, w = mask.shape
    oh, ow = max(1, round(h * scale)), max(1, round(w * scale))
    index = nearest(rgb)
    ys = np.linspace(0, h, oh + 1)
    xs = np.linspace(0, w, ow + 1)
    out = np.full((oh, ow), -1)
    for j in range(oh):
        for i in range(ow):
            a, b = int(ys[j]), max(int(ys[j]) + 1, int(round(ys[j + 1])))
            c, d = int(xs[i]), max(int(xs[i]) + 1, int(round(xs[i + 1])))
            m = mask[a:b, c:d]
            if m.mean() < 0.45:
                continue
            votes = np.bincount(index[a:b, c:d][m], minlength=len(palette)).astype(float)
            votes[luma < 60] *= 1.25  # keep thin dark lines: glasses, eyes, outline
            out[j, i] = votes.argmax()
    # Darken any light pixel left on the silhouette edge so the outline is unbroken.
    solid = out >= 0
    edge = solid & ~ndimage.binary_erosion(solid)
    for j, i in zip(*np.nonzero(edge)):
        if luma[out[j, i]] > 70:
            out[j, i] = ink
    return out


def to_canvas(index):
    """Feet on the bottom row, jacket centred, so the body does not jitter."""
    canvas = np.zeros((64, 48, 4), np.uint8)
    solid = index >= 0
    colour = palette[np.clip(index, 0, None)]
    yellow = solid & (colour[..., 0] > 150) & (colour[..., 1] > 100) & (colour[..., 2] < 110)
    centre = np.nonzero(yellow)[1].mean()
    h, w = index.shape
    left = int(round(24 - centre))
    top = 64 - h
    for j, i in zip(*np.nonzero(solid)):
        x, y = i + left, j + top
        if not (0 <= x < 48 and 0 <= y < 64):
            raise SystemExit(f"pixel outside canvas at {x},{y}")
        canvas[y, x] = [*palette[index[j, i]].astype(int), 255]
    return canvas


HEAD_ROWS = 20
# Hand-painted 3/4 face, facing right. H hair, s skin, d shade, R rim, w glass, e eye, k outline.
FACE = [
    "HsHsssHsssk.",
    "ssRRssssRRsk",
    "sRweRRRRweRk",
    "dRseRssRseRk",
    "dsRRssssRRsk",
    ".dssssssssk.",
    "..ddssssdk..",
    "....kkkkk...",
]
FACE_COLOURS = {
    "H": (24, 22, 30), "s": (244, 198, 158), "d": (196, 146, 120), "R": (58, 50, 68),
    "w": (240, 244, 250), "e": (20, 16, 24), "k": (24, 22, 30),
}


def top_of(canvas):
    return int(np.nonzero(canvas[..., 3].any(axis=1))[0][0])


def head_centre(canvas):
    t = top_of(canvas)
    return float(np.nonzero(canvas[t:t + 12, :, 3])[1].mean())


def skin_mask(canvas):
    r, g, b = [canvas[..., k].astype(int) for k in range(3)]
    return (canvas[..., 3] > 0) & (r > 180) & (g > 140) & (b > 110) & (r - b > 20)


def add_glasses(canvas):
    t = top_of(canvas)
    skin = skin_mask(canvas)[t:t + HEAD_ROWS]
    rows = [j for j in range(skin.shape[0]) if skin[j].sum() >= 4]
    front = max(np.nonzero(skin[j])[0].max() for j in rows[:5])
    y0, x0 = t + rows[0] - 1, int(front) - 10
    for j, line in enumerate(FACE):
        for i, key in enumerate(line):
            if key != ".":
                canvas[y0 + j, x0 + i] = [*FACE_COLOURS[key], 255]
    return canvas


def with_head(canvas, head):
    """Replace a frame's head with the reference head, at the frame's own position."""
    out = canvas.copy()
    t, ht = top_of(canvas), top_of(head)
    dx = int(round(head_centre(canvas) - head_centre(head)))
    out[t:t + HEAD_ROWS] = 0
    for j in range(HEAD_ROWS):
        for i in range(48):
            if head[ht + j, i, 3] and 0 <= i + dx < 48:
                out[t + j, i + dx] = head[ht + j, i]
    return out


def lower_upper_body(canvas, waist):
    """Breathing: everything above the waist sinks one pixel."""
    out = canvas.copy()
    upper = canvas[:waist]
    out[:waist] = 0
    out[1:waist + 1][upper[..., 3] > 0] = upper[upper[..., 3] > 0]
    return out


def sway_hair(canvas):
    """The top four rows of hair drift one pixel back."""
    out = canvas.copy()
    t = top_of(canvas)
    out[t:t + 4] = np.roll(canvas[t:t + 4], -1, axis=1)
    return out


def peer(canvas):
    """Head leans one pixel forward and down, as when looking closely."""
    out = canvas.copy()
    t = top_of(canvas)
    head = canvas[t:t + HEAD_ROWS]
    out[t:t + HEAD_ROWS] = 0
    mask = head[..., 3] > 0
    mask[-2:] = False
    out[t:t + HEAD_ROWS][-2:] = head[-2:]
    shifted = np.zeros_like(head)
    shifted[mask] = head[mask]
    shifted = np.roll(shifted, (1, 1), axis=(0, 1))
    region = out[t:t + HEAD_ROWS]
    region[shifted[..., 3] > 0] = shifted[shifted[..., 3] > 0]
    return out


cut = {name: [to_canvas(reduce(rgb, mask)) for rgb, mask in fs] for name, fs in frames.items()}
upright = add_glasses(cut["idle"][0].copy())
leaning = add_glasses(cut["run"][0].copy())

base = with_head(cut["idle"][0], upright)
sunk = lower_upper_body(base, top_of(base) + 34)
final = {
    "idle": [base, sunk, sway_hair(sunk), sway_hair(base)],
    "walk": [with_head(c, upright) for c in cut["walk"]],
    "run": [with_head(c, leaning) for c in cut["run"]],
    "jump": [with_head(c, leaning) for c in cut["jump"]],
    "fall": [with_head(c, leaning) for c in cut["fall"]],
}
look = with_head(cut["interact"][0], upright)
final["interact"] = [look, peer(look)]

for name, row in final.items():
    for n, canvas in enumerate(row):
        Image.fromarray(canvas).save(f"{OUT}/{name}_{n}.png")
print("frames", {k: len(v) for k, v in final.items()})
