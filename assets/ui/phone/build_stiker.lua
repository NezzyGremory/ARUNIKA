-- The sticker Fillya sends: herself, small and round, waving. 72 x 72 with a white cut edge.
-- Never overwrites an existing file.
--   Aseprite.exe -b --script-param dir=<this folder> --script build_stiker.lua

local DIR = app.params["dir"]
assert(DIR, "pass --script-param dir=<folder>")
local PATH = app.fs.joinPath(DIR, "stiker_hi.aseprite")
if app.fs.isFile(PATH) then print("kept stiker_hi") return end

local N = 72
local function hex(h) return app.pixelColor.rgba(tonumber(h:sub(1, 2), 16), tonumber(h:sub(3, 4), 16), tonumber(h:sub(5, 6), 16), 255) end
local INK, HAIR, LIT, DEEP = hex("2a1f3a"), hex("5d4680"), hex("8668ac"), hex("40305c")
local SKIN, WARM, BLUSH = hex("fbdcc6"), hex("edb79e"), hex("f2958e")
local COAT, COAT_LIT, SHIRT, GOLD = hex("3a3f66"), hex("565d8c"), hex("f6f3ee"), hex("f4c04c")
local grid = {}
local function px(x, y, c) x, y = math.floor(x + 0.5), math.floor(y + 0.5); if x >= 0 and y >= 0 and x < N and y < N then grid[y * N + x] = c end end
local function oval(cx, cy, rx, ry, c, keep)
  for y = math.floor(cy - ry), math.ceil(cy + ry) do for x = math.floor(cx - rx), math.ceil(cx + rx) do
    if ((x - cx) / rx) ^ 2 + ((y - cy) / ry) ^ 2 <= 1 and (not keep or keep(x, y)) then px(x, y, c) end
  end end
end
-- A shape with its own ink line round it.
local function solid(cx, cy, rx, ry, c) oval(cx, cy, rx + 1, ry + 1, INK); oval(cx, cy, rx, ry, c) end
local function stroke(points, c) for i = 1, #points - 1 do
  local a, b = points[i], points[i + 1]
  local n = math.max(math.abs(b[1] - a[1]), math.abs(b[2] - a[2]), 1)
  for k = 0, n do px(a[1] + (b[1] - a[1]) * k / n, a[2] + (b[2] - a[2]) * k / n, c) end
end end
local function thick(x0, y0, x1, y1, r, c) for k = 0, 24 do oval(x0 + (x1 - x0) * k / 24, y0 + (y1 - y0) * k / 24, r, r, c) end end

-- Hair behind her: a high tail swinging to the left, tied in gold.
for pass = 1, 2 do
  local g, c = pass == 1 and 1 or 0, pass == 1 and INK or HAIR
  thick(21, 14, 11, 20, 5 + g, c); thick(11, 20, 8, 32, 4.4 + g, c); thick(8, 32, 11, 40, 2 + g, c)
end
stroke({ { 17, 13 }, { 9, 19 }, { 6, 29 } }, LIT); stroke({ { 14, 22 }, { 11, 31 }, { 12, 38 } }, DEEP)
-- Body: navy blazer, white shirt, gold pin.
for y = 49, 66 do
  local half = math.min(13, 8 + (y - 49) * 0.6)
  for x = 30 - half - 1, 30 + half + 1 do px(x, y, INK) end
  for x = 30 - half, 30 + half do px(x, y, x < 30 - half + 3 and COAT_LIT or COAT) end
end
for y = 49, 60 do local h = 5 - (y - 49) // 2; for x = 30 - h, 30 + h do px(x, y, SHIRT) end end
stroke({ { 24, 49 }, { 30, 61 }, { 36, 49 } }, INK); stroke({ { 30, 61 }, { 30, 66 } }, INK)
oval(37, 58, 1.3, 1.3, GOLD); px(32, 64, GOLD)
-- The arm she waves with.
thick(41, 56, 49, 49, 4.4, INK); thick(41, 56, 49, 49, 3.4, COAT); stroke({ { 41, 53 }, { 47, 48 } }, COAT_LIT)
thick(50, 47, 51, 45, 3.4, INK); thick(50, 47, 51, 45, 2.4, SHIRT)
for _, f in ipairs({ { 47, 36 }, { 50, 34 }, { 54, 35 }, { 57, 38 } }) do thick(52, 42, f[1], f[2], 2.4, INK) end
solid(52, 41, 4, 4, SKIN)
for _, f in ipairs({ { 47, 36 }, { 50, 34 }, { 54, 35 }, { 57, 38 } }) do thick(52, 41, f[1], f[2], 1.2, SKIN) end
stroke({ { 50, 43 }, { 53, 44 } }, WARM)
-- Head: hair first, then the face under a side parting.
solid(29, 29, 19, 18, HAIR)
oval(30, 34, 15, 14.5, INK); oval(30, 34, 14, 13.5, SKIN)
oval(30, 34, 14, 13.5, WARM, function(x, y) return y > 44 end)
local function fringe(x) return 25 + math.abs(x - 36) * (x < 36 and 0.42 or 0.8) - math.abs((x - 13) % 7 - 3) * 0.8 end
for y = 14, 46 do for x = 14, 46 do
  if y < fringe(x) and ((x - 30) / 15) ^ 2 + ((y - 34) / 14.5) ^ 2 <= 1 then px(x, y, HAIR) end
end end
for x = 17, 43 do if ((x - 30) / 14) ^ 2 + ((fringe(x) - 34) / 13.5) ^ 2 <= 1 then px(x, fringe(x), INK) end end
for x = 14, 40 do
  local y = 19 + (x - 27) ^ 2 * 0.028
  if x % 7 ~= 3 then px(x, y, LIT); px(x, y + 1, LIT) end
  if x % 3 == 0 then px(x, y + 2, LIT) end
end
stroke({ { 36, 12 }, { 37, 18 }, { 36, 24 } }, DEEP); stroke({ { 22, 14 }, { 17, 20 }, { 14, 27 } }, DEEP)
thick(13, 34, 13, 42, 2.4, INK); thick(13, 33, 13, 41, 1.4, HAIR); thick(46, 33, 47, 41, 2.4, INK); thick(46, 33, 47, 40, 1.4, HAIR)
solid(19, 14, 2.4, 2.4, GOLD); px(18, 13, SHIRT)
-- Round glasses over laughing eyes.
for _, e in ipairs({ 24, 37 }) do
  for a = 0, 47 do local t = a / 48 * 2 * math.pi; px(e + math.cos(t) * 5.2, 35 + math.sin(t) * 4.8, INK) end
  stroke({ { e - 3, 36 }, { e - 1, 34 }, { e + 1, 34 }, { e + 3, 36 } }, INK); stroke({ { e - 2, 35 }, { e, 33 }, { e + 2, 35 } }, INK)
  px(e + 3, 32, SHIRT); px(e + 2, 31, SHIRT)
end
stroke({ { 29, 34 }, { 32, 34 } }, INK)
for _, b in ipairs({ 18, 41 }) do for i = 0, 2 do px(b + i, 41, BLUSH); px(b + i, 42, BLUSH) end end
for y = 41, 45 do local h = 4 - (y - 41); for x = 30 - h, 30 + h do px(x, y, y > 43 and hex("ee7f78") or hex("8e2f45")) end end
stroke({ { 26, 41 }, { 34, 41 } }, INK); stroke({ { 26, 42 }, { 29, 46 }, { 31, 46 }, { 34, 42 } }, INK); stroke({ { 28, 42 }, { 32, 42 } }, SHIRT)
-- "HI!", cut like the letters on a school banner.
local WORD = { H = { "##..##", "##..##", "##..##", "######", "######", "##..##", "##..##", "##..##" },
  I = { "####", ".##.", ".##.", ".##.", ".##.", ".##.", ".##.", "####" }, B = { "##", "##", "##", "##", "..", "..", "##", "##" } }
local function letter(rows, x0, y0, drop)
  for pass = 1, 3 do for y, row in ipairs(rows) do for x = 1, #row do if row:sub(x, x) == "#" then
    local X, Y = x0 + x - 1, y0 + y - 1
    if pass == 1 then for j = -1, 2 do for i = -1, 1 do px(X + i, Y + j, INK) end end
    elseif pass == 2 then px(X, Y + 1, hex("c8503c"))
    else px(X, Y, y < 4 and hex("ffe08a") or GOLD) end
  end end end end
end
letter(WORD.H, 46, 10); letter(WORD.I, 55, 8); letter(WORD.B, 62, 9)
-- Two strokes for the waving hand.
stroke({ { 61, 34 }, { 64, 38 }, { 64, 42 } }, hex("f08a48")); stroke({ { 60, 47 }, { 62, 50 } }, hex("f08a48"))

local s = Sprite(N, N, ColorMode.RGB)
s.layers[1].name = "fillya"
local img = Image(N, N, ColorMode.RGB)
for y = 0, N - 1 do for x = 0, N - 1 do
  local c = grid[y * N + x]
  if not c then
    for j = -3, 3 do for i = -3, 3 do
      if i * i + j * j <= 10 and x + i >= 0 and x + i < N and y + j >= 0 and y + j < N and grid[(y + j) * N + x + i] then c = hex("ffffff") end
    end end
  end
  if c then img:drawPixel(x, y, c) end
end end
s:newCel(s.layers[1], 1, img, Point(0, 0))
s:saveAs(PATH)
s:saveCopyAs(app.fs.joinPath(DIR, "stiker_hi.png"))
print("made stiker_hi")
