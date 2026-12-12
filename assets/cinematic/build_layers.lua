-- Depth layers for the opening: the view from the train, carriage details, and the dream.
-- Never overwrites an existing file.
--   Aseprite.exe -b --script-param dir=<this folder> --script build_layers.lua

local DIR = app.params["dir"]
assert(DIR, "pass --script-param dir=<folder>")

local function hex(h)
  return app.pixelColor.rgba(tonumber(h:sub(1, 2), 16), tonumber(h:sub(3, 4), 16), tonumber(h:sub(5, 6), 16), 255)
end

local img
local function px(x, y, c)
  x, y = math.floor(x), math.floor(y)
  if x >= 0 and y >= 0 and x < img.width and y < img.height then img:drawPixel(x, y, c) end
end
local function rect(x, y, w, h, c)
  for j = 0, h - 1 do for i = 0, w - 1 do px(x + i, y + j, c) end end
end
local function disc(cx, cy, r, c)
  for y = -r, r do for x = -r, r do
    if x * x + y * y <= r * r + r then px(cx + x, cy + y, c) end
  end end
end
local function line(x0, y0, x1, y1, c)
  local n = math.floor(math.max(math.abs(x1 - x0), math.abs(y1 - y0), 1))
  for i = 0, n do px(x0 + (x1 - x0) * i / n + 0.5, y0 + (y1 - y0) * i / n + 0.5, c) end
end
-- Fills from a height profile down to the bottom.
local function land(profile, colour, rim)
  for x = 0, img.width - 1 do
    local y = math.floor(profile(x))
    rect(x, y, 1, img.height - y, colour)
    if rim then px(x, y, rim) end
  end
end
local function noise(i, m) return (i * 7919 + i * i * 13) % m end

local function save(name, width, height, draw)
  local path = DIR .. "/" .. name .. ".aseprite"
  if app.fs.isFile(path) then print("kept existing " .. name) return end
  local s = Sprite(width, height)
  img = Image(width, height)
  draw()
  s:newCel(s.layers[1], 1, img, Point(0, 0))
  s:saveAs(path)
  print("made " .. name)
end

local W, H, TALL = 426, 240, 360
local TAU = 2 * math.pi

---------------------------------------------------------------- out of the window, far to near
save("view_far", W, H, function()
  local sky = { "3f7fc4", "5493cc", "6ea7d4", "8cbcdc", "abcfde", "cbdcd2", "ebe3bc", "ffe2a0" }
  for i, tone in ipairs(sky) do
    rect(0, (i - 1) * 15, W, 16, hex(tone))
    if i > 1 then for x = i % 2, W, 2 do px(x, (i - 1) * 15, hex(sky[i - 1])) end end
  end
  for n, c in ipairs({ { 50, 80 }, { 176, 70 }, { 300, 92 }, { 392, 78 } }) do
    for _, p in ipairs({ { 0, 0, 8 }, { 10, -5, 11 }, { 22, -1, 9 }, { 31, 2, 6 } }) do disc(c[1] + p[1], c[2] + p[2], p[3], hex("fdf2d8")) end
    rect(c[1] - 6, c[2] + 5, 42, 3, hex("e6d8c4"))
  end
  -- a volcano far off, then a nearer ridge
  land(function(x) return 122 - math.max(0, 50 - math.abs(x - 250) * 0.55) - 4 * math.sin(x / W * TAU * 3) end, hex("7f9cbc"), hex("a9c0d4"))
  for x = 240, 260 do line(x, 72 + math.abs(x - 250) // 2, x, 80 + noise(x, 5), hex("cfdbe4")) end
  land(function(x) return 126 - 9 * math.sin(x / W * TAU * 2) - 4 * math.sin(x / W * TAU * 7) end, hex("5f8c84"), hex("79a596"))
end)

save("view_mid", W, H, function()
  land(function(x) return 128 + 2 * math.sin(x / W * TAU * 4) end, hex("8fae5a"), hex("b8d070"))
  -- terraced rice fields with their dykes and water
  for i, y in ipairs({ 136, 147, 161, 178, 199 }) do
    rect(0, y, W, 1, hex("6f8c46")); rect(0, y + 1, W, 1, hex("c4d67c"))
    for x = noise(i, 40), W, 71 do rect(x, y + 3, 30, 3 + i, hex("8fbfc4")); rect(x + 4, y + 4, 12, 1, hex("d4e8e0")) end
    for x = 3, W, 9 do line(x + noise(x + i, 4), y - 1, x + noise(x + i, 4), y - 3 - i // 2, hex("789a4a")) end
  end
  -- houses in groves
  for n, x in ipairs({ 30, 168, 318 }) do
    for _, t in ipairs({ { -12, 2, 9 }, { 34, 0, 11 }, { 46, 4, 8 } }) do disc(x + t[1], 120 + t[2], t[3], hex("3f6b46")); disc(x + t[1] - 2, 117 + t[2], t[3] - 3, hex("588a50")) end
    rect(x, 118, 28, 15, hex("e4d3ac")); rect(x + 21, 118, 7, 15, hex("c3b08c"))
    for j = 0, 9 do rect(x - 4 + j, 117 - j, 36 - j * 2, 1, j % 3 == 0 and hex("8f4030") or hex("b0563a")) end
    rect(x + 5, 124, 5, 9, hex("5a3a2c")); rect(x + 15, 122, 6, 5, hex("4f6a8a"))
  end
  -- coconut palms
  for _, x in ipairs({ 100, 118, 252, 386 }) do
    local top = 84 + noise(x, 14)
    for d = 0, 2 do line(x + d, 140, x + d + 4, top, d == 0 and hex("7a5636") or hex("5a3a2c")) end
    for _, f in ipairs({ { -16, 6 }, { 17, 7 }, { -13, -4 }, { 14, -3 }, { -3, -11 }, { 8, -10 } }) do
      local ex, ey = x + 5 + f[1], top + f[2]
      line(x + 5, top, x + 5 + f[1] / 2, top + f[2] / 2 - 4, hex("2f6b46")); line(x + 5 + f[1] / 2, top + f[2] / 2 - 4, ex, ey, hex("2f6b46"))
      for t = 1, 5 do local bx, by = x + 5 + f[1] * t / 6, top + f[2] * t / 6 - 3; line(bx, by, bx + 1, by + 4, hex("4f8a56")) end
    end
    disc(x + 4, top + 2, 2, hex("7a5636")); disc(x + 7, top + 3, 2, hex("5a3a2c"))
  end
end)

save("view_near", W, H, function()
  -- poles with crossarms, wires, and bushes rushing past
  for _, x in ipairs({ 60, 273 }) do
    rect(x, 58, 4, 130, hex("3a3040")); rect(x, 58, 1, 130, hex("6d6478"))
    for _, y in ipairs({ 64, 74 }) do rect(x - 8, y, 20, 2, hex("2a2433")); px(x - 7, y - 1, hex("dfe2e8")); px(x + 10, y - 1, hex("dfe2e8")) end
  end
  for x = 0, W - 1 do
    local u = ((x - 60) % 213) / 213
    px(x, 63 + 12 * 4 * u * (1 - u), hex("2a2433")); px(x, 73 + 15 * 4 * u * (1 - u), hex("2a2433"))
  end
  for x = 0, W, 13 do
    local r = 6 + noise(x, 9)
    disc(x, 152 - noise(x, 6), r, hex("2f5a3c")); disc(x - 2, 149 - noise(x, 6), r - 3, hex("4a7c48"))
  end
  rect(0, 152, W, H - 152, hex("2f5a3c"))
  for x = 2, W, 5 do line(x, 156, x + 2, 150 - noise(x, 7), hex("6a9a52")) end
end)

---------------------------------------------------------------- extra life inside the carriage
save("cabin_detail", W, H, function()
  local ink = hex("221a28")
  -- ceiling vents and a route map over the middle window
  for x = 12, W, 130 do for i = 0, 3 do rect(x + i * 4, 10, 2, 7, hex("6b6250")) end end
  rect(168, 49, 90, 11, ink); rect(169, 50, 88, 9, hex("f3ead7")); rect(176, 54, 74, 1, hex("3f7d78"))
  for i, x in ipairs({ 176, 194, 213, 231, 249 }) do disc(x, 54, 2, i == 4 and hex("c8483c") or hex("2c5a5c")) end
  -- posters between the windows
  rect(139, 80, 17, 26, ink); rect(140, 81, 15, 24, hex("ffcf5a")); disc(147, 90, 4, hex("c8483c")); rect(142, 97, 11, 1, ink); rect(143, 100, 9, 1, ink)
  rect(277, 82, 17, 24, ink); rect(278, 83, 15, 22, hex("a8d8d8")); rect(280, 96, 11, 7, hex("5f8a78")); disc(289, 88, 2, hex("fff0c4"))
  -- curtains tied at each window, with folds
  for _, x in ipairs({ 24, 162, 300 }) do
    for j = 0, 70 do
      local w = j < 40 and 11 - j // 8 or 6 + (j - 40) // 6
      rect(x, 72 + j, w, 1, hex("b0563a")); rect(x + 102 - w, 72 + j, w, 1, hex("b0563a"))
      px(x + 2, 72 + j, hex("8f4030")); px(x + w - 2, 72 + j, hex("8f4030"))
      px(x + 99, 72 + j, hex("8f4030")); px(x + 103 - w, 72 + j, hex("cf7050"))
    end
    rect(x, 112, 8, 3, hex("e9b95a")); rect(x + 94, 112, 8, 3, hex("e9b95a"))
  end
  -- Raka's backpack on the floor and a newspaper on the far seat
  rect(46, 172, 21, 23, ink); rect(47, 173, 19, 21, hex("4f6a8a")); rect(49, 182, 15, 9, hex("3f5570")); rect(52, 169, 9, 4, ink); rect(55, 176, 3, 3, hex("e9b95a"))
  rect(244, 183, 20, 5, ink); rect(245, 184, 18, 3, hex("e8e2d4"))
end)

-- Seat backs close to the lens; they slide faster than the carriage as the camera moves.
save("cabin_front", 852, H, function()
  for _, x in ipairs({ 40, 430, 760 }) do
    for j = 0, 54 do
      local cut = j < 10 and 10 - j or 0
      rect(x + cut, 186 + j, 74 - cut * 2, 1, hex("2a1b30"))
    end
    rect(x + 12, 190, 50, 2, hex("5a3656")); rect(x + 6, 200, 2, 40, hex("45284a"))
  end
end)

---------------------------------------------------------------- the dream, far to near
save("dream_sky", W, TALL, function()
  local tones = { "0d0f2b", "131741", "1b2058", "27296b", "3a327c", "543c87", "74478b", "99558b", "bd6b86", "dc8a7c", "f2ab77", "ffca82", "ffe0a0" }
  for i, tone in ipairs(tones) do
    local y = (i - 1) * 28
    rect(0, y, W, 29, hex(tone))
    if i > 1 then for x = 0, W - 1 do
      if x % 2 == 0 then px(x, y, hex(tones[i - 1])) end
      if x % 4 == 1 then px(x, y + 2, hex(tones[i - 1])) end
    end end
  end
  -- ribbons of light across the high sky
  for k, ribbon in ipairs({ { 66, 16, "3f7f9a", "6fc0b8" }, { 104, 11, "5a4a9a", "9a7ad0" } }) do
    for x = 0, W - 1 do
      local y = ribbon[1] + ribbon[2] * math.sin(x / 61 + k) + 5 * math.sin(x / 23)
      for j = 0, 13 do if (x + j) % (2 + j // 4) == 0 then px(x, y + j, hex(j < 2 and ribbon[4] or ribbon[3])) end end
    end
  end
  for i = 1, 170 do
    local x, y = noise(i * 3, W), noise(i * 11, 180)
    px(x, y, hex(i % 3 == 0 and "fff6d8" or "a9a4d0"))
    if i % 17 == 0 then for d = 1, 2 do px(x - d, y, hex("8f8ac0")); px(x + d, y, hex("8f8ac0")); px(x, y - d, hex("8f8ac0")); px(x, y + d, hex("8f8ac0")) end end
  end
  -- the moon, with seas and a soft ring
  disc(318, 74, 36, hex("2c2e6c")); disc(318, 74, 31, hex("4a4486")); disc(318, 74, 27, hex("fdf0c8"))
  disc(324, 80, 18, hex("f6e2b4")); disc(318, 74, 17, hex("fdf0c8"))
  for _, c in ipairs({ { 308, 66, 5 }, { 326, 62, 3 }, { 322, 86, 6 }, { 306, 84, 2 }, { 334, 76, 3 } }) do
    disc(c[1], c[2], c[3], hex("e9d3a8")); disc(c[1] + 1, c[2] + 1, math.max(c[3] - 2, 0), hex("f3dfb4"))
  end
end)

save("dream_clouds", W, TALL, function()
  -- a sea of clouds, lit from beneath
  for k, row in ipairs({ { 252, "8a5a90", "d890a0" }, { 278, "a96690", "f0a89a" }, { 306, "c97a88", "ffc69a" } }) do
    for i = 0, 17 do
      local x, y, r = i * 27 + noise(i + k * 31, 19), row[1] + noise(i * k + 3, 17), 13 + noise(i + k, 13)
      for _, ox in ipairs({ 0, -W, W }) do
        disc(x + ox, y - 2, r, hex(row[3])); disc(x + ox, y + 1, r - 1, hex(row[2]))
      end
    end
    rect(0, row[1] + 16, W, TALL - row[1] - 16, hex(row[2]))
  end
end)

-- The ground of the dream. Everything standing on it takes its height from here
-- (intro.gd repeats this for the walker and the falling leaves).
local function ground(x)
  return 342 - 50 * math.exp(-((x - 120) / 95) ^ 2) - 24 * math.exp(-((x - 352) / 62) ^ 2) - 3 * math.sin(x / 33)
end

save("dream_hill", W, TALL, function()
  local ink, rim, shade = hex("1d1838"), hex("7a4f78"), hex("0c0a1a")
  local bark, stone = hex("140f26"), hex("2c2448")
  land(ground, ink, rim)
  -- shadows thrown down and to the left, away from the moon
  local function shadow(cx, rx, depth)
    for x = cx - rx, cx + rx do
      local half = math.sqrt(math.max(0, 1 - ((x - cx) / rx) ^ 2)) * depth
      local y = math.floor(ground(x))
      for j = 2, math.floor(half) + 2 do px(x, y + j, shade) end
    end
  end
  shadow(62, 50, 11); shadow(150, 46, 10); shadow(318, 70, 13); shadow(2, 40, 9)
  -- the house on a stone footing that follows the slope
  local hx, floor = 62, math.floor(ground(62 + 46))
  for x = 56, 115 do
    local top = math.floor(ground(x))
    if x >= hx - 3 and x <= hx + 49 then
      for y = floor, top do px(x, y, (x + (y // 3) * 4) % 9 == 0 and ink or (y % 3 == 0 and ink or stone)) end
    end
  end
  local hy = floor - 24
  rect(hx, hy, 46, 25, bark)
  for j = 0, 17 do rect(hx - 8 + j * 1.6, hy - j, 62 - j * 3.2, 1, j % 3 == 0 and rim or bark) end
  rect(hx + 36, hy - 24, 5, 12, bark)
  for i = 0, 5 do disc(hx + 40 + i * 4, hy - 30 - i * 7, 2 + i // 2, hex("6a5580")) end
  for _, x in ipairs({ hx + 7, hx + 29 }) do
    rect(x, hy + 7, 10, 10, hex("ffd690")); rect(x + 4, hy + 7, 1, 10, bark); rect(x, hy + 11, 10, 1, bark); rect(x + 1, hy + 8, 3, 2, hex("fff0c4"))
  end
  rect(hx + 19, hy + 11, 7, 14, hex("8a5a44"))
  rect(hx + 16, floor + 1, 13, 2, hex("4a3c62"))
  -- trunks: wide at the foot, roots gripping the ground
  local function trunk(x, top, width, lean)
    local foot = math.floor(ground(x))
    for y = top, foot + 6 do
      local t = (y - top) / (foot - top)
      local half = math.floor(width * (0.45 + 0.55 * t * t))
      local cx = x + math.floor(lean * (1 - t) ^ 2)
      rect(cx - half, y, half * 2 + 1, 1, bark)
      px(cx + half, y, rim)
    end
    for _, r in ipairs({ { -width - 9, 7 }, { width + 9, 7 }, { -width - 3, 10 }, { width + 3, 10 } }) do
      for d = 0, 2 do line(x + d - 1, foot - 7, x + r[1] + d, math.floor(ground(x + r[1])) + r[2] - 4, bark) end
    end
    return foot
  end
  trunk(178, 240, 6, -10)
  line(170, 266, 196, 240, bark); line(171, 266, 197, 240, bark); line(166, 258, 138, 236, bark); line(167, 258, 139, 236, bark)
  -- the banyan: a wide, many-stemmed trunk with hanging roots
  trunk(352, 270, 11, 4); trunk(334, 282, 4, 16); trunk(372, 280, 4, -14)
  for _, l in ipairs({ { 350, 284, 300, 258 }, { 354, 282, 404, 256 }, { 348, 278, 328, 244 }, { 356, 276, 384, 240 } }) do
    for d = 0, 3 do line(l[1] + d, l[2], l[3] + d, l[4], bark) end
  end
  for i, x in ipairs({ 292, 304, 316, 386, 398, 410, 420 }) do
    local from, length = 270 + noise(i, 9), 16 + noise(i * 3, 22)
    for y = from, from + length do px(x + ((y // 7) % 2), y, hex("3a2c52")) end
  end
  trunk(12, 296, 5, 3)
  trunk(250, 292, 5, -3); shadow(232, 32, 8)
  -- a fence running down the slope
  for x = 196, 420, 16 do
    if x < 270 then
      local y = math.floor(ground(x))
      rect(x, y - 11, 2, 13, bark); line(x, y - 8, x + 16, math.floor(ground(x + 16)) - 8, bark)
    end
  end
end)

-- Crowns of leaves, kept on their own layer so they can sway.
save("dream_canopy", W, TALL, function()
  local dark, mid, light, moon = hex("181430"), hex("262046"), hex("3b3062"), hex("8a6a9c")
  -- clumps of small leaves: dark underneath, moonlit toward the upper right
  local function crown(clumps, seed)
    for _, c in ipairs(clumps) do disc(c[1], c[2], c[3], dark) end
    for n, c in ipairs(clumps) do
      disc(c[1] + 2, c[2] - 2, c[3] - 3, mid)
      for i = 1, c[3] * c[3] // 3 do
        local a, d = noise(i * 7 + n + seed, 628) / 100, math.sqrt(noise(i * 13 + n * 5 + seed, 100) / 100) * (c[3] + 2)
        local x, y = c[1] + math.cos(a) * d, c[2] + math.sin(a) * d
        local lit = math.cos(a) * 0.6 - math.sin(a)
        local tone = lit > 0.7 and d > c[3] * 0.6 and (i % 3 == 0 and moon or light) or (lit > 0 and mid or dark)
        rect(x, y, 2, 1, tone); px(x + 1, y + 1, tone)
      end
    end
  end
  crown({ { 130, 240, 15 }, { 146, 228, 19 }, { 170, 220, 22 }, { 196, 228, 19 }, { 214, 242, 14 }, { 154, 246, 16 },
    { 182, 244, 17 }, { 122, 250, 9 }, { 224, 250, 8 }, { 162, 208, 13 }, { 188, 210, 12 } }, 3)
  crown({ { 286, 262, 15 }, { 304, 250, 21 }, { 328, 240, 24 }, { 356, 232, 27 }, { 386, 240, 24 }, { 408, 252, 21 },
    { 424, 264, 16 }, { 318, 264, 19 }, { 348, 260, 22 }, { 378, 262, 20 }, { 274, 272, 9 }, { 340, 222, 14 }, { 372, 218, 14 } }, 41)
  crown({ { -4, 292, 20 }, { 16, 284, 19 }, { 36, 296, 13 }, { 4, 304, 14 }, { 26, 302, 11 } }, 77)
  crown({ { 232, 298, 13 }, { 246, 288, 17 }, { 264, 292, 14 }, { 252, 302, 14 }, { 274, 302, 9 }, { 222, 306, 8 } }, 113)
end)

save("dream_grass", W, TALL, function()
  local dark = hex("0b0916")
  land(function(x) return 352 - 5 * math.sin(x / 47) end, dark)
  for x = 0, W, 3 do
    local h = 6 + noise(x, 18)
    line(x, 354, x + noise(x * 3, 9) - 4, 354 - h, dark)
    if x % 39 == 0 then disc(x + noise(x, 9) - 4, 354 - h, 1, hex("f2a0a8")) end
  end
end)
