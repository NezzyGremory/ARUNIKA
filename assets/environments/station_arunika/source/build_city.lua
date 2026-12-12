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
local function batikShop(x, w, top)
  wall(x, top, w, hex("c98d68"), hex("a86f52"))
  gable(x, w, top, 9, hex("7a5a58"), hex("604448"))
  sign(x + w // 2, top + 5, "BATIK SEKAR", hex("3f4f6e"), hex("f6d989"))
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

local function farTown()
  local body = { hex("a9a0ad"), hex("999cae"), hex("b4a7a6") }
  local roofs = { hex("8d7686"), hex("857f96"), hex("9b7f80") }
  local x, n = 0, 0
  while x < 1024 do
    n = n + 1
    local w = math.min(22 + (n * 17) % 27, 1024 - x)
    local top = 128 + (n * 29) % 26
    rect(x, top, w, 192 - top, body[n % 3 + 1])
    for j = 0, 5 do rect(x + j * 2, top - j - 1, math.max(0, w - j * 4), 1, roofs[n % 3 + 1]) end
    for i = x + 4, x + w - 5, 7 do
      rect(i, top + 5, 2, 3, (i + n) % 3 == 0 and hex("f0d49a") or hex("7f7f96"))
      rect(i, top + 13, 2, 3, (i + n) % 5 == 0 and hex("f0d49a") or hex("7f7f96"))
    end
    x = x + w
  end
  mosque(230, 148, 1)
  -- Water tower and a radio mast.
  local edge = hex("75708a")
  for _, leg in ipairs({ -10, 0, 10 }) do line(610 + leg, 96, 610 + leg * 3 // 2, 160, edge) end
  line(600, 120, 622, 138, edge); line(620, 120, 598, 138, edge)
  box(596, 76, 29, 21, hex("a0919e"), edge); rect(594, 74, 33, 3, edge); rect(597, 86, 27, 1, edge)
  for y = 70, 150, 6 do line(866, y, 874, y + 6, edge); line(874, y, 866, y + 6, edge) end
  line(866, 70, 866, 160, edge); line(874, 70, 874, 160, edge); line(870, 56, 870, 70, edge); disc(870, 55, 1, hex("d0584a"))
end

local function midTown()
  local houses = {
    function(x) shophouse(x, 78, 108, { wall = "c9bda4", shade = "a89b83", roof = "a4634f", roofS = "834a3e", accent = "4f7a72", sign = "TOKO SINAR", seed = 0 }) end,
    function(x) batikShop(x, 96, 112) end,
    function(x) colonial(x, 122, 100, "KANTOR POS") end,
    function(x) shophouse(x, 58, 120, { wall = "b9a7a0", shade = "98867f", roof = "6f6a7c", roofS = "575368", accent = "a8655a", sign = "WARUNG KOPI", seed = 1, arch = true }) end,
    function(x) peranakan(x, 90, 110, "TOKO BAROKAH") end,
    function(x) shophouse(x, 70, 96, { wall = "a9b7ac", shade = "88968d", roof = "a4634f", roofS = "834a3e", accent = "6d5a86", sign = "PENJAHIT", seed = 2 }) end,
    function(x) shophouse(x, 82, 118, { wall = "d6c396", shade = "b4a278", roof = "8a6060", roofS = "6d484c", accent = "3f6f78", sign = "SOTO TAUTO", seed = 0, arch = true }) end,
    function(x) batikShop(x, 96, 106) end,
    function(x) shophouse(x, 64, 114, { wall = "bfae9c", shade = "9e8d7d", roof = "6f7f78", roofS = "566560", accent = "8f4a3c", sign = "APOTEK", seed = 1 }) end,
    function(x) colonial(x, 102, 110, "PASAR LAMA") end,
    function(x) peranakan(x, 88, 104, "KOPI JAYA") end,
    function(x) shophouse(x, 78, 122, { wall = "c5b0ae", shade = "a48f8d", roof = "a4634f", roofS = "834a3e", accent = "4f7a72", sign = "FOTO BARU", seed = 2 }) end,
  }
  local widths = { 78, 96, 122, 58, 90, 70, 82, 96, 64, 102, 88, 78 }
  local x = 0
  for i, house in ipairs(houses) do house(x); x = x + widths[i] end
  assert(x == 1024, "town must tile: " .. x)
  tank(62, 98); tank(372, 120); tank(585, 96)
  ac(148, 172); ac(378, 150); ac(520, 140); ac(905, 160)
  -- Utility poles and their sagging wires.
  local poles = { 76, 334, 590, 846 }
  for i, p in ipairs(poles) do
    rect(p, 92, 3, 100, hex("5c4b4c")); rect(p - 7, 96, 17, 2, hex("5c4b4c")); rect(p - 5, 103, 13, 2, hex("5c4b4c"))
    box(p - 3, 110, 9, 11, hex("8d8f98"), INK)
    local nextx = i < #poles and poles[i + 1] or poles[1] + 1024
    for _, wire in ipairs({ { 95, 9 }, { 102, 13 } }) do
      for wx = p, nextx do
        local t = (wx - p) / (nextx - p)
        px(wx % 1024, wire[1] + math.floor(wire[2] * 4 * t * (1 - t) + 0.5), hex("4a3f52"))
      end
    end
  end
  -- A little haze so the platform stands out in front.
  local haze = hex("c3aeb4")
  local pc = app.pixelColor
  for y = 0, 191 do for hx = 0, 1023 do
    local v = img:getPixel(hx, y)
    if pc.rgbaA(v) > 0 then
      local function mix(a, b) return math.floor(a * 0.84 + b * 0.16 + 0.5) end
      img:drawPixel(hx, y, pc.rgba(mix(pc.rgbaR(v), pc.rgbaR(haze)), mix(pc.rgbaG(v), pc.rgbaG(haze)), mix(pc.rgbaB(v), pc.rgbaB(haze)), 255))
    end
  end end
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

save("station_city", 1024, 240, { { "far", farTown }, { "mid", midTown } })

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
    for x = 4, 314, 9 do px(x, 16, hex("9cc0b8")); px(x, 62, hex("36626a")) end
    -- Passengers looking out.
    for _, w in ipairs({ { 20, "b56a4a" }, { 148, "3f4f6e" }, { 212, "6c8a5a" }, { 290, "8f4a78" } }) do
      disc(w[1], 33, 4, hex("2f2a33")); disc(w[1] + 1, 34, 3, hex("e2ab7c")); rect(w[1] - 4, 38, 10, 4, hex(w[2]))
    end
    disc(5, 56, 3, K); disc(5, 56, 2, hex("fff3c4")); disc(314, 56, 3, K); disc(314, 56, 2, hex("d0584a"))
    for x = 30, 290, 37 do line(x, 66, x + 2, 63, hex("6a5a4a")) end
    box(150, 54, 22, 9, hex("e8dcc0"), K); text(154, 56, "SR", K)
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
    for i, x in ipairs({ 16, 30, 44, 58 }) do disc(x, 56, 3, hex(i % 2 == 0 and "e9b95a" or "92a96c")); px(x - 1, 55, hex("f3ead7")) end
  end,
  ticket_booth = function()
    finial(64, 7); lantern(22, 30); lantern(106, 30); flowers(34, 89, 60)
    fanlight(64, 46, 9)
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
