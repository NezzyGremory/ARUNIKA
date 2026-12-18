-- What stands along the street: lamps, benches, bins, racks, signs, a shelter, parked scooters.
local canvas = dofile(ENV .. "/desa_pendek/source/kanvas.lua")
local huruf = dofile(ENV .. "/shared/source/huruf.lua")
local INK, STEEL, STEEL_LIT, STEEL_LOW = "1f1c2c", "3a3a50", "6c6e8c", "2b2a3c"
local WOOD = { "5a382c", "84543a", "a8704a", "cc9460" }
local GREEN = { "1a4538", "1f5c48", "2f7a5e", "6fb08c" }

return function(rnd)
  local out = {}
  local function piece(name, w, h, paint) local K = canvas(w, h); paint(K); out[#out + 1] = { name, K } end

  piece("lampu", 34, 124, function(K)
    local x = 10
    K.rect(x - 1, 14, 4, 106, INK); K.rect(x, 14, 1, 106, STEEL_LIT); K.rect(x + 1, 14, 1, 106, STEEL)
    for _, y in ipairs({ 40, 78 }) do K.rect(x - 2, y, 6, 3, INK); K.rect(x - 1, y + 1, 3, 1, STEEL_LIT) end
    K.box(x - 3, 98, 8, 18, STEEL, INK); K.rect(x - 2, 99, 1, 16, STEEL_LIT); K.box(x - 5, 114, 12, 6, STEEL, INK); K.line(x - 4, 115, x + 5, 115, STEEL_LIT); K.box(x - 6, 119, 14, 5, STEEL_LOW, INK); K.line(x - 5, 120, x + 6, 120, STEEL)
    for a = 0, 20 do local t = a / 20 * math.pi; K.px(x + 8 - math.cos(t) * 8, 14 - math.sin(t) * 11, INK); K.px(x + 8 - math.cos(t) * 7, 14 - math.sin(t) * 10, STEEL_LIT); K.px(x + 9 - math.cos(t) * 8, 15 - math.sin(t) * 11, INK) end
    K.rect(x + 14, 12, 4, 3, INK); K.rect(x + 11, 15, 10, 2, INK); K.rect(x + 9, 17, 14, 2, INK); K.line(x + 11, 16, x + 15, 16, STEEL_LIT); K.line(x + 10, 18, x + 13, 18, STEEL)
    K.rect(x + 11, 19, 10, 3, "f4e8b0"); K.rect(x + 12, 22, 8, 2, "f4d492"); K.rect(x + 14, 24, 4, 1, "f2d58a"); K.px(x + 12, 20, "fff3c4")
    K.line(x + 4, 24, x + 8, 20, STEEL)
  end)

  piece("bangku_taman", 58, 28, function(K)
    for _, x in ipairs({ 4, 50 }) do K.rect(x, 2, 4, 25, INK); K.rect(x + 1, 3, 1, 23, STEEL_LIT); K.rect(x - 2, 26, 8, 2, INK); K.rect(x - 2, 13, 7, 2, INK) end
    for i, y in ipairs({ 1, 5, 9 }) do K.box(0, y, 58, 4, WOOD[3], INK); K.line(1, y + 1, 56, y + 1, WOOD[4]); for n = 1, 5 do K.px(4 + rnd(50), y + 2, WOOD[2]) end end
    K.box(0, 15, 58, 5, WOOD[2], INK); K.line(1, 16, 56, 16, WOOD[4]); K.line(1, 17, 56, 17, WOOD[3]); K.rect(6, 22, 46, 1, STEEL)
    for _, x in ipairs({ 6, 52 }) do K.px(x, 2, "f0e4c0"); K.px(x, 6, "f0e4c0") end
  end)

  piece("tong_pilah", 52, 32, function(K)
    for i, c in ipairs({ { "3c7a4c", "5ca866", "2a5638" }, { "c89a38", "ecc860", "94702c" }, { "a83c44", "d06a64", "742a38" } }) do
      local x = (i - 1) * 17
      K.box(x, 8, 16, 23, c[1], INK); K.rect(x + 1, 9, 2, 21, c[2]); K.rect(x + 12, 9, 3, 21, c[3]); K.box(x, 2, 16, 7, c[2], INK); K.line(x + 1, 3, x + 14, 3, "f4f0dc", 0.5); K.rect(x + 4, 5, 8, 2, INK)
      K.rect(x + 4, 14, 8, 8, "f4f0e0"); K.rect(x + 6, 16, 4, 4, c[3]); K.rect(x + 2, 30, 3, 2, INK); K.rect(x + 11, 30, 3, 2, INK)
    end
  end)

  piece("kerucut", 14, 20, function(K)
    for y = 1, 16 do local half = math.floor(0.8 + y * 0.28); for i = -half, half do local band = (y > 5 and y < 9) or (y > 11 and y < 14); K.px(7 + i, y, math.abs(i) == half and INK or band and (i < 0 and "ffffff" or "d8d4dc") or i < 0 and "f08a4a" or "c85a30") end end
    K.box(0, 16, 14, 4, "c85a30", INK); K.line(1, 17, 12, 17, "f08a4a")
  end)

  local function bike(K, x, base, c, lit)
    for _, cx in ipairs({ x, x + 24 }) do
      for a = 0, 63 do local t = a / 64 * 6.283; K.px(cx + math.cos(t) * 8, base - 9 + math.sin(t) * 8, INK); K.px(cx + math.cos(t) * 7, base - 9 + math.sin(t) * 7, "8a8c9c") end
      for a = 0, 3 do local t = a * 0.785 + 0.3; K.line(cx - math.cos(t) * 6, base - 9 - math.sin(t) * 6, cx + math.cos(t) * 6, base - 9 + math.sin(t) * 6, "a8aab8", 0.7); K.px(cx, base - 9, INK) end
    end
    local function bar(a, b, d, e, col) K.line(x + a, base - b, x + d, base - e, col) end
    bar(0, 9, 8, 20, c); bar(8, 20, 20, 21, c); bar(8, 21, 20, 22, lit); bar(20, 21, 11, 8, c); bar(11, 8, 0, 9, c); bar(11, 8, 8, 20, c); bar(20, 24, 24, 9, c); bar(21, 24, 25, 9, lit)
    bar(8, 20, 7, 25, INK); K.rect(x + 3, base - 27, 9, 2, INK); bar(20, 24, 19, 28, INK); bar(19, 28, 24, 29, INK); K.rect(x + 23, base - 30, 3, 2, INK); K.oval(x + 11, base - 8, 2, 2, INK); K.px(x + 11, base - 8, "c8cad4")
    K.box(x + 18, base - 26, 9, 6, "ad8457", INK)
  end
  piece("parkir_sepeda", 112, 38, function(K)
    bike(K, 10, 37, "3c6a9c", "7aa8d4"); bike(K, 62, 37, "b8483c", "e8846c")
    for i = 0, 4 do local x = 4 + i * 25; K.rect(x, 14, 2, 23, STEEL_LIT); K.rect(x + 2, 14, 1, 23, INK); K.rect(x + 8, 14, 2, 23, STEEL_LIT); K.rect(x + 10, 14, 1, 23, INK); K.rect(x, 12, 11, 2, "c8cad4"); K.line(x, 11, x + 10, 11, INK) end
    K.rect(0, 35, 112, 2, STEEL); K.line(0, 37, 111, 37, INK)
  end)

  local function scooter(K, c, lit, low)
    for _, cx in ipairs({ 10, 46 }) do K.oval(cx, 29, 7, 7, INK); K.oval(cx, 29, 4, 4, "8a8c9c"); K.oval(cx, 29, 2, 2, INK); K.px(cx - 3, 24, "5a5a70") end
    -- The long seat and tail, the floor, then the shield in front.
    K.rect(6, 17, 24, 9, INK); K.rect(7, 18, 22, 7, c); K.rect(7, 18, 22, 2, lit); K.rect(9, 23, 18, 2, low); K.rect(2, 16, 8, 4, INK); K.rect(3, 17, 6, 2, "d04a44")
    K.rect(8, 12, 22, 5, INK); K.rect(9, 12, 18, 2, "4a465c"); K.rect(26, 24, 14, 5, INK); K.rect(27, 25, 12, 2, STEEL)
    for y = 8, 26 do local from = 35 + (26 - y) * 0.12; for i = 0, 6 do K.px(from + i, y, (i == 0 or i == 6) and INK or i < 3 and low or i == 5 and lit or c) end end
    K.rect(33, 3, 9, 6, INK); K.rect(34, 4, 7, 3, c); K.rect(40, 5, 4, 5, INK); K.rect(41, 6, 2, 3, "f4f0dc"); K.line(31, 4, 35, 5, INK); K.line(33, 3, 31, 0, INK); K.rect(29, 0, 4, 3, INK); K.px(30, 1, "a8c8e0")
    K.line(44, 16, 46, 27, INK); K.rect(39, 20, 13, 3, INK); K.rect(40, 20, 11, 1, lit); K.rect(0, 22, 4, 6, INK); K.rect(1, 23, 2, 3, "f4f0e0"); K.line(22, 28, 18, 35, INK); K.rect(12, 31, 12, 2, "8a8c9c")
  end
  piece("motor_merah", 56, 36, function(K) scooter(K, "b83c44", "e8746c", "7a2838") end)
  piece("motor_putih", 56, 36, function(K) scooter(K, "d8dae4", "ffffff", "9a9eb4") end)
  piece("motor_hijau", 56, 36, function(K) scooter(K, "2f7a6a", "6cb89c", "1d4c48") end)

  local function post(K, x, y, h) K.rect(x, y, 3, h, INK); K.rect(x, y, 1, h, "9a9cb0"); K.rect(x + 1, y, 1, h, "c8cad4") end
  piece("rambu_parkir", 24, 66, function(K)
    post(K, 10, 22, 44); K.box(0, 0, 24, 24, "2c5aa0", INK); K.rect(1, 1, 22, 1, "6c9ad8"); K.rect(2, 2, 20, 20, "2c5aa0"); K.line(2, 2, 21, 2, "f4f4f8"); K.line(2, 21, 21, 21, "f4f4f8"); K.line(2, 2, 2, 21, "f4f4f8"); K.line(21, 2, 21, 21, "f4f4f8")
    K.word3(7, 5, "P", "f4f4f8", 3)
  end)
  piece("rambu_jalan", 26, 66, function(K)
    post(K, 11, 22, 44)
    for y = 0, 24 do local half = 12 - math.abs(12 - y); for i = -half, half do K.px(12 + i, y, half - math.abs(i) < 1 and INK or half - math.abs(i) < 2 and "f4e8c0" or i + y * 0.3 < 2 and "f2c230" or "d8a428") end end
    K.oval(12, 6, 1.6, 1.6, INK); K.rect(11, 8, 3, 5, INK); K.line(12, 12, 9, 17, INK); K.line(12, 12, 15, 17, INK); K.line(11, 9, 8, 12, INK); K.line(13, 9, 16, 11, INK)
  end)

  -- Bus shelter: green roof on four posts, a bench, a glass back.
  piece("halte", 140, 92, function(K)
    for y = 16, 80 do for x = 10, 108 do if x < 40 or x > 42 then K.px(x, y, (x + y) % 38 < 9 and "e4f4fc50" or "a8d0e430") end end end
    for _, x in ipairs({ 8, 40, 74, 108 }) do K.rect(x, 12, 4, 79, INK); K.rect(x + 1, 12, 1, 78, STEEL_LIT); K.rect(x - 1, 88, 6, 4, INK) end
    K.rect(10, 80, 100, 2, INK); K.rect(10, 48, 100, 1, STEEL)
    K.rect(0, 4, 140, 12, INK); K.rect(1, 5, 138, 4, GREEN[3]); K.rect(1, 5, 138, 1, GREEN[4]); K.rect(1, 9, 138, 5, GREEN[2]); K.line(1, 14, 138, 14, "e0b23c")
    for x = 6, 134, 8 do K.line(x, 1, x + 2, 4, INK); K.px(x, 5, GREEN[2]) end; K.rect(3, 1, 134, 2, INK); K.rect(4, 2, 132, 2, GREEN[2])
    huruf.tulis(K, 42, 5, "UNIRU", huruf.KECIL, "f4f2e0")
    K.rect(16, 16, 22, 2, "f4e8b0"); K.rect(80, 16, 22, 2, "f4e8b0")
    for i = 0, 1 do local x = 16 + i * 46; K.box(x, 76, 36, 5, WOOD[3], INK); K.line(x + 1, 77, x + 34, 77, WOOD[4]); K.rect(x + 4, 81, 3, 10, INK); K.rect(x + 29, 81, 3, 10, INK); K.box(x, 64, 36, 5, WOOD[2], INK); K.line(x + 1, 65, x + 34, 65, WOOD[3]) end
    -- Route board with the stops.
    K.box(116, 18, 22, 58, GREEN[2], INK); K.rect(117, 19, 1, 56, GREEN[4]); K.rect(119, 30, 16, 42, "f0ece0"); K.rect(119, 21, 16, 7, "f0ece0"); K.rect(121, 22, 5, 5, GREEN[3]); K.rect(128, 23, 5, 1, GREEN[2]); K.rect(128, 25, 4, 1, GREEN[2])
    K.line(122, 33, 122, 69, "c8483c"); for i = 0, 5 do K.rect(121, 33 + i * 7, 3, 3, i % 2 == 0 and "c8483c" or INK); K.rect(126, 34 + i * 7, 5 + i * 3 % 4, 1, "5a5a70"); K.rect(126, 36 + i * 7, 4, 1, "a8a8b8") end
    K.box(120, 76, 14, 16, "cfc2b6", INK); K.rect(121, 77, 12, 2, "f3eadc")
  end)

  -- Worn patches, shade and drain covers laid on the paving.
  piece("got", 30, 6, function(K) K.box(0, 0, 30, 6, "55536a", INK); for x = 3, 26, 3 do K.rect(x, 1, 1, 4, INK); K.px(x + 1, 1, "8a88a0") end end)
  piece("genangan", 60, 10, function(K) K.oval(30, 5, 29, 4.6, "5a5670"); K.oval(30, 5, 27, 3.7, "6c9ac8"); K.oval(24, 4, 15, 1.8, "a8d0f0"); K.line(34, 7, 48, 6, "c8e4fc"); K.line(14, 3, 24, 3, "f0faff") end)
  piece("teduh", 160, 16, function(K) for y = 0, 15 do for x = 0, 159 do local d = ((x - 80) / 80) ^ 2 + ((y - 8) / 8) ^ 2; if d < 1 and (d < 0.5 or (x + y) % 2 == 0) and rnd(12) ~= 0 then K.px(x, y, "1c1838" .. (d < 0.5 and "66" or "55")) end end end end)
  piece("kaki", 64, 5, function(K) for x = 0, 63 do local w = math.min(x, 63 - x); for y = 0, 4 do if w > y * 2 then K.px(x, y, "141028" .. ({ "8c", "6a", "48", "30", "1c" })[y + 1]) end end end end)
  return out
end
