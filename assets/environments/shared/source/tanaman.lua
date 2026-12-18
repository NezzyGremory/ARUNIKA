-- Hedges, beds, pots, climbers and the line of trees on the horizon.
local DIR = ENV .. "/shared/source"
local canvas = dofile(ENV .. "/desa_pendek/source/kanvas.lua")
local daun = dofile(DIR .. "/daun.lua")
local INK = "2a2230"

return function(rnd)
  local out = {}
  local function piece(name, w, h, paint) local K = canvas(w, h); paint(K, daun(K, rnd)); out[#out + 1] = { name, K } end
  local function flowers(K, D, x, y, w, h, n, colours) for _ = 1, n do D.kembang(x + rnd(w), y + rnd(h), colours[rnd(#colours) + 1]) end end

  -- Clipped hedge; its ends meet the next one's.
  piece("pagar_hidup", 64, 24, function(K, D)
    K.rect(0, 5, 64, 19, D.HIJAU[2])
    for i = 0, 8 do D.gumpal(i * 8, 8, 7, 5, 0.3) end
    for i = 0, 8 do D.gumpal(i * 8 - 3, 15, 7, 5, -0.4) end
    for i = 0, 70 do K.px(rnd(64), 20 + rnd(4), D.HIJAU[1]) end
  end)
  -- The same with ixora in flower, low in front of a wall.
  piece("pagar_bunga", 64, 16, function(K, D)
    K.rect(0, 5, 64, 11, D.HIJAU[2])
    for i = 0, 9 do D.gumpal(i * 7, 7 + i % 2, 6, 4.5, 0.2) end
    flowers(K, D, 1, 2, 61, 8, 22, { "e0603c", "f08a4a", "c8403c" })
  end)
  piece("semak_a", 46, 32, function(K, D) D.tajuk({ { 14, 19, 13, 11 }, { 32, 20, 13, 11, -0.2 }, { 23, 12, 13, 10, 0.3 } }); D.rumput(23, 31, 12, 8, 22) end)
  piece("semak_b", 34, 24, function(K, D) D.tajuk({ { 11, 15, 10, 8 }, { 23, 14, 10, 9, 0.1 } }); flowers(K, D, 5, 6, 24, 10, 9, { "f4f0e0", "fff0f0", "f0d8e8" }); D.rumput(17, 23, 8, 6, 16) end)
  -- Bed of cannas and marigolds.
  piece("hamparan_bunga", 64, 20, function(K, D)
    for i = 0, 9 do D.gumpal(i * 7, 13 + i % 2, 6, 5, -0.2) end
    for i = 0, 16 do D.rumput(rnd(64), 17, 3, 12, 4) end
    flowers(K, D, 1, 5, 61, 9, 26, { "f2b84a", "f6d25c", "e0843c", "d84a5c" })
  end)
  piece("rumput_hias", 40, 32, function(K, D)
    D.rumput(20, 31, 46, 30, 21, { "1c3a38", "29553a", "4a7a41", "7a9a4c", "a8b860", "d4d48c", "f0ecc0" })
  end)
  piece("rumpun", 24, 10, function(K, D) D.rumput(12, 9, 22, 9, 12) end)
  piece("pakis", 48, 36, function(K, D) D.lembar(24, 33, 25, 2.2, { -1.25, 1.2, -0.75, 0.7, -0.35, 0.3, -1.0, 0.95, 0.02 }) end)
  piece("pisang_hias", 40, 48, function(K, D) D.lembar(20, 47, 37, 3.6, { -0.62, 0.6, -0.3, 0.32, -0.45, 0.02, 0.5 }); K.line(24, 22, 30, 14, "e0843c"); K.line(25, 22, 32, 17, "f2b84a"); K.line(30, 14, 34, 15, "d84a5c") end)
  -- Creeper hanging over the top of a wall or a roof edge.
  piece("sulur", 64, 34, function(K, D)
    for i = 0, 8 do D.gumpal(i * 8, 5, 7, 4, 0.2) end
    for _, s in ipairs({ { 4, 12 }, { 11, 24 }, { 18, 15 }, { 27, 28 }, { 34, 11 }, { 41, 21 }, { 49, 30 }, { 56, 14 }, { 61, 20 } }) do
      for j = 6, s[2] do
        local x = s[1] + math.floor(math.sin(j * 0.5 + s[1]) * 1.2 + 0.5)
        K.px(x, j, D.HIJAU[2])
        if j % 2 == 0 then K.px(x - 1, j, D.HIJAU[5]); K.px(x + 1, j + 1, D.HIJAU[4]) end
        if j % 5 == 0 then K.px(x - 2, j, D.HIJAU[6]) end
      end
    end
  end)

  -- Planters: cream concrete with a darker foot, lit from the left.
  local function box(K, x, y, w, h)
    K.box(x, y, w, h, "d9cdbf", INK); K.rect(x + 1, y + 1, w - 2, 3, "f3eadc"); K.line(x + 1, y + 4, x + w - 2, y + 4, "a99a98")
    K.rect(x + w - 5, y + 5, 4, h - 6, "bfb1a8"); K.rect(x + 1, y + h - 3, w - 2, 2, "a3959a")
    for _ = 1, w * h // 60 do K.px(x + 2 + rnd(w - 4), y + 6 + rnd(h - 9), "cabcb0") end
  end
  piece("pot_kotak", 44, 46, function(K, D) D.lembar(22, 30, 23, 2, { -1.1, 1.1, -0.6, 0.6, -0.25, 0.2 }); D.tajuk({ { 11, 24, 9, 6 }, { 33, 24, 9, 6 }, { 22, 22, 10, 7, 0.2 } }); box(K, 2, 28, 40, 18) end)
  piece("pot_panjang", 76, 38, function(K, D)
    D.tajuk({ { 12, 15, 12, 9 }, { 36, 13, 14, 10, 0.2 }, { 62, 15, 13, 9 } }); flowers(K, D, 6, 6, 62, 10, 10, { "f4f0e0", "f2b84a" }); box(K, 1, 20, 74, 18)
  end)
  piece("pot_tinggi", 32, 60, function(K, D)
    D.lembar(16, 38, 27, 2.6, { -1.0, 1.0, -0.55, 0.55, -0.25, 0.22, 0.0 })
    for y = 34, 59 do local half = math.floor(9 - (y - 34) / 25 * 3 + 0.5); for i = -half, half do K.px(16 + i, y, math.abs(i) == half and INK or i < -half + 3 and "f3eadc" or i > half - 3 and "b3a5a4" or "d9cdbf") end end
    K.rect(6, 34, 21, 1, INK); K.rect(7, 35, 19, 2, "f3eadc"); K.line(7, 37, 25, 37, "a99a98"); K.rect(10, 59, 13, 1, INK)
  end)

  -- A stone bed: rough blocks under a hedge in flower.
  piece("bak_batu", 96, 34, function(K, D)
    for i = 0, 12 do D.gumpal(i * 8, 8 + i % 2 * 2, 8, 6, 0.1) end
    flowers(K, D, 3, 3, 90, 9, 16, { "e0843c", "f2b84a", "c8603c" })
    K.rect(0, 14, 96, 20, INK); K.rect(0, 14, 96, 3, "d5cbc6"); K.line(0, 17, 95, 17, "7c7486")
    for row = 0, 2 do for i = -1, 8 do
      local x = i * 13 + row % 2 * 6; local c = ({ "a89cae", "9a8fa2", "b4a9b4", "8f8599" })[(i * 3 + row * 5) % 4 + 1]
      K.rect(math.max(0, x), 18 + row * 5, math.min(12, x + 12), 4, c); K.line(math.max(0, x), 18 + row * 5, x + 11, 18 + row * 5, "c6bcc6"); K.px(x + 3 + rnd(6), 20 + row * 5, "7c7486")
    end end
    K.rect(0, 33, 96, 1, INK)
    for i = 0, 10 do D.rumput(rnd(96), 33, 3, 5, 3) end
  end)
  -- A campus's own line of trees far off, wrapping at its ends.
  local far = { "41608a", "4a6f90", "568296", "66969a", "80ac9e", "a0c2a4", "c0d4ae" }
  piece("siluet_jauh", 512, 96, function(K, D)
    for x = 0, 511 do local y = 44 + math.floor(math.sin(x / 512 * 6.283 * 3) * 5 + math.sin(x / 512 * 6.283 * 7) * 4); K.rect(x, y, 1, 96 - y, far[2]) end
    for i = 0, 25 do local x = i * 20 + rnd(8); D.gumpal(x, 46 + rnd(18) - 8, 15 + rnd(8), 12 + rnd(8), -0.7, far); if x < 24 then D.gumpal(x + 512, 46, 18, 14, -0.7, far) end end
    for i = 0, 25 do local x = i * 20 + rnd(10); D.gumpal(x, 74 + rnd(10), 17 + rnd(6), 11 + rnd(5), -1.1, far) end
  end)
  local near = { "1d3a4c", "24505a", "2e6660", "3f8064", "5a9c66", "84ba68", "b0d278" }
  piece("siluet_dekat", 512, 110, function(K, D)
    for i = 0, 17 do local x = i * 30 + rnd(8); K.rect(x, 60, 3, 50, near[1]); K.rect(x, 60, 1, 50, near[3]) end
    for i = 0, 17 do local x, y = i * 30 + rnd(10), 34 + rnd(22); for _, at in ipairs({ x, x - 512, x + 512 }) do D.gumpal(at, y, 18 + i * 7 % 9, 15 + i * 5 % 10, -0.6, near) end end
    for i = 0, 25 do local x = i * 20 + rnd(6); D.gumpal(x, 78 + rnd(8), 15, 9, -0.9, near) end
    K.rect(0, 84, 512, 26, near[1]); for i = 0, 42 do D.gumpal(i * 12, 88 + rnd(5), 10, 7, -0.8, near) end
  end)
  return out
end
