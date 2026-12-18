-- The plates of the book of Murkala as an old printer left them: black ink on paper gone
-- yellow, hatched, then worn, with faded patches, scratches and water stains.
local canvas = dofile(ENV .. "/desa_pendek/source/kanvas.lua")
local INK, DARK, MID, LIGHT, PAPER = "14110d", "332d26", "665d50", "998e78", "d6ccb0"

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
  local function frame(K)
    K.rect(0, 0, K.W, K.H, INK); K.rect(2, 2, K.W - 4, K.H - 4, PAPER)
    K.rect(4, 4, K.W - 8, K.H - 8, INK); K.rect(5, 5, K.W - 10, K.H - 10, PAPER)
  end
  -- Engraver's hatching, closer and heavier where `dark` says so.
  local function hatch(K, dark)
    for y = 5, K.H - 6 do for x = 5, K.W - 6 do
      local d = dark(x, y)
      if d > 0.92 then K.px(x, y, INK)
      elseif d > 0.7 then if (x + y) % 2 == 0 or (x - y) % 3 == 0 then K.px(x, y, DARK) end
      elseif d > 0.45 then if (x + y) % 3 == 0 then K.px(x, y, DARK) end
      elseif d > 0.22 then if (x + y) % 5 == 0 then K.px(x, y, MID) end
      elseif d > 0.08 then if (x + y) % 9 == 0 then K.px(x, y, LIGHT) end
      end
    end end
  end
  local function age(K)
    local patches = {}
    for i = 1, 9 do patches[i] = { rnd(K.W), rnd(K.H), 10 + rnd(30), 0.25 + rnd(40) / 100 } end
    for y = 2, K.H - 3 do for x = 2, K.W - 3 do
      for _, p in ipairs(patches) do
        local d = math.sqrt((x - p[1]) ^ 2 + (y - p[2]) ^ 2) / p[3]
        if d < 1 then K.px(x, y, PAPER, p[4] * (1 - d)) end
      end
      if rnd(11) == 0 then K.px(x, y, PAPER, 0.7) end
      local edge = math.min(x, y, K.W - 1 - x, K.H - 1 - y)
      if edge < 14 then K.px(x, y, "8a7648", 0.3 * (1 - edge / 14)) end
    end end
    for i = 1, 14 do
      local x, y = rnd(K.W), rnd(K.H)
      K.line(x, y, x + rnd(30) - 15, y + 10 + rnd(50), PAPER, 0.75)
    end
    for i = 1, 3 do
      local cx, cy, r = rnd(K.W), rnd(K.H), 14 + rnd(22)
      for a = 0, 240 do
        local t = a / 240 * 2 * math.pi
        local rr = r + math.sin(t * 5) * 2
        K.px(cx + math.cos(t) * rr, cy + math.sin(t) * rr * 0.8, "6e5a30", 0.4)
      end
    end
  end

  piece("plat_murkala", 156, 186, function(K)
    local cx = 78
    frame(K)
    hatch(K, function(x, y)
      local r = math.sqrt((x - cx) ^ 2 + ((y - 52) * 1.1) ^ 2)
      local ray = (math.atan(y - 52, x - cx) * 14) % 1
      return math.min(1, r / 110 + (ray < 0.35 and 0.22 or 0))
    end)
    -- torn wings
    for _, s in ipairs({ -1, 1 }) do
      local function p(x, y) return { cx + s * x, y } end
      poly(K, { p(14, 76), p(36, 26), p(72, 8), p(74, 56), p(66, 120), p(58, 88), p(48, 128), p(38, 94), p(24, 122) }, INK)
      for i = 1, 7 do
        local x, y = 28 + rnd(36), 40 + rnd(55)
        poly(K, { p(x, y), p(x + 3 + rnd(6), y + 4), p(x + rnd(4), y + 12 + rnd(10)) }, LIGHT)
      end
      for _, tip in ipairs({ { 72, 10 }, { 74, 56 }, { 66, 116 }, { 48, 124 } }) do
        K.line(cx + s * 36, 28, cx + s * tip[1], tip[2], MID)
      end
    end
    -- gaunt body and ribs
    poly(K, { { cx - 25, 70 }, { cx + 25, 70 }, { cx + 10, 112 }, { cx + 30, 182 }, { cx - 30, 182 }, { cx - 10, 112 } }, INK)
    K.thick(cx, 76, cx, 114, 1, LIGHT)
    for i = 0, 6 do
      for _, s in ipairs({ -1, 1 }) do
        K.line(cx + s * 2, 78 + i * 5, cx + s * (19 - i), 74 + i * 5, LIGHT)
        K.line(cx + s * (19 - i), 74 + i * 5, cx + s * (21 - i), 80 + i * 5, MID)
      end
    end
    -- arms too long, fingers longer
    for _, s in ipairs({ -1, 1 }) do
      K.thick(cx + s * 24, 73, cx + s * 48, 112, 3, INK)
      K.thick(cx + s * 48, 112, cx + s * 58, 148, 2.4, INK)
      K.line(cx + s * 25, 71, cx + s * 49, 109, LIGHT)
      for f = 0, 4 do
        local mx, my = cx + s * (48 + f * 6), 164 + (f % 2) * 4
        K.line(cx + s * 58, 148, mx, my, INK); K.line(cx + s * 59, 148, mx + s, my, INK)
        K.line(mx, my, mx - s * 5, 181 - (f % 3) * 2, INK)
      end
    end
    -- horns
    for _, s in ipairs({ -1, 1 }) do
      local pts = { { 11, 34, 6 }, { 22, 26, 6 }, { 31, 15, 5 }, { 29, 6, 3.5 }, { 19, 7, 2.5 }, { 14, 15, 1.2 } }
      for i = 1, #pts - 1 do
        local a, b = pts[i], pts[i + 1]
        K.thick(cx + s * a[1], a[2], cx + s * b[1], b[2], a[3], INK)
        K.line(cx + s * (a[1] - 3), a[2] - 1, cx + s * (a[1] + 3), a[2] + 2, LIGHT)
      end
    end
    -- the face: a skull, and it is smiling
    K.oval(cx, 46, 19, 22, INK)
    K.oval(cx, 45, 17, 20, PAPER)
    poly(K, { { cx - 13, 58 }, { cx + 13, 58 }, { cx + 6, 78 }, { cx, 82 }, { cx - 6, 78 } }, PAPER)
    for _, s in ipairs({ -1, 1 }) do
      poly(K, { { cx + s * 2, 40 }, { cx + s * 15, 31 }, { cx + s * 15, 46 }, { cx + s * 6, 49 } }, INK)
      K.px(cx + s * 9, 42, "ffffff"); K.px(cx + s * 9, 43, "ffffff")
      K.line(cx + s * 16, 50, cx + s * 11, 57, MID)
      K.line(cx + s * 10, 27, cx + s * 14, 20, MID)
    end
    poly(K, { { cx, 49 }, { cx + 3, 56 }, { cx - 3, 56 } }, INK)
    poly(K, { { cx - 15, 57 }, { cx, 63 }, { cx + 15, 57 }, { cx + 9, 71 }, { cx, 75 }, { cx - 9, 71 } }, INK)
    for t = -4, 4 do
      local x = cx + t * 3
      local top = 60 + math.floor((4 - math.abs(t)) * 0.8)
      K.line(x, top, x, top + 4 + rnd(2), "f2ecd8"); K.line(x + 1, 71 - math.abs(t), x + 1, 67 - math.abs(t), "f2ecd8")
    end
    K.line(cx, 25, cx - 3, 31, INK); K.line(cx - 3, 31, cx + 1, 36, INK)
    -- the faces of those it has taken
    for i = 0, 11 do
      local x, y = 16 + (i * 29) % 124, 150 + (i * 13) % 27
      if math.abs(x - cx) > 8 then
        K.oval(x, y, 5, 6, LIGHT); K.px(x - 2, y - 1, INK); K.px(x + 2, y - 1, INK); K.px(x - 2, y, INK); K.px(x + 2, y, INK)
        K.oval(x, y + 3, 1, 2, INK)
      end
    end
    age(K)
  end)

  piece("plat_timbangan", 156, 108, function(K)
    frame(K)
    hatch(K, function(x, y) return math.min(1, 0.15 + math.abs(x - 78) / 120 + y / 260) end)
    -- the hand that holds it
    K.oval(82, 12, 16, 10, INK)
    for f = 0, 4 do
      K.thick(68 + f * 7, 16, 64 + f * 9, 31 + (f % 2) * 3, 1.6, INK)
      K.line(64 + f * 9, 31 + (f % 2) * 3, 67 + f * 8, 39, INK)
    end
    K.thick(26, 28, 130, 56, 1.8, INK)
    K.rect(81, 28, 3, 64, INK)
    poly(K, { { 66, 101 }, { 98, 101 }, { 88, 88 }, { 76, 88 } }, INK)
    for _, e in ipairs({ { 28, 29, 56 }, { 128, 55, 82 } }) do
      K.line(e[1], e[2], e[1] - 21, e[3], INK); K.line(e[1], e[2], e[1] + 21, e[3], INK)
      poly(K, { { e[1] - 25, e[3] }, { e[1] + 25, e[3] }, { e[1] + 14, e[3] + 11 }, { e[1] - 14, e[3] + 11 } }, INK)
    end
    -- a heart, nailed, weighing nothing
    K.oval(21, 43, 9, 9, DARK); K.oval(36, 43, 9, 9, DARK)
    poly(K, { { 12, 46 }, { 45, 46 }, { 29, 57 } }, DARK)
    for _, n in ipairs({ { 14, 26 }, { 29, 22 }, { 43, 27 } }) do K.line(n[1], n[2], n[1] + 3, n[2] + 20, INK); K.rect(n[1] - 2, n[2] - 1, 6, 2, INK) end
    -- a crown, with an eye in it
    poly(K, { { 108, 81 }, { 148, 81 }, { 150, 54 }, { 139, 66 }, { 128, 48 }, { 117, 66 }, { 106, 54 } }, INK)
    K.oval(128, 72, 10, 6, PAPER); K.oval(128, 72, 4, 5, INK); K.px(130, 70, "ffffff")
    age(K)
  end)

  piece("plat_desa", 156, 108, function(K)
    frame(K)
    hatch(K, function(x, y) return math.min(1, 0.25 + (95 - y) / 120 + math.abs(x - 78) / 300) end)
    -- the face in the sky
    K.oval(78, 30, 40, 26, INK)
    for _, s in ipairs({ -1, 1 }) do
      poly(K, { { 78 + s * 28, 14 }, { 78 + s * 58, 5 }, { 78 + s * 38, 30 } }, INK)
      poly(K, { { 78 + s * 7, 22 }, { 78 + s * 27, 13 }, { 78 + s * 23, 29 } }, PAPER)
      K.rect(78 + s * 18, 20, 2, 4, INK)
    end
    poly(K, { { 49, 36 }, { 78, 43 }, { 107, 36 }, { 98, 49 }, { 78, 54 }, { 58, 49 } }, PAPER)
    for t = 0, 10 do K.line(53 + t * 5, 38, 55 + t * 5, 50, INK) end
    -- the spring
    poly(K, { { 56, 102 }, { 100, 102 }, { 90, 80 }, { 66, 80 } }, DARK)
    K.rect(64, 74, 28, 8, INK)
    for i = 0, 6 do K.line(78, 74, 62 + i * 5, 60 + (i % 3) * 4, LIGHT) end
    -- strings, and the people on the end of them, who have no faces
    for i, x in ipairs({ 15, 31, 47, 109, 125, 141 }) do
      local d = x < 78 and 1 or -1
      K.line(78 + (x - 78) * 0.45, 48, x + d * 4, 72, MID)
      K.oval(x + d * 4, 79, 6, 7, INK); K.oval(x + d * 4, 79, 4, 5, "f2ecd8")
      poly(K, { { x - 8, 103 }, { x + 9, 103 }, { x + d * 4 + 5, 85 }, { x + d * 4 - 5, 85 } }, INK)
    end
    age(K)
  end)

  piece("foto_mbah", 92, 116, function(K)
    frame(K)
    hatch(K, function(x, y)
      local slope = math.abs(x - 46) * 1.25 + 12
      if y > slope and y < 84 then return 0.55 end
      return 0.1 + y / 700
    end)
    poly(K, { { 9, 111 }, { 17, 84 }, { 34, 76 }, { 58, 76 }, { 75, 84 }, { 83, 111 } }, INK)
    K.line(34, 78, 41, 108, MID); K.line(58, 78, 51, 108, MID)
    K.oval(46, 55, 19, 23, INK); K.oval(46, 55, 17, 21, "a89b78")
    -- blangkon
    poly(K, { { 26, 46 }, { 28, 32 }, { 37, 24 }, { 55, 24 }, { 64, 32 }, { 66, 46 }, { 46, 40 } }, INK)
    K.line(31, 38, 46, 32, MID); K.line(46, 32, 61, 38, MID)
    for _, s in ipairs({ -1, 1 }) do
      K.thick(46 + s * 4, 48, 46 + s * 13, 46, 1.4, "f2ecd8")
      K.line(46 + s * 5, 53, 46 + s * 11, 52, INK)
      K.line(46 + s * 14, 54, 46 + s * 16, 59, DARK)
    end
    K.line(46, 52, 44, 63, DARK); K.line(44, 63, 48, 64, DARK)
    poly(K, { { 29, 63 }, { 46, 69 }, { 63, 63 }, { 58, 82 }, { 46, 101 }, { 34, 82 } }, "f2ecd8")
    for i = -3, 3 do K.line(46 + i * 4, 72, 46 + i * 2, 93 - math.abs(i) * 3, LIGHT) end
    K.line(39, 70, 53, 70, DARK)
    for i = 1, 120 do K.px(3 + rnd(86), 3 + rnd(110), PAPER, 0.6) end
    for i = 1, 5 do local x = rnd(92); K.line(x, rnd(40), x + rnd(12) - 6, 60 + rnd(50), PAPER, 0.5) end
  end)

  -- The book itself: a cover rubbed through at the corners, holding a block of dirty leaves.
  piece("buku_buluk", 408, 228, function(K)
    K.rect(0, 4, 408, 224, "0e0807"); K.rect(1, 5, 406, 222, "33171a")
    for i = 1, 2600 do K.px(2 + rnd(404), 6 + rnd(220), ({ "4a2224", "241012", "5a3128", "1c0c0d" })[rnd(4) + 1]) end
    for i = 1, 40 do local x, y = rnd(400), 6 + rnd(216); K.line(x, y, x + rnd(26) - 13, y + rnd(18) - 9, "7b6248", 0.45) end
    for _, c in ipairs({ { 3, 7 }, { 391, 7 }, { 3, 211 }, { 391, 211 } }) do
      K.rect(c[1], c[2], 14, 14, "5d4a26"); K.rect(c[1] + 2, c[2] + 2, 10, 10, "7d6a38")
      for i = 1, 30 do K.px(c[1] + rnd(14), c[2] + rnd(14), rnd(2) == 0 and "3d5a48" or "2b2012") end
    end
    -- the leaves underneath, none of them the same length
    for i = 4, 0, -1 do
      for y = 10 + i, 215 + i do
        local l = 12 - i + rnd(3) + math.floor(2 + 2 * math.sin(y * 0.11 + i))
        local r = 396 + i - rnd(3) - math.floor(2 + 2 * math.sin(y * 0.07 + i * 2))
        K.rect(l, y, r - l, 1, ({ "a2906a", "8a7754", "98855f", "7d6b49", "8f7c58" })[i + 1])
      end
    end
    for d = 0, 26 do
      local al = (1 - d / 27) ^ 2 * 0.7
      K.rect(203 - d, 11, 1, 204, "1d1308", al); K.rect(204 + d, 11, 1, 204, "1d1308", al)
    end
    K.rect(203, 10, 2, 206, "120b04")
    -- what is left of the ribbon
    for y = 2, 19 do K.rect(215 + (y > 12 and 1 or 0), y, 6 - (y > 14 and rnd(3) or 0), 1, "5e1a1e") end
  end)

  -- One leaf of it, left or right: foxed, water stained, creased, torn at its outer edge.
  for _, side in ipairs({ "kiri", "kanan" }) do
    piece("kertas_" .. side, 191, 204, function(K)
      local W, H = 191, 204
      local function out_x(x) if side == "kiri" then return x else return W - 1 - x end end
      local tears = {}
      for i = 1, 5 do tears[i] = { 12 + rnd(180), 5 + rnd(13), 5 + rnd(17) } end
      tears[6] = { 196, 30, 34 }
      local function edge(y)
        local d = 1 + math.floor(1.5 + 1.5 * math.sin(y * 0.31) + 1.2 * math.sin(y * 0.093 + 2)) + rnd(2)
        for _, t in ipairs(tears) do
          local u = math.abs(y - t[1]) / t[3]
          if u < 1 then d = math.max(d, math.floor(t[2] * (1 - u) ^ 1.3) + rnd(3)) end
        end
        return d
      end
      for y = 0, H - 1 do
        local e = edge(y)
        for x = e, W - 1 do
          local ox = out_x(x)
          local c = "d8c99f"
          local v = math.sin(x * 0.043 + y * 0.021) + math.sin(y * 0.057 - x * 0.012 + 1.3)
          if v > 1.1 then c = "cbb988" elseif v < -1.1 then c = "e1d5af" end
          K.px(ox, y, c)
          local rim = math.min(x - e, y, H - 1 - y)
          if rim < 2 then K.px(ox, y, "4e3816", 0.75)
          elseif rim < 16 then K.px(ox, y, "7a5a22", 0.42 * (1 - rim / 16) ^ 1.4) end
          if rnd(9) == 0 then K.px(ox, y, "a78d55", 0.5) end
        end
      end
      local function stain(cx, cy, r, col, al, ring)
        for y = math.max(0, cy - r), math.min(H - 1, cy + r) do for x = math.max(0, cx - r), math.min(W - 1, cx + r) do
          local wob = 1 + 0.16 * math.sin(math.atan(y - cy, x - cx) * 6)
          local d = math.sqrt((x - cx) ^ 2 + (y - cy) ^ 2) / (r * wob)
          if d < 1 and x >= 0 then
            local ox = out_x(x)
            if x > 24 or y % 1 == 0 then K.px(ox, y, col, ring and (d > 0.88 and al or al * 0.25) or al * (1 - d)) end
          end
        end end
      end
      stain(60 + rnd(100), 140 + rnd(50), 34 + rnd(16), "7d5c1f", 0.3, true)
      stain(50 + rnd(110), 10 + rnd(40), 24 + rnd(14), "7d5c1f", 0.24, true)
      for i = 1, 24 do stain(34 + rnd(150), 6 + rnd(192), 2 + rnd(4), "6b3f12", 0.5, false) end
      stain(W - 14, H - 10, 34, "2a1605", 0.6, false)
      -- creases: a dark line with a light one beside it
      for i = 1, 4 do
        local x, y, dx = 40 + rnd(120), rnd(120), rnd(60) - 30
        local x2, y2 = x + dx, y + 50 + rnd(70)
        K.line(out_x(x), y, out_x(math.min(W - 1, math.max(30, x2))), math.min(H - 1, y2), "6e5828", 0.28)
        K.line(out_x(x + 1), y, out_x(math.min(W - 1, math.max(30, x2 + 1))), math.min(H - 1, y2), "f3e9c8", 0.3)
      end
      -- a hole where something has eaten through
      local hx, hy = 150 + rnd(20), 178 + rnd(12)
      if side == "kiri" then hx, hy = 162, 10 end
    end)
  end

  return out
end
