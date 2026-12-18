-- The road to the market: worn asphalt with its holes, the stone bank above the river,
-- boulders, rice, ferns, a pole, a farm and what stands in the fields. Lit from the left,
-- by a low sun. Origin of every piece is its foot unless the builder says otherwise.
local canvas = dofile(ENV .. "/desa_pendek/source/kanvas.lua")
local daun = dofile(ENV .. "/shared/source/daun.lua")
local INK = "2a2230"

local function hexn(h) return { tonumber(h:sub(1, 2), 16), tonumber(h:sub(3, 4), 16), tonumber(h:sub(5, 6), 16) } end
local function mix(a, b, t)
  a, b = hexn(a), hexn(b)
  return string.format("%02x%02x%02x", math.floor(a[1] + (b[1] - a[1]) * t + 0.5), math.floor(a[2] + (b[2] - a[2]) * t + 0.5), math.floor(a[3] + (b[3] - a[3]) * t + 0.5))
end

return function(rnd)
  local out = {}
  local function piece(name, w, h, paint) local K = canvas(w, h); paint(K, daun(K, rnd)); out[#out + 1] = { name, K } end
  local function unit() return rnd(1000) / 1000 end

  -- Asphalt, 256 wide and the same at both ends, so it can run on for ever. The piece is 34
  -- high and its top lies on y 172 of the road; the middle of the lane is row 20.
  piece("aspal", 256, 34, function(K)
    for y = 0, 33 do for x = 0, 255 do
      local h = (x * 73 + y * 151 + (x * y) % 7 * 13) % 17
      local c
      if y < 4 then c = h < 3 and "a89c88" or (h < 7 and "8c8272" or "7a7062")
      elseif y < 6 then c = "5a5662"
      elseif y < 28 then
        c = "4a4856"
        if h == 0 then c = "605e6c" elseif h == 1 then c = "3a3844" elseif h == 2 then c = "56546a" end
        if y < 9 then c = mix(c, "6a6678", 0.35) end
      elseif y < 30 then c = h < 8 and "6a6258" or "52504a"
      else c = h < 4 and "7a6e5a" or "5a5044" end
      K.px(x, y, c)
    end end
    -- The faded edge line, in dashes.
    for x = 0, 255 do if (x // 18) % 3 ~= 1 then K.px(x, 5, "b4b0a4", 0.7); K.px(x, 6, "9a968c", 0.4) end end
    for x = 0, 255 do if (x // 24) % 2 == 0 then K.px(x, 26, "aaa49a", 0.45) end end
    -- Tyre wear down the lane, lighter than the rest.
    for x = 0, 255 do if (x * 7) % 5 ~= 0 then K.px(x, 15, "6a687a", 0.5); K.px(x, 21, "6a687a", 0.45) end end
    -- Cracks, kept away from the ends of the tile.
    for i = 1, 7 do
      local x, y = 12 + rnd(220), 9 + rnd(16)
      for s = 1, 6 + rnd(12) do
        K.px(x, y, "2a2832"); x = x + (rnd(3) - 1 + 1); y = y + (rnd(3) - 1)
        if y < 8 then y = 8 elseif y > 27 then y = 27 end
      end
    end
    -- Patches of gravel where the surface has gone.
    for i = 1, 5 do
      local x, y = 10 + rnd(230), 10 + rnd(15)
      K.oval(x, y, 3 + rnd(3), 1.5, "74685a"); K.px(x - 1, y, "9a8c78"); K.px(x + 1, y, "86786a")
    end
  end)

  local function hole(name, w, h, rim)
    piece(name, w, h, function(K)
      local cx, cy = w / 2 - 0.5, h / 2 - 0.5
      -- Broken edge: crumbs of asphalt, then the hole, deep on the sun's far side.
      K.oval(cx, cy, w / 2, h / 2, "605a62", function(x, y) return (x * 5 + y * 11) % 3 ~= 0 end)
      K.oval(cx, cy + 0.5, w / 2 - 1.5, h / 2 - 1, "383440")
      K.oval(cx, cy + 0.8, w / 2 - 3, h / 2 - 1.8, "24222c")
      for x = 1, w - 2 do
        local d = ((x - cx) / (w / 2 - 1.5)) ^ 2
        if d < 1 then K.px(x, math.floor(cy - (h / 2 - 1) * math.sqrt(1 - d) + 0.5), "7a7484") end
      end
      -- A lit lip on the far wall, gravel in the bottom.
      K.line(cx - w / 4, cy - h / 4, cx + w / 4, cy - h / 4, "6a6478", 0.8)
      for i = 1, w // 4 do K.px(cx - w / 3 + rnd(math.floor(w * 0.66)), cy + 1, rnd(2) == 0 and "5a5260" or "423e4a") end
      for i = 1, rim do K.px(1 + rnd(w - 2), 1 + rnd(h - 2), "8a8294", 0.8) end
    end)
  end
  hole("lubang_a", 26, 9, 4); hole("lubang_b", 18, 7, 3); hole("lubang_c", 40, 12, 7)
  -- A patch laid long ago and gone dull.
  piece("tambalan", 44, 9, function(K)
    K.rect(1, 1, 42, 7, "3a3844")
    for i = 1, 40 do K.px(2 + rnd(40), 2 + rnd(5), rnd(2) == 0 and "4a4856" or "2e2c38") end
    K.line(1, 1, 42, 1, "6a6678", 0.8); K.line(1, 8, 42, 8, "24222c")
    K.line(1, 2, 1, 7, "5a5668"); K.line(42, 2, 42, 7, "24222c")
  end)

  -- The bank: grass lip over river stones, then the damp at the water. 128 wide, seamless.
  piece("tanggul", 128, 40, function(K, D)
    local x = 0
    local rows = { { 7, 8 }, { 15, 8 }, { 23, 8 } }
    for r, row in ipairs(rows) do
      x = (r % 2 == 0) and -9 or 0
      while x < 128 do
        local w = 14 + rnd(10)
        if x + w > 128 and x + w < 128 + 4 then w = 128 - x end
        local tone = rnd(4)
        local c = ({ "6a6a78", "7c7a86", "5e5e6c", "8a8690" })[tone + 1]
        for yy = 0, row[2] - 1 do for xx = 0, w - 2 do
          local px = x + xx
          if px >= 0 and px < 128 then
            local k = c
            if yy == 0 then k = mix(c, "c8b8a8", 0.45) elseif yy >= row[2] - 2 then k = mix(c, "2a2838", 0.4) end
            if xx == 0 then k = mix(c, "e0c8b0", 0.3) elseif xx >= w - 3 then k = mix(c, "2a2838", 0.35) end
            K.px(px, row[1] + yy, k)
          end
        end end
        x = x + w
      end
    end
    for xx = 0, 127 do for yy = 6, 30 do
      local at = K.get(xx, yy)
      if not at then K.px(xx, yy, "34323f") end
    end end
    -- Moss, and the dark of the foot where the water reaches.
    for i = 1, 70 do K.px(rnd(128), 8 + rnd(18), rnd(3) == 0 and "6a9a48" or "4a7a3c", 0.75) end
    for yy = 26, 39 do for xx = 0, 127 do K.px(xx, yy, mix("3a3a48", "1c2438", (yy - 26) / 13)) end end
    for xx = 0, 127 do if (xx * 5) % 7 < 3 then K.px(xx, 30 + (xx % 3), "5a5a70", 0.5) end end
    -- Grass on the lip, with its own light from the left.
    for xx = 0, 127 do
      local h = 3 + ((xx * 13) % 5)
      for yy = 0, h do K.px(xx, 6 - yy + 1, yy < 2 and "3c6a34" or (yy < h - 1 and "5a8c3e" or "98c452")) end
    end
    for i = 1, 30 do local gx = rnd(128); K.line(gx, 3, gx + rnd(3) - 1, 0, "b4d868", 0.8) end
  end)

  local function boulder(name, w, h)
    piece(name, w, h, function(K)
      K.oval(w / 2, h * 0.58, w / 2, h * 0.46, "2a2a38")
      K.oval(w / 2 - 0.5, h * 0.52, w / 2 - 1, h * 0.46 - 1, "5e5e6e")
      K.oval(w / 2 - 1.5, h * 0.45, w / 2 - 3, h * 0.38, "7a7a8a")
      K.oval(w / 2 - 3, h * 0.36, w / 3, h * 0.25, "a09aa0")
      K.oval(w / 2 - 4, h * 0.3, w / 5, h * 0.12, "e8d8c0", nil, 0.9)
      -- Moss at the top, wet dark at the waterline, cracks across the face.
      for i = 1, w do K.px(w / 4 + rnd(math.floor(w / 2)), h * 0.18 + rnd(math.floor(h / 4)), rnd(2) == 0 and "5c8a40" or "3c6a34", 0.85) end
      for i = 1, 2 do K.line(rnd(w), h * 0.3, rnd(w), h * 0.65, "383848", 0.7) end
      for x = 2, w - 3 do K.px(x, h - 2, "c8e4f0", 0.5); if x % 3 == 0 then K.px(x, h - 1, "f0f8f8", 0.7) end end
    end)
  end
  boulder("batu_s", 26, 14); boulder("batu_m", 40, 22); boulder("batu_l", 60, 32)

  -- Rice standing in its paddy: blades that lean with the wind, and the grains that weigh them.
  local function padi(name, w, h, n, lean)
    piece(name, w, h, function(K)
      for i = 1, n do
        local bx = 4 + rnd(w - 8)
        local len = h * 0.55 + rnd(math.floor(h * 0.42))
        local side = (unit() - 0.4) * lean
        local px, py
        for s = 0, len do
          local f = s / len
          local x = bx + side * len * f ^ 1.7
          local y = h - 1 - s
          local c = f < 0.3 and "2c5a30" or (f < 0.65 and "5a9a3a" or (f < 0.9 and "98c050" or "d6d878"))
          K.px(x, y, c)
          if f > 0.5 and f < 0.9 then K.px(x + 1, y, mix(c, "2c5a30", 0.45), 0.7) end
          px, py = x, y
        end
        if rnd(3) > 0 then
          -- The ear, bent over the top and golden.
          for s = 1, 6 do
            K.px(px + s * 0.9 * (side >= 0 and 1 or -1), py + (s * s) / 14, s < 3 and "e0b848" or "c89a38")
            K.px(px + s * 0.9 * (side >= 0 and 1 or -1), py + (s * s) / 14 - 1, "f6dc88", 0.8)
          end
        end
      end
    end)
  end
  padi("padi_a", 56, 46, 28, 0.5); padi("padi_b", 60, 40, 30, 0.7); padi("padi_c", 48, 52, 22, 0.35)

  -- A thick low mat of paddy to stand the clumps in, and nothing seen through it.
  piece("sawah_dasar", 256, 36, function(K)
    for y = 0, 35 do for x = 0, 255 do
      local h = (x * 37 + y * 101) % 13
      local c = mix("557c3c", "7a9c42", y / 35)
      if h == 0 then c = "385a30" elseif h == 1 then c = "a8c45a" elseif h == 2 then c = "d2c860" end
      K.px(x, y, c)
    end end
    for x = 0, 255, 16 do for y = 4, 35, 5 do K.line(x + (y % 7), y, x + (y % 7) + 2, y - 4, "345630", 0.6) end end
    for x = 0, 255 do K.px(x, 0, "9ccc58", 0.5) end
  end)

  piece("alang", 28, 30, function(K)
    for i = 1, 16 do
      local bx = 3 + rnd(22)
      local len = 10 + rnd(18)
      local lean = (unit() - 0.5) * 0.7
      for s = 0, len do
        local f = s / len
        K.px(bx + lean * len * f ^ 1.6, 29 - s, f < 0.4 and "345c32" or (f < 0.8 and "6a9a40" or "c4d46c"))
      end
    end
    for i = 1, 4 do local x, y = 4 + rnd(20), 8 + rnd(12); K.rect(x, y, 2, 2, "fff4e0"); K.px(x, y, "ffffff"); K.px(x + 1, y + 1, "f0d08a") end
  end)

  piece("pakis", 70, 54, function(K, D)
    -- Fronds thrown out of the crown, the sun behind them.
    for n = 0, 15 do
      local a = math.pi * (1.05 + n / 15 * 0.92)
      local len = 22 + rnd(18)
      local px, py = 35, 52
      for s = 0, len do
        local f = s / len
        local x = 35 + math.cos(a) * s * 0.95
        local y = 52 + math.sin(a) * s * 0.9 + f * f * len * 0.5
        K.px(x, y, f < 0.3 and "1c4430" or "2c6a3c")
        for k = -2, 2 do
          if s > 4 and s % 2 == 0 then
            local lx, ly = x + math.sin(a) * k * (1 - f) * 2.2, y - math.cos(a) * k * (1 - f) * 2.2 + math.abs(k) * 0.7
            K.px(lx, ly, mix("2c6a3c", "a8d060", (f * 0.7 + (a < 4.2 and 0.25 or 0))))
          end
        end
      end
    end
  end)

  piece("bunga", 46, 34, function(K)
    for i = 1, 14 do
      local bx = 4 + rnd(38)
      local len = 10 + rnd(20)
      local lean = (unit() - 0.5) * 0.5
      for s = 0, len do K.px(bx + lean * len * (s / len) ^ 1.4, 33 - s, s < len * 0.5 and "2c5a32" or "58983c") end
      if i % 2 == 0 then
        local tx, ty = bx + lean * len, 33 - len
        K.px(tx, ty, "fff8e0"); K.px(tx - 1, ty, "f0e4c8"); K.px(tx + 1, ty, "f0e4c8"); K.px(tx, ty - 1, "ffffff"); K.px(tx, ty + 1, "f8d068")
      end
    end
  end)

  -- The pole carrying the wires: a pale trunk of concrete with a crossarm of three insulators.
  piece("tiang_listrik", 22, 124, function(K)
    K.rect(9, 6, 4, 118, "7a7684"); K.rect(9, 6, 1, 118, "bab4bc"); K.rect(12, 6, 1, 118, "56525e")
    for y = 20, 118, 14 do K.rect(9, y, 4, 1, "4a4652") end
    K.rect(1, 8, 20, 3, "5a4636"); K.rect(1, 8, 20, 1, "8a6a4c")
    for _, x in ipairs({ 2, 10, 18 }) do K.rect(x, 4, 2, 4, "d8d4cc"); K.rect(x, 4, 1, 4, "fffcf0"); K.px(x, 3, "a8a49c") end
    K.rect(3, 22, 16, 2, "5a4636"); K.rect(3, 22, 16, 1, "8a6a4c")
    K.rect(7, 118, 8, 6, "5a5662")
  end)

  piece("rumah_sawah", 92, 62, function(K)
    -- Plastered walls, a tiled roof with a lit left side, a door and a bamboo veranda.
    K.box(8, 26, 76, 30, "e8dcc0", INK)
    for y = 28, 54 do K.px(9, y, "fff4dc"); K.px(10, y, "f8ecd0"); K.px(82, y, "b0a488"); K.px(83, y, "988c74") end
    for i = 1, 60 do K.px(11 + rnd(70), 28 + rnd(26), rnd(2) == 0 and "cfc2a6" or "f6eed8") end
    for y = 0, 22 do
      local half = 46 - y * 1.0
      for x = 46 - half, 46 + half do
        local c = (x - 46 + half) % 4 < 2 and "b4583c" or "9a4430"
        if x < 46 - half * 0.3 then c = (x - 46 + half) % 4 < 2 and "d6744c" or "bc5c3c" end
        if y % 4 == 3 then c = mix(c, "3c1c1c", 0.35) end
        K.px(x, 4 + y, c)
      end
    end
    K.line(0, 27, 46, 4, INK); K.line(92, 27, 46, 4, INK); K.line(0, 27, 92, 27, INK)
    K.rect(1, 25, 90, 2, "7a3a2c")
    K.box(38, 36, 16, 20, "7a5436", INK); K.rect(39, 37, 14, 3, "a07448"); K.px(50, 47, "f2d078")
    K.box(14, 34, 14, 12, "5a88a0", INK); K.rect(15, 35, 12, 4, "a4d0e0"); K.line(21, 35, 21, 44, INK)
    K.box(62, 34, 14, 12, "5a88a0", INK); K.rect(63, 35, 12, 4, "a4d0e0"); K.line(69, 35, 69, 44, INK)
    K.rect(4, 56, 84, 4, "9a8a70"); K.rect(4, 56, 84, 1, "c8b894")
    for x = 6, 84, 14 do K.rect(x, 48, 2, 8, "7a5a38") end
    K.rect(4, 47, 84, 1, "8a6a40")
  end)

  piece("gubuk", 60, 52, function(K)
    -- A field hut on stilts: thatch above, a bamboo floor and nobody in it.
    for _, x in ipairs({ 6, 18, 40, 52 }) do K.rect(x, 24, 3, 28, "8a6a40"); K.rect(x, 24, 1, 28, "c49a5c"); K.rect(x + 2, 24, 1, 28, "5a4228") end
    K.rect(2, 36, 56, 3, "a88450"); K.rect(2, 36, 56, 1, "d8b878"); K.rect(2, 39, 56, 1, "5a4228")
    for x = 4, 54, 6 do K.line(x, 36, x, 39, "6a5030") end
    K.rect(4, 40, 52, 1, "6a5030")
    for y = 0, 18 do
      local half = 30 - y * 1.2
      for x = 30 - half, 30 + half do
        local c = ((x * 3 + y * 5) % 7 < 3) and "c8a85a" or "a8883c"
        if y > 14 then c = "6a5028" end
        if x < 30 - half * 0.3 then c = mix(c, "ffe8a8", 0.3) end
        K.px(x, 8 + y, c)
      end
    end
    for i = 1, 40 do local x = 6 + rnd(48); K.line(x, 10 + rnd(10), x + rnd(3) - 1, 24, "7a5a2c", 0.5) end
    K.line(0, 27, 30, 8, "5a4228"); K.line(60, 27, 30, 8, "3c2c1a")
  end)

  piece("orang_sawah", 26, 44, function(K)
    K.rect(12, 8, 2, 36, "8a6a40"); K.rect(12, 8, 1, 36, "c49a5c")
    K.rect(1, 17, 24, 2, "8a6a40"); K.rect(1, 17, 24, 1, "c49a5c")
    K.box(7, 15, 12, 14, "b4503c", INK); K.rect(8, 16, 3, 12, "d87858"); K.line(9, 20, 17, 24, "7a3428", 0.6)
    K.box(0, 16, 7, 5, "b4503c", INK); K.box(19, 16, 7, 5, "b4503c", INK)
    K.oval(13, 11, 4, 4, "d8a87a"); K.px(11, 10, INK); K.px(15, 10, INK)
    for x = 2, 24 do K.px(x, 6 + math.abs(x - 13) // 3, "d4b868") end
    for y = 6, 10 do for x = 13 - (y - 6) * 3 - 3, 13 + (y - 6) * 3 + 3 do K.px(x, y - 2, ((x + y) % 2 == 0) and "d4b868" or "a88a48") end end
    K.line(0, 7, 13, 2, "8a6a38"); K.line(26, 7, 13, 2, "5a4a28")
    for i = 1, 8 do K.px(6 + rnd(14), 15 + rnd(14), rnd(2) == 0 and "f4d8a0" or "8a2c24") end
  end)

  piece("jerami", 36, 30, function(K)
    for y = 0, 28 do
      local half = 4 + y * 0.52
      for x = 18 - half, 18 + half do
        local c = ((x * 5 + y * 3) % 6 < 3) and "d4b058" or "b48c38"
        if x < 18 - half * 0.2 then c = mix(c, "f8e0a0", 0.35) end
        if x > 18 + half * 0.5 then c = mix(c, "5a4220", 0.35) end
        K.px(x, 1 + y, c)
      end
    end
    for i = 1, 20 do K.line(18 + rnd(5) - 2, 2, 8 + rnd(20), 28, "7a5c2c", 0.5) end
    K.rect(10, 29, 16, 1, "3c2c18")
  end)

  piece("papan_pasar", 62, 54, function(K)
    K.rect(8, 6, 3, 48, "8a6a40"); K.rect(8, 6, 1, 48, "c49a5c"); K.rect(50, 6, 3, 48, "8a6a40"); K.rect(50, 6, 1, 48, "c49a5c")
    K.box(0, 2, 62, 28, "2a6a58", "f4f0e0"); K.rect(2, 4, 58, 1, "58a890")
    K.word3(5, 8, "PASAR ARUNIKA", "fff6d8")
    K.rect(6, 16, 50, 1, "e8b848"); K.word3(6, 20, "1 KM", "f8d878")
    K.line(48, 22, 56, 22, "f8d878"); K.line(54, 20, 56, 22, "f8d878"); K.line(54, 24, 56, 22, "f8d878")
  end)

  piece("papan_awas", 36, 44, function(K)
    K.rect(17, 24, 3, 20, "6a5a4c"); K.rect(17, 24, 1, 20, "a08a74")
    K.box(1, 0, 34, 26, "f4e4a4", INK)
    K.rect(2, 1, 32, 2, "c0302c")
    for x = 14, 21 do K.px(x, 4, "c0302c"); end
    for y = 4, 10 do for x = 18 - (y - 4), 17 + (y - 4) do K.px(x, y, (x == 18 - (y - 4) or x == 17 + (y - 4) or y == 10) and "c0302c" or "f8f0c8") end end
    K.rect(17, 6, 2, 3, INK); K.px(17, 10, INK)
    K.word3(6, 13, "AWAS", "a02420"); K.word3(6, 19, "LUBANG", "a02420")
  end)

  return out
end
