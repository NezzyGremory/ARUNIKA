-- The rain at Desa Pendek and the tale of Murkala, painted a pixel at a time: the hill with its
-- burst water main, the spray and the puddles (four frames each), what people brought to fill,
-- Raka sitting at his desk (his own drawing from the waist up), the open story book and the
-- pictures in it.
local canvas = dofile(ENV .. "/desa_pendek/source/kanvas.lua")
local INK = "1c1a26"

local function poly(K, pts, c)
  local miny, maxy = 1e9, -1e9
  for _, p in ipairs(pts) do miny = math.min(miny, p[2]); maxy = math.max(maxy, p[2]) end
  for y = math.floor(miny), math.ceil(maxy) do
    local xs = {}
    for i = 1, #pts do
      local a, b = pts[i], pts[i % #pts + 1]
      if (a[2] <= y and b[2] > y) or (b[2] <= y and a[2] > y) then
        xs[#xs + 1] = a[1] + (y - a[2]) / (b[2] - a[2]) * (b[1] - a[1])
      end
    end
    table.sort(xs)
    for i = 1, #xs - 1, 2 do
      for x = math.ceil(xs[i]), math.floor(xs[i + 1]) do K.px(x, y, c) end
    end
  end
end

return function(rnd)
  local out = {}
  local function piece(name, w, h, paint) local K = canvas(w, h); paint(K); out[#out + 1] = { name, K } end

  -- The hill, with the main sticking out of it.
  piece("bukit_pipa", 230, 112, function(K)
    local EARTH = { "2e2620", "453628", "5e4830", "7a5e3c" }
    local GRASS = { "1e3226", "2c4a30", "3e6038", "56783e" }
    for x = 0, 229 do
      local t = (x - 115) / 115
      local top = math.floor(112 - 100 * (1 - t * t) + math.sin(x * 0.21) * 3)
      for y = top, 111 do
        local c
        if y < top + 9 + rnd(4) then c = GRASS[1 + math.min(3, rnd(2) + (x < 100 and 2 or 0))]
        else c = EARTH[1 + math.min(3, rnd(2) + (x < 90 and 2 or (x < 160 and 1 or 0)))] end
        K.px(x, y, c)
      end
      if rnd(3) == 0 then K.line(x, top, x + rnd(3) - 1, top - 3 - rnd(5), GRASS[2 + rnd(3)]) end
    end
    for i = 1, 26 do
      local x, y = 40 + rnd(150), 55 + rnd(50)
      K.solid(x, y, 2 + rnd(4), 1 + rnd(2), "6a6670", INK)
    end
    -- the pipe
    K.rect(96, 57, 96, 24, INK)
    K.rect(97, 58, 94, 22, "2f6fa8")
    K.rect(97, 59, 94, 4, "6fb0dc"); K.rect(97, 75, 94, 5, "1e4a78")
    for _, x in ipairs({ 112, 176 }) do K.box(x, 54, 9, 30, "3b5f80", INK); K.rect(x + 2, 57, 2, 24, "8fc4e4") end
    K.word3(134, 64, "PDAM", "ffffff", 2)
    -- the crack
    local cx, cy = 104, 60
    for i = 1, 7 do
      local nx, ny = cx + rnd(5) - 2, cy + 3
      K.line(cx, cy, nx, ny, INK); K.line(cx + 1, cy, nx + 1, ny, INK); cx, cy = nx, ny
    end
    K.oval(104, 68, 5, 7, "0c1622"); K.oval(104, 69, 3, 5, "bfe6f6")
  end)

  for f = 0, 3 do
    piece("sembur_" .. f, 100, 96, function(K)
      local W = { "eaf8ff", "bfe6f6", "8cc4e2", "5e98c2" }
      for s = 1, 46 do
        local vx = -10 - rnd(52)
        local vy = -12 - rnd(70)
        local t = 0
        while t < 3.2 do
          local x = 94 + vx * t * 0.55
          local y = 38 + vy * t * 0.5 + 34 * t * t
          if y > 95 then break end
          if (math.floor(t * 9) + s + f * 2) % 4 ~= 0 then
            local c = W[1 + rnd(4)]
            K.px(x, y, c); if s % 3 == 0 then K.px(x, y + 1, c) end
          end
          t = t + 0.06
        end
      end
      for i = 1, 40 do K.px(rnd(70), 86 + rnd(10), W[1 + rnd(3)]) end
    end)
  end

  local function puddle(name, w, h)
    for f = 0, 3 do
      piece(name .. "_" .. f, w, h, function(K)
        local rx, ry = w / 2 - 1, h / 2 - 1
        K.oval(w / 2, h / 2, rx, ry, "3c4858")
        K.oval(w / 2, h / 2, rx - 2, ry - 1, "56687c")
        K.oval(w / 2 - w * 0.12, h / 2 - 1, rx * 0.6, ry * 0.45, "7e93a6")
        for i = 0, 5 do
          local x = 8 + (i * (w // 6) + f * 3) % (w - 20)
          K.rect(x, 2 + (i * 3) % (h - 4), 5 + i % 3 * 3, 1, "b4c8d6")
        end
        for i = 0, w // 30 do
          local cx, cy = 14 + i * 30 + (i * 7) % 9, h / 2 + (i % 2) * 2 - 1
          local r = 2 + (f + i * 2) % 4 * 2.6
          for a = 0, 40 do
            local ang = a / 40 * 2 * math.pi
            local x, y = cx + math.cos(ang) * r, cy + math.sin(ang) * r * 0.32
            if ((x - w / 2) / rx) ^ 2 + ((y - h / 2) / ry) ^ 2 < 1 then K.px(x, y, "d6e6ee") end
          end
        end
      end)
    end
  end
  puddle("genangan_besar", 180, 16)
  puddle("genangan_sedang", 110, 12)
  puddle("genangan_kecil", 60, 8)

  piece("ember", 18, 18, function(K)
    poly(K, { { 0, 3 }, { 17, 3 }, { 15, 17 }, { 2, 17 } }, INK)
    poly(K, { { 1, 4 }, { 16, 4 }, { 14, 16 }, { 3, 16 } }, "c03a34")
    K.rect(2, 4, 14, 2, "bfe6f6"); K.rect(3, 6, 2, 9, "e2706a")
  end)
  piece("jeriken", 16, 22, function(K)
    K.box(0, 3, 16, 19, "e0c040", INK); K.box(9, 0, 5, 5, "3a3a46", INK)
    K.rect(2, 5, 2, 15, "f6e58a"); K.rect(3, 8, 5, 3, INK)
  end)

  -- Raka at the desk: his own first frame down to the belt, set lower, with the legs bent.
  local raka = app.open(ENV .. "/../characters/raka/source/raka.aseprite")
  local still = Image(raka.spec)
  still:drawSprite(raka, 1)
  local pc = app.pixelColor
  for f = 0, 1 do
    piece("raka_duduk_" .. f, 48, 64, function(K)
      -- chair
      K.box(5, 30, 6, 27, "3f6a58", INK)
      K.box(5, 52, 26, 5, "3f6a58", INK)
      K.rect(8, 57, 3, 7, INK); K.rect(26, 57, 3, 7, INK)
      -- legs
      K.box(16, 49, 22, 8, "33415c", INK); K.rect(18, 50, 17, 2, "45587a")
      K.box(30, 53, 8, 9, "33415c", INK); K.rect(31, 54, 2, 7, "45587a")
      K.box(29, 59, 14, 5, "e8e4e0", INK); K.rect(30, 62, 12, 1, "8a8690")
      for y = 0, 46 do for x = 0, math.min(47, raka.width - 1) do
        local v = still:getPixel(x, y)
        if pc.rgbaA(v) > 40 then
          K.px(x, y + 4 + (y < 40 and f or 0), string.format("%02x%02x%02x", pc.rgbaR(v), pc.rgbaG(v), pc.rgbaB(v)))
        end
      end end
    end)
  end
  raka:close()

  -- The book, lying open.
  piece("buku_terbuka", 408, 228, function(K)
    K.box(0, 4, 408, 224, "4a1e26", INK)
    K.rect(2, 6, 404, 3, "74343a"); K.rect(2, 223, 404, 3, "2c1016")
    for _, c in ipairs({ { 3, 7 }, { 391, 7 }, { 3, 211 }, { 391, 211 } }) do K.box(c[1], c[2], 14, 14, "c99a3a", INK); K.rect(c[1] + 3, c[2] + 3, 4, 4, "ffe27a") end
    for i = 4, 0, -1 do K.box(12 - i, 10 + i, 384 + i * 2, 206, i == 0 and "eadfc2" or (i % 2 == 0 and "cbbd98" or "ddcfa9"), "8a7a58") end
    for i = 1, 500 do K.px(14 + rnd(380), 12 + rnd(202), rnd(2) == 0 and "d9caa3" or "f4ecd6") end
    for d = 0, 26 do
      local a = (1 - d / 27) ^ 2 * 0.55
      K.rect(203 - d, 11, 1, 204, "4a3a20", a); K.rect(204 + d, 11, 1, 204, "4a3a20", a)
    end
    K.rect(203, 10, 2, 206, "3a2a18")
    for d = 0, 18 do
      local a = (1 - d / 19) * 0.25
      K.rect(13 + d, 11, 1, 204, "7a5c28", a); K.rect(394 - d, 11, 1, 204, "7a5c28", a)
    end
    K.rect(215, 2, 7, 14, "8e1f2c"); K.rect(216, 2, 2, 14, "c0414c")
  end)

  -- Murkala.
  piece("ilu_murkala", 164, 172, function(K)
    local cx = 82
    K.box(0, 0, 164, 172, "0f0b16", INK)
    local SKY = { "1c1024", "341634", "58204a", "8a3566", "bf5f8c", "e79ab4" }
    for i = 1, 6 do
      local r = 104 - i * 14
      K.oval(cx, 50, r, r * 0.86, SKY[i], function(x, y) return x > 1 and y > 1 and x < 162 and y < 170 end)
    end
    for i = 1, 120 do K.px(2 + rnd(160), 2 + rnd(168), rnd(3) == 0 and "ff5a7a" or "7a2a50") end
    -- wings
    for _, s in ipairs({ -1, 1 }) do
      local function p(x, y) return { cx + s * x, y } end
      poly(K, { p(12, 72), p(38, 28), p(79, 8), p(80, 60), p(72, 110), p(62, 92), p(50, 116), p(40, 96), p(26, 112) }, "3b1230")
      poly(K, { p(16, 72), p(40, 34), p(75, 14), p(74, 58), p(68, 98), p(60, 82), p(49, 102), p(39, 86), p(27, 100) }, "57193e")
      for _, tip in ipairs({ { 75, 12 }, { 79, 60 }, { 70, 106 }, { 49, 112 } }) do
        K.line(cx + s * 38, 30, cx + s * tip[1], tip[2], "17080f")
        K.line(cx + s * 38, 31, cx + s * tip[1], tip[2] + 1, "17080f")
      end
      K.thick(cx + s * 12, 72, cx + s * 38, 28, 2, "17080f")
      K.thick(cx + s * 38, 28, cx + s * 79, 8, 1.5, "17080f")
    end
    -- robe and body
    poly(K, { { cx - 22, 104 }, { cx + 22, 104 }, { cx + 36, 171 }, { cx - 36, 171 } }, "110b18")
    poly(K, { { cx - 27, 64 }, { cx + 27, 64 }, { cx + 18, 112 }, { cx - 18, 112 } }, "1b1126")
    K.line(cx, 68, cx, 108, "4b2a55")
    for i = 0, 5 do
      K.line(cx, 74 + i * 6, cx - 18 + i * 2, 69 + i * 6, "4b2a55"); K.line(cx, 74 + i * 6, cx + 18 - i * 2, 69 + i * 6, "4b2a55")
    end
    for _, s in ipairs({ -1, 1 }) do
      K.thick(cx + s * 26, 69, cx + s * 45, 104, 5, "1b1126")
      K.thick(cx + s * 45, 104, cx + s * 59, 134, 4, "1b1126")
      K.line(cx + s * 26, 66, cx + s * 46, 100, "6a3a70")
      for c = 0, 3 do K.line(cx + s * 59, 136, cx + s * (52 + c * 6), 154 - c * 2, "2a1832"); K.line(cx + s * 60, 136, cx + s * (53 + c * 6), 154 - c * 2, "8a4a7a") end
      for t = 0, 3 do poly(K, { { cx + s * (26 + t * 7), 66 + t * 13 }, { cx + s * (41 + t * 7), 54 + t * 14 }, { cx + s * (31 + t * 7), 75 + t * 13 } }, "2a1832") end
    end
    -- head
    poly(K, { { cx - 13, 38 }, { cx + 13, 38 }, { cx + 11, 58 }, { cx, 70 }, { cx - 11, 58 } }, "241430")
    poly(K, { { cx - 6, 30 }, { cx + 6, 30 }, { cx + 8, 42 }, { cx - 8, 42 } }, "7a6a84")
    for _, s in ipairs({ -1, 1 }) do
      poly(K, { { cx + s * 3, 47 }, { cx + s * 11, 43 }, { cx + s * 9, 49 }, { cx + s * 4, 51 } }, "ff2a3a")
      K.px(cx + s * 6, 47, "ffd0c0")
      -- horns, ridged
      local pts = { { 8, 38, 6 }, { 17, 30, 6 }, { 25, 19, 5 }, { 25, 8, 4 }, { 18, 1, 3 }, { 10, 3, 2 } }
      for i = 1, #pts - 1 do
        local a, b = pts[i], pts[i + 1]
        K.thick(cx + s * a[1], a[2], cx + s * b[1], b[2], a[3], "6e1226")
        K.thick(cx + s * a[1], a[2], cx + s * b[1], b[2], a[3] - 2, "b02a44")
        K.line(cx + s * (a[1] - a[3] + 1), a[2], cx + s * (a[1] + a[3] - 1), a[2] + 2, "3a0812")
      end
      K.thick(cx + s * 13, 50, cx + s * 30, 58, 2, "6e1226")
    end
    K.line(cx - 4, 60, cx + 4, 60, "0a0508")
    -- fog at its feet
    for y = 128, 170 do for x = 1, 162 do
      if (x + y * 2) % 3 == 0 and rnd(46) < y - 126 then K.px(x, y, "4a3a5e", 0.55) end
    end end
  end)

  -- Scales that weigh wrong: a heart thrown up, a crown sinking.
  piece("ilu_timbangan", 164, 96, function(K)
    local ink = "4a3320"
    K.box(0, 0, 164, 96, "e2d4ab", ink)
    K.box(3, 3, 158, 90, "d8c795", ink)
    poly(K, { { 74, 86 }, { 90, 86 }, { 84, 76 }, { 80, 76 } }, ink)
    K.rect(81, 26, 3, 52, ink)
    K.thick(30, 18, 134, 44, 1.5, ink)
    for _, e in ipairs({ { 30, 18, 42 }, { 134, 44, 68 } }) do
      K.line(e[1], e[2], e[1] - 20, e[3], ink); K.line(e[1], e[2], e[1] + 20, e[3], ink)
      poly(K, { { e[1] - 24, e[3] }, { e[1] + 24, e[3] }, { e[1] + 14, e[3] + 9 }, { e[1] - 14, e[3] + 9 } }, "8a6a3a")
    end
    K.oval(24, 31, 7, 7, "b03040"); K.oval(36, 31, 7, 7, "b03040")
    poly(K, { { 17, 33 }, { 43, 33 }, { 30, 45 } }, "b03040")
    poly(K, { { 114, 67 }, { 154, 67 }, { 157, 44 }, { 146, 55 }, { 134, 38 }, { 122, 55 }, { 111, 44 } }, "c99a2a")
    for _, x in ipairs({ 121, 134, 147 }) do K.oval(x, 61, 3, 3, "8e1f2c") end
    K.oval(82, 17, 12, 7, "58204a"); K.oval(82, 17, 8, 4, "e79ab4"); K.oval(82, 17, 3, 3, "ff2a3a")
  end)

  -- A village kneeling to what is plainly broken, under a shadow with horns.
  piece("ilu_desa", 164, 96, function(K)
    local ink = "4a3320"
    K.box(0, 0, 164, 96, "e2d4ab", ink)
    K.box(3, 3, 158, 90, "cdb985", ink)
    K.oval(82, 40, 56, 34, "8a5a6a", nil, 0.55)
    poly(K, { { 52, 24 }, { 32, 4 }, { 58, 14 } }, "58204a"); poly(K, { { 112, 24 }, { 132, 4 }, { 106, 14 } }, "58204a")
    K.oval(70, 30, 4, 2, "ff2a3a"); K.oval(94, 30, 4, 2, "ff2a3a")
    poly(K, { { 58, 80 }, { 106, 80 }, { 92, 52 }, { 72, 52 } }, "6a5234")
    K.rect(70, 48, 26, 7, "2f6fa8")
    for i = 0, 8 do K.line(80, 48, 62 + i * 5, 30 + (i % 3) * 7, "5e98c2") end
    for _, x in ipairs({ 18, 32, 46, 120, 134, 148 }) do
      local d = x < 82 and 1 or -1
      K.oval(x + d * 5, 68, 5, 5, ink)
      poly(K, { { x - 6, 86 }, { x + 7, 86 }, { x + d * 5 + 4, 72 }, { x + d * 5 - 4, 72 } }, ink)
      K.line(x + d * 8, 74, x + d * 15, 62, ink)
    end
  end)

  return out
end
