-- The undergrowth of the forest beyond the tear, one sheet of slices: tall grass in four cuts,
-- short grass, grass in flower, ferns, wild bushes, broad-leaved plants, little plants for
-- between stones, mushrooms, and dark foreground growth. Every blade and frond is laid
-- pixel by pixel from a few shapes with a light from the upper left, in the forest's greens
-- (deep green, forest green, muted olive, a little cyan from the sky). Each piece stands on
-- the bottom row of its slice, which is where grass_interact.gdshader roots it.
-- Never overwrites an existing file.
--   Aseprite.exe -b --script-param dir=<this folder> --script build_tumbuhan.lua
local DIR = app.params["dir"]
assert(DIR, "pass --script-param dir=<source folder>")
local canvas = dofile(DIR .. "/../../desa_pendek/source/kanvas.lua")

local seed = 1
local function reseed(s) seed = s end
local function rnd(n) seed = (seed * 1103515245 + 12345) % 2147483648; return (seed >> 8) % n end
local function pick(t) return t[rnd(#t) + 1] end
local function tone(set, t) return set[math.max(1, math.min(#set, math.floor(t + .5)))] end

-- Blades: base in shadow, body forest green, tips muted olive; CYAN is the sky on a lit edge.
local GRASS = { "0b1617", "10201f", "172d28", "1f3c2f", "2a4d35", "385f3b", "4a7040", "5f8046", "7a9050", "95a25c" }
local CYAN = { "3a6a64", "4e8278" }
local FERN = { "0d1a1a", "132622", "1b3529", "254630", "335a37", "466e3e", "5e8446" }
local BROAD = { "0e1a1c", "142826", "1c3a30", "28503a", "376644", "4c7c4c", "6a9458" }
local FLOWER = { { "c8b0e0", "8e76b4" }, { "e8d890", "b0a058" }, { "e8e4d8", "a8a4a0" }, { "e09aa8", "a8687a" } }

local items = {}
local function item(name, w, h, draw) items[#items + 1] = { name, w, h, draw } end

-- One blade from (x, y) up: it leans by `lean` pixels at the tip, curving more near the top,
-- `w` pixels wide at the base narrowing to one, lit on its left edge.
local function blade(K, x, y, len, lean, w, shade, lit)
  for i = 0, len do
    local f = i / len
    local bx = x + lean * f ^ 1.8
    local by = y - i
    local width = math.max(1, math.floor(w * (1 - f) + .6))
    local t = shade + f * 4.2 + (i % 5 == 0 and .5 or 0)
    for k = 0, width - 1 do
      local c = tone(GRASS, t - k * 1.4)
      if k == 0 and lit and f > .3 then c = f > .8 and CYAN[1 + (i % 2)] or tone(GRASS, t + 1.2) end
      K.px(bx + k, by, c)
    end
  end
end

-- A clump: blades spread from a root, the back ones darker and shorter.
local function clump(K, w, h, n, spread, tall, flowers)
  local root = w / 2
  for layer = 0, 2 do
    for b = 1, n do
      local off = (rnd(100) / 100 - .5) * spread
      local len = math.floor(h * (tall - .25 * (2 - layer)) * (.6 + rnd(40) / 100))
      local lean = off * (.8 + rnd(60) / 100) + (rnd(7) - 3)
      blade(K, root + off * .4, h - 1, math.min(h - 2, len), lean, 1 + rnd(2), layer * 1.5 + .7, layer >= 1 and rnd(2) == 0)
    end
  end
  for _ = 1, flowers or 0 do
    local fx, fy = root + (rnd(100) / 100 - .5) * spread * .9, h - 1 - math.floor(h * (.45 + rnd(45) / 100))
    local f = pick(FLOWER)
    for i = 1, 3 + rnd(4) do K.px(fx, fy + i, GRASS[5]) end
    K.px(fx, fy, f[1]); K.px(fx - 1, fy, f[2]); K.px(fx + 1, fy, f[2]); K.px(fx, fy - 1, f[2])
  end
  -- the root: dark, a touch of soil
  for x = math.floor(root - spread * .25), math.floor(root + spread * .25) do K.px(x, h - 1, GRASS[1]) end
end

-- A fern: fronds arching out of a crown, leaflets in pairs that shorten to the tip.
local function frond(K, x, y, len, dir, rise, shade)
  local px, py = x, y
  for i = 0, len do
    local f = i / len
    local fx = x + dir * i
    local fy = y - rise * math.sin(f * 2.2) * len / 2.2 + f * f * len * .35
    K.px(fx, fy, tone(FERN, shade + 1 + f))
    if i % 2 == 0 and f < .95 then
      local leaf = math.max(1, math.floor((1 - f) * 5))
      for k = 1, leaf do
        K.px(fx + dir * k * .35, fy - k, tone(FERN, shade + 2.6 - k * .25 + (f < .5 and .4 or 0)))
        K.px(fx + dir * k * .35, fy + k * .8, tone(FERN, shade + .8))
      end
    end
  end
end
local function fern(K, w, h, n, reach)
  local cx, base = w / 2, h - 1
  for k = 1, n do
    local dir = k % 2 == 0 and 1 or -1
    local len = math.floor(reach * (.55 + rnd(45) / 100))
    local rise = .6 + rnd(60) / 100
    frond(K, cx + dir, base - 1, len, dir, rise, (k <= n // 2) and 0 or 1.4)
  end
  for k = 1, 2 do frond(K, cx, base - 2, math.floor(reach * .4), k == 1 and -1 or 1, 2.2, 2) end
  K.px(cx, base, FERN[1]); K.px(cx + 1, base, FERN[1])
end

-- A wild bush: overlapping lobes, each lit on its upper left, dark underneath, ragged leaves
-- standing off the outline.
local function bush(K, w, h, lobes)
  local L = {}
  for i = 1, lobes do
    local r = h * (.25 + rnd(20) / 100)
    L[i] = { r + 2 + rnd(math.max(1, math.floor(w - 2 * r - 4))), h - r * .8 - rnd(math.max(1, math.floor(h * .35))), r }
  end
  table.sort(L, function(a, b) return a[2] < b[2] end)
  for _, l in ipairs(L) do
    for y = math.floor(l[2] - l[3]), math.floor(l[2] + l[3]) do
      for x = math.floor(l[1] - l[3]), math.floor(l[1] + l[3]) do
        local u, v = (x - l[1]) / l[3], (y - l[2]) / l[3] / .85
        local d = u * u + v * v
        if d <= 1 and y < h then
          local t = 4.4 - v * 2.2 - u * 1.1 - d * 1.2 + (rnd(3) - 1) * .6
          if ((x + y * 2) % 4 == 0) and t > 3 then t = t + 1 end
          K.px(x, y, tone(BROAD, t))
        end
      end
    end
    -- leaves standing off the upper rim
    for k = 0, 8 do
      local a = math.pi * (1.05 + k / 8 * .9)
      local x, y = l[1] + math.cos(a) * l[3], l[2] + math.sin(a) * l[3] * .85
      K.px(x, y - 1, tone(BROAD, 5.5)); K.px(x + 1, y - 1, tone(BROAD, 4.5))
    end
  end
  for x = 2, w - 3 do if K.get(x, h - 2) then K.px(x, h - 1, BROAD[1]) end end
end

-- Broad-leaved plant: a few big leaves on stalks, each a pointed oval with a midrib.
local function broadleaf(K, w, h, n)
  local cx, base = w / 2, h - 1
  for k = 1, n do
    local dir = (k % 2 == 0) and 1 or -1
    local reach = (w / 2 - 3) * (.5 + rnd(50) / 100)
    local tipx, tipy = cx + dir * reach, base - h * (.45 + rnd(45) / 100)
    local mx, my = cx + dir * reach * .45, (base + tipy) / 2 + 2
    -- stalk
    for i = 0, 10 do local f = i / 10; K.px(cx + (mx - cx) * f, base + (my - base) * f, BROAD[3]) end
    -- the blade of the leaf
    local len = math.sqrt((tipx - mx) ^ 2 + (tipy - my) ^ 2)
    local ux, uy = (tipx - mx) / len, (tipy - my) / len
    for i = 0, math.floor(len) do
      local f = i / len
      local half = math.sin(f * math.pi) ^ .8 * len * .32
      for s = -half, half do
        local x, y = mx + ux * i - uy * s, my + uy * i + ux * s
        local t = 4 + (s < 0 and 1.2 or -.6) - math.abs(s) / half * .8 + f * .6
        if math.abs(s) < .6 then t = 2.4 end
        K.px(x, y, tone(BROAD, t))
      end
    end
  end
end

local function mushroom(K, w, h, cap, colour, at)
  local cx = at or w // 2
  for y = h - 4, h - 1 do K.px(cx, y, "c8bca8"); K.px(cx + 1, y, "8e8270") end
  for x = -cap, cap do
    local yy = h - 5 - math.floor((1 - (x / cap) ^ 2) * 2.5)
    for y = yy, h - 5 do K.px(cx + x, y, x < 0 and colour[1] or colour[2]) end
  end
  K.px(cx - cap // 2, h - 7, "f0e8d8")
end

reseed(31)
item("rumput_tinggi_a", 26, 46, function(K) clump(K, 26, 46, 9, 18, 1.0) end)
item("rumput_tinggi_b", 30, 40, function(K) clump(K, 30, 40, 11, 24, .95) end)
item("rumput_tinggi_c", 22, 50, function(K) clump(K, 22, 50, 7, 12, 1.0) end)
item("rumput_tinggi_d", 34, 36, function(K) clump(K, 34, 36, 12, 30, .9) end)
item("rumput_sedang_a", 24, 26, function(K) clump(K, 24, 26, 8, 18, .95) end)
item("rumput_sedang_b", 28, 22, function(K) clump(K, 28, 22, 9, 24, .9) end)
item("rumput_pendek_a", 26, 12, function(K) clump(K, 26, 12, 8, 24, .95) end)
item("rumput_pendek_b", 20, 10, function(K) clump(K, 20, 10, 6, 18, .95) end)
item("rumput_bunga_a", 26, 30, function(K) clump(K, 26, 30, 7, 20, .9, 3) end)
item("rumput_bunga_b", 22, 22, function(K) clump(K, 22, 22, 6, 18, .9, 2) end)
item("pakis_hutan_a", 44, 26, function(K) fern(K, 44, 26, 6, 19) end)
item("pakis_hutan_b", 56, 32, function(K) fern(K, 56, 32, 8, 25) end)
item("pakis_kecil", 28, 16, function(K) fern(K, 28, 16, 4, 12) end)
item("semak_liar_a", 46, 30, function(K) bush(K, 46, 30, 6) end)
item("semak_liar_b", 34, 22, function(K) bush(K, 34, 22, 4) end)
item("daun_lebar_a", 34, 30, function(K) broadleaf(K, 34, 30, 5) end)
item("daun_lebar_b", 26, 22, function(K) broadleaf(K, 26, 22, 4) end)
item("tanaman_batu", 16, 10, function(K) fern(K, 16, 10, 4, 6); K.px(4, 9, "433a5c"); K.px(11, 9, "322b4a") end)
item("jamur_a", 10, 9, function(K) mushroom(K, 10, 9, 3, { "b8705a", "7e4a3c" }) end)
item("jamur_b", 14, 10, function(K) mushroom(K, 14, 10, 4, { "c8a070", "8a6a44" }, 9); mushroom(K, 14, 8, 2, { "b8705a", "7e4a3c" }, 3) end)
item("depan_a", 80, 54, function(K) fern(K, 80, 54, 10, 38) end)
item("depan_b", 70, 50, function(K) clump(K, 70, 50, 16, 56, 1.0) end)
item("depan_c", 64, 40, function(K) broadleaf(K, 64, 40, 6) end)

-- Lay the pieces out on one sheet, row by row.
local SHEET_W, gap = 320, 2
local x, y, rowh = 0, 0, 0
local placed = {}
for _, it in ipairs(items) do
  if x + it[2] > SHEET_W then x, y, rowh = 0, y + rowh + gap, 0 end
  placed[#placed + 1] = { it, x, y }
  x = x + it[2] + gap
  rowh = math.max(rowh, it[3])
end
local K = canvas(SHEET_W, y + rowh)
local slices = {}
for _, p in ipairs(placed) do
  local it, ox, oy = p[1], p[2], p[3]
  local P = { W = it[2], H = it[3] }
  function P.px(px, py, c, a) px, py = math.floor(px + .5), math.floor(py + .5); if px >= 0 and px < it[2] and py >= 0 and py < it[3] then K.px(px + ox, py + oy, c, a) end end
  function P.get(px, py) if px >= 0 and px < it[2] and py >= 0 and py < it[3] then return K.get(px + ox, py + oy) end end
  it[4](P)
  slices[#slices + 1] = { it[1], ox, oy, it[2], it[3] }
end
local path = DIR .. "/fantasi_tumbuhan.aseprite"
assert(not app.fs.isFile(path), path .. " exists; move it away first")
local s = Sprite(K.W, K.H)
local img = Image(K.W, K.H)
for yy = 0, K.H - 1 do for xx = 0, K.W - 1 do
  local c = K.get(xx, yy)
  if c then img:drawPixel(xx, yy, app.pixelColor.rgba(c[1], c[2], c[3], 255)) end
end end
s.cels[1].image = img
s.cels[1].position = Point(0, 0)
for _, sl in ipairs(slices) do s:newSlice(Rectangle(sl[2], sl[3], sl[4], sl[5])).name = sl[1] end
s:saveAs(path)
s:close()
print("TUMBUHAN=OK")
