-- The trees, grass and flowers of Desa Pendek: mango, rambutan, coconut, bamboo and the
-- small green things along the path, leaf by leaf. Never overwrites an existing file.
--   Aseprite.exe -b --script-param dir=<this folder> --script build_flora.lua

local DIR = app.params["dir"]
assert(DIR, "pass --script-param dir=<source folder>")

KIT = function(k)
  local hex, px, rect, line, disc = k.hex, k.px, k.rect, k.line, k.disc
  local INK = k.INK
  local state = 7
  local function rnd(n) state = (state * 1103515245 + 12345) % 2147483648; return (state // 65536) % n end

  -- deep, dark, middle, light, shine
  local MANGO = { "1f3a30", "2f5a34", "43753c", "5f9848", "90c05a" }
  local RAMBUTAN = { "203830", "2c5040", "3c6c48", "568c50", "82b060" }
  local BAMBOO = { "2c4c30", "44703a", "639244", "88b450", "b4d46c" }
  local function shades(t) local o = {} for i, h in ipairs(t) do o[i] = hex(h) end return o end

  -- One leaf, four pixels long, pointing one of four ways.
  local LEAF = { { { 0, 0 }, { 1, 0 }, { 2, 1 }, { 1, 1 } }, { { 0, 0 }, { -1, 0 }, { -2, 1 }, { -1, 1 } },
    { { 0, 0 }, { 0, 1 }, { 1, 2 }, { 1, 1 } }, { { 0, 0 }, { 1, -1 }, { 2, -1 }, { 1, 0 } } }
  local function leaf(x, y, c, way) for _, p in ipairs(LEAF[way]) do px(x + p[1], y + p[2], c) end end

  -- A clump: dark underneath, lit from the upper left, leaves breaking its edge.
  local function clump(cx, cy, r, s)
    disc(cx, cy + 1, r, s[1]); disc(cx, cy, r - 1, s[2]); disc(cx - 1, cy - 2, r - 3, s[3])
    for i = 1, r * r // 2 do
      local x, y = cx - r - 1 + rnd(r * 2 + 2), cy - r - 1 + rnd(r * 2 + 2)
      local d = (x - cx) ^ 2 + (y - cy) ^ 2
      if d <= (r + 1) ^ 2 then
        local up = (cy - y) + (cx - x) // 2
        leaf(x, y, up > r // 2 and (rnd(3) == 0 and s[5] or s[4]) or (up > -r // 3 and s[3] or s[2]), rnd(4) + 1)
      end
    end
  end

  -- The fruit trees grow from the same leaf brushes as every other tree in the game.
  local daun = dofile(app.fs.joinPath(DIR, "../../shared/source/daun.lua"))
  local function flat(x) return math.floor(x + 0.5) end
  local function brushes() return daun({ px = function(x, y, c) px(flat(x), flat(y), hex(c)) end }, rnd) end
  local DAUN_MANGGA = { "16282c", "1f3a30", "2f5a34", "43753c", "5f9848", "8cbc58", "c0d878" }
  local DAUN_RAMBUTAN = { "15262e", "203830", "2c5040", "3c6c48", "568c50", "7cac5c", "b0cc78" }

  local function mango()
    local D = brushes()
    D.tajuk({ { 30, 112, 24, 20, -0.5 }, { 84, 110, 24, 21, -0.6 }, { 57, 92, 32, 26, -0.4 } }, DAUN_MANGGA, -0.35)
    D.dahan(57, 191, 55, 124, 7, 5, -2); D.akar(57, 190, 7)
    D.dahan(55, 142, 28, 108, 4, 1.4, 2); D.dahan(56, 138, 88, 106, 4, 1.4, -2); D.dahan(55, 128, 60, 84, 3.6, 1.2, 2)
    for _, k in ipairs({ { 52, 166 }, { 60, 152 }, { 55, 178 } }) do rect(k[1], k[2], 3, 2, hex("3a2a2c")); px(k[1], k[2] + 2, hex("a8784c")) end
    local lobes = { { 23, 114, 19, 14 }, { 91, 112, 20, 15 }, { 32, 94, 21, 16 }, { 82, 92, 22, 16 }, { 56, 112, 22, 13, -0.1 }, { 57, 78, 25, 16, 0.3 }, { 57, 128, 14, 7, -0.4 } }
    D.tajuk(lobes, DAUN_MANGGA)
    -- Mangoes on their long stalks, mostly under the skirts of the crown.
    for _, f in ipairs({ { 14, 124 }, { 21, 121 }, { 29, 126 }, { 40, 120 }, { 47, 127 }, { 64, 124 }, { 71, 119 }, { 84, 125 }, { 92, 122 }, { 101, 124 }, { 34, 106 }, { 76, 104 }, { 55, 108 }, { 94, 104 }, { 18, 108 } }) do
      local x, y = f[1], f[2]
      line(x, y - 4, x, y, hex("4c3224")); rect(x - 1, y, 4, 5, hex("2f5a34")); rect(x - 1, y, 3, 4, hex("d0b848")); px(x - 1, y, hex("f0e080")); px(x - 1, y + 1, hex("e8d060")); px(x + 1, y + 3, hex("c87c40")); px(x + 1, y, hex("a8a840"))
    end
  end

  local function rambutan()
    local D = brushes()
    D.tajuk({ { 24, 126, 18, 16, -0.5 }, { 62, 124, 18, 17, -0.6 }, { 43, 108, 25, 21, -0.4 } }, DAUN_RAMBUTAN, -0.35)
    D.dahan(43, 191, 41, 134, 5, 3.6, 2); D.akar(43, 190, 5)
    D.dahan(41, 150, 22, 124, 2.8, 1, 2); D.dahan(42, 146, 64, 122, 2.8, 1, -2); D.dahan(42, 138, 44, 100, 2.6, 1, 0)
    D.tajuk({ { 19, 128, 15, 11 }, { 66, 126, 16, 12 }, { 27, 110, 17, 13 }, { 60, 108, 17, 13 }, { 42, 126, 17, 10, -0.1 }, { 43, 94, 19, 13, 0.3 }, { 42, 139, 11, 5, -0.4 } }, DAUN_RAMBUTAN)
    -- Bunches: a dark heart, red fruit, hair at the edges.
    for _, f in ipairs({ { 12, 134 }, { 24, 131 }, { 36, 135 }, { 51, 132 }, { 63, 135 }, { 73, 131 }, { 22, 116 }, { 60, 115 }, { 42, 112 }, { 34, 100 }, { 53, 99 } }) do
      for q = 0, 4 do
        local x, y = f[1] + (q % 3) * 3 - 3, f[2] + (q // 3) * 3 + q % 2
        rect(x, y, 3, 3, hex("8a2430")); rect(x, y, 2, 2, hex("d03c3c")); px(x, y, hex("f88868")); px(x - 1, y + 1, hex("e8905c")); px(x + 1, y + 3, hex("c85048"))
      end
    end
  end

  local function coconut()
    local bark, dark, light = hex("9a7450"), hex("5c4230"), hex("c49c6c")
    local x = 52
    for y = 191, 72, -1 do
      x = 52 - math.floor(math.sin((191 - y) / 119 * 1.5) * 9 + 0.5)
      local half = y > 180 and 5 or (y > 110 and 4 or 3)
      rect(x - half, y, half * 2 + 1, 1, bark); px(x - half, y, INK); px(x + half, y, INK); px(x - half + 1, y, light)
      if y % 6 == 0 then line(x - half + 1, y, x + half - 1, y + 1, dark) end
    end
    local s = shades(MANGO)
    local top = 70
    for i, f in ipairs({ { -40, 8 }, { -36, -14 }, { -18, -26 }, { 6, -30 }, { 28, -18 }, { 40, 2 }, { 30, 22 }, { -28, 24 } }) do
      local px0, py0 = x, top
      for t = 1, 26 do
        local u = t / 26
        local fx = math.floor(x + f[1] * u + 0.5)
        local fy = math.floor(top + f[2] * u - math.sin(u * 3.14) * 9 + u * u * 8 + 0.5)
        line(px0, py0, fx, fy, hex("b8a84c"))
        -- Leaflets hanging from the rib, shorter towards the tip.
        local long = math.floor((1 - u) * 9) + 3
        if t % 2 == 0 then
          line(fx, fy, fx - (f[1] > 0 and -2 or 2), fy + long, s[i % 2 == 0 and 3 or 4])
          line(fx + 1, fy, fx + 1 + (f[1] > 0 and 3 or -3), fy + long - 2, s[2])
          line(fx, fy - 1, fx + (f[1] > 0 and 3 or -3), fy - long // 2, s[i % 3 == 0 and 5 or 4])
        end
        px0, py0 = fx, fy
      end
    end
    for _, c in ipairs({ { -5, 3 }, { 3, 5 }, { -1, 9 }, { 6, 0 } }) do
      disc(x + c[1], top + c[2], 4, INK); disc(x + c[1], top + c[2], 3, hex("6a8a3a")); px(x + c[1] - 1, top + c[2] - 2, hex("b4d46c"))
    end
  end

  local function bamboo()
    local s = shades(BAMBOO)
    for i, c in ipairs({ { 14, 86, -8 }, { 22, 70, -3 }, { 30, 96, 1 }, { 37, 76, 6 }, { 45, 90, 10 }, { 27, 112, -5 } }) do
      for y = 191, c[2], -1 do
        local x = c[1] + math.floor(c[3] * ((191 - y) / (191 - c[2])) ^ 2 + 0.5)
        rect(x, y, 3, 1, i % 2 == 0 and s[3] or s[4]); px(x - 1, y, INK); px(x + 3, y, INK); px(x, y, s[5])
        if y % 14 == i then rect(x - 1, y, 5, 1, s[1]); px(x + 1, y + 1, s[5]) end
      end
      for n = 1, 16 do
        local y = c[2] - 4 + rnd(50)
        local x = c[1] + math.floor(c[3] * ((191 - y) / (191 - c[2])) ^ 2 + 0.5)
        local side = rnd(2) == 0 and -1 or 1
        local ex, ey = x + side * (6 + rnd(7)), y + rnd(7) - 2
        line(x + 1, y, ex, ey, s[3 + rnd(2)]); line(x + 1, y + 1, ex, ey + 1, s[2]); px(ex, ey, s[5])
      end
    end
  end

  local function blade(x, lean, tall, c) line(x, 191, x + lean // 2, 191 - tall * 2 // 3, c); line(x + lean // 2, 191 - tall * 2 // 3, x + lean, 191 - tall, c) end
  local function grass(n, tall, flowers)
    return function()
      local s = shades(MANGO)
      for i = 0, n - 1 do blade(4 + rnd(n), rnd(9) - 4, 3 + rnd(tall), s[2]) end
      for i = 0, n - 1 do blade(4 + rnd(n), rnd(9) - 4, 2 + rnd(tall - 1), s[3 + rnd(3)]) end
      for i = 1, flowers or 0 do
        local x, y = 5 + rnd(n - 2), 191 - 3 - rnd(tall - 2)
        local c = hex(({ "f3ead7", "f2d06a", "e88aa0" })[rnd(3) + 1])
        px(x, y - 1, c); px(x - 1, y, c); px(x + 1, y, c); px(x, y + 1, c); px(x, y, hex("e0a83c"))
      end
    end
  end

  local function flowers()
    local s = shades(RAMBUTAN)
    for _, c in ipairs({ { 9, 183, 7 }, { 21, 180, 9 }, { 32, 184, 7 } }) do clump(c[1], c[2], c[3], s) end
    for i = 1, 16 do
      local x, y = 4 + rnd(32), 172 + rnd(16)
      local petal = hex(i % 3 == 0 and "f07888" or "d8384c")
      rect(x - 1, y, 3, 1, petal); rect(x, y - 1, 1, 3, petal); px(x, y, hex("f2d06a"))
    end
    rect(0, 191, 42, 1, INK)
  end

  -- Tall pointed leaves with yellow edges, in a paint tin.
  local function sansevieria()
    for i, l in ipairs({ { 6, -3, 18 }, { 9, 0, 26 }, { 12, 2, 21 }, { 15, 5, 15 }, { 8, -1, 14 } }) do
      for t = 0, l[3] do
        local x, y = l[1] + l[2] * t // l[3], 180 - t
        local w = t > l[3] - 5 and 1 or 3
        rect(x, y, w, 1, hex((t + i) % 5 == 0 and "2f5a34" or "43753c")); px(x - 1, y, hex("d8c850"))
      end
    end
    for y = 180, 191 do rect(5, y, 15, 1, hex("8a6a9a")); px(5, y, INK); px(19, y, INK) end
    rect(4, 180, 17, 2, hex("b498c4")); rect(5, 191, 15, 1, INK)
  end

  local H = 160
  local x, slices, list = 0, {}, {
    { "mangga", 116, mango }, { "rambutan", 86, rambutan }, { "kelapa", 108, coconut }, { "bambu", 64, bamboo },
    { "rumput_a", 24, grass(14, 8) }, { "rumput_b", 34, grass(24, 12, 3) }, { "rumput_c", 20, grass(10, 6, 2) },
    { "kembang", 42, flowers }, { "lidah_mertua", 26, sansevieria },
  }
  for _, e in ipairs(list) do slices[#slices + 1] = { e[1], x, e[2], H }; x = x + e[2] + 2 end
  k.save("desa_flora", x, H, { { "flora", function()
    for i, e in ipairs(list) do state = 7 + i; k.at(slices[i][2], H - 192); e[3]() end
    k.at(0, 0)
  end } }, slices)
end

dofile(app.fs.joinPath(DIR, "../../station_arunika/source/build_city.lua"))
