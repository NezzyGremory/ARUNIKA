-- The inside of Mbah Surya's house, 426 x 240, painted here after the reference picture and
-- to the scale of the people in it (Raka stands 52 pixels). The camera sees rows 46 to 226.
-- Loaded by build_mbah.lua; returns the image.
local DIR = ...
local K = dofile(DIR .. "/../../desa_pendek/source/kanvas.lua")(426, 240)
local rect, px, line, oval = K.rect, K.px, K.line, K.oval
local seed = 7
local function rnd(n) seed = (seed * 1103515245 + 12345) % 2147483648; return (seed >> 8) % n end
local INK = "1c100c"
local function box(x, y, w, h, fill) rect(x, y, w, h, INK); rect(x + 1, y + 1, w - 2, h - 2, fill) end
local function shade(x, y, w, h, a) rect(x, y, w, h, "0e0604", a) end
local function glow(cx, cy, rx, ry, c, peak)
  for k = 10, 1, -1 do oval(cx, cy, rx * k / 10, ry * k / 10, c, nil, peak / 10) end
end

local L, R_, TOP, BASE, STEP = 58, 372, 72, 172, 214

rect(0, 0, 426, 240, "241510")
-- back wall
local tones = { "5b3728", "633d2c", "543124", "5f3a2a", "673f2d" }
for x = L, R_, 8 do
  rect(x, TOP, 8, BASE - TOP, tones[rnd(#tones) + 1])
  rect(x, TOP, 1, BASE - TOP, "3a2018")
  rect(x + 1, TOP, 1, BASE - TOP, "7a4c35", .5)
  for _ = 1, 6 do rect(x + 2 + rnd(5), TOP + rnd(BASE - TOP - 10), 1, 3 + rnd(7), "432619", .7) end
  if rnd(3) == 0 then local y = TOP + 10 + rnd(78); oval(x + 4, y, 1, 2, "3b2015"); px(x + 4, y, "7a4c35") end
end
for _ = 1, 1100 do px(L + rnd(R_ - L), TOP + rnd(BASE - TOP), rnd(3) == 0 and "a06a48" or "24100a", .10 + rnd(20) / 100) end
rect(L, 84, R_ - L, 3, "3b2117"); rect(L, 84, R_ - L, 1, "8a5a3c"); rect(L, 86, R_ - L, 1, INK)
rect(L, BASE - 4, R_ - L, 4, "3b2117"); rect(L, BASE - 4, R_ - L, 1, "7a4c35")

-- side walls
local function side(x0, x1, inward)
  for x = x0, x1 do
    local t = inward > 0 and (x - x0) / (x1 - x0) or (x1 - x) / (x1 - x0)
    local y0, y1 = math.floor(TOP * t), math.floor(STEP + (BASE - STEP) * t)
    rect(x, y0, 1, y1 - y0, math.floor(t * 9) % 2 == 0 and "4a2a1f" or "533124")
    if math.floor(t * 9) ~= math.floor((t + 1 / (x1 - x0)) * 9) then rect(x, y0, 1, y1 - y0, "2b160f") end
    for y = y0 + 3, y1 - 3, 7 do if (x * 7 + y) % 5 == 0 then rect(x, y + rnd(3), 1, 3, "34190f", .6) end end
  end
end
side(0, L - 1, 1); side(R_, 425, -1)
rect(L - 3, TOP - 2, 5, BASE - TOP + 4, "3b2117"); rect(L - 3, TOP - 2, 1, BASE - TOP + 4, "8a5a3c"); rect(L + 1, TOP, 1, BASE - TOP, INK)
rect(R_ - 2, TOP - 2, 5, BASE - TOP + 4, "3b2117"); rect(R_ + 2, TOP - 2, 1, BASE - TOP + 4, "8a5a3c"); rect(R_ - 2, TOP, 1, BASE - TOP, INK)

-- ceiling
for y = 0, TOP - 1 do
  local t = y / TOP
  local a, b = math.floor(L * t), math.floor(426 - (426 - R_) * t)
  rect(a, y, b - a, 1, (y // 4) % 2 == 0 and "381e14" or "402317")
  if y % 4 == 3 then rect(a, y, b - a, 1, "231009") end
end
for _, bx in ipairs({ 110, 172, 246, 312 }) do
  local fx = 213 + (bx - 213) * 1.9
  for y = 0, TOP + 3 do
    local t = math.min(1, y / TOP)
    local cx, half = fx + (bx - fx) * t, 6 - 3 * t
    rect(math.floor(cx - half), y, math.floor(half * 2), 1, "5a3522")
    px(math.floor(cx - half), y, "93603d"); px(math.floor(cx + half), y, INK)
  end
end
rect(L - 3, TOP - 2, R_ - L + 6, 5, "4f2d1d"); rect(L - 3, TOP - 2, R_ - L + 6, 1, "9a673f"); rect(L - 3, TOP + 2, R_ - L + 6, 1, INK)

-- floor and step
local rows, y = {}, BASE
for i = 0, 9 do rows[#rows + 1] = math.min(STEP, math.floor(y)); y = y + 3 + i * .45 end
for r = 1, #rows - 1 do
  for yy = rows[r], rows[r + 1] - 1 do
    local t = (yy - BASE) / (STEP - BASE)
    local a, b = math.floor(L * (1 - t)), math.floor(R_ + (426 - R_) * t)
    local w = (b - a) / 22
    for x = a, b - 1 do
      local u = (x - a) / w + (r % 2) * .5
      local id = math.floor(u)
      local c = ({ "a87a58", "9b6f50", "916548", "a27354" })[(id * 7 + r * 3) % 4 + 1]
      if yy == rows[r] or u - id < 1 / w then c = "5e3b2a" elseif yy == rows[r] + 1 then c = "c0906a" end
      px(x, yy, c)
    end
  end
end
for _ = 1, 800 do
  local yy = BASE + rnd(STEP - BASE)
  local t = (yy - BASE) / (STEP - BASE)
  px(math.floor(L * (1 - t)) + rnd(math.floor(R_ - L + (426 - R_ + L) * t)), yy, rnd(2) == 0 and "e0b086" or "4a2a1c", .12 + rnd(22) / 100)
end
for _, c in ipairs({ { 122, 200, 6, 1 }, { 222, 181, 5, -1 }, { 372, 206, 7, 1 }, { 92, 209, 6, -1 } }) do
  for i = 0, c[3] do px(c[1] + i, c[2] + (i // 3) * c[4], "3d2117", .8) end
end
rect(0, STEP, 426, 26, "6a4433"); rect(0, STEP, 426, 2, "b98a66"); rect(0, STEP + 2, 426, 1, INK)
for r = 0, 2 do
  local yy = STEP + 3 + r * 8
  rect(0, yy + 7, 426, 1, "2c1711")
  for x = -((r * 11) % 22), 426, 22 do rect(x, yy, 1, 7, "3a2018"); rect(x + 1, yy, 20, 1, "865a43") end
end

-- ambient occlusion
for i = 0, 12 do
  local a = .42 * (1 - i / 13) ^ 1.6
  shade(L + 2, TOP + 3 + i, R_ - L - 4, 1, a)
  shade(L + 2 + i, TOP + 3, 1, BASE - TOP - 3, a * .9)
  shade(R_ - 3 - i, TOP + 3, 1, BASE - TOP - 3, a * .9)
end
for i = 0, 7 do shade(L, BASE + i, R_ - L, 1, .38 * (1 - i / 8) ^ 1.5) end

-- window: sky, a far mountain, the garden
box(199, 95, 40, 42, "3b2117")
for yy = 99, 132 do rect(203, yy, 32, 1, yy < 108 and "bfe3f0" or "d9ecc8") end
for x = 203, 234 do
  local top = 106 + math.floor(math.abs(x - 214) * .55)
  rect(x, top, 1, 133 - top, "6f9aa0"); if top < 110 then rect(x, top, 1, 2, "eef6f2") end
end
for _ = 1, 110 do
  local x, yy = 203 + rnd(31), 116 + rnd(17)
  oval(x, yy, 1 + rnd(2), 1 + rnd(2), ({ "2f5e2a", "437d31", "66a03c", "93c24c", "c3dd6c" })[rnd(5) + 1],
    function(ix, iy) return ix >= 203 and ix <= 234 and iy <= 132 end)
end
for _ = 1, 24 do oval(203 + rnd(10), 99 + rnd(12), 2, 1, ({ "437d31", "66a03c" })[rnd(2) + 1], function(ix, iy) return ix >= 203 and iy >= 99 end) end
rect(218, 99, 2, 34, "3b2117"); rect(203, 115, 32, 2, "3b2117")
rect(195, 137, 48, 3, "7b4c2d"); rect(195, 137, 48, 1, "b17a4c"); shade(197, 140, 46, 3, .35)
rect(182, 90, 74, 2, "2b160f"); rect(182, 90, 74, 1, "9a673f")

local function jar(x, base, w, h, body, light, lid)
  box(x, base - h, w, h, body)
  if h > 5 then rect(x + 2, base - h + 2, 1, h - 4, light) end
  rect(x + 1, base - h - 2, w - 2, 2, lid)
end
local function pot(cx, base, rx, ry, body, light, dark)
  oval(cx, base - ry, rx + 1, ry + 1, INK); oval(cx, base - ry, rx, ry, body)
  oval(cx + rx * .35, base - ry * .6, rx * .5, ry * .45, dark)
  oval(cx - rx * .4, base - ry * 1.35, math.max(1, rx * .25), math.max(1, ry * .22), light)
  rect(cx - rx // 2, base - ry * 2 - 2, rx + 1, 3, INK); rect(cx - rx // 2 + 1, base - ry * 2 - 1, math.max(1, rx - 1), 1, dark)
end
local function basket(x, base, w, h)
  box(x, base - h, w, h, "b8843f")
  for yy = base - h + 2, base - 2, 2 do
    rect(x + 1, yy, w - 2, 1, "7d5122")
    for i = x + 2 + (yy % 4) // 2, x + w - 3, 3 do px(i, yy + 1, "e0b06a") end
  end
end
local function shelf(x, yy, w)
  rect(x, yy, w, 3, "7b4c2d"); rect(x, yy, w, 1, "b17a4c"); rect(x, yy + 2, w, 1, INK)
  for _, bx in ipairs({ x + 3, x + w - 5 }) do rect(bx, yy + 3, 2, 4, "4f2d1d") end
  shade(x + 2, yy + 3, w, 3, .28)
end

-- shelves of jars over a sideboard
local glass = { { "3e6fa8", "bfe0f4" }, { "5f8fb0", "e2f2f8" }, { "b98a3a", "f4dc98" }, { "4c7d4a", "cfe8b0" }, { "8a4a3a", "e8b0a0" } }
shelf(100, 111, 54); shelf(100, 130, 54)
for i = 0, 6 do local g = glass[i % 5 + 1]; if i == 3 then basket(123, 111, 11, 12) else jar(102 + i * 7 + (i > 3 and 6 or 0), 111, 6, 8 + i % 2, g[1], g[2], "8a6a3a") end end
for i = 0, 7 do local g = glass[(i * 2) % 5 + 1]; jar(102 + i * 6 + i // 3, 130, 6, 7 + i % 3, g[1], g[2], "6a4a2a") end
shade(154, 150, 5, 28, .3)
box(98, 148, 58, 31, "6b3f27"); rect(99, 149, 56, 2, "a66f45")
for _, dx in ipairs({ 101, 128 }) do
  box(dx, 154, 25, 22, "4a2a1c"); rect(dx + 2, 156, 21, 8, "2d4f86"); rect(dx + 3, 157, 4, 1, "7fa8da"); rect(dx + 2, 166, 21, 8, "243f6e"); px(dx + 21, 165, "e0b04a")
end
pot(110, 148, 7, 7, "3f66a6", "c5dcf4", "27447a")
jar(122, 148, 8, 9, "8a6a3a", "e0c070", "5a3a1a")
pot(141, 148, 5, 5, "7a5236", "c99870", "4f2f1f")

-- framed picture, calendar, clock
box(264, 101, 13, 17, "8a5a2c"); rect(266, 103, 9, 13, "cfe2ee"); rect(266, 111, 9, 5, "5f8a3a"); px(272, 105, "f4cf4a")
box(280, 112, 14, 19, "f2ead8"); rect(281, 113, 12, 3, "b5382c"); rect(286, 109, 2, 3, INK)
for j = 0, 3 do for i = 0, 3 do px(283 + i * 3, 119 + j * 3, i == 0 and "b5382c" or "4a3a38") end end
oval(285, 98, 8, 8, INK); oval(285, 98, 7, 7, "7b4c2d"); oval(285, 98, 5, 5, "f2ead8")
line(285, 98, 285, 95, INK); line(285, 98, 288, 99, INK)

-- cupboard with jars over it, a small table beside
shelf(306, 103, 38)
for i = 0, 3 do pot(312 + i * 9, 103, 3, 4, "b98a3a", "f8e4a8", "7d5122") end
shelf(306, 90, 38)
for i = 0, 3 do jar(309 + i * 9, 90, 6, 6, "8fb0c4", "eef8fc", "3e6fa8") end
shade(342, 116, 7, 62, .34)
box(307, 111, 36, 68, "6e4129"); rect(308, 112, 34, 2, "a66f45")
for _, dx in ipairs({ 310, 326 }) do
  box(dx, 116, 15, 59, "7d4c30")
  box(dx + 2, 120, 11, 23, "633a24"); rect(dx + 3, 141, 9, 1, "a66f45")
  box(dx + 2, 147, 11, 24, "633a24"); rect(dx + 3, 169, 9, 1, "a66f45")
  for k = 0, 3 do px(dx + 7 - k, 127 + k, "b17a4c"); px(dx + 7 + k, 127 + k, "b17a4c"); px(dx + 7 - k, 135 - k, "3a1d10"); px(dx + 7 + k, 135 - k, "3a1d10") end
end
rect(323, 143, 1, 7, "e0b04a"); rect(328, 143, 1, 7, "e0b04a")
box(288, 158, 15, 21, "6b3f27"); rect(289, 159, 13, 2, "a66f45"); pot(295, 158, 5, 5, "c08a3a", "f4dc98", "7d5122")

-- gunungan on the back wall by the corner
for i = 0, 38 do
  local t = i / 38
  local half = math.floor(t < .72 and 12 * math.sin(t / .72 * 1.5708) ^ .8 or 12 - (t - .72) * 24)
  rect(79 - half - 1, 96 + i, half * 2 + 3, 1, INK)
  for x = 79 - half, 79 + half do
    px(x, 96 + i, math.abs(x - 79) > half - 2 and "e0b04a" or ((x * 3 + i * 5) % 11 < 3 and "8a2a1c" or ((x + i) % 7 == 0 and "f0d080" or "4a2410")))
  end
end
oval(79, 118, 4, 6, "e0b04a"); oval(79, 118, 3, 4, "7d2016"); rect(78, 106, 2, 28, "e0b04a")
rect(78, 134, 2, 16, "5a3418")

-- garlic, chillies and corn drying from the beam
local function hang(x, len, kind)
  rect(x, TOP + 3, 1, len + 12, "c9a96a")
  for i = 0, 3 do
    local yy = TOP + 6 + len + i * 4
    local xx = x + (i % 2 == 0 and -2 or 2)
    if kind == 1 then oval(xx, yy, 3, 3, INK); oval(xx, yy, 2, 2, "efe6d2"); px(xx - 1, yy - 1, "ffffff")
    elseif kind == 2 then oval(xx, yy, 2, 4, INK); oval(xx, yy, 1, 3, "c42a1c"); px(xx - 1, yy - 1, "ff8a70")
    else oval(xx, yy, 3, 5, INK); oval(xx, yy, 2, 4, "f0bc32"); for k = -3, 3, 2 do px(xx, yy + k, "a9750f"); px(xx - 1, yy + k, "ffe27a") end end
  end
end
hang(94, 2, 1); hang(167, 1, 2); hang(257, 0, 3); hang(355, 1, 2)

-- cobwebs
for _, c in ipairs({ { L, TOP + 3, 1 }, { R_, TOP + 3, -1 } }) do
  for k = 0, 4 do local a = k * .39; line(c[1], c[2], c[1] + math.cos(a) * 17 * c[3], c[2] + math.sin(a) * 17, "cfc6b8", .28) end
  for r = 6, 16, 5 do for k = 0, 3 do
    line(c[1] + math.cos(k * .39) * r * c[3], c[2] + math.sin(k * .39) * r, c[1] + math.cos((k + 1) * .39) * r * c[3], c[2] + math.sin((k + 1) * .39) * r, "cfc6b8", .22)
  end end
end

-- doorway of light in the right wall
for x = 389, 407 do
  local t = (x - 389) / 18
  local y0, y1 = math.floor(112 - 10 * t), math.floor(188 + 11 * t)
  for yy = y0, y1 do
    px(x, yy, (yy < y0 + 2 or yy > y1 - 2 or x < 391 or x > 405) and "3b2117" or (yy < 148 and "f4e6a8" or "d9c46e"))
  end
end
for _ = 1, 50 do oval(392 + rnd(12), 118 + rnd(64), 1 + rnd(2), 1, ({ "437d31", "66a03c", "93c24c" })[rnd(3) + 1]) end
rect(397, 108, 1, 86, "3b2117")

-- the mat for guests
for yy = 186, 207 do
  local t = (yy - 186) / 21
  local a, b = math.floor(238 - 11 * t), math.floor(362 + 13 * t)
  for x = a, b do
    local c = ((x - a) // 2 + (yy - 186) // 2) % 2 == 0 and "c9a25e" or "a57c3e"
    if x < a + 3 or x > b - 3 or yy < 188 or yy > 205 then c = (x + yy) % 4 < 2 and "7d2f24" or "5a1f18" end
    px(x, yy, c)
  end
end
shade(227, 208, 149, 2, .35)

-- table with its cloth, stools
local function stool(x, base, w, h)
  oval(x + w / 2, base + 1, w * .65, 2, INK, nil, .35)
  for _, lx in ipairs({ x + 1, x + w - 4 }) do box(lx, base - h + 3, 3, h - 3, "7b4c2d") end
  rect(x + 3, base - h // 2, w - 6, 2, "4f2d1d")
  box(x, base - h, w, 4, "a66f45"); rect(x + 1, base - h + 1, w - 2, 1, "d39a68")
end
oval(190, 187, 38, 4, INK, nil, .35)
for _, lx in ipairs({ 166, 209 }) do box(lx, 161, 5, 26, "7b4c2d"); rect(lx + 2, 163, 1, 22, "b17a4c") end
box(169, 175, 42, 3, "633a24")
box(160, 156, 60, 7, "a66f45"); rect(161, 157, 58, 1, "d39a68")
for yy = 154, 167 do for x = 170, 210 do
  if yy < 166 or (x // 3) % 2 == 0 then
    local n = (x // 3) % 2 + (yy // 3) % 2
    px(x, yy, n == 2 and "c9daf2" or (n == 1 and "4a70b8" or "233f86"))
  end
end end
rect(170, 153, 41, 1, INK)
pot(178, 154, 5, 5, "7a5236", "e0b890", "4f2f1f")
pot(191, 154, 5, 6, "8a5a52", "f0c8bc", "5a302c")
pot(203, 154, 6, 6, "2f4f8e", "b8d2f0", "1d3362")
stool(145, 193, 15, 16); stool(217, 193, 15, 16)

-- water jar
oval(358, 186, 15, 3, "0e0604", nil, .35)
pot(358, 185, 10, 12, "8b4a2b", "d99066", "5a2915")
rect(350, 170, 17, 1, "5a2915", .7)

-- clay brazier and kettle
oval(75, 200, 17, 3, "0e0604", nil, .4)
box(64, 184, 22, 16, "9c4f2c"); rect(66, 186, 2, 12, "cf8153"); rect(79, 186, 5, 12, "6b2f18")
box(70, 189, 10, 7, "1c0a06"); oval(75, 194, 4, 2, "ff7a1c"); oval(75, 194, 2, 1, "ffd25a"); px(73, 191, "ffb040")
glow(75, 194, 28, 19, "ff8a2a", .28)
oval(75, 178, 10, 7, INK); oval(75, 178, 9, 6, "2b2a30"); oval(71, 175, 3, 2, "6d6b78"); oval(79, 180, 4, 3, "17161b")
box(71, 169, 9, 3, "3b3a42"); box(74, 166, 3, 4, "6b4128")
for i = 0, 8 do rect(84 + i, 176 - i * .8, 2, 2, INK) end

-- plants in the corners
local function plant(cx, base, flip)
  oval(cx, base + 1, 15, 2, INK, nil, .35)
  for i = 1, 11 do
    local a = -2.75 + i * .2
    local len = 17 + (i * 7) % 12
    for s = 0, len do
      local t = s / len
      oval(cx + math.cos(a) * s * flip, base - 17 + math.sin(a) * s + t * t * 9, 2.2 * math.sin(t * 3.14) + .6, 1.3,
        i % 3 == 0 and "7fae40" or (i % 2 == 0 and "4d8430" or "2f5a1f"))
    end
  end
  for yy = 0, 18 do
    local half = 10 - yy // 6
    rect(cx - half - 1, base - 19 + yy, half * 2 + 3, 1, INK)
    rect(cx - half, base - 19 + yy, half * 2 + 1, 1, yy < 4 and "d08050" or "a85a34")
    rect(cx + half // 2, base - 19 + yy, half // 2, 1, "7d3c22")
  end
end
plant(38, 205, 1); plant(403, 209, -1)

-- the lamp, and the light in the room
rect(208, 0, 2, 79, INK)
for yy = 0, 10 do
  local half = math.floor(3 + yy * 1.2)
  rect(209 - half - 1, 78 + yy, half * 2 + 3, 1, INK)
  if yy > 0 and yy < 10 then rect(209 - half, 78 + yy, half * 2 + 1, 1, yy < 4 and "e09a62" or "f4bd84"); rect(209 - half + 1, 78 + yy, 2, 1, "ffe6c2") end
end
oval(209, 90, 5, 3, "fff6d0"); oval(209, 90, 3, 2, "ffffff")
glow(209, 104, 120, 80, "ffc070", .22)
glow(402, 155, 60, 75, "ffe090", .28)
for k = 1, 14 do local a = (15 - k) / 14 * .42
  rect(k - 1, 0, 1, 240, INK, a); rect(426 - k, 0, 1, 240, INK, a * .6); rect(0, 45 + k, 426, 1, INK, a * .6)
end

local img = Image(426, 240)
for yy = 0, 239 do for x = 0, 425 do
  local c = K.get(x, yy)
  if c then img:drawPixel(x, yy, app.pixelColor.rgba(math.floor(c[1]), math.floor(c[2]), math.floor(c[3]), 255)) end
end end
return img
