-- The nasi megono stall (back and counter) and the station's wide banyan.
-- Never overwrites an existing file.
--   Aseprite.exe -b --script-param dir=<this folder> --script build_warung.lua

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
local function box(x, y, w, h, fill, ink) rect(x, y, w, h, ink); rect(x + 1, y + 1, w - 2, h - 2, fill) end
local function disc(cx, cy, r, c)
  for y = -r, r do for x = -r, r do
    if x * x + y * y <= r * r + r then px(cx + x, cy + y, c) end
  end end
end
local function line(x0, y0, x1, y1, c)
  local n = math.floor(math.max(math.abs(x1 - x0), math.abs(y1 - y0), 1))
  for i = 0, n do px(x0 + (x1 - x0) * i / n + 0.5, y0 + (y1 - y0) * i / n + 0.5, c) end
end
local function noise(i, m) return (i * 7919 + i * i * 13) % m end

local FONT = {
  N = { "#..#", "##.#", "#.##", "#..#", "#..#" }, A = { ".##.", "#..#", "####", "#..#", "#..#" },
  S = { ".###", "#...", ".##.", "...#", "###." }, I = { "###", ".#.", ".#.", ".#.", "###" },
  M = { "#...#", "##.##", "#.#.#", "#...#", "#...#" }, E = { "####", "#...", "###.", "#...", "####" },
  G = { ".###", "#...", "#.##", "#..#", ".###" }, O = { ".##.", "#..#", "#..#", "#..#", ".##." },
}
local function words(text, x, y, colour)
  for ch in text:gmatch(".") do
    local glyph = FONT[ch]
    if glyph then
      for j, row in ipairs(glyph) do
        for i = 1, #row do if row:sub(i, i) == "#" then px(x + i - 1, y + j - 1, colour) end end
      end
      x = x + #glyph[1] + 1
    else x = x + 3 end
  end
end

local function save(name, w, h, draw)
  local path = DIR .. "/" .. name .. ".aseprite"
  if app.fs.isFile(path) then print("kept existing " .. name) return end
  local s = Sprite(w, h)
  img = Image(w, h)
  draw()
  s:newCel(s.layers[1], 1, img, Point(0, 0))
  s:saveAs(path)
  print("made " .. name)
end

local INK = hex("221a28")
local WOOD, WOOD_D, WOOD_L = hex("a9764c"), hex("6b4630"), hex("c99a6a")
local LEAF, LEAF_D = hex("4f8a46"), hex("2f5a34")

save("megono_stall", 88, 84, function()
  -- posts and a plaited bamboo wall
  rect(6, 24, 4, 60, INK); rect(7, 24, 2, 60, WOOD); rect(78, 24, 4, 60, INK); rect(79, 24, 2, 60, WOOD)
  box(10, 30, 68, 38, hex("d9bd84"), INK)
  for y = 32, 66, 4 do for x = 12, 74, 4 do
    if ((x + y) // 4) % 2 == 0 then rect(x, y, 3, 2, hex("c4a268")) else rect(x, y, 2, 3, hex("e8d09c")) end
  end end
  -- shelf with jars and hanging crackers
  rect(12, 44, 64, 3, INK); rect(12, 45, 64, 1, WOOD)
  for i, x in ipairs({ 16, 27, 58, 68 }) do
    box(x, 36, 8, 9, i % 2 == 0 and hex("bfe0e0") or hex("f0d890"), INK); rect(x + 1, 35, 6, 2, hex("c8483c"))
  end
  for _, x in ipairs({ 40, 47 }) do line(x, 30, x, 34, INK); disc(x, 37, 3, hex("f3e0b0")); px(x - 1, 36, hex("c9a25a")); px(x + 1, 38, hex("c9a25a")) end
  -- signboard
  box(3, 2, 82, 13, hex("2f5a34"), INK); rect(5, 4, 78, 1, hex("4f8a46"))
  words("NASI MEGONO", 16, 6, hex("fff0c4"))
  -- striped awning with a scalloped edge
  rect(0, 15, 88, 12, INK)
  for x = 1, 86 do
    local c = ((x - 1) // 8) % 2 == 0 and hex("c8483c") or hex("f3ead7")
    rect(x, 16, 1, 9, c)
    local u = (x - 1) % 8
    if u > 0 and u < 7 then px(x, 25, c) end
    if u > 1 and u < 6 then px(x, 26, c) end
  end
end)

save("megono_counter", 88, 40, function()
  -- the table, a cloth across its front
  box(2, 16, 84, 6, WOOD, INK); rect(3, 17, 82, 1, WOOD_L)
  box(5, 22, 78, 18, WOOD_D, INK)
  for x = 12, 76, 12 do line(x, 23, x, 38, INK) end
  box(14, 23, 60, 11, hex("f3ead7"), INK); words("NASI MEGONO", 19, 26, hex("2f5a34"))
  -- steaming pot of rice, the megono in its basin, banana-leaf parcels, fried tempe
  disc(16, 10, 6, INK); disc(16, 10, 5, hex("8a8f9c")); rect(9, 4, 15, 3, INK); rect(10, 5, 13, 1, hex("c4c9d4")); px(16, 3, INK)
  box(26, 10, 20, 7, hex("7a5636"), INK)
  for i = 1, 40 do px(27 + noise(i, 18), 8 + noise(i * 3, 4), ({ hex("c9d878"), hex("8fae5a"), hex("e8e2d4"), hex("c8483c") })[1 + i % 4]) end
  for _, p in ipairs({ { 49, 11 }, { 60, 11 }, { 54, 6 } }) do
    for j = 0, 5 do rect(p[1] + j // 2, p[2] + j, 11 - (j // 2) * 2, 1, j < 3 and LEAF or LEAF_D) end
    line(p[1] + 1, p[2] + 1, p[1] + 9, p[2] + 1, hex("8fc46a")); px(p[1] + 5, p[2] - 1, hex("e9d3a8"))
  end
  box(72, 11, 12, 6, hex("d8d0bc"), INK)
  for _, p in ipairs({ { 74, 11 }, { 78, 10 }, { 76, 13 }, { 80, 12 } }) do rect(p[1], p[2], 4, 2, hex("d8943c")); px(p[1] + 1, p[2], hex("f0c060")) end
end)

save("banyan", 176, 152, function()
  local ground = 151
  local bark, bark_l, bark_d = hex("5a4236"), hex("7d5e48"), hex("3a2a28")
  -- a trunk of many stems, roots spreading into the platform
  local function stem(x0, y0, x1, y1, w)
    local n = y0 - y1
    for i = 0, n do
      local t = i / n
      local x = x0 + (x1 - x0) * t + math.sin(t * 5 + x0) * 2
      local half = math.max(1, math.floor(w * (1 - t * 0.5)))
      rect(x - half - 1, y0 - i, half * 2 + 3, 1, INK)
      rect(x - half, y0 - i, half * 2 + 1, 1, bark)
      px(x - half + 1, y0 - i, bark_l); px(x + half, y0 - i, bark_d); px(x + half - 1, y0 - i, bark_d)
    end
  end
  stem(88, ground, 86, 70, 9); stem(76, ground, 84, 92, 3); stem(101, ground, 90, 90, 3)
  stem(84, 100, 42, 56, 4); stem(90, 96, 136, 54, 4); stem(86, 86, 66, 40, 3); stem(88, 84, 112, 36, 3)
  for _, r in ipairs({ { -22, 0 }, { -14, 0 }, { 16, 0 }, { 25, 0 } }) do
    for d = 0, 2 do line(88 + d, ground - 9 + d, 88 + r[1] + d, ground, bark_d) end
  end
  for i, x in ipairs({ 24, 34, 48, 62, 118, 130, 142, 154 }) do
    local from, length = 60 + noise(i, 14), 22 + noise(i * 3, 44)
    for y = from, math.min(from + length, ground - 6) do px(x + ((y // 9) % 2), y, i % 2 == 0 and bark or bark_d) end
  end
  -- the crown: clumps of leaves, dark below, sunlit toward the upper left
  local tones = { hex("1f3f30"), hex("2f5a38"), hex("47773f"), hex("6a9a48"), hex("a4c25a") }
  local clumps = { { 26, 56, 20 }, { 46, 40, 24 }, { 70, 28, 25 }, { 96, 22, 24 }, { 120, 30, 26 }, { 146, 46, 23 },
    { 158, 64, 16 }, { 18, 70, 15 }, { 52, 62, 22 }, { 82, 54, 26 }, { 112, 58, 25 }, { 138, 68, 20 }, { 38, 76, 13 }, { 96, 72, 16 } }
  for _, c in ipairs(clumps) do disc(c[1], c[2], c[3] + 1, INK) end
  for n, c in ipairs(clumps) do
    disc(c[1], c[2], c[3], tones[1]); disc(c[1] - 2, c[2] - 3, c[3] - 4, tones[2])
    for i = 1, c[3] * c[3] // 2 do
      local a, d = noise(i * 7 + n * 31, 628) / 100, math.sqrt(noise(i * 13 + n * 5, 100) / 100) * (c[3] + 1)
      local x, y = c[1] + math.cos(a) * d, c[2] + math.sin(a) * d
      local lit = -math.cos(a) * 0.5 - math.sin(a)
      local tone = lit > 0.8 and d > c[3] * 0.55 and (i % 4 == 0 and tones[5] or tones[4]) or (lit > 0.1 and tones[3] or tones[2])
      rect(x, y, 2, 1, tone); px(x + 1, y + 1, tone); if i % 3 == 0 then px(x + 2, y, tone) end
    end
  end
end)
