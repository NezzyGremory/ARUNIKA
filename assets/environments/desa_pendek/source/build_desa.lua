-- Desa Pendek: houses, carts, street and the roofs behind, drawn with the station town's
-- brushes so both places belong to one city. Never overwrites an existing file.
--   Aseprite.exe -b --script-param dir=<this folder> --script build_desa.lua
-- Buildings are 192 px tall pictures standing on the bottom row.

local DIR = app.params["dir"]
assert(DIR, "pass --script-param dir=<source folder>")

KIT = function(k)
  local hex, px, rect, box, line, disc, text, sign = k.hex, k.px, k.rect, k.box, k.line, k.disc, k.text, k.sign
  local INK = k.INK
  local WOOD, WOOD_D, WOOD_L = hex("a9764c"), hex("6b4630"), hex("c99a6a")
  local LAMP, LAMP_L = hex("f4d492"), hex("fff3c4")
  for letter, glyph in pairs({ Q = "111101101111001", J = "001001001101010", V = "101101101101010", Z = "111001010100111", ["'"] = "010010000000000" }) do
    k.FONT[letter] = glyph
  end

  -------------------------------------------------------------- small things

  local function lantern(x, y)
    line(x, y, x, y + 3, INK); box(x - 3, y + 4, 7, 7, LAMP, INK); rect(x - 2, y + 4, 5, 1, hex("8b6440"))
    px(x, y + 7, LAMP_L); px(x, y + 11, INK)
  end

  local function pot(x, base, kind)
    box(x, base - 8, 10, 8, hex("a85f48"), INK); rect(x + 1, base - 7, 8, 1, hex("cf8a5e"))
    if kind == 1 then
      for i = -4, 4 do line(x + 5, base - 9, x + 5 + i * 2, base - 20 + math.abs(i) * 2, i % 2 == 0 and hex("47775a") or hex("7cab6e")) end
    elseif kind == 2 then
      disc(x + 5, base - 14, 6, hex("2f5146")); disc(x + 4, base - 15, 4, hex("47775a"))
      for _, p in ipairs({ { 2, -17 }, { 6, -18 }, { 8, -13 }, { 3, -12 } }) do rect(x + p[1], base + p[2], 2, 2, hex("e87aa8")) end
    else
      for i = 0, 3 do line(x + 3 + i, base - 9, x + 1 + i * 2, base - 24 + i % 2 * 4, hex("6a9a48")); line(x + 4 + i, base - 9, x + 2 + i * 2, base - 22 + i % 2 * 4, hex("47773f")) end
    end
  end

  local function chair(x, base, c)
    rect(x, base - 24, 3, 14, INK); rect(x + 1, base - 23, 1, 12, hex(c))
    box(x, base - 12, 15, 4, hex(c), INK); line(x + 1, base - 8, x + 1, base - 1, INK); line(x + 13, base - 8, x + 13, base - 1, INK)
  end

  local function post(x, top, c)
    rect(x, top, 5, 192 - top, INK); rect(x + 1, top, 3, 192 - top, hex(c)); rect(x + 1, top, 1, 192 - top, hex("f3ead7"))
    box(x - 1, 186, 7, 6, hex("8f9684"), INK)
  end

  -- A porch roof on posts, standing in front of the wall.
  local function porch(x, w, top, tiles, colour)
    rect(x, 188, w, 4, hex("b9a08a")); rect(x, 188, w, 1, hex("dcc8ac"))
    post(x + 4, top + 10, colour); post(x + w - 9, top + 10, colour)
    k.genteng(x - 3, w + 6, top, top + 13, tiles, 4)
  end

  -- A house whose front is open to the street: wall, roof, door, two grilles, porch.
  local function house(x, w, o)
    k.plaster(x + 6, o.eave, w - 12, 192 - o.eave, hex(o.wall), hex(o.shade))
    rect(x + 7, 178, w - 14, 14, hex(o.skirt)); rect(x + 7, 177, w - 14, 1, INK)
    for i = x + 11, x + w - 12, 9 do line(i, 179, i, 191, hex(o.skirtS)) end
    k.genteng(x, w, o.top, o.eave, o.tiles, o.slope or 9)
    if o.gable then k.pediment(x + o.gable, 22, o.top + 20, o.eave, o.tiles, hex(o.wall)) end
    for _, gx in ipairs(o.windows) do k.grille(x + gx, 134, 28, 30) end
    k.door(x + o.door, 134, 20)
    if o.porch then porch(x + o.porch[1], o.porch[2], 118, o.tiles, o.post or "c9b38a") end
    lantern(x + o.door + 28, 134)
  end

  -------------------------------------------------------------- the buildings

  local function rumah_a(x)
    house(x, 150, { top = 66, eave = 118, tiles = k.TILES.rust, wall = "e6d6b0", shade = "bda684", skirt = "8f9a8c", skirtS = "75806f",
      windows = { 18 }, door = 62, porch = { 50, 94 } })
    k.antenna(x + 34, 64); k.drum(x + 108, 66)
    chair(x + 104, 188, "b5544c")
    pot(x + 8, 192, 1); pot(x + 22, 192, 2)
  end

  -- Ibu Balqis keeps the neatest front in the street.
  local function rumah_balqis(x)
    house(x, 172, { top = 60, eave = 116, tiles = k.TILES.brick, wall = "b4dcd0", shade = "86b4ac", skirt = "e8e0c8", skirtS = "b9ad90",
      windows = { 16, 128 }, door = 76, porch = { 58, 60 }, post = "f1ebdd", gable = 86 })
    sign(x + 88, 121, "BALQIS", hex("8f4a78"), hex("f6d989"))
    pot(x + 6, 192, 2); pot(x + 20, 192, 2); pot(x + 34, 192, 3); pot(x + 124, 192, 2); pot(x + 138, 192, 1); pot(x + 154, 192, 2)
    k.ac(x + 148, 122)
    -- A framed photograph of somebody in uniform, for all to see.
    box(x + 48, 142, 8, 10, hex("e9b95a"), INK); rect(x + 50, 144, 4, 6, hex("4a5a80")); rect(x + 51, 145, 2, 2, hex("e2ab7c"))
  end

  local function rumah_c(x)
    -- Old limasan of teak boards.
    rect(x + 8, 122, 128, 70, hex("8a5f42")); line(x + 8, 122, x + 8, 191, INK); line(x + 135, 122, x + 135, 191, INK)
    for i = x + 14, x + 132, 7 do line(i, 124, i, 191, hex("6b4630")); line(i + 1, 124, i + 1, 191, hex("a9764c")) end
    k.genteng(x, 144, 82, 122, k.TILES.old, 22); k.genteng(x + 34, 76, 58, 82, k.TILES.old, 10)
    k.grille(x + 18, 138, 24, 26); k.door(x + 60, 134, 24); k.grille(x + 102, 138, 24, 26)
    box(x + 56, 128, 32, 5, hex("c99a6a"), INK); for i = x + 59, x + 84, 4 do px(i, 130, hex("6b4630")); px(i + 1, 131, hex("6b4630")) end
    lantern(x + 94, 130)
    rect(x + 2, 188, 140, 4, hex("9a8f80")); rect(x + 2, 188, 140, 1, hex("c0b4a0"))
    chair(x + 18, 188, "4f8a86"); chair(x + 110, 188, "4f8a86"); pot(x + 44, 188, 3)
  end

  local function rumah_raka(x)
    -- Upstairs: his window on the left, hers on the right, a balcony between.
    k.plaster(x + 8, 78, 174, 114, hex("f0e2c0"), hex("c8b48c"))
    k.genteng(x, 190, 34, 78, k.TILES.brick, 14)
    k.pediment(x + 95, 26, 46, 78, k.TILES.brick, hex("f0e2c0"))
    k.antenna(x + 34, 32); k.drum(x + 142, 34)
    for i, wx in ipairs({ 22, 138 }) do
      k.window(x + wx, 88, 30, 26, false, false)
      rect(x + wx - 6, 88, 5, 26, hex("3f6f78")); rect(x + wx + 31, 88, 5, 26, hex("3f6f78"))
      for j = 90, 112, 4 do line(x + wx - 5, j, x + wx - 2, j, hex("2c5a5c")); line(x + wx + 32, j, x + wx + 35, j, hex("2c5a5c")) end
      box(x + wx - 2, 116, 34, 5, hex("a85f48"), INK)
      for q = x + wx, x + wx + 30, 3 do px(q, 115, hex("6c8a5a")); px(q + 1, 114, i == 1 and hex("92a96c") or hex("e87aa8")) end
    end
    -- The glass: plain bands the night shader can light.
    k.door(x + 85, 88, 20); rect(x + 84, 118, 22, 74, hex("f0e2c0"))
    rect(x + 64, 118, 62, 3, hex("e8dcc0")); line(x + 64, 121, x + 125, 121, INK)
    for i = x + 66, x + 124, 5 do line(i, 106, i, 117, INK) end
    line(x + 64, 105, x + 126, 105, INK); line(x + 64, 106, x + 126, 106, hex("8b6440"))
    -- Downstairs: a wide front room and the door under its own little roof.
    rect(x + 9, 178, 172, 14, hex("8a9a94")); rect(x + 9, 177, 172, 1, INK)
    for i = x + 13, x + 178, 9 do line(i, 179, i, 191, hex("6d7f7a")) end
    k.grille(x + 20, 138, 40, 30); k.grille(x + 136, 138, 34, 30)
    k.door(x + 85, 134, 22)
    porch(x + 62, 68, 120, k.TILES.brick, "c9b38a")
    lantern(x + 76, 136); lantern(x + 116, 136)
    box(x + 121, 152, 9, 6, hex("2f6a66"), INK); rect(x + 123, 154, 5, 2, hex("f3ead7"))
    pot(x + 10, 192, 1); pot(x + 24, 192, 3); pot(x + 134, 192, 2); pot(x + 150, 192, 1); pot(x + 166, 192, 2)
  end

  local function kelontong(x)
    k.plaster(x + 3, 106, 112, 86, hex("f0c878"), hex("c89a50"))
    k.genteng(x, 118, 84, 106, k.TILES.rust, 6)
    sign(x + 59, 110, "WARUNG KELONTONG", hex("2f6a66"), hex("f6e7a8"))
    box(x + 8, 126, 80, 52, hex("4a3a34"), INK)
    local goods = { "6fb6c4", "c9a8d8", "e8d27a", "d9746a", "8cc58a", "e8e6dc" }
    for row = 0, 2 do
      local i, n = x + 11, row * 2
      while i < x + 80 do
        n = n + 1
        local w, h = 4 + (n * 3) % 5, 6 + (n * 5) % 5
        box(i, 139 + row * 14 - h, w, h, hex(goods[n % 6 + 1]), INK)
        i = i + w + 2
      end
      rect(x + 9, 139 + row * 14, 78, 2, hex("a9764c"))
    end
    -- Sachets hanging in strips from the eaves.
    for i = 0, 7 do
      line(x + 12 + i * 9, 126, x + 12 + i * 9, 129, INK)
      for j = 0, 2 do box(x + 10 + i * 9, 129 + j * 4, 5, 4, hex(goods[(i + j) % 6 + 1]), INK) end
    end
    box(x + 5, 174, 86, 18, WOOD, INK); rect(x + 6, 175, 84, 2, WOOD_L)
    for i = x + 14, x + 86, 12 do line(i, 178, i, 190, WOOD_D) end
    k.door(x + 94, 134, 17)
    lantern(x + 48, 122)
  end

  local function pos_ronda(x)
    -- An open hut: the bench runs along the back, 11 px off the ground.
    k.genteng(x, 132, 78, 104, k.TILES.rust, 12)
    rect(x + 12, 106, 108, 60, hex("7a5a44")); for j = 110, 164, 6 do line(x + 12, j, x + 119, j, hex("5c4030")) end
    rect(x + 12, 106, 108, 3, hex("46333a"))
    sign(x + 66, 109, "POS RONDA", hex("2f5a34"), hex("fff0c4"))
    rect(x + 12, 162, 108, 30, hex("3a2c30"))
    box(x + 10, 177, 112, 5, WOOD, INK); rect(x + 11, 178, 110, 1, WOOD_L)
    for _, i in ipairs({ 14, 48, 82, 114 }) do rect(x + i, 182, 4, 10, WOOD_D); line(x + i, 182, x + i, 191, INK) end
    for _, i in ipairs({ 8, 119 }) do rect(x + i, 104, 6, 88, INK); rect(x + i + 1, 104, 4, 88, WOOD); rect(x + i + 1, 104, 1, 88, WOOD_L) end
    -- Kentongan, the split log that wakes the street, and a wall clock.
    line(x + 102, 120, x + 102, 125, INK); box(x + 98, 125, 9, 26, WOOD_L, INK); rect(x + 101, 129, 3, 18, WOOD_D)
    disc(x + 26, 128, 6, INK); disc(x + 26, 128, 5, hex("f3ead7")); line(x + 26, 128, x + 23, 125, INK); line(x + 26, 128, x + 26, 124, INK)
    box(x + 74, 124, 16, 12, hex("e8dcc0"), INK); for j = 127, 133, 2 do line(x + 76, j, x + 87, j, hex("8d8490")) end
    lantern(x + 66, 118)
  end

  local function tembok(x)
    k.alley(x, 160)
    box(x + 52, 148, 56, 12, hex("eee2bf"), INK); text(x + 58, 152, "JAGA BERSIH", hex("2c5c66"))
    pot(x + 8, 192, 3); pot(x + 144, 192, 1)
  end

  local function kebun(x)
    local leaf = { hex("24483f"), hex("3f7048"), hex("6a9a48") }
    for n, p in ipairs({ { 24, 92 }, { 66, 76 }, { 104, 96 } }) do
      for y = p[2] + 14, 191 do rect(x + p[1] - 3, y, 7, 1, hex("6a7a4a")); px(x + p[1] - 3, y, INK); px(x + p[1] + 3, y, INK); if y % 7 == 0 then rect(x + p[1] - 2, y, 4, 1, hex("8f9a5c")) end end
      for i = -3, 3 do
        local ex, ey = p[1] + i * 11, p[2] + math.abs(i) * 9 - 8
        for t = 0, 24 do
          local u = t / 24
          local cx, cy = p[1] + (ex - p[1]) * u, p[2] + 14 + (ey - p[2] - 14) * u - math.sin(u * 3.1) * 12
          local half = math.floor(math.sin(math.min(1, u + 0.12) * 3.0) * 4)
          for d = -half, half do px(math.floor(x + cx), math.floor(cy + d), leaf[(d < 0) and 3 or ((t + n) % 4 == 0 and 1 or 2)]) end
        end
      end
    end
    -- Bamboo fence.
    for i = x + 2, x + 126, 8 do rect(i, 158, 5, 34, INK); rect(i + 1, 158, 3, 33, hex("c9b36a")); rect(i + 1, 170, 3, 1, hex("8f7a3e")); rect(i + 1, 183, 3, 1, hex("8f7a3e")) end
    for _, j in ipairs({ 164, 178 }) do rect(x, j, 130, 3, INK); rect(x, j + 1, 130, 1, hex("a9914e")) end
    box(x + 34, 160, 62, 14, hex("e8dcc0"), INK); text(x + 41, 165, "JALAN BUNTU", hex("8f3f3a"))
  end

  local function gapura(x)
    for _, i in ipairs({ 4, 94 }) do
      rect(x + i, 112, 16, 80, INK); rect(x + i + 1, 112, 14, 80, hex("a8583c"))
      for j = 114, 188, 6 do for q = 0, 1 do rect(x + i + 2 + q * 7 + (j // 6 % 2) * 2, j, 5, 1, hex("cf8a5e")) end line(x + i + 1, j + 3, x + i + 14, j + 3, hex("7e3a2a")) end
      rect(x + i - 2, 108, 20, 5, hex("e8dcc0")); line(x + i - 2, 107, x + i + 17, 107, INK)
      rect(x + i - 2, 184, 20, 8, hex("8f9684")); line(x + i - 2, 183, x + i + 17, 183, INK)
    end
    k.genteng(x - 2, 118, 70, 88, k.TILES.brick, 10)
    box(x + 2, 90, 110, 17, hex("2f5a34"), INK); rect(x + 4, 92, 106, 1, hex("4f8a46"))
    text(x + 36, 93, "DESA PENDEK", hex("fff0c4")); text(x + 32, 100, "ARUNIKA UTARA", hex("f2c45a"))
    lantern(x + 26, 106); lantern(x + 88, 106)
  end

  local function sheet(name, height, list)
    local slices, x = {}, 0
    for _, e in ipairs(list) do slices[#slices + 1] = { e[1], x, e[2], height }; x = x + e[2] + 2 end
    k.save(name, x, height, { { name, function()
      for i, e in ipairs(list) do k.at(slices[i][2], height - 192); e[3](0) end
      k.at(0, 0)
    end } }, slices)
  end

  sheet("desa_rumah", 192, {
    { "gapura", 114, gapura }, { "rumah_a", 150, rumah_a }, { "pos_ronda", 132, pos_ronda }, { "rumah_balqis", 172, rumah_balqis },
    { "tembok", 160, tembok }, { "kelontong", 118, kelontong }, { "rumah_raka", 190, rumah_raka }, { "rumah_c", 144, rumah_c }, { "kebun", 130, kebun },
  })

  -------------------------------------------------------------- carts, in two halves so the seller stands between

  local function stripes(x, y, w, a, b)
    rect(x, y, w, 11, INK)
    for i = 1, w - 2 do
      local c = ((i - 1) // 7) % 2 == 0 and hex(a) or hex(b)
      rect(x + i, y + 1, 1, 8, c); if (i - 1) % 7 > 0 and (i - 1) % 7 < 6 then px(x + i, y + 9, c) end
    end
  end
  local function cartBack(label, a, b, fill)
    return function()
      rect(5, 120, 3, 56, INK); rect(76, 120, 3, 56, INK); rect(6, 120, 1, 56, WOOD); rect(77, 120, 1, 56, WOOD)
      box(6, 104, 72, 12, hex(fill), INK); text(42 - #label * 2, 108, label, hex("fff0c4"))
      stripes(0, 116, 84, a, b)
      lantern(14, 126); lantern(70, 126)
    end
  end
  local function wheels(a, b)
    for _, cx in ipairs({ a, b }) do disc(cx, 185, 6, INK); disc(cx, 185, 4, hex("8b8f9a")); disc(cx, 185, 1, INK) end
  end

  sheet("desa_gerobak", 96, {
    { "gorengan_belakang", 84, cartBack("GORENGAN", "e0a83c", "f3ead7", "b5483c") },
    { "gorengan", 84, function()
      box(4, 168, 76, 16, hex("b5483c"), INK); rect(5, 169, 74, 2, hex("e0785c")); text(26, 174, "GORENGAN", hex("fff0c4")); wheels(18, 66)
      -- glass case with bakwan, tempe and fried banana; the pan at the right
      box(8, 152, 36, 16, hex("8fb6bd"), INK); rect(9, 153, 34, 1, hex("c4dcd6"))
      for i = 0, 11 do rect(10 + (i % 6) * 5, 158 + (i // 6) * 5, 4, 3, hex(({ "d8943c", "e8b45a", "b8702c" })[i % 3 + 1])); px(11 + (i % 6) * 5, 158 + (i // 6) * 5, hex("f8d890")) end
      box(50, 161, 26, 4, hex("34333b"), INK); rect(52, 160, 22, 2, hex("d8a040")); for i = 54, 72, 5 do rect(i, 159, 3, 2, hex("f0c060")) end
      rect(55, 165, 16, 3, hex("e0702c")); for i = 56, 70, 3 do px(i, 165, hex("f8d070")) end
    end },
    { "sate_belakang", 84, cartBack("SATE AYAM", "3f6f78", "f3ead7", "2f4a66") },
    { "sate", 84, function()
      box(4, 168, 76, 16, hex("2f4a66"), INK); rect(5, 169, 74, 2, hex("5d7fa0")); text(24, 174, "SATE AYAM", hex("f6e7a8")); wheels(18, 66)
      -- a long charcoal tray with skewers across it
      box(34, 160, 44, 8, hex("4a4652"), INK); for i = 36, 75, 2 do rect(i, 161, 2, 2, hex(i % 3 == 0 and "f08a3c" or "b8402c")) end
      for i = 38, 72, 5 do line(i, 156, i + 2, 166, hex("e8d0a0")); rect(i, 157, 3, 5, hex("8a4a2c")); px(i + 1, 158, hex("c8783c")) end
      -- peanut sauce, rice cakes in banana leaf
      box(8, 158, 12, 10, hex("c9a25a"), INK); rect(9, 159, 10, 3, hex("8a5a30"))
      for i = 0, 2 do box(21 + i * 4, 160 - i % 2 * 3, 5, 8, hex("5f8a46"), INK) end
    end },
    { "cilok_belakang", 60, function()
      line(30, 112, 30, 168, INK); line(31, 112, 31, 168, hex("8b8f9a"))
      for i = -28, 28 do
        local y = 114 + (i * i) // 70
        local c = ((i + 28) // 10) % 2 == 0 and hex("5f9a5a") or hex("f3ead7")
        rect(30 + i, y, 1, 11 - (i * i) // 110, c); px(30 + i, y - 1, INK); px(30 + i, y + 11 - (i * i) // 110, INK)
      end
      lantern(20, 124)
    end },
    { "cilok", 60, function()
      box(6, 164, 48, 18, hex("4f8a56"), INK); rect(7, 165, 46, 2, hex("7cb87a")); text(20, 172, "CILOK", hex("fff0c4")); wheels(14, 46)
      box(12, 152, 22, 12, hex("c6c9d0"), INK); rect(13, 153, 20, 2, hex("eef0f4")); rect(11, 150, 24, 3, INK); rect(12, 151, 22, 1, hex("8b8f9a")); rect(21, 148, 4, 2, INK)
      for i, c in ipairs({ "c8483c", "4c2f22", "e0a83c" }) do box(31 + i * 5, 155, 5, 9, hex(c), INK) end
    end },
  })

  -------------------------------------------------------------- loose things

  sheet("desa_benda", 64, {
    { "meja_catur", 26, function()
      box(1, 172, 24, 4, WOOD, INK); line(4, 176, 4, 191, INK); line(21, 176, 21, 191, INK); line(5, 176, 5, 191, WOOD_D)
      for i = 0, 7 do rect(5 + i * 2, 170, 2, 2, i % 2 == 0 and hex("f3ead7") or hex("4c3926")) end
      for _, p in ipairs({ { 5, 1 }, { 8, 1 }, { 12, 0 }, { 16, 0 }, { 19, 0 } }) do rect(p[1], 167, 1, 3, p[2] == 1 and hex("fff8e8") or INK); px(p[1], 166, p[2] == 1 and hex("fff8e8") or INK) end
    end },
    { "bangku", 44, function()
      box(1, 177, 42, 4, WOOD, INK); rect(2, 178, 40, 1, WOOD_L); for _, i in ipairs({ 4, 37 }) do rect(i, 181, 3, 11, WOOD_D); line(i, 181, i, 191, INK) end
    end },
    { "motor", 50, function()
      for _, cx in ipairs({ 10, 40 }) do disc(cx, 183, 8, INK); disc(cx, 183, 5, hex("8b8f9a")); disc(cx, 183, 2, INK) end
      for i = 0, 8 do line(14 + i, 170 + i // 2, 34, 172 + i, hex("b8322e")) end
      box(8, 166, 22, 5, hex("34333b"), INK); box(30, 160, 8, 14, hex("b8322e"), INK); line(34, 154, 30, 160, INK); line(34, 154, 40, 153, INK)
      rect(37, 162, 4, 4, hex("f4e8b0")); line(6, 178, 22, 178, hex("c6c9d0")); box(18, 174, 12, 9, hex("5a5d6c"), INK); rect(4, 168, 4, 3, hex("e0583c")); line(34, 172, 40, 182, hex("8b8f9a"))
    end },
    { "jemuran", 60, function()
      line(3, 140, 3, 191, INK); line(57, 140, 57, 191, INK); line(4, 140, 4, 191, WOOD); line(3, 141, 57, 141, INK)
      for i, c in ipairs({ { "b5544c", "e8785c" }, { "e6e2d4", "ffffff" }, { "4a6aa0", "7a9ad0" } }) do
        local x = 7 + (i - 1) * 16
        box(x, 141, 14, i == 2 and 24 or 18, hex(c[1]), INK); rect(x + 2, 143, 2, 12, hex(c[2])); rect(x + 5, 141, 4, 2, INK)
      end
    end },
    { "tiang_gapura", 20, function()
      rect(2, 128, 16, 64, INK); rect(3, 128, 14, 64, hex("8a4632"))
      for j = 132, 188, 6 do for q = 0, 1 do rect(4 + q * 7 + (j // 6 % 2) * 2, j, 5, 1, hex("b8704c")) end line(3, j + 3, 16, j + 3, hex("662c24")) end
    end },
    { "semak", 70, function()
      for i = 0, 12 do local cx, cy = 5 + i * 5, 186 - (i * 7) % 6; disc(cx, cy, 6, hex("152a38")); disc(cx - 1, cy - 2, 4, hex("24483f")); px(cx - 2, cy - 5, hex("3f7048")); px(cx + 2, cy - 4, hex("3f7048")) end
      rect(0, 188, 66, 4, hex("152a38"))
    end },
  })

  -------------------------------------------------------------- the street: a strip that repeats

  k.save("desa_jalan", 512, 48, { { "jalan", function()
    local seed = 11
    local function r(n) seed = (seed * 1103515245 + 12345) % 2147483648 return (seed // 65536) % n end
    -- House fronts: cement flags. Then the kerb and the gutter.
    rect(0, 0, 512, 8, hex("a39a90")); rect(0, 0, 512, 1, hex("c8beb0"))
    for x = 0, 511, 32 do line(x, 1, x - 3, 7, hex("837a74")) end
    for _ = 1, 60 do rect(r(510), 1 + r(6), 1 + r(3), 1, hex("8f867e")) end
    rect(0, 8, 512, 2, hex("6f6a6c")); rect(0, 10, 512, 2, hex("2f2f3c"))
    for x = 20, 511, 64 do rect(x, 8, 12, 4, hex("8d8684")); line(x, 8, x, 11, INK); line(x + 11, 8, x + 11, 11, INK) end
    -- Asphalt: coarse grain, patches of newer tar, a few cracks and one worn edge.
    rect(0, 12, 512, 36, hex("565462"))
    for _ = 1, 1500 do px(r(512), 12 + r(36), r(3) == 0 and hex("6c6a78") or hex("484654")) end
    for _, p in ipairs({ { 60, 20, 54, 9 }, { 230, 30, 70, 8 }, { 400, 17, 40, 7 } }) do
      for j = 0, p[4] - 1 do local inset = (j == 0 or j == p[4] - 1) and 3 or r(2); rect(p[1] + inset, p[2] + j, p[3] - inset * 2, 1, hex("464452")) end
      for _ = 1, 30 do px(p[1] + 3 + r(p[3] - 6), p[2] + 1 + r(p[4] - 2), hex("5a5866")) end
    end
    for _, c in ipairs({ { 20, 36 }, { 150, 18 }, { 330, 24 }, { 470, 38 } }) do
      local x, y = c[1], c[2]
      for _ = 1, 22 do px(x, y, hex("34323f")); x = x + 1; y = math.max(13, math.min(46, y + r(3) - 1)) end
    end
    rect(0, 12, 512, 1, hex("74707c"))
  end } })

  -------------------------------------------------------------- roofs and palms behind the street

  k.save("desa_mid", 1024, 240, { { "mid", function()
    local x = 0
    local rows = { { 118, "rust", "d9c8a2", "b09c78" }, { 96, "old", "b8c8b4", "8c9c8c" }, { 130, "brick", "e0cfae", "b49f7c" }, { 88, "rust", "a8bcc0", "7f9498" },
      { 124, "old", "d8b890", "ac8c6a" }, { 104, "brick", "c8d4b4", "98a488" }, { 136, "rust", "dcd0bc", "ac9f8a" }, { 98, "old", "c0b0b8", "90828c" }, { 130, "brick", "e6d6b0", "b8a480" } }
    for n, h in ipairs(rows) do
      local w = h[1]
      if n == #rows then w = 1024 - x end
      local eave = 124 + (n * 5) % 9
      k.plaster(x + 4, eave, w - 8, 192 - eave, hex(h[3]), hex(h[4]))
      k.genteng(x, w, eave - 34 - (n * 7) % 12, eave, k.TILES[h[2]], 10)
      for i = x + 14, x + w - 26, 34 do k.window(i, eave + 12, 14, 18, false, false) end
      if n % 3 == 1 then k.antenna(x + w // 2, eave - 40) elseif n % 3 == 2 then k.drum(x + 14, eave - 36) end
      x = x + w
    end
    -- Coconut palms between the roofs.
    for n, p in ipairs({ { 118, 46 }, { 322, 34 }, { 560, 52 }, { 744, 30 }, { 958, 44 } }) do
      for y = p[2], 191 do local bend = math.floor(math.sin((y - p[2]) / 60) * 5); rect(p[1] + bend, y, 4, 1, y % 6 == 0 and hex("4a3a3c") or hex("6b5348")); px(p[1] + bend, y, INK) end
      for i = -4, 4 do
        if i ~= 0 then
          local dir, drop = i / 4, 4 - math.abs(i)
          for t = 0, 30 do
            local u = t / 30
            local lx, ly = p[1] + 2 + dir * t * 1.1, p[2] - math.sin(u * 2.6) * (6 + drop * 5) + u * u * 14
            for d = 0, 4 - t // 8 do px(math.floor(lx), math.floor(ly) + d, d == 0 and hex("5c9452") or ((t + d) % 2 == 0 and hex("2f5a46") or hex("24483f"))) end
          end
        end
      end
      for _, c in ipairs({ { -2, 4 }, { 3, 5 }, { 6, 3 } }) do disc(p[1] + c[1], p[2] + c[2], 2, hex("6b5a34")) end
    end
    -- Utility poles and wires.
    local poles, ink = { 64, 300, 520, 800 }, hex("221f33")
    for i, p in ipairs(poles) do
      rect(p, 40, 3, 152, hex("4a4252")); rect(p, 40, 1, 152, hex("6d6478")); rect(p - 9, 44, 21, 2, ink); px(p - 8, 42, hex("dfe2e8")); px(p + 10, 42, hex("dfe2e8"))
      local nextx = i < #poles and poles[i + 1] or poles[1] + 1024
      for _, wire in ipairs({ { 43, 13 }, { 46, 19 } }) do
        for wx = p, nextx do local u = (wx - p) / (nextx - p); px(wx % 1024, wire[1] + math.floor(wire[2] * 4 * u * (1 - u) + 0.5), ink) end
      end
    end
  end } })

  -- One puff of smoke, round and grainy.
  k.save("asap", 7, 7, { { "asap", function()
    disc(3, 3, 2, hex("ffffff", 200)); for _, p in ipairs({ { 3, 0 }, { 0, 3 }, { 6, 3 }, { 3, 6 } }) do px(p[1], p[2], hex("ffffff", 90)) end
  end } })
end

dofile(app.fs.joinPath(DIR, "../../station_arunika/source/build_city.lua"))
