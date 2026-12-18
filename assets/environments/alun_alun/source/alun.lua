-- Aloen Aloen Arunika, painted a pixel at a time: the book monument and its lettered base, the lawn,
-- the pavilion, kiosks, the carnival stage with its banners and speakers, and the road works with
-- the official car. Lit from the left by a low early sun, like the market the day before. The
-- origin of a piece is its foot unless the builder says otherwise. The carnival's marks are
-- decoration made up for the story; they stand for no real group.
local canvas = dofile(ENV .. "/desa_pendek/source/kanvas.lua")
local huruf = dofile(ENV .. "/pasar/source/huruf.lua")

local function hexn(h) return { tonumber(h:sub(1, 2), 16), tonumber(h:sub(3, 4), 16), tonumber(h:sub(5, 6), 16) } end
local function mix(a, b, t)
  a, b = hexn(a), hexn(b)
  return string.format("%02x%02x%02x", math.floor(a[1] + (b[1] - a[1]) * t + 0.5), math.floor(a[2] + (b[2] - a[2]) * t + 0.5), math.floor(a[3] + (b[3] - a[3]) * t + 0.5))
end
local INK = "1c1a26"
local STONE = { "5a5668", "7c7888", "a29eaa", "c8c4c8", "e8e4e0" }
local WOOD = { "3a2820", "5a3e2a", "7a5638", "a07a50", "c49c6c" }
local TILE = { "7a3328", "9a4a34", "b8603c", "d07a48" }
local GOLD = { "6a4a18", "a8761c", "e0a834", "ffe27a" }

return function(rnd)
  local out = {}
  local function piece(name, w, h, paint) local K = canvas(w, h); paint(K); out[#out + 1] = { name, K } end

  -- A block lit from the left: a light left edge, a dark right edge and underside, a few flecks.
  local function block(K, x, y, w, h, base, flecks)
    K.rect(x, y, w, h, base)
    K.rect(x, y, w, 1, mix(base, "ffffff", 0.3))
    K.rect(x, y, 1, h, mix(base, "ffffff", 0.2))
    K.rect(x + w - 1, y, 1, h, mix(base, "000000", 0.3))
    K.rect(x, y + h - 1, w, 1, mix(base, "000000", 0.4))
    if flecks then for i = 1, flecks do
      local fx, fy = x + 1 + rnd(math.max(1, w - 2)), y + 1 + rnd(math.max(1, h - 2))
      K.px(fx, fy, mix(base, rnd(2) == 0 and "ffffff" or "000000", 0.14))
    end end
  end
  local function shadow_foot(K, x, y, w) K.rect(x, y, w, 1, "000000", 0.28) end
  -- Big letters: the market's five by seven dots, each made `s` dots larger.
  local function big(K, x, y, text, colour, s, shade)
    local t = canvas(huruf.lebar(text) + 2, 9)
    huruf.tulis(t, 0, 0, text, "ffffff")
    for j = 0, 8 do for i = 0, t.W - 1 do
      if t.get(i, j) then
        if shade then K.rect(x + i * s, y + j * s + 1, s, s, shade) end
      end
    end end
    for j = 0, 8 do for i = 0, t.W - 1 do
      if t.get(i, j) then K.rect(x + i * s, y + j * s, s, s, colour) end
    end end
  end

  ---------------------------------------------------------------- the monument
  piece("tugu_kitab", 150, 142, function(K)
    -- Three steps of pale stone, then a plinth.
    block(K, 4, 126, 142, 16, STONE[3], 30)
    block(K, 14, 114, 122, 12, STONE[4], 24)
    block(K, 28, 104, 94, 10, STONE[3], 18)
    block(K, 58, 66, 34, 38, STONE[4], 20)
    K.rect(58, 66, 34, 3, STONE[5]); K.rect(56, 64, 38, 3, STONE[3])
    for y = 70, 100 do K.px(74, y, STONE[2]); K.px(75, y, STONE[2]) end
    -- Two wings of stone rising from the plinth, curved like cupped hands.
    local function wing(sign)
      for k = 0, 46 do
        local u = k / 46
        local x = 75 + sign * (10 + 40 * math.sin(u * 1.25))
        local y = 66 - 46 * u ^ 0.8
        local r = 6 - 4.5 * u
        K.oval(x, y, r, r * 1.2, STONE[4])
        K.oval(x - sign * r * 0.3, y, r * 0.5, r * 0.8, STONE[5])
        if sign > 0 then K.oval(x + r * 0.5, y + 1, r * 0.4, r * 0.7, STONE[3]) end
      end
    end
    wing(-1); wing(1)
    -- The book: an open book on a stand between the wings, its pages tilted toward the viewer.
    K.rect(70, 36, 10, 30, STONE[3]); K.rect(70, 36, 3, 30, STONE[4])
    for side = -1, 1, 2 do
      for j = 0, 23 do
        local x0 = 75 + side * 2
        local lift = 14 - j * 0.28
        for i = 0, 30 do
          local x = x0 + side * i
          local top = 12 + j + math.floor(i * 0.18) * (side > 0 and 1 or 1) - math.floor(i * 0.2)
          K.px(x, top, j == 0 and "ffffff" or mix("eae2c8", "b0a488", math.min(1, j / 26 + i / 90)))
        end
      end
      -- rows of lines on the pages, too small to read, as a respectful suggestion of text
      for row = 0, 5 do
        for i = 3, 27 do
          if (i + row) % 5 ~= 0 then K.px(75 + side * i, 17 + row * 3 + math.floor(-i * 0.02), "8a7a58") end
        end
      end
      K.line(75, 12, 75 + side * 31, 12 - 6, "ffffff", 0.7)
      K.line(75 + side * 31, 12 - 6, 75 + side * 31, 38 - 6, STONE[2])
    end
    K.rect(74, 12, 3, 26, GOLD[3]); K.rect(74, 12, 1, 26, GOLD[4])
    shadow_foot(K, 6, 141, 138)
  end)
  piece("tulisan_alun", 240, 48, function(K)
    block(K, 0, 6, 240, 42, "5a5668", 90)
    block(K, 4, 2, 232, 8, "7c7888", 30)
    K.rect(6, 10, 228, 1, GOLD[2]); K.rect(6, 41, 228, 1, GOLD[2])
    local text = "ALOEN ALOEN ARUNIKA"
    local width = huruf.lebar(text) * 2
    big(K, (240 - width) // 2, 17, text, GOLD[4], 2, GOLD[1])
    shadow_foot(K, 2, 47, 236)
  end)
  piece("tiang_pembatas", 14, 26, function(K)
    block(K, 3, 4, 8, 22, STONE[4], 6); block(K, 2, 1, 10, 4, STONE[5], 0)
    K.rect(5, 12, 4, 1, STONE[2]); shadow_foot(K, 1, 25, 12)
  end)
  piece("tugu_hias", 24, 66, function(K)
    block(K, 4, 52, 16, 14, STONE[3], 8); block(K, 7, 14, 10, 38, STONE[4], 8)
    block(K, 5, 8, 14, 7, STONE[5], 0)
    K.oval(12, 4, 5, 5, "f4d492"); K.oval(12, 4, 3, 3, "fff3c4"); K.rect(10, 0, 4, 1, GOLD[3])
    shadow_foot(K, 2, 65, 20)
  end)

  ---------------------------------------------------------------- the lawn and its edges
  piece("rumput_lapangan", 128, 44, function(K)
    for y = 0, 43 do for x = 0, 127 do
      local stripe = (x // 32) % 2 == 0
      local base = stripe and "5f9a3c" or "55903a"
      local depth = y / 43
      local c = mix(base, "2c5a2a", depth * 0.5)
      if (x * 7 + y * 13) % 11 == 0 then c = mix(c, "8ac860", 0.3) end
      if (x * 5 + y * 3) % 17 == 0 then c = mix(c, "1c3c20", 0.3) end
      K.px(x, y, c)
    end end
    for x = 0, 127 do
      local h = (x * 7) % 3
      K.px(x, h, "8ac860"); K.px(x, h + 1, "6aa848")
    end
    for i = 1, 16 do
      local fx, fy = (i * 29) % 124 + 2, 6 + (i * 11) % 30
      K.px(fx, fy, i % 3 == 0 and "f4e070" or "f4f4e8"); K.px(fx + 1, fy, "f4f4e8")
    end
  end)
  piece("pagar_besi", 64, 20, function(K)
    K.rect(0, 15, 64, 2, "3a3848"); K.rect(0, 15, 64, 1, "6a6878")
    K.rect(0, 7, 64, 1, "3a3848")
    for x = 3, 63, 8 do
      K.rect(x, 3, 2, 17, "3a3848"); K.px(x, 3, "6a6878"); K.px(x, 2, GOLD[3]); K.px(x + 1, 2, GOLD[2])
    end
    K.rect(0, 20 - 1, 64, 1, "000000", 0.2)
  end)
  piece("tiang_bendera_alun", 34, 100, function(K)
    block(K, 8, 92, 18, 8, STONE[3], 6); block(K, 11, 88, 12, 4, STONE[4], 0)
    K.rect(16, 4, 2, 86, "b8b4bc"); K.rect(16, 4, 1, 86, "f4f2f4"); K.rect(17, 4, 1, 86, "7c7888")
    K.oval(17, 3, 2, 2, GOLD[3])
    for y = 6, 28 do for x = 18, 33 do
      local wave = math.floor(math.sin((x - 18) * 0.5 + y * 0.08) * 1.2)
      local yy = y + wave
      K.px(x, yy, (y < 17) and "d8302c" or "f4f0e8")
      if (x + y) % 7 == 0 then K.px(x, yy, mix((y < 17) and "d8302c" or "f4f0e8", "000000", 0.12)) end
    end end
    shadow_foot(K, 6, 99, 22)
  end)

  ---------------------------------------------------------------- the pavilion
  piece("gazebo", 130, 96, function(K)
    -- A raised floor, four posts, a stacked tiled roof with a finial.
    block(K, 8, 84, 114, 12, WOOD[3], 20)
    K.rect(8, 84, 114, 2, WOOD[4])
    for _, x in ipairs({ 14, 40, 86, 112 }) do
      for y = 36, 83 do K.px(x, y, WOOD[4]); K.px(x + 1, y, WOOD[3]); K.px(x + 2, y, WOOD[2]); K.px(x + 3, y, WOOD[1]) end
    end
    K.rect(12, 70, 106, 2, WOOD[2]); K.rect(12, 70, 106, 1, WOOD[4])
    for x = 18, 112, 6 do K.rect(x, 71, 2, 13, WOOD[2]) end
    -- a bench inside
    K.rect(44, 66, 42, 3, WOOD[4]); K.rect(46, 69, 2, 14, WOOD[1]); K.rect(82, 69, 2, 14, WOOD[1])
    -- the roof in two tiers
    for tier = 0, 1 do
      local y0 = 12 + tier * 16
      local half = 52 + tier * 8
      for r = 0, 15 do
        local inset = math.floor((15 - r) * (0.9 - tier * 0.25))
        for x = 65 - half + inset, 65 + half - inset do
          local course = r // 3
          local id = (x + (course % 2) * 3) // 6
          local c = TILE[(id * 7 + course * 5) % 4 + 1]
          if r % 3 == 0 then c = mix(c, "ffffff", 0.18) elseif r % 3 == 2 then c = mix(c, "000000", 0.3) end
          if (x + (course % 2) * 3) % 6 == 0 then c = mix(c, "000000", 0.35) end
          K.px(x, y0 + r, c)
        end
      end
      K.rect(65 - half + 1, y0 + 16, half * 2 - 1, 2, "3a2220")
    end
    K.rect(63, 2, 4, 12, TILE[3]); K.oval(65, 2, 2, 3, GOLD[3])
    shadow_foot(K, 6, 95, 118)
  end)

  ---------------------------------------------------------------- kiosks
  local function kiosk(name, awning, sign, body)
    piece(name, 90, 70, function(K)
      block(K, 6, 22, 78, 46, body, 30)
      K.rect(10, 34, 70, 22, "2a2430"); K.rect(10, 34, 70, 1, "000000")
      -- counter and goods
      block(K, 6, 54, 78, 14, WOOD[3], 10); K.rect(6, 54, 78, 2, WOOD[4])
      for i = 0, 5 do K.rect(14 + i * 11, 48, 8, 6, (i % 2 == 0) and "d8a838" or "c8483c"); K.rect(14 + i * 11, 48, 8, 1, "ffffff", 0.3) end
      -- awning with scalloped hem
      for r = 0, 11 do
        local inset = 2 - math.floor(r / 6)
        for x = 2 + inset, 87 - inset do
          local c = ((x - 2) // 7 % 2 == 0) and awning[1] or awning[2]
          if r > 8 then c = mix(c, "000000", 0.12) end
          K.px(x, 14 + r, c)
        end
      end
      for x = 2, 87 do
        local k = (x - 2) % 7
        local sag = (k == 0 or k == 6) and 0 or ((k == 3) and 3 or 2)
        for s = 0, sag do K.px(x, 26 + s, mix(((x - 2) // 7 % 2 == 0) and awning[1] or awning[2], "000000", 0.25 + s * 0.1)) end
      end
      K.rect(2, 12, 86, 3, mix(awning[1], "000000", 0.25))
      -- the sign above
      block(K, 22, 0, 46, 13, "f0e6c8", 0); K.rect(22, 0, 46, 1, "ffffff")
      huruf.tengah(K, 45, 3, sign, "7a2a2a")
      shadow_foot(K, 6, 69, 78)
    end)
  end
  kiosk("kios_alun_a", { "c8483c", "f4f0e8" }, "BAKSO", "b8a078")
  kiosk("kios_alun_b", { "3a6aa8", "f4f0e8" }, "ES TEH", "98b0a0")
  piece("papan_taman", 54, 52, function(K)
    K.rect(10, 40, 4, 12, WOOD[2]); K.rect(40, 40, 4, 12, WOOD[2])
    block(K, 0, 0, 54, 42, "2c3a4c", 0); K.rect(1, 1, 52, 1, "5a6a80")
    huruf.tengah(K, 27, 5, "TAMAN", "f4e8c0"); huruf.tengah(K, 27, 15, "ALOEN", "f4e8c0")
    huruf.tengah(K, 27, 25, "ARUNIKA", "e8c068")
    K.rect(3, 35, 48, 1, "5a6a80")
    shadow_foot(K, 8, 51, 38)
  end)
  piece("tenda_festival", 100, 76, function(K)
    for r = 0, 29 do
      local inset = math.floor((29 - r) * 0.8)
      for x = 50 - 46 + inset, 50 + 46 - inset do
        local c = ((x // 7) % 2 == 0) and "d8302c" or "f4f0e8"
        c = mix(c, r < 8 and "ffffff" or "000000", r < 8 and 0.12 or 0.08 + r / 100)
        K.px(x, 8 + r, c)
      end
    end
    for x = 4, 96 do
      local k = (x - 4) % 7
      local sag = (k == 0 or k == 6) and 0 or ((k == 3) and 3 or 2)
      for s = 0, sag do K.px(x, 38 + s, mix(((x // 7) % 2 == 0) and "d8302c" or "f4f0e8", "000000", 0.3)) end
    end
    K.oval(50, 5, 3, 4, GOLD[3])
    K.rect(10, 41, 3, 33, WOOD[3]); K.rect(87, 41, 3, 33, WOOD[3])
    block(K, 14, 56, 72, 18, WOOD[3], 14); K.rect(14, 56, 72, 2, WOOD[4])
    -- The back of the stall with bunting, then what it sells: drinks in jars, fruit in crates.
    K.rect(13, 41, 74, 3, "5a2a2c"); K.rect(13, 44, 74, 1, "3a1c24")
    for i = 0, 8 do
      local x, c = 15 + i * 8, ({ "e0b84a", "5a9ad8", "58a858" })[i % 3 + 1]
      for j = 0, 3 do K.rect(x + j, 44 + j, 6 - j * 2, 1, mix(c, "000000", j * 0.08)) end
    end
    for i = 0, 3 do
      local x, c = 17 + i * 9, ({ "e08a3c", "d8584a", "6ab06a", "e8c85a" })[i + 1]
      K.rect(x, 48, 7, 8, "c8dce0"); K.rect(x, 50, 7, 6, c); K.rect(x, 50, 7, 1, mix(c, "ffffff", 0.45)); K.rect(x + 1, 49, 1, 6, "f4fafa"); K.rect(x + 5, 51, 2, 5, mix(c, "000000", 0.22))
      K.rect(x - 1, 47, 9, 1, "8a5a38"); K.rect(x + 2, 46, 3, 1, "c49c6c"); K.px(x + 3, 54, "3a2820")
    end
    for i = 0, 1 do
      local x, c = 55 + i * 15, i == 0 and "e0a83c" or "c8483c"
      for f = 0, 4 do K.oval(x + 2 + f * 2, 50 - f % 2, 1.6, 1.6, f % 2 == 0 and c or mix(c, "000000", 0.2)); K.px(x + 1 + f * 2, 49 - f % 2, mix(c, "ffffff", 0.5)) end
      K.rect(x, 51, 13, 5, WOOD[4]); K.rect(x, 51, 13, 1, WOOD[5]); K.rect(x, 53, 13, 1, WOOD[2]); K.rect(x + 12, 51, 1, 5, WOOD[2])
    end
    -- Planks and a cloth with a scalloped hem over the counter.
    for x = 22, 82, 9 do K.rect(x, 62, 1, 12, WOOD[2]); K.rect(x + 1, 62, 1, 12, WOOD[4], 0.5) end
    for x = 14, 85 do
      local c = ((x - 14) // 6) % 2 == 0 and "f4f0e8" or "d8302c"
      local k = (x - 14) % 6
      for j = 0, (k == 0 or k == 5) and 4 or 5 do K.px(x, 58 + j, mix(c, "000000", j > 3 and 0.28 or (k == 5 and 0.18 or 0.05))) end
    end
    shadow_foot(K, 8, 75, 84)
  end)

  ---------------------------------------------------------------- the carnival stage
  local function stage(K, L)
    local W, H = 232, 128
    -- L is the same size, holding only what lights up.
    -- Base platform.
    block(K, 0, 108, W, 20, "1c1a26", 20)
    K.rect(0, 108, W, 2, "5a1a2a"); K.rect(0, 112, W, 1, GOLD[2])
    for x = 6, W - 8, 14 do K.rect(x, 116, 8, 8, "2a2234"); K.rect(x, 116, 8, 1, "4a3a52") end
    -- The back wall: black with a crimson curtain in two halves, open in the middle.
    K.rect(16, 28, W - 32, 80, "100e18")
    for side = 0, 1 do
      local x0 = side == 0 and 16 or W - 16 - 56
      for x = 0, 55 do for y = 28, 107 do
        local fold = math.sin(x * 0.55 + (side == 0 and 0 or 1.6)) * 0.5 + 0.5
        local c = mix("5a1020", "b8283c", fold * 0.9)
        c = mix(c, "000000", (y - 28) / 80 * 0.4)
        K.px(x0 + x, y, c)
      end end
    end
    for y = 28, 107 do K.px(16, y, "2a0a12") end
    -- Truss: a lattice frame across the top and down both sides.
    local function truss(x, y, w, h, horizontal)
      K.rect(x, y, w, h, "1c1a26")
      if horizontal then
        K.rect(x, y, w, 1, "5a5668"); K.rect(x, y + h - 1, w, 1, "3a3648")
        for i = 0, w - 6, 8 do K.line(x + i, y + h - 1, x + i + 4, y, "6a6678"); K.line(x + i + 4, y, x + i + 8, y + h - 1, "6a6678") end
      else
        K.rect(x, y, 1, h, "5a5668"); K.rect(x + w - 1, y, 1, h, "3a3648")
        for i = 0, h - 6, 8 do K.line(x, y + i, x + w - 1, y + i + 4, "6a6678"); K.line(x + w - 1, y + i + 4, x, y + i + 8, "6a6678") end
      end
    end
    truss(10, 18, W - 20, 10, true)
    truss(10, 18, 8, 92, false); truss(W - 18, 18, 8, 92, false)
    -- Lights hung on the truss.
    for i = 0, 8 do
      local x = 24 + i * 22
      K.rect(x, 28, 8, 5, "3a3648"); K.rect(x + 1, 33, 6, 3, "1c1a26")
      L.rect(x + 1, 33, 6, 3, i % 2 == 0 and "ff4a6a" or "a070ff")
    end
    -- The crown: a dark arch with two curved horns and, in its middle, a ring and a star of neon.
    for y = 2, 18 do for x = 70, 162 do
      local u = (x - 116) / 46
      local top = 18 - math.floor(14 * (1 - u * u) ^ 0.6)
      if y >= top then K.px(x, y, mix("1c1a26", "3a2a48", (y - top) / 16)) end
    end end
    for sign = -1, 1, 2 do
      for k = 0, 20 do
        local u = k / 20
        local x = 116 + sign * (38 + 16 * u)
        local y = 14 - 26 * u ^ 0.9 + 6 * u * u
        K.oval(x, y + 12, 5 - 3.5 * u, 5 - 3.5 * u, mix("2a1a38", "9a2a58", u))
      end
    end
    K.oval(116, 20, 15, 15, "1c1a26")
    L.oval(116, 20, 14, 14, "ff2a4a", function(x, y) return ((x - 116) ^ 2 + (y - 20) ^ 2) >= 11 ^ 2 end)
    local pts = {}
    for i = 0, 4 do
      local a = -math.pi / 2 + i * 4 * math.pi / 5
      pts[#pts + 1] = { 116 + math.cos(a) * 11, 20 + math.sin(a) * 11 }
    end
    for i = 1, 5 do
      local p, q = pts[i], pts[i % 5 + 1]
      L.line(p[1], p[2], q[1], q[2], "ff4a6a")
    end
    for i = 1, 5 do K.px(pts[i][1], pts[i][2], "3a1a28") end
    -- Gold trim at the stage's lip.
    L.rect(0, 112, W, 1, "e0a834", 0.6)
    L.rect(16, 104, W - 32, 3, "a02a5a", 0.5)
  end
  do
    local K, L = canvas(232, 128), canvas(232, 128)
    stage(K, L)
    out[#out + 1] = { "panggung", K }
    out[#out + 1] = { "panggung_lampu", L }
  end
  piece("speaker", 30, 56, function(K)
    block(K, 2, 2, 26, 54, "1c1a26", 10)
    for _, y in ipairs({ 8, 30 }) do
      K.oval(15, y + 8, 9, 9, "2a2634"); K.oval(15, y + 8, 7, 7, "3a3648"); K.oval(15, y + 8, 3, 3, "0c0a12")
      K.px(11, y + 3, "6a6678")
    end
    K.rect(4, 3, 22, 1, "5a5668")
    shadow_foot(K, 2, 55, 26)
  end)
  piece("banner_gelap", 26, 76, function(K)
    K.rect(2, 0, 22, 3, "3a3648"); K.rect(12, 0, 2, 3, GOLD[3])
    for y = 3, 74 do for x = 3, 22 do
      local tip = y > 62 and math.abs(x - 12.5) > (74 - y) * 0.7 + 1 and true or false
      if not tip then
        local c = (x < 6 or x > 19) and "5a1020" or "1c1a26"
        if y > 62 then c = "5a1020" end
        K.px(x, y, c)
      end
    end end
    K.rect(3, 3, 20, 1, "8a2a40")
    -- the star in a ring
    K.oval(12.5, 28, 7, 7, "e0a834", function(x, y) return ((x - 12.5) ^ 2 + (y - 28) ^ 2) >= 5.4 ^ 2 end)
    for i = 0, 4 do
      local a1, a2 = -math.pi / 2 + i * 4 * math.pi / 5, -math.pi / 2 + (i + 1) * 4 * math.pi / 5
      K.line(12.5 + math.cos(a1) * 5, 28 + math.sin(a1) * 5, 12.5 + math.cos(a2) * 5, 28 + math.sin(a2) * 5, "ff4a6a")
    end
    K.rect(3, 66, 1, 8, "e0a834", 0.5); K.rect(22, 66, 1, 8, "e0a834", 0.5)
  end)
  piece("lampu_sorot", 20, 28, function(K)
    block(K, 4, 6, 12, 14, "2a2634", 4); K.oval(10, 13, 4, 4, "ffd0e0"); K.rect(8, 20, 4, 8, "3a3648")
    K.rect(2, 4, 16, 2, "5a5668")
  end)

  ---------------------------------------------------------------- the ferris wheel behind
  piece("bianglala", 120, 124, function(K)
    local cx, cy, r = 60, 56, 50
    local col = "7a6a8a"
    local DIM, LIT = mix(col, "000000", 0.35), mix(col, "ffffff", 0.35)
    -- Two leaning legs joined by a lattice, not a solid post.
    for y = cy, 123 do
      local s = 4 + (y - cy) * 0.36
      for _, side in ipairs({ -1, 1 }) do K.rect(cx + side * s - 1, y, 2, 1, col); K.px(cx + side * s - 1, y, LIT) end
    end
    for y = cy + 14, 110, 14 do
      local a, b = 4 + (y - cy) * 0.36, 4 + (y + 14 - cy) * 0.36
      K.line(cx - a, y, cx + b, y + 14, DIM); K.line(cx + a, y, cx - b, y + 14, DIM); K.line(cx - a, y, cx + a, y, col)
    end
    for i = 0, 15 do
      local rad = math.rad(i * 22.5)
      K.line(cx, cy, cx + math.cos(rad) * r, cy + math.sin(rad) * r, i % 2 == 0 and col or DIM)
      -- Braces zigzag between the two rims.
      local a, b = math.rad(i * 22.5), math.rad(i * 22.5 + 11.25)
      K.line(cx + math.cos(a) * (r - 8), cy + math.sin(a) * (r - 8), cx + math.cos(b) * r, cy + math.sin(b) * r, DIM)
      K.line(cx + math.cos(b) * r, cy + math.sin(b) * r, cx + math.cos(a + math.rad(22.5)) * (r - 8), cy + math.sin(a + math.rad(22.5)) * (r - 8), DIM)
    end
    for a = 0, 359 do
      local rad = math.rad(a)
      K.px(cx + math.cos(rad) * r, cy + math.sin(rad) * r, col); K.px(cx + math.cos(rad) * (r - 1), cy + math.sin(rad) * (r - 1), a > 150 and a < 300 and LIT or col)
      K.px(cx + math.cos(rad) * (r - 8), cy + math.sin(rad) * (r - 8), mix(col, "ffffff", 0.2))
    end
    -- Cabins hang upright from the rim: a roof, an open window with a rail, a lit left side.
    for i = 0, 15 do
      local rad = math.rad(i * 22.5)
      local gx, gy = math.floor(cx + math.cos(rad) * (r + 1) + 0.5), math.floor(cy + math.sin(rad) * (r + 1) + 0.5)
      local c = i % 3 == 0 and "d8584a" or (i % 3 == 1 and "e0b84a" or "5a9ad8")
      K.px(gx, gy - 1, LIT)
      K.rect(gx - 2, gy, 5, 1, mix(c, "ffffff", 0.45)); K.rect(gx - 3, gy + 1, 7, 1, mix(c, "ffffff", 0.15))
      K.rect(gx - 3, gy + 2, 7, 2, "3a3048"); K.px(gx - 3, gy + 2, c); K.px(gx - 3, gy + 3, c); K.px(gx + 3, gy + 2, mix(c, "000000", 0.35)); K.px(gx + 3, gy + 3, mix(c, "000000", 0.35)); K.px(gx, gy + 2, "f4d492")
      K.rect(gx - 3, gy + 4, 7, 2, c); K.px(gx - 3, gy + 4, mix(c, "ffffff", 0.4)); K.rect(gx - 2, gy + 6, 5, 1, mix(c, "000000", 0.35))
    end
    K.oval(cx, cy, 5, 5, GOLD[1]); K.oval(cx, cy, 4, 4, GOLD[3]); K.oval(cx - 1, cy - 1, 2, 2, GOLD[4]); K.px(cx, cy, GOLD[1])
    K.rect(cx - 30, 122, 10, 2, DIM); K.rect(cx + 21, 122, 10, 2, DIM)
  end)
  ---------------------------------------------------------------- the road works
  piece("beton_basah", 128, 34, function(K)
    for y = 0, 33 do for x = 0, 127 do
      local c = mix("8a96a2", "6a7684", y / 33)
      if (x * 3 + y * 5) % 13 == 0 then c = mix(c, "ffffff", 0.18) end
      K.px(x, y, c)
    end end
    -- a wet sheen in long soft bars, and trowel marks
    for i = 0, 5 do K.rect((i * 47) % 100, 6 + (i * 5) % 18, 20 + (i * 7) % 12, 1, "dfe8f0", 0.4) end
    for i = 0, 3 do K.line(10 + i * 30, 20, 34 + i * 30, 22, "5a6674", 0.5) end
    K.rect(0, 0, 128, 1, "c4ced8")
  end)
  piece("bekas_ban", 150, 34, function(K)
    for _, y in ipairs({ 9, 21 }) do
      for x = 0, 149 do
        local dent = ((x // 3) % 2 == 0) and "4a5664" or "5a6674"
        K.rect(x, y, 1, 5, dent)
        K.px(x, y - 1, "9aa6b4"); K.px(x, y + 5, "9aa6b4")
      end
    end
    for _, y in ipairs({ 9, 21 }) do
      K.rect(0, y - 1, 3, 7, "aab6c4", 0.0); K.rect(147, y - 1, 3, 7, "5a6674", 0.0)
    end
  end)
  piece("papan_dicor", 80, 62, function(K)
    for _, x in ipairs({ 13, 60 }) do
      K.rect(x, 44, 7, 17, "2a2436"); K.rect(x + 1, 44, 5, 17, "8a6a4c"); K.rect(x + 1, 44, 1, 17, "c09a6c"); K.rect(x + 5, 44, 1, 17, "5c4438")
      K.rect(x - 4, 58, 15, 4, "2a2436"); K.rect(x - 3, 58, 13, 2, "d8ccb0"); K.rect(x - 3, 60, 13, 1, "a09480") -- sandbags
    end
    K.rect(0, 0, 80, 50, "2a2436"); K.rect(1, 1, 78, 48, "e8b42c")
    for y = 1, 48 do for x = 1, 78 do
      -- sheet metal: paler at the top, dust settled at the foot
      if y < 14 and (x + y * 3) % 7 < 2 then K.px(x, y, "f4c84c") elseif y > 38 and (x * 3 + y) % 5 < 2 then K.px(x, y, "cc9828") end
    end end
    for y = 2, 6 do for i = 2, 77 do local dark = ((i + y) // 6) % 2 == 0; K.px(i, y, dark and "2a2436" or "f8d860"); K.px(i, y + 41, dark and "2a2436" or "d8a02c") end end
    K.rect(1, 1, 78, 1, "fff0a8"); K.rect(1, 1, 1, 48, "f8d860"); K.rect(78, 1, 1, 48, "a87420"); K.rect(1, 48, 78, 1, "8a5c1c")
    K.rect(6, 19, 68, 11, "c83430"); K.rect(6, 19, 68, 1, "e86050"); K.rect(6, 29, 68, 1, "8a2028")
    huruf.tengah(K, 40, 10, "JALAN BARU", "2a2436")
    huruf.tengah(K, 40, 21, "DICOR", "fff6e0")
    huruf.tengah(K, 40, 33, "HATI-HATI", "2a2436")
    for _, x in ipairs({ 4, 75 }) do for _, y in ipairs({ 10, 38 }) do K.px(x, y, "6a5a50"); K.px(x, y - 1, "fff0a8") end end
    for i = 0, 5 do K.px(4, 11 + i, "b8742c", 0.7); if i < 4 then K.px(75, 39 + i, "b8742c", 0.7) end end
    K.rect(58, 44, 8, 1, "a87420"); K.rect(22, 9, 6, 1, "d8a02c")
    shadow_foot(K, 8, 61, 64)
  end)
  piece("barikade", 62, 30, function(K)
    for _, x in ipairs({ 5, 52 }) do
      for j = 0, 26 do local s = (j - 4) // 5; if j > 3 then K.rect(x + 1 - s // 2, 3 + j, 2, 1, "5a5668"); K.rect(x + 3 + s // 2, 3 + j, 2, 1, "8a88a0"); K.px(x + 2 - s // 2, 3 + j, "2a2436"); K.px(x + 5 + s // 2, 3 + j, "2a2436") end end
      K.rect(x, 22, 7, 1, "5a5668")
    end
    for n, y in ipairs({ 3, 13 }) do
      K.rect(0, y, 62, 8, "2a2436"); K.rect(1, y + 1, 60, 6, "f0ece4")
      for j = 0, 5 do for i = 1, 60 do
        local red = ((i + j) // 7) % 2 == 0
        local c = red and (j == 0 and "f06858" or j > 3 and "a82830" or "d83c34") or (j == 0 and "ffffff" or j > 3 and "c8c0c4" or "f0ece4")
        K.px(i, y + 1 + j, c)
      end end
      for _, x in ipairs({ 7, 54 }) do K.rect(x, y + 3, 2, 2, "6a6880"); K.px(x, y + 3, "d8d8e8") end
      K.rect(20 + n * 9, y + 5, 5, 1, "b0a498"); K.rect(38 - n * 8, y + 3, 1, 3, "b0a498")
    end
    for _, x in ipairs({ 14, 44 }) do K.rect(x, 0, 5, 4, "2a2436"); K.rect(x + 1, 0, 3, 3, "ff9c34"); K.px(x + 1, 0, "ffe09c"); K.rect(x + 3, 1, 1, 2, "c86420") end
    shadow_foot(K, 2, 29, 58)
  end)
  piece("gerobak_cor", 46, 28, function(K)
    -- tray: a deep pan seen from the side, wet concrete heaped in it
    for j = 0, 11 do
      local l, r = 3 + j * 3 // 4, 35 - j // 3
      K.rect(l, 7 + j, r - l, 1, "2a2436"); if j > 0 and j < 11 then K.rect(l + 1, 7 + j, r - l - 2, 1, j < 3 and "5c8ca0" or j < 8 and "3c6c84" or "2c5068"); K.px(l + 1, 7 + j, "94c0cc") end
    end
    K.rect(2, 6, 34, 2, "2a2436"); K.rect(3, 6, 32, 1, "a8d0d8")
    for x = 6, 32 do local h = math.floor(4.5 * math.sin((x - 5) / 28 * 3.14) + 0.5); for j = 0, h do K.px(x, 6 - j, j == h and "c8ccd4" or (x * 3 + j) % 5 == 0 and "7c8490" or "9aa2ac") end end
    for _, x in ipairs({ 12, 21, 27 }) do for j = 0, 4 + x % 3 do K.px(x, 8 + j, j % 4 == 3 and "7c8490" or "9aa2ac") end end
    K.rect(17, 12, 5, 1, "94603c"); K.rect(25, 14, 3, 1, "94603c")
    -- handles, legs, wheel
    for k = 0, 1 do K.line(20, 18 + k, 45, 9 + k, k == 0 and "a0785a" or "4c3840") end; K.rect(40, 9, 6, 3, "2a2436"); K.rect(41, 9, 4, 1, "d84c3c")
    K.line(30, 17, 34, 26, "2a2436"); K.line(31, 17, 35, 26, "8a88a0"); K.rect(32, 26, 6, 2, "2a2436"); K.line(11, 18, 8, 21, "8a88a0"); K.line(12, 18, 9, 22, "2a2436")
    K.oval(9, 22, 5.6, 5.6, "1c1a28"); K.oval(9, 22, 4.2, 4.2, "4a4658"); K.oval(9, 22, 3, 3, "c8ccd4"); K.oval(9, 22, 2, 2, "6a6880"); K.px(9, 22, "ffffff"); for a = 0, 5 do K.px(9 + math.floor(math.cos(a) * 5 + 0.5), 22 + math.floor(math.sin(a) * 5 + 0.5), "5a5668") end
    shadow_foot(K, 4, 27, 34)
  end)
  -- A road roller: two steel drums, an engine under a hood, a driver's seat with a roof.
  piece("alat_perata", 64, 40, function(K)
    local O, A, B, C = "2a2436", "ffc45c", "ec9430", "b4601e"
    K.rect(27, 0, 25, 4, O); K.rect(28, 1, 23, 2, B); K.rect(28, 1, 23, 1, A); for _, x in ipairs({ 29, 48 }) do K.rect(x, 4, 2, 13, O); K.px(x, 8, "8a88a0"); K.px(x, 12, "8a88a0") end
    K.rect(41, 11, 7, 6, O); K.rect(42, 12, 5, 4, "5a5668"); K.rect(46, 6, 3, 8, O); K.rect(47, 7, 1, 6, "8a88a0"); K.line(33, 16, 36, 10, O); K.rect(34, 9, 5, 1, O)
    K.rect(3, 12, 25, 15, O); K.rect(4, 13, 23, 13, B); K.rect(4, 13, 23, 2, A); K.rect(4, 22, 23, 4, C); K.rect(4, 13, 1, 13, A)
    for x = 8, 20, 3 do K.rect(x, 17, 2, 5, O); K.px(x, 17, C) end; K.rect(23, 16, 3, 3, "fff0a8"); K.rect(10, 5, 3, 8, O); K.rect(11, 5, 1, 7, "8a88a0"); K.rect(9, 4, 5, 2, O)
    K.rect(26, 16, 34, 10, O); K.rect(27, 17, 32, 8, B); K.rect(27, 17, 32, 1, A); K.rect(27, 22, 32, 3, C)
    for i = 28, 57 do if ((i) // 4) % 2 == 0 then K.rect(i, 23, 1, 2, O) end end; K.rect(40, 19, 8, 2, "fff0d0"); K.rect(41, 20, 6, 1, C); K.rect(59, 19, 3, 3, O); K.rect(60, 20, 1, 1, "e84840")
    for _, x in ipairs({ 13, 50 }) do
      K.oval(x, 29, 10.4, 10.4, O); K.oval(x, 29, 9.2, 9.2, "8a90a4"); K.oval(x - 1, 28, 8, 8, "b4bccc"); K.oval(x, 29, 6.6, 6.6, "747a90"); K.oval(x, 29, 5.4, 5.4, "9aa2b4"); K.oval(x, 29, 2.4, 2.4, O); K.px(x - 1, 28, "ffffff")
      for a = 0, 5 do K.px(x + math.floor(math.cos(a * 1.05) * 4 + 0.5), 29 + math.floor(math.sin(a * 1.05) * 4 + 0.5), "4a4c60") end
      for a = 0, 8 do K.px(x - 8 + a * 2, 38 - (a == 0 and 3 or a == 8 and 3 or (a == 1 or a == 7) and 1 or 0), "6c7480") end
      K.line(x, 20, x + (x < 30 and 8 or -8), 23, O); K.line(x, 21, x + (x < 30 and 8 or -8), 24, C)
    end
    shadow_foot(K, 2, 39, 60)
  end)

  -- The official car: a dark sedan seen from the side, facing right.
  piece("mobil_dinas", 108, 48, function(K)
    local body, hi, lo = "1e2230", "3c4660", "0e1018"
    -- lower body
    K.rect(4, 26, 100, 14, body); K.rect(4, 26, 100, 2, hi); K.rect(4, 38, 100, 2, lo)
    K.oval(104, 32, 3, 7, body); K.oval(4, 32, 3, 7, body)
    -- cabin: a trapezoid of dark glass in a body-coloured frame
    for y = 8, 26 do
      local inset = math.floor((26 - y) * 0.75)
      for x = 26 + inset, 82 - inset do K.px(x, y, (y < 11) and hi or body) end
    end
    for y = 11, 25 do
      local inset = math.floor((26 - y) * 0.75) + 2
      for x = 28 + inset, 80 - inset do
        K.px(x, y, (x > 52 and x < 56) and body or mix("2a3a52", "9ac0d8", math.max(0, 1 - (x - 28) / 52) * 0.35))
      end
    end
    K.line(30, 24, 48, 12, "9ac0d8", 0.35)
    -- lights, bumpers, a small red plate with made-up numbers
    K.rect(100, 28, 4, 4, "fff2b0"); K.rect(100, 28, 4, 1, "ffffff")
    K.rect(3, 28, 3, 4, "e83a3a")
    K.rect(96, 36, 8, 3, "6a6a78"); K.rect(4, 36, 8, 3, "6a6a78")
    K.rect(84, 33, 12, 5, "c82a2a"); K.rect(84, 33, 12, 1, "ffffff", 0.5)
    for i = 0, 4 do K.rect(86 + i * 2, 35, 1, 2, "ffffff") end -- digits too small to read
    K.rect(50, 31, 8, 1, lo)
    -- wheels
    for _, x in ipairs({ 26, 80 }) do
      K.oval(x, 40, 8, 8, "0a0a10"); K.oval(x, 40, 5, 5, "4a4a58"); K.oval(x, 40, 2, 2, "8a8a98")
    end
    K.rect(6, 47, 96, 1, "000000", 0.3)
  end)
  piece("sampah_botol", 14, 8, function(K)
    K.rect(1, 2, 10, 4, "bfe0e8"); K.rect(1, 2, 10, 1, "ffffff"); K.rect(11, 3, 2, 2, "d8302c")
  end)
  piece("sampah_plastik", 16, 10, function(K)
    K.oval(8, 6, 6, 3, "e8e8f0"); K.oval(6, 5, 3, 2, "ffffff"); K.px(11, 4, "c0c0cc"); K.px(12, 6, "c0c0cc")
  end)

  return out
end
