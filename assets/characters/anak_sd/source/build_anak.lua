-- The pupils of SDN 1 Arunika, drawn as children: a big round head on a small body, short
-- limbs, soft cheeks and nothing grown-up in the face. 48 x 64 a cell like everyone else,
-- facing right, feet on the bottom row, about three quarters of Raka's height.
-- One tag per child and action: `bima_walk`, `sari_kelereng`... Never overwrites a file.
--   Aseprite.exe -b --script-param dir=<this folder> --script build_anak.lua

local DIR = app.params["dir"]
assert(DIR, "pass --script-param dir=<source folder>")
local OUT = app.fs.joinPath(DIR, "anak_sd.aseprite")
if app.fs.isFile(OUT) then print("kept anak_sd") return end

local W, H = 48, 64
local INK = "15131d"
local SKIN = {
  terang = { "ffd9b4", "e8ac8a", "f29a8c" }, sawo = { "e8b088", "c48562", "dc7f6c" }, cokelat = { "c98d63", "a0683f", "c06a54" },
}
-- hair: pendek, belah, keriting, topi, kuncir, ekor, bob, kerudung. tall adds leg.
local ANAK = {
  { id = "bima", hair = "pendek", skin = "sawo", tall = 1, bag = { "3c78b8", "28548a", "78acdc" } },
  { id = "dika", hair = "belah", skin = "terang", tall = 0, bag = { "3f8f5c", "2a6641", "78bc88" } },
  { id = "joko", hair = "topi", skin = "cokelat", tall = 0, bag = { "e08a3c", "a85f24", "f4b46c" } },
  { id = "udin", hair = "keriting", skin = "cokelat", tall = 2, bag = { "8a5cb0", "60407e", "b48cd4" } },
  { id = "sari", hair = "ekor", skin = "sawo", tall = 1, skirt = true, pita = { "f2c040", "ffe28a" }, bag = { "e0648c", "a84064", "f49cb8" } },
  { id = "mega", hair = "bob", skin = "terang", tall = 0, skirt = true, pita = { "e0485c", "ff9098" }, bag = { "42a0a8", "2c7078", "84d0d0" } },
  { id = "laras", hair = "kerudung", skin = "terang", tall = 1, skirt = true, bag = { "d85048", "9c3434", "f08a7c" } },
  { id = "wulan", hair = "kuncir", skin = "cokelat", tall = 0, skirt = true, pita = { "58b0e0", "a8dcf4" }, bag = { "e8b83c", "b48624", "fadc7c" } },
  -- Raka's sister: the yellow ribbons she has at home.
  { id = "adik", hair = "kuncir", skin = "terang", tall = 1, skirt = true, pita = { "f2b84a", "ffdc8a" }, bag = { "e8829c", "b05a78", "f8b4c4" } },
}
-- What a child wears when it is not the uniform.
local UNIFORM = { shirt = { "fbfbf6", "c4c8d0" }, sleeve = { "fbfbf6", "c4c8d0" }, low = { "c8343a", "8c2028", "e4605e" }, deep = "9c2028", tie = true }
-- The sister at home, the sister at breakfast, and a village boy.
for _, p in ipairs({
  { id = "adikrumah", like = 9, only = { idle = true, walk = true, run = true, sit = true, act = "gambar" }, bare = true,
    wear = { shirt = { "6ab0c8", "4a8098" }, sleeve = { "8ccce0", "4a8098" }, low = { "c8586a", "963f52", "e88896" }, deep = "963f52", print = "f2c45a" } },
  { id = "adikpagi", like = 9, only = { idle = true, walk = true, run = true, sit = true, act = "makan" }, wear = UNIFORM, nobag = true },
  { id = "bocah", hair = "pendek", skin = "sawo", tall = 1, only = { idle = true, walk = true, run = true, sit = true, act = "greet" }, bare = true, nobag = true,
    wear = { shirt = { "6ab87a", "478654" }, sleeve = { "84d094", "478654" }, low = { "5a5048", "403a34", "7a6e62" }, deep = "403a34", print = "f4f4ec" } },
}) do
  if p.like then
    for k, v in pairs(ANAK[p.like]) do if p[k] == nil then p[k] = v end end
  end
  if p.id == "adikrumah" then p.skirt, p.nobag = false, true end
  ANAK[#ANAK + 1] = p
end
local HAIR = { "231f2c", "3a3444", "565064" }

local g
local function px(x, y, c) if c and x >= 0 and x < W and y >= 0 and y < H then g[y * W + x] = c end end
local function rect(x, y, w, h, c) for j = y, y + h - 1 do for i = x, x + w - 1 do px(i, j, c) end end end
local function round(v) return math.floor(v + 0.5) end
-- A thick line with ink round it.
local function limb(x0, y0, x1, y1, r, c)
  local n = math.max(math.abs(x1 - x0), math.abs(y1 - y0), 1)
  for pass = 1, 2 do
    local w = pass == 1 and r + 1 or r
    for i = 0, n do
      local x, y = round(x0 + (x1 - x0) * i / n), round(y0 + (y1 - y0) * i / n)
      for dy = -w, w do for dx = -w, w do if math.abs(dx) + math.abs(dy) <= math.max(w, 1) then px(x + dx, y + dy, pass == 1 and INK or c) end end end
    end
  end
end

local now -- whoever is being drawn
local function shoe(x, y, back)
  if now.bare then
    rect(x - 2, y - 2, back and 5 or 7, 4, INK); rect(x - 1, y - 1, back and 3 or 5, 1, SKIN[now.skin][1]); rect(x - 1, y, back and 3 or 5, 1, "8a5a3c"); px(x + 1, y - 1, "c8483c")
    return
  end
  rect(x - 2, y - 2, back and 5 or 7, 4, INK); rect(x - 1, y - 1, back and 3 or 5, 1, "3a3644"); rect(x - 1, y, back and 3 or 5, 1, "e8e4e0")
end

-- One leg: shorts or skirt hide the top, then skin, a white sock and the shoe.
local function leg(hx, hy, fx, fy, skin, far, shorts, back)
  local c, sock = far and skin[2] or skin[1], far and "c4c6cc" or "f4f4f0"
  local kx, ky = (hx + fx) / 2 + (back and 0 or 1), (hy + fy) / 2
  limb(hx, hy, round(kx), round(ky), 1, c); limb(round(kx), round(ky), fx, fy - 3, 1, c)
  if not now.bare then rect(fx - 1, fy - 4, 3, 2, sock) end
  shoe(fx, fy, back)
  if shorts then limb(hx, hy, round(hx + (kx - hx) * 0.7), round(hy + (ky - hy) * 0.7), 2, far and now.wear.deep or now.wear.low[1]) end
end

local function arm(sx, sy, hx, hy, skin, far)
  local mx, my = round(sx + (hx - sx) * 0.45), round(sy + (hy - sy) * 0.45)
  limb(sx, sy, hx, hy, 1, far and skin[2] or skin[1])
  limb(sx, sy, mx, my, 1, far and now.wear.sleeve[2] or now.wear.sleeve[1])
  rect(hx - 1, hy - 1, 2, 2, far and skin[2] or skin[1])
end

local function bag(x, y, c, back)
  local w = back and 15 or 10
  rect(x, y + 1, w, 13, INK); rect(x + 1, y, w - 2, 15, INK)
  rect(x + 1, y + 1, w - 2, 13, c[1]); rect(x + 1, y + 1, w - 2, 1, c[3]); rect(x + w - 2, y + 2, 1, 11, c[2])
  rect(x + 2, y + 8, w - 4, 5, c[2]); rect(x + 2, y + 8, w - 4, 1, c[3]); rect(x + w // 2 - 1, y + 5, 2, 2, "f0d890")
end

-- The head is shared with the grown-ups of the village.
local head = dofile(app.fs.joinPath(DIR, "../../shared/kepala.lua"))({ px = px, rect = rect, ink = INK, skin = SKIN, hair = HAIR })

-- The whole child. o: bob, feet {{x, lift}, ...}, hands {{x, y}, ...} from the shoulders,
-- face, back, sit, lean, hold, nobag
local function child(p, o)
  g = {}
  now = p
  p.wear = p.wear or UNIFORM
  local nobag = o.nobag or p.nobag
  local s = SKIN[p.skin]
  local low = o.low or 0
  local hip = 53 - p.tall + low
  local top = hip - 14 + (o.bob or 0)
  local cx, lean = 23, o.lean or 0
  local red, dark, light = p.wear.low[1], p.wear.low[2], p.wear.low[3]
  local feet = o.feet or { { 2, 0 }, { -3, 0 } }
  local hands = o.hands or { { 2, 10 }, { -2, 10 } }
  if o.back then
    for k = 1, 2 do leg(cx + (k == 1 and 3 or -3), hip + 1, cx + (k == 1 and 3 or -3), 61 - feet[k][2], s, false, not p.skirt, true) end
  elseif o.crouch then
    -- Squatting: knees up in front, sitting on the heels.
    limb(cx - 4, hip + 1, cx + 6, hip - 1, 2, p.skirt and dark or p.wear.deep); limb(cx + 7, hip, cx + 4, 59, 1, s[2]); shoe(cx + 3, 61)
  elseif o.sit then
    limb(cx - 2, hip, cx + 6, hip + 1, 2, p.skirt and dark or p.wear.deep); limb(cx + 7, hip + 2, cx + 7 + feet[2][1], 58 - feet[2][2], 1, s[2]); shoe(cx + 7 + feet[2][1], 61 - feet[2][2])
  else
    leg(cx + 1, hip, cx + feet[1][1], 61 - feet[1][2], s, true, not p.skirt)
  end
  if not nobag and not o.back then bag(cx - 15 + lean, top + 1 + (o.bag or 0), p.bag) end
  if not o.back then arm(cx + 4 + lean, top + 3, cx + 4 + lean + hands[1][1], top + 3 + hands[1][2], s, true) end
  if not (o.back or o.crouch or o.sit) then leg(cx - 2, hip, cx + feet[2][1], 61 - feet[2][2], s, false, not p.skirt) end
  -- Shirt, tucked in, with the red tie and a pocket badge.
  for j = 0, hip - top do
    local l = lean == 0 and 0 or round(lean * (1 - j / (hip - top)))
    local half = j < 2 and 5 or 6
    rect(cx - half - 1 + l, top + j, half * 2 + 2, 1, INK); rect(cx - half + l, top + j, half * 2, 1, p.wear.shirt[1]); rect(cx - half + l, top + j, 2, 1, p.wear.shirt[2])
    if p.wear.tie and not o.back and j > 0 and j < 8 then rect(cx + 2 + l, top + j, 2, 1, j > 6 and dark or red) end
  end
  if p.wear.tie and not o.back then rect(cx - 2 + lean, top + 4, 3, 3, "e8e4d4"); px(cx - 1 + lean, top + 5, "e0b040") end
  -- A star on the T-shirt, and its round neck.
  if p.wear.print then
    rect(cx - 1 + lean, top, 5, 1, s[2])
    local c = p.wear.print
    rect(cx + lean, top + 5, 5, 1, c); rect(cx + 1 + lean, top + 4, 3, 3, c); px(cx + 2 + lean, top + 3, c); px(cx + 1 + lean, top + 7, c); px(cx + 3 + lean, top + 7, c)
  end
  if not o.back and not nobag then for j = 1, 8 do px(cx - 4 + lean, top + j, p.bag[2]); px(cx - 3 + lean, top + j, p.bag[1]) end end
  rect(cx - 6, hip - 1, 12, 1, "3a2a30")
  if p.skirt then
    if o.crouch or o.sit then
      limb(cx - 2, hip + 1, cx + 7, hip + (o.crouch and -1 or 1), 3, red); rect(cx - 6, hip, 8, 4, red); rect(cx - 6, hip + 4, 9, 1, INK)
    else
      local sway = o.sway or 0
      for j = 0, 8 do
        local half = 6 + j // 3
        local l = round(sway * j / 8)
        rect(cx - half - 1 + l, hip + j, half * 2 + 2, 1, INK); rect(cx - half + l, hip + j, half * 2, 1, red)
        for i = -half, half - 1, 4 do px(cx + i + l, hip + j, dark) end; px(cx + half - 2 + l, hip + j, light)
      end
      rect(cx - 9 + round(sway), hip + 9, 18, 1, INK)
    end
  elseif not (o.crouch or o.sit) then
    rect(cx - 7, hip, 14, 4, INK); rect(cx - 6, hip, 12, 4, red); rect(cx - 6, hip, 2, 4, dark); rect(cx + 4, hip, 1, 3, light)
  end
  if o.crouch or o.sit then
    if not p.skirt then rect(cx - 7, hip, 9, 5, INK); rect(cx - 6, hip, 8, 4, red) end
    if o.crouch then
      limb(cx - 3, hip + 2, cx + 5, hip + 1, 2, red); limb(cx + 5, hip + 2, cx + 1, 58, 1, s[1]); if not p.bare then rect(cx, 57, 3, 2, "f4f4f0") end; shoe(cx, 61)
    else
      limb(cx - 3, hip + 2, cx + 4, hip + 2, 2, red); limb(cx + 5, hip + 3, cx + 5 + feet[1][1], 58 - feet[1][2], 1, s[1])
      if not p.bare then rect(cx + 4 + feet[1][1], 57 - feet[1][2], 3, 2, "f4f4f0") end shoe(cx + 5 + feet[1][1], 61 - feet[1][2])
    end
  end
  if o.back then
    for k = 1, 2 do local d = k == 1 and 8 or -8; arm(cx + d, top + 3, cx + d + (k == 1 and 1 or -1), top + 3 + hands[k][2], s, false) end
    bag(cx - 7, top, p.bag, true)
  end
  head(p, cx + 1 + lean + (o.nod or 0), top - 8 + (o.dip or 0), o.face or { "buka", "diam" }, o.back)
  if not o.back and not o.book and not o.spoon then
    arm(cx - 4 + lean, top + 3, cx - 4 + lean + hands[2][1], top + 3 + hands[2][2], s, false)
  end
  -- A sketchbook on the knees, or a plate and spoon.
  if o.book then
    rect(cx + 4, hip - 4, 12, 8, INK); rect(cx + 5, hip - 3, 10, 6, "fbfbf6"); rect(cx + 5, hip + 2, 10, 1, "c4c8d0")
    px(cx + 7, hip, "c8483c"); px(cx + 8, hip - 1, "c8483c"); px(cx + 9, hip - 2, "c8483c"); rect(cx + 10, hip, 3, 1, "4f8a86"); px(cx + 12, hip - 2, "f2b84a")
    local hx, hy = cx + 9 + o.book, hip - 5 + o.book % 2
    arm(cx - 4 + lean, top + 3, hx, hy, s, false); px(hx + 1, hy, "e9b95a"); px(hx, hy + 1, "e9b95a"); px(hx, hy + 2, INK)
  elseif o.spoon then
    rect(cx + 5, hip - 2, 11, 1, "d8943c"); rect(cx + 6, hip - 3, 8, 1, "f2d08a"); rect(cx + 4, hip - 1, 13, 1, "fbfbf6"); rect(cx + 6, hip, 9, 1, "c4c8d0")
    local hx, hy = cx + (o.spoon == 2 and 5 or 8), o.spoon == 2 and top + 1 or hip - 4
    arm(cx - 4 + lean, top + 3, hx, hy, s, false); rect(hx + 1, hy - 1, 3, 1, "c6c9d0"); if o.spoon > 0 then rect(hx + 3, hy - 2, 2, 1, "d8943c") end
  end
  if o.hold then rect(cx - 4 + lean + hands[2][1] + 1, top + 3 + hands[2][2], 2, 2, "6cd0e8"); px(cx - 4 + lean + hands[2][1] + 1, top + 3 + hands[2][2], "ffffff") end
  return g
end

local D, K, N, G = { "buka", "diam" }, { "kedip", "diam" }, { "senang", "diam" }, { "senang", "tawa" }
local TAU = math.pi * 2
-- name, seconds a frame, frames
local POSES = {
  { "idle", 0.32, function() return {
    {}, { bob = 1 }, { bob = 1, face = { "buka", "diam", 1 } }, { face = K } } end },
  { "walk", 0.1, function()
    local f = {}
    for i = 0, 7 do
      local a = i / 8 * TAU
      local function foot(t) return { round(math.cos(t) * 5), math.max(0, round(-math.sin(t) * 3)) } end
      f[i + 1] = { feet = { foot(a + math.pi), foot(a) }, hands = { { round(math.cos(a) * 4), 9 }, { round(-math.cos(a) * 4), 9 } },
        bob = i % 4 == 2 and -1 or 0, bag = i % 4 < 2 and 1 or 0, sway = math.cos(a) * 1.2 }
    end
    return f
  end },
  { "run", 0.075, function()
    local f = {}
    for i = 0, 5 do
      local a = i / 6 * TAU
      local function foot(t) return { round(math.cos(t) * 7), math.max(0, round(-math.sin(t) * 6)) + (i % 3 == 1 and 1 or 0) } end
      f[i + 1] = { feet = { foot(a + math.pi), foot(a) }, hands = { { round(math.cos(a) * 6) + 1, 5 }, { round(-math.cos(a) * 6) + 1, 5 } },
        bob = i % 3 == 1 and -2 or 0, bag = i % 3 == 1 and -1 or 1, lean = 2, sway = -2, face = { "senang", "tawa" } }
    end
    return f
  end },
  { "talk", 0.17, function() return {
    { hands = { { 2, 10 }, { 7, 3 } }, face = { "buka", "buka" } }, { hands = { { 2, 10 }, { 8, 1 } }, bob = 1 },
    { hands = { { 4, 8 }, { 7, 2 } }, face = { "buka", "o" } }, { hands = { { 5, 7 }, { 6, 4 } }, face = { "kedip", "buka" }, bob = 1 } } end },
  { "laugh", 0.13, function() return {
    { hands = { { 2, 8 }, { 5, 6 } }, face = G }, { hands = { { 2, 8 }, { 5, 6 } }, face = G, bob = 1, dip = 1 },
    { hands = { { 2, 8 }, { 5, 6 } }, face = G, dip = -1 }, { hands = { { 2, 8 }, { 5, 6 } }, face = N, bob = 1 } } end },
  { "greet", 0.15, function() return {
    { hands = { { 9, -4 }, { -2, 10 } }, face = G }, { hands = { { 12, -5 }, { -2, 10 } }, face = G },
    { hands = { { 9, -6 }, { -2, 10 } }, face = { "buka", "tawa" } }, { hands = { { 12, -4 }, { -2, 10 } }, face = G } } end },
  { "bag", 0.24, function() return {
    { hands = { { 2, 10 }, { 1, 2 } } }, { hands = { { 2, 2 }, { 1, 1 } }, bag = -2, bob = 1 },
    { hands = { { 2, 2 }, { 1, 0 } }, bag = -3 }, { hands = { { 2, 9 }, { 1, 2 } }, bag = 1, face = K } } end },
  { "sit", 0.3, function() return {
    { sit = true, low = -3, feet = { { 0, 4 }, { 0, 3 } }, hands = { { 4, 9 }, { 5, 9 } }, nobag = true },
    { sit = true, low = -3, feet = { { 2, 5 }, { -1, 3 } }, hands = { { 4, 9 }, { 5, 9 } }, nobag = true, face = { "buka", "buka" } },
    { sit = true, low = -3, feet = { { 1, 4 }, { 1, 4 } }, hands = { { 4, 9 }, { 5, 9 } }, nobag = true, bob = 1, face = N },
    { sit = true, low = -3, feet = { { -1, 3 }, { 2, 5 } }, hands = { { 4, 9 }, { 5, 9 } }, nobag = true, face = K } } end },
  -- Marbles: waiting on the heels, taking aim, the flick, and watching it roll.
  { "jongkok", 0.34, function() return {
    { crouch = true, low = 4, nobag = true, hands = { { 6, 8 }, { 8, 8 } } }, { crouch = true, low = 4, nobag = true, bob = 1, hands = { { 6, 7 }, { 8, 7 } }, face = { "buka", "diam", 1 } },
    { crouch = true, low = 4, nobag = true, bob = 1, hands = { { 6, 7 }, { 8, 7 } }, face = K }, { crouch = true, low = 4, nobag = true, hands = { { 6, 8 }, { 8, 8 } }, nod = 1 } } end },
  { "kelereng", 0.2, function() return {
    { crouch = true, low = 4, nobag = true, lean = 2, hands = { { 6, 10 }, { 10, 12 } }, hold = true }, { crouch = true, low = 4, nobag = true, lean = 3, dip = 1, hands = { { 6, 10 }, { 9, 12 } }, hold = true, face = { "kedip", "diam" } },
    { crouch = true, low = 4, nobag = true, lean = 3, dip = 1, hands = { { 6, 10 }, { 9, 12 } }, hold = true }, { crouch = true, low = 4, nobag = true, lean = 3, hands = { { 6, 9 }, { 13, 10 } }, face = { "kaget", "o" } } } end },
  { "sorak", 0.14, function() return {
    { crouch = true, low = 4, nobag = true, hands = { { 10, -5 }, { -8, -5 } }, face = G }, { crouch = true, low = 4, nobag = true, bob = -1, hands = { { 9, -8 }, { -7, -7 } }, face = G },
    { crouch = true, low = 4, nobag = true, hands = { { 10, -5 }, { -8, -5 } }, face = { "senang", "tawa" } }, { crouch = true, low = 4, nobag = true, bob = -1, hands = { { 9, -8 }, { -7, -7 } }, face = G } } end },
  { "gambar", 0.34, function()
    local f = {}
    for i, b in ipairs({ 0, 1, 2, 1 }) do f[i] = { sit = true, low = -3, feet = { { 0, 4 }, { i % 2, 3 } }, book = b, dip = 1, face = { i == 4 and "kedip" or "buka", "diam", i % 2 } } end
    return f
  end },
  { "makan", 0.3, function()
    local f = {}
    for i, b in ipairs({ 0, 1, 2, 2 }) do f[i] = { sit = true, low = -3, feet = { { 0, 4 }, { i % 2, 3 } }, spoon = b, dip = b == 2 and 1 or 0, face = { i == 4 and "senang" or "buka", i == 3 and "o" or "diam" } } end
    return f
  end },
  -- Going in, seen from behind.
  { "masuk", 0.12, function()
    local f = {}
    for i = 0, 5 do
      local a = i / 6 * TAU
      f[i + 1] = { back = true, feet = { { 0, math.max(0, round(math.sin(a) * 4)) }, { 0, math.max(0, round(-math.sin(a) * 4)) } },
        hands = { { 0, 9 - round(math.sin(a) * 2) }, { 0, 9 + round(math.sin(a) * 2) } }, bob = i % 3 == 1 and -1 or 0 }
    end
    return f
  end },
}

local s = Sprite(W, H, ColorMode.RGB)
s.layers[1].name = "anak"
local n, tags = 0, {}
for _, p in ipairs(ANAK) do
  for _, pose in ipairs(POSES) do
    local name = pose[1]
    -- The school children do the twelve things of a school morning; the others only theirs.
    local wanted = p.only and (p.only[name] or p.only.act == name) or (not p.only and name ~= "gambar" and name ~= "makan")
    if p.only and p.only.act == name then name = "act" end
    if wanted then
    local first = n + 1
    for _, o in ipairs(pose[3]()) do
      n = n + 1
      if n > 1 then s:newEmptyFrame(n) end
      local img = Image(W, H, ColorMode.RGB)
      for i, c in pairs(child(p, o)) do
        img:drawPixel(i % W, i // W, app.pixelColor.rgba(tonumber(c:sub(1, 2), 16), tonumber(c:sub(3, 4), 16), tonumber(c:sub(5, 6), 16), 255))
      end
      s:newCel(s.layers[1], n, img, Point(0, 0))
      s.frames[n].duration = pose[2]
    end
    tags[#tags + 1] = { p.id .. "_" .. name, first, n }
    end
  end
end
for _, t in ipairs(tags) do s:newTag(t[2], t[3]).name = t[1] end
s:saveAs(OUT)
print("made anak_sd with " .. n .. " frames")
