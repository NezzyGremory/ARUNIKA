-- The other world Raka is dragged into: a forest at dusk, drawn after asli/referensi_hutan.png.
-- This draws what Lereng Kabut does not have: the dusk sky, the grass ledge with its stone wall,
-- the cliff the waterfall comes over, and the lantern. Trees, rocks and growth are Lereng
-- Kabut's in this place's colours (recolor.py); the fire, the falling water and the aurora come
-- from the sheets in asli/ (adapt_sheets.py). Never overwrites an existing file.
--   Aseprite.exe -b --script-param dir=<this folder> --script build_fantasi.lua
local DIR = app.params["dir"]
assert(DIR, "pass --script-param dir=<source folder>")
local canvas = dofile(DIR .. "/../../desa_pendek/source/kanvas.lua")

local seed = 1
local function reseed(s) seed = s end
local function rnd(n) seed = (seed * 1103515245 + 12345) % 2147483648; return (seed >> 8) % n end
local function pick(t) return t[rnd(#t) + 1] end
local bayer = { { 0, 8, 2, 10 }, { 12, 4, 14, 6 }, { 3, 11, 1, 9 }, { 15, 7, 13, 5 } }
local function ramp(stops, t, x, y)
  t = math.max(0, math.min(.9999, t)) * (#stops - 1)
  local i = math.floor(t)
  if t - i > (bayer[y % 4 + 1][x % 4 + 1] + .5) / 16 then i = i + 1 end
  return stops[i + 1]
end
local TAU = math.pi * 2
local function hash2(ix, iy, s) local h = (ix * 374761393 + iy * 668265263 + s * 144665) % 2147483647; h = (h ~ (h >> 13)) * 1274126177 % 2147483647; return (h % 1000) / 1000 end
local function pnoise(x, y, wx, s)
  local ix, iy = math.floor(x), math.floor(y)
  local fx, fy = x - ix, y - iy
  fx, fy = fx * fx * (3 - 2 * fx), fy * fy * (3 - 2 * fy)
  local a, b = hash2(ix % wx, iy, s), hash2((ix + 1) % wx, iy, s)
  local c, d = hash2(ix % wx, iy + 1, s), hash2((ix + 1) % wx, iy + 1, s)
  return (a + (b - a) * fx) * (1 - fy) + (c + (d - c) * fx) * fy
end
local function fbm(x, y, wx, s) return .55 * pnoise(x, y, wx, s) + .3 * pnoise(x * 2, y * 2, wx * 2, s + 1) + .15 * pnoise(x * 4, y * 4, wx * 4, s + 2) end

-- The same ramps recolor.py carries the slope's things into.
local LEAF = { "0e1a1e", "15282a", "1d3a31", "28503a", "376a40", "4c8446", "689e4e", "8cb85a", "b4d070" }
local STONE = { "17142a", "231e38", "322b4a", "433a5c", "574d70", "6e6386", "8c80a0" }
local EARTH = { "1a1420", "2b2030", "3f2e3a", "58403f" }

local function save(name, K)
  local path = DIR .. "/" .. name .. ".aseprite"
  assert(not app.fs.isFile(path), path .. " exists; move it away first")
  local s = Sprite(K.W, K.H)
  local img = Image(K.W, K.H)
  for y = 0, K.H - 1 do for x = 0, K.W - 1 do
    local c = K.get(x, y)
    if c then img:drawPixel(x, y, app.pixelColor.rgba(math.floor(c[1]), math.floor(c[2]), math.floor(c[3]), c[4] and math.floor(c[4]) or 255)) end
  end end
  s.cels[1].image = img
  s.cels[1].position = Point(0, 0)
  s:saveAs(path)
  s:close()
end

-- Dusk, tileable 512 wide: indigo overhead going to violet, a warm rose low down, a few stars
-- still out at the top and long clouds lit pink from underneath.
do
  reseed(3)
  local K = canvas(512, 240)
  local SKY = { "1b1a3c", "222048", "2a2754", "332e62", "3e3670", "4b3f7e", "5a488a", "6c5294", "825c9a", "9a6aa0", "b47ca2" }
  for y = 0, 239 do for x = 0, 511 do
    local t = (y / 200) ^ 1.1 + (fbm(x / 512 * 3, y / 60, 3, 7) - .5) * .12
    K.px(x, y, ramp(SKY, t, x, y))
  end end
  for _ = 1, 70 do
    local x, y = rnd(512), rnd(80)
    K.px(x, y, rnd(4) == 0 and "d8d0f0" or "8f86c0")
  end
  -- clouds: long and thin, dark violet on top, rose where the low sun reaches under them
  local CLOUD = { "3a3068", "4d3d78", "6a4c88", "8e5e94", "b87496", "dc9aa4", "f0bcb0" }
  for k = 1, 5 do
    local cy = 22 + k * 15 + rnd(8)
    local len = 140 + rnd(180)
    local x0 = rnd(512)
    for i = 0, len do
      local x = (x0 + i) % 512
      local f = i / len
      local thick = math.floor((math.sin(f * math.pi) ^ .7) * (4 + k * 1.3) * (.6 + fbm(x / 512 * 16, k, 16, 40 + k) * .8))
      for d = -thick // 2, thick do
        local y = cy + d + math.floor(math.sin(x * .05 + k) * 2)
        local under = (d + thick / 2) / math.max(1, thick * 1.5)
        K.px(x, y, ramp(CLOUD, under * .8 + (k / 5) * .25 + (fbm(x / 512 * 30, y / 4, 30, 9) - .5) * .3, x, y))
      end
    end
  end
  save("fantasi_langit", K)
end

-- The path, tileable 768 wide so it does not visibly repeat: a forest floor of dark soil going
-- green with moss where nobody treads, roots breaking the surface, dead leaves, a few
-- pebbles, damp hollows. Wild grass on the far edge; at the near edge the bank falls away to
-- the river, soil and roots and half-buried stones. The feet stand on row 25.
do
  reseed(11)
  local W, H = 768, 64
  local K = canvas(W, H)
  local SOIL = { "120e10", "1a1416", "241b1a", "30241f", "3d2e25", "4b392b", "5b4632", "6d5639" }
  local MOSSY = { "16201a", "1d2c20", "263a25", "31492a", "3e5a30" }
  local DRY = { "6e5a34", "86683a", "7a4a2c", "5e6634", "9a8048", "a06a3a" }
  local WETS = { "0e1418", "16222a", "2a4a52", "5e9a96" }
  local function top(x) local a = x / W * TAU; return 21 + math.sin(a * 5 + .4) * 1.1 + math.sin(a * 13) * .6 + math.sin(a * 29) * .3 end
  local function lip(x) local a = x / W * TAU; return 33 + math.sin(a * 7 + 1) * 1.4 + math.sin(a * 17) * .8 + (pnoise(x / W * 40, 0, 40, 3) - .5) * 2 end
  -- the walking surface: clumps of soil at two sizes, worn lighter along the middle where feet go
  for x = 0, W - 1 do
    local t, l = math.floor(top(x)), math.floor(lip(x))
    for y = t + 2, l do
      local big = fbm(x / W * 48, y / 5, 48, 21)
      local small = hash2(x // 2, y // 2, 22)
      local worn = 1 - math.abs(y - 26) / 7
      local v = .28 + big * .32 + (small - .5) * .16 + worn * .12 - (y > l - 2 and .12 or 0)
      local c = ramp(SOIL, v, x, y)
      -- moss where the path is not worn, in drifts
      local moss = fbm(x / W * 30, y / 6, 30, 23)
      if moss > .58 - (1 - worn) * .12 then c = ramp(MOSSY, (moss - .5) * 2.4 + (small - .5) * .3, x, y) end
      -- damp hollows: darker, with a cold glint
      local damp = fbm(x / W * 22, y / 4, 22, 24)
      if damp > .7 and y > t + 3 then c = damp > .76 and WETS[2] or WETS[1]; if damp > .78 and small > .8 then c = WETS[4] end end
      K.px(x, y, c)
    end
  end
  -- roots coming up through the path: thick in the middle and thin at both ends, arching up
  -- out of the soil and back down, lit along the top
  for _ = 1, 7 do
    local x0, len = rnd(W), 18 + rnd(24)
    local y0 = 26 + rnd(5)
    local tilt = (rnd(100) - 50) / 40
    for i = 0, len do
      local f = i / len
      local x = (x0 + i) % W
      local y = y0 - math.sin(f * math.pi) * 2.5 + tilt * f
      local thick = math.floor(1 + math.sin(f * math.pi) * 1.6)
      for k = 0, thick - 1 do K.px(x, y + k, k == 0 and (i % 5 == 2 and "6e5240" or "4e3a2c") or "2e221c") end
      K.px(x, y + thick, SOIL[1])
    end
  end
  -- dead leaves lying about, each two or three pixels, some in little drifts
  for _ = 1, 150 do
    local x, y = rnd(W), 23 + rnd(10)
    if rnd(3) == 0 then x = (x // 40) * 40 + rnd(10) end
    local c = pick(DRY)
    K.px(x, y, c); K.px(x + 1, y, c); if rnd(2) == 0 then K.px(x + (rnd(2) == 0 and -1 or 2), y, SOIL[2]) else K.px(x, y - 1, c) end
  end
  -- pebbles: few, small
  for _ = 1, 22 do
    local x, y = rnd(W), 24 + rnd(8)
    K.px(x, y + 1, SOIL[1]); K.px(x, y, STONE[4]); K.px(x + 1, y, STONE[3]); if rnd(2) == 0 then K.px(x, y - 1, STONE[6]) end
  end
  -- the bank under the near edge: soil face, layered, with stones bedded in it and roots hanging
  for x = 0, W - 1 do
    local l = math.floor(lip(x))
    for y = l + 1, H - 1 do
      local d = y - l
      local band = math.sin(y * .7 + fbm(x / W * 20, y / 8, 20, 30) * 5) * .08
      local v = .42 - d * .012 + band + (hash2(x // 2, y // 2, 31) - .5) * .18
      K.px(x, y, ramp(SOIL, v, x, y))
    end
    K.px(x, l + 1, SOIL[1])
  end
  for _ = 1, 14 do
    local cx, cy = rnd(W), 42 + rnd(20)
    local rx, ry = 3 + rnd(6), 2 + rnd(3)
    for y = cy - ry, cy + ry do for x = cx - rx, cx + rx do
      local u, v = (x - cx) / rx, (y - cy) / ry
      if u * u + v * v <= 1 then
        local c = ramp(STONE, .38 - v * .3 - u * .12, x % W, y)
        if u * u + v * v > .75 then c = STONE[2] end
        if v < -.5 and hash2(x, y, 33) > .5 then c = MOSSY[3 + rnd(2)] end
        K.px(x % W, y, c)
      end
    end end
  end
  for _ = 1, 30 do
    local x, len = rnd(W), 4 + rnd(18)
    local wob = rnd(100) / 30
    for i = 0, len do
      local rx = x + math.sin(i * .35 + wob) * 1.3
      K.px(rx % W, lip(x) + 2 + i, i % 4 == 0 and "5a4030" or "3e2c22")
    end
  end
  -- creepers and moss tumbling over the near edge
  for _ = 1, 24 do
    local x, len = rnd(W), 3 + rnd(14)
    for i = 0, len do
      local vx = (x + math.sin(i * .3) * 1.2) % W
      K.px(vx, lip(x) + 1 + i, LEAF[3]); if i % 2 == 0 then K.px((vx + 1) % W, lip(x) + 1 + i, LEAF[5]) end
    end
  end
  for x = 0, W - 1 do
    local l = math.floor(lip(x))
    if fbm(x / W * 50, 7, 50, 40) > .45 then K.px(x, l, MOSSY[4]); K.px(x, l - 1, MOSSY[3]) end
  end
  -- the far edge: a fringe of short wild grass where the path meets the undergrowth
  for x = 0, W - 1 do
    local t = math.floor(top(x))
    for y = t, t + 2 do K.px(x, y, ramp(MOSSY, .7 - (y - t) * .25, x, y)) end
    if rnd(4) > 0 then
      local len = 2 + rnd(5)
      local lean = rnd(3) - 1
      for i = 1, len do K.px(x + (i > len // 2 and lean or 0), t - i + 1, i >= len - 1 and "627c46" or LEAF[3 + rnd(2)]) end
    end
  end
  save("fantasi_tanah", K)
end

-- The cliff the water comes over, 190 by 120: a knuckle of grey-violet rock broken into
-- slabs and boulders, rounded at the shoulders, moss and bush on every ledge, and a cleft in
-- the middle where the falls drop. A second picture is the lip of the cleft, mossy stones that
-- hang over the top of the falling water.
do
  reseed(21)
  local W, H = 190, 120
  local K = canvas(W, H)
  local function edge(x)
    local side = math.max(0, 1 - math.min(x, W - 1 - x) / 34)
    return 8 + side ^ 1.6 * 80 + (fbm(x / W * 10, 1, 10, 3) - .5) * 12
  end
  -- slabs: each pixel belongs to the nearest of a scatter of centres, squashed tall
  local seeds = {}
  for i = 1, 70 do seeds[i] = { rnd(W), rnd(H), (rnd(100) - 50) / 120 } end
  local function slab(x, y)
    local best, second, which = 1e9, 1e9, 1
    for i, s in ipairs(seeds) do
      local dx, dy = (x - s[1]) * 1.3, (y - s[2]) * .7
      local d = dx * dx + dy * dy
      if d < best then second = best; best = d; which = i elseif d < second then second = d end
    end
    return which, math.sqrt(second) - math.sqrt(best)
  end
  for x = 0, W - 1 do
    local t = math.floor(edge(x))
    for y = t, H - 1 do
      local i, gap = slab(x, y)
      local s = seeds[i]
      -- each slab is a plane leaning its own way: lit on its upper left, dark under its lip
      local lit = .5 + s[3] + (s[2] - y) * .012 - (x - s[1]) * .006 + (hash2(x // 2, y // 2, 6) - .5) * .14 - (y - t) * .002
      local c = ramp(STONE, lit, x, y)
      if gap < 1.2 then c = STONE[1] elseif gap < 2.2 and y > s[2] then c = STONE[2] end
      -- moss sitting on the tops of the slabs and along the rim
      local moss = fbm(x / W * 12, y / 10, 12, 12)
      if y - t < 3 or (gap < 4 and y < s[2] - 2 and moss > .55) then c = ramp(LEAF, .3 + moss * .5 + (y - t < 2 and .2 or 0), x, y) end
      K.px(x, y, c)
    end
    if rnd(3) == 0 then K.oval(x, t, 3 + rnd(4), 2 + rnd(2), LEAF[3 + rnd(3)]) end
  end
  for _ = 1, 24 do
    local x = rnd(W)
    local t = math.floor(edge(x))
    local len = 4 + rnd(20)
    for i = 0, len do K.px(x + math.sin(i * .4), t + 2 + i, i % 3 == 0 and LEAF[6] or LEAF[4]) end
  end
  -- the cleft: wet and dark where the water runs
  for y = 0, H - 1 do for x = 74, 116 do
    if K.get(x, y) then K.px(x, y, "0e0c1c", .6) end
  end end
  save("fantasi_tebing", K)

  local L = canvas(58, 14)
  for x = 0, 57 do
    local h = 5 + math.floor(3 * math.sin(x * .35) + (hash2(x, 1, 2) - .5) * 3)
    for y = 0, h do
      local c = ramp(STONE, .55 - y / h * .5 + (hash2(x // 3, y, 8) - .5) * .2, x, y)
      if y < 3 then c = ramp(LEAF, .55 - y * .15 + (hash2(x, y, 9) - .5) * .3, x, y) end
      L.px(x, y, c)
    end
    if rnd(4) == 0 then for i = h, h + 1 + rnd(5) do L.px(x, i, LEAF[4]) end end
  end
  save("fantasi_tebing_bibir", L)
end

-- A lantern hanging from a branch, 13 by 26: chain, cap, a cage of dark iron with warm glass.
do
  local K = canvas(13, 26)
  for y = 0, 7 do K.px(6, y, y % 2 == 0 and "3a3040" or "5a4a52") end
  local IRON = { "1a1418", "2e2428", "4a3a38", "6e5848" }
  K.rect(4, 8, 5, 1, IRON[3]); K.rect(3, 9, 7, 1, IRON[2]); K.rect(2, 10, 9, 1, IRON[4])
  for y = 11, 21 do
    for x = 2, 10 do
      local glass = ramp({ "ffe6a0", "ffc860", "f09a38", "c86a28" }, math.abs(x - 6) / 5 + math.abs(y - 15) / 10, x, y)
      K.px(x, y, glass)
    end
    K.px(2, y, IRON[2]); K.px(10, y, IRON[1]); K.px(6, y, IRON[3])
  end
  K.px(6, 15, "fff6d8"); K.px(5, 15, "ffe6a0"); K.px(6, 14, "ffe6a0")
  K.rect(2, 16, 9, 1, IRON[3])
  K.rect(2, 22, 9, 1, IRON[4]); K.rect(3, 23, 7, 1, IRON[2]); K.rect(5, 24, 3, 1, IRON[1])
  save("fantasi_lentera", K)
end
print("FANTASI_ART=OK")
