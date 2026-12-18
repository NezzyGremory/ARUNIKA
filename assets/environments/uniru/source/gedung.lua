-- The main building, 448 x 150, seen across the courtyard: a tower in the middle, two wings
-- of four floors, corner towers with gold screens, and lower pavilions at both ends. Its
-- colours are paler and bluer than those of the street, because air lies between.
local canvas = dofile(ENV .. "/desa_pendek/source/kanvas.lua")
local daun = dofile(ENV .. "/shared/source/daun.lua")
local L = dofile(ENV .. "/uniru/source/lambang.lua")
local INK = "3c4468"
local W = { "f4f3f2", "e2e2ea", "c6cbde", "a3abc8", "7f89ae" }
local GLASS = { "2f4874", "3f6296", "5a88bc", "8cbce0", "c4e4f6" }
local G = { "1e5450", "2c7064", "459078", "84c0a4" }
local GOLD = { "94763c", "caa04c", "ecc862" }

return function(rnd)
  local out = {}
  local function piece(name, w, h, paint) local K = canvas(w, h); paint(K, daun(K, rnd)); out[#out + 1] = { name, K } end

  piece("gedung", 448, 150, function(K, D)
    local C, BASE = 224, 150
    local function pane(x, y, w, h)
      K.rect(x, y, w, h, GLASS[1]); K.rect(x + 1, y + 1, w - 2, h - 2, GLASS[2])
      -- The sky lies in the upper panes, the garden in the lower ones.
      for j = y + 1, y + h - 2 do for i = x + 1, x + w - 2 do
        local t = (j - y) / h; local d = (i + j) % 19
        if t < 0.45 and d < 7 then K.px(i, j, GLASS[4]) elseif t < 0.6 and d < 11 then K.px(i, j, GLASS[3]) elseif t > 0.8 and (i * 3 + j) % 4 == 0 then K.px(i, j, "4c7c88") end
      end end
      K.line(x, y, x + w - 1, y, INK); K.line(x, y + h, x + w - 1, y + h, W[1])
    end
    local function window(x, y, w, h)
      pane(x, y, w, h); K.line(x + w // 2, y + 1, x + w // 2, y + h - 1, W[3]); K.line(x + 1, y + h // 3, x + w - 2, y + h // 3, W[3])
      -- A slab over it, and the shade it throws.
      K.rect(x - 1, y - 3, w + 2, 2, W[1]); K.rect(x - 1, y - 1, w + 2, 1, W[4]); K.rect(x, y, w, 2, GLASS[1])
    end
    local function screen(x, y, w, h)
      K.rect(x, y, w, h, INK); K.rect(x + 1, y + 1, w - 2, h - 2, G[2]); K.rect(x + 1, y + 1, 1, h - 2, G[4]); K.rect(x + w - 3, y + 1, 2, h - 2, G[1])
      -- Pointed openings one over the other, filled with gold work.
      local n = math.floor((h - 4) / 30); local tall = (h - 4) // n
      for k = 0, n - 1 do
        local foot = y + h - 4 - k * tall
        for up = 0, tall - 4 do for i = -(w // 2), w // 2 do
          local s = L.dalam(i, up, w - 5, tall - 3, 0.5)
          if s then local at = { x + w // 2 + i, foot - up }
            if s > 0.84 then K.px(at[1], at[2], GOLD[3]) elseif L.kisi(i, up - tall // 2, 8) then K.px(at[1], at[2], GOLD[2]) else K.px(at[1], at[2], G[1]) end end
        end end
      end
    end
    local function block(x, top, w, shade)
      K.rect(x, top, w, BASE - top, shade or W[2]); K.rect(x, top, 1, BASE - top, INK); K.rect(x + w - 1, top, 1, BASE - top, INK); K.rect(x + 1, top, 2, BASE - top, W[1]); K.rect(x + w - 6, top, 5, BASE - top, W[3])
      -- Parapet with its coping and shadow.
      K.rect(x - 2, top - 5, w + 4, 6, W[1]); K.rect(x - 2, top - 6, w + 4, 1, INK); K.rect(x - 2, top - 2, w + 4, 2, W[3]); K.rect(x - 2, top + 1, w + 4, 1, INK); K.rect(x + 1, top + 2, w - 2, 3, W[4])
    end

    -- Things on the roofs, behind the parapets.
    for _, x in ipairs({ 92, 330 }) do K.box(x, 22, 26, 14, W[3], INK); K.rect(x + 1, 23, 24, 2, W[1]); for i = 0, 3 do K.rect(x + 3 + i * 6, 28, 4, 5, W[5]) end end
    for _, x in ipairs({ 124, 312 }) do K.box(x, 20, 12, 16, "d89048", INK); K.rect(x + 1, 21, 3, 14, "f0b870"); K.line(x, 26, x + 11, 26, "a86a38") end
    K.line(C, 0, C, 10, INK); K.line(C - 4, 3, C + 4, 3, INK); K.line(C - 2, 6, C + 2, 6, INK); K.px(C, 0, "e05848")

    -- Wings: four floors, five bays, a strip of fins between the bays.
    local FLOORS = { 44, 71, 97, 123 }
    for _, side in ipairs({ 0, 1 }) do
      local x0 = side == 0 and 78 or 266
      block(x0, 38, 104, side == 0 and W[2] or "d8dae6")
      for f, y in ipairs(FLOORS) do
        if f > 1 then K.rect(x0 + 1, y - 6, 102, 2, W[1]); K.rect(x0 + 1, y - 4, 102, 1, W[4]); K.rect(x0 + 1, y - 7, 102, 1, W[3]) end
        for b = 0, 3 do
          local wx = x0 + 6 + b * 25
          window(wx, y + 2, 18, f == 4 and 20 or 15)
          if f == 2 or f == 3 then
            -- Balconies on the two middle floors, some with plants.
            K.rect(wx - 1, y + 15, 20, 1, INK); for i = 0, 19, 3 do K.line(wx - 1 + i, y + 11, wx - 1 + i, y + 15, W[5]) end; K.rect(wx - 1, y + 10, 20, 1, W[1])
            if (b * 3 + f + side) % 4 == 0 then D.gumpal(wx + 6, y + 11, 5, 3, 0.4, { "2c5468", "35685e", "4a8468", "68a070", "90bc78", "b4d488", "d0e49c" }) end
          end
        end
      end
      for b = 1, 3 do local fx = x0 + b * 25 - 1; K.rect(fx, 39, 3, 110, W[2]); K.rect(fx, 39, 1, 110, W[1]); K.rect(fx + 2, 39, 1, 110, W[4]) end
      K.rect(x0 + 1, 39, 102, 2, G[2])
    end

    -- Corner towers with their screens.
    for _, x in ipairs({ 46, 370 }) do block(x, 25, 32, W[2]); screen(x + 7, 34, 18, 86); K.rect(x + 1, 123, 30, 1, W[4]); window(x + 7, 129, 18, 17); K.rect(x + 9, 17, 14, 2, G[2]) end
    -- Pavilions at the two ends, three floors, a roof garden on top.
    for _, side in ipairs({ 0, 1 }) do
      local x = side == 0 and 2 or 402
      for i = 0, 5 do D.gumpal(x + 4 + i * 7, 59, 6, 4, 0.2, { "2c5468", "35685e", "4a8468", "68a070", "90bc78", "b4d488", "d0e49c" }) end
      block(x, 65, 44, side == 0 and W[2] or "d8dae6")
      for f, y in ipairs({ 73, 99, 125 }) do window(x + 5, y, 15, 15); window(x + 24, y, 14, 15); if f > 1 then K.rect(x + 1, y - 7, 42, 2, W[1]); K.rect(x + 1, y - 5, 42, 1, W[4]) end end
    end

    -- The tower: curtain of glass between two tall screens, the mark over it.
    block(C - 46, 18, 92, W[2]); K.rect(C - 45, 19, 90, 2, G[2])
    K.box(C - 18, 12, 36, 4, W[2], INK)
    screen(C - 41, 28, 18, 88); screen(C + 23, 28, 18, 88)
    K.rect(C - 18, 23, 36, 22, W[1]); L.lambang(K, C, 23, 22, { G[1], "6aa860", GOLD[3], G[1] })
    for f = 0, 2 do for b = 0, 2 do pane(C - 18 + b * 12, 47 + f * 24, 12, 20) end; K.rect(C - 19, 68 + f * 24, 38, 3, W[1]); K.rect(C - 19, 70 + f * 24, 38, 1, W[4]) end
    for b = 0, 3 do K.rect(C - 18 + b * 12 - (b == 3 and 1 or 0), 46, 1, 72, W[1]) end

    -- Entrance: deep green canopy on pillars, doors of glass with the light on behind.
    K.rect(C - 54, 117, 108, 10, INK); K.rect(C - 53, 118, 106, 3, G[4]); K.rect(C - 53, 121, 106, 5, G[2]); K.rect(C - 53, 125, 106, 1, GOLD[3])
    K.rect(C - 42, 127, 84, 23, W[5]); K.rect(C - 42, 127, 84, 3, INK)
    for b = 0, 5 do pane(C - 36 + b * 12, 131, 12, 19); K.rect(C - 34 + b * 12, 133, 8, 2, "f4e8b0"); K.line(C - 30 + b * 12, 140, C - 30 + b * 12, 144, GOLD[3]) end
    for _, x in ipairs({ -48, -20, 17, 45 }) do K.rect(C + x, 127, 4, 23, W[1]); K.rect(C + x + 3, 127, 1, 23, W[4]); K.rect(C + x - 1, 127, 1, 23, INK) end
    K.word3(C - 10, 119, "UNIRU", "f8f4e0")
    -- Clean light across the fronts, whole steps of it.
    for y = 18, 149 do for x = 2, 445 do if (x + y * 0.8) % 180 < 34 and (x + y) % 2 == 0 and K.get(x, y) then K.px(x, y, "ffffff", 0.10) end end end
    K.rect(0, 149, 448, 1, INK)
  end)

  -- The lecture block that looks over the trees further along the street.
  piece("gedung_b", 190, 124, function(K)
    local function px(...) K.rect(...) end
    px(0, 12, 190, 112, W[2]); px(0, 6, 190, 6, W[1]); px(0, 5, 190, 1, INK); px(0, 10, 190, 2, W[3]); px(0, 12, 190, 2, G[2]); px(0, 14, 190, 2, W[4])
    for f = 0, 2 do for b = 0, 8 do if b ~= 4 then
      local x, y = 6 + b * 20, 24 + f * 32
      K.rect(x, y, 16, 20, GLASS[2]); for j = 0, 19 do for i = 0, 15 do if j < 9 and (i + j) % 17 < 6 then K.px(x + i, y + j, GLASS[4]) elseif (i + j) % 17 < 10 and j < 12 then K.px(x + i, y + j, GLASS[3]) end end end
      K.rect(x - 1, y - 3, 18, 2, W[1]); K.rect(x - 1, y - 1, 18, 1, W[4]); K.rect(x, y, 16, 1, INK); K.rect(x + 8, y, 1, 20, W[3]); K.rect(x, y + 20, 16, 1, W[1]); K.rect(x + 17, 16, 2, 108, W[3])
    end end; K.rect(0, 48 + f * 32, 190, 2, W[1]); K.rect(0, 50 + f * 32, 190, 1, W[4]) end
    K.rect(82, 0, 26, 124, W[1]); K.rect(81, 0, 1, 124, INK); K.rect(108, 0, 1, 124, INK); K.rect(82, 0, 26, 1, INK); K.rect(103, 1, 5, 123, W[3]); K.rect(86, 8, 16, 110, G[2]); K.rect(86, 8, 1, 110, G[4])
    for k = 0, 2 do for up = 0, 32 do for i = -7, 7 do local s = L.dalam(i, up, 13, 33, 0.5); if s then K.px(94 + i, 114 - k * 36 - up, s > 0.82 and GOLD[3] or L.kisi(i, up - 16, 8) and GOLD[2] or G[1]) end end end end
    K.rect(0, 5, 1, 119, INK); K.rect(189, 5, 1, 119, INK)
  end)

  -- Courtyard seen through the fence: lawns, a drive, clipped beds. Repeats every 256.
  piece("halaman", 256, 46, function(K, D)
    for y = 0, 45 do for x = 0, 255 do K.px(x, y, y < 12 and "5d9a58" or y < 26 and "4c8850" or "3c7449") end end
    for _ = 1, 420 do local x, y = rnd(256), rnd(46); K.px(x, y, ({ "78b060", "3a6f48", "8cc068", "2f6344" })[rnd(4) + 1]) end
    K.rect(0, 6, 256, 5, "c9c4cf"); K.rect(0, 6, 256, 1, "e4e0e4"); K.rect(0, 11, 256, 1, "8a87a0"); for x = 0, 255, 14 do K.line(x, 7, x - 2, 10, "aaa6b8") end
    for i = 0, 17 do local x = i * 15; D.gumpal(x, 2, 8, 4, -0.1); if i < 2 then D.gumpal(x + 256, 2, 8, 4, -0.1) end end
    for _, b in ipairs({ { 40, 22, 18 }, { 120, 20, 22 }, { 204, 23, 18 } }) do for i = 0, 5 do D.gumpal(b[1] - b[3] + i * b[3] * 0.4, b[2], 6, 4, 0.1) end; for _ = 1, 9 do D.kembang(b[1] - b[3] + rnd(b[3] * 2), b[2] - 3 + rnd(5), ({ "e8c04c", "e0704c", "f4f0e8" })[rnd(3) + 1]) end end
    for i = 0, 20 do D.rumput(rnd(256), 40 + rnd(6), 3, 5, 3) end
  end)
  -- The drive from the gate to the doors, narrowing with distance; 150 wide at the street.
  piece("jalan_masuk", 150, 46, function(K)
    for y = 0, 45 do
      local t = y / 45; local half = 34 + t ^ 1.3 * 41
      for i = -math.floor(half), math.floor(half) - 1 do
        local u = i / half
        local row = math.floor(t ^ 0.6 * 11); local col = math.floor(u * 7 + row % 2 * 0.5)
        local c = ({ "b3adbe", "a7a1b4", "bdb7c4", "aca6b6" })[(row * 3 + col * 5) % 4 + 1]
        K.px(75 + i, y, c)
        if math.abs(math.abs(u) - 0.96) < 0.03 then K.px(75 + i, y, "e2dce0") end
        if math.abs(u) < 0.02 and y % 9 < 5 then K.px(75 + i, y, "f0e8d0") end
      end
      if math.floor(t ^ 0.6 * 11) ~= math.floor(((y - 1) / 45) ^ 0.6 * 11) and y > 0 then K.line(75 - half + 2, y, 75 + half - 3, y, "938da4", 0.8) end
    end
  end)
  return out
end
