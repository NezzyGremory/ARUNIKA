-- Inside Raka's house, cut open like a doll's house: two floors, 576 x 240 each, with the
-- floor line at y 192. Drawn with the station town's brushes. Never overwrites a file.
--   Aseprite.exe -b --script-param dir=<this folder> --script build_rumah.lua

local DIR = app.params["dir"]
assert(DIR, "pass --script-param dir=<source folder>")

KIT = function(k)
  local hex, px, rect, box, line, disc, text = k.hex, k.px, k.rect, k.box, k.line, k.disc, k.text
  local INK = k.INK
  local WOOD, WOOD_D, WOOD_L = hex("a9764c"), hex("6b4630"), hex("c99a6a")
  local W, TOP, FLOOR = 576, 78, 192
  for glyph, bits in pairs({
    J = "001001001101010", V = "101101101101010", X = "101101010101101", Z = "111001010100111", Q = "111101101111001",
    ["0"] = "111101101101111", ["1"] = "010110010010111", ["2"] = "110001010100111", ["3"] = "110001010001110",
    ["4"] = "101101111001001", ["5"] = "111100110001110", ["6"] = "011100111101111", ["8"] = "111101111101111", ["9"] = "111101111001110",
    ["="] = "000111000111000", ["+"] = "000010111010000", ["-"] = "000000111000000", ["/"] = "001001010100100",
    ["("] = "010100100100010", [")"] = "010001001001010", ["'"] = "010010000000000", [">"] = "100010001010100", ["."] = "000000000000010",
  }) do k.FONT[glyph] = bits end

  -- A raised 2, for squares.
  local function square(x, y, c) rect(x, y, 2, 1, c); px(x + 1, y + 1, c); px(x, y + 2, c); rect(x, y + 3, 2, 1, c) end

  -------------------------------------------------------------- the shell

  local function shell(walls)
    rect(0, 0, W, 240, hex("1d1a2c"))
    for i = 0, W - 1, 24 do line(i, 0, i + 30, 66, hex("262238")) end
    for _, r in ipairs(walls) do
      local x, w, wall, shade, low = r[1], r[2], hex(r[3]), hex(r[4]), hex(r[5])
      rect(x, TOP, w, FLOOR - TOP, wall)
      rect(x, TOP, w, 7, shade)
      for j = TOP + 12, FLOOR - 40, 10 do for i = x + (j // 10 % 2) * 8 + 4, x + w - 4, 16 do px(i, j, shade) end end
      rect(x, FLOOR - 30, w, 30, low); rect(x, FLOOR - 31, w, 1, INK); rect(x, FLOOR - 30, w, 1, hex("f3ead7"))
      for i = x + 10, x + w - 2, 12 do line(i, FLOOR - 28, i, FLOOR - 5, shade) end
      rect(x, FLOOR - 4, w, 4, WOOD_D)
    end
    rect(0, TOP - 10, W, 10, WOOD_D); rect(0, TOP - 10, W, 1, WOOD_L); rect(0, TOP - 1, W, 1, INK)
    for i = 12, W, 48 do box(i, TOP - 8, 8, 8, WOOD, INK) end
    rect(0, 0, 16, 240, hex("1d1a2c")); rect(W - 16, 0, 16, 240, hex("1d1a2c"))
    rect(12, TOP - 10, 4, FLOOR - TOP + 10, hex("e8dcc0")); rect(W - 16, TOP - 10, 4, FLOOR - TOP + 10, hex("b9ad90"))
    line(16, TOP, 16, FLOOR, INK); line(W - 17, TOP, W - 17, FLOOR, INK)
  end

  -- The wall between two rooms, cut through, with an open way past it.
  local function between(x)
    rect(x, TOP, 9, FLOOR - TOP, INK); rect(x + 1, TOP, 7, FLOOR - TOP, hex("e8dcc0")); rect(x + 6, TOP, 2, FLOOR - TOP, hex("b9ad90"))
    rect(x - 1, FLOOR - 6, 11, 6, WOOD_D)
  end

  local function tiles(a, b)
    rect(0, FLOOR, W, 16, hex(a))
    for i = -16, W, 24 do line(i + 8, FLOOR, i, FLOOR + 15, hex(b)) end
    rect(0, FLOOR + 5, W, 1, hex(b)); rect(0, FLOOR, W, 1, hex("f3ead7"))
  end
  local function boards(a, b)
    rect(0, FLOOR, W, 16, hex(a))
    for j = 4, 15, 4 do rect(0, FLOOR + j, W, 1, hex(b)) end
    for i = 0, W, 40 do for q = 0, 3 do rect(i + (q * 17) % 40, FLOOR + q * 4, 1, 4, hex(b)) end end
    rect(0, FLOOR, W, 1, WOOD_L)
  end
  local function under()
    rect(0, 208, W, 32, hex("1d1a2c")); rect(0, 208, W, 4, WOOD_D); rect(0, 208, W, 1, INK)
    for i = 12, W, 48 do box(i, 211, 8, 6, WOOD, INK) end
    rect(0, 208, 12, 32, hex("1d1a2c")); rect(W - 12, 208, 12, 32, hex("1d1a2c"))
  end

  -------------------------------------------------------------- shared furniture

  local function nightWindow(x, y, w, h, curtain, curtainL)
    box(x, y, w, h, hex("26305a"), INK); rect(x + 1, y + h // 2, w - 2, h // 2 - 1, hex("38407a"))
    for i = 0, w // 5 do px(x + 3 + (i * 11) % (w - 5), y + 3 + (i * 7) % (h // 2), hex("f4e8b0")) end
    for i = x + 2, x + w - 8, 7 do box(i, y + h - 7 - (i % 3), 7, 6 + i % 3, hex("1f2344"), hex("1a1d3a")); px(i + 3, y + h - 4, hex("f4d492")) end
    line(x + w // 2, y, x + w // 2, y + h - 1, INK); box(x - 2, y + h - 1, w + 4, 3, hex("e8dcc0"), INK)
    line(x - 7, y - 3, x + w + 6, y - 3, WOOD_D)
    for _, side in ipairs({ 0, 1 }) do
      for i = 0, 8 do
        local cx = side == 0 and x - 5 + i or x + w + 4 - i
        line(cx, y - 2, cx, y + h + 3 - i // 2, i % 3 == 0 and hex(curtainL) or hex(curtain))
      end
    end
  end

  local function photo(x, y, w, h, people)
    box(x, y, w, h, hex("e9b95a"), INK); rect(x + 2, y + 2, w - 4, h - 4, hex("8fb0b8"))
    for i, p in ipairs(people) do
      local at = x + 2 + math.floor((w - 4) * i / (#people + 1)) - 1
      rect(at - 1, y + h - 6, 4, 4, hex(p[2])); rect(at, y + h - 9, 2, 3, hex("e2ab7c")); rect(at - (p[3] and 1 or 0), y + h - 10, p[3] and 4 or 2, 1, hex(p[1])); if p[3] then px(at - 1, y + h - 9, hex(p[1])); px(at + 2, y + h - 9, hex(p[1])) end
    end
  end
  local IBU, RAKA, ADIK, BAPAK = { "d8b890", "5a8a7a", true }, { "2a2430", "4f6e62" }, { "2a2430", "6ab0c8" }, { "26222c", "6a5a80" }

  local function hangLamp(x)
    line(x, TOP, x, TOP + 12, INK)
    for j = 0, 4 do rect(x - 3 - j, TOP + 12 + j, 7 + j * 2, 1, j == 0 and INK or hex("c8783c")) end
    rect(x - 3, TOP + 17, 7, 3, hex("fff3c4")); rect(x - 7, TOP + 16, 15, 1, INK)
  end

  -- Books standing in a row, different widths and colours.
  local SPINES = { "b5544c", "4f7a9a", "e0a83c", "5f8055", "8a5a9a", "c3bcae", "36626a", "d98a60" }
  local function books(x, base, w, seed)
    local i = x
    while i < x + w - 2 do
      seed = seed + 1
      local bw, bh = 2 + (seed * 7) % 3, 8 + (seed * 5) % 4
      rect(i, base - bh, bw, bh, hex(SPINES[seed % #SPINES + 1])); rect(i, base - bh + 2, bw, 1, hex("f3ead7")); line(i + bw, base - bh, i + bw, base - 1, INK)
      i = i + bw + 1
    end
  end

  local function shelf(x, y, w, h, rows)
    box(x, y, w, h, WOOD_D, INK); rect(x + 2, y + 2, w - 4, h - 4, hex("3a2c30"))
    for r = 1, rows do
      local base = y + math.floor((h - 4) * r / rows) + 1
      rect(x + 1, base, w - 2, 2, WOOD); if r < rows or true then books(x + 3, base, w - 6, r * 5 + x) end
    end
  end

  local function bed(x, cover, light, pillow)
    box(x, 164, 5, 28, WOOD, INK); box(x + 62, 172, 5, 20, WOOD, INK); box(x + 4, 178, 59, 10, WOOD_D, INK)
    box(x + 4, 172, 59, 8, hex("f3ead7"), INK)
    box(x + 22, 170, 42, 12, hex(cover), INK); rect(x + 23, 171, 40, 2, hex(light))
    for i = x + 26, x + 60, 8 do rect(i, 175, 3, 3, hex(light)) end
    box(x + 6, 167, 15, 7, hex(pillow), INK); line(x + 8, 169, x + 14, 169, hex("ffffff"))
    for _, i in ipairs({ x + 8, x + 56 }) do rect(i, 188, 3, 4, INK) end
  end

  local function chair(x, c)
    line(x, 166, x, 191, INK); line(x + 1, 166, x + 1, 191, WOOD); box(x, 166, 3, 14, hex(c), INK); box(x, 178, 14, 4, hex(c), INK); line(x + 12, 182, x + 12, 191, INK)
  end

  -------------------------------------------------------------- the small things a lived-in house has

  local function plant(x, base, big)
    box(x, base - 8, 10, 8, hex("b5644c"), INK); rect(x + 1, base - 7, 8, 1, hex("d88a68"))
    local n = big and 9 or 5
    for i = 0, n - 1 do
      local dx, h = (i * 7) % 15 - 7, (big and 16 or 9) - (i % 3) * 3
      line(x + 5, base - 9, x + 5 + dx, base - 9 - h, hex("3f7048")); disc(x + 5 + dx, base - 9 - h, 2, hex(i % 2 == 0 and "5c9452" or "7cab6e"))
    end
  end
  local function sticky(x, y, c) rect(x, y, 6, 6, hex(c)); line(x + 1, y + 2, x + 4, y + 2, hex("6d6a80")); line(x + 1, y + 4, x + 3, y + 4, hex("6d6a80")) end
  local function rug(x, w, c, l) rect(x, 193, w, 5, hex(c)); rect(x + 2, 194, w - 4, 1, hex(l)); rect(x + 2, 196, w - 4, 1, hex(l)); for i = x, x + w - 1, 3 do px(i, 198, hex(l)) end end
  local function fairy(a, b)
    for x = a, b do
      local y = 87 + math.floor(math.abs(math.sin((x - a) / 30 * 3.14)) * 4)
      px(x, y, INK)
      if (x - a) % 10 == 5 then px(x, y + 1, INK); rect(x - 1, y + 2, 2, 2, hex((x // 10) % 3 == 0 and "f4d492" or ((x // 10) % 3 == 1 and "f2d58a" or "fff3c4"))) end
    end
  end

  local function bawah_extra()
    -- By the door: jackets, a helmet, an umbrella, a plant.
    line(64, 118, 90, 118, WOOD_D); for i, c in ipairs({ "3f5f8a", "5f8055" }) do local x = 58 + i * 12; px(x + 3, 119, INK); box(x, 120, 9, 18, hex(c), INK); line(x + 4, 122, x + 4, 137, INK) end
    disc(70, 170, 6, INK); disc(70, 170, 5, hex("b5443c")); rect(66, 171, 10, 4, hex("34333b")); rect(67, 167, 4, 1, hex("f0a0a8"))
    line(92, 160, 92, 191, INK); for j = 0, 8 do line(92 - j // 3, 166 + j * 2, 92 + j // 3, 166 + j * 2, hex("8a5a9a")) end; line(92, 160, 95, 162, INK)
    plant(64 + 12, 176, false)
    -- Sitting room: a throw on the sofa, the papers, the tea nobody finished.
    for i = 0, 17 do line(133 + i, 163, 133 + i, 168 + (i % 4), hex(i % 6 < 3 and "c8584c" or "e8c890")) end
    rect(104, 193, 56, 4, hex("7a5a80")); rect(108, 194, 48, 1, hex("e0c890"))
    box(166, 182, 11, 3, WOOD_L, INK); line(167, 185, 167, 191, INK); line(175, 185, 175, 191, INK); box(168, 177, 5, 5, hex("f3ead7"), INK); rect(169, 178, 3, 1, hex("a86a3c")); px(170, 174, hex("e8e8f0")); px(171, 172, hex("e8e8f0"))
    box(137, 158, 12, 5, hex("e8e2d4"), INK); line(139, 160, 147, 160, hex("8b8f9a"))
    plant(232, 192, true)
    -- Family room: calligraphy, a standing fan, the remote, a basket of crackers.
    box(346, 88, 42, 12, hex("2f4a44"), INK); for i = 0, 6 do local x = 350 + i * 5; line(x, 95 - i % 2 * 2, x + 3, 93 + i % 3, hex("f2c45a")); px(x + 2, 91 + i % 2, hex("f2c45a")) end
    line(356, 150, 356, 178, INK); disc(356, 148, 9, INK); disc(356, 148, 8, hex("7ac4d8")); line(349, 148, 363, 148, INK); line(356, 141, 356, 155, INK); disc(356, 148, 2, hex("f3ead7")); rect(350, 176, 13, 2, INK)
    box(426, 165, 8, 5, hex("f2c45a"), INK); rect(426, 165, 8, 2, hex("c8483c")); box(372, 178, 10, 2, hex("34333b"), INK)
    -- Kitchen: water, a basket of vegetables, spices, the broom, magnets on the fridge.
    for i = 0, 3 do box(482 + i * 7, 118, 5, 8, hex("bfe0ee"), INK); rect(483 + i * 7, 122, 3, 3, hex(({ "c8483c", "e0a83c", "5f8055", "6b4630" })[i + 1])) end; rect(480, 126, 32, 2, WOOD)
    box(480, 178, 14, 14, hex("e8e2d4"), INK); box(481, 165, 12, 13, hex("7ac4d8"), INK); rect(483, 167, 3, 8, hex("d4f0fa")); rect(486, 181, 3, 3, hex("c8483c")); rect(486, 162, 3, 3, INK)
    box(496, 182, 10, 10, hex("c99a6a"), INK); disc(499, 181, 2, hex("c8483c")); disc(503, 180, 2, hex("5c9452")); line(498, 176, 501, 180, hex("5c9452"))
    line(447, 140, 450, 180, WOOD_D); for i = 0, 5 do line(449, 180, 446 + i * 2, 191, hex("c8a23c")) end
    for _, m in ipairs({ { 458, 160, "e0a83c" }, { 465, 164, "6ab0c8" }, { 460, 170, "5f8055" } }) do rect(m[1], m[2], 3, 3, hex(m[3])) end
    -- A house lizard, as every house has.
    for _, p in ipairs({ { 0, 0 }, { 1, 0 }, { 2, 1 }, { 3, 1 }, { 4, 2 }, { 5, 3 }, { 1, -1 }, { 3, 3 }, { 0, -2 } }) do px(540 + p[1], 90 + p[2], hex("8a7a5a")) end
  end

  local function atas_extra()
    fairy(20, 232)
    -- Raka's room: a wardrobe left ajar, books on top of it.
    box(90, 130, 21, 62, WOOD, INK); line(100, 132, 100, 190, INK); rect(92, 134, 7, 56, hex("b98a5c")); px(98, 162, hex("f2c45a")); px(102, 162, hex("f2c45a"))
    box(101, 132, 9, 58, hex("3a2c30"), INK); line(102, 137, 108, 137, hex("c6c9d0")); box(102, 138, 7, 17, hex("4f6e62"), INK); box(104, 156, 4, 12, hex("8a4a44"), INK)
    for i, c in ipairs({ "8a5a9a", "e0a83c", "4f7a9a" }) do box(91 + i % 2 * 2, 130 - i * 4, 16, 5, hex(c), INK) end
    -- Trophies from the school olympiad.
    rect(111, 99, 36, 2, WOOD); for i, t in ipairs({ { 115, 8, "f2c45a" }, { 127, 6, "c6c9d0" }, { 138, 5, "d98a60" } }) do
      local x, h, c = t[1], t[2], hex(t[3]); rect(x, 99 - h, 5, 3, c); px(x - 1, 99 - h, c); px(x + 5, 99 - h, c); rect(x + 2, 102 - h, 1, h - 5, c); rect(x + 1, 97, 3, 2, c) end
    -- A guitar with a string missing.
    for j = 0, 13 do local half = ({ 3, 5, 6, 6, 5, 4, 4, 5, 7, 8, 8, 8, 7, 5 })[j + 1]; rect(80 - half, 177 + j, half * 2 + 1, 1, hex(j == 0 and "4a3428" or "d08a48")); px(80 - half, 177 + j, INK); px(80 + half, 177 + j, INK) end
    line(75, 190, 85, 190, INK); disc(80, 183, 2, hex("3a2c30")); rect(77, 187, 7, 1, INK); box(79, 152, 3, 26, WOOD_D, INK); box(77, 147, 7, 6, WOOD, INK); line(80, 154, 80, 186, hex("f3ead7"))
    -- Calendar, sticky notes, headphones on the chair, cables.
    box(131, 146, 14, 18, hex("f3ead7"), INK); rect(132, 147, 12, 4, hex("4f7a9a")); for j = 154, 160, 3 do for i = 133, 142, 3 do px(i, j, INK) end end; rect(138, 156, 3, 3, hex("c8483c"))
    sticky(188, 140, "f2d06a"); sticky(228, 141, "f0a0a8"); sticky(230, 151, "8cc58a")
    for i = -5, 5 do px(198 + i, 163 - math.floor(math.sqrt(25 - i * i)), INK) end; box(191, 162, 4, 6, hex("34333b"), INK); box(202, 162, 4, 6, hex("34333b"), INK)
    box(204, 188, 14, 3, hex("e8e2d4"), INK); for i = 207, 215, 4 do px(i, 189, INK) end; line(212, 169, 209, 188, INK); line(216, 188, 224, 173, hex("34333b"))
    -- Floor: a rug, a cup of cold coffee, socks, crumpled paper.
    rug(128, 62, "4a6a8a", "a8c0cc"); box(176, 186, 6, 6, hex("f3ead7"), INK); rect(177, 187, 4, 1, hex("6b4630"))
    for _, p in ipairs({ { 126, 190 }, { 171, 189 }, { 148, 191 } }) do disc(p[1], p[2] - 1, 2, hex("f3ead7")); px(p[1], p[2] - 2, hex("8b8f9a")) end
    rect(156, 189, 8, 3, hex("e8e2d4")); rect(162, 187, 3, 4, hex("e8e2d4"))
    -- Landing and his sister's room.
    plant(258, 165, false); plant(318, 192, true); rug(268, 40, "8a4a44", "e0c890")
    fairy(342, 556); rug(398, 58, "c8586a", "f8d890")
    for j = 0, 5 do box(342 + j % 2, 186 - j * 4, 8, 4, hex(SPINES[j % #SPINES + 1]), INK) end
    box(540, 176, 16, 16, hex("8a5a9a"), INK); rect(542, 178, 12, 2, hex("b488c4")); box(543, 168, 9, 8, hex("c99a6a"), INK); px(545, 171, INK); px(549, 171, INK); disc(544, 168, 2, hex("c99a6a")); disc(550, 168, 2, hex("c99a6a"))
  end

  -------------------------------------------------------------- downstairs

  local function bawah()
    shell({ { 16, 224, "f0dcb0", "d4b888", "a8b89c" }, { 240, 96, "e8cfa4", "c8aa7c", "a8b89c" }, { 336, 108, "f0dcb0", "d4b888", "a8b89c" }, { 444, 116, "c8dcd4", "a0bab4", "8fb0ac" } })
    tiles("c8a890", "a88870")
    -- The front door, with its mat and the family's sandals.
    box(30, 132, 28, 60, hex("7a5036"), INK); for j = 138, 186, 8 do line(33, j, 54, j, WOOD_D) end; rect(44, 133, 1, 58, INK); rect(51, 162, 3, 3, hex("f2c45a"))
    box(28, 120, 32, 11, hex("5d6a80"), INK); for i = 34, 58, 6 do line(i, 121, i, 129, INK) end
    rect(28, 193, 32, 4, hex("8a4a44")); rect(30, 194, 28, 1, hex("c87a60"))
    box(64, 176, 24, 16, WOOD, INK); rect(66, 183, 20, 1, INK)
    for i, c in ipairs({ "b5544c", "4f7a9a", "e0a83c" }) do rect(60 + i * 7, 180, 5, 3, hex(c)); rect(60 + i * 7, 188, 5, 3, hex(SPINES[i + 3])) end
    -- Keys, and a calendar that has not been turned.
    box(66, 144, 16, 5, WOOD_L, INK); for i = 69, 80, 4 do line(i, 149, i, 152, hex("f2c45a")) end
    -- Sitting room.
    nightWindow(110, 108, 34, 32, "a8584c", "cc7c60")
    box(94, 162, 70, 18, hex("4a7a78"), INK); rect(96, 163, 66, 2, hex("74a89c")); box(90, 168, 10, 24, hex("3c6664"), INK); box(158, 168, 10, 24, hex("3c6664"), INK)
    box(99, 178, 60, 10, hex("5a8e88"), INK); line(129, 163, 129, 187, INK)
    box(104, 168, 11, 10, hex("e0a83c"), INK); rect(107, 171, 4, 4, hex("f8d890")); box(146, 169, 10, 9, hex("b5544c"), INK)
    for _, i in ipairs({ 94, 161 }) do rect(i, 190, 4, 2, INK) end
    box(84, 106, 14, 18, hex("f3ead7"), INK); rect(85, 107, 12, 4, hex("c8483c")); for j = 113, 121, 3 do for i = 86, 95, 3 do px(i, j, INK) end end
    disc(160, 112, 7, INK); disc(160, 112, 6, hex("f3ead7")); line(160, 112, 157, 109, INK); line(160, 112, 160, 108, INK)
    -- The good cabinet, and every photograph that matters.
    box(178, 152, 54, 40, WOOD, INK); rect(179, 153, 52, 2, WOOD_L); for _, i in ipairs({ 181, 206 }) do box(i, 158, 23, 30, hex("3a2c30"), INK) end
    for j = 0, 1 do for i = 0, 3 do disc(185 + i * 5, 168 + j * 13, 2, hex(j == 0 and "f3ead7" or "b4dcd0")); rect(209 + i * 5, 164 + j * 13, 3, 6, hex(SPINES[i + j * 3 + 1])) end rect(182, 172 + j * 13, 46, 1, WOOD_L) end
    box(184, 138, 18, 14, hex("8a6a50"), INK); rect(186, 140, 8, 9, hex("4c3926")); for j = 141, 148, 2 do line(186, j, 193, j, WOOD_L) end; disc(198, 143, 2, hex("f2c45a")); line(188, 137, 196, 128, INK)
    box(214, 142, 8, 10, hex("f2c45a"), INK); rect(216, 139, 4, 3, hex("f2c45a")); rect(213, 151, 10, 1, INK)
    photo(176, 100, 26, 20, { BAPAK, IBU, RAKA, ADIK }); photo(206, 96, 14, 16, { BAPAK, IBU }); photo(222, 104, 12, 14, { RAKA }); photo(206, 116, 14, 14, { RAKA, ADIK })
    -- Stairs to the upper floor, climbing to the right, with a cupboard below.
    for s = 0, 10 do
      local x, y = 250 + s * 7, 186 - s * 9
      rect(x, y, 8 + (10 - s) * 7, 9, hex("b98a5c")); rect(x, y, 8, 2, hex("e0b888")); line(x, y, x, y + 8, INK); line(x, y - 1, x + 7, y - 1, INK)
    end
    for y = 110, 191 do for x = 251, 328 do if y > 197 - math.floor((x - 250) / 7) * 9 + 4 then if (x // 9) % 2 == 0 then px(x, y, hex("a47a50")) end end end end
    box(292, 160, 24, 32, hex("8a5a3c"), INK); rect(310, 175, 2, 3, hex("f2c45a")); line(328, 96, 328, 191, INK)
    for s = 0, 10, 2 do line(253 + s * 7, 185 - s * 9, 253 + s * 7, 163 - s * 9, WOOD_D); line(254 + s * 7, 185 - s * 9, 254 + s * 7, 163 - s * 9, WOOD_L) end
    for q = 0, 2 do line(250, 166 + q, 326, 68 + q, q == 1 and WOOD_L or INK) end
    rect(320, 60, 12, 18, hex("1d1a2c")); rect(318, TOP - 10, 14, 10, WOOD_D)
    between(336)
    -- Where everyone ends up after dinner: rug, television, fan.
    rect(350, 193, 76, 6, hex("8f3f4a")); rect(354, 194, 68, 1, hex("e0a83c")); rect(354, 197, 68, 1, hex("e0a83c"))
    box(396, 170, 40, 22, WOOD, INK); rect(397, 171, 38, 2, WOOD_L); box(400, 176, 14, 12, hex("3a2c30"), INK); box(418, 176, 14, 12, WOOD_D, INK)
    box(400, 144, 32, 24, hex("34333b"), INK); box(402, 146, 28, 19, hex("4a78a0"), INK); rect(403, 157, 26, 7, hex("5a8a56")); disc(416, 156, 3, hex("f3ead7")); rect(404, 148, 8, 2, hex("bfe0ee")); rect(414, 168, 4, 2, INK)
    line(409, 143, 403, 134, INK); line(421, 143, 428, 133, INK)
    photo(352, 104, 30, 22, { BAPAK, IBU, RAKA, ADIK }); box(392, 106, 18, 14, hex("f3ead7"), INK); line(394, 117, 400, 110, hex("4f8a86")); line(400, 110, 407, 117, hex("4f8a86")); disc(404, 110, 1, hex("e0a83c"))
    box(414, 104, 20, 18, hex("f3ead7"), INK); disc(424, 112, 4, hex("c8586a")); rect(422, 117, 5, 3, hex("6ab0c8"))
    -- A low table for homework.
    box(369, 180, 24, 4, WOOD_L, INK); line(371, 184, 371, 191, INK); line(390, 184, 390, 191, INK); rect(372, 177, 8, 3, hex("f3ead7")); rect(382, 176, 5, 4, hex("b5544c"))
    -- Her stool.
    box(352, 178, 16, 14, hex("c8586a"), INK); rect(353, 179, 14, 2, hex("f0a0a8")); for i = 355, 366, 4 do line(i, 182, i, 190, hex("963f52")) end
    between(440)
    -- Kitchen.
    for j = 120, 156, 9 do for i = 452, 558, 9 do box(i, j, 9, 9, (i + j) % 2 == 0 and hex("dcebe4") or hex("c4dad2"), hex("a8c4bc")) end end
    nightWindow(516, 98, 26, 22, "e0a83c", "f8d070")
    box(453, 134, 22, 58, hex("e4e8ea"), INK); line(454, 154, 473, 154, INK); rect(470, 142, 2, 8, hex("8b8f9a")); rect(470, 158, 2, 10, hex("8b8f9a")); rect(456, 138, 5, 4, hex("c8586a")); rect(462, 144, 5, 5, hex("f2c45a"))
    box(480, 100, 30, 4, WOOD, INK); for i = 0, 3 do box(482 + i * 7, 94, 6, 6, hex(SPINES[i + 1]), INK) end
    line(480, 112, 510, 112, INK); for i, l in ipairs({ 8, 11, 7, 10 }) do line(477 + i * 7, 112, 477 + i * 7, 112 + l, hex("8b8f9a")); disc(477 + i * 7, 113 + l, 2, hex("6d7280")) end
    box(506, 164, 52, 28, hex("8fb0ac"), INK); rect(505, 162, 54, 4, hex("e8dcc0")); rect(505, 161, 54, 1, INK); for _, i in ipairs({ 509, 526, 543 }) do box(i, 170, 14, 19, hex("a8c8c0"), INK); rect(i + 11, 178, 1, 3, INK) end
    box(512, 157, 24, 5, hex("4a4652"), INK); box(510, 150, 12, 7, hex("8b8f9a"), INK); rect(511, 151, 10, 1, hex("c6c9d0")); rect(508, 152, 2, 1, INK); for i = 513, 520, 3 do px(i, 157, hex("6ac0f0")) end
    box(540, 151, 14, 11, hex("f3ead7"), INK); rect(542, 148, 10, 3, hex("c6c9d0")); rect(551, 156, 1, 1, hex("c8483c"))
    -- Dinner, kept under a cover.
    hangLamp(130); hangLamp(300 - 70); hangLamp(388); hangLamp(494)
    bawah_extra()
    under()
  end

  -------------------------------------------------------------- upstairs

  local function poster(x, y, w, h, c) box(x, y, w, h, hex(c), INK); px(x + w // 2, y + 1, hex("c8483c")) end

  local function atas()
    shell({ { 16, 224, "a8c0cc", "8aa4b4", "7c94a4" }, { 240, 96, "e8cfa4", "c8aa7c", "a8b89c" }, { 336, 224, "f0c8c0", "d8a8a4", "c89a9c" } })
    boards("b98a5c", "946a44")
    ---- Raka's room.
    bed(22, "3f5f8a", "7a9ac4", "f3ead7")
    poster(24, 94, 42, 34, "f8f0d8")
    local ink, red = hex("2f3a5c"), hex("b5443c")
    text(29, 98, "A", ink); square(33, 97, ink); text(37, 98, "+", ink); text(41, 98, "B", ink); square(45, 97, ink); text(49, 98, "=", ink); text(53, 98, "C", ink); square(57, 97, ink)
    line(32, 122, 56, 122, ink); line(32, 122, 32, 106, ink); line(32, 106, 56, 122, red); rect(33, 119, 3, 1, ink); rect(35, 119, 1, 3, ink)
    poster(69, 100, 37, 27, "2c4a44"); local chalk = hex("e4f0e4")
    text(72, 104, "F'(X)=2X", chalk); line(74, 121, 100, 121, hex("8ab4a4")); line(86, 111, 86, 124, hex("8ab4a4")); for i = -6, 6 do px(86 + i, 122 - (i * i) // 4, hex("f2c45a")) end
    -- A shelf of kites he never threw away.
    line(40, 152, 47, 140, INK); for j = 0, 12 do local half = j < 5 and j or (12 - j) * 5 // 7; rect(44 - half, 138 + j, half * 2 + 1, 1, hex(j < 5 and "e0704c" or "f2c45a")) end; line(44, 138, 44, 150, INK); line(44, 151, 50, 160, hex("e0704c"))
    nightWindow(114, 104, 30, 34, "36626a", "5a8e94")
    shelf(150, 112, 34, 80, 5)
    box(155, 109, 8, 3, hex("6b4630"), INK); rect(158, 104, 2, 5, hex("c99a30")); box(155, 97, 8, 8, hex("f2c45a"), INK); rect(157, 99, 1, 4, hex("fff3c4"))
    disc(174, 104, 5, INK); disc(174, 104, 4, hex("4f7a9a")); rect(172, 101, 3, 3, hex("6a9a48")); rect(175, 105, 2, 2, hex("6a9a48")); rect(171, 110, 7, 2, INK)
    -- Desk: monitor, keys, mouse, lamp, cup, loose paper.
    box(188, 168, 50, 5, WOOD_L, INK); line(190, 173, 190, 191, INK); line(191, 173, 191, 191, WOOD_D); box(220, 173, 16, 19, WOOD, INK); line(221, 182, 234, 182, INK); rect(227, 177, 3, 1, hex("f2c45a")); rect(227, 186, 3, 1, hex("f2c45a"))
    box(198, 144, 28, 19, hex("34333b"), INK); box(200, 146, 24, 14, hex("20304a"), INK); rect(210, 163, 4, 3, INK); rect(206, 166, 12, 2, INK)
    for j, w in ipairs({ 9, 14, 6, 12 }) do rect(202 + (j % 2) * 2, 146 + j * 3, w, 1, hex(({ "7ae0a0", "7ac4d8", "f2c45a", "e8fbff" })[j])) end
    rect(199, 166, 1, 1, INK); rect(201, 167, 14, 1, hex("e8e2d4")); rect(220, 166, 3, 2, hex("e8e2d4"))
    line(231, 167, 231, 154, INK); line(231, 154, 226, 150, INK); rect(222, 148, 7, 4, hex("e0a83c")); rect(223, 152, 5, 1, hex("fff3c4")); rect(228, 167, 7, 1, INK)
    box(191, 162, 5, 6, hex("b5544c"), INK); rect(215, 167, 5, 1, hex("f8f0d8"))
    poster(190, 92, 46, 24, "22304a"); local cyan = hex("7ac4d8")
    text(194, 96, "> HELLO", hex("7ae0a0")); text(194, 103, "WORLD.", hex("7ae0a0")); box(225, 98, 9, 10, hex("3f5f8a"), cyan); for i = 226, 233, 3 do line(i, 95, i, 97, cyan); line(i, 108, i, 110, cyan) end; px(224, 101, cyan); px(224, 104, cyan)
    poster(190, 120, 46, 18, "f8f0d8"); text(194, 124, "SIN", ink); square(206, 123, ink); text(210, 124, "+COS", ink); square(226, 123, ink); text(194, 131, "=1", ink); for i = 0, 26 do px(206 + i, 132 + math.floor(math.sin(i / 3) * 2.4 + 0.5), red) end
    chair(196, "4f6e62")
    -- What he has not tidied up.
    box(112, 176, 15, 16, hex("6c8a5a"), INK); rect(114, 182, 11, 7, hex("4f6e44")); line(116, 175, 122, 175, INK)
    rect(136, 189, 11, 3, hex("b5544c")); rect(139, 187, 6, 2, hex("d0705c")); line(136, 191, 146, 191, INK)
    photo(52, 138, 16, 14, { RAKA, ADIK }); between(236)
    ---- Landing: the way down, and the balcony door.
    box(250, 188, 36, 4, hex("1d1a2c"), INK); for i = 250, 284, 6 do line(i, 168, i, 190, WOOD_D); line(i + 1, 168, i + 1, 190, WOOD_L) end; box(248, 165, 40, 4, WOOD, INK)
    for s = 0, 2 do rect(256 + s * 8, 194 + s * 4, 26 - s * 8, 3, hex("6b4630")) end
    box(298, 126, 26, 66, hex("3f6f78"), INK); box(301, 130, 20, 36, hex("26305a"), INK); line(311, 130, 311, 165, INK); for i = 0, 4 do px(303 + i * 4, 134 + (i * 7) % 16, hex("f4e8b0")) end; box(301, 150, 20, 16, hex("1f2344"), INK); for i = 304, 318, 5 do px(i, 157, hex("f4d492")) end; rect(318, 170, 3, 3, hex("f2c45a"))
    photo(256, 108, 24, 20, { IBU, RAKA, ADIK }); box(262, 136, 12, 9, hex("f3ead7"), INK); line(264, 142, 271, 138, hex("c8586a"))
    between(332)
    ---- His sister's room.
    bed(486, "c8586a", "f0a0a8", "f8e0a0")
    nightWindow(436, 104, 30, 34, "e0a83c", "f8d070")
    box(350, 168, 46, 5, hex("f3ead7"), INK); line(352, 173, 352, 191, INK); line(393, 173, 393, 191, INK); box(380, 173, 14, 12, hex("f0a0a8"), INK); rect(386, 178, 2, 2, INK)
    for i, c in ipairs({ "c8483c", "e0a83c", "5f8055", "4f7a9a", "8a5a9a" }) do line(354 + i * 2, 167, 353 + i * 2, 158 + i % 2, hex(c)) end; box(354, 162, 13, 6, hex("6ab0c8"), INK); rect(370, 166, 12, 2, hex("ffffff")); line(372, 166, 379, 166, hex("c8586a"))
    line(388, 167, 388, 156, INK); rect(384, 153, 9, 4, hex("c8586a")); rect(385, 157, 7, 1, hex("fff3c4")); chair(358, "e0a83c")
    -- Her drawings: a train, the sea, two people with a kite.
    for _, d in ipairs({ { 350, 98, 26, 20 }, { 380, 94, 24, 18 }, { 408, 98, 22, 24 }, { 384, 116, 20, 18 }, { 352, 122, 24, 18 } }) do box(d[1], d[2], d[3], d[4], hex("fbf6e8"), INK); rect(d[1] + d[3] // 2 - 1, d[2] - 1, 3, 2, hex("f2c45a")) end
    rect(354, 108, 18, 5, hex("4f8a86")); for i = 356, 370, 4 do rect(i, 109, 2, 2, hex("f3ead7")) end; line(353, 114, 373, 114, INK)
    rect(383, 104, 18, 5, hex("4f7a9a")); disc(396, 100, 2, hex("e0a83c")); line(384, 106, 390, 106, hex("f3ead7"))
    rect(413, 112, 2, 6, hex("2f3a5c")); rect(418, 114, 2, 4, hex("c8586a")); line(415, 112, 423, 104, INK); rect(422, 102, 3, 3, hex("e0704c"))
    disc(394, 124, 4, hex("5f8055")); rect(393, 127, 2, 4, WOOD_D); for i = 0, 4 do line(356 + i * 4, 136, 358 + i * 4, 126 + i % 2 * 3, hex(SPINES[i + 1])) end
    shelf(404, 148, 28, 44, 2)
    -- A cat made of cloth, and a jar of beads.
    box(472, 182, 10, 10, hex("e0a83c"), INK); px(474, 185, INK); px(478, 185, INK); px(472, 181, INK); px(481, 181, INK); px(473, 181, hex("e0a83c")); px(480, 181, hex("e0a83c")); rect(475, 188, 3, 1, hex("b5544c"))
    for i = 486, 554, 8 do line(i, 92, i + 4, 96, INK); line(i + 4, 96, i + 8, 92, INK); for q = 0, 3 do rect(i + 1 + q // 2, 95 + q, 6 - q, 1, hex(SPINES[i // 8 % 8 + 1])) end end
    photo(508, 112, 22, 18, { IBU, ADIK }); box(538, 110, 12, 16, hex("c4dcd6"), INK); line(541, 121, 546, 114, hex("ffffff"))
    hangLamp(86); hangLamp(290); hangLamp(446)
    atas_extra()
    under()
  end

  -------------------------------------------------------------- morning

  -- Only the glass, to be laid over the night outside.
  local function dayGlass(x, y, w, h)
    for j = 0, h - 1 do rect(x, y + j, w, 1, hex(j < h // 3 and "8fcdf0" or (j < 2 * h // 3 and "bfe4f6" or "fbe8c0"))) end
    disc(x + 4, y + h // 3, 3, hex("fff3a8"))
    rect(x + w // 2 + 2, y + 6, 8, 3, hex("ffffff")); rect(x + w // 2 + 4, y + 4, 4, 2, hex("ffffff"))
    for i = 0, w - 1 do local top = y + h - 8 + math.abs((i % 10) - 5) // 2; rect(x + i, top, 1, y + h - top, hex("b5644c")); px(x + i, top, hex("d88a68")) end
    for i = 3, w - 4, 9 do disc(x + i, y + h - 9, 2, hex("5c9452")) end
  end
  local function pane(x, y, w, h) dayGlass(x + 4, y + 1, w - 8, h - 2); line(x + w // 2, y, x + w // 2, y + h - 1, INK) end

  k.save("pagi_bawah", W, 240, { { "jendela", function() pane(110, 108, 34, 32); pane(516, 98, 26, 22) end } })
  k.save("pagi_atas", W, 240, { { "jendela", function()
    pane(114, 104, 30, 34); pane(436, 104, 30, 34)
    dayGlass(301, 131, 20, 34); line(311, 130, 311, 165, INK)
  end } })
  k.save("sarapan", 48, 34, { { "meja", function()
    box(0, 14, 48, 5, WOOD_L, INK); rect(1, 15, 46, 1, hex("e0b888")); box(4, 19, 4, 15, WOOD, INK); box(40, 19, 4, 15, WOOD, INK)
    -- Fried rice with an egg on each plate, a teapot, glasses, a basket of crackers.
    for _, x in ipairs({ 2, 33 }) do
      rect(x, 12, 13, 2, hex("f3ead7")); rect(x + 2, 9, 9, 3, hex("d8943c")); rect(x + 3, 8, 7, 1, hex("e8ac50")); rect(x + 4, 7, 5, 2, hex("fbfbf0")); rect(x + 6, 7, 2, 1, hex("f2b020")); line(x, 14, x + 12, 14, INK)
    end
    box(18, 5, 9, 9, hex("5a8a9e"), INK); rect(21, 3, 3, 2, INK); line(27, 7, 29, 5, INK); line(17, 8, 15, 10, INK)
    box(28, 8, 4, 6, hex("c8783c"), INK); rect(29, 9, 2, 1, hex("f3d8a8"))
    px(20, 1, hex("e8e8f0")); px(22, 0, hex("e8e8f0")); px(8, 5, hex("e8e8f0")); px(39, 4, hex("e8e8f0"))
  end } })
  -- Lunch: three plates of rice, a bowl of tamarind soup with corn in it, fried tempeh, chilli paste.
  k.save("makan_siang", 48, 34, { { "meja", function()
    box(0, 14, 48, 5, WOOD_L, INK); rect(1, 15, 46, 1, hex("e0b888")); box(4, 19, 4, 15, WOOD, INK); box(40, 19, 4, 15, WOOD, INK)
    for _, x in ipairs({ 1, 17, 34 }) do
      rect(x, 12, 13, 2, hex("f3ead7")); line(x, 14, x + 12, 14, INK)
      rect(x + 2, 8, 9, 4, hex("fbfbf0")); rect(x + 3, 7, 7, 1, hex("fbfbf0")); px(x + 4, 9, hex("e4dccb")); px(x + 8, 10, hex("e4dccb"))
      rect(x + 8, 10, 4, 2, hex("c8843c")); px(x + 9, 10, hex("e8a858"))
    end
    -- The soup bowl, steaming, in the middle.
    box(19, 5, 11, 8, hex("f3ead7"), INK); rect(20, 6, 9, 2, hex("d8803c")); px(22, 6, hex("f2c45a")); px(26, 7, hex("7cb050")); px(24, 6, hex("7cb050"))
    rect(19, 12, 11, 1, hex("5a8a9e"))
    px(23, 3, hex("e8e8f0")); px(25, 1, hex("e8e8f0")); px(24, 2, hex("e8e8f0")); px(22, 0, hex("e8e8f0"))
    -- The mortar of chilli, a plate of tempeh, glasses.
    box(2, 9, 7, 5, hex("7a6a60"), INK); rect(3, 9, 5, 2, hex("c8302c")); px(5, 9, hex("e86850"))
    box(36, 10, 8, 4, hex("f3ead7"), INK); rect(37, 8, 3, 2, hex("c8843c")); rect(40, 8, 3, 2, hex("e8a858"))
    box(31, 8, 4, 6, hex("bfe0ee"), INK); rect(32, 10, 2, 3, hex("e8f4f8"))
  end } })
  k.save("rumah_bawah", W, 240, { { "ruang", bawah } })
  k.save("rumah_atas", W, 240, { { "ruang", atas } })
  k.save("meja_makan", 34, 34, { { "meja", function()
    -- Stands in front of the people, with the cover over tonight's dinner.
    box(0, 14, 34, 5, WOOD_L, INK); rect(1, 15, 32, 1, hex("e0b888")); box(3, 19, 4, 15, WOOD, INK); box(27, 19, 4, 15, WOOD, INK)
    for j = 0, 8 do local half = math.floor(math.sqrt(81 - (8 - j) * (8 - j)) + 0.5); rect(15 - half, 5 + j, half * 2 + 1, 1, j % 2 == 0 and hex("e8785c") or hex("c8483c")) end
    rect(14, 3, 3, 2, INK); rect(5, 13, 21, 1, INK); box(27, 8, 5, 6, hex("bfe0ee"), INK)
  end } })
end

dofile(app.fs.joinPath(DIR, "../../station_arunika/source/build_city.lua"))
