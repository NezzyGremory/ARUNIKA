-- Murkala, the Keeper of the Mist, after referensi_murkala.webp: a tall figure of tattered
-- lavender robes over black, a red sash and a necklace with a red stone, long black hair
-- and a pale mask for a face. He stands in smoke; there is no ground under him.
-- Faces right. Frames: idle 0-3 (the hair and hem moving), grab 0-1 (the lunge).
--   Aseprite.exe -b --script-param dir=<this folder> --script build_murkala.lua
local DIR = app.params["dir"]
assert(DIR, "pass --script-param dir=<source folder>")
local canvas = dofile(DIR .. "/../../../environments/desa_pendek/source/kanvas.lua")

local seed = 1
local function reseed(s) seed = s end
local function rnd(n) seed = (seed * 1103515245 + 12345) % 2147483648; return (seed >> 8) % n end
local function pick(t) return t[rnd(#t) + 1] end
local function mix(a, b, t)
  local out = {}
  for i = 1, 3 do
    local x, y = tonumber(a:sub(i * 2 - 1, i * 2), 16), tonumber(b:sub(i * 2 - 1, i * 2), 16)
    out[i] = math.floor(x + (y - x) * t + .5)
  end
  return string.format("%02x%02x%02x", out[1], out[2], out[3])
end
local bayer = { { 0, 8, 2, 10 }, { 12, 4, 14, 6 }, { 3, 11, 1, 9 }, { 15, 7, 13, 5 } }
local function ramp(stops, t, x, y)
  x, y = math.floor(x), math.floor(y)
  t = math.max(0, math.min(.9999, t)) * (#stops - 1)
  local i = math.floor(t)
  if t - i > (bayer[y % 4 + 1][x % 4 + 1] + .5) / 16 then i = i + 1 end
  return stops[i + 1]
end
local TAU = math.pi * 2


local ROBE = { "1a1428", "2b2145", "3d3162", "56467f", "7060a0", "8e7ec0", "b4a8d8", "d4cbea" }
local DARK = { "07050c", "100c1a", "1b1429", "2a2142" }
local RED = { "3a0c1c", "5a1328", "8a1c36", "b8283f", "e04a5a", "f58a94" }
local MASK = { "5a4e7c", "7c70a2", "a69ccb", "cfc6e6", "ece7f6" }
local FLESH = { "1b1429", "2a2142", "3d3162", "56467f" }
local BEAD = { "6a2a42", "a85a6c", "e0a0a8" }
local W, H = 100, 124

-- value noise that does not depend on how many numbers were drawn before it
local function hash(x, y, s)
  local n = (math.floor(x) * 374761393 + math.floor(y) * 668265263 + (s or 0) * 2147483647) % 4294967296
  n = ((n ~ (n >> 13)) * 1274126177) % 4294967296
  return ((n ~ (n >> 16)) % 1000) / 1000
end
local function vnoise(x, y, s)
  local xi, yi = math.floor(x), math.floor(y)
  local fx, fy = x - xi, y - yi
  fx, fy = fx * fx * (3 - 2 * fx), fy * fy * (3 - 2 * fy)
  local a, b, c, d = hash(xi, yi, s), hash(xi + 1, yi, s), hash(xi, yi + 1, s), hash(xi + 1, yi + 1, s)
  return a + (b - a) * fx + (c - a) * fy + (a - b - c + d) * fx * fy
end
local function fbm(x, y, s) return vnoise(x, y, s) * .55 + vnoise(x * 2.1, y * 2.1, s + 3) * .3 + vnoise(x * 4.3, y * 4.3, s + 7) * .15 end

local function save(name, K, slices)
  local path = DIR .. "/" .. name .. ".aseprite"
  assert(not app.fs.isFile(path), path .. " exists; move it away first")
  local s = Sprite(K.W, K.H)
  local img = Image(K.W, K.H)
  for y = 0, K.H - 1 do for x = 0, K.W - 1 do
    local c = K.get(x, y)
    if c then img:drawPixel(x, y, app.pixelColor.rgba(math.floor(c[1]), math.floor(c[2]), math.floor(c[3]), c[4] and math.floor(c[4]) or 255)) end
  end end
  s.cels[1].image = img
  s.cels[1].position = Point(0, 0)
  for _, sl in ipairs(slices or {}) do
    local slice = s:newSlice(Rectangle(sl[2], sl[3], sl[4], sl[5]))
    slice.name = sl[1]
  end
  s:saveAs(path)
  s:close()
end

-- One frame. t: phase of the breeze, 0..1, everything in it periodic so the loop is seamless.
-- lunge: leaning far forward with the right arm thrown out.
local function murkala(K, t, lunge)
  local P = TAU * t
  local sw, sw2, sw3 = math.sin(P), math.sin(P + 2.1), math.sin(P * 2 + .7)
  local cx = 44
  local lean = lunge and 6 or 0
  local function bx(y) return cx + lean * (1 - (y - 14) / 100) + (y > 66 and sw * (y - 66) * .05 or 0) end
  local px = K.px

  -- hair behind: long black strands streaming back and down, with a few lit ones
  for s = 1, 78 do
    local sx = cx - 8 + hash(s, 1, 5) * 16 + lean
    local len = 44 + hash(s, 2, 5) * 56
    local drift = .18 + hash(s, 3, 5) * .22
    local phase = hash(s, 4, 5) * TAU
    for i = 0, len do
      local y = 12 + i * .97
      local x = sx - i * drift + math.sin(i * .15 + phase + P) * (1.2 + i * .04) + sw * i * .03
      local k = hash(s, 6, 5)
      local c = DARK[2]
      if k < .15 and i % 9 < 3 then c = ROBE[2] elseif k < .4 then c = DARK[4] elseif k < .7 then c = DARK[3] end
      px(x, y, c)
      if hash(s, 7, 5) < .3 and i < len * .85 then px(x + 1, y, DARK[1]) end
    end
  end

  -- robe: shoulders and a long fall to a ragged hem, folds from noise, lit from the left
  for y = 26, 112 do
    local half = 11 + (y - 26) * .34 + (y > 76 and (y - 76) * .32 or 0)
    local centre = bx(y) + (y > 56 and sw2 * (y - 56) * .045 or 0)
    for x = math.floor(centre - half), math.ceil(centre + half) do
      local u = (x - centre) / half
      local fold = fbm(x * .27 + sw * .12, y * .045, 11) * 2 - 1
      local pleat = math.sin(x * .95 + y * .05 + fold * 3) * .5
      local light = .5 - u * .3 + fold * .22 + pleat * .1 - (y - 26) * .0012
      local c = ramp(ROBE, light, x, y)
      local inner = math.abs(u) < .2 + math.sin(y * .2) * .035 and y > 34
      if inner then c = ramp(DARK, .45 + fold * .3 - (y - 34) * .003, x, y) end
      -- ragged hem: ripped strips, each its own length
      local strip = math.floor(x / 3)
      local cut = 96 + hash(strip, 9, 3) * 18 + math.sin(P + strip) * 1.6 * (y > 100 and 1 or 0)
      local torn = y > cut or (y > 84 and hash(x, y, 4) < (y - 84) / 90 and fbm(x * .5, y * .5, 2) > .55)
      if not torn then
        if math.abs(u) > .94 then c = DARK[2] elseif math.abs(u + .96) < .06 then c = ROBE[6] end
        px(x, y, c)
      end
    end
  end

  -- cloth streaming off the left side in the wind
  for s = 1, 14 do
    local y0 = 44 + s * 4.4
    local x0 = bx(y0) - (11 + (y0 - 26) * .34)
    local len = 14 + hash(s, 5, 8) * 26
    for i = 0, len do
      local f = i / len
      local x = x0 - i * .95 + sw * f * 2.4
      local y = y0 + i * .32 + math.sin(i * .28 + s + P) * 1.5 * f
      local w = (1 - f) * 2.4
      for k = -w, w do px(x, y + k, ramp(ROBE, .46 - f * .3 + k * .07 + (hash(x, y + k, 6) - .5) * .25, math.floor(x), math.floor(y + k))) end
    end
  end

  -- sleeves: wide bells that hang and flare, torn at the ends
  local function sleeve(x0, y0, x1, y1, w0, w1, light)
    local n = math.floor(math.max(math.abs(x1 - x0), math.abs(y1 - y0)))
    for i = 0, n do
      local f = i / n
      local x, y = x0 + (x1 - x0) * f, y0 + (y1 - y0) * f
      local w = w0 + (w1 - w0) * f * f + (f > .7 and math.sin(i * 2.3 + P) * 1.3 or 0)
      for k = -w, w do
        local u = k / math.max(1, w)
        local fold = vnoise(k * .5, i * .22, 13)
        local c = ramp(ROBE, light - u * .3 + (fold - .5) * .3 + (1 - f) * .06, math.floor(x + k), math.floor(y))
        if math.abs(u) > .9 then c = DARK[2] end
        if not (f > .86 and hash(math.floor(x + k), i, 3) < (f - .86) * 6) then px(x + k, y, c) end
      end
    end
  end
  local function hand(x, y, dir, spread)
    for f = -2, 2 do
      local len = 7 + (f == 0 and 2 or 0)
      for i = 1, len do px(x + f * (i * .16) * spread * dir, y + i, i > len - 2 and FLESH[4] or (i < 3 and FLESH[3] or FLESH[2])) end
      px(x + f * len * .16 * spread * dir, y + len + 1, MASK[3])
    end
    for i = -2, 2 do px(x + i, y, FLESH[3]); px(x + i, y - 1, FLESH[2]) end
  end
  if lunge then
    sleeve(cx - 10 + lean, 32, cx - 26, 72, 7, 9, .38)
    hand(cx - 26, 72, 1, 1.5)
    sleeve(cx + 8 + lean, 34, cx + 50, 42, 7, 3.6, .6)
    for i = 0, 8 do px(cx + 50 + i, 42 + i % 2, DARK[2]); px(cx + 50 + i, 43 + i % 2, DARK[1]) end
    for f = -2, 2 do
      for i = 1, 11 do px(cx + 52 + i, 42 + f * (i * .42), i > 8 and FLESH[4] or FLESH[2]) end
      px(cx + 64, 42 + f * 4.6, MASK[3]); px(cx + 65, 42 + f * 4.8, MASK[5])
    end
  else
    sleeve(cx - 11, 32, cx - 28 + sw * 2, 80, 7, 10, .4)
    hand(cx - 28 + sw * 2, 80, 1, 1.5)
    sleeve(cx + 11, 32, cx + 26 - sw * 2, 78, 7, 10, .5)
    hand(cx + 26 - sw * 2, 78, -1, 1.5)
  end

  -- red sash down the front with a knot, and its long tail whipping back
  for y = 38, 104 do
    local x = bx(y) + math.sin(y * .1 + P) * 1.4
    local wd = 1.0 + (y > 70 and 1.0 or 0)
    for k = -wd, wd do px(x + k, y, ramp(RED, .5 - k / (wd * 2 + 1) * .55 + math.sin(y * .45) * .1, math.floor(x + k), y)) end
  end
  for dx = -3, 3 do for dy = -2, 2 do px(bx(70) + dx, 70 + dy, ramp(RED, .55 - dx * .06 - dy * .08, bx(70) + dx, 70 + dy)) end end
  for i = 0, 52 do
    local x = bx(72) + 1 - i * .6 + sw2 * i * .05
    local y = 72 + i * .78 + math.sin(i * .19 + P) * 2
    local wd = 2.1 - i * .035
    for k = -wd, wd do px(x, y + k, ramp(RED, .55 - k / (wd * 2 + 1) * .5, math.floor(x), math.floor(y + k))) end
  end

  -- necklace: two strings of beads and a red stone with a light in it
  for i = -11, 11 do
    local x = bx(40) + i
    local y = 38 + (i * i) * .045 + 2
    px(x, y, BEAD[1 + ((i % 3) + 3) % 3]); if i % 2 == 0 then px(x, y + 1, BEAD[1]) end
  end
  for i = -6, 6 do px(bx(46) + i, 46 + i * i * .05, BEAD[2 + (i % 2)]) end
  px(bx(52), 52, BEAD[2]); px(bx(52), 53, BEAD[2])
  K.oval(bx(56), 60, 2.6, 3.4, RED[3]); px(bx(56) - 1, 58, RED[6]); px(bx(56), 58, "ffd0d6"); px(bx(56) + 1, 61, RED[2])

  -- neck, collar, and the head: a long pale mask under hair parted both sides
  for y = 22, 29 do for x = bx(y) - 3, bx(y) + 3 do px(x, y, FLESH[math.floor(x + y) % 2 + 2]) end end
  local hx = bx(16)
  for y = 3, 28 do
    local v = (y - 15.5) / 13
    local half = 7.4 * math.sqrt(math.max(0, 1 - v * v)) * (v > 0 and (1 - v * .38) or 1)
    for x = math.floor(hx - half), math.ceil(hx + half) do
      local u = (x - hx) / math.max(1, half)
      local shade = .76 - u * .34 - v * .14 + (hash(x, y, 2) - .5) * .12
      -- hollow under the cheekbone, brow ridge
      if math.abs(u) > .35 and v > .15 and v < .6 then shade = shade - .12 end
      if v < -.35 and v > -.5 then shade = shade + .06 end
      px(x, y, ramp(MASK, shade, x, y))
    end
  end
  -- the long fall of hair over the shoulders, in front of the robe, mostly on the far side
  for s = 1, 46 do
    local side = hash(s, 1, 21) < .62 and -1 or 1
    local sx = hx + side * (6.4 + hash(s, 2, 21) * 3.4)
    local len = 38 + hash(s, 3, 21) * 52
    local phase = hash(s, 4, 21) * TAU
    for i = 0, len do
      local y = 12 + i * .96
      local x = sx + side * math.min(i, 24) * .16 - side * i * .05 + math.sin(i * .17 + phase + P) * (.8 + i * .03) + (side < 0 and sw * i * .02 or 0)
      local k = hash(s, 5, 21)
      px(x, y, (k < .1 and i % 11 < 3) and ROBE[2] or (k < .45 and DARK[3] or DARK[2]))
      if k < .5 then px(x + 1, y, DARK[1]) end
    end
  end
  -- hair over the brow and down both sides of the face, strands over the cheeks
  for s = 0, 13 do
    local side = (s % 2 == 0) and -1 or 1
    for i = 0, 26 do
      local x = hx + side * (5.6 - math.min(i, 9) * .1 + s * .32) + math.sin(i * .28 + s + P) * .8 * (i / 26)
      px(x, 5 + i * .92, i < 3 and DARK[3] or DARK[2]); px(x + side, 5 + i * .92, DARK[1])
    end
  end
  for x = hx - 7, hx + 7 do
    local o = math.floor(math.abs(x - hx) * .24)
    px(x, 3 + o, DARK[2]); px(x, 4 + o, DARK[1]); px(x, 5 + o, DARK[3])
  end
  -- the face: two deep sockets with a cold point of light, a thin nose, a flat unmoving mouth
  K.oval(hx - 3, 15, 1.9, 2.8, DARK[1]); K.oval(hx + 3, 15, 1.9, 2.8, DARK[1])
  px(hx - 3, 15, "7a1a3a"); px(hx + 3, 15, "7a1a3a")
  for y = 16, 21 do px(hx, y, MASK[2]) end
  px(hx - 1, 22, MASK[2]); px(hx + 1, 22, MASK[2])
  for x = hx - 2, hx + 2 do px(x, 25, DARK[2]) end
  px(hx - 4, 9, MASK[5]); px(hx + 4, 9, MASK[4]); px(hx, 10, MASK[5])
  -- a hairline crack in the mask
  for i = 0, 7 do px(hx + 4 - i * .3, 17 + i, MASK[1]) end
end

reseed(7)
local items = {}
for i = 0, 7 do items[#items + 1] = { "murkala_idle_" .. i, function(K) murkala(K, i / 8, false) end } end
for i = 0, 3 do items[#items + 1] = { "murkala_grab_" .. i, function(K) murkala(K, i / 4 + .1, true) end } end
local K = canvas(W * #items, H)
local slices = {}
for i, it in ipairs(items) do
  local ox = (i - 1) * W
  local P = { W = W, H = H }
  function P.px(x, y, c, a) if x >= 0 and x < W and y >= 0 and y < H then K.px(math.floor(x + .5) + ox, math.floor(y + .5), c, a) end end
  function P.oval(cx, cy, rx, ry, c, keep, a) K.oval(cx + ox, cy, rx, ry, c, keep, a) end
  it[2](P)
  slices[#slices + 1] = { it[1], ox, 0, W, H }
end
save("murkala", K, slices)
print("built")
