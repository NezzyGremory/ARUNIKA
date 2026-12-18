-- Mbah Surya, drawn here on the same 48 x 64 grid as Raka and Fillya: blangkon, white
-- moustache and beard, cream shirt, batik sarung. Nine poses of four frames (breathing,
-- then a blink). Loaded by build_mbah.lua; returns the sprite sheet as one image.
local DIR = ...
local R = dofile(DIR .. "/../../../characters/shared/from_reference.lua")
local F = dofile(DIR .. "/../../../characters/shared/figure.lua")
F.use(R)
local function H(s) return R.hex(s) end
local INK = H("15101a")
local C = { k = INK,
  H = H("2b2536"), h = H("40384f"), l = H("5d526e"),
  G = H("9a98a6"), g = H("cfcdd6"), w = H("f6f4f0"),
  s = H("eab48f"), d = H("cd8f70"), D = H("a96b56"), b = H("e59a86"),
  e = H("241418"), m = H("8d4a46"), o = H("5a2228") }
local SKIN = { C.s, C.s, C.d }
local SHIRT = { H("f3e6cf"), H("dccaa8"), H("ab9274"), skin = SKIN, cuff = H("ab9274") }
local FAR = { H("dccaa8"), H("ab9274"), H("836d58"), skin = { C.d, C.d, C.D }, cuff = H("836d58") }
local KAIN = { base = H("58402f"), dark = H("3a281f"), line = H("b0926a"), dot = H("7d6144"), fold = H("2b1d18") }
local WOOD = { H("b47a3e"), H("8a5526"), H("5a3418") }

local HEAD = {
  "......kkkkkkkk......",
  "....kkllllllllkk....",
  "...klllhhhhhhlllk...",
  "..klhhHhhhhhhHhhlk..",
  "..khhhhHhhhhHhhhhk..",
  ".khhhhhhHhhHhhhhhhk.",
  ".kHhhhhhhHHhhhhhhhk.",
  ".kHHhhhhhllhhhhhhHk.",
  "kHHHHHHHHHHHHHHHHHk.",
  "kgHHDddddddddddddDk.",
  "kggGsssssdddssssssk.",
  "kgggswwwwsssswwwwsk.",
  "kwgGsdwwssssssdwwsk.",
  "kGgdsssessssssessdk.",
  ".kGdsbbsssssdsssbbk.",
  ".kGdsssssssddssssdk.",
  "..kdsssswwwwwwwwssk.",
  "...kddswwgmmmgwwdk..",
  "....kddGggwwwwgGk...",
  ".....kkkGgwwwwgk....",
  "........kkgwwgk.....",
  "..........kkkk......",
}

local function head(g, x, y, blink, talk)
  local rows = {}
  for i, r in ipairs(HEAD) do rows[i] = r end
  if blink then rows[14] = "kGgdssDDDssssDDDsdk." end
  if talk then rows[18] = "...kddswwgooogwwdk.." end
  F.stamp(g, rows, x, y, C)
end

local function row(g, y, a, b, f)
  F.set(g, a - 1, y, INK); F.set(g, b + 1, y, INK)
  for x = a, b do F.set(g, x, y, f(x, y)) end
end

local function batik(x, y, a, b)
  if x >= b - 1 then return KAIN.dark end
  local u, v = (x + y) % 8, (x - y) % 8
  if u == 0 or v == 0 then return KAIN.line end
  if u == 4 and v == 4 then return KAIN.line end
  if (u == 4 and (v == 3 or v == 5)) or (v == 4 and (u == 3 or u == 5)) then return KAIN.dot end
  return x <= a + 1 and KAIN.dot or KAIN.base
end

local function shirt(g, cx, top, bottom, lean)
  for y = top, bottom do
    local t = (y - top) / (bottom - top)
    local c = cx + math.floor((1 - t) * lean + 0.5)
    local half = y < top + 2 and 5 or 6
    row(g, y, c - half, c + half, function(x)
      if x == c + 2 then return (y - top) % 3 == 1 and SHIRT[3] or SHIRT[2] end
      if x >= c + half - 1 then return SHIRT[3] end
      if x <= c - half + 2 then return SHIRT[1] end
      if y == bottom then return SHIRT[3] end
      return (x + y * 3) % 13 == 0 and SHIRT[2] or SHIRT[1]
    end)
  end
end

local function foot(g, x, y)
  F.stamp(g, { ".sssk..", "sDssDk.", "sssssdk", "DDDDDDk", "kkkkkk." }, x, y, C)
end

local function cane(g, x, top)
  F.tubes(g, { { x, top, x, 62, 0.8, 0.8, WOOD } }, INK)
  F.tubes(g, { { x - 2, top, x + 2, top, 0.9, 0.9, WOOD } }, INK)
end

local function standing(kind, dy, blink)
  local g, cx = F.blank(), 22
  local top, hip = 34 + dy, 45
  local talk = kind == "bicara" or kind == "beri"
  if kind == "beri" then F.sleeve(g, cx + 4, top + 3, 44, top + 4, FAR, INK, 1, 7, 8, "reach")
  else F.sleeve(g, cx + 5, top + 3, cx + 7, hip + 3, FAR, INK, 1) end
  foot(g, cx - 6, 59); foot(g, cx + 1, 59)
  for y = hip, 59 do
    local flare = math.floor((y - hip) / 8)
    local a, b = cx - 6 - flare, cx + 6 + flare
    row(g, y, a, b, function(x) if x == cx + 2 and y > hip + 4 then return KAIN.fold end return batik(x, y, a, b) end)
  end
  for x = cx - 7, cx + 7 do F.set(g, x, 60, INK) end
  shirt(g, cx, top, hip, 2)
  head(g, cx - 7, top - 19, blink, talk)
  if kind == "bicara" then F.sleeve(g, cx - 4, top + 3, cx + 13, top - 3, SHIRT, INK, 1, 8, 9, "reach")
  elseif kind == "pikir" then F.sleeve(g, cx - 4, top + 3, cx + 9, top + 1, SHIRT, INK, 1, 8, 8)
  else F.sleeve(g, cx - 4, top + 3, cx - 5, hip + 4, SHIRT, INK, -1) end
  return g
end

local function sitting(kind, dy, blink)
  local g, cx = F.blank(), 19
  local top, hip = 38 + dy, 49
  -- the stool
  F.tubes(g, { { cx - 6, 54, cx - 8, 62, 1, 1, WOOD }, { cx + 5, 54, cx + 7, 62, 1, 1, WOOD }, { cx - 6, 58, cx + 5, 58, 0.7, 0.7, WOOD } }, INK)
  F.tubes(g, { { cx - 9, 53, cx + 8, 53, 1.6, 1.6, WOOD } }, INK)
  if kind == "tongkat" then cane(g, cx + 19, 41) end
  foot(g, cx + 10, 59)
  -- lap and shins
  for y = hip - 1, 59 do
    local a, b = cx - 7, cx + 17
    if y > hip + 5 then a = cx + 3 end
    row(g, y, a, b, function(x)
      if y == hip + 5 and x < cx + 3 then return KAIN.fold end
      if x == cx + 10 and y > hip + 4 then return KAIN.fold end
      return batik(x, y, a, b)
    end)
  end
  for x = cx - 7, cx + 17 do F.set(g, x, hip - 2, INK) end
  for x = cx - 7, cx + 3 do F.set(g, x, hip + 6, INK) end
  for x = cx + 3, cx + 17 do F.set(g, x, 60, INK) end
  foot(g, cx + 4, 59)
  local lean = (kind == "buku" or kind == "tongkat") and 4 or 2
  shirt(g, cx, top, hip, lean)
  head(g, cx - 8 + lean, top - 19, blink, kind == "sembah" and dy > 0)
  local sx, sy = cx - 3 + lean // 2, top + 3
  if kind == "idle" then F.sleeve(g, sx, sy, cx + 12, hip - 1, SHIRT, INK, 1, 7, 8)
  elseif kind == "teh" then
    local hx, hy = cx + 15, top + 3
    F.stamp(g, { "kkkkkk.", "kwwwwkk", "kDDDDk.", "kgDDgk.", ".kggk.." }, hx, hy - 3, C)
    F.sleeve(g, sx, sy, hx + 1, hy + 1, SHIRT, INK, 1, 7, 8)
  elseif kind == "buku" then
    F.stamp(g, { "kkkkkk....kkkkkk", "kwwwwwk..kwwwwwk", "kwGGGwwkkwwGGGwk", "kwwwwwwkkwwwwwwk", "kwGGGwwkkwwGGGwk", "kwwwwwwkkwwwwwwk", "kmmmmmmkkmmmmmmk", ".kkkkkkkkkkkkkk." }, cx + 6, top + 2, C)
    F.sleeve(g, sx, sy, cx + 10, top + 10, SHIRT, INK, 1, 7, 7)
  elseif kind == "sembah" then
    F.sleeve(g, sx, sy, cx + 13, top, SHIRT, INK, 1, 7, 8)
    F.stamp(g, { "..kk..", ".kssk.", "kssdk.", "kssdsk", "kssdsk", "ksddsk", ".kkkk." }, cx + 11, top - 4, C)
  else F.sleeve(g, sx, sy, cx + 19, 41, SHIRT, INK, 1, 9, 9) end
  return g
end

local order = { "idle", "teh", "buku", "sembah", "tongkat", "berdiri", "bicara", "pikir", "beri" }
local sheet = Image(48 * 4 * #order, 64)
for n, kind in ipairs(order) do
  local draw = n <= 5 and sitting or standing
  for f = 0, 3 do
    local g = draw(kind, f == 1 and 1 or 0, f == 3)
    for i, c in pairs(g) do sheet:drawPixel(((n - 1) * 4 + f) * 48 + i % 48, i // 48, R.colour(c)) end
  end
end
return sheet
