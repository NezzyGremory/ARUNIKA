-- The trees and the rocks of the forest of the other world, painted (see lukis.lua) at the same
-- footprint as the pixel-art pieces of fantasi_benda they replace. One .aseprite for each tree
-- (fantasi_<name>_lukis) and one sheet for the rocks (fantasi_batu_lukis).
--   Aseprite.exe -b --script-param dir=<this folder> --script build_pohon_lukis.lua
local DIR = app.params["dir"] or "C:/Users/Lenovo/Documents/langit-yang-terlupakan/assets/environments/hutan_fantasi/source"
assert(DIR, "pass --script-param dir=<source folder>")
local L = dofile(DIR .. "/lukis.lua")
local S = L.SCALE
local H = L.hex
local OPTS = { step = 24, outline = true }

local LEAF = { H("07161e"), H("16483c"), H("3e8454"), H("94c874"), size = 15 }
local BARK = { H("140e1c"), H("3a2a38"), H("7a5a52") }
local MOSS = { H("12281f"), H("27583a"), H("5e8c48") }
local CYAN = H("78e0cc")

-- spec: trunk {x, h, wb, wt, lean, flare}; lobes in world pixels; branches {x0, y0, x1, y1}.
local function tree(name, ww, wh, spec, seedv)
  L.reseed(seedv)
  local W, Hh = ww * S, wh * S
  local c = L.canvas(W, Hh)
  local tr = spec.trunk
  local base = Hh - 2
  local lobes = {}
  for _, lb in ipairs(spec.lobes) do lobes[#lobes + 1] = { lb[1] * S, lb[2] * S, lb[3] * S, lb[4] * S } end
  -- a smaller crown: every lobe shrunk toward the middle of the crown, its lower edge kept
  local KC = 0.78
  local ax, ay, bottom = 0, 0, -1e9
  for _, lb in ipairs(lobes) do ax, ay = ax + lb[1], ay + lb[2]; bottom = math.max(bottom, lb[2] + lb[4]) end
  ax, ay = ax / #lobes, ay / #lobes
  local nbottom = -1e9
  for _, lb in ipairs(lobes) do
    lb[1], lb[2], lb[3], lb[4] = ax + (lb[1] - ax) * KC, ay + (lb[2] - ay) * KC, lb[3] * KC, lb[4] * KC
    nbottom = math.max(nbottom, lb[2] + lb[4])
  end
  for _, lb in ipairs(lobes) do lb[2] = lb[2] + (bottom - nbottom) end
  -- branches first: from the trunk's top up into the lobes
  local topx = tr.x * S + (tr.lean or 0) * tr.h * S
  local topy = base - tr.h * S
  for _, lb in ipairs(lobes) do
    local sway = L.range(-10, 10)
    L.blade(c, topx, topy + 14, (topx + lb[1]) / 2 + sway, (topy + lb[2]) / 2 + 20, lb[1], lb[2] + lb[4] * .2, tr.wt * S * .55, BARK[1], BARK[2], BARK[3], 1, false)
  end
  L.trunk(c, tr.x * S, base, tr.h * S, tr.wb * S, tr.wt * S, tr.lean, tr.flare or .6, seedv, BARK, MOSS)
  -- roots spreading at the foot
  for side = -1, 1, 2 do
    L.blade(c, tr.x * S + side * tr.wb * S * .5, base - 8, tr.x * S + side * tr.wb * S * 1.4, base - 2, tr.x * S + side * tr.wb * S * 2.4, base, tr.wb * S * .38, BARK[1], BARK[2], BARK[3], 1, false)
  end
  L.crown(c, lobes, LEAF, CYAN, spec.density or 1)
  c.save(DIR .. "/fantasi_pixel_" .. name .. ".aseprite", {}, OPTS)
end

tree("pohon_lebat_a", 190, 226, { trunk = { x = 95, h = 128, wb = 12, wt = 8, lean = .03, flare = .7 },
  lobes = { { 95, 112, 62, 34 }, { 48, 98, 42, 34 }, { 142, 98, 42, 34 }, { 70, 62, 46, 38 }, { 122, 62, 46, 38 }, { 95, 78, 66, 52 } } }, 5)
tree("pohon_lebat_b", 140, 196, { trunk = { x = 70, h = 112, wb = 9.5, wt = 6, lean = -.03, flare = .7 },
  lobes = { { 70, 92, 46, 28 }, { 38, 84, 32, 28 }, { 102, 84, 32, 28 }, { 70, 54, 44, 38 }, { 70, 70, 52, 40 } } }, 8)
tree("pohon_rindang", 300, 252, { trunk = { x = 150, h = 118, wb = 15, wt = 9, lean = .02, flare = .8 },
  lobes = { { 150, 98, 114, 42 }, { 70, 118, 56, 32 }, { 230, 118, 56, 32 }, { 110, 62, 64, 40 }, { 192, 64, 64, 40 }, { 150, 82, 90, 50 } } }, 12)
tree("pohon_sedang", 124, 156, { trunk = { x = 62, h = 86, wb = 8, wt = 5, lean = .02, flare = .7 },
  lobes = { { 62, 62, 46, 36 }, { 34, 80, 26, 22 }, { 90, 80, 26, 22 }, { 62, 40, 32, 28 } } }, 15)
tree("pohon_muda", 66, 98, { trunk = { x = 33, h = 54, wb = 4.5, wt = 3, lean = .04, flare = .5 },
  lobes = { { 33, 36, 24, 24 }, { 20, 54, 15, 14 }, { 46, 54, 15, 14 }, { 33, 22, 18, 16 } } }, 19)
tree("pohon_besar", 220, 236, { trunk = { x = 110, h = 150, wb = 19, wt = 11, lean = .02, flare = .9 },
  lobes = { { 110, 100, 84, 40 }, { 52, 106, 48, 34 }, { 168, 106, 48, 34 }, { 82, 54, 52, 38 }, { 140, 56, 52, 38 }, { 110, 76, 80, 54 } } }, 23)

-- the rocks, on one sheet: slice, width, height in world pixels, rx, ry, seed, mossy
local STONE = { H("100e22"), H("3a3658"), H("8a7eaa") }
local ROCKS = {
  { "batu_a", 92, 56, 40, 24, 3, true }, { "batu_b", 70, 44, 30, 18, 7, true }, { "batu_c", 54, 34, 23, 14, 11, false },
  { "batu_d", 124, 72, 54, 32, 13, true }, { "batu_e", 40, 26, 16, 10, 17, false }, { "batu_f", 82, 48, 36, 20, 21, true },
  { "batu_besar", 156, 100, 70, 44, 25, true },
}
local gap = 6
local x = 0
local sheet_h = 0
for _, r in ipairs(ROCKS) do x = x + r[2] * S + gap; sheet_h = math.max(sheet_h, r[3] * S) end
x = x - gap
x = math.ceil(x / 3) * 3
sheet_h = math.ceil(sheet_h / 3) * 3
local c = L.canvas(x, sheet_h)
local slices = {}
local ox = 0
for _, r in ipairs(ROCKS) do
  L.reseed(r[6] * 3)
  local w, h = r[2] * S, r[3] * S
  c.window(ox, 0, w, h)
  L.rock(c, w / 2, h - r[5] * S * .8, r[4] * S, r[5] * S, r[6], STONE, r[7] and MOSS or nil)
  slices[#slices + 1] = { r[1], ox, 0, w, h }
  ox = ox + w + gap
end
c.save(DIR .. "/fantasi_pixel_batu.aseprite", slices, OPTS)
print("POHON_LUKIS=OK")
