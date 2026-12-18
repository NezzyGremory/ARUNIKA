-- The Janji Jawa coffee house, 264 x 168: a maroon hip roof, a broad cream front with the
-- name in raised letters, two bays of glass with the room behind them, and a tiled step with
-- tables. Laid out after the picture the author gave.

local INK = "2a2230"
local CREAM, CREAM_LIT, CREAM_LOW, CREAM_DEEP = "efe2d2", "fbf3e6", "d8c5b4", "a9948e"
local BULB = "fff3c4"
local CUP = { "..w..w...", ".w..w....", "..w..w...", ".........", "wwwwwww..", "wwwwwwwww", "wwwwwww.w", "wwwwwwwww", ".wwwww...", "wwwwwwww." }
-- x-height 9, two strokes wide; j and i have their dots two rows up.
local LETTERS = {
  a = { 3, { ".#####..", ".######.", ".....###", "..######", ".#######", "###..###", "###..###", ".#######", "..###.##" } },
  n = { 3, { "###.###.", "########", "###..###", "###..###", "###..###", "###..###", "###..###", "###..###", "###..###" } },
  i = { 0, { "###", "###", "...", "###", "###", "###", "###", "###", "###", "###", "###", "###" } },
  j = { 0, { "..###", "..###", ".....", "..###", "..###", "..###", "..###", "..###", "..###", "..###", "..###", "..###", "..###", "#####", "####." } },
}
LETTERS.w = { 3, { "###.###.###", "###.###.###", "###.###.###", "###.###.###", "###.###.###", "###########", "###########", ".#########.", "..###.###.." } }

return function(k, canvas, rnd)
  local K = canvas(264, 168)
  local px, rect, box, line, oval = K.px, K.rect, K.box, K.line, K.oval

  -------------------------------------------------------------- roof
  for y = 6, 43 do
    local t = (y - 6) / 37
    local left, right = 62 - t * 58, 202 + t * 58
    for x = math.floor(left), math.ceil(right) do
      -- Ribs lean outwards with the hips.
      local across = (x - left) / (right - left)
      local rib = math.floor(across * 44)
      local at = across * 44 - rib
      local row = (y - 6) % 9
      local c = at < 0.28 and "a8434a" or at < 0.62 and "8e343f" or "6f2733"
      if row == 8 then c = at < 0.62 and "5b1f2c" or "4a1826" elseif row == 0 then c = at < 0.28 and "c25a58" or c end
      if (rib * 7 + (y - 6) // 9 * 5) % 13 == 0 and row ~= 8 then c = at < 0.6 and "9c4a48" or "7a3238" end
      px(x, y, c)
    end
    px(left, y, INK); px(right, y, INK); px(left + 1, y, "c86a62"); px(left + 2, y, "a8434a"); px(right - 1, y, "5b1f2c"); px(right - 2, y, "a8434a")
  end
  rect(60, 3, 145, 4, "7a2c38"); line(60, 2, 204, 2, INK); line(60, 3, 204, 3, "c86a62"); line(60, 7, 204, 7, "4a1826")
  for x = 64, 200, 17 do line(x, 3, x, 6, "4a1826") end
  for _, x in ipairs({ 60, 204 }) do K.solid(x, 3, 2, 2, "a8434a", INK); px(x - 1, 2, "e08a78") end
  for i = 0, 26 do local x = 20 + rnd(224); px(x, 22 + rnd(20), "4a1826"); px(x + 1, 42, "5f7a4a") end

  -------------------------------------------------------------- the front
  rect(8, 70, 248, 80, "cbb6a6")
  box(2, 42, 260, 31, CREAM, INK)
  rect(3, 43, 258, 3, CREAM_LIT); rect(3, 46, 258, 1, CREAM_LOW); rect(3, 68, 258, 4, CREAM_LOW); line(3, 67, 260, 67, CREAM_LIT)
  for x = 45, 220, 43 do line(x, 47, x, 66, CREAM_LOW); line(x + 1, 47, x + 1, 66, CREAM_LIT) end
  -- Rain has run down it for a few wet seasons.
  for _, x in ipairs({ 9, 24, 58, 97, 112, 244, 254 }) do for y = 47, 50 + rnd(12) do if (x + y) % 2 == 0 then px(x, y, CREAM_LOW) end end end
  K.dither(236, 47, 24, 20, CREAM_LOW, 0.6); K.dither(3, 60, 130, 7, CREAM_LOW, 0.4)
  -- The soffit and its spots.
  rect(8, 73, 248, 6, "6a5560"); line(8, 73, 255, 73, "3d3040"); line(8, 78, 255, 78, "8d7474")

  -- Where the letters go, each a step up or down, then a red plate round them with an edge.
  local dots, x = {}, 141
  for n, letter in ipairs({ "j", "a", "n", "j", "i", " ", "j", "a", "w", "a" }) do
    local glyph = LETTERS[letter]
    if glyph then
      for j, row in ipairs(glyph[2]) do for i = 1, #row do if row:sub(i, i) == "#" then dots[#dots + 1] = { x + i - 1, 50 + glyph[1] + j - 1, j / #glyph[2] } end end end
      x = x + #glyph[2][1] + 1
    else x = x + 4 end
  end
  for _, d in ipairs(dots) do oval(d[1], d[2] + 1, 8, 7, "f6b0a0", function(a, b) return b > 43 and b < 72 end, 0.018) end
  for _, d in ipairs(dots) do oval(d[1] + 1, d[2] + 4, 3.4, 3.4, "5a1826") end
  for _, d in ipairs(dots) do oval(d[1] + 1, d[2] + 3, 3, 3, "8a2334") end
  for _, d in ipairs(dots) do oval(d[1], d[2], 3.1, 3.1, "c8394a") end
  for _, d in ipairs(dots) do oval(d[1], d[2] - 1, 2.2, 2.2, "dc5560") end
  for _, d in ipairs(dots) do px(d[1] + 1, d[2] + 1, "8a2334") end
  for _, d in ipairs(dots) do px(d[1], d[2], d[3] > 0.8 and "f4e8b0" or "ffffff") end

  -------------------------------------------------------------- the room behind the glass
  local function room(x0, w)
    for y = 80, 147 do for i = x0, x0 + w - 1 do
      local c = y < 98 and "8a6450" or y < 122 and "a67a58" or "7c5642"
      if (i - x0) % 9 == 0 and y < 130 then c = y < 98 and "6f4e42" or "8f6549" end
      px(i, y, c)
    end end
    rect(x0, 80, w, 4, "4a3540"); rect(x0, 134, w, 14, "a08070")
    for i = x0, x0 + w - 1 do if (i - x0) % 14 < 1 then line(i, 134, i - 5, 147, "86695e") end end
  end
  local function jar(x, y, kind)
    local body = ({ "7a3c30", "e8dcc8", "4f6f62", "c08a48", "5a4656" })[kind]
    rect(x, y - 6, 5, 6, body); rect(x, y - 7, 5, 1, "3a2a30"); line(x, y - 5, x, y - 2, "f4e4cc", 0.6); rect(x + 1, y - 4, 3, 2, kind == 2 and "a8434a" or "f0e4d0")
  end
  local function pendant(x, y, drop)
    line(x, 80, x, y, INK)
    rect(x - 1, y, 3, 2, INK); rect(x - 4, y + 2, 9, 2, "2f2a36"); rect(x - 6, y + 4, 13, 2, "2f2a36"); line(x - 3, y + 2, x - 1, y + 2, "6f6878")
    rect(x - 4, y + 6, 9, 1, "f4d492"); rect(x - 2, y + 7, 5, 1, BULB)
    for j = 1, drop do for i = -(5 + j // 2), 5 + j // 2 do if (i + j) % 2 == 0 then px(x + i, y + 7 + j, "ffdc94", 0.30 * (1 - j / drop)) end end end
  end
  room(18, 108)
  -- Left bay: the long shelf and the big board.
  box(30, 88, 50, 18, "2b2a30", "6f4a34")
  for n, text_y in ipairs({ 92, 95, 98, 101 }) do for c = 0, 2 do line(33 + c * 16, text_y, 40 + c * 16 - n % 2 * 2, text_y, "cfc4b4"); px(44 + c * 16, text_y, "e0a050") end end
  for c = 0, 2 do line(33 + c * 16, 90, 38 + c * 16, 90, "e8d8a8") end
  for _, y in ipairs({ 97, 111 }) do
    rect(84, y, 40, 2, "5a3a2c"); line(84, y, 123, y, "c08a58")
    for i = 0, 5 do if (i + y) % 5 ~= 0 then jar(86 + i * 6, y, rnd(5) + 1) end end
  end
  rect(22, 119, 100, 2, "c08a58"); rect(22, 121, 100, 13, "8a5a3c"); line(22, 121, 121, 121, "5a3a2c")
  for i = 0, 13 do if i % 4 ~= 3 then jar(25 + i * 7, 119, (i * 3) % 5 + 1) end end
  pendant(40, 92, 22); pendant(84, 90, 22); pendant(110, 94, 18)

  -- Right bay: the counter, the machine and the pastry case.
  room(138, 108)
  rect(140, 92, 48, 2, "5a3a2c"); line(140, 92, 187, 92, "c08a58")
  for i = 0, 6 do if i ~= 3 then jar(142 + i * 6, 92, (i * 2) % 5 + 1) end end
  rect(138, 117, 108, 3, "e0b078"); line(138, 117, 245, 117, "f4d492"); rect(138, 120, 108, 20, "9a6644"); line(138, 120, 245, 120, "5a3a2c")
  for i = 146, 244, 12 do line(i, 122, i, 139, "7c4f36"); line(i + 1, 122, i + 1, 139, "b07c54") end
  box(140, 104, 24, 13, "c9d4cc", "5d5560"); rect(142, 110, 20, 1, "8d9a98")
  for i = 0, 4 do oval(144 + i * 4, 108.5, 1.6, 1.2, ({ "d89a50", "8a5030", "e8c070", "c86a50", "d89a50" })[i + 1]); oval(144 + i * 4, 114, 1.6, 1.3, ({ "e8c070", "d89a50", "7a4434", "e8c070", "b06a3c" })[i + 1]) end
  line(141, 105, 150, 105, "ffffff"); line(142, 106, 142, 109, "ffffff")
  box(168, 100, 22, 17, "3c3844", INK); rect(169, 101, 20, 3, "6f6a78"); rect(171, 106, 16, 2, "8f8a98"); rect(172, 112, 14, 4, "1e1a24")
  px(172, 104, "e05050"); px(175, 104, "78c078"); rect(174, 108, 2, 3, "c8c8d0"); rect(182, 108, 2, 3, "c8c8d0"); rect(173, 112, 4, 3, CREAM_LIT); rect(181, 112, 4, 3, CREAM_LIT)
  for i = 0, 2 do rect(170 + i * 5, 97, 4, 3, CREAM_LIT); px(173 + i * 5, 98, CREAM_LOW) end
  pendant(154, 89, 18); pendant(206, 92, 16)

  -------------------------------------------------------------- glass, frames, pillars
  local function glass(x0, w)
    -- The sky lies across it in slanted bands; the room shows between them.
    for y = 80, 147 do for i = x0, x0 + w - 1 do
      local d = (i + y * 0.7 + 12) % 62
      if d < 13 then px(i, y, "cfe2ee", 0.2) elseif d > 17 and d < 21 then px(i, y, "cfe2ee", 0.26) end
    end end
  end
  glass(18, 108); glass(138, 108)
  local function frame(x, y, w, h) line(x, y, x + w - 1, y, "3a3038"); line(x, y, x, y + h - 1, "3a3038"); line(x + w - 1, y, x + w - 1, y + h - 1, "3a3038"); line(x, y + h - 1, x + w - 1, y + h - 1, "3a3038") end
  frame(18, 79, 108, 69); frame(138, 79, 108, 69)
  for _, at in ipairs({ 54, 90 }) do rect(at, 80, 2, 68, "3a3038"); line(at, 80, at, 147, "6f5c5c") end
  -- The door, framed in white, a little ajar to the light.
  local DX = 192
  rect(DX, 82, 32, 66, "f6efe4"); line(DX, 82, DX, 147, INK); line(DX + 31, 82, DX + 31, 147, INK); line(DX, 82, DX + 31, 82, INK)
  rect(DX + 4, 86, 24, 58, "a67a58")
  rect(DX + 4, 86, 24, 12, "6f4e42"); rect(DX + 4, 117, 24, 3, "e0b078"); rect(DX + 4, 120, 24, 14, "9a6644"); rect(DX + 4, 134, 24, 10, "a08070")
  for i = 0, 2 do jar(DX + 7 + i * 7, 117, ({ 2, 4, 1 })[i + 1]) end
  for y = 86, 143 do for i = DX + 4, DX + 27 do local d = (i + y * 0.7) % 34; if d < 9 then px(i, y, "dfeef6", 0.3) elseif d > 12 and d < 15 then px(i, y, "dfeef6", 0.34) end end end
  line(DX + 4, 86, DX + 27, 86, CREAM_DEEP); line(DX + 4, 86, DX + 4, 143, CREAM_DEEP); line(DX + 4, 144, DX + 27, 144, "ffffff")
  box(DX + 8, 99, 17, 9, "a82c3c", "5a1826"); K.word3(DX + 9, 101, "BUKA", "ffffff")
  rect(DX + 25, 112, 2, 14, "c8a050"); line(DX + 25, 112, DX + 25, 125, "f4e0a0")
  for _, p in ipairs({ { 8, 10 }, { 126, 12 }, { 246, 10 } }) do
    rect(p[1], 73, p[2], 76, "f2e8dc"); line(p[1], 73, p[1], 148, INK); line(p[1] + p[2] - 1, 73, p[1] + p[2] - 1, 148, INK)
    line(p[1] + 1, 74, p[1] + 1, 148, "ffffff"); rect(p[1] + p[2] - 4, 74, 3, 75, CREAM_LOW)
    rect(p[1], 73, p[2], 5, CREAM_DEEP); rect(p[1] - 1, 143, p[2] + 2, 6, "b8a296"); line(p[1] - 1, 143, p[1] + p[2], 143, CREAM_LIT)
  end
  -- Spots let into the soffit, and the light they lay on walls and glass.
  for _, at in ipairs({ 30, 62, 98, 132, 158, 184, 226 }) do
    rect(at - 2, 76, 5, 1, "3d3040"); rect(at - 1, 77, 4, 1, BULB)
    for j = 1, 16 do for i = -j // 2, j // 2 do if (i + j) % 2 == 0 then px(at + i, 78 + j, "ffe0a0", 0.34 * (1 - j / 17)) end end end
  end
  -- A red cloth with a cup on the right-hand wall.
  rect(227, 84, 16, 2, "4a3028"); rect(228, 86, 14, 42, "b03040"); rect(228, 86, 2, 42, "cc4a54"); rect(239, 86, 3, 42, "8a2334")
  for i = 0, 13 do if i % 4 < 2 then px(228 + i, 128, "8a2334") end end
  line(230, 89, 239, 89, "e0a050"); line(230, 124, 239, 124, "e0a050"); K.stamp(231, 100, CUP, { w = "f8ecdc" })
  for i, p in ipairs({ { 231, 92 }, { 238, 93 }, { 233, 118 }, { 237, 120 }, { 235, 94 } }) do px(p[1], p[2], "e8b870") end
  -- Wall lantern on the middle pillar.
  rect(130, 92, 4, 2, INK); box(129, 94, 6, 9, "f4d492", INK); rect(131, 96, 2, 4, BULB); rect(128, 103, 8, 1, INK)
  oval(132, 98, 9, 11, "ffd890", function(a) return a > 126 and a < 138 end, 0.22)

  -------------------------------------------------------------- the step
  rect(0, 148, 264, 4, "c4b4aa"); line(0, 148, 263, 148, "efe4d8")
  rect(0, 152, 264, 16, "8d7f86"); line(0, 151, 263, 151, "6a5c68")
  for x1 = 0, 263, 12 do line(x1, 149, x1 - 2, 151, "a09088") end
  for j = 0, 2 do for x1 = (j % 2) * 8, 263, 16 do line(x1, 152 + j * 5, x1, 156 + j * 5, "6f626c"); line(x1 + 1, 153 + j * 5, x1 + 12, 153 + j * 5, "a3959a") end; line(0, 156 + j * 5, 263, 156 + j * 5, "6f626c") end
  for _ = 1, 90 do px(rnd(264), 152 + rnd(15), "7c6e78") end
  for x1 = 0, 263, 22 do rect(x1, 164, 20, 4, x1 // 22 % 2 == 0 and "d8d0c8" or "5d5560"); rect(x1 + 20, 164, 2, 4, "4a4250") end
  line(0, 163, 263, 163, "b8aca8"); line(0, 167, 263, 167, INK)
  -- The ramp to the door and its mat.
  for y = 149, 167 do local s = (y - 149) // 3; rect(DX - 3 - s, y, 38 + s * 2, 1, y % 5 == 0 and "74686f" or "9a8d92"); px(DX - 3 - s, y, "5d5560"); px(DX + 34 + s, y, "5d5560") end
  rect(DX + 4, 150, 24, 5, "4a3a3c"); for i = 0, 23, 2 do px(DX + 4 + i, 151 + i % 4 // 2, "7a625a"); px(DX + 5 + i, 153, "7a625a") end
  -- Light from inside on the tiles.
  for y = 148, 160 do for i = 20, 244 do if (i + y) % 2 == 0 and (i < 124 or i > 140) then px(i, y, "ffd890", 0.30 * (1 - (y - 148) / 13)) end end end

  -------------------------------------------------------------- what stands on it
  local function chair(x1, base, flip)
    local function X(i) return flip and x1 + 12 - i or x1 + i end
    local function bar(i0, j0, i1, j1, c) line(X(i0), base + j0, X(i1), base + j1, c) end
    for i = 0, 1 do bar(1 + i, -24, 2 + i, -11, i == 0 and INK or "4a4454") end
    bar(1, -25, 5, -25, INK); bar(2, -24, 5, -24, "6f6878"); bar(4, -23, 5, -12, INK); bar(2, -19, 5, -19, "4a4454")
    for i = 2, 12 do px(X(i), base - 11, "5f586a"); px(X(i), base - 10, "3a3442"); px(X(i), base - 9, INK) end
    bar(3, -8, 1, 0, INK); bar(5, -8, 5, -1, "3a3442"); bar(10, -8, 10, -1, "3a3442"); bar(12, -8, 13, 0, INK); bar(4, -4, 11, -4, "3a3442")
  end
  local function tableAt(x1, base)
    rect(x1, base - 18, 24, 3, "a86f48"); line(x1, base - 18, x1 + 23, base - 18, "e0a878"); line(x1, base - 15, x1 + 23, base - 15, INK)
    rect(x1 + 11, base - 14, 2, 12, INK); line(x1 + 11, base - 14, x1 + 11, base - 3, "5f586a"); line(x1 + 5, base, x1 + 11, base - 3, INK); line(x1 + 18, base, x1 + 12, base - 3, INK)
    rect(x1 + 5, base - 22, 4, 4, "fbf3e6"); px(x1 + 9, base - 21, "fbf3e6"); px(x1 + 6, base - 22, "7a4a30"); px(x1 + 7, base - 22, "7a4a30"); px(x1 + 6, base - 25, "e8e0d8"); px(x1 + 7, base - 27, "e8e0d8")
    rect(x1 + 15, base - 23, 3, 5, "b87840"); rect(x1 + 15, base - 24, 3, 1, "e8f0f0"); px(x1 + 17, base - 26, "c8394a")
  end
  local function plant(cx, base, high)
    -- Long ribbed leaves, the far ones first.
    local leaves = { { -10, -15, 1 }, { 10, -14, 1 }, { -4, -23, 1 }, { 5, -22, 1 }, { -13, -8, 2 }, { 13, -7, 2 }, { -7, -20, 3 }, { 8, -18, 3 }, { 0, -25, 3 }, { -10, -11, 3 }, { 11, -11, 3 } }
    local tone = { { "2c4a38", "3c6344" }, { "3c6344", "58884e" }, { "4c7c48", "86b45c" } }
    local top = base - high
    for _, leaf in ipairs(leaves) do
      local c = tone[leaf[3]]
      for s = 0, 14 do
        local t = s / 14
        local lx, ly = cx + leaf[1] * t, top + leaf[2] * math.sin(t * 1.9) / math.sin(1.9) * (t < 0.8 and 1 or 1 - (t - 0.8) * 0.25)
        local wide = math.sin(t * math.pi) * 2.6
        for w = -math.floor(wide + 0.5), math.floor(wide + 0.5) do px(lx + w * 0.5, ly + math.abs(w) * 0.6 + w * 0.4, w < 0 and c[2] or c[1]) end
        px(lx, ly, c[2])
      end
    end
    for y = top, base do
      local half = math.floor(6 - (y - top) / high * 2.2 + 0.5)
      for i = -half, half do px(cx + i, y, i < -half + 3 and "ffffff" or i > half - 3 and "b8aab0" or "e8e0de") end
      px(cx - half - 1, y, "5d5560"); px(cx + half + 1, y, "5d5560")
    end
    line(cx - 6, top, cx + 6, top, "5d5560"); line(cx - 5, top + 1, cx + 5, top + 1, "4a3830"); line(cx - 4, base, cx + 4, base, "5d5560")
  end
  for i = 0, 1 do rect(48 + i * 50, 158, 50, 2, "5d5560", 0.4) end
  chair(56, 159); tableAt(69, 160); chair(93, 159, true)
  chair(154, 159, true); tableAt(130 + 4, 160)
  plant(21, 158, 18); plant(118, 158, 16); plant(184, 157, 15); plant(250, 158, 18)

  -- The round sign on its own arm, left of the front.
  rect(2, 80, 20, 2, INK); line(2, 80, 21, 80, "6f6878"); line(8, 82, 8, 84, INK); line(16, 82, 16, 84, INK)
  K.solid(12, 94, 10, 10, "8a2334", INK); oval(12, 94, 9, 9, "c8394a"); oval(11, 93, 8, 8, "d24c58"); oval(12, 94, 7.6, 7.6, "bc3344"); K.stamp(8, 88, CUP, { w = "fff6ea" })

  -- The board out in front.
  local bx, by = 12, 126
  line(bx + 3, by, bx - 2, by + 40, INK); line(bx + 36, by, bx + 41, by + 40, INK); line(bx + 2, by, bx - 3, by + 40, "7c5236"); line(bx + 37, by, bx + 42, by + 40, "7c5236")
  box(bx, by, 40, 37, "7c5236", INK); line(bx + 1, by + 1, bx + 38, by + 1, "c08a58"); line(bx + 1, by + 1, bx + 1, by + 35, "a87048"); box(bx + 3, by + 3, 34, 31, "27282e", "4a3028")
  for _ = 1, 26 do px(bx + 5 + rnd(30), by + 5 + rnd(27), "34363c") end
  K.word3(bx + 6, by + 6, "KOPI", "f4ecd8"); K.word3(bx + 6, by + 13, "BUKAN", "f4ecd8"); K.word3(bx + 6, by + 20, "SEKEDAR", "f0c070"); K.word3(bx + 6, by + 27, "MINUM", "f4ecd8")
  px(bx + 29, by + 28, "f4ecd8"); px(bx + 29, by + 30, "f4ecd8"); line(bx + 33, by + 28, bx + 33, by + 30, "f4ecd8"); px(bx + 32, by + 27, "f4ecd8"); px(bx + 32, by + 31, "f4ecd8")
  return K
end
