-- GARKA, the coffee house beside the campus gate. "garka_dalam" is the room, "garka_muka" the
-- front with clear openings, both 304 x 156: whoever sits inside goes between the two.
local canvas = dofile(ENV .. "/desa_pendek/source/kanvas.lua")
local daun = dofile(ENV .. "/shared/source/daun.lua")
local huruf = dofile(ENV .. "/shared/source/huruf.lua")
local INK = "211b28"
local CREAM, LIT, LOW, DEEP = "dfd6cc", "f4eee4", "c0b4b0", "8f8592"
local WOOD = { "32202a", "4a2c30", "633a36", "7e4c3e" }
local OAK = { "6e4634", "94643f", "b98652", "dcb078" }
local BULB = "fff3c4"
local CUP = {
  ".....w....w......", "....w....w.......", "....w....w.......", ".....w....w......", "......w....w.....", ".....w....w......", ".................",
  "wwwwwwwwwwwwww...", "wwwwwwwwwwwwwwww.", "wwwwwwbbwwwwww.ww", "wwwwwbbbbwwwww..w", "wwwwwbbbbwwwww.ww", "wwwwwwbbwwwwwwww.", ".wwwwwwwwwwwww...", "..wwwwwwwwwww....", "...wwwwwwwww.....", ".................", "wwwwwwwwwwwwwwww." }

return function(rnd)
  local out = {}
  local function piece(name, w, h, paint) local K = canvas(w, h); paint(K, daun(K, rnd)); out[#out + 1] = { name, K } end

  local function pendant(K, x, y, reach)
    K.line(x, 60, x, y, INK); K.rect(x - 1, y, 3, 2, INK); K.rect(x - 3, y + 2, 7, 2, "3a2c34"); K.rect(x - 5, y + 4, 11, 3, "3a2c34"); K.line(x - 4, y + 4, x - 2, y + 4, "8a6a5a"); K.rect(x - 4, y + 7, 9, 2, "f4d492"); K.rect(x - 2, y + 9, 5, 1, BULB)
    for j = 1, reach do for i = -(6 + j), 6 + j do if (i + j) % 2 == 0 then K.px(x + i, y + 9 + j, "ffdc94", 0.3 * (1 - j / reach)) end end end
  end
  local function jar(K, x, y, c, cap) K.rect(x, y - 6, 5, 6, c); K.rect(x, y - 7, 5, 1, cap or INK); K.line(x, y - 5, x, y - 2, "ffffff", 0.45); K.rect(x + 1, y - 4, 3, 2, "f0e4d0") end

  piece("garka_dalam", 304, 156, function(K, D)
    local X0, X1, FLOOR = 12, 260, 140
    K.rect(X0, 58, X1 - X0, 98, "b88a5c")
    -- Warm plaster above, boards below.
    for y = 62, FLOOR - 1 do for x = X0, X1 - 1 do K.px(x, y, y < 106 and "c49664" or (x % 8 == 0 and "7a5040" or "946446")) end end
    K.rect(X0, 106, X1 - X0, 2, OAK[4]); K.rect(X0, 58, X1 - X0, 5, "3a2a34")
    K.dither(X0, 63, X1 - X0, 8, "8a6450", 0.6); for _ = 1, 160 do K.px(X0 + rnd(X1 - X0), 70 + rnd(34), "b4865a") end
    K.rect(X0, FLOOR, X1 - X0, 16, "8e7266"); for x = X0 + 10, X1 - 1, 16 do K.line(x, FLOOR, x - 8, 155, "75594f") end; K.line(X0, FLOOR, X1 - 1, FLOOR, "5a4040"); K.line(X0, FLOOR + 6, X1 - 1, FLOOR + 6, "7e6258")
    -- Shelves over the bar and the menu beside them.
    for n, y in ipairs({ 80, 93 }) do K.rect(16, y, 74, 2, OAK[1]); K.line(16, y, 89, y, OAK[4]); K.rect(16, y + 2, 74, 1, "7a5848"); for i = 0, 10 do if (i * 3 + n) % 5 ~= 0 then jar(K, 18 + i * 6 + i // 4, y, ({ "7a3c30", "e8dcc8", "4f6f62", "c08a48", "5a4656" })[(i * 2 + n) % 5 + 1]) end end end
    K.box(96, 70, 52, 30, "26262e", OAK[1]); K.word3(100, 73, "MENU", "f4ecd8"); for i = 0, 5 do K.line(100, 81 + i * 3, 116 + i * 5 % 9, 81 + i * 3, i == 2 and "f0c070" or "b8b0a4"); K.line(126, 81 + i * 3, 134 + i * 3 % 7, 81 + i * 3, "b8b0a4"); K.px(142, 81 + i * 3, "f0c070") end
    -- Pictures, the clock, words on the wall, a shelf of books and a tall plant.
    K.box(156, 80, 18, 22, "f0e6d4", OAK[1]); K.oval(165, 90, 5, 5, "d88a4a"); K.rect(158, 94, 14, 6, "4f7a62"); K.box(178, 78, 14, 16, "2f5a50", OAK[1]); K.oval(185, 85, 3, 4, "f0c860"); K.solid(204, 92, 7, 7, "f4ecdc", INK); K.line(204, 92, 204, 88, INK); K.line(204, 92, 207, 94, INK)
    K.box(216, 72, 36, 26, OAK[1], INK); for r = 0, 1 do K.rect(217, 73 + r * 13, 34, 11, "4a3034"); for i = 0, 15 do if (i * 5 + r) % 11 ~= 0 then local h = 6 + i * 7 % 4; K.rect(218 + i * 2, 84 + r * 13 - h, 2, h, ({ "c85a48", "e0b860", "4f7f86", "8aa868", "e8dcc4", "7a5a86" })[(i * 5 + r * 2) % 6 + 1]) end end end
    D.lembar(246, 126, 26, 2.6, { -0.9, 0.8, -0.4, 0.35, 0 }); K.rect(240, 126, 13, 15, "e8e0d8"); K.rect(240, 126, 2, 15, "ffffff"); K.rect(250, 126, 3, 15, LOW)
    for _, x in ipairs({ 34, 72, 122, 165, 204, 240 }) do pendant(K, x, 66 + x * 7 % 9, 26) end
  end)

  -- The bar with all that stands on it, apart from the room so the barista can be behind it.
  -- Painted in the room's own places: its corner lies at 12, 88.
  piece("garka_bar", 100, 56, function(K)
    local put = K.px
    function K.px(x, y, c, amount) put(x - 12, y - 88, c, amount) end
    K.rect(14, 110, 96, 4, OAK[4]); K.rect(14, 113, 96, 1, INK); K.rect(14, 114, 96, 28, WOOD[3]); for x = 18, 98, 10 do K.rect(x, 117, 7, 21, WOOD[4]); K.line(x, 117, x + 6, 117, "9a6450"); K.rect(x + 6, 118, 1, 20, WOOD[2]) end; K.rect(14, 141, 96, 2, INK)
    K.box(20, 92, 30, 18, "c4c6d0", INK); K.rect(21, 93, 28, 3, "eef0f4"); K.rect(22, 98, 26, 2, "84869a"); for i = 0, 2 do K.rect(24 + i * 9, 100, 4, 2, INK); K.rect(25 + i * 9, 106, 4, 3, LIT); K.px(25 + i * 9, 104, "6a3c2c") end; K.px(23, 97, "e05848"); K.px(26, 97, "78c078"); for i = 0, 5 do K.rect(22 + i * 4, 89, 3, 3, i % 2 == 0 and LIT or "d8c8b8") end
    K.box(56, 95, 34, 15, "dce8e4", "5d5560"); K.rect(57, 102, 32, 1, "8d9a98"); for i = 0, 4 do K.oval(61 + i * 6, 100, 2.2, 1.5, ({ "d89a50", "8a5030", "e8c070", "c86a50", "d89a50" })[i + 1]); K.oval(61 + i * 6, 107, 2.2, 1.6, ({ "f0d8b0", "d89a50", "7a4434", "e8c070", "b06a3c" })[i + 1]) end; K.line(58, 96, 70, 96, "ffffff")
    K.box(94, 98, 12, 12, "3a3848", INK); K.rect(96, 100, 8, 4, "8cc0d8")
  end)

  -- One table for two, in front of whoever sits at it.
  piece("garka_meja", 34, 24, function(K) K.rect(0, 4, 34, 4, OAK[3]); K.line(0, 4, 33, 4, OAK[4]); K.line(0, 7, 33, 7, INK); K.rect(16, 8, 3, 14, INK); K.line(16, 8, 16, 20, "5a5060"); K.rect(10, 21, 15, 2, INK); K.rect(6, 0, 5, 4, LIT); K.px(11, 1, LIT); K.rect(7, 0, 3, 1, "6a3c2c"); K.rect(22, 1, 8, 3, "3a3848"); K.rect(23, 1, 6, 2, "9ac8dc") end)
  local function chair(K, x, base, flip)
    local function bar(a, b, c, d, col) K.line(flip and x + 14 - a or x + a, base - b, flip and x + 14 - c or x + c, base - d, col) end
    bar(1, 27, 3, 12, INK); bar(2, 27, 4, 12, "5c566c"); bar(5, 26, 5, 12, INK); bar(1, 27, 6, 27, INK); bar(2, 21, 5, 21, "5c566c"); bar(2, 17, 5, 17, "5c566c")
    for i = 0, 2 do bar(2, 12 - i, 14, 12 - i, i == 0 and "6f6880" or i == 1 and "3a3446" or INK) end
    bar(3, 9, 2, 0, INK); bar(6, 9, 6, 1, "3a3446"); bar(11, 9, 11, 1, "3a3446"); bar(13, 9, 14, 0, INK)
  end
  piece("kursi", 16, 28, function(K) chair(K, 0, 27) end)

  piece("garka_muka", 304, 156, function(K, D)
    -- Flat roof: cream parapet, a garden along it, then the dark board with the name.
    for i = 0, 37 do if i < 5 or i > 29 then D.gumpal(4 + i * 8, 24 + i % 2 * 2, 8, 6, 0.1) end end
    K.box(0, 29, 304, 23, CREAM, INK); K.rect(1, 30, 302, 3, LIT); K.rect(1, 48, 302, 3, LOW); for x = 24, 290, 38 do K.line(x, 33, x, 48, LOW) end
    for _, x in ipairs({ 12, 21, 252, 281, 296 }) do for y = 34, 38 + rnd(9) do if (x + y) % 2 == 0 then K.px(x, y, DEEP, 0.6) end end end
    for _, p in ipairs({ { 6, 38 }, { 16, 45 }, { 25, 36 }, { 262, 40 }, { 276, 47 }, { 290, 37 } }) do for j = 28, p[2] do K.px(p[1] + (j % 4 == 0 and 1 or 0), j, "29553a"); if j % 2 == 0 then K.px(p[1] - 1, j, "5c9747"); K.px(p[1] + 2, j + 1, "3c7341") end end end
    -- Board: planks, grain, a lit edge.
    K.rect(36, 4, 204, 46, INK); for r = 0, 5 do K.rect(37, 5 + r * 7, 202, 7, r % 2 == 0 and WOOD[2] or "532f33"); K.line(37, 5 + r * 7, 238, 5 + r * 7, WOOD[3]); for _ = 1, 9 do local x = 40 + rnd(180); K.line(x, 8 + r * 7, x + 5 + rnd(14), 8 + r * 7, WOOD[1]) end end
    K.rect(37, 47, 202, 2, WOOD[1]); K.line(37, 5, 238, 5, "8a5648")
    for j, row in ipairs(CUP) do for i = 1, #row do local c = row:sub(i, i); if c ~= "." then for a = 0, 1 do K.px(52 + i * 1.5 + a * 0.8, 7 + j * 1.9, c == "w" and "f4ead8" or WOOD[2]); K.px(52 + i * 1.5 + a * 0.8, 8 + j * 1.9, c == "w" and "f4ead8" or WOOD[2]) end end end end
    -- The name, every dot of the big face doubled in height and a half more in width.
    local x = 96
    for n = 1, 5 do
      local glyph = huruf.BESAR[("GARKA"):sub(n, n)]
      for pass = 1, 2 do for j = 0, 19 do for i = 0, 16 do
        local row = glyph[math.floor(j * 12 / 20) + 1]; local dot = row:sub(math.floor(i * 10 / 17) + 1, math.floor(i * 10 / 17) + 1)
        if dot == "#" then if pass == 1 then K.px(x + i + 1, 10 + j + 2, WOOD[1]); K.px(x + i + 1, 10 + j + 1, "b89c80") else K.px(x + i, 10 + j, j < 14 and "fbf2e0" or "ecdcc0") end end
      end end end
      x = x + 20
    end
    K.word3(108, 37, "COFFEE & MORE", "e8d4b0", 1); K.line(92, 39, 104, 39, "a8805c"); K.line(163, 39, 190, 39, "a8805c")
    -- Little lamps over the board.
    for _, at in ipairs({ 62, 138, 214 }) do K.line(at, 0, at, 3, INK); K.rect(at - 4, 0, 9, 3, INK); K.rect(at - 3, 3, 7, 1, BULB); for j = 1, 9 do for i = -(4 + j), 4 + j do if (i + j) % 2 == 0 then K.px(at + i, 4 + j, "ffe0a0", 0.28 * (1 - j / 10)) end end end end
    -- Eaves.
    K.rect(4, 52, 296, 6, "5a4a56"); K.line(4, 52, 299, 52, INK); K.line(4, 57, 299, 57, INK); for at = 20, 290, 30 do K.rect(at, 55, 5, 2, BULB) end

    -- Side walls and the glass bays. The panes are only tinted.
    K.box(0, 57, 13, 92, CREAM, INK); K.rect(1, 58, 2, 90, LIT); K.rect(9, 58, 3, 90, LOW)
    -- The right bay is panelled in wood and carries the neon cup.
    K.rect(259, 57, 41, 92, INK); for i = 0, 9 do K.rect(260 + i * 4, 58, 3, 90, i % 3 == 0 and WOOD[4] or WOOD[3]); K.line(260 + i * 4, 58, 260 + i * 4, 147, "97604a") end
    for j, row in ipairs(CUP) do for i = 1, #row do if row:sub(i, i) == "w" then K.px(270 + i, 74 + j, "ffd890") end end end; K.word3(270, 97, "KOPI", "ffd890", 1); for r = 1, 4 do K.oval(279, 88, 4 + r * 4, 5 + r * 4.5, "ffcc80", function(a, b) return (a + b) % 2 == 0 end, 0.1) end
    local function glass(x0, w) for y = 58, 141 do for i = x0, x0 + w - 1 do local d = (i + y * 0.75) % 66; K.px(i, y, d < 12 and "d8ecf840" or d > 16 and d < 20 and "d8ecf83c" or "bcd8ec12") end end end
    glass(13, 112); glass(125, 46); glass(171, 88)
    local function upright(at, w) K.rect(at, 58, w, 91, "2e2834"); K.line(at, 58, at, 148, "6a5c68"); K.rect(at + w - 1, 58, 1, 91, INK) end
    for _, at in ipairs({ 13, 49, 86, 169, 214, 256 }) do upright(at, 3) end
    K.rect(13, 71, 112, 2, "2e2834"); K.rect(171, 71, 88, 2, "2e2834")
    -- Double door with brass handles.
    upright(122, 4); upright(146, 3)
    K.rect(125, 58, 46, 3, "2e2834"); K.line(142, 98, 142, 118, "f0d080"); K.line(143, 98, 143, 118, "b08a3c"); K.line(152, 98, 152, 118, "f0d080"); K.line(153, 98, 153, 118, "b08a3c")
    K.box(126, 80, 19, 9, "8a3038", INK); K.word3(128, 82, "BUKA", "f8ecd8"); K.rect(126, 138, 20, 6, "3a303a"); K.rect(149, 138, 20, 6, "3a303a")
    -- Low wall under the bays, the step, the mat.
    for _, b in ipairs({ { 13, 109 }, { 172, 87 } }) do K.rect(b[1], 136, b[2], 13, CREAM); K.rect(b[1], 136, b[2], 2, LIT); K.line(b[1], 135, b[1] + b[2] - 1, 135, INK); K.rect(b[1], 145, b[2], 3, LOW) end
    K.rect(0, 148, 304, 8, "a89ca6"); K.rect(0, 148, 304, 2, "dcd2d4"); K.line(0, 147, 303, 147, INK); K.line(0, 155, 303, 155, INK); for at = 0, 303, 19 do K.line(at, 150, at, 154, "857a8c") end
    K.rect(128, 149, 40, 4, "5a3a38"); for i = 0, 39, 2 do K.px(128 + i, 150 + i % 4 // 2, "8a5c50") end
    for y = 148, 154 do for i = 14, 258 do if (i + y) % 2 == 0 then K.px(i, y, "ffd890", 0.3) end end end
  end)

  -- Table for the terrace under a white umbrella, with room for a guest at either side.
  piece("payung", 84, 88, function(K)
    local C = 42
    K.rect(C - 1, 8, 3, 78, INK); K.rect(C, 8, 1, 78, "b8b0b4"); K.oval(C, 3, 1.6, 2, INK)
    for y = 4, 23 do
      local half = math.floor(((y - 4) / 19) ^ 0.75 * 40 + 1)
      for i = -half, half do
        local u = i / half; local rib = math.floor((u + 1) * 3)
        local c = rib == 0 and "fffaf0" or rib == 1 and "f4ecdf" or rib == 2 and "fffaf0" or rib == 3 and "e4d9cf" or rib == 4 and "d6cac6" or "c2b5b8"
        if math.abs((u + 1) * 3 - math.floor((u + 1) * 3 + 0.5)) < 0.06 then c = "b8abb0" end
        K.px(C + i, y, math.abs(i) >= math.min(half, math.floor(((y - 5) / 19 > 0 and (y - 5) / 19 or 0) ^ 0.75 * 40 + 2)) and INK or c)
      end
    end
    for i = -40, 40 do local fold = (i + 40) % 14; K.px(C + i, 24, "cabeba"); K.px(C + i, 25, fold == 0 and INK or i < 0 and "ece2d6" or "bfb2b4"); K.px(C + i, 26, fold < 2 and INK or i < 0 and "e0d4ca" or "b0a3a8"); K.px(C + i, 27, INK) end
    K.word3(C - 10, 19, "GARKA", "7e4c3e")
    K.rect(C - 17, 68, 35, 4, OAK[3]); K.line(C - 17, 68, C + 17, 68, OAK[4]); K.line(C - 17, 71, C + 17, 71, INK); K.rect(C - 8, 84, 17, 4, INK); K.line(C - 7, 84, C + 7, 84, "5a5060")
    K.rect(C - 12, 64, 5, 4, LIT); K.px(C - 7, 65, LIT); K.rect(C - 11, 64, 3, 1, "6a3c2c"); K.rect(C + 7, 62, 4, 6, "c88850"); K.rect(C + 7, 61, 4, 1, "eaf4f4"); K.line(C + 10, 58, C + 9, 61, "d04a44")
  end)

  piece("papan_menu", 42, 52, function(K)
    K.line(3, 2, 0, 51, INK); K.line(38, 2, 41, 51, INK); K.rect(3, 46, 3, 6, INK); K.rect(36, 46, 3, 6, INK)
    K.box(2, 0, 38, 47, OAK[2], INK); K.line(3, 1, 38, 1, OAK[4]); K.line(3, 1, 3, 45, OAK[3]); K.box(5, 4, 32, 39, "24252d", OAK[1]); for _ = 1, 30 do K.px(7 + rnd(28), 6 + rnd(35), "33343e") end
    K.word3(9, 7, "GOOD", "f6eeda"); K.word3(9, 15, "COFFEE", "f0c070"); K.word3(9, 23, "GOOD", "f6eeda"); K.word3(8, 31, "MOOD:)", "f6eeda"); K.line(9, 38, 30, 38, "8a7a70")
  end)

  -- The sign on its own post beside the house.
  piece("papan_gantung", 42, 112, function(K)
    K.rect(2, 2, 4, 110, WOOD[2]); K.rect(2, 2, 1, 110, WOOD[4]); K.rect(1, 2, 1, 110, INK); K.rect(6, 2, 1, 110, INK); K.rect(0, 8, 42, 4, INK); K.rect(1, 9, 40, 2, WOOD[3]); K.line(6, 20, 14, 12, INK); K.rect(0, 106, 8, 6, INK); K.rect(1, 1, 6, 2, INK)
    for _, x in ipairs({ 13, 36 }) do K.line(x, 12, x, 16, INK) end
    K.box(9, 16, 32, 42, WOOD[2], INK); K.rect(10, 17, 30, 1, WOOD[4]); K.rect(10, 17, 1, 40, WOOD[3]); K.rect(12, 19, 26, 36, WOOD[1]); K.rect(13, 20, 24, 34, WOOD[2])
    for j, row in ipairs(CUP) do for i = 1, #row do local c = row:sub(i, i); if c == "w" then K.px(16 + i, 21 + j, "f4ead8") end end end
    K.word3(16, 45, "GARKA", "f4ead8")
  end)
  return out
end
