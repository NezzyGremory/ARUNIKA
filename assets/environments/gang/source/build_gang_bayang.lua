-- Where the morning sun does not reach in Gang Kenanga: the shadow the houses opposite throw
-- over the walls and the road, with their tank, aerials, wires and washing. Opaque is shade,
-- half is its soft edge, empty is sun. The game darkens with it; it is never seen itself.
-- 1240 x 240, the size of the lane. Never overwrites an existing file.
--   Aseprite.exe -b --script-param dir=<this folder> --script build_gang_bayang.lua

local DIR = app.params["dir"]
assert(DIR, "pass --script-param dir=<source folder>")
local OUT = app.fs.joinPath(DIR, "gang_bayang.aseprite")
if app.fs.isFile(OUT) then print("kept gang_bayang") return end

local W, H, FLOOR = 1240, 240, 192
local shade = {}
local function on(x, y) x, y = math.floor(x + 0.5), math.floor(y + 0.5); if x >= 0 and x < W and y >= 0 and y < H then shade[y * W + x] = true end end
local function box(x, y, w, h) for j = y, y + h - 1 do for i = x, x + w - 1 do on(i, j) end end end
local function line(x0, y0, x1, y1) local n = math.max(math.abs(x1 - x0), math.abs(y1 - y0)); for i = 0, n do on(x0 + (x1 - x0) * i / n, y0 + (y1 - y0) * i / n) end end

-- The sun is behind the left shoulder: lower down, everything has moved to the right, and
-- along the ground much faster.
local function moved(y) return y <= FLOOR and (y - 90) * 0.3 or (FLOOR - 90) * 0.3 + (y - FLOOR) * 1.15 end

-- { from, to, the height of its edge across t = 0..1 }; between them the sun comes through.
local function flat(y) return function() return y end end
local function gable(edge, ridge) return function(t) return edge - (edge - ridge) * (1 - math.abs(t * 2 - 1)) end end
local HOUSES = {
  { -60, 196, flat(92) }, { 318, 500, gable(112, 74) }, { 500, 552, flat(118) }, { 552, 664, flat(88) },
  { 738, 918, gable(116, 80) }, { 918, 1004, function(t) return 100 - math.sin(t * math.pi) * 22 - math.sin(t * 23) * 4 end },
  { 1004, 1072, flat(102) }, { 1126, 1300, gable(108, 76) },
}
for y = 0, H - 1 do for x = 0, W - 1 do
  local from = x - moved(y)
  for _, h in ipairs(HOUSES) do
    if from >= h[1] and from < h[2] and y >= h[3]((from - h[1]) / (h[2] - h[1])) then
      -- Sun through the leaves of the tree over there.
      local leaf = h[1] == 918 and y < 168 and (math.sin(x * 0.55 + y * 0.2) + math.sin(y * 0.62 - x * 0.17) + math.sin((x + y) * 0.31)) > 1.5
      if not leaf then on(x, y) end
    end
  end
end end
-- What stands on the roofs: a tank, aerials, a satellite dish, eaves.
box(96, 66, 34, 20); box(99, 63, 28, 3); for _, x in ipairs({ 99, 112, 125 }) do box(x, 86, 2, 8) end
line(168, 50, 168, 92); line(158, 54, 178, 54); line(160, 59, 176, 59); line(162, 64, 174, 64)
line(470, 56, 470, 92); line(460, 60, 481, 58); line(462, 66, 479, 64)
for a = 0, 40 do local t = a / 40 * 3.14; for r = 0, 9 do on(590 + math.cos(t) * r, 76 + math.sin(t) * r * 0.8) end end; line(590, 80, 590, 90)
line(838, 60, 838, 84); line(829, 64, 848, 64); line(831, 69, 846, 69)
for x = 552, 664, 8 do box(x + 2, 85, 4, 3) end
-- Wires from house to house, and a line of washing across the widest gap.
local function wire(x0, y0, x1, y1, sag) for x = x0, x1 do local t = (x - x0) / (x1 - x0); on(x, y0 + (y1 - y0) * t + math.sin(t * math.pi) * sag) end end
wire(168, 70, 470, 70, 24); wire(470, 72, 838, 72, 30); wire(838, 76, 1240, 70, 34); wire(0, 74, 168, 78, 8)
wire(196, 100, 340, 104, 10)
for i, w in ipairs({ 13, 10, 15 }) do
  local x = 222 + i * 22
  box(x, 109, w, i == 2 and 16 or 22); if i ~= 2 then box(x - 3, 110, 3, 8); box(x + w, 110, 3, 8) end
end
-- Two sparrows.
for _, x in ipairs({ 704, 712 }) do box(x, 98, 4, 3); on(x + 4, 98); on(x - 1, 100) end

local s = Sprite(W, H, ColorMode.RGB)
s.layers[1].name = "bayang"
local img = Image(W, H, ColorMode.RGB)
for y = 0, H - 1 do for x = 0, W - 1 do
  local here = shade[y * W + x]
  local touching = shade[y * W + math.min(W - 1, x + 1)] or shade[y * W + math.max(0, x - 1)] or shade[math.max(0, y - 1) * W + x] or shade[math.min(H - 1, y + 1) * W + x]
  if here then img:drawPixel(x, y, app.pixelColor.rgba(40, 38, 72, 255))
  elseif touching then img:drawPixel(x, y, app.pixelColor.rgba(40, 38, 72, 110)) end
end end
s:newCel(s.layers[1], 1, img, Point(0, 0))
s:saveAs(OUT)
print("made gang_bayang")
