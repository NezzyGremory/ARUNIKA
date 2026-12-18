-- Indomaret Point at night, laid out after the picture the project owner gave: the leaning
-- totem and its blue board, the striped fascia with the name plate, the canopy and its lamps,
-- the banner, posters, the shop behind glass, bins, crates, the bicycle shelter and the car park.
-- The banner's cheerful figure is our own, a shopping basket, not the chain's mascot.
local RED, RED_D, RED_L = "d8242e", "96182c", "f2584e"
local BLUE, BLUE_D, BLUE_L = "1c56c8", "143a8c", "4c86ec"
local YEL, YEL_D, YEL_L = "f8b81c", "c07c18", "ffe06a"
local WALL, WALL_D, WALL_L, WALL_X = "8d8fae", "65688c", "b9bbd2", "41446a"
local CREAM = { "f2e0b0", "ecd096", "e4bc7c", "d8a468", "9a6a50" }
local INK = "15122a"

-- The name in slanting bold letters: six dots for small letters, nine with a stem.
local NAMA = {
  I = { "#####", "####.", ".##..", ".##..", ".##..", ".##..", ".##..", ".##..", "####." },
  n = { "##.##.", "###.##", "##..##", "##..##", "##..##", "##..##" }, o = { ".####.", "##..##", "##..##", "##..##", "##..##", ".####." },
  d = { "....##", "....##", "....##", ".#####", "##..##", "##..##", "##..##", "##..##", ".#####" },
  m = { "#######.", "##.##.##", "##.##.##", "##.##.##", "##.##.##", "##.##.##" }, a = { ".####.", "....##", ".#####", "##..##", "##..##", ".#####" },
  r = { "##.##", "####.", "##...", "##...", "##...", "##..." }, e = { ".####.", "##..##", "######", "##....", "##..##", ".####." },
  t = { ".##..", ".##..", "#####", ".##..", ".##..", ".##..", ".##..", "..###" },
}
local TITIK = {
  P = { "#######.", "########", "###..###", "###..###", "###..###", "########", "#######.", "###.....", "###.....", "###.....", "###....." },
  o = { ".######.", "########", "###..###", "###..###", "###..###", "###..###", "########", ".######." }, i = { "###", "###", "###", "###", "###", "###", "###", "###" },
  n = { "#######.", "########", "###..###", "###..###", "###..###", "###..###", "###..###", "###..###" },
  t = { ".###..", ".###..", "######", "######", ".###..", ".###..", ".###..", ".###..", ".#####", "..####" },
}

return function(T, piece)
  local mix = T.mix
  -- The dots of a word, slanted one to the right every `lean` rows up.
  local function dots(font, word, lean)
    local out, x = {}, 0
    for n = 1, #word do
      local g = font[word:sub(n, n)]
      for j, row in ipairs(g) do for i = 1, #row do
        if row:sub(i, i) == "#" then local up = #g - j; out[#out + 1] = { x + i - 1 + up // lean, -up, word:sub(n, n), n } end
      end end
      x = x + #g[1] + 1
    end
    return out, x - 1
  end
  local function tulis(K, at, x, foot, colour, edge)
    if edge then for _, p in ipairs(at) do for a = -1, 1 do for b = -1, 1 do K.px(x + p[1] + a, foot + p[2] + b, edge) end end end end
    for _, p in ipairs(at) do K.px(x + p[1], foot + p[2], type(colour) == "function" and colour(p) or colour) end
  end
  -- The plate: a white lozenge ringed in red, yellow under it, the name, then "Point" hanging low.
  local function merek(K, x, y, w, h)
    local cx, cy = x + w / 2, y + h / 2
    local function inside(i, j, grow)
      local u, v = math.abs(i - cx) / (w / 2 + grow), math.abs(j - cy) / (h / 2 + grow)
      return u <= 1 and v <= 0.98 - 0.28 * u ^ 2.2
    end
    for j = y - 4, y + h + 5 do for i = x - 4, x + w + 4 do
      if inside(i, j, 3) then K.px(i, j, INK) end
    end end
    for j = y - 3, y + h + 3 do for i = x - 3, x + w + 3 do
      if inside(i, j, 2) then K.px(i, j, "f6f4ee"); K.nyala(i, j, 1, 1) end
      if inside(i, j, 1) then K.px(i, j, j > cy and RED_D or RED) end
      if inside(i, j, -1) then K.px(i, j, j > y + h * 0.82 and YEL or j > y + h * 0.7 and "e8e6ee" or "fdfbf2") end
    end end
    local name, nw = dots(NAMA, "Indomaret", 3)
    tulis(K, name, math.floor(cx - nw / 2) - 1, y + math.floor(h * 0.62), function(p) return p[4] == 4 and (p[2] < -2 and RED_L or RED) or (p[2] < -5 and BLUE_L or BLUE) end)
    local pt, pw = dots(TITIK, "Point", 4)
    local px, pf = math.floor(x + w - pw - 5), y + h + 7
    tulis(K, pt, px, pf, function(p) return p[2] < -7 and BLUE_L or p[2] > -2 and BLUE_D or BLUE end, "f6f4ee")
    for _, p in ipairs(pt) do K.nyala(px + p[1] - 1, pf + p[2] - 1, 3, 3) end
    for a = 0, 2 do for b = 0, 2 do K.px(px + 20 + a, pf - 11 + b, b == 0 and RED_L or RED) end end
  end
  -- Small letters; on a leaning board they are kept for last, so that each stays whole.
  local function teks(K, x, y, s, c)
    if K.teks then K.teks[#K.teks + 1] = { x, y, s, c } else T.mini(K, x, y, s, c) end
  end
  -- The same mark where there is room for small letters only.
  local function merek_kecil(K, x, y)
    K.rect(x + 1, y, 39, 11, RED); K.rect(x, y + 1, 41, 9, RED); K.rect(x + 1, y + 1, 39, 9, "fdfbf2"); K.rect(x + 1, y + 9, 39, 1, RED_D)
    teks(K, x + 3, y + 2, "Indomaret", BLUE)
    for a = -1, 1 do for b = -1, 1 do teks(K, x + 20 + a, y + 11 + b, "Point", "fdfbf2") end end
    teks(K, x + 20, y + 11, "Point", BLUE)
  end
  -- Our basket: round eyes, a grin, a thumb up.
  local function keranjang(K, x, y)
    K.line(x + 3, y + 5, x + 6, y, RED_D); K.line(x + 12, y + 5, x + 9, y, RED_D); K.rect(x + 6, y, 4, 1, RED_D)
    for j = 0, 10 do local i = j // 4; K.rect(x + i, y + 5 + j, 16 - i * 2, 1, j < 2 and RED_L or j > 8 and RED_D or RED) end
    for _, e in ipairs({ 4, 9 }) do K.rect(x + e, y + 7, 3, 4, "fdfbf2"); K.rect(x + e + 1, y + 8, 2, 2, INK) end
    K.rect(x + 5, y + 12, 6, 2, INK); K.rect(x + 6, y + 12, 4, 1, "fdfbf2")
    K.rect(x + 16, y + 7, 2, 4, YEL_L); K.rect(x + 15, y + 9, 3, 3, YEL)
  end
  local function rak(K, x, y, w, h, rows, head)
    local each = h // rows
    K.rect(x - 1, y - 1, w + 2, h + 3, "4c5474"); K.rect(x, y, w, h, "b0a890")
    if head then K.rect(x, y - 5, w, 4, head); K.rect(x, y - 5, w, 1, mix(head, "ffffff", 0.4)); K.rect(x, y - 2, w, 1, mix(head, INK, 0.3)) end
    for r = 1, rows do
      local foot = y + r * each - 1
      K.rect(x, foot - each + 2, w, 2, "6a5a58")
      T.barang(K, x + 1, foot, w - 2, each - 2)
      K.rect(x, foot, w, 1, "f0ead8"); for i = 2, w - 4, 6 do K.rect(x + i, foot, 3, 1, i % 4 == 0 and RED or YEL) end
    end
    K.rect(x - 1, y + h + 1, w + 2, 2, "343a58")
  end

  ---------------------------------------------------------------- outside
  piece("indomaret", 410, 182, function(K)
    ---- the wall behind, its parapet and the pipes
    T.plester(K, 69, 24, 292, 60, WALL, 14); K.rect(69, 24, 292, 1, INK); K.rect(69, 25, 292, 2, WALL_L); K.rect(69, 27, 292, 1, WALL_D)
    K.rect(69, 24, 1, 60, INK); K.rect(360, 24, 1, 60, INK)
    for _, x in ipairs({ 178, 187 }) do K.rect(x, 12, 6, 13, INK); K.rect(x + 1, 13, 4, 12, WALL); K.rect(x + 1, 13, 1, 12, WALL_L); K.rect(x - 1, 11, 8, 3, INK); K.rect(x, 12, 6, 1, WALL_L) end
    for x = 80, 350, 45 do K.rect(x, 28, 1, 8, WALL_D) end
    ---- the fascia: three bands, lit, in panels
    K.rect(66, 35, 277, 33, INK); K.rect(67, 36, 275, 31, "d4d4e2"); K.rect(67, 36, 275, 1, "ffffff")
    for j = 0, 28 do for x = 69, 339 do
      local band, v = j // 10, j % 10
      local c = ({ RED, BLUE, YEL })[band + 1]
      local l, d = ({ RED_L, BLUE_L, YEL_L })[band + 1], ({ RED_D, BLUE_D, YEL_D })[band + 1]
      if v == 9 then c = "f6f4ee" elseif v == 0 then c = l elseif v > 6 then c = mix(c, d, 0.5) end
      -- Tubes behind it: brighter in the middle of each panel.
      local u = ((x - 69) % 42) / 42
      if v ~= 9 and v < 7 and math.abs(u - 0.5) < 0.24 and T.bayer(x, j) < 0.5 then c = mix(c, l, 0.45) end
      if (x - 69) % 42 == 0 then c = mix(c, INK, 0.45) elseif (x - 69) % 42 == 1 then c = mix(c, "ffffff", 0.35) end
      K.px(x, 38 + j, c)
    end end
    K.nyala(67, 36, 275, 31)
    merek(K, 232, 31, 78, 26)
    ---- the air conditioner on the roof
    T.balok(K, 344, 44, 27, 23, "a9aec6"); K.oval(353, 55, 7.5, 7.5, "3c4264"); K.oval(353, 55, 6, 6, "1e2140")
    for a = 0, 5 do K.line(353, 55, 353 + math.cos(a * 1.05) * 5, 55 + math.sin(a * 1.05) * 5, "5c6488") end
    for j = 48, 62, 2 do K.rect(363, j, 6, 1, "6a7090") end
    ---- canopy
    K.rect(51, 67, 334, 11, INK); K.rect(52, 68, 332, 9, WALL); K.rect(52, 68, 332, 2, WALL_L); K.rect(52, 74, 332, 3, WALL_D)
    for x = 90, 380, 48 do K.rect(x, 70, 1, 6, WALL_D) end
    for n = 1, 14 do local x = 54 + (n * 47) % 326; for j = 70, 72 + n % 5 do K.px(x, j, WALL_X, 0.5) end end
    -- The plate hangs in front of it.
    merek(K, 232, 31, 78, 26)
    K.rect(58, 78, 320, 6, "544e72"); K.rect(58, 78, 320, 1, "2c2a48")
    ---- the shop front: wall, then the room behind glass
    T.plester(K, 69, 84, 45, 88, "c8bfc4", 4); K.rect(69, 84, 1, 88, INK)
    for j = 84, 130 do for x = 70, 112 do if T.bayer(x, j) > (j - 84) / 46 then K.px(x, j, "fff0c8", 0.35) end end end
    T.plester(K, 337, 84, 24, 88, "c8bfc4", 3); K.rect(360, 84, 1, 88, INK)
    for j = 84, 130 do for x = 338, 359 do if T.bayer(x, j) > (j - 84) / 46 then K.px(x, j, "fff0c8", 0.35) end end end
    for j = 84, 171 do for x = 114, 336 do
      local t = (j - 84) / 88
      local v = t < 0.42 and 1 + t * 1.6 or t > 0.83 and 2 + (t - 0.83) * 6 or 1.7
      K.px(x, j, CREAM[math.max(1, math.min(5, math.floor(v + T.bayer(x, j))))])
    end end
    -- Tubes on the ceiling, running back to one point.
    for _, l in ipairs({ { 122, 148 }, { 162, 178 }, { 203, 208 }, { 246, 238 }, { 288, 270 }, { 326, 298 } }) do
      for s = 0, 14 do local t = s / 14; local x = l[1] + (l[2] - l[1]) * t; local w = math.floor(6 - 4 * t); K.rect(math.floor(x - w / 2), 86 + s, w, 1, "ffffff") end
    end
    K.rect(114, 103, 223, 2, "f4ead0"); K.rect(114, 105, 223, 3, RED); K.rect(114, 108, 223, 3, BLUE); K.rect(114, 111, 223, 2, YEL); K.rect(114, 113, 223, 1, YEL_D)
    rak(K, 176, 118, 104, 36, 4)
    rak(K, 118, 118, 22, 30, 3); K.rect(116, 150, 26, 20, "4c5474"); K.rect(117, 151, 24, 2, "a9aec6"); K.rect(120, 138, 9, 12, "343a58"); K.rect(121, 140, 7, 3, "e87838"); K.rect(131, 142, 8, 8, "c8323c"); K.rect(132, 143, 6, 2, "f0ece0")
    K.rect(114, 162, 223, 10, CREAM[3]); for x = 116, 336, 9 do K.line(x, 162, x + (x - 225) // 14, 171, CREAM[4]) end; K.rect(114, 166, 223, 1, CREAM[4])
    rak(K, 174, 126, 30, 40, 4, RED); rak(K, 250, 126, 30, 40, 4, BLUE)
    rak(K, 207, 132, 12, 31, 4, YEL); rak(K, 236, 132, 12, 31, 4, YEL)
    rak(K, 314, 120, 21, 46, 5, BLUE); rak(K, 283, 120, 8, 44, 5)
    K.rect(222, 152, 10, 9, "6a80b8"); K.rect(223, 153, 8, 2, "a0b8e8"); K.rect(221, 149, 1, 12, "343a58"); K.px(223, 162, INK); K.px(230, 162, INK)
    for _, x in ipairs({ 180, 258 }) do K.rect(x, 108, 16, 10, "fdfbf2"); K.rect(x + 1, 109, 14, 3, RED); K.rect(x + 1, 113, 14, 4, YEL); K.rect(x + 4, 114, 8, 1, BLUE) end
    -- Glass: a pale slant across each pane and a low sheen of the street.
    for _, p in ipairs({ { 118, 20 }, { 186, 12 }, { 244, 16 }, { 300, 12 } }) do for j = 84, 168 do for i = 0, p[2] do
      local x = p[1] + i + (168 - j) // 3
      if x > 114 and x < 336 and (i < 2 or i > 4) and T.bayer(x, j) < 0.6 then K.px(x, j, "ffffff", 0.2) end
    end end end
    for j = 160, 170 do for x = 115, 336 do if (x // 7 + j) % 5 == 0 then K.px(x, j, "7a8ad0", 0.3) end end end
    K.nyala(114, 84, 223, 88)
    ---- frames and doors
    local function tiang(x, w) K.rect(x, 84, w, 88, "4e5272"); K.rect(x, 84, 1, 88, "9ca2c4"); K.rect(x + w - 1, 84, 1, 88, INK); K.padam(x, 84, w, 88) end
    tiang(112, 3); tiang(138, 2); tiang(171, 3); tiang(226, 4); tiang(281, 3); tiang(335, 3)
    K.rect(114, 100, 222, 3, "4e5272"); K.rect(114, 100, 222, 1, "9ca2c4"); K.padam(114, 100, 222, 3)
    K.rect(112, 168, 226, 4, "4e5272"); K.rect(112, 168, 226, 1, "9ca2c4"); K.padam(112, 168, 226, 4)
    for _, x in ipairs({ 223, 231 }) do K.rect(x, 130, 2, 20, "e4e8f4"); K.rect(x + 1, 130, 1, 20, "6a7090") end
    K.rect(196, 101, 8, 1, "7ccc7c"); K.rect(252, 101, 8, 1, "7ccc7c")
    ---- the little window in the wall
    T.jendela(K, 78, 112, 22, 30, "8d8fae", "f4cf8c"); T.barang(K, 81, 126, 15, 6); T.barang(K, 81, 138, 15, 7)
    ---- canopy lamps and the light they throw down the wall
    for _, x in ipairs({ 64, 123, 192, 263, 311, 354 }) do
      K.rect(x - 7, 78, 15, 1, "2c2a48"); K.rect(x - 6, 79, 13, 3, "fff6d8"); K.rect(x - 5, 80, 11, 1, "ffffff"); K.nyala(x - 6, 79, 13, 3)
      for j = 0, 13 do for i = -5 - j // 2, 5 + j // 2 do if T.bayer(x + i, j) < 0.5 - j / 30 then K.px(x + i, 84 + j, "fff2c0", 0.5) end end end
    end
    ---- banner, strung from two cords
    K.line(72, 84, 75, 88, INK); K.line(190, 82, 187, 87, INK)
    for x = 74, 188 do
      local sag = math.floor(math.sin((x - 74) / 114 * 3.14) * 3 + 0.5)
      for j = 0, 24 do
        local c = j < 1 and "ffffff" or j > 21 and (j > 22 and BLUE or RED) or "f4f0ea"
        local fold = math.sin(x * 0.21) + math.sin(x * 0.083 + 1)
        if fold < -0.9 and j < 22 then c = "d8d2dc" elseif fold > 1.2 and j < 22 then c = "ffffff" end
        K.px(x, 87 + sag + j, c)
      end
      K.px(x, 87 + sag + 25, INK, 0.5)
    end
    merek_kecil(K, 78, 91); T.mini(K, 122, 93, "Lebih Dekat", BLUE); T.mini(K, 122, 102, "Lebih Hemat", BLUE); keranjang(K, 168, 93)
    K.nyala(74, 88, 115, 27)
    ---- posters on the glass
    local function poster(x, y, w, h, c)
      K.rect(x - 1, y - 1, w + 2, h + 2, INK); K.rect(x, y, w, h, c); K.rect(x, y, w, 1, mix(c, "ffffff", 0.4)); K.rect(x, y + h - 1, w, 1, mix(c, INK, 0.5)); K.nyala(x - 1, y - 1, w + 2, h + 2)
    end
    poster(139, 118, 33, 42, BLUE)
    T.mini(K, 146, 121, "Bayar", "ffffff"); T.mini(K, 142, 129, "Apa Saja", "ffffff"); T.mini(K, 144, 137, "di Sini!", "ffffff")
    for k = 0, 2 do K.rect(142 + k * 10, 147, 8, 7, "fdfbf2"); K.rect(143 + k * 10, 148, 6, 3, ({ RED, YEL, "3c9458" })[k + 1]); K.rect(143 + k * 10, 152, 5, 1, BLUE_D) end
    K.rect(141, 157, 29, 1, BLUE_L)
    poster(285, 108, 42, 52, "221a26"); K.rect(286, 109, 40, 1, "6a4a30")
    T.mini(K, 298, 112, "Kopi", "ffffff"); T.mini(K, 288, 120, "Indomaret", "ffffff"); T.mini(K, 295, 128, "Point!", "ffffff")
    for j = 0, 13 do local i = j // 5; K.rect(299 + i, 141 + j, 14 - i * 2, 1, "f4f0ea"); K.px(299 + i, 141 + j, "ffffff"); K.px(312 - i, 141 + j, "b8a8a0") end
    K.oval(305.5, 141, 7, 2, "f4f0ea"); K.oval(305.5, 141, 5.5, 1.2, "5a3020"); K.rect(301, 146, 10, 3, RED); K.rect(302, 147, 8, 1, "ffffff"); K.rect(301, 149, 10, 1, YEL)
    for _, e in ipairs({ { 297, 296 }, { 313, 315 } }) do K.rect(e[1], 143, 2, 1, "f4f0ea"); K.rect(e[2], 144, 1, 4, "f4f0ea"); K.rect(e[1], 148, 2, 1, "f4f0ea") end
    for k = 0, 2 do K.px(302 + k * 3, 138 - k % 2, "c8b8b0"); K.px(303 + k * 3, 136 - k % 2, "8a7a78") end
    for k = 0, 8 do K.rect(287 + k * 4, 156 + k % 2, 2, 1, "8a5638") end
    ---- step
    K.rect(60, 172, 322, 10, INK); K.rect(61, 172, 320, 3, "b4adc0"); K.rect(61, 172, 320, 1, "ece2d8"); K.rect(61, 175, 320, 6, "6c6888"); for x = 80, 370, 31 do K.rect(x, 175, 1, 6, "4c4a6c") end
    for x = 115, 330 do if T.bayer(x, 173) < 0.6 then K.px(x, 173, "fff0c8"); K.px(x, 174, "f4cf8c") end end
    ---- bins
    for k, c in ipairs({ { YEL, YEL_D, YEL_L }, { BLUE, BLUE_D, BLUE_L } }) do
      local x = 72 + (k - 1) * 17
      K.rect(x, 151, 16, 28, INK); K.rect(x + 1, 152, 14, 26, c[1]); K.rect(x + 1, 152, 2, 26, c[3]); K.rect(x + 12, 152, 3, 26, c[2]); K.rect(x + 1, 175, 14, 3, c[2])
      K.rect(x - 1, 145, 18, 8, INK); K.rect(x, 146, 16, 5, c[1]); K.rect(x, 146, 16, 1, c[3]); K.rect(x + 3, 148, 10, 3, INK)
      K.rect(x + 4, 158, 8, 8, "f4f0ea"); K.rect(x + 5, 159, 6, 4, c[2]); K.rect(x + 5, 164, 6, 1, "8d8fae"); K.rect(x + 2, 179, 3, 2, INK); K.rect(x + 11, 179, 3, 2, INK)
    end
    ---- crates, two stacks on their trolleys
    for s = 0, 1 do
      local x = 322 + s * 25
      for r = 0, 2 do
        local y = 142 + r * 11
        K.rect(x, y, 23, 11, INK); K.rect(x + 1, y + 1, 21, 9, BLUE); K.rect(x + 1, y + 1, 21, 2, BLUE_L); K.rect(x + 1, y + 8, 21, 2, BLUE_D)
        K.rect(x + 7, y + 3, 9, 2, INK)
        for i = 2, 18, 4 do K.rect(x + i, y + 6, 3, 1, BLUE_D); K.px(x + i, y + 4, BLUE_D) end
        K.rect(x + 1, y + 1, 1, 9, BLUE_L); K.rect(x + 21, y + 1, 1, 9, BLUE_D)
      end
      K.rect(x, 175, 23, 3, "343a58"); K.oval(x + 4, 179, 1.6, 1.6, INK); K.oval(x + 18, 179, 1.6, 1.6, INK); K.padam(x, 142, 23, 40)
    end
    ---- bicycle shelter
    T.plester(K, 373, 126, 35, 48, "6c6888", 3); K.rect(373, 126, 35, 1, WALL_L)
    for k = 0, 5 do K.line(349, 98 - k, 404, 92 - k, k == 5 and "e0e4f4" or k == 0 and INK or (k % 2 == 0 and "6a7cae" or "8fa0cc")) end
    K.line(350, 99, 366, 92, INK); K.rect(396, 93, 5, 86, INK); K.rect(397, 93, 3, 86, "9096b8"); K.rect(397, 93, 1, 86, "c8ccdf"); K.rect(393, 177, 11, 5, INK); K.rect(394, 178, 9, 3, WALL)
    K.rect(388, 150, 2, 26, "343a58"); K.rect(383, 158, 2, 18, "343a58")
    ---- the totem: posts and planter
    for _, x in ipairs({ 16, 32 }) do K.rect(x, 110, 9, 58, INK); K.rect(x + 1, 110, 7, 58, "a4a8c4"); K.rect(x + 1, 110, 2, 58, "dcdeec"); K.rect(x + 6, 110, 2, 58, "6a6e94") end
    local function miring(w, h, x, y, lean, paint)
      local B = T.canvas(w, h); B.teks = {}; paint(B)
      for j = 0, h - 1 do for i = 0, w - 1 do
        local c = B.get(i, j)
        if c then local yy = y + j + math.floor(i * lean); K.px(x + i, yy, c); K.nyala(x + i, yy, 1, 1) end
      end end
      for _, t in ipairs(B.teks) do
        local i = t[1]
        for n = 1, #t[3] do i = T.mini(K, x + i, y + t[2] + math.floor((i + 1) * lean), t[3]:sub(n, n), t[4]) + 1 - x end
      end
    end
    K.rect(0, 2, 4, 36, "41446a"); K.rect(0, 2, 1, 36, INK)
    miring(52, 41, 2, 0, 0.13, function(B)
      B.rect(0, 0, 52, 41, INK); B.rect(1, 1, 50, 39, "c8cade"); B.rect(1, 1, 50, 1, "ffffff")
      for j = 0, 36 do
        local c = j < 8 and RED or j < 10 and "f6f4ee" or j < 21 and BLUE or j < 23 and "f6f4ee" or YEL
        B.rect(3, 2 + j, 46, 1, (j == 0 or j == 10 or j == 23) and mix(c, "ffffff", 0.3) or c)
      end
      merek_kecil(B, 5, 9)
    end)
    K.rect(5, 45, 3, 79, BLUE_D); K.rect(4, 45, 1, 79, INK)
    miring(48, 79, 7, 44, 0.06, function(B)
      B.rect(0, 0, 48, 79, INK); B.rect(1, 1, 46, 77, "9cb4ec"); B.rect(2, 2, 44, 75, BLUE)
      for k = 0, 3 do
        local y = 2 + k * 19
        B.rect(2, y, 44, 1, BLUE_L); B.rect(2, y + 17, 44, 1, BLUE_D); if k > 0 then B.rect(2, y - 1, 44, 1, "c8d8fa") end
      end
      local w = "ffffff"
      B.oval(9, 11, 4.5, 4.5, w); B.oval(9, 11, 3, 3, BLUE); B.rect(9, 8, 1, 4, w); B.rect(9, 11, 3, 1, w)
      teks(B, 22, 4, "24", w); teks(B, 20, 11, "Jam", w)
      B.rect(5, 25, 9, 10, w); B.rect(6, 26, 7, 4, BLUE); B.rect(7, 27, 5, 2, "9cb4ec"); B.rect(7, 32, 5, 1, BLUE); teks(B, 20, 27, "ATM", w)
      B.rect(3, 48, 7, 1, w); for j = 0, 4 do B.rect(3 + j // 3, 49 + j, 7 - j // 3 * 2, 1, j % 2 == 0 and w or "9cb4ec") end; B.line(4, 47, 6, 44, w); B.line(8, 47, 6, 44, w); teks(B, 13, 46, "Minimart", w)
      B.rect(5, 66, 9, 8, w); B.rect(4, 64, 11, 3, w); B.rect(9, 64, 1, 10, BLUE); B.rect(5, 67, 9, 1, BLUE); B.px(7, 62, w); B.px(8, 63, w); B.px(11, 62, w); B.px(10, 63, w); teks(B, 20, 66, "Point", w)
    end)
    K.rect(0, 162, 63, 20, INK)
    for r = 0, 2 do for i = -1, 5 do
      local x = i * 13 + r % 2 * 6
      for a = 0, 11 do for b = 0, 4 do if x + a >= 1 and x + a < 62 then K.px(x + a, 164 + r * 6 + b, b == 0 and "a8a4bc" or b == 4 and "565278" or "7c789a") end end end
    end end
    K.rect(0, 161, 63, 3, "b9b5c8"); K.rect(0, 161, 63, 1, "dcd8e4")
    local daun = dofile(ENV .. "/shared/source/daun.lua")(K, T.rnd)
    for _, b in ipairs({ { 9, 154, 11, 8 }, { 26, 151, 13, 10 }, { 43, 152, 12, 9 }, { 56, 156, 8, 6 } }) do daun.gumpal(b[1], b[2], b[3], b[4], -0.2) end
    for k = 0, 18 do local x, y = 3 + (k * 23) % 57, 147 + (k * 7) % 13; K.px(x + 1, y, "d8dcf4"); K.px(x, y + 1, "c8cce8"); K.px(x, y, k % 4 == 0 and "ffe06a" or "ffffff") end
    K.padam(0, 140, 63, 42)
  end)

  ---------------------------------------------------------------- the car park in front of it
  piece("parkiran", 410, 12, function(K)
    for y = 0, 11 do for x = 0, 409 do
      local row = y // 4
      local u, v = (x + row * 9) % 19, y % 4
      local c = (u == 0 or v == 3) and "262446" or v == 0 and "5c5880" or "48456c"
      if ((x + row * 9) // 19 * 5 + row * 3) % 7 == 0 and c == "48456c" then c = "3e3b60" end
      if x > 70 then local d = math.abs((x - 225) / 165); if d < 1 and T.bayer(x, y) < (1 - d) * (0.62 - y / 30) then c = c == "262446" and "6a4c50" or "b08458" end end
      K.px(x, y, c)
    end end
    for _, x in ipairs({ 92, 154, 226, 300, 372 }) do for y = 0, 11 do
      local s = x + (11 - y) * (x < 226 and 1 or x == 226 and 0 or -1)
      K.rect(s, y, 4, 1, (y * 3 + x) % 7 == 0 and "a8a4bc" or "e4e2ee")
    end end
    for _, r in ipairs({ { 74, 24 }, { 102, 24 }, { 132, 30 }, { 170, 28 }, { 244, 30 }, { 286, 30 }, { 332, 36 } }) do
      K.rect(r[1], 0, r[2], 4, INK)
      for i = 0, r[2] - 1 do local c = (i // 6) % 2 == 0 and YEL or "2a2640"; K.px(r[1] + i, 0, mix(c, "ffffff", 0.3)); K.px(r[1] + i, 1, c); K.px(r[1] + i, 2, mix(c, INK, 0.35)) end
    end
  end)

  ---------------------------------------------------------------- inside, the whole screen
  piece("dalam", 426, 240, function(K)
    for y = 0, 191 do for x = 0, 425 do
      local v = 1.4 + y / 190 * 1.1 + math.abs(x - 213) / 300
      K.px(x, y, ({ "f6e8c4", "e9d4a6", "d6b988", "bd9a72" })[math.max(1, math.min(4, math.floor(v + T.bayer(x, y))))])
    end end
    for y = 0, 24 do for x = 0, 425 do local tile = ((x - 213) * 30 // (54 - y)) % 24 == 0 or y % 8 == 0; K.px(x, y, tile and "b8a68c" or "d9c8a4") end end
    for _, l in ipairs({ { 40, 70 }, { 130, 145 }, { 296, 281 }, { 386, 356 } }) do for s = 0, 22 do
      local t = s / 22
      local x, w = l[1] + (l[2] - l[1]) * t, math.floor(30 - 12 * t)
      K.rect(math.floor(x - w / 2), 1 + s, w, 1, s % 11 == 10 and "c8b088" or "fffbe8"); K.px(math.floor(x - w / 2) - 1, 1 + s, "a08a70")
    end end
    K.rect(0, 25, 426, 1, "8a7058"); K.rect(0, 26, 426, 6, RED); K.rect(0, 26, 426, 1, RED_L); K.rect(0, 32, 426, 6, BLUE); K.rect(0, 32, 426, 1, BLUE_L); K.rect(0, 38, 426, 5, YEL); K.rect(0, 43, 426, 1, YEL_D)
    rak(K, 6, 68, 76, 120, 6, RED); rak(K, 90, 68, 54, 120, 6, BLUE)
    for _, s in ipairs({ { 24, 40, "Hemat!" }, { 98, 38, "Point" } }) do T.balok(K, s[1], 50, s[2], 12, "fdfbf2"); T.mini(K, s[1] + 8, 53, s[3], s[1] == 24 and RED or BLUE) end
    -- the cold cabinet
    T.balok(K, 152, 54, 66, 138, "39406a"); K.rect(155, 57, 60, 8, "bfe8f4"); T.mini(K, 176, 58, "Dekat", BLUE)
    for d = 0, 1 do
      local x = 155 + d * 31
      K.rect(x, 67, 29, 118, "a8d8ee")
      for r = 0, 5 do
        local foot = 85 + r * 19
        K.rect(x, foot - 16, 29, 4, "dff4fa")
        for i = 0, 6 do
          local g = T.GOODS[(r * 3 + i // 2 + d * 2) % #T.GOODS + 1]
          local bx = x + 1 + i * 4
          K.rect(bx, foot - 9, 3, 9, g[1]); K.rect(bx, foot - 9, 1, 9, g[2]); K.rect(bx + 1, foot - 12, 1, 3, g[3]); K.rect(bx, foot - 13, 3, 1, "f0ece0"); K.rect(bx, foot - 6, 3, 3, "f0ece0")
        end
        K.rect(x, foot, 29, 2, "6a80a8"); K.rect(x, foot, 29, 1, "e4f0f8")
      end
      for j = 67, 184 do for i = 0, 5 do local gx = x + 4 + i + (184 - j) // 8; if gx < x + 29 and i ~= 2 then K.px(gx, j, "ffffff", 0.22) end end end
      K.rect(x + (d == 0 and 26 or 1), 112, 2, 26, "e4e8f4")
    end
    -- the coffee bar: boards, machine, cups
    T.balok(K, 236, 50, 186, 50, "231a20"); K.rect(238, 52, 182, 1, "6a4a30")
    local pt = dots(TITIK, "Point", 4)
    tulis(K, pt, 262, 69, function(p) return p[2] < -7 and "ffffff" or "f0e4cc" end); K.rect(282, 58, 3, 2, "f0e4cc"); T.mini(K, 306, 63, "Kopi", "f2c45a")
    for c = 0, 2 do for r = 0, 2 do K.rect(250 + c * 56, 77 + r * 6, 28 - (r * 5 + c * 3) % 9, 2, "c8b496"); K.rect(285 + c * 56, 77 + r * 6, 9, 2, "f2c45a") end end
    K.rect(236, 100, 190, 46, "8a6448"); for x = 236, 425, 21 do K.rect(x, 100, 1, 46, "6a4838"); K.rect(x + 1, 100, 1, 46, "a87c58") end
    for _, x in ipairs({ 262, 318, 374 }) do K.rect(x, 99, 1, 3, "3a2a28"); K.rect(x - 5, 101, 11, 4, "3c6a58"); K.rect(x - 7, 104, 15, 2, "2a4a40"); K.rect(x - 4, 106, 9, 2, "fffbe8") end
    T.balok(K, 250, 118, 46, 28, "8c2c36"); K.rect(254, 121, 38, 5, "d8dcea"); K.rect(256, 122, 10, 3, "3a4264"); for k = 0, 3 do K.px(271 + k * 5, 123, ({ "7ccc7c", "f0b428", "f06a5a", "ffffff" })[k + 1]) end
    K.rect(256, 130, 34, 13, "241820"); for _, x in ipairs({ 263, 280 }) do K.rect(x, 130, 5, 3, "c8ccdf"); K.rect(x + 1, 138, 5, 5, "f4f0ea"); K.rect(x + 2, 133, 1, 5, "6a3c28") end
    for k = 0, 4 do K.rect(252 + k * 8, 111, 6, 7, "f4f0ea"); K.rect(252 + k * 8, 113, 6, 2, k % 2 == 0 and RED or "3c6a58"); K.px(257 + k * 8, 112, "b8a8a0") end
    T.balok(K, 372, 122, 34, 24, "4e5272"); K.rect(375, 125, 28, 14, "9cd8ee"); K.rect(375, 125, 28, 3, "d8f2f8"); K.rect(377, 131, 14, 1, BLUE); K.rect(377, 134, 20, 1, BLUE); K.rect(409, 138, 12, 8, "343a58"); K.rect(410, 139, 10, 3, "7ccc7c")
    local P = {}
    for _, f in ipairs({ "rect", "oval", "px" }) do P[f] = function(x, ...) K[f](x - 18, ...) end end
    -- the one at the till, in the shop's blue
    P.rect(324, 126, 34, 21, INK); P.rect(325, 127, 32, 20, BLUE); P.rect(328, 125, 26, 1, INK); P.rect(328, 126, 26, 1, BLUE_L); P.rect(325, 127, 2, 20, BLUE_L); P.rect(354, 128, 3, 19, BLUE_D)
    P.rect(335, 125, 12, 4, "fdfbf2"); P.rect(339, 127, 4, 18, RED); P.rect(339, 127, 1, 18, RED_L); P.rect(346, 133, 8, 4, "fdfbf2"); P.rect(347, 134, 5, 1, BLUE)
    P.rect(337, 119, 8, 7, "b87a54"); P.oval(341, 110, 11, 11.5, INK); P.oval(341, 111, 9.5, 10, "d89a6e"); P.oval(338, 111, 5, 5, "e8b084")
    for j = 97, 106 do local w = math.floor(10.5 - (j < 100 and (100 - j) * 1.6 or 0)); P.rect(341 - w, j, w * 2, 1, j < 100 and "3a3048" or "1c1626") end
    P.rect(330, 106, 3, 6, "1c1626"); P.rect(349, 106, 3, 6, "1c1626"); for k = 0, 4 do P.rect(333 + k * 4, 106, 2, 1 + k % 2, "1c1626") end
    for _, x in ipairs({ 334, 345 }) do P.rect(x, 110, 4, 4, "fdfbf2"); P.rect(x, 110, 3, 4, INK); P.px(x, 110, "ffffff") end
    P.rect(338, 117, 6, 1, "8a3a34"); P.px(337, 116, "8a3a34"); P.px(344, 116, "8a3a34")
    -- the counter
    K.rect(240, 145, 186, 47, INK); K.rect(240, 145, 186, 4, "e8dcc8"); K.rect(240, 145, 186, 1, "fffbe8"); K.rect(241, 149, 185, 2, "8a7068"); K.rect(241, 151, 185, 41, BLUE)
    for x = 241, 425, 37 do K.rect(x, 151, 1, 41, BLUE_D); K.rect(x + 1, 151, 1, 41, BLUE_L) end
    K.rect(241, 166, 185, 4, RED); K.rect(241, 170, 185, 4, "f4f0ea"); K.rect(241, 174, 185, 4, YEL); K.rect(241, 186, 185, 6, "1a2440")
    K.rect(346, 135, 18, 10, "bfe8f4"); K.rect(346, 134, 18, 1, "ffffff"); for k = 0, 2 do K.oval(349 + k * 5, 142, 2, 1.6, "c8844a"); K.px(349 + k * 5, 141, "6a3c28") end
    -- tiles, with what stands above lying faintly in them
    for y = 192, 239 do for x = 0, 425 do
      local t = (y - 192) / 48
      local lane = (x - 213) / (1 + t * 0.9)
      local edge = math.floor(lane) % 32 == 0 or y == 198 or y == 208 or y == 222
      local up = K.get(x, 191 - (y - 192) * 2)
      K.px(x, y, edge and "b09c8c" or T.bayer(x, y) < 0.75 - t and "e6d6b8" or "d8c4a6")
      if up and not edge then K.px(x, y, string.format("%02x%02x%02x", up[1], up[2], up[3]), 0.2 * (1 - t)) end
    end end
  end)
end
