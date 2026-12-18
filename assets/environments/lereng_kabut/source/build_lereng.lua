-- Lereng Kabut, the slope above Mbah Surya's, by day under cloud: drawn after
-- referensi_lereng.webp (its mood and its parts; the picture is night, this is overcast day).
-- Layers are whole pictures; the things on the slope are slices of lereng_benda. Never
-- overwrites an existing file.
--   Aseprite.exe -b --script-param dir=<this folder> --script build_lereng.lua
local DIR = app.params["dir"]
assert(DIR, "pass --script-param dir=<source folder>")
local canvas = dofile(DIR .. "/../../desa_pendek/source/kanvas.lua")
local brushes = dofile(DIR .. "/../../shared/source/daun.lua")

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
  t = math.max(0, math.min(.9999, t)) * (#stops - 1)
  local i = math.floor(t)
  if t - i > (bayer[y % 4 + 1][x % 4 + 1] + .5) / 16 then i = i + 1 end
  return stops[i + 1]
end
local TAU = math.pi * 2
-- Value noise that wraps every `wx` cells across `W` pixels, so layers can repeat.
local function hash2(ix, iy, s) local h = (ix * 374761393 + iy * 668265263 + s * 144665) % 2147483647; h = (h ~ (h >> 13)) * 1274126177 % 2147483647; return (h % 1000) / 1000 end
local function pnoise(x, y, wx, s)
  local ix, iy = math.floor(x), math.floor(y)
  local fx, fy = x - ix, y - iy
  fx, fy = fx * fx * (3 - 2 * fx), fy * fy * (3 - 2 * fy)
  local a, b = hash2(ix % wx, iy, s), hash2((ix + 1) % wx, iy, s)
  local c, d = hash2(ix % wx, iy + 1, s), hash2((ix + 1) % wx, iy + 1, s)
  return (a + (b - a) * fx) * (1 - fy) + (c + (d - c) * fx) * fy
end
local function fbm(x, y, wx, s) return .55 * pnoise(x, y, wx, s) + .3 * pnoise(x * 2, y * 2, wx * 2, s + 1) + .15 * pnoise(x * 4, y * 4, wx * 4, s + 2) end

-- Overcast palette: everything cool and tired, the green held down.
local GREEN = { "0f1c22", "17302f", "224539", "31594a", "46705a", "658d72", "8fae94" }
local BARK = { "1c171d", "30262b", "483a3a", "65534d", "85706a" }
local MOSS = { "2b4a35", "3e6544", "58845a", "7fa573", "a3c490" }
local STONE = { "1b2230", "2a3242", "3f4a5c", "58657a", "7a8899", "a3b0bd" }
local MUD = { "251d1b", "372b26", "4f3f33", "6a5645", "8a7562", "ab9a85" }
local WET = { "56677a", "73869a", "92a5b5", "b3c3cf", "d6e0e7" }
local INK = "141118"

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

---------------------------------------------------------------- the sky and the hills

-- Overcast sky, tileable 512 wide: a heavy lid of cloud, torn and darker in places, pale where it
-- thins toward the horizon; low banks trail across the bottom.
do
  local K = canvas(512, 240)
  local tones = { "74839b", "7f8ea5", "8c9ab0", "9aa7ba", "a9b5c5", "b9c3d0", "c9d1db", "d8dee5" }
  for y = 0, 239 do for x = 0, 511 do
    local n = fbm(x / 512 * 4, y / 38, 4, 3)
    local n2 = fbm(x / 512 * 8 + 3, y / 18, 8, 9)
    local t = .1 + y / 240 * .66 + (n - .5) * .62 + (n2 - .5) * .22
    K.px(x, y, ramp(tones, t, x, y))
  end end
  for k = 1, 3 do
    local cy = 88 + k * 30
    for x = 0, 511 do
      local top = cy + math.floor(14 * (fbm(x / 512 * 6 + k * 5, k, 6, 21) - .5)) 
      for y = top, top + 12 + k * 3 do
        local d = (y - top) / (12 + k * 3)
        local c = ramp({ "dfe5ea", "cfd7df", "bcc7d1", "a9b6c3" }, d * .9 + fbm(x / 512 * 14, y / 6, 14, 31) * .4 - .15, x, y)
        K.px(x, y, c, .8 - d * .4)
      end
    end
  end
  save("lereng_langit", K)
end

-- Layered ridges, each paler and bluer than the one before, with their woods on top.
local function hills(name, base, amp, ridge_lo, ridge_hi, haze, wood, trees, pines, tall, seedn)
  reseed(seedn)
  local K = canvas(512, 240)
  local waves = {}
  for i = 1, 4 do waves[i] = { rnd(3) + i, rnd(628) / 100, amp / (i * 1.2) } end
  local function ridge(x)
    local a = x / 512 * TAU
    local y = base
    for _, w in ipairs(waves) do y = y + math.sin(a * w[1] + w[2]) * w[3] end
    return y
  end
  for x = 0, 511 do
    local top = math.floor(ridge(x))
    for y = top, 239 do
      local d = y - top
      local rib = math.sin(x * .13 + d * .05 + math.sin(x * .031) * 2) + .5 * math.sin(x * .29 - d * .09)
      local cell = hash2(x // 3, y // 3, 5)
      local t = math.max(0, math.min(1, .5 + rib * .16 - d * .004 + (cell - .5) * .34 + ((x % 3 == 0 and y % 3 == 0) and .14 or 0) - ((x % 3 == 2) and .08 or 0)))
      local c = ramp({ ridge_lo, ridge_hi }, t, x, y)
      local fade = math.max(0, (d - 20) / 90)
      c = mix(c, haze, math.min(.92, fade ^ .8))
      K.px(x, y, c)
    end
  end
  -- woods: little crowns in drifts along the ridge and scattered down the face, with pines
  local function crown(cx, y, r)
    for wrap = -1, 1 do
      local x0 = cx + wrap * 512
      K.oval(x0, y, r, r * .8, wood[1]); K.oval(x0 - r * .2, y - r * .2, r * .72, r * .55, wood[2])
      K.px(x0 - r * .4, y - r * .5, wood[3]); K.px(x0 - r * .1, y - r * .6, wood[3])
    end
  end
  local function pine(cx, y, h)
    for wrap = -1, 1 do
      local x0 = cx + wrap * 512
      for i = 0, h do
        local half = math.floor(i / h * h * .3 * (.45 + .55 * ((i % 4) / 3)))
        K.rect(x0 - half, y - h + i, half * 2 + 1, 1, wood[1])
        if half > 1 then K.px(x0 - half, y - h + i, wood[3]) end
      end
    end
  end
  for _ = 1, trees do
    local x = rnd(512)
    local y0 = math.floor(ridge(x))
    for k = 1, 3 + rnd(4) do
      crown((x + rnd(26) - 13) % 512, y0 + rnd(10), tall * (.35 + rnd(40) / 100))
    end
  end
  for _ = 1, trees * 5 do
    local x = rnd(512)
    local y = math.floor(ridge(x)) + 8 + rnd(50)
    crown(x, y, tall * (.22 + rnd(25) / 100))
  end
  for _ = 1, pines do
    local x = rnd(512)
    pine(x, math.floor(ridge(x)) + 3 + rnd(6), math.floor(tall * (1.6 + rnd(50) / 100)))
  end
  save(name, K)
end
hills("lereng_bukit1", 126, 14, "8ea4b2", "a3b6c1", "c0cbd4", { "7f98a3", "8fa7b0", "a2b8bf" }, 90, 16, 4, 11)
hills("lereng_bukit2", 150, 15, "607f86", "7a979b", "a9b9c2", { "466b69", "55797a", "6c9089" }, 90, 22, 6, 23)
hills("lereng_bukit3", 170, 12, "3b5c55", "506f66", "8fa3a8", { "2c4a45", "3a5c55", "4e7468" }, 60, 24, 9, 37)

-- The mountain, 640 wide so it can repeat: lit from the left, a heightfield of spurs and
-- gullies shaded face by face, crags of bare rock above and forest below laid crown by crown,
-- cloud lying in the folds.
do
  reseed(5)
  local W, H = 640, 240
  local K = canvas(W, H)
  local function ridged(x, y, wx, sx, sy, s) return 1 - math.abs(2 * fbm(x / W * wx, y / sy, wx, s) - 1) end
  local function peak(x)
    local d = x - 320
    local y = 146 - math.max(0, 118 - math.abs(d) * (d < 0 and .64 or .55))
    y = y + (fbm(x / W * 28, 3, 28, 41) - .5) * 16 * math.min(1, math.abs(d) / 70) + math.sin(x * .09) * 1.2
    local a = x / W * TAU
    return math.min(y, 150 + math.sin(a * 2 + 1) * 8 + math.sin(a * 3) * 5)
  end
  local top = {}
  for x = 0, W - 1 do top[x] = math.floor(peak(x)) end
  local function field(x, y)
    local d = y - top[x % W]
    return d * .3 + ridged(x, y, 22, 1, 30, 91) * 15 + ridged(x, y, 52, 1, 13, 95) * 5 + ridged(x, y, 110, 1, 7, 97) * 1.6
  end
  local TONES = { "35383f", "464a53", "585c67", "6d7280", "858b99", "a0a6b2", "bcc2cc" }
  local FOREST = { "2a423f", "36534d", "446a5d", "578170", "6f9a85" }
  local ROCK = { "3f4552", "565d6c", "6f7787", "8a92a1", "a8aeba" }
  for x = 0, W - 1 do
    for y = top[x], H - 1 do
      local d = y - top[x]
      local gx = field(x + 1, y) - field(x - 1, y)
      local gy = field(x, y + 1) - field(x, y - 1)
      local lit = math.max(0, math.min(1, .5 - gx * .19 + gy * .1))
      local near = math.max(0, 1 - math.abs(x - 320) / 230)
      local t = .3 + lit * .5 + (x < 320 and .1 or -.1) * near - d * .0016
      local c = ramp(TONES, t, x, y)
      -- bare rock on the steep upper faces, with vertical striations
      local steep = math.abs(gx) + math.abs(gy) * .5
      if steep > 1.9 and fbm(x / W * 60, y / 5, 60, 111) > .4 then
        c = ramp(ROCK, lit * .85 + .1 + (x % 3 == 0 and .12 or 0) - (y % 5 == 0 and .1 or 0), x, y)
      end
      -- forest: crowns in 3x3 cells, thicker and darker the lower it lies
      local cover = fbm(x / W * 30, y / 9, 30, 121) * .9 + (d - 34) / 95
      if d > 14 and cover > .56 then
        local cx, cy = x // 3, y // 3
        local cell = hash2(cx % (W // 3), cy, 7)
        local f = .18 + lit * .72 + (cell - .5) * .5 - d * .0012
        local lx, ly = x % 3, y % 3
        if lx == 0 and ly == 0 then f = f + .22 elseif lx == 2 or ly == 2 then f = f - .16 end
        c = ramp(FOREST, f, x, y)
      end
      -- cloud lying in the folds
      local fold = fbm(x / W * 14, y / 7, 14, 131) * (1 - d / 150)
      if d > 18 and fold > .56 then c = mix(c, "c8d2dc", math.min(.8, (fold - .56) * 4.5)) end
      local fade = math.max(0, (d - 78) / 110)
      c = mix(c, "b7c3ce", math.min(.88, fade))
      if y == top[x] then c = "a8b8c8" elseif y == top[x] + 1 then c = mix(c, "a8b8c8", .4) end
      K.px(x, y, c)
    end
  end
  -- conifers fringing the forest edge so the skyline is not a smooth curve
  for _ = 1, 160 do
    local x = rnd(W)
    local y = top[x] + 30 + rnd(70)
    local h = 5 + rnd(7)
    for i = 0, h do
      local half = i // 3
      K.rect(x - half, y - h + i, half * 2 + 1, 1, FOREST[1 + (i + x) % 2])
      K.px(x - half, y - h + i, FOREST[4])
    end
  end
  save("lereng_gunung", K)
end

-- The ground strip, tileable 256 wide: grass bank behind, the path in front of it, wet and
-- pocked, with ruts and stones; the feet stand on row 25.
do
  reseed(9)
  local K = canvas(256, 72)
  for x = 0, 255 do
    local a = x / 256 * TAU
    local edge = 18 + math.sin(a * 2 + .5) * 2 + math.sin(a * 5) * 1.2 + math.sin(a * 9) * .7
    for y = 0, 71 do
      local c
      if y < edge - 5 then
        c = "00000000"
      elseif y < edge + 3 then
        -- the grassy bank, held down by wet
        c = ramp({ "1f3a2f", "2b4d3d", "3b6150", "4d7861" }, (y - edge + 6) / 10 + math.sin(x * .8) * .15, x, y)
      else
        local d = y - edge
        c = ramp({ MUD[1], MUD[2], MUD[3], MUD[4], MUD[3], MUD[2] }, .35 + math.sin(a * 4 + d * .08) * .1 + math.sin(a * 11 - d * .2) * .06 + d * .003, x, y)
        -- deep prints and ruts, broken into pieces, with wet light lying in them
        local patch = fbm(x / 256 * 6, y / 9, 6, 81)
        if patch > .62 then c = ramp({ MUD[1], MUD[2], MUD[3] }, (patch - .62) * 5, x, y) end
        local rut = math.sin(a * 5 + y * .35) * .5 + math.sin(a * 13 - y * .11)
        if patch > .54 and rut > 1.0 then c = rut > 1.25 and WET[2] or MUD[1] end
      end
      if c ~= "00000000" then K.px(x, y, c) end
    end
  end
  -- grass fringe over the bank
  for x = 0, 255 do
    local a = x / 256 * TAU
    local edge = 18 + math.sin(a * 2 + .5) * 2 + math.sin(a * 5) * 1.2 + math.sin(a * 9) * .7
    if rnd(3) > 0 then
      local len = 3 + rnd(6)
      for i = 0, len do K.px(x, math.floor(edge) - i, i > len - 2 and "7fa573" or pick({ "2b4d3d", "3b6150", "4d7861" })) end
    end
  end
  -- stones and pebbles pressed in, dark mud around them
  for _ = 1, 26 do
    local x, y = rnd(256), 30 + rnd(40)
    local r = 1 + rnd(3)
    K.oval(x, y + 1, r + 1, r * .6 + .7, MUD[1]); K.oval(x, y, r, r * .6, pick({ STONE[3], STONE[4], STONE[2] }))
    K.px(x - 1, y - 1, STONE[6])
  end
  -- the dark of the front edge, and the glint of water in the footprints
  for x = 0, 255 do for y = 62, 71 do K.px(x, y, MUD[1], (y - 61) / 14) end end
  for _ = 1, 12 do
    local x, y = rnd(246), 28 + rnd(36)
    K.rect(x, y, 4 + rnd(5), 1, WET[3], .75); K.rect(x + 1, y + 1, 3 + rnd(3), 1, WET[2], .6)
  end
  save("lereng_tanah", K)
end

---------------------------------------------------------------- the things on the slope

local items = {}
local function item(name, w, h, draw, scale) items[#items + 1] = { name, w, h, draw, scale } end

local function tone(set, t) return set[math.max(1, math.min(#set, math.floor(t + 0.5)))] end

-- A boulder: faceted planes, cracks between them, wet along the top, moss hanging off it.
local function rock(K, w, h, facets, mossy)
  local rx, ry = (w - 2) / 2, h - 3
  local cx, base = w / 2, h - 1
  local seeds = {}
  for k = 1, facets do seeds[k] = { cx - rx + rnd(math.floor(rx * 2)), base - rnd(math.floor(ry)), (rnd(100) - 50) / 90, (rnd(100) - 50) / 120 } end
  local function inside(x, y)
    local u, v = (x - cx) / rx, (y - base) / ry
    return v <= 0 and math.abs(u) ^ 2.7 + math.abs(v) ^ 2.7 <= 1 + .08 * math.sin(x * .55) + .05 * math.sin(x * 1.7)
  end
  for y = 0, base do for x = 0, w - 1 do
    if inside(x, y) then
      local u, v = (x - cx) / rx, (y - base) / ry
      local d1, d2, cell = 1e9, 1e9, nil
      for _, s in ipairs(seeds) do
        local d = (x - s[1]) ^ 2 + ((y - s[2]) * 1.5) ^ 2
        if d < d1 then d2 = d1; d1 = d; cell = s elseif d < d2 then d2 = d end
      end
      local l = -v * .7 - u * .16 + cell[3] * .4 + cell[4]
      local c = ramp(STONE, l + .18, x, y)
      if math.sqrt(d2) - math.sqrt(d1) < .9 and rnd(5) > 0 then c = STONE[1] end
      if not inside(x + 1, y - 1) and v < -.25 then c = STONE[6] end
      if not inside(x, y + 1) or not inside(x - 1, y) and u < 0 then c = INK end
      if rnd(11) == 0 then c = ramp(STONE, l + .05 + (rnd(100) - 50) / 160, x, y) end
      if v < -.6 and u < .2 and rnd(6) == 0 then c = STONE[6] end
      K.px(x, y, c)
    end
  end end
  if mossy then
    for x = 0, w - 1 do
      local depth = 0
      while depth < 14 and inside(x, 0 + (function() local y = 0; while y < base and not inside(x, y) do y = y + 1 end; return y end)() + depth) do depth = depth + 1 end
      local top = 0
      while top < base and not inside(x, top) do top = top + 1 end
      local reach = 3 + 4 * math.sin(x * .27 + w) + 2.5 * math.sin(x * .71) + (w > 70 and 2 or 0)
      for d = 0, math.floor(reach) do
        if inside(x, top + d) and (x * 7 + d) % 9 ~= 0 then K.px(x, top + d, d == 0 and MOSS[5] or ramp({ MOSS[4], MOSS[3], MOSS[2] }, d / (reach + 1), x, top + d)) end
      end
    end
  end
  for i = 0, w - 1 do K.px(i, base + 1, INK, .55) end
end

local function sheet_tuft(K, w, h, n, tall, spread, set, lift)
  local D = brushes(K, rnd)
  D.rumput(w // 2, h - 1, n, tall, spread, set)
  -- drops of rain catching the grey light on the tips
  for _ = 1, n // 3 + 1 do K.px(w // 2 + rnd(spread * 2 + 1) - spread, h - 1 - rnd(math.floor(tall)), "d6e0e7") end
end

-- layered pine boughs, dark, lit a little on the left
local function pine(K, w, h)
  local cx = w // 2
  K.rect(cx - 1, h - 12, 3, 12, BARK[2]); K.px(cx - 1, h - 6, BARK[4])
  local tiers = math.max(4, h // 18)
  for t = 0, tiers - 1 do
    local top = 2 + t * ((h - 16) // tiers)
    local reach = (w // 2 - 2) * (.3 + .7 * (t + 1) / tiers)
    local depth = (h - 16) // tiers + 8
    for i = 0, depth do
      local half = math.floor(reach * (i / depth) ^ .85 + .5)
      for x = -half, half do
        local u = x / math.max(1, half)
        local c = ramp({ GREEN[1], GREEN[2], GREEN[3], GREEN[4], GREEN[5] }, .32 - u * .26 - i / depth * .1 + rnd(100) / 600, cx + x, top + i)
        if i > depth - 3 and (x + i) % 3 == 0 then c = GREEN[1] end
        if not (math.abs(x) >= half - 1 and rnd(3) == 0) then K.px(cx + x, top + i, c) end
      end
    end
  end
end

item("pohon_besar", 220, 236, function(K)
  local D = brushes(K, rnd)
  local base = 235
  -- trunk: leaning, plated with bark, flaring into roots
  for y = 96, base do
    local t = (y - 96) / (base - 96)
    local cx = 66 + 10 * math.sin(t * 2.2 + .4) - (1 - t) * 8
    local half = 11 + t ^ 2.4 * 17 + math.max(0, y - 214) * .7
    for x = math.floor(cx - half), math.floor(cx + half) do
      local u = (x - cx) / half
      local plate = math.sin(x * .8 + 2.7 * math.sin(y * .05 + x * .07))
      local c = ramp({ BARK[1], BARK[2], BARK[3], BARK[4], BARK[5], "a08c80" }, .2 + (u + 1) * .3 + plate * .15 + (1 - t) * .05, x, y)
      if plate < -.85 then c = INK end
      if u < -.15 and math.sin(y * .13 + x * .35) + math.sin(y * .043 + x * .08) > 1.05 then c = ramp({ MOSS[1], MOSS[2], MOSS[3], MOSS[4] }, (u + 1.2) * .8, x, y) end
      K.px(x, y, c)
    end
  end
  for _, knot in ipairs({ { 62, 150, 3, 5 }, { 74, 188, 2, 4 }, { 58, 120, 2, 3 } }) do
    K.oval(knot[1], knot[2], knot[3] + 1, knot[4] + 1, BARK[5]); K.oval(knot[1], knot[2], knot[3], knot[4], INK)
  end
  D.akar(66, base, 22, BARK)
  D.dahan(70, 132, 160, 88, 9, 4, -10, BARK); D.dahan(60, 118, 20, 76, 8, 3, 6, BARK); D.dahan(72, 108, 110, 40, 8, 3, -4, BARK)
  D.dahan(122, 98, 196, 108, 3, 1.4, -6, BARK)
  D.tajuk({ { 44, 62, 36, 28 }, { 96, 36, 38, 28 }, { 146, 52, 40, 29 }, { 188, 82, 30, 22 }, { 66, 96, 32, 20 }, { 120, 82, 38, 22 }, { 22, 102, 24, 17 },
    { 168, 110, 26, 16 }, { 100, 12, 26, 12 } }, GREEN, -.5)
  for _, v in ipairs({ { 150, 104, 20 }, { 70, 112, 26 }, { 112, 100, 18 }, { 184, 100, 14 } }) do
    for i = 0, v[3] do
      local x = v[1] + math.floor(1.6 * math.sin(i * .2 + v[1]))
      K.px(x, v[2] + i, GREEN[2]); if i % 4 == 2 then K.px(x + 1, v[2] + i, GREEN[5]); K.px(x - 1, v[2] + i + 1, GREEN[4]) end
    end
  end
end)

item("pohon_mati", 140, 196, function(K)
  local D = brushes(K, rnd)
  local base = 195
  local function limb(x, y, ang, len, r, depth)
    local x2, y2 = x + math.cos(ang) * len, y - math.sin(ang) * len
    D.dahan(x, y, x2, y2, r, math.max(.6, r * .62), (rnd(9) - 4), BARK)
    if depth > 0 then
      limb(x2, y2, ang + (rnd(60) - 20) / 100, len * (.7 + rnd(20) / 100), r * .66, depth - 1)
      limb(x2, y2, ang - (rnd(60) - 15) / 100, len * (.62 + rnd(20) / 100), r * .58, depth - 1)
    end
  end
  for y = 90, base do
    local t = (y - 90) / (base - 90)
    local cx, half = 62 + 7 * math.sin(t * 3), 5 + t ^ 2.2 * 9
    for x = math.floor(cx - half), math.floor(cx + half) do
      local u = (x - cx) / half
      local c = ramp({ BARK[1], BARK[2], BARK[3], BARK[4], BARK[5] }, .2 + (u + 1) * .33 + math.sin(y * .6 + x) * .08, x, y)
      if (x * 5 + y) % 11 == 0 then c = INK end
      K.px(x, y, c)
    end
  end
  D.akar(62, base, 10, BARK)
  limb(62, 96, 1.95, 52, 4.6, 4); limb(64, 104, 1.1, 58, 4.2, 4); limb(62, 90, 1.5, 54, 3.8, 4); limb(60, 128, 2.55, 36, 3, 3); limb(66, 140, .6, 40, 3, 3)
  for _ = 1, 30 do
    local x, y = 54 + rnd(18), 100 + rnd(90)
    if K.get(x, y) then K.px(x, y, pick({ MOSS[2], MOSS[3], "9ab092" })) end
  end
end)

item("pohon_pinus_a", 58, 156, function(K) pine(K, 58, 156) end)
item("pohon_pinus_b", 46, 124, function(K) pine(K, 46, 124) end)
item("pohon_pinus_c", 38, 100, function(K) pine(K, 38, 100) end)

item("pohon_sedang", 124, 156, function(K)
  local D = brushes(K, rnd)
  local base = 155
  for y = 84, base do
    local t = (y - 84) / (base - 84)
    local cx, half = 62 + 5 * math.sin(t * 2.4), 5 + t ^ 2.4 * 9
    for x = math.floor(cx - half), math.floor(cx + half) do
      K.px(x, y, ramp(BARK, .15 + (x - cx + half) / (half * 2) * .7 + math.sin(y * .5 + x) * .08, x, y))
    end
  end
  D.akar(62, base, 8, BARK)
  D.dahan(62, 96, 96, 62, 4, 2, 4, BARK); D.dahan(62, 100, 30, 66, 4, 2, -4, BARK)
  D.tajuk({ { 34, 62, 26, 20 }, { 62, 38, 30, 22 }, { 92, 60, 28, 20 }, { 62, 70, 30, 17 } }, GREEN, -.4)
end)

item("pohon_muda", 66, 98, function(K)
  local D = brushes(K, rnd)
  K.rect(31, 48, 4, 50, BARK[3]); K.rect(31, 48, 1, 50, BARK[5]); K.rect(34, 48, 1, 50, BARK[1])
  D.dahan(33, 70, 50, 52, 2, 1, 2, BARK); D.dahan(33, 64, 16, 48, 2, 1, -2, BARK)
  D.tajuk({ { 33, 34, 24, 18 }, { 14, 46, 12, 9 }, { 52, 48, 12, 9 } }, GREEN, -.2)
end)

local ROCKS = { { "batu_a", 92, 56, 11, true }, { "batu_b", 70, 44, 8, true }, { "batu_c", 54, 34, 6, true }, { "batu_d", 124, 72, 15, true },
  { "batu_e", 40, 26, 5, false }, { "batu_f", 82, 48, 9, true }, { "batu_besar", 156, 100, 20, true } }
for _, r in ipairs(ROCKS) do item(r[1], r[2], r[3], function(K) rock(K, r[2], r[3], r[4], r[5]) end) end

item("batang_tumbang", 140, 38, function(K)
  local base = 37
  for x = 8, 139 do
    local top = 8 + math.floor(2 * math.sin(x * .09) + (x < 20 and (20 - x) * .3 or 0))
    for y = top, base do
      local u = (y - top) / (base - top)
      local c = ramp({ BARK[5], BARK[4], BARK[3], BARK[2], BARK[1] }, u * .95 + math.sin(x * .7 + y * .2) * .07, x, y)
      if (x * 3 + y * 2) % 17 == 0 then c = INK end
      if y < top + 4 and math.sin(x * .21 + 1) + math.sin(x * .6) > .5 then c = ramp({ MOSS[3], MOSS[4], MOSS[5] }, (y - top) / 4, x, y) end
      K.px(x, y, c)
    end
  end
  -- the broken end: rings and splinters
  for r = 5, 1, -1 do K.oval(9, 22, r * .9 + 1, r * 2.9 + 1, r % 2 == 0 and BARK[4] or BARK[5]) end
  K.oval(9, 22, 1, 2, BARK[2])
  for i = 0, 5 do K.px(4 + i % 3, 5 + i * 5, INK) end
  -- bracket fungus and a fern
  for _, f in ipairs({ { 70, 22 }, { 80, 26 }, { 98, 20 } }) do
    K.oval(f[1], f[2], 6, 2, "c9b79b"); K.oval(f[1], f[2], 6, 1, "e0d2b8"); K.px(f[1] - 5, f[2] + 1, "7e6b55")
  end
  local D = brushes(K, rnd)
  D.lembar(122, 14, 10, 2, { -.9, -.3, .3, .9 }, MOSS)
end)

item("tunggul", 38, 30, function(K)
  local base = 29
  for y = 8, base do
    local half = 11 + (y - 8) * .16
    for x = math.floor(19 - half), math.floor(19 + half) do
      local u = (x - 19) / half
      K.px(x, y, ramp({ BARK[5], BARK[4], BARK[3], BARK[2], BARK[1] }, (u + 1) * .5 + math.sin(y * .7 + x) * .06, x, y))
    end
  end
  K.oval(19, 8, 11, 4, BARK[2]); K.oval(19, 8, 10, 3, BARK[4])
  K.oval(19, 8, 6, 2, BARK[5]); K.oval(19, 8, 3, 1, BARK[3]); K.oval(19, 8, 1, 0.5, BARK[2])
  for x = 9, 21 do K.px(x, 6, MOSS[4]) end
  local D = brushes(K, rnd)
  D.akar(19, base, 11, BARK)
end)

item("semak_a", 60, 38, function(K)
  local D = brushes(K, rnd)
  D.tajuk({ { 18, 24, 15, 11 }, { 32, 20, 18, 14 }, { 46, 26, 13, 10 } }, GREEN, -.3)
  for _ = 1, 9 do local x, y = 10 + rnd(40), 12 + rnd(22); K.px(x, y, "b9a5d6"); K.px(x + 1, y, "8e79b8"); K.px(x, y - 1, "d9ccef") end
end)
item("semak_b", 46, 30, function(K)
  local D = brushes(K, rnd)
  D.tajuk({ { 14, 18, 12, 9 }, { 28, 16, 14, 11 } }, GREEN, -.5)
  for _ = 1, 5 do local x, y = 8 + rnd(30), 8 + rnd(16); K.px(x, y, "e6e0ea"); K.px(x, y - 1, "f6f3f7") end
end)

item("pakis_a", 54, 36, function(K)
  local D = brushes(K, rnd)
  D.lembar(27, 35, 24, 3, { -1.15, -.75, -.35, .3, .7, 1.1 }, GREEN)
end)
item("pakis_b", 40, 28, function(K)
  local D = brushes(K, rnd)
  D.lembar(20, 27, 18, 2.4, { -1.0, -.45, .15, .6, 1.1 }, MOSS)
end)

local function tuft(name, w, h, n, tall, spread, set)
  item(name, w, h, function(K) sheet_tuft(K, w, h, n, tall, spread, set) end)
end
tuft("rumput_a", 36, 34, 26, 32, 10, GREEN); tuft("rumput_b", 48, 50, 34, 46, 14, GREEN); tuft("rumput_c", 30, 24, 18, 20, 9, MOSS)
tuft("rumput_d", 60, 62, 46, 58, 18, GREEN); tuft("rumput_e", 40, 38, 24, 34, 12, MOSS)

local function flowers(name, w, h, petal, lit)
  item(name, w, h, function(K)
    local D = brushes(K, rnd)
    D.rumput(w // 2, h - 1, 6, h - 7, 6, GREEN)
    for _ = 1, 4 do
      local x, y = 4 + rnd(w - 8), 3 + rnd(h - 12)
      K.line(x, y + 2, x + rnd(3) - 1, h - 3, GREEN[4])
      for _, d in ipairs({ { 0, -1 }, { -1, 0 }, { 1, 0 }, { 0, 1 } }) do K.px(x + d[1], y + d[2], petal) end
      K.px(x, y, lit)
    end
  end)
end
flowers("bunga_ungu", 26, 24, "a88fd0", "efe6ff"); flowers("bunga_putih", 22, 20, "e8e4ee", "f2c94c"); flowers("bunga_kuning", 22, 20, "e6c84e", "fff3b0")

item("jamur", 24, 18, function(K)
  for _, m in ipairs({ { 5, 15, 4 }, { 12, 16, 3 }, { 18, 15, 3 } }) do
    K.rect(m[1], m[2] - 4, 2, 5, "d8d0c0"); K.px(m[1], m[2], "9c9080")
    for i = 0, m[3] do K.rect(m[1] - i, m[2] - 4 - m[3] + i, i * 2 + 2, 1, i == 0 and "e8c9a0" or "b98a5e") end
    K.px(m[1], m[2] - 4 - m[3] + 1, "f0e0c8")
  end
end)

-- Puddles: a rim of mud, then the grey sky with the dark of the trees laid across it.
local function puddle(name, w, h)
  item(name, w, h, function(K)
    local cx, cy = (w - 1) / 2, (h - 1) / 2
    for y = 0, h - 1 do for x = 0, w - 1 do
      local u, v = (x - cx) / (w / 2 - .3), (y - cy) / (h / 2 - .3)
      local d = u * u + v * v + math.sin(x * .6 + name:byte(-1)) * .05
      if d < 1 then
        if d > .78 then K.px(x, y, MUD[d > .9 and 1 or 2])
        else
          local streak = math.sin(x * .5 + y * 2.2 + 1) + math.sin(x * .13 - y * .9)
          local c = ramp(WET, .62 - v * .3 + streak * .12 + (d < .3 and .12 or 0), x, y)
          if streak > 1.3 and v < .3 then c = "3f4d5e" end
          K.px(x, y, c)
        end
      end
    end end
  end)
end
puddle("genangan_a", 72, 11); puddle("genangan_b", 48, 8); puddle("genangan_c", 100, 13); puddle("genangan_d", 34, 7); puddle("genangan_e", 60, 9)

item("batu_injak", 64, 10, function(K)
  for _, s in ipairs({ { 8, 5, 8 }, { 24, 6, 7 }, { 40, 5, 9 }, { 55, 6, 6 } }) do
    K.oval(s[1], s[2] + 1, s[3] + 1, 3.4, MUD[1]); K.oval(s[1], s[2], s[3], 3, STONE[4]); K.oval(s[1] - 1, s[2] - 1, s[3] - 2, 1.7, STONE[5])
    K.px(s[1] - 3, s[2] - 2, "d6e0e7"); K.rect(s[1] - s[3] // 2, s[2] + 2, s[3], 1, STONE[2])
  end
end)

item("pagar_patah", 100, 48, function(K)
  local function post(x, top, lean)
    for y = top, 47 do
      local o = math.floor(lean * (47 - y) / 47 * 3)
      for i = 0, 5 do K.px(x + o + i, y, ramp(BARK, .15 + i / 5 * .8 + math.sin(y * .5) * .06, x + i, y)) end
      K.px(x + o - 1, y, INK); K.px(x + o + 6, y, INK)
    end
    K.rect(x + math.floor(lean * 3) - 1, top - 1, 8, 1, INK); K.rect(x + math.floor(lean * 3), top, 6, 1, BARK[5])
    for i = 0, 5 do K.px(x + math.floor(lean * 3) + i, top, MOSS[3 + i % 2]) end
  end
  post(6, 8, .6); post(46, 12, -.4); post(88, 6, 1.1)
  for _, r in ipairs({ { 10, 18, 44, 20 }, { 12, 30, 40, 31 } }) do
    for x = r[1], r[3] do
      local y = math.floor(r[2] + (r[4] - r[2]) * (x - r[1]) / (r[3] - r[1]))
      K.rect(x, y - 1, 1, 6, INK)
      for k = 0, 3 do K.px(x, y + k, BARK[5 - k]) end
    end
  end
  K.rect(48, 18, 18, 3, INK); K.rect(48, 19, 18, 1, BARK[4])
  for i = 0, 6 do K.px(56 + i, 22 + i, BARK[3]) end
  for x = 12, 40, 5 do K.px(x, 17, MOSS[3]) end
end)

item("akar_a", 76, 26, function(K)
  local D = brushes(K, rnd)
  for _, a in ipairs({ { 10, .4 }, { 30, -.2 }, { 52, .6 } }) do D.dahan(a[1], 25, a[1] + 14, 14 + rnd(6), 4, 1.5, a[2] * 8, BARK) end
  for x = 4, 70 do K.px(x, 25, INK, .5) end
end)

-- Hanging over the camera, near and dark: the crown of a tree we are standing under.
item("tajuk_dekat", 280, 120, function(K)
  local D = brushes(K, rnd)
  D.dahan(0, 14, 120, 40, 9, 3, 12, BARK)
  D.tajuk({ { 24, 26, 44, 30 }, { 80, 22, 40, 28 }, { 136, 30, 42, 30 }, { 190, 20, 44, 28 }, { 248, 28, 40, 30 }, { 60, 56, 30, 20 }, { 120, 64, 34, 22 }, { 212, 62, 32, 22 } }, GREEN, -1.4)
  for _, v in ipairs({ { 54, 70, 30 }, { 160, 80, 26 }, { 232, 78, 22 }, { 100, 78, 18 } }) do
    for i = 0, v[3] do K.px(v[1] + math.floor(1.8 * math.sin(i * .2 + v[1])), v[2] + i, GREEN[2]); if i % 5 == 2 then K.px(v[1] + 1, v[2] + i, GREEN[4]) end end
  end
end)

item("ranting_dekat", 190, 84, function(K)
  local D = brushes(K, rnd)
  local function limb(x, y, ang, len, r, depth)
    local x2, y2 = x + math.cos(ang) * len, y + math.sin(ang) * len
    D.dahan(x, y, x2, y2, r, math.max(.6, r * .6), rnd(7) - 3, BARK)
    if depth > 0 then limb(x2, y2, ang + (rnd(50) - 10) / 100, len * .72, r * .62, depth - 1); limb(x2, y2, ang - (rnd(50) - 10) / 100, len * .66, r * .55, depth - 1) end
  end
  limb(0, 6, .25, 70, 6, 4); limb(60, 20, .7, 44, 3, 3)
end)

-- Gives foliage its definition: light along upper-left edges, dark under the lobes, ragged
-- outlines with single leaves, and a grain of lighter and darker leaves inside.
local function hexof(c) return string.format("%02x%02x%02x", math.floor(c[1]), math.floor(c[2]), math.floor(c[3])) end
local function isleaf(c) return c and c[2] > c[1] + 7 and (c[4] or 255) > 200 end
local LEAF_HI = { "5f8f72", "7fa88a", "a2c7a6" }
local function refine(K, w, h)
  local edits = {}
  for y = 0, h - 1 do for x = 0, w - 1 do
    local c = K.get(x, y)
    if isleaf(c) then
      local up, left, down, right = K.get(x, y - 1), K.get(x - 1, y), K.get(x, y + 1), K.get(x + 1, y)
      local r = rnd(100)
      if not up then edits[#edits + 1] = { x, y, r < 70 and LEAF_HI[2 + (r < 18 and 1 or 0)] or LEAF_HI[1] }
      elseif not left and r < 55 then edits[#edits + 1] = { x, y, LEAF_HI[1] }
      elseif not down then edits[#edits + 1] = { x, y, r < 60 and "0d1a1f" or "142a2b" }
      elseif r < 9 then edits[#edits + 1] = { x, y, LEAF_HI[1 + rnd(2)] }
      elseif r < 20 then edits[#edits + 1] = { x, y, "10201f" }
      end
      -- single leaves breaking the outline
      if not up and rnd(9) == 0 then edits[#edits + 1] = { x + rnd(3) - 1, y - 1, LEAF_HI[1 + rnd(2)] } end
      if not right and rnd(14) == 0 then edits[#edits + 1] = { x + 1, y + rnd(2), "1f3b34" } end
    end
  end end
  for _, e in ipairs(edits) do if e[1] >= 0 and e[2] >= 0 and e[1] < w and e[2] < h then K.px(e[1], e[2], e[3]) end end
end
-- Bark gets cracks that run the length of the trunk, lit on one side.
local function bark(K, cx, y0, y1, half_of, n)
  for _ = 1, n do
    local x0 = rnd(1000) / 1000 * 2 - 1
    local x = x0
    for y = y0, y1 do
      local half = half_of(y)
      x = x + (rnd(3) - 1) * .035
      local px = math.floor(cx + x * half * .9)
      if K.get(px, y) and not isleaf(K.get(px, y)) and rnd(10) < 8 then
        K.px(px, y, "1c171d"); if rnd(3) == 0 then K.px(px + 1, y, "85706a") end
      end
    end
  end
end
local function keep_in(lobes, w) for _, l in ipairs(lobes) do l[1] = math.max(l[3] + 9, math.min(w - l[3] - 9, l[1])) end return lobes end
local function vines(K, spots)
  for _, v in ipairs(spots) do
    local len = v[3]
    for i = 0, len do
      local x = v[1] + math.floor(1.7 * math.sin(i * .21 + v[1]))
      K.px(x, v[2] + i, i % 7 == 6 and "7fa573" or (i % 2 == 0 and "2b4a35" or "3e6544"))
      if i % 5 == 3 then K.px(x + 1, v[2] + i, "58845a"); K.px(x - 1, v[2] + i + 1, "3e6544") end
    end
  end
end

item("pohon_rindang", 300, 252, function(K)
  local D = brushes(K, rnd)
  local base = 251
  local function half_of(y) local t = (y - 118) / (base - 118); return 13 + t ^ 2.3 * 22 + math.max(0, y - 228) * .9 end
  local function centre(y) local t = (y - 118) / (base - 118); return 128 + 12 * math.sin(t * 2.0 + .3) - (1 - t) * 10 end
  for y = 118, base do
    local cx, half = centre(y), half_of(y)
    for x = math.floor(cx - half), math.floor(cx + half) do
      local u = (x - cx) / half
      local plate = math.sin(x * .7 + 3 * math.sin(y * .045 + x * .06))
      local c = ramp({ BARK[1], BARK[2], BARK[3], BARK[4], BARK[5], "a69486" }, .16 + (u + 1) * .31 + plate * .13, x, y)
      if u < -.1 and math.sin(y * .12 + x * .3) + math.sin(y * .04 + x * .07) > .9 then c = ramp({ MOSS[1], MOSS[2], MOSS[3], MOSS[4] }, (u + 1.2) * .8, x, y) end
      K.px(x, y, c)
    end
  end
  bark(K, 128, 120, base, half_of, 16)
  for _, kn in ipairs({ { 122, 170, 4, 7 }, { 140, 206, 3, 5 }, { 118, 140, 2, 4 } }) do K.oval(kn[1], kn[2], kn[3] + 1, kn[4] + 1, BARK[5]); K.oval(kn[1], kn[2], kn[3], kn[4], INK) end
  D.akar(128, base, 34, BARK)
  D.dahan(134, 150, 238, 100, 12, 5, -12, BARK); D.dahan(120, 140, 44, 90, 11, 4, 8, BARK); D.dahan(130, 124, 196, 48, 10, 4, -6, BARK)
  D.dahan(126, 122, 96, 30, 9, 3, 4, BARK); D.dahan(236, 102, 290, 120, 4, 1.4, -8, BARK); D.dahan(46, 92, 4, 108, 4, 1.4, 6, BARK)
  local lobes = { { 70, 56, 44, 34 }, { 128, 30, 48, 34 }, { 190, 48, 48, 36 }, { 250, 88, 38, 28 }, { 96, 96, 40, 26 }, { 164, 88, 44, 28 },
    { 36, 104, 32, 22 }, { 222, 118, 32, 20 }, { 140, 62, 36, 24 }, { 60, 78, 30, 20 }, { 210, 76, 28, 20 }, { 104, 12, 30, 14 }, { 176, 18, 30, 15 } }
  keep_in(lobes, 300)
  D.tajuk(lobes, GREEN, -.5)
  for _, l in ipairs(lobes) do D.gumpal(l[1] + rnd(9) - 4, l[2] + l[4] * .6, l[3] * .45, l[4] * .35, -.3, GREEN) end
  vines(K, { { 70, 112, 34 }, { 152, 106, 42 }, { 100, 120, 24 }, { 224, 128, 30 }, { 40, 122, 22 }, { 190, 96, 36 }, { 258, 110, 24 } })
  refine(K, 300, 252)
end)

item("pohon_gundul", 210, 244, function(K)
  local D = brushes(K, rnd)
  local base = 243
  local function half_of(y) local t = (y - 80) / (base - 80); return 8 + t ^ 2.2 * 17 end
  local function centre(y) local t = (y - 80) / (base - 80); return 96 + 9 * math.sin(t * 2.6) end
  for y = 80, base do
    local cx, half = centre(y), half_of(y)
    for x = math.floor(cx - half), math.floor(cx + half) do
      local u = (x - cx) / half
      local c = ramp({ BARK[1], BARK[2], BARK[3], BARK[4], BARK[5], "9c8a7e" }, .14 + (u + 1) * .33 + math.sin(y * .5 + x * .9) * .07, x, y)
      K.px(x, y, c)
    end
  end
  bark(K, 96, 82, base, half_of, 14)
  K.oval(92, 176, 5, 9, BARK[1]); K.oval(92, 177, 4, 8, "0c0a0e"); K.px(89, 170, BARK[5])   -- a hollow
  D.akar(96, base, 20, BARK)
  local function limb(x, y, ang, len, r, depth)
    local x2, y2 = x + math.cos(ang) * len, y - math.sin(ang) * len
    D.dahan(x, y, x2, y2, r, math.max(.5, r * .62), rnd(11) - 5, BARK)
    if depth > 0 then
      limb(x2, y2, ang + (rnd(70) - 20) / 100, len * (.72 + rnd(18) / 100), r * .68, depth - 1)
      limb(x2, y2, ang - (rnd(70) - 20) / 100, len * (.64 + rnd(18) / 100), r * .6, depth - 1)
      if depth > 2 and rnd(3) == 0 then limb(x2, y2, ang + (rnd(40) - 20) / 100, len * .5, r * .45, depth - 2) end
    end
  end
  limb(96, 100, 2.0, 62, 6.2, 5); limb(98, 112, 1.1, 66, 5.8, 5); limb(96, 90, 1.55, 60, 5, 5)
  limb(92, 150, 2.7, 46, 4, 4); limb(102, 160, .5, 52, 4, 4)
  for _ = 1, 50 do
    local x, y = 80 + rnd(32), 100 + rnd(140)
    local c = K.get(x, y)
    if c and not isleaf(c) then K.px(x, y, pick({ MOSS[2], MOSS[3], "9ab092" })) end
  end
  -- a few leaves that will not let go
  for _ = 1, 14 do local x, y = 20 + rnd(170), 6 + rnd(90); if K.get(x, y) then K.px(x, y + 1, "6b5b2f"); K.px(x + 1, y, "8a7a3e") end end
end)

item("batang_depan", 150, 380, function(K)
  local D = brushes(K, rnd)
  local base = 379
  local function half_of(y) return 34 + (y / base) ^ 3 * 16 end
  for y = 0, base do
    local cx, half = 76 + 6 * math.sin(y * .02), half_of(y)
    for x = math.floor(cx - half), math.floor(cx + half) do
      local u = (x - cx) / half
      local plate = math.sin(x * .55 + 3 * math.sin(y * .05 + x * .05))
      local c = ramp({ "0d0b10", "1c171d", "30262b", "483a3a", "65534d" }, .08 + (u + 1) * .3 + plate * .12, x, y)
      if u < -.3 and math.sin(y * .1 + x * .25) + math.sin(y * .03 + x * .06) > .8 then c = ramp({ MOSS[1], MOSS[2], MOSS[3] }, (u + 1.2), x, y) end
      K.px(x, y, c)
    end
  end
  bark(K, 76, 0, base, half_of, 22)
  D.akar(76, base, 50, BARK)
  vines(K, { { 50, 0, 170 }, { 100, 120, 150 }, { 70, 60, 120 }, { 118, 200, 100 } })
  refine(K, 150, 380)
end)

-- Crows, after the picture the project was given: a raven in profile, heavy-billed, black with a blue sheen on the shoulder.
local CR = { "0a0a10", "15161e", "23263a", "3a4260", "6a78a0", "aab6d6", "e6ecfa" }
-- Fills the union of capsules (x0,y0,x1,y1,r0,r1) and shades it: sheen along the top edge,
-- deep black along the belly.
local function shape(K, parts, base)
  local mask = {}
  local function key(x, y) return y * 100 + x end
  for _, p in ipairs(parts) do
    for y = 0, 40 do for x = 0, 60 do
      local vx, vy = p[3] - p[1], p[4] - p[2]
      local len2 = vx * vx + vy * vy
      local t = len2 > 0 and math.max(0, math.min(1, ((x - p[1]) * vx + (y - p[2]) * vy) / len2)) or 0
      local px, py = p[1] + vx * t, p[2] + vy * t
      local r = p[5] + (p[6] - p[5]) * t
      if (x - px) ^ 2 + (y - py) ^ 2 <= r * r then mask[key(x, y)] = true end
    end end
  end
  for y = 0, 40 do for x = 0, 60 do
    if mask[key(x, y)] then
      local up, down, left, right = mask[key(x, y - 1)], mask[key(x, y + 1)], mask[key(x - 1, y)], mask[key(x + 1, y)]
      local c = ramp(CR, base - (y % 3 == 0 and .02 or 0) + (rnd(100) - 50) / 700 - y * .004, x, y)
      if not up then c = CR[4] elseif not left then c = CR[3] end
      if not down or not right then c = CR[1] end
      K.px(x, y, c)
    end
  end end
end
item("gagak_hinggap", 32, 28, nil, .7)
items[#items][4] = (function(K)
  shape(K, { { 5, 23, 12, 18, 1.6, 3.2 }, { 12, 18, 20, 12, 6.2, 5.8 }, { 20, 12, 23, 8, 5, 3.6 }, { 24, 6, 24, 6, 3.9, 3.9 } }, .16)
  -- sheen on the shoulder, as in the picture
  K.oval(15, 11, 4, 2.2, CR[4]); K.oval(14, 10.5, 2.6, 1.2, CR[5]); K.px(13, 10, CR[7]); K.px(14, 10, CR[6]); K.px(16, 11, CR[5])
  K.line(13, 12, 6, 21, CR[1]); K.line(14, 13, 8, 22, CR[2]); K.line(15, 14, 10, 22, CR[1])
  for i = 0, 3 do K.px(7 + i, 22 + (i > 1 and 0 or 0), CR[1]) end
  -- the heavy bill, the pale eye
  K.rect(26, 5, 4, 2, "24262e"); K.rect(27, 7, 3, 1, "1a1b22"); K.px(30, 6, "24262e"); K.px(30, 7, "24262e"); K.px(31, 7, "14151a"); K.px(26, 5, CR[4]); K.px(27, 5, "4a4e5a")
  K.px(25, 5, "c4c9d8")
  -- legs and feet
  K.line(16, 23, 15, 26, "34343e"); K.line(19, 22, 19, 26, "34343e")
  K.rect(12, 26, 5, 1, "1f1f27"); K.rect(18, 26, 5, 1, "1f1f27"); K.px(12, 27, "1f1f27"); K.px(22, 27, "1f1f27")
end)
local function crow(K, phase)
  shape(K, { { 4, 15, 10, 14, 1.2, 2.4 }, { 10, 14, 18, 13, 4.2, 4.4 }, { 18, 13, 22, 11, 4, 3.2 }, { 23, 10, 23, 10, 3.2, 3.2 } }, .16)
  K.oval(14, 12, 3, 1.5, CR[4]); K.px(13, 11, CR[6]); K.px(14, 11, CR[5])
  K.rect(25, 9, 4, 2, "24262e"); K.px(28, 11, "24262e"); K.px(29, 11, "14151a"); K.px(25, 9, CR[4]); K.px(24, 9, "c4c9d8")
  local sy, tip = 11, phase == 0 and -2 or (phase == 1 and 7 or 19)
  for f = 0, 6 do
    local x1 = 14 - f * 1.6 + 4
    local y1 = sy + (tip - sy) * (1 - f * .08)
    K.line(14, 12, math.floor(x1 - 3), math.floor(y1) + (phase == 2 and -f or f * .4), f % 2 == 0 and CR[1] or CR[2])
    K.line(15, 11, math.floor(x1 - 1), math.floor(y1) + (phase == 2 and -f or f * .4) - 1, CR[3])
  end
end
for i = 0, 3 do item("gagak_terbang_" .. i, 30, 24, function(K) crow(K, ({ 0, 1, 2, 1 })[i + 1]) end, .7) end

-- Dense forest, as whole layers: trunks and crowns of many trees overlapping, each layer
-- paler and bluer than the one in front. Tileable at 512.
local function hutan(name, seedn, base, count, tall, haze, hazeamt, pine_share)
  reseed(seedn)
  local K = canvas(512, 240)
  local function tint(c, a) return mix(c, haze, a) end
  local W = {}
  function W.px(x, y, c, a)
    if type(c) ~= "string" then return end
    K.px(math.floor(x + .5) % 512, math.floor(y + .5), tint(c, hazeamt), a)
  end
  local D = brushes(W, rnd)
  local list = {}
  for i = 1, count do list[i] = { x = rnd(512), y = base + rnd(26) - 8, h = tall * (.55 + rnd(70) / 100), pine = rnd(100) < pine_share } end
  table.sort(list, function(a, b) return a.y < b.y end)
  -- solid mass of undergrowth under everything
  for x = 0, 511 do
    local top = base + 6 + math.floor(3 * math.sin(x * .09) + 2 * math.sin(x * .31))
    for y = top, 239 do
      local t = .35 + math.sin(x * .6 + y * .4) * .06 + (y - top) / 90
      K.px(x, y, tint(ramp({ "14252f", "1c3a38", "29553a" }, t, x, y), hazeamt))
    end
  end
  for _, t in ipairs(list) do
    if t.pine then
      for i = 0, t.h do
        local half = math.floor(i / t.h * t.h * .28 * (.5 + .5 * ((i % 5) / 4)))
        local c = ramp(GREEN, .2 + (i / t.h) * .1 + rnd(100) / 600, t.x, i)
        for x = -half, half do W.px(t.x + x, t.y - t.h + i, ramp(GREEN, .28 - x / math.max(1, half) * .24 + rnd(100) / 700, t.x + x, i), nil) end
        W.px(t.x - half, t.y - t.h + i, GREEN[5])
      end
      for i = 0, 4 do W.px(t.x, t.y - 4 + i, BARK[2]) end
    else
      local th = t.h * .55
      for i = 0, th do
        local half = 1 + (i < 6 and 1 or 0) + math.floor((th - i) / th * 1.5)
        for x = -half, half do W.px(t.x + x, t.y - i, ramp(BARK, .15 + (x + half) / (half * 2 + 1) * .7, t.x + x, i)) end
      end
      local r = t.h * .27
      local cy = t.y - th - r * .3
      D.tajuk({ { t.x, cy, r * 1.1, r * .8 }, { t.x - r * .8, cy + r * .35, r * .7, r * .55 }, { t.x + r * .8, cy + r * .3, r * .72, r * .55 },
        { t.x - r * .3, cy - r * .5, r * .7, r * .5 }, { t.x + r * .4, cy - r * .4, r * .6, r * .45 } }, GREEN, -.3)
    end
  end
  save(name, K)
end
hutan("lereng_hutan1", 61, 146, 50, 56, "93a6b4", .6, 55)
hutan("lereng_hutan2", 73, 180, 38, 84, "7d93a0", .38, 45)

-- Broad trees in full leaf, crowded and varied.
item("pohon_lebat_a", 190, 226, function(K)
  local D = brushes(K, rnd)
  local base = 225
  for y = 110, base do
    local t = (y - 110) / (base - 110)
    local cx, half = 95 + 6 * math.sin(t * 2.4), 8 + t ^ 2.3 * 13
    for x = math.floor(cx - half), math.floor(cx + half) do
      local u = (x - cx) / half
      K.px(x, y, ramp({ BARK[1], BARK[2], BARK[3], BARK[4], BARK[5] }, .16 + (u + 1) * .33 + math.sin(y * .5 + x) * .07, x, y))
    end
  end
  bark(K, 95, 112, base, function(y) local t = (y - 110) / (base - 110); return 8 + t ^ 2.3 * 13 end, 9)
  D.akar(95, base, 14, BARK)
  D.dahan(95, 130, 40, 84, 6, 2, 6, BARK); D.dahan(98, 124, 150, 78, 6, 2, -6, BARK); D.dahan(96, 118, 100, 50, 5, 2, 3, BARK)
  local lobes = { { 56, 66, 40, 30 }, { 100, 38, 42, 31 }, { 146, 64, 40, 30 }, { 36, 100, 28, 20 }, { 160, 98, 30, 21 }, { 98, 80, 44, 28 },
    { 70, 40, 26, 18 }, { 130, 44, 28, 18 }, { 100, 14, 24, 12 } }
  keep_in(lobes, 190)
  D.tajuk(lobes, GREEN, -.4)
  for _, l in ipairs(lobes) do D.gumpal(l[1] + rnd(9) - 4, l[2] + l[4] * .55, l[3] * .5, l[4] * .36, -.25, GREEN) end
  vines(K, { { 60, 96, 30 }, { 140, 92, 36 }, { 100, 104, 20 }, { 34, 112, 22 }, { 164, 108, 26 } })
  refine(K, 190, 226)
end)
item("pohon_lebat_b", 140, 196, function(K)
  local D = brushes(K, rnd)
  local base = 195
  for y = 96, base do
    local t = (y - 96) / (base - 96)
    local cx, half = 70 + 5 * math.sin(t * 2.7), 6 + t ^ 2.3 * 10
    for x = math.floor(cx - half), math.floor(cx + half) do
      local u = (x - cx) / half
      K.px(x, y, ramp(BARK, .15 + (u + 1) * .35 + math.sin(y * .6 + x) * .07, x, y))
    end
  end
  D.akar(70, base, 11, BARK)
  D.dahan(70, 110, 30, 70, 4, 1.6, 5, BARK); D.dahan(72, 106, 112, 64, 4, 1.6, -5, BARK)
  local lobes = { { 40, 54, 30, 24 }, { 74, 32, 34, 25 }, { 108, 54, 30, 24 }, { 70, 70, 34, 22 }, { 24, 84, 20, 15 }, { 118, 82, 20, 15 }, { 74, 12, 20, 10 } }
  keep_in(lobes, 140)
  D.tajuk(lobes, GREEN, -.3)
  for _, l in ipairs(lobes) do D.gumpal(l[1] + rnd(7) - 3, l[2] + l[4] * .55, l[3] * .5, l[4] * .36, -.2, GREEN) end
  refine(K, 140, 196)
end)
item("belukar", 100, 58, function(K)
  local D = brushes(K, rnd)
  D.tajuk({ { 22, 38, 20, 16 }, { 50, 30, 26, 20 }, { 78, 38, 20, 16 }, { 36, 22, 16, 11 }, { 66, 20, 16, 11 } }, GREEN, -.1)
  for _ = 1, 8 do D.gumpal(10 + rnd(80), 36 + rnd(14), 8, 5, -.1, GREEN) end
  for _ = 1, 8 do local x, y = 14 + rnd(70), 14 + rnd(36); K.px(x, y, "b9a5d6"); K.px(x + 1, y, "8e79b8") end
  refine(K, 100, 58)
end)
item("pakis_besar", 84, 62, function(K)
  local D = brushes(K, rnd)
  D.lembar(42, 61, 40, 4.4, { -1.25, -.95, -.6, -.25, .15, .5, .85, 1.2 }, GREEN)
  D.lembar(42, 61, 28, 3.6, { -.8, -.35, .3, .75 }, MOSS)
end)

-- Lay the pieces out on one sheet, row by row.
do
  -- Creatures are drawn large and brought down to size by averaging, so their detail survives.
  for _, it in ipairs(items) do
    if it[5] then
      local sc, ow, oh, draw = it[5], it[2], it[3], it[4]
      it[2], it[3] = math.ceil(ow * sc), math.ceil(oh * sc)
      it[4] = function(P)
        local T = canvas(ow, oh)
        draw(T)
        for dy = 0, it[3] - 1 do for dx = 0, it[2] - 1 do
          local r, g, b, a, n = 0, 0, 0, 0, 0
          for sy = math.floor(dy / sc), math.ceil((dy + 1) / sc) - 1 do for sx = math.floor(dx / sc), math.ceil((dx + 1) / sc) - 1 do
            n = n + 1
            local c = T.get(sx, sy)
            if c then local al = (c[4] or 255) / 255; r, g, b, a = r + c[1] * al, g + c[2] * al, b + c[3] * al, a + al end
          end end
          if n > 0 and a / n > .45 then P.px(dx, dy, string.format("%02x%02x%02x", math.floor(r / a + .5), math.floor(g / a + .5), math.floor(b / a + .5))) end
        end end
      end
    end
  end
  local SHEET_W = 960
  local x, y, row = 0, 0, 0
  local placed = {}
  for _, it in ipairs(items) do
    if x + it[2] > SHEET_W then x, y, row = 0, y + row + 2, 0 end
    placed[#placed + 1] = { it, x, y }
    x = x + it[2] + 2
    row = math.max(row, it[3])
  end
  local K = canvas(SHEET_W, y + row + 2)
  local slices = {}
  for i, p in ipairs(placed) do
    local it, ox, oy = p[1], p[2], p[3]
    local P = {}
    function P.px(px_, py_, c, a) K.px(px_ + ox, py_ + oy, c, a) end
    function P.rect(rx, ry, rw, rh, c, a) K.rect(rx + ox, ry + oy, rw, rh, c, a) end
    function P.oval(cx, cy, rx, ry, c, keep, a) K.oval(cx + ox, cy + oy, rx, ry, c, keep, a) end
    function P.line(x0, y0, x1, y1, c, a) K.line(x0 + ox, y0 + oy, x1 + ox, y1 + oy, c, a) end
    function P.get(gx, gy) return K.get(gx + ox, gy + oy) end
    reseed(100 + i * 37)
    it[4](P)
    if (it[1]:match("^pohon_pinus") or it[1] == "pohon_sedang" or it[1] == "pohon_muda" or it[1] == "pohon_besar" or it[1]:match("^semak") or it[1] == "belukar") then refine(P, it[2], it[3]) end
    slices[#slices + 1] = { it[1], ox, oy, it[2], it[3] }
  end
  save("lereng_benda", K, slices)
end
print("built")
