-- The town behind Station Arunika (a low north-coast Javanese town in the manner of
-- Pekalongan), extra street props, and a detail layer on the station buildings.
--   Aseprite.exe -b --script-param dir=<this folder> --script build_city.lua
-- Existing files and layers are left alone, so hand edits are safe.

local DIR = app.params["dir"]
assert(DIR, "pass --script-param dir=<source folder>")

local function hex(h, a)
  return app.pixelColor.rgba(tonumber(h:sub(1, 2), 16), tonumber(h:sub(3, 4), 16), tonumber(h:sub(5, 6), 16), a or 255)
end

local img
local OX, OY = 0, 0

local function px(x, y, c)
  x, y = x + OX, y + OY
  if x >= 0 and y >= 0 and x < img.width and y < img.height then img:drawPixel(x, y, c) end
end

local function rect(x, y, w, h, c)
  for j = y, y + h - 1 do for i = x, x + w - 1 do px(i, j, c) end end
end

local function box(x, y, w, h, fill, ink)
  rect(x, y, w, h, ink); rect(x + 1, y + 1, w - 2, h - 2, fill)
end

local function line(x0, y0, x1, y1, c)
  local steps = math.max(math.abs(x1 - x0), math.abs(y1 - y0), 1)
  for i = 0, steps do
    px(math.floor(x0 + (x1 - x0) * i / steps + 0.5), math.floor(y0 + (y1 - y0) * i / steps + 0.5), c)
  end
end

local function disc(cx, cy, r, c)
  for y = -r, r do for x = -r, r do
    if x * x + y * y <= r * r + r * 0.6 then px(cx + x, cy + y, c) end
  end end
end

local FONT = {
  A = "010101111101101", B = "110101110101110", C = "011100100100011", D = "110101101101110",
  E = "111100110100111", F = "111100110100100", G = "011100101101011", H = "101101111101101",
  I = "111010010010111", J = "001001001101010", K = "101101110101101", L = "100100100100111",
  M = "101111111101101", N = "110101101101101", O = "010101101101010", P = "110101110100100",
  R = "110101110101101", S = "011100010001110", T = "111010010010010", U = "101101101101111",
  W = "101101111111101", Y = "101101010010010", [" "] = "000000000000000",
}

local function text(x, y, s, c)
  for n = 1, #s do
    local glyph = assert(FONT[s:sub(n, n)], "no glyph for " .. s:sub(n, n))
    for i = 0, 14 do
      if glyph:sub(i + 1, i + 1) == "1" then px(x + (n - 1) * 4 + i % 3, y + i // 3, c) end
    end
  end
end

local function sign(cx, y, label, fill, ink)
  local w = #label * 4 + 5
  box(cx - w // 2, y, w, 9, fill, hex("3a3040"))
  text(cx - w // 2 + 3, y + 2, label, ink)
end

---------------------------------------------------------------- the town

local INK = hex("4a3f52")
local LIT, DARK = hex("f4d492"), hex("5d6a80")

local function window(x, y, w, h, lit, arch)
  box(x, y, w, h, lit and LIT or DARK, INK)
  if arch then
    px(x, y, 0); px(x + w - 1, y, 0)
    rect(x + 1, y, w - 2, 1, INK)
  end
  line(x + w // 2, y + 1, x + w // 2, y + h - 2, INK)
  rect(x + 1, y + h // 2, w - 2, 1, lit and hex("d8a866") or hex("4c576c"))
  rect(x - 1, y + h, w + 2, 1, hex("d9ccb4"))
end

-- A tiled gable roof sitting on top of a wall at y.
local function gable(x, w, y, h, colour, shade)
  for j = 0, h - 1 do
    local cut = (h - 1 - j) * 2
    local l, r = x - 3 + cut, x + w + 2 - cut
    for i = l, r do px(i, y - h + j, ((i + (j // 3) * 2) % 5 == 0 or j % 3 == 2) and shade or colour) end
    px(l, y - h + j, INK); px(r, y - h + j, INK)
  end
  line(x - 3 + (h - 1) * 2, y - h - 1, x + w + 2 - (h - 1) * 2, y - h - 1, INK)
end

local function wall(x, top, w, fill, shade)
  rect(x, top, w, 192 - top, fill)
  rect(x + w - 4, top, 4, 192 - top, shade)
  line(x, top, x, 191, INK); line(x + w - 1, top, x + w - 1, 191, INK)
  -- Old plaster: flakes and rain streaks.
  for i = 0, w // 3 do
    local sx, sy = x + 3 + (i * 37) % (w - 8), top + 5 + (i * 23) % (184 - top)
    rect(sx, sy, 2, 1, shade)
  end
  for i = 0, w // 17 do line(x + 6 + i * 17, top + 1, x + 6 + i * 17, top + 4 + i % 4, shade) end
end

local function awning(x, y, w, a, b)
  for i = 0, w - 1 do
    local c = (i // 4) % 2 == 0 and a or b
    for j = 0, 5 do px(x + i, y + j, c) end
    if i % 4 ~= 3 then px(x + i, y + 6, c) end
  end
  line(x, y - 1, x + w - 1, y - 1, INK)
end

local function ac(x, y)
  box(x, y, 9, 6, hex("cfd0cc"), INK); rect(x + 2, y + 2, 5, 1, hex("8d9098")); line(x + 7, y + 6, x + 7, y + 11, hex("6b6a70"))
end

local function tank(x, roofY)
  line(x + 1, roofY - 4, x + 1, roofY, INK); line(x + 9, roofY - 4, x + 9, roofY, INK)
  box(x, roofY - 14, 11, 11, hex("d18a52"), INK); rect(x + 1, roofY - 11, 9, 1, hex("a9653f")); rect(x + 1, roofY - 7, 9, 1, hex("a9653f"))
end

local function batikCloth(x, y, w, h, base, motif)
  rect(x, y, w, h, base)
  for j = 0, h - 1 do for i = 0, w - 1 do
    if (i + j) % 6 == 0 or (i - j) % 6 == 0 then px(x + i, y + j, motif) end
    if i % 6 == 3 and j % 6 == 3 then px(x + i, y + j, hex("f1e2c0")) end
  end end
  rect(x, y, w, 2, motif); rect(x, y + h - 2, w, 2, motif)
end

-- Two-storey shophouse: balcony, shutters, awning and a painted sign.
local function shophouse(x, w, top, p)
  wall(x, top, w, hex(p.wall), hex(p.shade))
  gable(x, w, top, 10, hex(p.roof), hex(p.roofS))
  rect(x + 1, top + 1, w - 2, 2, hex("e8dcc0"))
  local n = math.max(1, (w - 10) // 20)
  local gap = (w - n * 11) // (n + 1)
  for i = 0, n - 1 do
    local wx = x + gap + i * (11 + gap)
    window(wx, top + 9, 11, 15, (i + p.seed) % 3 ~= 0, p.arch)
    rect(wx - 3, top + 9, 2, 15, hex(p.accent)); rect(wx + 12, top + 9, 2, 15, hex(p.accent))
  end
  rect(x + 2, top + 28, w - 4, 2, hex("d9ccb4"))
  for i = x + 4, x + w - 5, 4 do line(i, top + 22, i, top + 27, INK) end
  line(x + 3, top + 22, x + w - 4, top + 22, INK)
  if p.sign then sign(x + w // 2, top + 32, p.sign, hex(p.accent), hex("f3ead7")) end
  awning(x + 3, top + 45, w - 6, hex(p.accent), hex("e8dcc0"))
  for i = x + 6, x + w - 14, 16 do window(i, top + 56, 12, math.max(8, 190 - top - 56), i % 2 == 0, false) end
end

-- Colonial office: parapet, tall arched windows and white columns.
local function colonial(x, w, top, label)
  wall(x, top, w, hex("d8cfbd"), hex("b7ab97"))
  rect(x - 2, top - 4, w + 4, 5, hex("ece5d5")); line(x - 2, top - 5, x + w + 1, top - 5, INK)
  local cx = x + w // 2
  for j = 0, 14 do
    local half = 22 - j
    rect(cx - half, top - 5 - j, half * 2, 1, hex("ece5d5"))
    px(cx - half - 1, top - 5 - j, INK); px(cx + half, top - 5 - j, INK)
  end
  line(cx - 8, top - 20, cx + 7, top - 20, INK)
  disc(cx, top - 11, 4, INK); disc(cx, top - 11, 3, hex("f3ead7")); line(cx, top - 11, cx, top - 13, INK); line(cx, top - 11, cx + 2, top - 11, INK)
  sign(cx, top + 3, label, hex("5f7268"), hex("f3ead7"))
  for i = x + 9, x + w - 16, 19 do
    window(i, top + 17, 10, 28, (i // 19) % 3 == 0, true)
    window(i, top + 52, 10, 26, (i // 19) % 2 == 0, true)
  end
  for i = x + 3, x + w - 6, 19 do
    rect(i, top + 14, 3, 192 - top - 14, hex("f1ebdd")); rect(i - 1, top + 14, 5, 2, hex("f1ebdd"))
    line(i + 3, top + 16, i + 3, 191, hex("a99d89"))
  end
  rect(x, top + 48, w, 2, hex("ece5d5"))
end

-- Old Chinese-Javanese house with a curved ridge and lanterns.
local function peranakan(x, w, top, label)
  wall(x, top, w, hex("e6d5ae"), hex("c3ae85"))
  gable(x, w, top, 12, hex("a7584a"), hex("853f3c"))
  local l, r = x + 17, x + w - 18
  for i = 0, 7 do
    px(l - i, top - 13 - i * i // 9, INK); px(l - i, top - 14 - i * i // 9, hex("853f3c"))
    px(r + i, top - 13 - i * i // 9, INK); px(r + i, top - 14 - i * i // 9, hex("853f3c"))
  end
  for i = x + 7, x + w - 18, 18 do
    window(i, top + 8, 11, 17, (i % 3) ~= 0, false)
    line(i + 2, top + 9, i + 2, top + 23, hex("8f4a3c")); line(i + 8, top + 9, i + 8, top + 23, hex("8f4a3c"))
  end
  rect(x + 1, top + 29, w - 2, 3, hex("8f4a3c"))
  sign(x + w // 2, top + 35, label, hex("8f4a3c"), hex("f6d989"))
  for _, lx in ipairs({ x + 8, x + w - 9 }) do
    line(lx, top + 32, lx, top + 36, INK); disc(lx, top + 40, 3, hex("d0584a")); px(lx - 1, top + 39, hex("f0a070"))
    line(lx, top + 44, lx, top + 46, hex("e9b95a"))
  end
  for i = x + 5, x + w - 14, 15 do box(i, top + 50, 12, 192 - top - 50, hex("7c5a48"), INK); line(i + 6, top + 52, i + 6, 190, hex("5d4236")) end
end

-- Batik workshop with cloth hung out to dry.
local function batikShop(x, w, top, label)
  wall(x, top, w, hex("c98d68"), hex("a86f52"))
  gable(x, w, top, 9, hex("7a5a58"), hex("604448"))
  sign(x + w // 2, top + 5, label, hex("3f4f6e"), hex("f6d989"))
  line(x + 3, top + 18, x + w - 4, top + 18, INK)
  local cloths = { { "3f4f6e", "d8a866" }, { "8f4a3c", "e8dcc0" }, { "4f7a72", "f0c878" }, { "6a4a78", "e0b0a0" }, { "8a6a34", "2f2a3f" } }
  local n = 0
  for i = x + 5, x + w - 15, 14 do
    n = n + 1
    local c = cloths[(n - 1) % #cloths + 1]
    batikCloth(i, top + 19, 11, 30 + n % 3 * 3, hex(c[1]), hex(c[2]))
    px(i + 1, top + 18, hex("e8dcc0")); px(i + 9, top + 18, hex("e8dcc0"))
  end
  awning(x + 3, top + 58, w - 6, hex("3f4f6e"), hex("e8dcc0"))
end

local function mosque(cx, base, scale)
  local body, dome, edge = hex("9a93a8"), hex("6f8f93"), hex("75708a")
  rect(cx - 34, base - 22, 68, 192 - base + 22, body)
  for i = cx - 30, cx + 26, 11 do rect(i, base - 14, 5, 10, edge); px(i + 2, base - 15, edge) end
  for y = 0, 22 do
    local half = math.floor(20 * math.sqrt(1 - (y / 23) ^ 2) + 0.5)
    rect(cx - half, base - 23 - y, half * 2, 1, dome)
    px(cx - half // 2, base - 23 - y, hex("9bb8b4"))
  end
  line(cx, base - 45, cx, base - 52, edge); disc(cx, base - 54, 2, hex("e2c886")); px(cx + 1, base - 54, dome)
  for _, side in ipairs({ -28, 28 }) do
    disc(cx + side, base - 24, 6, dome)
    line(cx + side, base - 30, cx + side, base - 34, edge)
  end
  -- Minaret.
  local mx = cx + 52
  rect(mx - 5, base - 62, 10, 192 - base + 62, body); line(mx + 3, base - 62, mx + 3, 191, edge)
  for _, y in ipairs({ base - 62, base - 40 }) do rect(mx - 8, y, 16, 3, edge) end
  disc(mx, base - 68, 5, dome); line(mx, base - 73, mx, base - 79, edge); px(mx, base - 80, hex("e2c886"))
  for y = base - 56, base - 10, 12 do rect(mx - 1, y, 2, 4, LIT) end
end

-- Curved clay tiles (genteng) in columns. Used by the houses and the station roofs.
local function tilePixel(x, y, t)
  local col, row = x % 5, y % 6
  local lip = (col == 0 or col == 4) and 4 or 5
  if row >= lip then return t[1] end
  if col == 0 then return t[1] end
  if col == 1 then return row < 2 and t[4] or t[3] end
  if col == 2 then return row == 0 and t[4] or t[3] end
  return t[2]
end

local TILES = {
  brick = { hex("5a2f33"), hex("8a4438"), hex("b25e43"), hex("d5855a") },
  rust = { hex("5c3a2c"), hex("93572f"), hex("bd783c"), hex("e3a35a") },
  old = { hex("43333d"), hex("6a4a4c"), hex("8d625a"), hex("ac8270") },
}

-- A wide roof sloping down to the eaves at y = eave.
local function genteng(x, w, top, eave, t, slope)
  for y = top, eave - 1 do
    local cut = math.max(0, slope - (y - top) * slope // math.max(1, eave - top - 1))
    for i = x + cut, x + w - 1 - cut do
      px(i, y, tilePixel(i, y, (i * 7 + y // 6 * 13) % 23 == 0 and { t[1], t[1], t[2], t[3] } or t))
    end
    px(x + cut, y, INK); px(x + w - 1 - cut, y, INK)
  end
  rect(x + slope, top - 2, w - slope * 2, 3, t[2]); line(x + slope, top - 3, x + w - slope - 1, top - 3, INK)
  for i = x + slope, x + w - slope - 6, 8 do rect(i, top - 2, 6, 1, t[4]) end
  rect(x, eave, w, 2, hex("46333a")); rect(x + 2, eave + 2, w - 4, 3, hex("2f2a3a", 110))
end

-- A small front gable with a plastered triangle.
local function pediment(cx, half, top, base, t, fill)
  for y = top, base do
    local r = (y - top) * half // (base - top)
    rect(cx - r, y, r * 2 + 1, 1, fill)
    for k = 0, 6 do
      px(cx - r - k, y, tilePixel(cx - r - k, y, t)); px(cx + r + k, y, tilePixel(cx + r + k, y, t))
    end
    px(cx - r - 7, y, INK); px(cx + r + 7, y, INK); px(cx - r, y, INK); px(cx + r, y, INK)
  end
  rect(cx - 1, top + 10, 3, 6, hex("55606e"))
end

local function plaster(x, y, w, h, fill, shade)
  rect(x, y, w, h, fill)
  rect(x, y, w, 3, shade)
  rect(x + w - 3, y, 3, h, shade)
  for i = 0, w // 6 do
    local sx, sy = x + 2 + (i * 41) % (w - 5), y + 4 + (i * 29) % math.max(1, h - 6)
    px(sx, sy, shade); px(sx + 1, sy, shade)
  end
  line(x, y, x, y + h - 1, INK); line(x + w - 1, y, x + w - 1, y + h - 1, INK)
end

local function shrub(x, y, w)
  for i = 0, w // 5 do
    local cx, cy = x + i * 5 + 2, y - (i * 7) % 5
    disc(cx, cy, 5, hex("2f5146")); disc(cx - 1, cy - 1, 3, hex("47775a"))
    px(cx - 2, cy - 3, hex("7cab6e")); px(cx + 1, cy - 2, hex("7cab6e")); px(cx - 3, cy, hex("7cab6e"))
  end
end

-- Iron fence on a low wall, with a plastered pillar at each end.
local function fence(x, w, top)
  shrub(x + 6, 176, w - 14)
  rect(x, 180, w, 12, hex("c9cbb4")); rect(x, 180, w, 2, hex("e8e6cf")); rect(x, 190, w, 2, hex("8f9684"))
  for i = x + 3, x + w - 4, 5 do line(i, top + 2, i, 179, hex("2b3548")); px(i, top + 1, hex("2b3548")); px(i, top, hex("55647e")) end
  rect(x, top + 5, w, 2, hex("2b3548")); rect(x, 172, w, 2, hex("2b3548"))
  for _, p in ipairs({ x, x + w // 2 - 4, x + w - 8 }) do
    rect(p, top - 4, 8, 196 - top, hex("dcdcc4")); rect(p + 5, top - 4, 3, 196 - top, hex("aeb29c"))
    rect(p - 1, top - 6, 10, 3, hex("eeeeda")); line(p - 1, top - 3, p + 8, top - 3, INK); line(p, top - 4, p, 191, INK)
  end
end

local function door(x, y, w)
  box(x, y, w, 192 - y, hex("6b4a3c"), INK)
  line(x + w // 2, y + 2, x + w // 2, 190, hex("46302a"))
  for j = y + 4, 186, 6 do line(x + 2, j, x + w - 3, j, hex("83604a")) end
end

local function grille(x, y, w, h)
  box(x, y, w, h, hex("28324a"), INK)
  rect(x + 2, y + 2, w - 4, h - 4, hex("3b4a66"))
  line(x + 3, y + h - 4, x + w - 5, y + 3, hex("5f7394"))
  for i = x + 3, x + w - 3, 4 do line(i, y + 1, i, y + h - 2, INK) end
  rect(x - 1, y - 2, w + 2, 2, hex("6b4a3c")); rect(x - 1, y + h, w + 2, 2, hex("e8e6cf"))
end

local function antenna(x, y)
  line(x, y - 20, x, y, hex("2d2b3d"))
  line(x - 8, y - 18, x + 8, y - 18, hex("2d2b3d"))
  for i = -8, 8, 4 do line(x + i, y - 21, x + i, y - 15, hex("2d2b3d")) end
  line(x - 5, y - 11, x + 5, y - 11, hex("2d2b3d"))
end

local function drum(x, y)
  line(x + 2, y - 3, x + 2, y + 4, INK); line(x + 14, y - 3, x + 14, y + 4, INK)
  box(x, y - 18, 17, 16, hex("d98f45"), INK); rect(x + 2, y - 17, 3, 14, hex("f0b766")); rect(x + 12, y - 17, 4, 14, hex("a9653a"))
  for j = y - 13, y - 5, 4 do line(x + 1, j, x + 15, j, hex("a9653a")) end
  rect(x + 5, y - 20, 7, 2, hex("a9653a"))
end

---------------------------------------------------------------- houses

local function homeHouse(x, w, top, t, wallC, shadeC, gableAt)
  plaster(x + 6, 122, w - 12, 70, hex(wallC), hex(shadeC))
  genteng(x, w, top, 122, t, 9)
  grille(x + 16, 134, 30, 30)
  door(x + w // 2 - 9, 134, 20)
  grille(x + w - 46, 134, 30, 30)
  if gableAt then pediment(x + gableAt, 24, top + 24, 122, t, hex(wallC)) end
  fence(x + 2, w - 4, 156)
end

local function store(x, w)
  local top = 96
  plaster(x, top, w, 96, hex("a9dcae"), hex("7fbb93"))
  rect(x - 1, top - 3, w + 2, 4, hex("d3f0c8")); line(x - 1, top - 4, x + w, top - 4, INK)
  genteng(x, w, top + 16, top + 30, TILES.brick, 0)
  sign(x + w // 2, top + 4, "TOKO BERKAH", hex("2f6a66"), hex("f3f0d0"))
  box(x + 5, 130, w - 10, 62, hex("33384c"), INK)
  local goods = { "6fb6c4", "c9a8d8", "e8d27a", "d9746a", "8cc58a", "e8e6dc" }
  for row = 0, 3 do
    local y = 134 + row * 14
    local i, n = x + 8, row
    while i < x + w - 14 do
      n = n + 1
      local gw, gh = 4 + (n * 3) % 6, 6 + (n * 5) % 5
      box(i, y + 11 - gh, gw, gh, hex(goods[n % #goods + 1]), INK)
      rect(i + 1, y + 12 - gh, gw - 2, 1, hex("ffffff", 130))
      i = i + gw + 1
    end
    rect(x + 6, y + 11, w - 12, 2, hex("9aa2b0"))
  end
end

local function warung(x, w)
  plaster(x, 118, w, 74, hex("d9b98a"), hex("b7946c"))
  genteng(x - 2, w + 4, 92, 118, TILES.rust, 6)
  box(x + 6, 124, w - 12, 16, hex("2f6a5c"), INK)
  text(x + (w - 39) // 2, 126, "SOTO TAUTO", hex("f6e7a8")); text(x + (w - 27) // 2, 133, "PAK SLAMET", hex("e8f0e0"))
  box(x + 6, 142, w - 12, 50, hex("3a2c34"), INK)
  for i = x + 9, x + w - 14, 11 do
    line(i + 2, 143, i + 2, 147, hex("c9b38a"))
    for j = 0, 2 do box(i, 147 + j * 6, 5, 6, hex(({ "e9b95a", "d9746a", "8cc58a" })[(i + j) % 3 + 1]), INK) end
  end
  for i = 0, w - 15 do
    local c = (i // 5) % 2 == 0 and hex("4f8a86") or hex("e8e0c8")
    rect(x + 7 + i, 165, 1, 9, c); px(x + 7 + i, 174, (i % 5 > 0 and i % 5 < 4) and c or hex("3a2c34"))
  end
  box(x + 4, 178, w - 8, 14, hex("8b6440"), INK)
end

local function batikYard(x, w)
  plaster(x + 4, 120, w - 8, 72, hex("e6ddc2"), hex("c4b79a"))
  genteng(x, w, 72, 120, TILES.old, 14)
  drum(x + 18, 72)
  sign(x + w // 2, 124, "BATIK PESISIR", hex("3f4f6e"), hex("f6d989"))
  line(x + 8, 138, x + w - 9, 138, hex("8f7038")); line(x + 8, 139, x + w - 9, 139, hex("c9a25a"))
  local cloths = { { "34518a", "e8c070" }, { "96463c", "f0e0c0" }, { "2f7a68", "f0c878" }, { "6a4284", "e8b0a8" }, { "8a6a2a", "2f2a3f" } }
  local n = 0
  for i = x + 12, x + w - 22, 17 do
    n = n + 1
    local c = cloths[(n - 1) % #cloths + 1]
    batikCloth(i, 140, 14, 38 + n % 3 * 3, hex(c[1]), hex(c[2]))
    line(i, 140, i, 177 + n % 3 * 3, INK)
  end
  shrub(x + 4, 188, w - 10)
end

local function mintShop(x, w)
  plaster(x, 84, w, 108, hex("b9d9d2"), hex("8fbab6"))
  genteng(x - 2, w + 4, 62, 84, TILES.brick, 8)
  for i = x + 10, x + w - 22, 28 do
    window(i, 94, 16, 22, i % 3 == 0, false)
    rect(i - 4, 94, 3, 22, hex("3f6f78")); rect(i + 17, 94, 3, 22, hex("3f6f78"))
  end
  sign(x + w // 2, 124, "APOTEK SEHAT", hex("b5544c"), hex("f8f0e0"))
  awning(x + 3, 136, w - 6, hex("2f6a66"), hex("e8e0c8"))
  grille(x + 8, 150, 32, 40); door(x + 48, 148, 22); grille(x + 76, 150, math.max(10, w - 84), 40)
end

local function oldOffice(x, w)
  colonial(x, w, 104, "KANTOR POS")
  fence(x + 2, w - 4, 166)
end

local function workshop(x, w)
  plaster(x, 122, w, 70, hex("b8a9a0"), hex("93847e"))
  genteng(x - 2, w + 4, 100, 122, TILES.old, 5)
  sign(x + w // 2, 126, "BENGKEL JAYA", hex("8f4a3c"), hex("f6e7a8"))
  box(x + 8, 138, w - 16, 54, hex("332c38"), INK)
  for j = 139, 148, 3 do line(x + 9, j, x + w - 10, j, hex("5a5566")) end
  for i = 0, 3 do
    disc(x + 22, 186 - i * 8, 6, INK); disc(x + 22, 186 - i * 8, 4, hex("4a4652")); disc(x + 22, 186 - i * 8, 2, hex("1f1c28"))
  end
  box(x + 40, 168, 30, 20, hex("b5544c"), INK); for j = 172, 184, 5 do line(x + 42, j, x + 67, j, hex("7e3a38")) end
  for i = x + 46, x + w - 18, 9 do line(i, 152, i, 162, hex("9aa2b0")); disc(i, 163, 2, hex("9aa2b0")) end
end

local function alley(x, w)
  rect(x, 140, w, 52, hex("8f9a8c")); rect(x, 140, w, 3, hex("bcc3ae")); line(x, 139, x + w - 1, 139, INK)
  for j = 148, 188, 8 do for i = x + (j // 8 % 2) * 6, x + w - 8, 12 do line(i, j, i + 6, j, hex("75806f")) end end
  for i = 0, 40 do
    local bx, by = x + 6 + (i * 23) % (w - 12), 134 + (i * 11) % 18
    disc(bx, by, 3, hex("2f5146")); px(bx - 1, by - 2, hex("d2538a")); px(bx + 1, by, hex("e87aa8")); px(bx, by - 1, hex("f0a0c0"))
  end
end

local function farTown()
  local body = { hex("6f9298"), hex("7f9c92"), hex("8a8f9c") }
  local roofs = { hex("8a6a6e"), hex("5f7a80"), hex("9a6c5c") }
  local x, n = 0, 0
  while x < 1024 do
    n = n + 1
    local w = math.min(26 + (n * 17) % 31, 1024 - x)
    local top = 96 + (n * 29) % 34
    rect(x, top, w, 192 - top, body[n % 3 + 1])
    for y = 0, 9 do rect(x + 9 - y, top - 9 + y, math.max(0, w - (9 - y) * 2), 1, roofs[n % 3 + 1]) end
    for i = x + 4, x + w - 6, 8 do
      rect(i, top + 6, 3, 4, hex("4f6a7e")); rect(i, top + 18, 3, 4, hex("4f6a7e"))
    end
    if n % 3 == 0 then antenna(x + w // 2, top - 9) end
    if n % 7 == 0 then drum(x + 4, top - 8) end
    x = x + w
  end
  mosque(230, 112, 1)
  local edge = hex("3f4a66")
  for y = 30, 110, 6 do line(866, y, 876, y + 6, edge); line(876, y, 866, y + 6, edge) end
  line(866, 30, 866, 130, edge); line(876, 30, 876, 130, edge); line(871, 16, 871, 30, edge); disc(871, 15, 1, hex("d0584a"))
end

local function midTown()
  local widths = { 150, 104, 96, 130, 92, 156, 126, 108, 62 }
  local houses = {
    function(x, w) homeHouse(x, w, 74, TILES.brick, "cfdcbc", "a5b89c", 108) end,
    store,
    warung,
    batikYard,
    mintShop,
    function(x, w) homeHouse(x, w, 80, TILES.rust, "e8d9b4", "c3b08c", 42) end,
    oldOffice,
    workshop,
    alley,
  }
  local x = 0
  for i, house in ipairs(houses) do house(x, widths[i]); x = x + widths[i] end
  assert(x == 1024, "town must tile: " .. x)
  antenna(30, 72); antenna(352, 90); antenna(520, 70); antenna(716, 78); antenna(940, 98)
  drum(112, 74); drum(610, 80); drum(902, 100)
  ac(204, 110); ac(566, 118)
  -- Utility poles, street lamps and many sagging wires.
  local poles = { 146, 372, 604, 862 }
  local ink = hex("221f33")
  for i, p in ipairs(poles) do
    rect(p, 30, 3, 162, hex("4a4252")); rect(p, 30, 1, 162, hex("6d6478"))
    for _, y in ipairs({ 34, 44 }) do rect(p - 9, y, 21, 2, ink); px(p - 8, y - 2, hex("dfe2e8")); px(p + 10, y - 2, hex("dfe2e8")) end
    if i % 2 == 0 then line(p + 2, 62, p + 16, 54, ink); box(p + 14, 52, 11, 5, hex("8d8f98"), ink); rect(p + 16, 56, 7, 2, hex("f4e8b0")) end
    box(p - 4, 66, 11, 13, hex("7c8090"), ink)
    local nextx = i < #poles and poles[i + 1] or poles[1] + 1024
    for _, wire in ipairs({ { 33, 12 }, { 43, 17 } }) do
      for wx = p, nextx do
        local u = (wx - p) / (nextx - p)
        px(wx % 1024, wire[1] + math.floor(wire[2] * 4 * u * (1 - u) + 0.5), ink)
      end
    end
  end
end

local function save(name, width, height, layers, slices)
  local path = DIR .. "/" .. name .. ".aseprite"
  if app.fs.isFile(path) then print("kept existing " .. name) return end
  local s = Sprite(width, height)
  for i, layer in ipairs(layers) do
    if i > 1 then s:newLayer() end
    s.layers[i].name = layer[1]
    img = Image(width, height)
    layer[2]()
    s:newCel(s.layers[i], 1, img, Point(0, 0))
  end
  for _, sl in ipairs(slices or {}) do
    s:newSlice(Rectangle(sl[2], 0, sl[3], sl[4])).name = sl[1]
  end
  s:saveAs(path)
  print("made " .. name)
end

-- Another area borrows these brushes and houses by setting the global KIT to a function.
-- See assets/environments/desa_pendek/source/build_desa.lua.
if KIT then
  KIT({
    hex = hex, px = px, rect = rect, box = box, line = line, disc = disc, text = text, sign = sign, FONT = FONT,
    window = window, awning = awning, ac = ac, batikCloth = batikCloth, TILES = TILES, genteng = genteng,
    pediment = pediment, plaster = plaster, shrub = shrub, fence = fence, door = door, grille = grille,
    antenna = antenna, drum = drum, homeHouse = homeHouse, alley = alley, save = save, INK = INK,
    at = function(x, y) OX, OY = x, y end,
  })
  return
end

save("station_city", 1024, 240, { { "far", farTown }, { "mid", midTown } })

---------------------------------------------------------------- trees and planting

local function rng(seed)
  return function(n) seed = (seed * 1103515245 + 12345) % 2147483648 return (seed // 65536) % n end
end

local function tree(ox, seed, flowering)
  OX = ox
  local r = rng(seed)
  local bark, barkL = hex("4a3338"), hex("765245")
  for y = 70, 139 do
    local half = 3 + (y > 130 and (y - 130) // 2 or 0)
    rect(48 - half, y, half * 2, 1, bark); rect(48 - half + 1, y, 2, 1, barkL)
  end
  for _, b in ipairs({ { 26, 50 }, { 72, 46 }, { 40, 30 }, { 60, 62 } }) do
    line(47, 84, b[1], b[2], bark); line(48, 84, b[1] + 1, b[2], bark); line(49, 85, b[1] + 2, b[2], barkL)
  end
  local clumps = { { 24, 52, 17 }, { 72, 50, 18 }, { 48, 34, 22 }, { 34, 68, 13 }, { 64, 70, 14 }, { 48, 56, 18 }, { 28, 34, 13 }, { 68, 32, 13 } }
  for _, c in ipairs(clumps) do disc(c[1], c[2] + 2, c[3], hex("1f3a3c")) end
  for _, c in ipairs(clumps) do
    disc(c[1], c[2], c[3] - 2, hex("2f5a46"))
    disc(c[1] - 3, c[2] - 4, c[3] * 3 // 5, hex("44784e"))
    for _ = 1, c[3] * 7 do
      local x, y = c[1] + r(c[3] * 2 + 3) - c[3] - 1, c[2] + r(c[3] * 2 + 3) - c[3] - 1
      if (x - c[1]) ^ 2 + (y - c[2]) ^ 2 <= (c[3] + 1) ^ 2 then
        local up = (x - c[1]) + (y - c[2]) * 2
        local col = up < -c[3] // 2 and hex("8fbe5e") or up < c[3] // 3 and hex("5c9452") or hex("24483f")
        if flowering and r(5) == 0 then col = up < 0 and hex("f49a4a") or hex("cf5a3c") end
        px(x, y, col); px(x + 1, y, col); px(x, y + 1, col)
      end
    end
  end
  OX = 0
end

save("station_trees", 194, 140, { { "trees", function() tree(0, 7, false); tree(98, 31, true) end } },
  { { "tree_a", 0, 96, 140 }, { "tree_b", 98, 96, 140 } })

-- Leaf shade on the ground: overlapping leaf clumps thrown at a slant, with sun coming through.
save("tree_shade", 120, 40, { { "shade", function()
  local r = rng(99)
  local dark, soft = hex("141c48", 135), hex("141c48", 75)
  local function clump(cx, cy, rx, ry, c)
    for y = -ry, ry do for x = -rx, rx do
      if (x / rx) ^ 2 + (y / ry) ^ 2 <= 1 then
        local tx, ty = cx + x - y // 2, cy + y
        if c == dark or (tx + ty) % 2 == 0 then px(tx, ty, c) end
      end
    end end
  end
  -- Ragged, broken edge first, then the solid middle.
  for _ = 1, 70 do clump(8 + r(108), 2 + r(34), 3 + r(5), 1 + r(3), soft) end
  for _ = 1, 46 do clump(24 + r(76), 2 + r(22), 4 + r(7), 2 + r(3), dark) end
  -- Gaps where the sun gets through the leaves.
  for _ = 1, 38 do
    local x, y, w = 14 + r(94), 2 + r(28), 1 + r(4)
    rect(x, y, w, 1, 0); rect(x - 1, y + 1, w, 1, 0)
  end
end } })

save("station_front", 1024, 240, { { "planting", function()
  local r = rng(5)
  local tones = { hex("152a38"), hex("20404a"), hex("2f5a58") }
  local x = 0
  while x < 1020 do
    local height = 8 + r(16)
    if (x // 96) % 3 == 1 then height = 5 + r(8) end
    for _ = 1, 11 do
      local lean, h = r(19) - 9, height - r(6)
      local tone = tones[1 + r(3)]
      for k = 0, h do
        local u = k / math.max(1, h)
        local bx = (x + r(2) + math.floor(lean * u * u + 0.5)) % 1024
        px(bx, 239 - k, tone)
        if u < 0.6 then px((bx + 1) % 1024, 239 - k, tone) end
      end
    end
    x = x + 9 + r(7)
  end
  rect(0, 236, 1024, 4, tones[1])
end } })

---------------------------------------------------------------- street props

local K = hex("2a2433")

local function wheel(cx, cy, r)
  disc(cx, cy, r, K); disc(cx, cy, r - 2, hex("c3bcae"))
  for _, d in ipairs({ { 1, 0 }, { 0, 1 }, { 1, 1 }, { 1, -1 } }) do
    line(cx - d[1] * (r - 3), cy - d[2] * (r - 3), cx + d[1] * (r - 3), cy + d[2] * (r - 3), hex("756e68"))
  end
  disc(cx, cy, 1, K)
end

local function becak()
  -- Passenger seat in front, rider behind.
  wheel(14, 31, 8); wheel(47, 31, 8)
  box(4, 17, 26, 13, hex("4f8a86"), K); rect(6, 19, 22, 3, hex("79aca0")); rect(6, 26, 22, 2, hex("e9b95a"))
  box(8, 13, 18, 6, hex("b5544c"), K)
  for j = 0, 7 do
    local l, r = 3 + math.abs(j - 7) // 2, 28 - math.abs(j - 7) // 3
    line(l, 2 + j, r, 2 + j, j % 3 == 0 and hex("e8dcc0") or hex("5d7596"))
    px(l, 2 + j, K); px(r, 2 + j, K)
  end
  line(5, 9, 6, 17, K); line(26, 9, 26, 16, K)
  line(29, 24, 40, 20, K); line(29, 25, 40, 21, hex("a85f48")); line(40, 20, 47, 31, K); line(40, 20, 33, 31, K)
  rect(37, 17, 8, 3, K); line(33, 14, 38, 14, K); line(33, 14, 31, 23, K)
  text(9, 23, "BECAK", hex("f3ead7"))
end

local function bicycle()
  wheel(8, 17, 8); wheel(28, 17, 8)
  local c = hex("b5544c")
  line(8, 17, 14, 8, c); line(14, 8, 24, 8, c); line(24, 8, 17, 17, c); line(17, 17, 8, 17, c); line(14, 8, 17, 17, c)
  line(24, 8, 28, 17, c); line(24, 8, 23, 4, K); line(23, 4, 27, 3, K)
  rect(11, 6, 7, 2, K); box(29, 6, 6, 5, hex("ad8457"), K); disc(17, 17, 2, K)
end

local function luggage()
  box(1, 9, 16, 13, hex("7e4238"), K); rect(2, 12, 14, 2, hex("e9b95a")); line(6, 8, 11, 8, K); line(6, 8, 6, 9, K); line(11, 8, 11, 9, K)
  box(15, 13, 14, 9, hex("4f8a86"), K); rect(16, 15, 12, 1, hex("79aca0")); line(19, 12, 24, 12, K)
  box(5, 2, 11, 7, hex("c3a368"), K); line(5, 5, 15, 5, hex("8f7038")); line(10, 2, 10, 8, hex("8f7038"))
  disc(22, 10, 4, K); disc(22, 10, 3, hex("6c8a5a")); line(22, 5, 22, 7, hex("e8dcc0"))
end

local function newsstand()
  box(3, 16, 42, 40, hex("7a5636"), K)
  for i = 6, 40, 5 do line(i, 40, i, 54, hex("64452f")) end
  local covers = { "b5544c", "5d7596", "e9b95a", "6c8a5a", "8f4a78" }
  for row = 0, 1 do
    for i = 0, 4 do
      local x, y = 6 + i * 8, 19 + row * 10
      box(x, y, 6, 8, hex(covers[(i + row * 2) % 5 + 1]), K); rect(x + 1, y + 2, 4, 1, hex("f3ead7")); rect(x + 1, y + 5, 3, 1, hex("f3ead7"))
    end
  end
  box(1, 36, 46, 5, hex("ad8457"), K)
  for i = 0, 47 do
    local c = (i // 6) % 2 == 0 and hex("4f8a86") or hex("e8dcc0")
    rect(i, 9, 1, 6, c); if i % 6 > 0 and i % 6 < 5 then px(i, 15, c) end
  end
  box(8, 0, 32, 9, hex("e9b95a"), K); text(16, 2, "KORAN", K)
end

local function banner()
  rect(1, 1, 18, 2, hex("64452f")); line(10, 0, 3, 1, K); line(10, 0, 17, 1, K)
  batikCloth(3, 3, 14, 44, hex("3f4f6e"), hex("d8a866"))
  line(2, 3, 2, 46, K); line(17, 3, 17, 46, K)
  for i = 3, 16, 2 do line(i, 47, i, 50, hex("e9b95a")) end
end

local EXTRAS = {
  { "becak", 56, 40, becak }, { "bicycle", 36, 26, bicycle }, { "luggage", 30, 22, luggage },
  { "newsstand", 48, 56, newsstand }, { "batik_banner", 20, 52, banner },
}

do
  local slices, x, width, height = {}, 0, 0, 0
  for _, e in ipairs(EXTRAS) do
    slices[#slices + 1] = { e[1], x, e[2], e[3] }
    x = x + e[2] + 2
    height = math.max(height, e[3])
  end
  width = x
  save("station_extras", width, height, { { "extras", function()
    local ox = 0
    for _, e in ipairs(EXTRAS) do
      OX, OY = ox, 0
      e[4]()
      ox = ox + e[2] + 2
    end
    OX, OY = 0, 0
  end } }, slices)
end

---------------------------------------------------------------- station detail

local function lantern(x, y)
  line(x, y, x, y + 3, K); box(x - 3, y + 4, 7, 7, hex("f4d492"), K); rect(x - 2, y + 4, 5, 1, hex("8b6440"))
  px(x, y + 7, hex("fff3c4")); px(x, y + 11, K)
end

local function flowers(x, y, w)
  box(x, y, w, 5, hex("a85f48"), K)
  for i = x + 1, x + w - 2, 3 do
    px(i, y - 1, hex("496346")); px(i + 1, y - 2, hex("6c8a5a")); px(i, y - 3, (i % 2 == 0) and hex("e07a70") or hex("f0c850"))
    px(i + 2, y - 1, hex("92a96c"))
  end
end

local function fanlight(cx, y, r)
  for j = -r, 0 do for i = -r, r do
    local d = i * i + j * j
    if d <= r * r + r then
      local c = (i < -r // 3) and hex("e9b95a") or (i > r // 3) and hex("79aca0") or hex("c4705c")
      if d >= (r - 1) * r then c = K elseif i == 0 or i == j or i == -j then c = K end
      px(cx + i, y + j, c)
    end
  end end
  rect(cx - r, y, r * 2 + 1, 1, K)
end

local function finial(x, y)
  line(x, y - 6, x, y, K); disc(x, y - 7, 2, hex("e9b95a")); px(x, y - 10, hex("e9b95a"))
end

local DETAIL = {
  train = function()
    local K = hex("2a2433")
    local body, bodyS, bodyL = hex("3f7f80"), hex("2c5c66"), hex("63a59c")
    local cream, creamS, gold = hex("eee2bf"), hex("c9b98e"), hex("e9b95a")
    local steel, steelS, steelL, dark = hex("8b8f9a"), hex("5a5d6c"), hex("c6c9d0"), hex("221f2e")
    -- Roof: a curved top with cooling units and vents.
    rect(8, 3, 304, 3, steelL); rect(5, 6, 310, 3, steel); rect(3, 9, 314, 3, steelS)
    rect(8, 2, 304, 1, K)
    for _, x in ipairs({ 34, 122, 214 }) do
      box(x, 0, 52, 7, steel, K); rect(x + 2, 1, 48, 1, steelL)
      for i = x + 5, x + 45, 4 do rect(i, 3, 2, 3, steelS) end
    end
    for x = 16, 300, 24 do rect(x, 8, 8, 1, dark) end
    -- Body shell and livery.
    rect(1, 12, 318, 56, K); rect(2, 13, 316, 54, body)
    rect(2, 13, 316, 2, bodyL); rect(2, 58, 316, 9, bodyS)
    rect(2, 17, 316, 1, bodyL)
    rect(2, 49, 316, 6, cream); rect(2, 54, 316, 1, creamS); rect(2, 56, 316, 2, gold)
    for x = 6, 314, 7 do px(x, 15, bodyS); px(x, 65, steelS) end
    for _, x in ipairs({ 33, 66, 132, 196, 246, 280 }) do line(x, 18, x, 47, bodyS); line(x + 1, 18, x + 1, 47, bodyL) end
    -- Windows: rubber seal, frame, sky reflection and a blind or curtain.
    for i, x in ipairs({ 8, 70, 102, 134, 166, 198, 284 }) do
      local w = i == 7 and 18 or i == 1 and 23 or 26
      box(x, 20, w, 25, steelS, K); rect(x + 1, 21, w - 2, 1, steelL)
      box(x + 2, 22, w - 4, 21, hex("2f4a66"), K)
      rect(x + 3, 23, w - 6, 8, hex("6f9fc0")); rect(x + 3, 31, w - 6, 5, hex("4a7496"))
      line(x + 5, 40, x + 13, 24, hex("b9d9e2")); line(x + 6, 40, x + 14, 24, hex("b9d9e2")); line(x + 11, 40, x + 17, 28, hex("8fbace"))
      if i % 2 == 0 then
        rect(x + 3, 23, 5, 19, hex("c9785a")); for j = x + 4, x + 7, 2 do line(j, 23, j, 40, hex("a35a44")) end
        rect(x + 3, 33, 5, 2, gold)
      else
        rect(x + 3, 23, w - 6, 4, hex("e4d3ac")); rect(x + 3, 27, w - 6, 1, hex("b7a076"))
      end
      rect(x + 3, 33, w - 6, 1, steelS)
    end
    -- Door surrounds; the leaves slide and are drawn by the game.
    for _, x in ipairs({ 36, 250 }) do
      box(x - 2, 14, 30, 54, steelS, K); rect(x - 1, 15, 28, 1, steelL); rect(x, 17, 26, 50, dark)
      rect(x + 9, 9, 8, 4, hex("7fe0a0")); box(x - 4, 66, 34, 4, steelL, K)
      line(x - 4, 30, x - 4, 56, gold); line(x + 29, 30, x + 29, 56, gold)
    end
    -- Name and number plates.
    text(146, 14, "ARUNIKA", hex("f6e7a8"))
    box(232, 50, 16, 7, cream, K); box(150, 59, 26, 8, hex("2b3550"), K); text(157, 60, "SR", cream)
    -- Driver's cab at the front (right), tail lamp at the back.
    for j = 0, 24 do rect(304, 20 + j, 14 - (j // 4), 1, hex("2f4a66")) end
    line(304, 20, 304, 44, K); line(304, 20, 317, 20, K); line(304, 45, 312, 45, K); line(308, 40, 316, 24, hex("b9d9e2"))
    disc(312, 57, 4, K); disc(312, 57, 3, hex("fff3c4")); px(311, 56, hex("ffffff"))
    disc(6, 57, 3, K); disc(6, 57, 2, hex("d0584a"))
    rect(318, 60, 2, 10, dark); rect(0, 60, 2, 10, dark)
    -- Underframe: tanks, boxes and the two bogies the wheels sit in.
    rect(4, 68, 312, 3, dark)
    for _, b in ipairs({ { 84, 34 }, { 126, 44 }, { 182, 30 } }) do
      box(b[1], 69, b[2], 9, steelS, K); rect(b[1] + 2, 71, b[2] - 4, 1, steel)
      for i = b[1] + 4, b[1] + b[2] - 6, 6 do rect(i, 73, 3, 3, dark) end
    end
    for _, x in ipairs({ 12, 238 }) do
      box(x, 68, 58, 6, steelS, K); rect(x + 2, 69, 54, 1, steel)
      for _, cx in ipairs({ x + 12, x + 46 }) do disc(cx, 71, 8, dark); disc(cx, 71, 5, steelS) end
      box(x + 24, 72, 10, 5, steel, K)
    end
  end,
  waiting_hall = function()
    finial(30, 5); finial(160, 5); finial(290, 5)
    for _, x in ipairs({ 40, 96, 224, 280 }) do fanlight(x, 50, 11); flowers(x - 14, 90, 29) end
    for _, x in ipairs({ 69, 129, 191, 251 }) do lantern(x, 44) end
    -- Patterned tiles above the brick wainscot.
    for x = 10, 308 do
      px(x, 93, hex("3f6f78")); px(x, 98, hex("3f6f78"))
      for j = 94, 97 do px(x, j, ((x + j) % 6 == 0 or (x - j) % 6 == 0) and hex("e9b95a") or hex("e8dcc0")) end
    end
    box(148, 61, 24, 3, hex("e9b95a"), K)
    box(182, 62, 15, 20, hex("e8dcc0"), K); rect(184, 64, 11, 6, hex("b5544c")); for j = 73, 79, 2 do rect(184, j, 11, 1, hex("756e68")) end
    line(312, 40, 312, 110, hex("5d6a70")); line(313, 40, 313, 110, hex("3f4a50"))
  end,
  bread_stall = function()
    lantern(10, 24); lantern(78, 24)
    box(68, 52, 16, 14, hex("2f3f3a"), K); for j = 55, 62, 3 do rect(71, j, 10, 1, hex("e8dcc0")) end
    for x = 10, 22, 6 do disc(x, 60, 3, hex("c98d42")); px(x - 1, 59, hex("f0c878")) end
    rect(7, 63, 20, 4, hex("a47a39")); for x = 8, 25, 3 do line(x, 63, x, 66, hex("7a5636")) end
  end,
  drink_stall = function()
    lantern(8, 28); lantern(64, 28)
    box(8, 0, 56, 12, hex("eee2bf"), hex("2a2433")); rect(9, 10, 54, 1, hex("a9764c"))
    text(12, 3, "ES TEH JUMBO", hex("2c5c66"))
    for i, x in ipairs({ 16, 30, 44, 58 }) do disc(x, 56, 3, hex(i % 2 == 0 and "e9b95a" or "92a96c")); px(x - 1, 55, hex("f3ead7")) end
  end,
  ticket_booth = function()
    finial(64, 7); lantern(22, 30); lantern(106, 30); flowers(34, 89, 60)
  end,
  exit_arch = function()
    finial(48, 7); lantern(24, 34); lantern(72, 34)
    for y = 46, 108 do
      for _, x0 in ipairs({ 12, 78 }) do
        for i = 0, 5 do px(x0 + i, y, ((i + y) % 6 == 0 or (i - y) % 6 == 0) and hex("e9b95a") or hex("3f6f78")) end
      end
    end
  end,
}

do
  local s = app.open(DIR .. "/station_buildings.aseprite")
  local done = false
  for _, layer in ipairs(s.layers) do done = done or layer.name == "detail" end
  if done then
    print("buildings already detailed")
  else
    local layer = s:newLayer()
    layer.name = "detail"
    img = Image(s.width, s.height)
    local base = Image(s.width, s.height)
    base:drawSprite(s, 1)
    local roofTone = { [hex("b56a4a")] = true, [hex("854639")] = true, [hex("cf8a5e")] = true }
    for y = 0, s.height - 1 do for x = 0, s.width - 1 do
      if roofTone[base:getPixel(x, y)] then img:drawPixel(x, y, tilePixel(x, y, TILES.brick)) end
    end end
    for _, slice in ipairs(s.slices) do
      local draw = DETAIL[slice.name]
      if draw then
        OX, OY = slice.bounds.x, slice.bounds.y
        draw()
      end
    end
    OX, OY = 0, 0
    s:newCel(layer, 1, img, Point(0, 0))
    s:saveAs(s.filename)
    print("detailed station_buildings")
  end
end
