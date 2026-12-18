-- Draws the first version of the Station Arunika art with Aseprite's scripting API.
--   Aseprite.exe -b --script-param dir=<this folder> --script build_station_art.lua
-- One layer per object and one slice per object, so each can be edited by hand.
-- A file that already exists is left alone, so hand edits are safe.

local DIR = app.params["dir"]
assert(DIR, "pass --script-param dir=<source folder>")

local function hex(h)
  return app.pixelColor.rgba(tonumber(h:sub(1, 2), 16), tonumber(h:sub(3, 4), 16), tonumber(h:sub(5, 6), 16), 255)
end

-- Warm afternoon on the coast: muted, one shared palette.
local C = {
  ink = hex("2a2433"), white = hex("f3ead7"), cream = hex("e4d3ac"), creamS = hex("c4ad86"),
  sun = hex("e9b95a"), sunS = hex("bd8a3f"), teal = hex("4f8a86"), tealS = hex("36626a"), tealL = hex("79aca0"),
  blue = hex("5d7596"), blueS = hex("3f4f6e"), navy = hex("2b3550"),
  brick = hex("a85f48"), brickS = hex("7e4238"), tile = hex("b56a4a"), tileS = hex("854639"), tileL = hex("cf8a5e"),
  wood = hex("8b6440"), woodS = hex("64452f"), woodL = hex("ad8457"),
  grey = hex("a39b90"), greyS = hex("756e68"), greyD = hex("4d4848"), greyL = hex("c3bcae"),
  green = hex("6c8a5a"), greenS = hex("496346"), greenL = hex("92a96c"),
  glass = hex("8fb6bd"), glassL = hex("c4dcd6"), lit = hex("f2d58a"),
  red = hex("b5544c"), skin = hex("e8b48a"), skinS = hex("bd8667"), hair = hex("2f2a33"), hairL = hex("4a424d"),
}

local img

local function px(x, y, c)
  if x >= 0 and y >= 0 and x < img.width and y < img.height then img:drawPixel(x, y, c) end
end

local function rect(x, y, w, h, c)
  for j = y, y + h - 1 do for i = x, x + w - 1 do px(i, j, c) end end
end

-- A block with a dark edge, a lit top and a shaded right side.
local function block(x, y, w, h, fill, shade, light)
  rect(x, y, w, h, C.ink)
  rect(x + 1, y + 1, w - 2, h - 2, fill)
  if light then rect(x + 1, y + 1, w - 2, 1, light) end
  if shade then rect(x + w - 3, y + 1, 2, h - 2, shade) end
end

local function disc(cx, cy, r, c)
  for y = -r, r do for x = -r, r do
    if x * x + y * y <= r * r + r * 0.6 then px(cx + x, cy + y, c) end
  end end
end

local function line(x0, y0, x1, y1, c)
  local steps = math.max(math.abs(x1 - x0), math.abs(y1 - y0), 1)
  for i = 0, steps do
    px(math.floor(x0 + (x1 - x0) * i / steps + 0.5), math.floor(y0 + (y1 - y0) * i / steps + 0.5), c)
  end
end

local FONT = {
  A = "010101111101101", B = "110101110101110", D = "110101101101110", E = "111100110100111", F = "111100110100100", G = "011100101101011",
  H = "101101111101101", I = "111010010010111", J = "001001001101010", K = "101101110101101",
  L = "100100100100111", M = "101111111101101", N = "110101101101101", O = "010101101101010",
  P = "110101110100100", R = "110101110101101", S = "011100010001110", T = "111010010010010",
  U = "101101101101111", W = "101101111111101", [" "] = "000000000000000",
}

local function textWidth(s) return #s * 4 - 1 end

local function text(x, y, s, c)
  for n = 1, #s do
    local glyph = FONT[s:sub(n, n)]
    assert(glyph, "no glyph for " .. s:sub(n, n))
    for i = 0, 14 do
      if glyph:sub(i + 1, i + 1) == "1" then px(x + (n - 1) * 4 + i % 3, y + i // 3, c) end
    end
  end
end

local function board(x, y, w, h, fill, label, ink)
  block(x, y, w, h, fill)
  rect(x + 1, y + h - 2, w - 2, 1, C.woodS)
  text(x + (w - textWidth(label)) // 2, y + (h - 5) // 2, label, ink)
end

-- A tiled roof: a trapezoid, wider at the eaves, with a carved wooden fringe.
local function roof(x, y, w, h, inset)
  for j = 0, h - 1 do
    local cut = math.floor(inset * (1 - j / (h - 1)) + 0.5)
    local left, right = x + cut, x + w - 1 - cut
    for i = left, right do
      local c = C.tile
      if j % 5 == 4 then c = C.tileS
      elseif (i + (j // 5) * 3) % 6 == 0 then c = C.tileS
      elseif j % 5 == 0 then c = C.tileL end
      px(i, y + j, c)
    end
    px(left, y + j, C.ink); px(right, y + j, C.ink)
  end
  rect(x + inset, y - 2, w - inset * 2, 3, C.brickS)
  rect(x, y + h, w, 2, C.woodS)
  for i = x, x + w - 4, 6 do
    rect(i + 1, y + h + 2, 4, 2, C.creamS)
    rect(i + 2, y + h + 4, 2, 1, C.creamS)
  end
end

local function louvred(x, y, w, h)
  block(x, y, w, h, C.teal, C.tealS, C.tealL)
  for j = y + 3, y + h - 4, 3 do rect(x + 2, j, w - 4, 1, C.tealS) end
  rect(x + w // 2, y + 1, 1, h - 2, C.ink)
  rect(x - 2, y + h, w + 4, 2, C.woodS)
end

local function bricks(x, y, w, h)
  rect(x, y, w, h, C.brick)
  for j = 0, h - 1 do
    if j % 4 == 3 then rect(x, y + j, w, 1, C.brickS)
    else for i = (j // 4) * 5, w - 1, 10 do px(x + i, y + j, C.brickS) end end
  end
end

-- Plaster with a few weathered patches so the wall has some history.
local function plaster(x, y, w, h)
  rect(x, y, w, h, C.cream)
  for j = 0, h - 1 do for i = 0, w - 1 do
    local n = (i * 37 + j * 91 + (i * j) % 13) % 97
    if n == 0 then rect(x + i, y + j, 3, 1, C.creamS) end
  end end
  rect(x, y, w, 2, C.creamS)
end

---------------------------------------------------------------- buildings

local buildings = {}

buildings[1] = { "train", 320, 80, function(x, y)
  block(x, y + 6, 320, 62, C.teal, C.tealS, C.tealL)
  rect(x + 4, y + 3, 312, 4, C.greyS); rect(x + 14, y, 292, 3, C.greyD)
  rect(x + 1, y + 16, 318, 2, C.cream)
  rect(x + 1, y + 46, 318, 4, C.cream); rect(x + 1, y + 50, 318, 2, C.sun)
  for _, door in ipairs({ 36, 250 }) do
    block(x + door, y + 14, 26, 54, C.tealS, nil, C.teal)
    rect(x + door + 4, y + 20, 7, 18, C.glass); rect(x + door + 15, y + 20, 7, 18, C.glass)
    rect(x + door + 12, y + 16, 2, 50, C.ink)
  end
  for _, wx in ipairs({ 6, 70, 102, 134, 166, 198, 284 }) do
    block(x + wx, y + 22, 26, 20, C.glass)
    line(x + wx + 3, y + 38, x + wx + 12, y + 25, C.glassL)
    rect(x + wx + 2, y + 24, 22, 2, C.lit)
  end
  text(x + 148, y + 9, "ARUNIKA", C.cream)
  for _, wx in ipairs({ 24, 58, 250, 284 }) do
    disc(x + wx, y + 72, 7, C.ink); disc(x + wx, y + 72, 5, C.greyD); disc(x + wx, y + 72, 2, C.grey)
  end
  rect(x + 8, y + 68, 304, 3, C.greyD)
end }

buildings[2] = { "waiting_hall", 320, 112, function(x, y)
  plaster(x + 8, y + 40, 304, 72)
  bricks(x + 8, y + 96, 304, 16)
  rect(x + 8, y + 95, 304, 1, C.woodS)
  for _, wx in ipairs({ 28, 84, 212, 268 }) do louvred(x + wx, y + 52, 24, 34) end
  block(x + 140, y + 56, 40, 56, C.wood, C.woodS, C.woodL)
  rect(x + 160, y + 57, 1, 55, C.ink); rect(x + 145, y + 62, 11, 14, C.glass); rect(x + 165, y + 62, 11, 14, C.glass)
  for _, post in ipairs({ 8, 68, 128, 188, 248, 308 }) do
    rect(x + post, y + 40, 4, 72, C.wood); rect(x + post + 3, y + 40, 1, 72, C.woodS)
    rect(x + post - 2, y + 40, 8, 3, C.woodS); rect(x + post - 1, y + 108, 6, 4, C.greyS)
  end
  roof(x, y + 6, 320, 30, 28)
  board(x + 112, y + 42, 96, 11, C.woodS, "RUANG TUNGGU", C.cream)
end }

buildings[3] = { "bread_stall", 88, 80, function(x, y)
  block(x + 4, y + 24, 80, 56, C.woodL, C.wood)
  for i = x + 10, x + 76, 8 do rect(i, y + 26, 1, 52, C.wood) end
  rect(x + 10, y + 30, 68, 22, C.woodS)
  for i = 0, 7 do
    disc(x + 16 + i * 8, y + 37, 3, C.sunS); px(x + 15 + i * 8, y + 35, C.sun)
    disc(x + 16 + i * 8, y + 47, 3, C.sunS); px(x + 15 + i * 8, y + 45, C.sun)
  end
  for i = 0, 87 do
    local c = (i // 8) % 2 == 0 and C.red or C.cream
    rect(x + i, y + 18, 1, 8 + (math.abs((i % 8) - 4) < 3 and 1 or 0), c)
  end
  rect(x, y + 17, 88, 1, C.ink)
  board(x + 10, y + 2, 68, 15, C.sun, "ROTI SENJA", C.ink)
  disc(x + 4, y + 9, 4, C.tile); rect(x, y + 10, 9, 5, C.sun)
end }

buildings[4] = { "drink_stall", 72, 72, function(x, y)
  block(x + 4, y + 22, 64, 50, C.teal, C.tealS, C.tealL)
  rect(x + 10, y + 28, 52, 20, C.tealS)
  for i = 0, 4 do
    local bx = x + 13 + i * 10
    rect(bx, y + 34, 5, 12, i % 2 == 0 and C.sun or C.glassL); rect(bx + 1, y + 31, 3, 3, C.creamS)
  end
  roof(x, y + 14, 72, 8, 8)
  board(x + 8, y, 56, 12, C.cream, "ES TEH JUMBO", C.tealS)
end }

buildings[5] = { "ticket_booth", 128, 104, function(x, y)
  plaster(x + 6, y + 34, 116, 70)
  bricks(x + 6, y + 88, 116, 16)
  block(x + 34, y + 46, 60, 40, C.tealS)
  rect(x + 37, y + 49, 54, 34, C.glass)
  for i = x + 42, x + 88, 8 do rect(i, y + 49, 1, 24, C.greyD) end
  line(x + 40, y + 70, x + 56, y + 52, C.glassL)
  rect(x + 37, y + 74, 54, 9, C.woodS)
  block(x + 100, y + 48, 18, 24, C.cream)
  for j = 0, 4 do rect(x + 103, y + 52 + j * 4, 11, 1, C.greyS) end
  for _, post in ipairs({ 6, 118 }) do rect(x + post, y + 34, 4, 70, C.blueS) end
  roof(x, y + 6, 128, 24, 18)
  board(x + 44, y + 35, 40, 11, C.blueS, "LOKET", C.cream)
end }

buildings[6] = { "exit_arch", 96, 112, function(x, y)
  plaster(x, y + 26, 96, 86)
  bricks(x, y + 96, 96, 16)
  rect(x + 20, y + 46, 56, 66, C.ink)
  -- The town seen through the doorway.
  rect(x + 22, y + 48, 52, 64, C.lit)
  rect(x + 22, y + 82, 52, 14, C.tealL)
  for _, house in ipairs({ { 24, 76, 16 }, { 48, 72, 18 }, { 62, 80, 12 } }) do
    rect(x + house[1], y + house[2], house[3], 96 - house[2], C.creamS)
    for j = 0, 6 do rect(x + house[1] - 1 + j, y + house[2] - j, house[3] + 2 - j * 2, 1, C.tileS) end
  end
  rect(x + 22, y + 96, 52, 16, C.grey); rect(x + 22, y + 96, 52, 2, C.greyS)
  disc(x + 48, y + 46, 8, C.ink); disc(x + 48, y + 48, 7, C.lit)
  for _, post in ipairs({ 16, 76 }) do block(x + post, y + 40, 6, 72, C.wood, C.woodS, C.woodL) end
  roof(x, y + 6, 96, 18, 14)
  board(x + 28, y + 28, 40, 11, C.greenS, "KELUAR", C.cream)
end }

buildings[7] = { "bread_counter", 88, 24, function(x, y)
  block(x + 2, y, 84, 24, C.wood, C.woodS, C.woodL)
  rect(x, y, 88, 4, C.woodL); rect(x, y + 3, 88, 1, C.ink)
  for i = x + 12, x + 76, 12 do rect(i, y + 5, 1, 17, C.woodS) end
end }

buildings[8] = { "drink_counter", 72, 24, function(x, y)
  block(x + 2, y, 68, 24, C.tealS, C.navy, C.teal)
  rect(x, y, 72, 4, C.greyL); rect(x, y + 3, 72, 1, C.ink)
  rect(x + 8, y + 9, 56, 8, C.cream); text(x + 24, y + 10, "SEGAR", C.tealS)
end }

---------------------------------------------------------------- props

local props = {}

props[1] = { "lamp", 16, 80, function(x, y)
  -- A cast iron post: lit on the left, ringed, on a stepped foot.
  rect(x + 6, y + 13, 4, 62, C.ink); rect(x + 7, y + 13, 2, 62, C.navy); rect(x + 7, y + 13, 1, 62, C.blueS)
  for _, j in ipairs({ 18, 40, 64 }) do rect(x + 5, y + j, 6, 3, C.ink); rect(x + 6, y + j, 4, 2, C.blueS); px(x + 6, y + j, C.blue); px(x + 7, y + j, C.glass) end
  rect(x + 4, y + 70, 8, 4, C.ink); rect(x + 5, y + 70, 6, 3, C.navy); rect(x + 5, y + 70, 2, 3, C.blue)
  rect(x + 3, y + 74, 10, 6, C.ink); rect(x + 4, y + 75, 8, 4, C.navy); rect(x + 4, y + 75, 8, 1, C.blue); rect(x + 4, y + 76, 1, 3, C.blueS)
  -- The lantern: a small roof with a finial, four panes in an iron frame.
  rect(x + 7, y, 2, 1, C.sunS); rect(x + 5, y + 1, 6, 1, C.ink); rect(x + 4, y + 2, 8, 1, C.navy); rect(x + 5, y + 2, 3, 1, C.blue); rect(x + 2, y + 3, 12, 1, C.ink)
  rect(x + 3, y + 4, 10, 8, C.ink); rect(x + 4, y + 4, 8, 8, C.lit); rect(x + 4, y + 10, 8, 2, C.sun); rect(x + 6, y + 5, 2, 3, hex("fff3c4"))
  rect(x + 8, y + 4, 1, 8, C.woodS); rect(x + 4, y + 12, 8, 1, C.ink); rect(x + 5, y + 12, 6, 1, C.navy)
end }

props[2] = { "bench", 48, 24, function(x, y)
  for _, leg in ipairs({ 4, 40 }) do
    rect(x + leg, y + 1, 4, 23, C.ink); rect(x + leg + 1, y + 2, 1, 20, C.blueS); rect(x + leg + 2, y + 2, 1, 20, C.navy)
    rect(x + leg - 2, y + 22, 8, 2, C.ink); rect(x + leg - 1, y + 22, 3, 1, C.blueS)
  end
  for n, j in ipairs({ 1, 6 }) do
    block(x + 1, y + j, 46, 5, C.wood, C.woodS, C.woodL); rect(x + 2, y + j + 3, 44, 1, C.woodS)
    for i = 0, 3 do rect(x + 8 + i * 10 + n * 2, y + j + 2, 5 - i % 2 * 2, 1, C.woodS) end
    for _, i in ipairs({ 5, 41 }) do px(x + i, y + j + 2, C.greyL); px(x + i + 1, y + j + 2, C.ink) end
  end
  block(x, y + 13, 48, 5, C.woodL, C.wood, hex("caa476")); rect(x + 1, y + 16, 46, 1, C.woodS)
  for i = 0, 3 do rect(x + 6 + i * 11, y + 15, 6 - i % 2 * 3, 1, C.wood) end
  rect(x + 8, y + 18, 32, 1, C.ink)
end }

props[3] = { "trash_bin", 16, 20, function(x, y)
  block(x + 2, y + 4, 12, 16, C.green, C.greenS, C.greenL)
  for i = 4, 11, 3 do rect(x + i, y + 6, 1, 12, C.greenS); rect(x + i - 1, y + 6, 1, 12, C.greenL) end
  rect(x + 3, y + 10, 10, 3, C.greenS); rect(x + 3, y + 10, 8, 1, C.greenL); rect(x + 7, y + 10, 3, 2, C.cream)
  rect(x + 3, y + 17, 10, 2, C.greenS); px(x + 4, y + 16, C.wood); px(x + 11, y + 15, C.wood); px(x + 5, y + 18, C.ink)
  block(x + 1, y + 1, 14, 4, C.greenS, nil, C.green); rect(x + 2, y + 2, 6, 1, C.greenL); rect(x + 5, y, 6, 1, C.ink); rect(x + 6, y + 1, 4, 1, C.greyL)
end }

props[4] = { "plant", 20, 32, function(x, y)
  -- Long leaves bending out of the pot, the far ones first and darker.
  local function leaf(dx, dy, dark, body, light)
    for i = 0, 14 do
      local t = i / 14
      local fx = math.floor(x + 10 + dx * t + 0.5)
      local fy = math.floor(y + 21 + dy * t + math.abs(dx) * 0.55 * t * t + 0.5)
      local fat = (t > 0.15 and t < 0.85) and 1 or 0
      rect(fx - fat, fy, 1 + fat * 2, 2, body); px(fx + fat, fy + 1, dark); px(fx, fy, light)
    end
  end
  for _, f in ipairs({ { -8, -13 }, { 8, -15 }, { -4, -19 }, { 5, -20 } }) do leaf(f[1], f[2], hex("35503c"), C.greenS, C.green) end
  for _, f in ipairs({ { -9, -8 }, { 8, -9 }, { -6, -16 }, { 1, -21 }, { 6, -15 } }) do leaf(f[1], f[2], C.greenS, C.green, C.greenL) end
  block(x + 4, y + 21, 12, 11, C.tile, C.tileS, C.tileL); rect(x + 5, y + 24, 1, 6, C.tileL); rect(x + 5, y + 26, 10, 1, C.tileS); px(x + 8, y + 29, C.tileS); px(x + 11, y + 28, C.tileL)
  rect(x + 3, y + 20, 14, 3, C.ink); rect(x + 4, y + 21, 12, 1, C.tileL); rect(x + 4, y + 22, 12, 1, C.tile); rect(x + 6, y + 20, 8, 1, C.woodS)
end }

props[5] = { "display_case", 32, 32, function(x, y)
  block(x, y + 16, 32, 16, C.wood, C.woodS, C.woodL)
  for i = 1, 3 do rect(x + i * 8, y + 19, 1, 12, C.woodS); rect(x + i * 8 + 1, y + 19, 1, 12, C.woodL) end
  rect(x + 1, y + 18, 30, 1, C.woodS); rect(x + 1, y + 29, 30, 2, C.woodS); for i = 0, 5 do rect(x + 3 + i * 5, y + 22 + i * 5 % 7, 2, 1, C.woodS) end
  block(x + 1, y + 1, 30, 16, C.glass, hex("6f98a4")); rect(x + 2, y + 2, 28, 1, C.glassL)
  for n, j in ipairs({ 7, 13 }) do
    for i = 0, 3 do
      local cx, cy = x + 6 + i * 7, y + j
      if (i + n) % 2 == 0 then
        disc(cx, cy, 2, C.sunS); rect(cx - 2, cy - 1, 4, 1, C.sun); px(cx - 1, cy - 2, C.lit); px(cx + 1, cy - 1, C.lit); rect(cx - 2, cy + 2, 5, 1, C.wood)
      else
        rect(cx - 3, cy, 6, 3, C.sunS); rect(cx - 2, cy - 1, 5, 1, C.sun); rect(cx - 3, cy + 2, 6, 1, C.wood); for s = -2, 2, 2 do px(cx + s, cy, C.lit); px(cx + s + 1, cy + 1, C.wood) end
      end
    end
    rect(x + 2, y + j + 3, 28, 1, C.greyL); px(x + 10, y + j + 3, C.red); px(x + 24, y + j + 3, C.red)
  end
  for i = 0, 5 do px(x + 9 - i, y + 3 + i, C.glassL); px(x + 10 - i, y + 3 + i, C.glassL); px(x + 27 - i, y + 4 + i, C.glassL) end
end }

props[6] = { "table", 24, 18, function(x, y)
  for _, i in ipairs({ 2, 18 }) do rect(x + i, y + 6, 4, 12, C.ink); rect(x + i + 1, y + 6, 2, 11, C.woodS); rect(x + i + 1, y + 6, 1, 11, C.wood) end
  rect(x + 6, y + 11, 12, 2, C.ink); rect(x + 6, y + 11, 12, 1, C.woodS)
  block(x, y + 2, 24, 4, C.woodL, C.wood, hex("caa476")); for i = 3, 18, 6 do rect(x + i, y + 4, 4, 1, C.wood) end
  rect(x + 7, y + 2, 8, 1, C.white); rect(x + 8, y, 5, 2, C.white); rect(x + 9, y, 3, 1, C.tileS); px(x + 13, y, C.creamS); px(x + 12, y + 1, C.creamS)
end }

props[7] = { "gate", 48, 32, function(x, y)
  for _, post in ipairs({ 0, 40 }) do
    block(x + post, y + 6, 8, 26, C.blue, C.blueS, C.glassL); rect(x + post + 1, y + 7, 1, 22, C.glass)
    rect(x + post + 2, y + 9, 4, 5, C.ink); rect(x + post + 3, y + 10, 2, 2, C.green); px(x + post + 3, y + 10, C.greenL)
    rect(x + post + 2, y + 17, 4, 1, C.ink); rect(x + post + 2, y + 18, 3, 1, C.greyL)
    rect(x + post + 1, y + 28, 6, 3, C.navy); for i = 1, 5, 2 do px(x + post + i, y + 29, C.sun) end
  end
  for _, j in ipairs({ 14, 22 }) do rect(x + 8, y + j - 1, 32, 4, C.ink); rect(x + 8, y + j, 32, 1, C.white); rect(x + 8, y + j + 1, 32, 1, C.greyS); for i = 12, 36, 8 do rect(x + i, y + j, 3, 2, C.red) end end
  rect(x + 23, y + 13, 2, 12, C.ink)
end }

props[8] = { "crate", 32, 24, function(x, y)
  block(x, y, 32, 24, C.woodL, C.wood, hex("caa476"))
  for n = 0, 2 do
    local j = 7 + n * 4 -- the planks behind the brace
    rect(x + 4, y + j, 24, 4, n % 2 == 0 and C.wood or hex("9a744c")); rect(x + 4, y + j + 3, 24, 1, C.woodS)
    for i = 0, 3 do rect(x + 6 + i * 6 + n, y + j + 1, 3, 1, C.woodS) end
  end
  for i = 0, 11 do rect(x + 4 + i * 2, y + 17 - math.floor(i * 0.9), 3, 3, C.woodL); rect(x + 4 + i * 2, y + 17 - math.floor(i * 0.9), 2, 1, hex("caa476")); px(x + 6 + i * 2, y + 19 - math.floor(i * 0.9), C.woodS) end
  rect(x + 1, y + 6, 30, 1, C.woodS); rect(x + 1, y + 19, 30, 4, C.woodL); rect(x + 1, y + 18, 30, 1, C.woodS); rect(x + 1, y + 19, 30, 1, hex("caa476")); rect(x + 1, y + 22, 30, 1, C.wood)
  rect(x + 1, y + 2, 3, 20, C.woodL); rect(x + 1, y + 2, 1, 20, hex("caa476")); rect(x + 28, y + 2, 3, 20, C.wood); rect(x + 4, y + 7, 1, 11, C.woodS); rect(x + 27, y + 7, 1, 11, C.woodS)
  for _, p in ipairs({ { 2, 3 }, { 29, 3 }, { 2, 20 }, { 29, 20 }, { 12, 3 }, { 21, 20 } }) do px(x + p[1], y + p[2], C.greyL); px(x + p[1], y + p[2] + 1, C.ink) end
  rect(x + 7, y + 4, 7, 1, C.wood); rect(x + 18, y + 3, 6, 1, C.wood)
end }
---------------------------------------------------------------- signage

local signs = {}

signs[1] = { "clock", 16, 16, function(x, y)
  disc(x + 7, y + 7, 7, C.ink); disc(x + 7, y + 7, 6, C.woodL); disc(x + 7, y + 7, 5, C.white)
  line(x + 7, y + 7, x + 7, y + 3, C.ink); line(x + 7, y + 7, x + 10, y + 9, C.ink)
  px(x + 7, y + 7, C.red)
end }

signs[2] = { "schedule_board", 48, 40, function(x, y)
  block(x, y, 48, 40, C.wood, C.woodS, C.woodL)
  rect(x + 3, y + 3, 42, 34, C.navy)
  text(x + 13, y + 6, "JADWAL", C.lit)
  for j = 0, 4 do
    rect(x + 6, y + 15 + j * 4, 16, 1, C.cream); rect(x + 26, y + 15 + j * 4, 8, 1, C.glass)
    rect(x + 37, y + 15 + j * 4, 5, 1, j == 2 and C.red or C.greenL)
  end
end }

signs[3] = { "info_board", 32, 40, function(x, y)
  rect(x + 6, y + 24, 2, 16, C.navy); rect(x + 24, y + 24, 2, 16, C.navy)
  block(x, y, 32, 26, C.blueS, C.navy, C.blue)
  text(x + 9, y + 3, "INFO", C.cream)
  for j = 0, 3 do rect(x + 4, y + 11 + j * 3, 24 - (j % 2) * 6, 1, C.glassL) end
end }

signs[4] = { "station_sign", 88, 40, function(x, y)
  rect(x + 8, y + 18, 3, 22, C.navy); rect(x + 77, y + 18, 3, 22, C.navy)
  block(x, y, 88, 22, C.cream, C.creamS, C.white)
  rect(x + 1, y + 18, 86, 3, C.teal)
  text(x + 30, y + 3, "STASIUN", C.tealS)
  text(x + 30, y + 11, "ARUNIKA", C.ink)
  disc(x + 13, y + 11, 5, C.sun); rect(x + 6, y + 12, 16, 5, C.cream); rect(x + 7, y + 12, 14, 1, C.teal)
end }

signs[5] = { "direction_sign", 56, 48, function(x, y)
  rect(x + 26, y + 16, 3, 32, C.navy)
  block(x, y, 56, 18, C.greenS, nil, C.green)
  text(x + 5, y + 6, "KELUAR", C.cream)
  rect(x + 33, y + 8, 14, 2, C.cream)
  for i = 0, 3 do rect(x + 47 + i, y + 5 + i, 1, 8 - i * 2, C.cream) end
end }

---------------------------------------------------------------- writing files

local function build(file, width, height, fill)
  local path = DIR .. "/" .. file
  if app.fs.isFile(path) then print("kept existing " .. file) return end
  local s = Sprite(width, height)
  fill(s)
  s:saveAs(path)
  print("made " .. file)
end

local function addLayer(s, index, name, draw)
  local layer = index == 1 and s.layers[1] or s:newLayer()
  layer.name = name
  img = Image(s.width, s.height)
  draw()
  s:newCel(layer, 1, img, Point(0, 0))
end

local function objectSheet(file, pieces)
  local width, height = 0, 0
  for _, p in ipairs(pieces) do width = width + p[2] + 2; height = math.max(height, p[3]) end
  build(file, width, height, function(s)
    local x = 0
    for i, p in ipairs(pieces) do
      addLayer(s, i, p[1], function() p[4](x, 0) end)
      local slice = s:newSlice(Rectangle(x, 0, p[2], p[3]))
      slice.name = p[1]
      x = x + p[2] + 2
    end
  end)
end

objectSheet("station_buildings.aseprite", buildings)
objectSheet("station_props.aseprite", props)
objectSheet("station_signage.aseprite", signs)

---------------------------------------------------------------- tileset

build("station_tileset.aseprite", 128, 16, function(s)
  addLayer(s, 1, "tiles", function()
    -- 0-2: platform surface with the safety line.
    for t = 0, 2 do
      local x = t * 16
      rect(x, 0, 16, 16, C.grey); rect(x, 0, 16, 1, C.greyL)
      rect(x, 3, 16, 3, C.sun); rect(x, 6, 16, 1, C.sunS)
      rect(x, 14, 16, 2, C.greyS); rect(x + 15, 7, 1, 7, C.greyS)
      px(x + 4, 10, C.greyL); px(x + 10, 12, C.greyS)
    end
    for i = 0, 5 do px(36 + i, 9 + i // 2, C.greyD) end
    -- 3-4: platform face.
    for t = 3, 4 do
      local x = t * 16
      bricks(x, 0, 16, 16); rect(x, 0, 16, 3, C.greyS); rect(x, 3, 16, 1, C.ink)
    end
    rect(68, 9, 6, 3, C.greenS); px(70, 8, C.green); px(72, 12, C.greenS)
    -- 5-7: ballast, sleepers and rail.
    for t = 5, 7 do
      local x = t * 16
      rect(x, 0, 16, 16, C.greyD)
      for i = 0, 15 do for j = 0, 15 do
        local n = (i * 7 + j * 13 + t * 5) % 11
        if n == 0 then px(x + i, j, C.greyS) elseif n == 4 then px(x + i, j, C.ink) end
      end end
      rect(x + 2, 8, 6, 8, C.woodS); rect(x + 2, 8, 6, 1, C.wood)
      rect(x, 5, 16, 1, C.greyL); rect(x, 6, 16, 2, C.greyS); rect(x, 8, 16, 1, C.ink)
    end
  end)
end)

---------------------------------------------------------------- background

build("station_background.aseprite", 512, 240, function(s)
  addLayer(s, 1, "sky", function()
    local bands = { { 0, "7f93ab" }, { 30, "99a3b2" }, { 55, "bcb0ae" }, { 80, "d8bc9c" }, { 105, "ebc98f" }, { 135, "f2d79a" } }
    for i, b in ipairs(bands) do
      local bottom = bands[i + 1] and bands[i + 1][1] or 240
      rect(0, b[1], 512, bottom - b[1], hex(b[2]))
      if i > 1 then
        for x = 0, 511, 2 do px(x, b[1] - 1, hex(b[2])); px(x + 1, b[1] - 3, hex(b[2])) end
      end
    end
    disc(400, 92, 13, hex("fbe7b0"))
  end)
  addLayer(s, 2, "clouds", function()
    for _, cloud in ipairs({ { 60, 40, 34 }, { 210, 62, 46 }, { 330, 28, 26 }, { 470, 70, 30 } }) do
      for i = -2, 2 do disc(cloud[1] + i * cloud[3] // 5, cloud[2] + math.abs(i) * 2, 7 - math.abs(i), hex("e9d3bd")) end
      rect(cloud[1] - cloud[3] // 2, cloud[2] + 4, cloud[3], 3, hex("e9d3bd"))
    end
  end)
  addLayer(s, 3, "far", function()
    -- Hills, then the sea on the horizon. Whole sine periods so it tiles.
    for x = 0, 511 do
      local a = x * 2 * math.pi / 512
      local hill = math.floor(120 + 14 * math.sin(a * 2) + 6 * math.sin(a * 5 + 1))
      rect(x, hill, 1, 150 - hill, hex("8593a0"))
      rect(x, hill, 1, 1, hex("9ca5aa"))
    end
    rect(0, 146, 512, 46, hex("6e98a0"))
    for i = 0, 70 do rect((i * 67) % 500, 148 + (i * 13) % 26, 6 + i % 5, 1, hex("a9c4bd")) end
    for _, boat in ipairs({ { 90, 156 }, { 340, 150 } }) do
      rect(boat[1], boat[2], 14, 2, hex("4f5d70")); line(boat[1] + 6, boat[2], boat[1] + 6, boat[2] - 9, hex("4f5d70"))
      for j = 0, 6 do rect(boat[1] + 7, boat[2] - 8 + j, j, 1, hex("e4d3ac")) end
    end
  end)
  addLayer(s, 4, "mid", function()
    local wall, roofc, shade = hex("8f8676"), hex("7b5a55"), hex("5f7060")
    for x = 0, 511 do
      local a = x * 2 * math.pi / 512
      local top = math.floor(170 + 5 * math.sin(a * 9) + 3 * math.sin(a * 23))
      rect(x, top, 1, 192 - top, shade)
    end
    for i, hx in ipairs({ 14, 70, 108, 190, 262, 300, 388, 450 }) do
      local w, top = 26 + (i * 11) % 18, 156 + (i * 7) % 14
      rect(hx, top, w, 192 - top, wall)
      for j = 0, 9 do rect(hx - 3 + j, top - j, w + 6 - j * 2, 1, roofc) end
      for wx = hx + 4, hx + w - 6, 9 do rect(wx, top + 6, 4, 5, hex("e2c886")) end
    end
    for _, palm in ipairs({ { 48, 128 }, { 160, 118 }, { 238, 138 }, { 356, 124 }, { 500, 134 } }) do
      local px0, py0 = palm[1], palm[2]
      for y = py0, 191 do rect(px0 + math.floor(4 * ((y - py0) / 64) ^ 2), y, 2, 1, hex("55534d")) end
      for _, f in ipairs({ { -18, 6 }, { -14, -6 }, { -3, -12 }, { 12, -8 }, { 18, 5 } }) do
        for i = 0, 18 do
          local t = i / 18
          local fx = math.floor(px0 + f[1] * t)
          local fy = math.floor(py0 + f[2] * t + 6 * t * t)
          rect(fx, fy, 2, 2, hex("536b55")); px(fx, fy + 2, hex("536b55"))
        end
      end
    end
  end)
end)

-- The people are drawn by build_npcs.lua.
