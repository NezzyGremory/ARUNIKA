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

  local function trunk(x, base, top, wide)
    local bark, dark, light = hex("7a5236"), hex("4c3224"), hex("a8784c")
    for y = top, base do
      local half = wide // 2 + (y > base - 6 and (y - base + 6) // 2 or 0)
      rect(x - half, y, half * 2 + 1, 1, bark); px(x - half, y, INK); px(x + half, y, INK); px(x - half + 1, y, light); px(x + half - 1, y, dark)
      if (y * 5) % 13 == 0 then line(x - 1, y, x + 1, y + 2, dark) end
    end
    line(x, top + 8, x - 12, top - 8, dark); line(x + 1, top + 8, x - 11, top - 8, bark)
    line(x, top + 4, x + 13, top - 10, dark); line(x - 1, top + 4, x + 12, top - 10, bark)
  end

  local function fruit_tree(cx, s, list, fruit)
    for _, c in ipairs(list) do clump(cx + c[1], c[2], c[3], s) end
    if fruit then
      for i = 1, 26 do
        local c = list[rnd(#list) + 1]
        fruit(cx + c[1] - c[3] + 3 + rnd(c[3] * 2 - 6), c[2] - 2 + rnd(c[3] - 2))
      end
    end
  end

  local function mango()
    trunk(56, 191, 132, 11)
    fruit_tree(56, shades(MANGO), { { -30, 126, 17 }, { 30, 124, 18 }, { -16, 104, 20 }, { 18, 100, 21 }, { 0, 82, 19 }, { -34, 104, 13 }, { 36, 102, 13 }, { 0, 120, 20 } },
      function(x, y) line(x, y - 2, x, y, hex("4c3224")); rect(x - 1, y, 3, 4, hex("c8c850")); px(x - 1, y, hex("e8e070")); px(x + 1, y + 3, hex("8a9a3a")) end)
  end

  local function rambutan()
    trunk(42, 191, 142, 9)
    fruit_tree(42, shades(RAMBUTAN), { { -20, 138, 14 }, { 20, 136, 14 }, { -10, 118, 17 }, { 13, 114, 16 }, { 0, 100, 14 }, { 0, 134, 16 } },
      function(x, y) for q = 0, 2 do local fx, fy = x + q * 2 - 2, y + (q % 2) * 2
        rect(fx, fy, 2, 2, hex("c8383c")); px(fx, fy, hex("f07058")); px(fx - 1, fy + 1, hex("8a2430")); px(fx + 2, fy, hex("e8905c")) end end)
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
