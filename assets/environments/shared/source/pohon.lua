-- Trees, from the great rain tree to clipped shrubs. Returns { { name, canvas }, ... }.
local DIR = ENV .. "/shared/source"
local canvas = dofile(ENV .. "/desa_pendek/source/kanvas.lua")
local daun = dofile(DIR .. "/daun.lua")

return function(rnd)
  local out = {}
  local function piece(name, w, h, paint) local K = canvas(w, h); paint(K, daun(K, rnd)); out[#out + 1] = { name, K } end

  -- Rain tree: a short heavy trunk, limbs you can follow, and a crown wider than it is high.
  piece("trembesi", 236, 188, function(K, D)
    local lobes = { { 34, 84, 30, 19, -0.5 }, { 202, 82, 30, 19, -0.6 }, { 66, 52, 34, 25, -0.3 }, { 166, 50, 34, 25, -0.4 }, { 116, 34, 40, 27, -0.2 } }
    D.tajuk(lobes, nil, -0.35)
    D.dahan(118, 188, 114, 108, 11, 8, -3); D.akar(118, 187, 11)
    D.dahan(112, 122, 46, 72, 6, 2.2, 5); D.dahan(118, 116, 188, 70, 6, 2.2, -4); D.dahan(114, 112, 92, 44, 5, 1.8, -3)
    D.dahan(116, 112, 140, 40, 5, 1.8, 4); D.dahan(84, 96, 66, 60, 2.6, 1, 0); D.dahan(156, 92, 168, 56, 2.6, 1, 0)
    K.oval(121, 146, 3, 5, "2a2028"); K.oval(120.5, 146, 1.6, 3.6, "14252f")
    D.tajuk({ { 24, 72, 23, 15 }, { 62, 78, 27, 15, -0.2 }, { 212, 70, 23, 15 }, { 176, 78, 27, 15, -0.2 }, { 50, 46, 27, 19 }, { 186, 44, 27, 19 },
      { 86, 28, 29, 20, 0.2 }, { 146, 26, 30, 20, 0.2 }, { 116, 54, 30, 17, 0.1 }, { 118, 17, 24, 14, 0.4 }, { 92, 84, 17, 9, -0.3 }, { 148, 84, 17, 9, -0.3 } })
    for _, x in ipairs({ 30, 58, 98, 160, 196 }) do for j = 0, 6 + rnd(9) do K.px(x + (j % 5 == 0 and 1 or 0), 88 + j, D.HIJAU[3]); if j % 3 == 0 then K.px(x - 1, 88 + j, D.HIJAU[5]) end end end
  end)

  -- Mahogany by the road: tall and narrow, the trunk bare to above a person's head.
  piece("mahoni", 124, 190, function(K, D)
    D.tajuk({ { 34, 70, 26, 22, -0.5 }, { 88, 66, 27, 24, -0.6 }, { 62, 44, 34, 30, -0.4 } }, nil, -0.35)
    D.dahan(62, 190, 60, 84, 7, 5, 2); D.akar(62, 189, 7)
    D.dahan(60, 108, 32, 66, 3.6, 1.2, 2); D.dahan(61, 102, 90, 62, 3.6, 1.2, -2); D.dahan(60, 90, 62, 34, 4, 1.2, 2)
    D.tajuk({ { 25, 74, 20, 15 }, { 98, 70, 21, 16 }, { 36, 48, 23, 18 }, { 86, 44, 24, 19 }, { 60, 64, 22, 14, -0.1 }, { 62, 24, 26, 19, 0.3 }, { 60, 84, 15, 8, -0.4 } })
  end)

  -- Terminalia in storeys, the shape every new campus plants.
  piece("ketapang", 96, 138, function(K, D)
    for _, l in ipairs({ { 88, 40 }, { 66, 34 }, { 45, 26 }, { 26, 17 } }) do K.oval(48, l[1] + 4, l[2], 5, D.HIJAU[1]) end
    D.dahan(48, 138, 48, 16, 3.2, 1, 0); D.akar(48, 137, 3)
    for n, l in ipairs({ { 88, 40 }, { 66, 34 }, { 45, 26 }, { 26, 17 }, { 11, 8 } }) do
      for _, side in ipairs({ -1, 1 }) do D.dahan(48, l[1] + 9, 48 + side * l[2] * 0.8, l[1] + 2, 1.4, 0.6, 0) end
      D.gumpal(48 - l[2] * 0.48, l[1], l[2] * 0.54, 6.2 - n * 0.3, 0.1); D.gumpal(48 + l[2] * 0.48, l[1] + 1, l[2] * 0.54, 6 - n * 0.3, -0.2); D.gumpal(47, l[1] - 2, l[2] * 0.5, 5.4, 0.4)
    end
  end)

  -- A round middle-sized tree for the garden.
  piece("tanjung", 108, 132, function(K, D)
    D.tajuk({ { 30, 60, 24, 20, -0.5 }, { 80, 58, 24, 21, -0.6 }, { 54, 38, 32, 26, -0.4 } }, nil, -0.35)
    D.dahan(54, 132, 52, 70, 4.6, 3.4, -2); D.akar(54, 131, 5); D.dahan(52, 86, 30, 60, 2.6, 1, 0); D.dahan(53, 82, 80, 56, 2.6, 1, 0)
    D.tajuk({ { 24, 62, 19, 14 }, { 84, 60, 19, 15 }, { 36, 38, 22, 17 }, { 74, 36, 22, 17 }, { 54, 56, 22, 13, -0.1 }, { 55, 22, 22, 16, 0.3 }, { 52, 74, 15, 7, -0.4 } })
  end)

  -- Trumpet tree in flower.
  piece("tabebuya", 104, 130, function(K, D)
    local bunga = { "5c3a4a", "8a4a68", "b8618a", "d982a8", "f0a8c4", "fbd0dc", "fff0f0" }
    D.dahan(52, 130, 51, 70, 3.8, 2.8, 2); D.akar(52, 129, 4)
    D.tajuk({ { 28, 56, 20, 16, -0.6 }, { 76, 54, 20, 17, -0.6 }, { 52, 36, 28, 22, -0.4 } }, nil, -0.6)
    D.dahan(51, 84, 26, 50, 2.2, 0.8, 0); D.dahan(51, 80, 78, 46, 2.2, 0.8, 0); D.dahan(51, 74, 54, 30, 2.2, 0.8, 0)
    D.tajuk({ { 22, 58, 16, 12 }, { 82, 56, 17, 13 }, { 34, 36, 20, 15 }, { 70, 34, 21, 15 }, { 52, 54, 20, 12, -0.2 }, { 52, 20, 20, 14, 0.2 } }, bunga, -0.3)
    for _ = 1, 26 do local a, r = rnd(628) / 100, rnd(100) / 100; D.spray(52 + math.cos(a) * 38 * r, 44 + math.sin(a) * 26 * r, 4) end
  end)

  -- Red-tip: a clipped cone, new leaves the colour of brick.
  piece("pucuk_merah", 34, 76, function(K, D)
    D.dahan(17, 76, 17, 60, 1.8, 1.8, 0)
    local merah = { "14252f", "1c3a38", "29553a", "4a7a41", "8a7a3c", "c8643c", "f08a54" }
    for i = 0, 5 do local w = 15 - i * 2.1; D.gumpal(17, 60 - i * 10, w, 8.5, -0.2 + i * 0.05, i % 2 == 0 and D.HIJAU or merah) end
    D.gumpal(17, 9, 5, 7, 0.6, merah)
    for _ = 1, 26 do local y = 6 + rnd(54); local w = 3 + (y / 60) * 10; D.spray(17 + rnd(math.floor(w * 2)) - w, y, 5.4 + rnd(12) / 10, merah) end
  end)
  return out
end
