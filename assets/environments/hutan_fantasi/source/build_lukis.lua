-- The growth of the forest of the other world: tall grass, ferns, a bush and broad
-- leaves drawn directly on the game's pixel grid (see lukis.lua). Each piece keeps the
-- footprint of the pixel-art piece it stands for in fantasi_tumbuhan, so the level does not
-- change; only how it is drawn. Makes fantasi_lukis.aseprite with one slice per piece.
-- The ground is build_tanah_lukis.lua.
--   Aseprite.exe -b --script-param dir=<this folder> --script build_lukis.lua
local DIR = app.params["dir"] or "C:/Users/Lenovo/Documents/langit-yang-terlupakan/assets/environments/hutan_fantasi/source"
assert(DIR, "pass --script-param dir=<source folder>")
local L = dofile(DIR .. "/lukis.lua")
local S = L.SCALE
local mix, shade, rnd, rand, range, pick = L.mix, L.shade, L.rnd, L.rand, L.range, L.pick
local H = L.hex

-- dark green, emerald, cyan, turquoise, violet, warm orange: the forest's colours
local ROOT = { H("0d1f20"), H("102a28"), H("131f2e") }
local MID = { H("1f5a42"), H("26704c"), H("1d5f58"), H("2c6a3c") }
local TIP = { H("9fd068"), H("6fd0a8"), H("58bf8a"), H("b4d878"), H("7ad8c8") }
local ROSE = { H("e8a05a"), H("c0a0f0"), H("bff0f0"), H("f0c880") }

-- A fan of blades from one root.
local function clump(c, W, Hh, n, spread, tall, flowers)
  local rx, ry = W / 2, Hh - 2
  local blades = {}
  for i = 1, n do
    local a = math.rad(range(-spread, spread))
    local len = Hh * tall * range(.5, 1) * (1 - math.abs(a) / math.rad(spread + 1) * .25)
    blades[#blades + 1] = { a = a, len = len, depth = rand() }
  end
  table.sort(blades, function(p, q) return p.depth < q.depth end)
  for _, b in ipairs(blades) do
    local x0 = rx + range(-W * .12, W * .12)
    local lean = b.a + range(-.18, .18)
    local x1 = x0 + math.sin(lean) * b.len * 1.1
    local y1 = ry - math.cos(lean) * b.len
    local bend = range(-.28, .28) * b.len
    local cx = x0 + math.sin(lean) * b.len * .35 + bend
    local cy = ry - math.cos(lean) * b.len * .62
    -- the far blades sit in shadow and go cold; the near ones catch the light
    local near = b.depth
    local cb = mix(pick(ROOT), pick(MID), .2 + near * .3)
    local cm = mix(pick(MID), pick(TIP), near * .35)
    local ct = mix(pick(MID), pick(TIP), .35 + near * .65)
    L.blade(c, x0, ry, cx, cy, x1, y1, range(2.1, 3.4) * (S / 3) * (.8 + near * .5), cb, cm, ct, (lean < 0) and 1 or -1, true)
  end
  -- wild flowers on a few stems, standing a little above the grass
  for _ = 1, flowers or 0 do
    local fx = rx + range(-W * .3, W * .3)
    local top = ry - range(.55, .9) * Hh * tall
    L.blade(c, fx, ry, fx + range(-3, 3), (ry + top) / 2, fx + range(-4, 4), top, 1.1, H("0f2a22"), H("1f5a42"), H("58bf8a"), 1, false)
    local col = pick(ROSE)
    local tx = fx
    for k = 0, 4 do
      local ang = k / 5 * math.pi * 2 + rand()
      L.leaf(c, tx, top, ang, 4.6, 3.1, shade(col, .78), col, 1, 0, false)
    end
    L.sphere(c, tx, top, 1.5, 1.5, H("a05a1c"), H("f0d070"), false)
  end
end

-- A fern: a curved rachis and pairs of leaflets, long in the middle, small at the ends.
local function frond(c, x0, y0, x1, y1, cx, cy, leaflet, cb, ct, flip)
  L.blade(c, x0, y0, cx, cy, x1, y1, 1.5, shade(cb, .8), cb, ct, 1, false)
  local pairs_n = 18
  for i = 1, pairs_n do
    local t = .1 + .88 * i / pairs_n
    local u = 1 - t
    local px = u * u * x0 + 2 * u * t * cx + t * t * x1
    local py = u * u * y0 + 2 * u * t * cy + t * t * y1
    local tx = 2 * u * (cx - x0) + 2 * t * (x1 - cx)
    local ty = 2 * u * (cy - y0) + 2 * t * (y1 - cy)
    local ta = math.atan(ty, tx)
    local size = leaflet * math.sin(math.pi * (.12 + .88 * t)) ^ .7 * (1 - t * .35)
    for _, side in ipairs({ -1, 1 }) do
      local ang = ta + side * (1.05 - .42 * t)
      local k = (side == -1) and 1 or -1
      L.leaf(c, px, py, ang, size, size * .27, shade(cb, .9), mix(cb, ct, .85 + rand() * .15), k, side * .12, true)
    end
  end
end
local function fern(c, W, Hh, n, reach)
  local rx, ry = W / 2, Hh - 2
  for i = 1, n do
    local a = (i / (n + 1) - .5) * 2 * math.rad(78) + range(-.1, .1)
    local len = reach * range(.7, 1) * (1 - math.abs(a) / math.rad(78) * .3)
    local x1 = rx + math.sin(a) * len
    local y1 = ry - math.cos(a) * len * .8
    local cx = rx + math.sin(a) * len * .45
    local cy = ry - math.cos(a) * len * 1.15
    local cb = mix(pick(ROOT), pick(MID), .5)
    local ct = mix(pick(MID), pick(TIP), .25 + rand() * .4)
    frond(c, rx + range(-2, 2), ry, x1, y1, cx, cy, len * .3, cb, ct, a < 0)
  end
end

-- A bush: a dome of leaves, the inner ones dark, the outer ones lit.
local function bush(c, W, Hh, density)
  local rx, ry = W / 2, Hh - 3
  local R = W * .5
  local list = {}
  for _ = 1, density do
    local a = range(math.pi, math.pi * 2)
    local r = math.sqrt(rand())
    list[#list + 1] = { x = rx + math.cos(a) * r * (R - 24), y = ry + math.sin(a) * r * (Hh - 34), r = r, a = a }
  end
  table.sort(list, function(p, q) return p.r < q.r end)
  for _, l in ipairs(list) do
    local up = 1 - (l.y / ry)
    local ang = math.atan(l.y - ry + 6, l.x - rx) + range(-.5, .5)
    local lt = L.clamp(.2 + l.r * .35 + up * .5 + range(-.12, .12), 0, 1)
    local cb = mix(pick(ROOT), pick(MID), lt * .8)
    local ct = mix(pick(MID), pick(TIP), lt)
    local size = range(13, 22) * (S / 3)
    L.leaf(c, l.x, l.y, ang, size, size * .46, cb, ct, (l.x < rx) and 1 or -1, range(-.15, .15), true)
  end
end

-- Broad leaves on stems.
local function broadleaf(c, W, Hh, n)
  local rx, ry = W / 2, Hh - 2
  for i = 1, n do
    local a = (i / (n + 1) - .5) * 2 * math.rad(52) + range(-.1, .1)
    local len = Hh * range(.55, .85)
    local sx = rx + math.sin(a) * len * .72
    local sy = ry - math.cos(a) * len * .8
    local cb = mix(pick(ROOT), pick(MID), .55)
    local ct = mix(pick(MID), pick(TIP), .2 + rand() * .45)
    L.blade(c, rx + range(-2, 2), ry, rx + math.sin(a) * len * .15, ry - len * .5, sx, sy, 1.5, shade(cb, .8), cb, ct, 1, false)
    local ang = -math.pi / 2 + a * 1.1 + range(-.2, .2)
    L.leaf(c, sx, sy, ang, len * .62, len * .42, mix(cb, ct, .1), ct, (a < 0) and 1 or -1, range(-.2, .2), true)
  end
end

local items = {}
local function item(name, ww, wh, fn) items[#items + 1] = { name, ww * S, wh * S, fn } end

L.reseed(31)
item("rumput_tinggi_a", 28, 50, function(c, W, Hh) clump(c, W, Hh, 34, 26, .96) end)
item("rumput_tinggi_b", 32, 44, function(c, W, Hh) clump(c, W, Hh, 42, 30, .95) end)
item("rumput_tinggi_c", 24, 54, function(c, W, Hh) clump(c, W, Hh, 24, 18, .97) end)
item("rumput_sedang_a", 26, 28, function(c, W, Hh) clump(c, W, Hh, 30, 30, .94) end)
item("rumput_pendek_a", 28, 14, function(c, W, Hh) clump(c, W, Hh, 28, 36, .92) end)
item("rumput_bunga_a", 28, 34, function(c, W, Hh) clump(c, W, Hh, 28, 24, .85, 3) end)
item("pakis_hutan_a", 48, 28, function(c, W, Hh) fern(c, W, Hh, 7, W * .5) end)
item("pakis_hutan_b", 58, 34, function(c, W, Hh) fern(c, W, Hh, 9, W * .52) end)
item("semak_liar_a", 48, 32, function(c, W, Hh) bush(c, W, Hh, 150) end)
item("daun_lebar_a", 44, 32, function(c, W, Hh) broadleaf(c, W, Hh, 6) end)

local SHEET_W, gap = 320, 2
local x, y, rowh = 0, 0, 0
local placed = {}
for _, it in ipairs(items) do
  if x + it[2] > SHEET_W then x, y, rowh = 0, y + rowh + gap, 0 end
  placed[#placed + 1] = { it, x, y }
  x = x + it[2] + gap
  rowh = math.max(rowh, it[3])
end
local c = L.canvas(SHEET_W, y + rowh)
local slices = {}
for _, p in ipairs(placed) do
  local it, ox, oy = p[1], p[2], p[3]
  c.window(ox, oy, it[2], it[3])
  it[4](c, it[2], it[3])
  slices[#slices + 1] = { it[1], ox, oy, it[2], it[3] }
end
c.save(DIR .. "/fantasi_pixel_tumbuhan.aseprite", slices, { step = 24, outline = true })
print("LUKIS=OK")
