-- The ledge of the forest of the other world, painted (see lukis.lua): the path of dark soil
-- going green with moss, the bank under it of layered earth with stones and hanging roots,
-- roots arching through the path, fallen leaves, pebbles, and a fringe of wild grass along the
-- top. 768 world pixels wide, tileable, with its irregular walking edge around row 21.
--   Aseprite.exe -b --script-param dir=<this folder> --script build_tanah_lukis.lua
local DIR = app.params["dir"] or "C:/Users/Lenovo/Documents/langit-yang-terlupakan/assets/environments/hutan_fantasi/source"
assert(DIR, "pass --script-param dir=<source folder>")
local L = dofile(DIR .. "/lukis.lua")
local mix, shade, rnd, rand, range, pick, clamp, fbm = L.mix, L.shade, L.rnd, L.rand, L.range, L.pick, L.clamp, L.fbm
local H = L.hex
local S = L.SCALE
local W, HH = 768 * S, 64 * S
local TAU = math.pi * 2

local SOIL = { H("1c1520"), H("3e2e2a"), H("72583c") }
local MOSS = { H("16302a"), H("2c5a38"), H("6a9c4c") }
local DAMP = { H("141c2a"), H("24384a"), H("3e6a70") }
local BANK = { H("120e1a"), H("362a34"), H("6a5256") }

local function top(x) local a = x / W * TAU; return 21 * S + math.sin(a * 5 + .4) * 1.1 * S + math.sin(a * 13) * .6 * S + math.sin(a * 29) * .3 * S end
local function lip(x) local a = x / W * TAU; return 33 * S + math.sin(a * 7 + 1) * 1.4 * S + math.sin(a * 17) * .8 * S + (fbm(x / W * 40, 0, 40, 3) - .5) * 2 * S end

local c = L.canvas(W, HH, true)
L.reseed(11)

-- the ground itself, pixel by pixel in continuous colour
for x = 0, W - 1 do
  local t, l = top(x), lip(x)
  for y = math.floor(t), HH - 1 do
    local col
    local below_top = y - t
    if y <= l then
      -- the path: soil in clumps, worn paler in the middle where feet go, moss in drifts
      local big = fbm(x / W * 24, y / 22, 24, 21)
      local fine = fbm(x / W * 150, y / 8, 150, 25)
      local worn = clamp(1 - math.abs(y - 26 * S) / (8 * S), 0, 1)
      col = L.ramp3(SOIL[1], SOIL[2], SOIL[3], .22 + big * .5 + worn * .14 + (fine - .5) * .22)
      local moss = fbm(x / W * 14, y / 18, 14, 23) + (1 - worn) * .06
      if moss > .5 then col = mix(col, L.ramp3(MOSS[1], MOSS[2], MOSS[3], (moss - .5) * 2.2 + (fine - .5) * .5), clamp((moss - .5) / .14, 0, 1)) end
      local damp = fbm(x / W * 10, y / 12, 10, 24)
      if damp > .66 and below_top > 8 then col = mix(col, L.ramp3(DAMP[1], DAMP[2], DAMP[3], (damp - .66) * 3 + (fine - .5) * .4), clamp((damp - .66) / .08, 0, 1)) end
      -- the light catches the upper rim; the edge toward the bank falls into shade
      if below_top < 7 then col = shade(col, 1 + .4 * (1 - below_top / 7)) end
      if l - y < 9 then col = shade(col, .72 + .28 * (l - y) / 9) end
    else
      -- the bank: layered earth, darker the lower it goes, black under the lip
      local drop = (y - l) / (HH - l)
      local strata = fbm(x / W * 9, y / 9, 9, 31)
      local fine = fbm(x / W * 120, y / 6, 120, 33)
      col = L.ramp3(BANK[1], BANK[2], BANK[3], .24 + strata * .5 - drop * .28 + (fine - .5) * .24)
      local under = y - l
      if under < 16 then col = shade(col, .5 + .5 * under / 16) end
      local damp = fbm(x / W * 8, y / 10, 8, 35)
      if damp > .62 then col = mix(col, L.ramp3(DAMP[1], DAMP[2], DAMP[3], .5 + (fine - .5)), clamp((damp - .62) / .1, 0, 1) * .8) end
    end
    -- the brush: faint horizontal strokes through everything
    local stroke = fbm(x / W * 180, y / 4, 180, 5)
    col = shade(col, .92 + stroke * .16)
    local edge = clamp(below_top + .5, 0, 1)
    c.over(x, y, col, edge)
  end
end

-- Small dark hollows in the exposed bank. These are painted into the texture only: the
-- continuous ground collider remains intact so Raka can walk over the ledge as before.
local HOLES = { 74, 224, 381, 535, 694 }
for i, cx in ipairs(HOLES) do
  local sx = (i == 2 or i == 4) and 4 or 3
  local sy = (i == 3) and 3 or 2
  local cy = math.floor(lip(cx) + ((i % 2 == 0) and 8 or 12))
  for dy = -sy, sy do
    local row = math.floor(sx * math.sqrt(math.max(0, 1 - (dy / (sy + .7)) ^ 2)))
    for dx = -row, row do
      local edge = math.abs(dx) == row or math.abs(dy) == sy
      local col = edge and H("2a1c22") or H("090c14")
      if dy == sy and math.abs(dx) <= row - 1 then col = H("14111b") end
      c.over(cx + dx, cy + dy, col, 1)
    end
  end
  -- A few warm pixels on the upper-left rim keep each hollow legible against the soil.
  c.over(cx - sx + 1, cy - sy, H("826246"), 1)
  c.over(cx - sx + 2, cy - sy, H("5a4034"), 1)
end

-- stones set into the bank
for _ = 1, 16 do
  local x = rnd(W)
  local y = range(lip(x) + 24, HH - 14)
  local rx, ry = range(9, 22), range(6, 12)
  local tone = rand()
  L.sphere(c, x, y, rx, ry, mix(H("1c1a30"), H("2c2844"), tone), mix(H("5c5878"), H("9a90b0"), tone), true)
  if rand() < .6 then L.soft(c, x - rx * .1, y - ry * .8, rx * .7, ry * .35, mix(MOSS[2], MOSS[3], rand()), .75, 1) end
end
-- hanging roots and creepers off the lip
for _ = 1, 22 do
  local x = rnd(W)
  local y0 = lip(x) + 2
  local len = range(22, 70)
  local sway = range(-10, 10)
  L.blade(c, x, y0, x + sway * .3, y0 + len * .5, x + sway, y0 + len, range(1.6, 3), H("20161c"), H("4a3428"), H("6c5236"), 1, false)
end
-- pebbles on the path
for _ = 1, 44 do
  local x = rnd(W)
  local y = range(top(x) + 14, lip(x) - 12)
  local r = range(2.4, 6)
  local tone = rand()
  L.sphere(c, x, y, r * 1.25, r, mix(H("221e30"), H("4a3c3a"), tone), mix(H("746a84"), H("a89a8c"), tone), true)
end
-- roots through the path: out of the soil, over it, back in
for _ = 1, 8 do
  local x0 = rnd(W)
  local run = range(70, 150)
  local y = range(top(x0) + 16, lip(x0) - 18)
  L.blade(c, x0, y + 5, x0 + run * .5, y - range(10, 20), x0 + run, y + 6, range(4.5, 8), H("241a1c"), H("5a4234"), H("9a7a50"), 1, false)
end
-- leaves fallen on the path
local LEAVES = { H("a05a2c"), H("c49a48"), H("8a3c24"), H("6a7a3c"), H("d4b05a"), H("7a4a30") }
for _ = 1, 110 do
  local x = rnd(W)
  local y = range(top(x) + 10, lip(x) - 6)
  local col = pick(LEAVES)
  L.leaf(c, x, y, range(-.5, .5) + (rand() < .5 and math.pi or 0), range(7, 12), range(3.2, 5.2), shade(col, .62), col, 1, range(-.2, .2), true)
end
-- wild grass along the top edge, short and dark here: the tall tufts are separate pieces
for x = 0, W - 1, 5 do
  local t = top(x)
  local len = range(12, 30) * (rand() < .12 and 1.8 or 1)
  local lean = range(-.5, .5)
  local x1 = x + math.sin(lean) * len
  local y1 = t + 4 - math.cos(lean) * len
  local back = H("0f2420")
  L.blade(c, x + range(-2, 2), t + 5, x + math.sin(lean) * len * .3, t - len * .6, x1, y1, range(1.5, 2.3), back, mix(MOSS[1], MOSS[2], rand()), mix(MOSS[2], MOSS[3], .3 + rand() * .7), lean < 0 and 1 or -1, false)
end
c.save(DIR .. "/fantasi_pixel_tanah.aseprite", {}, { step = 24, outline = true, cut = .5 })
print("TANAH_LUKIS=OK")
