"""Raka on his guard (the Murkala encounter): raka_waspada.aseprite and its sheet.

His own pixels, posed again: knees bent, chest and head leading, brows down, coat and
hair thrown further back. raka.aseprite's exports are only read.

    python build_waspada.py
"""
import json
import math
import os
import subprocess
import tempfile
from collections import Counter

from PIL import Image, ImageDraw

HERE = os.path.dirname(os.path.abspath(__file__))
EXPORTS = os.path.join(HERE, "..", "exports")
ASEPRITE = os.environ.get("ASEPRITE_BIN", r"C:\Aseprite\Aseprite.exe")
W, H = 48, 64
NECK, HIP = 33, 49

# What he has on: the sheet read, the name written, and the colours of what trails behind.
OUTFITS = [("raka_sheet", "raka_waspada", True), ("raka_santai_sheet", "raka_waspada_santai", False)]
IDLE, WALK, RUN, JUMP = [], [], [], []
JACKET = True


def read(sheet_name):
    sheet = Image.open(os.path.join(EXPORTS, sheet_name + ".png")).convert("RGBA")
    cells = [sheet.crop((i * W, 0, i * W + W, H)) for i in range(sheet.width // W)]
    IDLE[:], WALK[:], RUN[:], JUMP[:] = cells[0:8], cells[8:16], cells[16:22], cells[22:25]

INK = (14, 14, 21, 255)
COAT = [(248, 216, 120, 255), (239, 191, 71, 255), (168, 121, 46, 255)]


def shifted(cell, rows, dx, dy, onto):
    """Draws rows[0]..rows[1] of cell onto `onto`, moved."""
    part = cell.crop((0, rows[0], W, rows[1]))
    onto.alpha_composite(part, (max(dx, 0), rows[0] + dy), (max(-dx, 0), 0))


def brows(img, head_dx, head_dy):
    """A frown: dark strokes just over the eyes, lower at the nose, and a shut mouth."""
    px = img.load()
    for left in (24, 30):
        for i, drop in enumerate((0, 0, 1)):
            x, y = left + i + head_dx, 25 + drop + head_dy
            if 0 <= x < W and 0 <= y < H and px[x, y][3]:
                px[x, y] = INK


def coat_tail(img, hip_x, hip_y, length, wave):
    """The hem thrown out behind him, under everything already drawn."""
    tail = Image.new("RGBA", (W, H))
    px = tail.load()
    for i in range(length):
        t = i / max(length - 1, 1)
        x = hip_x - i
        y = round(hip_y - 1 + wave * t * t)
        half = max(0, round(2.2 * (1 - t)))
        for dy in range(-half - 1, half + 2):
            if 0 <= x < W and 0 <= y + dy < H:
                edge = abs(dy) > half
                px[x, y + dy] = INK if edge else COAT[0 if dy < 0 else 1 if dy == 0 else 2]
    tail.alpha_composite(img)
    return tail


def stance(upper, legs, *, chest=1, head=2, sink=2, spread=2, tail=0, wave=0.0, frown=True, root=19):
    """A whole frame: legs spread and bent, chest and head pushed forward and down."""
    out = Image.new("RGBA", (W, H))
    # Legs: the two halves move apart, and the shins swallow `sink` rows so the feet stay down.
    knee = 57
    for x0, x1, dx in ((0, 24, -spread), (24, W, spread)):
        shin = legs.crop((x0, knee, x1, H))
        thigh = legs.crop((x0, HIP, x1, knee - sink))
        out.alpha_composite(thigh, (max(x0 + dx // 2, 0), HIP + sink))
        out.alpha_composite(shin, (max(x0 + dx, 0), knee))
    # The hips under the coat, so nothing shows through between it and his legs.
    out.alpha_composite(legs.crop((19, HIP, 30, HIP + 6)), (19 + chest // 2, HIP + sink - 1))
    shifted(upper, (NECK, HIP + 1), chest, sink, out)
    shifted(upper, (0, NECK), head, sink, out)
    if frown:
        brows(out, head, sink)
    if tail and JACKET:
        out = coat_tail(out, root + chest, 47 + sink, tail, wave)
    return mend(out)


BLADE, SHINE, HILT = (176, 184, 204, 255), (240, 244, 250, 255), (242, 196, 90, 255)
SKIN = (244, 198, 158, 255)


def bare(cell):
    """The pose without its near arm: the coat's back is painted whole where it hung."""
    out = cell.copy()
    px = out.load()
    edge, shade, base = (INK, COAT[2], COAT[1]) if JACKET else (INK, (70, 80, 104, 255), (112, 124, 150, 255))
    for y in range(34, 50):
        for x in range(0, 23):
            px[x, y] = (0, 0, 0, 0)
    for y in range(35, 49):
        back = 22 if y < 37 else 21 if y < 40 else 20 if y < 46 else 19
        px[back, y] = edge
        for x in range(back + 1, 23):
            px[x, y] = shade if x == back + 1 else base
    for x in range(19, 23):
        px[x, 49] = edge
    return out


def mend(img):
    """Closes the slits that moving the parts apart leaves: short gaps with him on both sides."""
    px = img.load()
    for y in range(30, 58):
        x = 1
        while x < W - 1:
            if px[x, y][3] or not px[x - 1, y][3]:
                x += 1
                continue
            end = x
            while end < W and not px[end, y][3]:
                end += 1
            if end < W and end - x <= 4:
                left, right = px[x - 1, y], px[end, y]
                for at in range(x, end):
                    px[at, y] = max(left, right, key=lambda c: c[0] + c[1] + c[2]) if 0 < at - x < end - x - 1 else INK if end - x > 2 else left
            x = end
    return img


def keris(frame, hand, tip):
    """The waved blade from his fist toward `tip`, with the fist over its grip."""
    d = ImageDraw.Draw(frame)
    steps = max(abs(tip[0] - hand[0]), abs(tip[1] - hand[1]), 1)
    long = max(((tip[0] - hand[0]) ** 2 + (tip[1] - hand[1]) ** 2) ** 0.5, 1)
    side = ((hand[1] - tip[1]) / long, (tip[0] - hand[0]) / long)
    points = []
    for i in range(2, steps + 1):
        t = i / steps
        bend = math.sin(t * math.pi * 3) * (1 - t)
        points.append((round(hand[0] + (tip[0] - hand[0]) * t + side[0] * bend),
                       round(hand[1] + (tip[1] - hand[1]) * t + side[1] * bend)))
    d.line(points, fill=INK, width=3)
    d.line(points, fill=BLADE, width=1)
    d.point(points[-5:], fill=SHINE)
    d.rectangle([hand[0] - 1, hand[1] - 1, hand[0] + 2, hand[1] + 2], fill=INK)
    d.rectangle([hand[0], hand[1], hand[0] + 1, hand[1] + 1], fill=SKIN)
    d.point((hand[0], hand[1] + 1), fill=darker(SKIN, 0.8))
    d.rectangle([points[0][0] - 1, points[0][1] - 1, points[0][0], points[0][1]], fill=HILT)
    return frame


def limb(frame, points, widths, colours, root=False):
    """A rounded, tapering arm or leg: drawn large and taken down, then outlined and shaded.
    `colours` has one for each stretch between the points."""
    big = 6
    for n, colour in enumerate(colours):
        mask = Image.new("L", (W * big, H * big))
        d = ImageDraw.Draw(mask)
        (ax, ay), (bx, by) = points[n], points[n + 1]
        for k in range(25):
            t = k / 24
            x, y = (ax + (bx - ax) * t + 0.5) * big, (ay + (by - ay) * t + 0.5) * big
            r = (widths[n] + (widths[n + 1] - widths[n]) * t) * big / 2
            d.ellipse([x - r, y - r, x + r, y + r], fill=255)
        small = mask.resize((W, H), Image.BOX).load()
        inside = {(x, y) for x in range(W) for y in range(H) if small[x, y] >= 120}
        px = frame.load()
        start = points[0]

        def joined(x, y):
            # At the shoulder the sleeve is the coat: no line and no shade across the join.
            return root and not n and math.hypot(x - start[0], y - start[1]) <= widths[0] * 0.85

        for x, y in inside:
            for nx, ny in ((x - 1, y), (x + 1, y), (x, y - 1), (x, y + 1)):
                if 0 <= nx < W and 0 <= ny < H and (nx, ny) not in inside:
                    # The second stretch does not cut a line across the first at the joint.
                    near = math.hypot(nx - ax, ny - ay) <= widths[n] / 2 + 0.6
                    if not ((n and near or joined(nx, ny)) and px[nx, ny][3]):
                        under = px[nx, ny]
                        px[nx, ny] = darker(under, 0.6) if under[3] and sum(under[:3]) > 90 else INK
        for x, y in inside:
            if joined(x, y):
                px[x, y] = colour
            elif (x - 1, y) not in inside or (x, y + 1) not in inside:
                px[x, y] = darker(colour, 0.72)
            elif (x + 1, y) not in inside:
                px[x, y] = tuple(min(int(v * 1.18), 255) for v in colour[:3]) + (255,)
            else:
                px[x, y] = colour


def whole(img):
    """One body, one line round it: seams inside the figure turn to shade, pinholes close,
    and crumbs that touch nothing go."""
    px = img.load()
    for _pass in range(2):
        holes = {}
        for y in range(NECK + 2, H - 1):
            for x in range(1, W - 1):
                if not px[x, y][3]:
                    near = [px[x + a, y + b] for a, b in ((-1, 0), (1, 0), (0, -1), (0, 1)) if px[x + a, y + b][3]]
                    if len(near) >= 3:
                        holes[x, y] = max(near, key=lambda c: sum(c[:3]))
        for at, colour in holes.items():
            px[at] = colour
    seams = {}
    for y in range(NECK + 4, H - 1):
        for x in range(1, W - 1):
            if px[x, y][3] and sum(px[x, y][:3]) <= 90:
                near = [px[x + a, y + b] for a in (-1, 0, 1) for b in (-1, 0, 1) if a or b]
                if all(c[3] for c in near):
                    lit = [c for c in near if sum(c[:3]) > 90]
                    if lit:
                        seams[x, y] = darker(max(set(lit), key=lit.count), 0.62)
    for at, colour in seams.items():
        px[at] = colour
    left = {(x, y) for y in range(H) for x in range(W) if px[x, y][3]}
    while left:
        stack = [left.pop()]
        piece = list(stack)
        while stack:
            x, y = stack.pop()
            for at in ((x + a, y + b) for a in (-1, 0, 1) for b in (-1, 0, 1)):
                if at in left:
                    left.remove(at)
                    stack.append(at)
                    piece.append(at)
        if len(piece) < 30:
            for at in piece:
                px[at] = (0, 0, 0, 0)
    return img


def keris_arm(frame, shoulder, hand, tip, coat):
    """His near arm, bent at the elbow, with the keris in its hand."""
    mid = ((shoulder[0] + hand[0]) / 2 - 1, (shoulder[1] + hand[1]) / 2 + 2)
    limb(frame, [shoulder, mid, hand], [6.0, 4.2, 3.0], [coat, coat], root=True)
    return keris(frame, hand, tip)


def colour_of(cell, top, bottom):
    """The commonest colour of what he wears between two rows, outline aside."""
    seen = Counter(cell.getpixel((x, y)) for y in range(top, bottom) for x in range(W))
    return next(c for c, _n in seen.most_common() if c[3] == 255 and sum(c[:3]) > 90)


def darker(colour, share=0.68):
    return tuple(int(v * share) for v in colour[:3]) + (255,)


def leg(out, hip, ankle, thigh, shin, shoe, long=7.0):
    """Hip, knee and foot: the knee found from where the foot is, always bending forward."""
    hx, hy = hip
    ax, ay = ankle
    dx, dy = ax - hx, ay - hy
    far = min(max(math.hypot(dx, dy), 0.1), long * 2 - 0.01)
    bend = math.sqrt(long * long - (far / 2) ** 2)
    nx, ny = dy / math.hypot(dx, dy), -dx / math.hypot(dx, dy)
    if nx < 0:
        nx, ny = -nx, -ny
    knee = (hx + dx / 2 + nx * bend, hy + dy / 2 + ny * bend)
    limb(out, [hip, knee, (ax, ay - 1)], [6.2, 4.6, 3.6], [thigh, shin])
    # The shoe: heel, laces and a pale sole, the toe tipped down while the foot is off the ground.
    d = ImageDraw.Draw(out)
    drop = 1 if ay < 60 else 0
    d.polygon([(ax - 2, ay - 1), (ax + 2, ay - 1), (ax + 4, ay + drop), (ax + 4, ay + 2 + drop), (ax - 2, ay + 2)], fill=INK)
    d.line([(ax - 1, ay), (ax + 1, ay)], fill=darker(shoe, 0.45))
    d.point((ax + 2, ay), fill=shoe)
    d.line([(ax - 1, ay + 1), (ax + 3, ay + 1 + drop)], fill=shoe)


def figure(lean=3, head=1, sink=3, back=(19, 0), front=(33, 0), tail=9, wave=1.0, hand=(34, 44),
           tip=(46, 36), off=None, cell=None, long=6.0, breath=0, nod=0):
    """One battle frame. Legs and arms are drawn for it; his head and coat are his own pixels.
    `back` and `front` are each foot's place and lift."""
    cell = cell if cell is not None else IDLE[0]
    # Only the tumble folds him right down; any deeper and the knees read as cut off.
    if sink < 7:
        sink = min(sink, 3 if sink > 4 else max(sink - 1, 1))
    thigh, shin = colour_of(IDLE[0], 49, 53), colour_of(IDLE[0], 54, 59)
    shoe = (236, 236, 236, 255) if JACKET else (107, 70, 48, 255)
    coat = COAT[1] if JACKET else (112, 124, 150, 255)
    hip = (25 + lean // 3, 49 + sink)
    out = Image.new("RGBA", (W, H))
    # The leg on the far side of him first, a shade darker.
    leg(out, (hip[0] + 2, hip[1]), (front[0], 61 - front[1]), darker(thigh), darker(shin), darker(shoe, 0.8), long)
    leg(out, (hip[0] - 2, hip[1]), (back[0], 61 - back[1]), thigh, shin, shoe, long)
    d = ImageDraw.Draw(out)
    d.rectangle([hip[0] - 5, hip[1] - 3, hip[0] + 4, hip[1] + 1], fill=INK)
    d.rectangle([hip[0] - 4, hip[1] - 2, hip[0] + 3, hip[1]], fill=thigh)
    # His other arm, behind the body.
    swing = off
    if off:
        far_shoulder = (27 + round(lean * 0.75), 38 + sink)
        elbow = ((far_shoulder[0] + swing[0]) / 2 - 1, (far_shoulder[1] + swing[1]) / 2 + 2)
        limb(out, [far_shoulder, elbow, swing], [4.4, 3.4, 2.6], [darker(coat), darker(coat)])
        d = ImageDraw.Draw(out)
        d.rectangle([swing[0] - 1, swing[1] - 1, swing[0] + 2, swing[1] + 2], fill=INK)
        d.rectangle([swing[0], swing[1], swing[0] + 1, swing[1] + 1], fill=darker(SKIN, 0.85))
    # The coat's body without either arm, bent from the hips a row at a time.
    body = bare(cell)
    px = body.load()
    for y in range(37, 50):
        for x in range(32, W):
            px[x, y] = (0, 0, 0, 0)
        if px[31, y][3]:
            px[31, y] = INK
    for y in range(NECK, 49):
        row = body.crop((0, y, W, y + 1))
        out.alpha_composite(row, (max(round(lean * (49 - y) / 16), 0), y + sink + breath), (max(-round(lean * (49 - y) / 16), 0), 0))
    # The head never sits higher than the chest under it, or the neck would open.
    top = sink + breath + nod
    shifted(body, (0, NECK), lean + head, top, out)
    brows(out, lean + head, top)
    if JACKET:
        out = coat_tail(out, 23 + lean // 2, 46 + sink, min(tail, 8), wave / 2)
    shoulder = (23 + round(lean * 0.75), 37 + sink + breath)
    return keris_arm(whole(mend(out)), shoulder, hand, tip, coat)


def stride(phase, long, lift, planted=0.5):
    """Where a foot is in its step: drawn back along the ground, then lifted and thrown on."""
    phase %= 1.0
    if phase < planted:
        return (round(26 + long * (1 - 2 * phase / planted)), 0)
    q = (phase - planted) / (1 - planted)
    return (round(26 - long + 2 * long * q), round(lift * math.sin(math.pi * q)))


def between(a, b, t):
    """A key part way from one to the next: body and hand in a line, the blade round the hand."""
    mix = lambda x, y: x + (y - x) * t
    body = {k: (mix(a[0][k], b[0][k]) if k == "wave" else round(mix(a[0][k], b[0][k]))) for k in a[0]}
    hand = (round(mix(a[1][0], b[1][0])), round(mix(a[1][1], b[1][1])))
    polar = []
    for key in (a, b):
        dx, dy = key[2][0] - key[1][0], key[2][1] - key[1][1]
        polar.append((math.atan2(dy, dx), math.hypot(dx, dy)))
    turn = (polar[1][0] - polar[0][0] + math.pi) % math.tau - math.pi
    angle, long = polar[0][0] + turn * t, mix(polar[0][1], polar[1][1])
    return (body, hand, (round(hand[0] + math.cos(angle) * long), round(hand[1] + math.sin(angle) * long)))


def posed(body, hand, tip):
    wide = body["spread"]
    return figure(body["chest"], body["head"] - body["chest"], body["sink"], (22 - wide, 0), (30 + wide, 0),
                  body["tail"], body["wave"], hand, tip)


def armed(keys, steps=()):
    """Frames from (body pose, hand, blade tip) keys, with `steps` in-betweens after each."""
    filled = []
    for i, key in enumerate(keys):
        filled.append(key)
        extra = steps[i] if i < len(steps) else 0
        for n in range(extra):
            filled.append(between(key, keys[i + 1], (n + 1) / (extra + 1)))
    smooth = []
    for a, b in zip(filled, filled[1:]):
        smooth += [a, between(a, b, 0.5)]
    smooth += [filled[-1], filled[-1]]
    return [posed(*key) for key in smooth]


def pose(chest, head, sink, spread=4, tail=9, wave=1.0):
    return dict(chest=chest, head=head, sink=sink, spread=spread, tail=tail, wave=wave)


def slash_down():
    return armed([(pose(-2, -2, 2), (17, 32), (10, 21)), (pose(1, 2, 2, wave=-2), (27, 31), (32, 18)),
                  (pose(4, 5, 4, 5, 13, -3), (37, 42), (47, 40)), (pose(3, 4, 5, 5, 11, 2), (33, 50), (42, 58)),
                  (pose(2, 3, 3, wave=3), (30, 46), (38, 53))], (2, 1, 0, 0))


def slash_up():
    return armed([(pose(2, 3, 5, 5, 10, 2), (21, 50), (12, 57)), (pose(3, 4, 4, 5, 12, -1), (31, 48), (42, 54)),
                  (pose(4, 5, 2, 4, 13, -3), (37, 36), (46, 25)), (pose(2, 2, 1, 4, 11, 1), (32, 30), (33, 16)),
                  (pose(1, 2, 2, wave=2), (29, 40), (35, 30))], (1, 2, 0, 0))


def thrust():
    return armed([(pose(-1, -1, 3, 4, 9, 1), (24, 42), (34, 40)), (pose(-3, -3, 4, 5, 8, 2), (18, 43), (30, 41)),
                  (pose(5, 7, 5, 7, 14, -4), (37, 44), (47, 43)), (pose(6, 8, 5, 7, 14, -2), (39, 44), (47, 44)),
                  (pose(4, 5, 4, 6, 11, 2), (35, 45), (46, 46)), (pose(2, 3, 3, wave=3), (30, 46), (38, 52))],
                 (1, 1, 0, 1, 1))


def cast():
    """The jurus: the keris drawn to the chest, lifted to the sky, then levelled at him."""
    return armed([(pose(0, 0, 3, 4, 8, 1), (30, 44), (35, 34)), (pose(-1, -2, 4, 5, 10, -2), (28, 40), (28, 27)),
                  (pose(-2, -3, 2, 5, 13, -4), (29, 27), (29, 12)), (pose(-2, -3, 2, 5, 14, 3), (29, 26), (29, 11)),
                  (pose(4, 5, 4, 6, 14, -3), (39, 39), (47, 37)), (pose(3, 4, 4, 6, 12, 2), (38, 39), (47, 38))],
                 (1, 2, 0, 1, 0))


def block():
    return armed([(pose(1, 2, 2, 4), (32, 45), (38, 34)), (pose(0, 1, 3, 5), (34, 42), (35, 28)),
                  (pose(-1, 0, 4, 5, 8, 2), (33, 42), (36, 27))])


def hurt():
    return [figure(c, -2, s, (20, 0), (32, 0), 12, w, hand=(24 + c, 47), tip=(14 + c, 56), off=(36 + c, 40))
            for c, s, w in ((-4, 2, -4), (-4, 3, -2), (-2, 3, 2), (0, 2, 1))]


def turned(body, degrees):
    """Turned cleanly: eight times the size, turned, and taken back down."""
    big = body.resize((body.width * 8, body.height * 8), Image.NEAREST)
    big = big.rotate(-degrees, resample=Image.NEAREST, expand=True)
    return big.resize((big.width // 8, big.height // 8), Image.NEAREST)


def roll():
    """A tucked somersault, an eighth of a turn at a time."""
    tuck = figure(3, 2, 7, (22, 3), (31, 3), 6, 2, hand=(33, 54), tip=(40, 52), off=(31, 53))
    body = tuck.crop(tuck.getbbox())
    frames = [figure(5, 2, 5, (20, 0), (32, 0), 8, 2, hand=(33, 49), tip=(44, 46))]
    for degrees in range(30, 360, 30):
        part = turned(body, degrees)
        out = Image.new("RGBA", (W, H))
        out.alpha_composite(part, (max(24 - part.width // 2, 0), max(H - part.height, 0)))
        frames.append(out)
    frames.append(figure(5, 2, 6, (19, 0), (33, 0), 10, -3, hand=(33, 49), tip=(45, 44)))
    frames.append(figure(4, 1, 4, (19, 0), (33, 0), 12, -1, hand=(34, 45), tip=(46, 38)))
    return frames


# Where the hand that trails behind him is, in each of his six running frames.
TRAILING = [(18, 45), (17, 45), (17, 43), (18, 44), (17, 45), (18, 45)]


def carried(i, dx, dy):
    """His own running frame, untouched, with the keris in the trailing hand."""
    hand = TRAILING[i]
    return keris(RUN[i].copy(), hand, (hand[0] + dx, hand[1] + dy))


def halved(times):
    """Each frame's time shared between it and the in-between after it."""
    return [part for t in times for part in (t // 2, t - t // 2)]


def animations():
    # On guard: feet apart and knees soft. The legs stay planted; the breath runs up him a
    # part at a time - head, chest, then the hand and last the point of the blade.
    idle = []
    for i in range(16):
        chest = int(6 <= i <= 12)
        head = int(4 <= i <= 13)
        idle.append(figure(3, 1, 2, (19, 0), (33, 0), 8, 1.6 + 1.2 * math.sin(math.tau * i / 16),
                           hand=(34, 43 + int(7 <= i <= 13)), tip=(46, 35 + int(8 <= i <= 14)),
                           long=6.0, breath=chest, nod=head - chest))
    # His drawn run, keris trailing: low to the ground at a walk, streaming back flat out.
    walk = [carried(i, -11, 7) for i in range(6)]
    run = [carried(i, -13, 1 + (i % 3 == 1)) for i in range(6)]
    start = [figure(6, 1, 6, (18, 0), (33, 0), 8, 3, hand=(28, 49), tip=(16, 54)),
             figure(10, 2, 5, (16, 0), (36, 3), 14, -3, hand=(22, 45), tip=(7, 44), off=(38, 44))]
    stop = [figure(0, 0, 6, (20, 0), (39, 0), 14, -4, hand=(33, 47), tip=(45, 42)),
            figure(2, 1, 5, (19, 0), (36, 0), 12, 0, hand=(33, 45), tip=(45, 39))]
    turn = [figure(2, 0, 5, (20, 0), (31, 0), 11, -2, hand=(30, 46), tip=(41, 41)),
            figure(3, 1, 4, (19, 0), (32, 0), 9, 2, hand=(32, 45), tip=(44, 39))]
    # name, frames, milliseconds, loops
    return [("idle", idle, 95, True), ("walk", walk, 80, True), ("run", run, 60, True),
            ("start", start, 60, False), ("stop", stop, 90, False), ("turn", turn, 55, False),
            ("serang", slash_down(), halved([25, 20, 20, 20, 30, 40, 45, 70]), False),
            ("serang2", slash_up(), halved([25, 20, 40, 15, 15, 40, 50, 65]), False),
            ("serang3", thrust(), halved([45, 30, 40, 25, 45, 50, 50, 45, 45, 45]), False),
            ("tangkis", block(), halved([30, 40, 200]), False), ("guling", roll(), 33, False),
            ("kena", hurt(), 60, False),
            ("jurus", cast(), halved([90, 80, 80, 80, 90, 100, 60, 90, 60, 400]), False)]


ASSEMBLE = """
local folder, out = app.params["frames"], app.params["out"]
local list = dofile(folder .. "/list.lua")
local sprite = Sprite(48, 64, ColorMode.RGB)
sprite.layers[1].name = "raka"
for i, frame in ipairs(list.frames) do
  if i > 1 then sprite:newEmptyFrame(i) end
  sprite:newCel(sprite.layers[1], i, Image { fromFile = folder .. "/" .. i .. ".png" }, Point(0, 0))
  sprite.frames[i].duration = frame / 1000
end
for _, t in ipairs(list.tags) do sprite:newTag(t[2], t[3]).name = t[1] end
sprite:saveAs(out)
"""


def build(name_out):
    source = os.path.join(HERE, name_out + ".aseprite")
    with tempfile.TemporaryDirectory() as folder:
        folder = folder.replace("\\", "/")
        times, tags, index = [], [], 0
        for name, frames, ms, _loops in animations():
            tags.append('{"%s",%d,%d}' % (name, index + 1, index + len(frames)))
            for i, frame in enumerate(frames):
                index += 1
                frame.save(f"{folder}/{index}.png")
                times.append(str(ms[i] if isinstance(ms, list) else ms))
        with open(f"{folder}/list.lua", "w") as f:
            f.write("return {frames={%s},tags={%s}}" % (",".join(times), ",".join(tags)))
        with open(f"{folder}/assemble.lua", "w") as f:
            f.write(ASSEMBLE)
        subprocess.run([ASEPRITE, "-b", "--script-param", f"frames={folder}", "--script-param",
                        f"out={source}", "--script", f"{folder}/assemble.lua"], check=True)
    sheet = os.path.join(EXPORTS, name_out + "_sheet.png")
    data = os.path.join(EXPORTS, name_out + "_sheet.json")
    subprocess.run([ASEPRITE, "-b", source, "--sheet", sheet, "--sheet-type", "horizontal",
                    "--data", data, "--format", "json-array", "--list-tags"],
                   check=True, stdout=subprocess.DEVNULL)
    with open(data) as f:
        print(name_out, len(json.load(f)["frames"]), "frames")


def main():
    global JACKET
    for sheet_name, name_out, jacket in OUTFITS:
        read(sheet_name)
        JACKET = jacket
        build(name_out)


if __name__ == "__main__":
    main()
