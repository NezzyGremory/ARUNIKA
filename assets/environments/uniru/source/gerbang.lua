-- The entrance of Universitas Arunika: the name wall under its green and gold arch, pillars,
-- fence, gate leaves, the boom, the guard's post, boards, banners and flags.
local canvas = dofile(ENV .. "/desa_pendek/source/kanvas.lua")
local daun = dofile(ENV .. "/shared/source/daun.lua")
local huruf = dofile(ENV .. "/shared/source/huruf.lua")
local L = dofile(ENV .. "/uniru/source/lambang.lua")
local INK = "241f33"
local CREAM, LIT, LOW, DEEP = "e6dacb", "f8f0e2", "cdbfb6", "a2949c"
local G = { "173c34", "1f5c48", "2a7358", "48987a", "86c4a0" }
local GOLD = { "8a5f2c", "c08a34", "e6b844", "f8e08a" }
local IRON, IRON_LIT = "24253a", "565a78"

return function(rnd)
  local out = {}
  local function piece(name, w, h, paint) local K = canvas(w, h); paint(K, daun(K, rnd)); out[#out + 1] = { name, K } end
  local function grain(K, x, y, w, h) for _ = 1, w * h // 70 do K.px(x + rnd(w), y + rnd(h), rnd(3) == 0 and LIT or LOW, 0.8) end end
  -- Plastered wall with light from the left and damp at the foot.
  local function wall(K, x, y, w, h)
    K.box(x, y, w, h, CREAM, INK); K.line(x + 1, y + 1, x + 1, y + h - 2, LIT); K.rect(x + w - 4, y + 1, 3, h - 2, LOW); grain(K, x + 2, y + 2, w - 6, h - 4)
    for i = x + 1, x + w - 2 do local up = 2 + (i * 7 % 5); for j = 1, up do if (i + j) % 2 == 0 then K.px(i, y + h - 1 - j, DEEP, 0.55) end end end
  end
  local function pillar(K, x, y, w, h)
    wall(K, x, y + 6, w, h - 6); K.box(x - 2, y, w + 4, 5, LIT, INK); K.line(x - 1, y + 3, x + w, y + 3, LOW); K.box(x - 1, y + 4, w + 2, 4, LOW, INK)
    K.rect(x + 3, y + 13, w - 6, 2, G[3]); K.rect(x + 3, y + 15, w - 6, 1, GOLD[3])
    K.box(x - 1, y + h - 9, w + 2, 9, LOW, INK); K.line(x, y + h - 8, x + w, y + h - 8, LIT)
  end

  -- The landmark, 224 x 188 and the same on both sides of its middle: 112.
  piece("gapura", 224, 188, function(K, D)
    local C = 112
    -- Wings that step down to the pillars.
    wall(K, 22, 100, 20, 88); wall(K, 182, 100, 20, 88)
    K.box(20, 97, 24, 5, LIT, INK); K.box(180, 97, 24, 5, LIT, INK)
    -- The arch: rim, bevel, gold line, then the lattice against the dark.
    local W, H, foot = 98, 98, 99
    for y = 0, H - 1 do for x = -W // 2, W // 2 do
      local s = L.dalam(x, y, W, H, 0.36)
      if s then
        local at = foot - y
        local left = x < 0
        if s > 0.965 then K.px(C + x, at, INK)
        elseif s > 0.90 then K.px(C + x, at, left and G[4] or G[3])
        elseif s > 0.80 then K.px(C + x, at, left and G[3] or G[2])
        elseif s > 0.765 then K.px(C + x, at, G[1])
        elseif s > 0.725 then K.px(C + x, at, left and GOLD[2] or GOLD[3])
        else
          local k = L.kisi(x, y - 44, 13)
          local shade = y / H
          if k then K.px(C + x, at, k == 2 and (x * 0.6 - y * 0.4 < -14 and GOLD[4] or GOLD[3]) or GOLD[2])
          else K.px(C + x, at, (L.kisi(x - 1, y - 43, 13)) and "14202c" or shade > 0.5 and "34404c" or "2a3040") end
        end
      end
    end end
    -- The joint of the rim, and a finial.
    K.line(C, 2, C, 12, G[1]); K.rect(C - 1, 0, 3, 3, GOLD[3]); K.px(C - 1, 0, GOLD[4])
    -- Green beam the arch stands on, with a row of small gold diamonds.
    K.box(56, 88, 112, 15, G[2], INK); K.rect(57, 89, 110, 2, G[4]); K.rect(57, 100, 110, 2, G[1])
    for i = 0, 9 do local x = 63 + i * 11; K.px(x, 93, GOLD[3]); K.rect(x - 1, 94, 3, 1, GOLD[3]); K.rect(x - 2, 95, 5, 1, GOLD[4]); K.rect(x - 1, 96, 3, 1, GOLD[2]); K.px(x, 97, GOLD[2]) end
    -- The name wall.
    K.box(34, 102, 156, 7, LIT, INK); K.line(35, 107, 188, 107, LOW)
    wall(K, 38, 108, 148, 80)
    K.rect(39, 109, 146, 3, LOW); K.line(44, 115, 179, 115, LOW); K.line(44, 116, 179, 116, LIT); K.line(44, 115, 44, 180, LOW); K.line(179, 115, 179, 180, LIT)
    L.lambang(K, C, 111, 25)
    local function word(y, s, set)
      local x = C - huruf.lebar(s, set) // 2
      huruf.tulis(K, x + 1, y + 1, s, set, LIT); huruf.tulis(K, x + 1, y, s, set, "a7b7a0"); huruf.tulis(K, x, y, s, set, function(j, n) return j <= n // 3 and G[3] or G[2] end)
    end
    word(139, "UNIVERSITAS", huruf.KECIL); word(151, "ARUNIKA", huruf.BESAR)
    pillar(K, 4, 92, 18, 96); pillar(K, 202, 92, 18, 96)
    -- Shade of the trees has dried in patches on the plaster.
    for _, p in ipairs({ { 52, 126, 10, 7 }, { 170, 122, 12, 8 }, { 164, 140, 7, 5 }, { 60, 140, 6, 4 } }) do K.oval(p[1], p[2], p[3], p[4], "8f86a4", function(a, b) return (a + b) % 2 == 0 or rnd(3) > 0 end, 0.22) end
    -- The stone bed along its foot.
    for i = 0, 18 do D.gumpal(40 + i * 8, 173 + i % 2 * 2, 8, 5, 0.1) end
    for _ = 1, 20 do D.kembang(40 + rnd(144), 169 + rnd(6), ({ "e0843c", "f2b84a", "f4f0e0" })[rnd(3) + 1]) end
    K.rect(30, 177, 164, 11, INK); K.rect(31, 177, 162, 2, "d8ccc8"); K.line(31, 179, 192, 179, "7c7486")
    for row = 0, 1 do for i = 0, 13 do local x = 31 + i * 13 + row * 6 - 6; local a, b = math.max(31, x), math.min(192, x + 11); if b > a then K.rect(a, 180 + row * 4, b - a + 1, 3, ({ "a89cae", "9a8fa2", "b4a9b4" })[(i * 2 + row) % 3 + 1]); K.line(a, 180 + row * 4, b, 180 + row * 4, "c6bcc6") end end end
  end)

  piece("pilar", 24, 90, function(K) pillar(K, 3, 0, 18, 90) end)
  -- A lantern for the top of a pillar.
  piece("lentera", 12, 16, function(K) K.rect(5, 0, 2, 2, INK); K.rect(2, 2, 8, 2, INK); K.box(2, 4, 8, 9, "f4d492", INK); K.rect(4, 6, 4, 5, "fff3c4"); K.rect(5, 4, 1, 8, IRON); K.rect(1, 13, 10, 3, INK); K.line(2, 13, 9, 13, IRON_LIT) end)

  -- Fence: iron bars with gold tips on a low wall. 64 wide, joins its neighbour.
  local function bars(K, x0, x1, top, bottom, every)
    for x = x0, x1, every do K.rect(x, top + 3, 2, bottom - top - 3, IRON); K.line(x, top + 4, x, bottom - 1, IRON_LIT); K.px(x, top + 2, GOLD[3]); K.px(x + 1, top + 2, GOLD[2]); K.px(x, top + 1, GOLD[4]) end
  end
  piece("pagar_besi", 64, 64, function(K)
    bars(K, 2, 63, 0, 48, 6); for _, y in ipairs({ 8, 40 }) do K.rect(0, y, 64, 2, IRON); K.line(0, y, 63, y, IRON_LIT) end
    for x = 5, 63, 12 do K.oval(x, 13, 1.6, 1.6, GOLD[2]); K.px(x, 12, GOLD[4]) end
    K.rect(0, 46, 64, 18, CREAM); K.rect(0, 46, 64, 1, INK); K.rect(0, 47, 64, 2, LIT); K.rect(0, 49, 64, 1, DEEP); K.rect(0, 50, 64, 1, LOW); K.rect(0, 57, 64, 2, G[3]); grain(K, 0, 51, 64, 10)
    for i = 0, 63 do for j = 1, 2 + i * 5 % 4 do if (i + j) % 2 == 0 then K.px(i, 63 - j, DEEP, 0.6) end end end; K.rect(0, 63, 64, 1, INK)
  end)
  -- Solid boundary wall with panels, for where the fence ends.
  piece("tembok", 64, 64, function(K)
    K.rect(0, 8, 64, 56, CREAM); K.rect(0, 4, 64, 5, LIT); K.rect(0, 3, 64, 1, INK); K.rect(0, 8, 64, 1, DEEP); K.rect(0, 9, 64, 2, LOW); grain(K, 0, 12, 64, 48)
    K.box(6, 18, 52, 30, "dccfc2", DEEP); K.line(7, 47, 57, 47, LIT); K.line(57, 19, 57, 47, LIT)
    for i = 0, 3 do local x = 14 + i * 12; for k = 0, 4 do K.line(x - k, 33 - 4 + k, x + k, 33 - 4 + k, G[3]); K.line(x - k, 33 + 5 - k, x + k, 33 + 5 - k, G[2]) end; K.rect(x - 1, 33, 3, 2, GOLD[3]) end
    K.rect(0, 54, 64, 3, G[3]); for i = 0, 63 do for j = 1, 2 + i * 5 % 5 do if (i + j) % 2 == 0 then K.px(i, 63 - j, DEEP, 0.6) end end end; K.rect(0, 63, 64, 1, INK)
  end)
  -- One leaf of the big gate, standing open.
  piece("daun_gerbang", 40, 78, function(K)
    for i = 0, 6 do local x = 2 + i * 6; local top = 8 - math.floor(i * 0.9); K.rect(x, top, 2, 75 - top, IRON); K.line(x, top + 1, x, 74, IRON_LIT); K.px(x, top - 1, GOLD[4]); K.px(x + 1, top - 1, GOLD[2]) end
    for _, y in ipairs({ 14, 44, 72 }) do K.rect(0, y, 40, 3, IRON); K.line(0, y, 39, y, IRON_LIT) end
    for y = -8, 8 do for x = -8, 8 do local s = L.dalam(x, y + 8, 17, 17, 0.42); if s and s > 0.8 then K.px(20 + x, 36 - y, GOLD[3]) elseif s then K.px(20 + x, 36 - y, G[2]) end end end
    K.rect(0, 5, 2, 73, INK); K.rect(38, 0, 2, 78, INK)
  end)
  -- The boom: its housing, and the arm on its own so that it can be raised.
  piece("palang_tiang", 14, 36, function(K) K.box(1, 2, 12, 34, "e0a838", INK); K.rect(2, 3, 2, 32, "f8dc80"); K.rect(10, 3, 2, 32, "a87428"); K.rect(3, 0, 8, 3, INK); K.rect(5, 1, 3, 1, "e05040"); K.box(3, 15, 8, 6, "f4f0e0", INK); K.rect(4, 17, 6, 1, G[2]); K.rect(0, 33, 14, 3, INK) end)
  piece("palang_lengan", 88, 8, function(K)
    for x = 0, 87 do local red = x // 11 % 2 == 0; K.px(x, 1, INK); K.px(x, 2, red and "f07060" or "ffffff"); K.px(x, 3, red and "d0403c" or "f0ecf0"); K.px(x, 4, red and "a02c38" or "c4bccc"); K.px(x, 5, INK) end
    K.rect(0, 1, 1, 5, INK); K.rect(87, 1, 1, 5, INK); K.rect(84, 5, 2, 3, INK)
  end)

  -- The guard's post. The windows are open: the room is a piece of its own behind them.
  piece("pos_dalam", 92, 98, function(K)
    K.rect(6, 24, 80, 46, "4c5a70"); K.rect(6, 24, 80, 6, "323c54"); K.rect(8, 34, 22, 14, "d8d4c8"); K.rect(10, 36, 18, 1, "7a7c90"); for i = 0, 3 do K.rect(10, 38 + i * 2, 10 + i * 3 % 7, 1, "9a9cae") end
    K.rect(66, 32, 14, 10, G[2]); K.rect(68, 34, 10, 6, G[4]); K.rect(38, 24, 16, 2, "fff3c4"); for j = 1, 8 do for i = -j, j do if (i + j) % 2 == 0 then K.px(46 + i, 26 + j, "ffe8b0", 0.35) end end end
  end)
  piece("pos", 92, 98, function(K, D)
    -- Flat roof with a planted edge, deep eaves.
    for i = 0, 10 do D.gumpal(6 + i * 8, 6 + i % 2, 6, 4, 0.2) end
    K.box(0, 9, 92, 11, CREAM, INK); K.rect(1, 10, 90, 2, LIT); K.rect(1, 15, 90, 4, G[2]); K.line(1, 15, 90, 15, G[4]); K.line(1, 18, 90, 18, GOLD[3])
    K.rect(4, 20, 84, 4, DEEP); K.line(4, 20, 87, 20, INK)
    -- Frames round the openings.
    local function frame(x, y, w, h) K.rect(x, y, w, 2, INK); K.rect(x, y + h - 2, w, 2, INK); K.rect(x, y, 2, h, INK); K.rect(x + w - 2, y, 2, h, INK); for j = y + 2, y + h - 3 do for i = x + 2, x + w - 3 do local d = (i + j) % 26; if d < 6 then K.px(i, j, "dff0fa40") elseif d > 8 and d < 11 then K.px(i, j, "dff0fa30") end end end end
    K.rect(4, 24, 8, 74, CREAM); K.rect(80, 24, 8, 74, CREAM); K.rect(4, 24, 1, 74, INK); K.rect(87, 24, 1, 74, INK); K.rect(5, 24, 1, 74, LIT); K.rect(84, 24, 3, 74, LOW)
    frame(12, 24, 22, 42); frame(34, 24, 46, 42)
    K.rect(5, 66, 82, 31, CREAM); K.rect(5, 62, 82, 4, "b8a59a"); K.line(5, 62, 86, 62, LIT); K.line(5, 66, 86, 66, INK); K.rect(84, 66, 3, 31, LOW); grain(K, 6, 68, 78, 26)
    K.rect(5, 72, 82, 2, G[3]); K.rect(5, 74, 82, 1, GOLD[3]); L.lambang(K, 23, 78, 16)
    K.word3(42, 79, "POS", G[2], 1); K.word3(42, 86, "KEAMANAN", G[2], 1)
    K.box(2, 92, 88, 6, LOW, INK); K.line(3, 93, 88, 93, LIT)
  end)

  -- Campus map and notices.
  piece("papan_info", 56, 74, function(K)
    for _, x in ipairs({ 7, 45 }) do K.rect(x, 10, 4, 64, INK); K.rect(x + 1, 10, 1, 63, IRON_LIT) end
    K.box(0, 4, 56, 50, G[2], INK); K.rect(1, 5, 54, 1, G[4]); K.box(4, 15, 48, 35, "f2ecdc", INK); L.lambang(K, 9, 6, 8, L.PUTIH); K.word3(18, 8, "PETA", "f4f2e4")
    -- Paths, lawns and blocks of the campus.
    K.rect(5, 16, 46, 33, "a8cc8c"); K.rect(5, 38, 46, 5, "d8d0c4"); K.rect(25, 18, 5, 25, "d8d0c4"); K.rect(8, 19, 14, 7, "f4f0e0"); K.rect(8, 19, 14, 2, G[3]); K.rect(33, 19, 15, 7, "f4f0e0"); K.rect(33, 19, 15, 2, G[3]); K.rect(8, 29, 10, 6, "f4f0e0"); K.rect(34, 30, 12, 5, "8cc4e0"); K.rect(26, 37, 3, 3, "d8483c")
    for i = 0, 11 do K.oval(7 + rnd(42), 18 + rnd(18), 1, 1, "4c8848") end; K.rect(5, 45, 46, 4, "7a788a"); for x = 7, 48, 6 do K.rect(x, 47, 3, 1, "f4f0e0") end
    K.rect(0, 2, 56, 3, INK); K.rect(2, 0, 52, 2, G[3]); K.rect(6, 52, 44, 1, GOLD[3])
  end)
  -- Finger post to the parts of the campus.
  piece("papan_arah", 60, 76, function(K)
    K.rect(28, 4, 4, 72, INK); K.rect(29, 4, 1, 71, IRON_LIT); K.oval(29.5, 3, 2.5, 2.5, GOLD[3]); K.rect(25, 73, 10, 3, INK)
    for i, s in ipairs({ { "AULA", 1 }, { "MASJID", -1 }, { "TAMAN", 1 }, { "KANTIN", -1 } }) do
      local y = 8 + (i - 1) * 12; local w = #s[1] * 4 + 9; local x = s[2] > 0 and 25 or 35 - w
      K.box(x, y, w, 10, i % 2 == 0 and G[3] or G[2], INK); K.line(x + 1, y + 1, x + w - 2, y + 1, G[4])
      for k = 0, 4 do local e = s[2] > 0 and x + w + k - 1 or x - k; K.rect(e, y + k, 1, 10 - k * 2, G[2]); K.px(e, y + k, INK); K.px(e, y + 9 - k, INK) end
      K.word3(s[2] > 0 and x + 5 or x + 4, y + 3, s[1], "f6f2e0")
    end
  end)

  -- Cloth for the lamp posts, and the flag.
  piece("umbul", 28, 56, function(K)
    K.rect(0, 0, 28, 3, INK); K.line(1, 1, 26, 1, IRON_LIT); K.px(0, 1, GOLD[3]); K.px(27, 1, GOLD[3])
    K.box(1, 2, 26, 50, G[2], INK); K.rect(2, 4, 1, 46, G[4]); K.rect(24, 4, 2, 46, G[1]); K.rect(5, 46, 18, 1, GOLD[3]); K.rect(5, 48, 18, 1, GOLD[2])
    L.lambang(K, 13, 9, 20, L.PUTIH); K.word3(5, 34, "UNIRU", "f6f2e0"); K.rect(8, 42, 12, 1, "86c4a0"); K.rect(0, 52, 28, 3, INK); K.line(1, 53, 26, 53, IRON_LIT)
  end)
  piece("tiang_panji", 12, 150, function(K) K.rect(5, 4, 3, 140, INK); K.rect(5, 5, 1, 138, "d8dae4"); K.rect(6, 5, 1, 138, "9a9eb4"); K.oval(6, 3, 2.5, 2.5, GOLD[3]); K.px(5, 2, GOLD[4]); K.box(1, 138, 11, 12, LOW, INK); K.line(2, 139, 10, 139, LIT) end)
  piece("panji", 46, 30, function(K)
    for x = 0, 45 do local dip = math.floor(math.sin(x * 0.16) * 1.6 + 0.5); for y = 1, 26 do local c = math.cos(x * 0.16) > 0.35 and G[3] or math.cos(x * 0.16) < -0.4 and G[1] or G[2]; if y > 21 and y < 24 then c = GOLD[3] end; K.px(x, y + dip + 1, (y == 1 or y == 26 or x == 45) and INK or c) end end
    L.lambang(K, 21, 4, 18, L.PUTIH)
  end)
  -- Cloth across the fence: the one greeting the campus has for everybody.
  piece("spanduk", 124, 24, function(K)
    for _, p in ipairs({ { 0, 0 }, { 123, 0 }, { 0, 23 }, { 123, 23 } }) do K.px(p[1], p[2], INK) end
    K.box(2, 2, 120, 20, "f4f0e2", INK); K.rect(3, 3, 24, 18, G[2]); for i = 0, 8 do K.rect(27 + i, 3 + i, 1, 18 - i * 2, G[2]) end; K.rect(3, 19, 118, 2, G[3]); K.line(36, 18, 121, 18, GOLD[3]); L.lambang(K, 14, 4, 15, L.PUTIH)
    K.word3(42, 6, "SELAMAT DATANG", G[2]); K.word3(42, 12, "DI KAMPUS HIJAU", "a06a2c")
    for x = 8, 118, 22 do K.line(x, 3, x + 3, 20, "c9c0bc", 0.35) end
  end)
  return out
end
