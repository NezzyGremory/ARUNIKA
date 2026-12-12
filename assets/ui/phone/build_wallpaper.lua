-- Raka's phone wallpaper: an original anime-style young woman under a pastel evening sky.
-- 142 x 204, the size of the phone's screen. Never overwrites an existing file.
--   Aseprite.exe -b --script-param dir=<this folder> --script build_wallpaper.lua

local DIR = app.params["dir"]
assert(DIR, "pass --script-param dir=<folder>")
local PATH = DIR .. "/wallpaper.aseprite"
if app.fs.isFile(PATH) then print("kept existing wallpaper") return end

local W, H = 142, 204
local function hex(h)
  return app.pixelColor.rgba(tonumber(h:sub(1, 2), 16), tonumber(h:sub(3, 4), 16), tonumber(h:sub(5, 6), 16), 255)
end
local img = Image(W, H)
local function px(x, y, c)
  x, y = math.floor(x), math.floor(y)
  if x >= 0 and y >= 0 and x < W and y < H then img:drawPixel(x, y, c) end
end
local function ellipse(cx, cy, rx, ry, c)
  for y = math.floor(cy - ry), math.ceil(cy + ry) do
    for x = math.floor(cx - rx), math.ceil(cx + rx) do
      if ((x - cx) / rx) ^ 2 + ((y - cy) / ry) ^ 2 <= 1 then px(x, y, c) end
    end
  end
end
local function poly(points, c)
  for y = 0, H - 1 do
    local cuts = {}
    for i = 1, #points do
      local a, b = points[i], points[i % #points + 1]
      if (a[2] <= y and b[2] > y) or (b[2] <= y and a[2] > y) then
        cuts[#cuts + 1] = a[1] + (y - a[2]) / (b[2] - a[2]) * (b[1] - a[1])
      end
    end
    table.sort(cuts)
    for i = 1, #cuts - 1, 2 do
      for x = math.floor(cuts[i] + 0.5), math.floor(cuts[i + 1] + 0.5) do px(x, y, c) end
    end
  end
end
local function line(x0, y0, x1, y1, c)
  local n = math.floor(math.max(math.abs(x1 - x0), math.abs(y1 - y0), 1))
  for i = 0, n do px(x0 + (x1 - x0) * i / n + 0.5, y0 + (y1 - y0) * i / n + 0.5, c) end
end
local function path(points, c)
  for i = 1, #points - 1 do line(points[i][1], points[i][2], points[i + 1][1], points[i + 1][2], c) end
end
local function outlined(points, fill, ink)
  poly(points, fill)
  local closed = {}
  for i, p in ipairs(points) do closed[i] = p end
  closed[#closed + 1] = points[1]
  path(closed, ink)
end

local INK = hex("4a2a3a")
local HAIR, HAIR_D, HAIR_L, HAIR_H = hex("8a4a52"), hex("62303f"), hex("b0666a"), hex("e0a0a0")
local SKIN, SKIN_S, BLUSH = hex("ffe0c8"), hex("eeb6a2"), hex("f79a9a")
local TOP, TOP_S, TOP_L = hex("a8d8cc"), hex("78b4ae"), hex("d4f0e6")

-- sky: dusk lavender down to warm pink, softly dithered between bands
local sky = { "5a4a86", "73569a", "9465a8", "bb78ae", "e08fae", "f4a9a8", "fcc6a8", "ffe0b8" }
for y = 0, H - 1 do
  for x = 0, W - 1 do
    local t = y / H * (#sky - 1)
    local i = math.floor(t)
    if t - i > (((x % 2) * 2 + (y % 2) * 3) % 4) / 4 + 0.12 then i = i + 1 end
    px(x, y, hex(sky[math.min(#sky, i + 1)]))
  end
end
for _, c in ipairs({ { 14, 72, 16 }, { 30, 76, 11 }, { 128, 60, 14 }, { 112, 66, 10 } }) do
  ellipse(c[1], c[2], c[3], c[3] * 0.45, hex("f6c2cc")); ellipse(c[1] - 2, c[2] - 2, c[3] * 0.7, c[3] * 0.3, hex("ffdbe0"))
end
for _, s in ipairs({ { 12, 14 }, { 128, 10 }, { 118, 40 }, { 24, 46 }, { 132, 88 }, { 8, 108 } }) do
  px(s[1], s[2], hex("ffffff"))
  for d = 1, 2 do
    local c = d == 1 and hex("ffe8f4") or hex("d8b8e0")
    px(s[1] - d, s[2], c); px(s[1] + d, s[2], c); px(s[1], s[2] - d, c); px(s[1], s[2] + d, c)
  end
end

-- hair behind: long and loose, falling past the shoulders
outlined({ { 46, 68 }, { 58, 57 }, { 76, 55 }, { 92, 61 }, { 104, 76 }, { 108, 98 }, { 107, 124 }, { 115, 148 }, { 122, 172 },
  { 108, 168 }, { 112, 188 }, { 92, 176 }, { 50, 178 }, { 30, 190 }, { 34, 170 }, { 20, 172 }, { 30, 148 }, { 36, 122 }, { 34, 96 }, { 37, 80 } }, HAIR_D, INK)
for _, s in ipairs({ { { 42, 104 }, { 40, 130 }, { 30, 164 } }, { { 100, 100 }, { 102, 134 }, { 114, 164 } },
  { { 46, 128 }, { 42, 154 }, { 36, 178 } }, { { 96, 130 }, { 100, 154 }, { 104, 172 } } }) do path(s, HAIR) end

-- neck and shoulders in a soft knit top
poly({ { 61, 128 }, { 79, 128 }, { 80, 152 }, { 60, 152 } }, SKIN)
poly({ { 61, 134 }, { 79, 134 }, { 79, 140 }, { 70, 144 }, { 61, 138 } }, SKIN_S)
line(61, 128, 60, 148, INK); line(79, 128, 80, 148, INK)
outlined({ { 58, 148 }, { 70, 158 }, { 82, 148 }, { 101, 156 }, { 113, 174 }, { 118, 203 }, { 22, 203 }, { 27, 174 }, { 40, 156 } }, TOP, INK)
poly({ { 94, 160 }, { 110, 176 }, { 116, 202 }, { 98, 202 } }, TOP_S)
path({ { 56, 150 }, { 70, 163 }, { 84, 150 } }, TOP_L); path({ { 56, 151 }, { 70, 164 }, { 84, 151 } }, TOP_S)
line(42, 180, 45, 202, TOP_S); line(96, 182, 94, 202, TOP_S)

-- face: round cheeks, small chin
outlined({ { 46, 84 }, { 52, 74 }, { 66, 68 }, { 80, 70 }, { 92, 80 }, { 95, 96 }, { 93, 112 }, { 86, 124 }, { 76, 132 },
  { 70, 134 }, { 64, 132 }, { 54, 124 }, { 47, 112 }, { 45, 98 } }, SKIN, INK)
path({ { 50, 112 }, { 57, 124 }, { 66, 131 } }, SKIN_S)

-- eyes: big, violet, two catch-lights each
for _, e in ipairs({ { 57, -1 }, { 83, 1 } }) do
  local x = e[1]
  ellipse(x, 103, 7, 8, hex("fff6f4"))
  ellipse(x, 104, 5, 7, hex("5a3a7a"))
  ellipse(x, 107, 4, 3.5, hex("a070c0"))
  ellipse(x, 102, 2.2, 3, hex("2a1a3a"))
  ellipse(x - 2, 100, 1.8, 2, hex("ffffff")); px(x + 2, 108, hex("ffffff")); px(x + 3, 107, hex("ffffff"))
  -- lashes
  path({ { x - 7, 99 }, { x - 4, 95 }, { x + 3, 95 }, { x + 7, 98 } }, INK)
  path({ { x - 6, 98 }, { x - 3, 96 }, { x + 3, 96 }, { x + 6, 99 } }, INK)
  line(x + e[2] * 7, 98, x + e[2] * 10, 96, INK)
  line(x - 3, 112, x + 3, 112, SKIN_S)
end
path({ { 50, 90 }, { 56, 88 }, { 63, 89 } }, HAIR); path({ { 77, 89 }, { 84, 88 }, { 90, 90 } }, HAIR)
-- blush, nose, a happy mouth
for _, x in ipairs({ 52, 88 }) do
  ellipse(x, 116, 6, 3, hex("ffc4b8"))
  for i = -1, 1 do line(x + i * 3, 117, x + i * 3 + 1, 115, BLUSH) end
end
px(70, 114, SKIN_S); px(71, 115, SKIN_S)
poly({ { 65, 120 }, { 75, 120 }, { 72, 125 }, { 68, 125 } }, hex("a83a52"))
line(69, 124, 72, 124, hex("f08090")); line(65, 120, 75, 120, INK); path({ { 65, 120 }, { 68, 125 }, { 72, 125 }, { 75, 120 } }, INK)

-- fringe and the two side locks framing the face
outlined({ { 43, 92 }, { 42, 76 }, { 52, 63 }, { 68, 58 }, { 84, 61 }, { 95, 72 }, { 99, 92 }, { 91, 84 }, { 90, 96 },
  { 83, 82 }, { 77, 93 }, { 74, 79 }, { 66, 91 }, { 63, 80 }, { 55, 94 }, { 53, 82 } }, HAIR, INK)
outlined({ { 43, 82 }, { 50, 78 }, { 47, 100 }, { 49, 118 }, { 45, 134 }, { 50, 150 }, { 41, 142 }, { 38, 122 }, { 39, 100 } }, HAIR, INK)
outlined({ { 97, 80 }, { 91, 78 }, { 94, 100 }, { 92, 118 }, { 97, 136 }, { 91, 150 }, { 101, 142 }, { 103, 120 }, { 102, 98 } }, HAIR, INK)
path({ { 50, 74 }, { 58, 68 }, { 68, 65 }, { 80, 66 }, { 90, 73 } }, HAIR_H)
path({ { 54, 73 }, { 62, 69 }, { 74, 68 } }, HAIR_L); path({ { 80, 69 }, { 88, 76 } }, HAIR_L)
path({ { 43, 96 }, { 42, 120 }, { 44, 134 } }, HAIR_L); path({ { 98, 96 }, { 99, 122 }, { 95, 140 } }, HAIR_L)
-- one curl sticking up
path({ { 70, 58 }, { 72, 50 }, { 80, 47 }, { 84, 50 } }, HAIR); path({ { 70, 57 }, { 71, 50 }, { 79, 46 } }, INK)

-- a flower clip
for _, p in ipairs({ { 0, -4 }, { 4, -1 }, { 2, 4 }, { -3, 3 }, { -4, -2 } }) do ellipse(90 + p[1], 72 + p[2], 3, 3, hex("ff9ec4")); px(89 + p[1], 71 + p[2], hex("ffd0e4")) end
ellipse(90, 72, 2, 2, hex("ffe070"))

-- her hand beside her cheek in a small peace sign
outlined({ { 96, 156 }, { 98, 138 }, { 100, 132 }, { 112, 134 }, { 114, 144 }, { 112, 158 }, { 116, 176 }, { 100, 178 } }, TOP, INK)
for _, f in ipairs({ { { 100, 120 }, { 102, 106 }, { 106, 106 }, { 107, 122 } }, { { 107, 122 }, { 113, 110 }, { 117, 112 }, { 113, 126 } } }) do
  outlined({ f[1], f[2], f[3], f[4], { 108, 132 }, { 101, 132 } }, SKIN, INK)
end
outlined({ { 99, 124 }, { 108, 122 }, { 115, 127 }, { 113, 136 }, { 101, 137 }, { 98, 131 } }, SKIN, INK)
line(102, 130, 109, 129, SKIN_S)
line(99, 137, 113, 136, TOP_L); line(99, 139, 113, 138, TOP_S)

-- drifting petals
for i, p in ipairs({ { 16, 128 }, { 126, 118 }, { 12, 160 }, { 130, 190 }, { 22, 92 }, { 120, 84 }, { 10, 190 } }) do
  ellipse(p[1], p[2], 3, 2, hex("ffc8dc")); px(p[1] + (i % 2) * 2 - 1, p[2] - 1, hex("ffffff"))
end

local s = Sprite(W, H)
s:newCel(s.layers[1], 1, img, Point(0, 0))
s:saveAs(PATH)
print("made wallpaper")
