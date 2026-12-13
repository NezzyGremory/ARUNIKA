-- The street of SDN 1 Arunika: the school under its shady trees, the gate, the Janji Jawa
-- coffee house, two shops, the sellers' carts and the meal truck. Painted in bands of light:
-- eaves throw shade, glass catches the sky. Never overwrites an existing file.
--   Aseprite.exe -b --script-param dir=<this folder> --script build_sekolah.lua

local DIR = app.params["dir"]
assert(DIR, "pass --script-param dir=<source folder>")

KIT = function(k)
  local hex, px, rect, box, line, disc, text = k.hex, k.px, k.rect, k.box, k.line, k.disc, k.text
  local INK = k.INK
  local CREAM, RED, WHITE, LAMP = hex("efe2c2"), hex("b83c38"), hex("f4f4ec"), hex("f4d492")
  local state = 11
  local function rnd(n) state = (state * 1103515245 + 12345) % 2147483648; return (state // 65536) % n end
  local function cols(t) local o = {} for i, h in ipairs(t) do o[i] = hex(h) end return o end
  local function grain(x, y, w, h, c, n) for _ = 1, n do px(x + rnd(w), y + rnd(h), c) end end
  local function shade(x, y, w, h, c)
    for j = 0, h - 1 do for i = 0, w - 1 do
      if j < h // 3 or (j < h * 2 // 3 and (i + j) % 2 == 0) or (i + 2 * j) % 4 == 0 then px(x + i, y + j, c) end
    end end
  end

  local function roof(x, y, w, h, slope)
    local base, lit, deep, gap = hex("b4594a"), hex("d9805f"), hex("873c3c"), hex("5e2c34")
    for j = 0, h - 1 do
      local cut = math.floor((h - 1 - j) * slope)
      for i = x + cut, x + w - 1 - cut do
        local row, col = j // 4, (i + (j // 4) * 3) % 6
        local c = base
        if j % 4 == 3 then c = gap elseif col == 0 then c = deep elseif col == 1 or col == 2 then c = lit end
        if j % 4 == 2 and col > 0 then c = deep end
        if (i // 6 * 7 + row * 13) % 11 == 0 and c == base then c = lit end
        px(i, y + j, c)
      end
      px(x + cut, y + j, INK); px(x + w - 1 - cut, y + j, INK)
    end
    local top = math.floor((h - 1) * slope)
    rect(x + top, y - 3, w - top * 2, 3, hex("8f4a3c")); line(x + top, y - 4, x + w - 1 - top, y - 4, INK)
    for i = x + top + 3, x + w - top - 4, 8 do rect(i, y - 3, 3, 1, lit) end
    rect(x, y + h, w, 2, hex("6a4a3a")); line(x, y + h + 2, x + w - 1, y + h + 2, INK)
  end

  local function window(x, y, w, h, frame, curtain)
    box(x - 2, y - 2, w + 4, h + 4, hex(frame), INK)
    rect(x, y, w, h, hex("4c6486")); rect(x, y, w, h // 3, hex("7f9cbc"))
    for i = 0, h - 1 do local d = w - 2 - i // 2; if d > 1 and d < w - 2 then px(x + d, y + i, hex("a8c4da")); px(x + d - 1, y + i, hex("8cabc6")) end end
    if curtain then
      for i = 0, w // 4 do line(x + i, y, x + i, y + h - 1 - i * 2, hex(i % 2 == 0 and "e0a060" or "c4824a")) end
    end
    line(x + w // 2, y, x + w // 2, y + h - 1, hex(frame)); line(x, y + h // 3, x + w - 1, y + h // 3, hex(frame))
    rect(x - 3, y + h + 2, w + 6, 3, hex("e8dcc0")); line(x - 3, y + h + 5, x + w + 2, y + h + 5, hex("a89878"))
  end

  local function pot(x, base, tall)
    local leaf = cols({ "24482f", "356a3a", "52914a", "86bc5a" })
    for _ = 0, tall * 3 do
      local dx, dy = rnd(13) - 6, rnd(tall)
      if math.abs(dx) <= 6 - dy * 4 // tall then rect(x + dx, base - 9 - dy, 2, 2, leaf[1 + rnd(2) + (dy > tall // 2 and 2 or 0)]) end
    end
    for j = 0, 8 do
      local half = 6 - j // 3
      rect(x - half, base - 9 + j, half * 2 + 1, 1, hex(j < 2 and "d0885c" or "a8603c"))
      px(x - half, base - 9 + j, INK); px(x + half, base - 9 + j, INK)
    end
    line(x - 4, base, x + 4, base, INK)
  end

  local function bunting(x0, x1, y, sag)
    local flags = cols({ "d8484c", "f4f4ec", "f2c45a", "f4f4ec" })
    local last = y
    for x = x0, x1 do
      local yy = y + math.floor(math.sin((x - x0) / (x1 - x0) * math.pi) * sag + 0.5)
      px(x, yy, INK); if yy ~= last then px(x, last, INK) end
      last = yy
      local i = (x - x0) % 9
      if i >= 1 and i <= 5 then line(x, yy + 1, x, yy + 6 - math.abs(i - 3) * 2, flags[((x - x0) // 9) % 4 + 1]) end
    end
  end

  -- Letters at any size. The W gets five columns of its own, or it reads as an N.
  local function word(x, y, s, scale, c)
    for n = 1, #s do
      local ch = s:sub(n, n)
      if ch == "W" then
        for i, bits in ipairs({ "10001", "10001", "10101", "11011", "10001" }) do
          for j = 1, 5 do if bits:sub(j, j) == "1" then rect(x + (j - 1) * scale, y + (i - 1) * scale, scale, scale, c) end end
        end
        x = x + 6 * scale
      else
        local glyph = k.FONT[ch]
        for i = 0, 14 do
          if glyph:sub(i + 1, i + 1) == "1" then rect(x + (i % 3) * scale, y + (i // 3) * scale, scale, scale, c) end
        end
        x = x + 4 * scale
      end
    end
  end

  ---------------------------------------------------------------- the school, 384 x 170
  local function sdn()
    roof(0, 12, 384, 30, 1.1)
    for j = 0, 26 do
      local half = 6 + j * 2
      rect(192 - half, 8 + j, half * 2, 1, CREAM); px(192 - half, 8 + j, INK); px(192 + half, 8 + j, INK)
      px(192 - half - 1, 8 + j, hex("873c3c")); px(192 + half + 1, 8 + j, hex("873c3c"))
    end
    disc(192, 24, 9, INK); disc(192, 24, 8, WHITE); line(192, 24, 192, 18, INK); line(192, 24, 196, 27, INK)
    for a = 0, 11 do px(math.floor(192 + math.cos(a * math.pi / 6) * 7 + 0.5), math.floor(24 + math.sin(a * math.pi / 6) * 7 + 0.5), RED) end
    rect(10, 44, 364, 126, CREAM); grain(10, 44, 364, 126, hex("e2d2ae"), 2600); grain(10, 44, 364, 126, hex("f8eed4"), 1200)
    line(10, 44, 10, 169, INK); line(373, 44, 373, 169, INK); rect(360, 44, 13, 126, hex("d5c49e"))
    shade(11, 44, 362, 10, hex("a8906c"))
    for floor = 0, 1 do
      local y = 56 + floor * 62
      for i = 0, 5 do
        local x = 22 + i * 60
        if not (floor == 1 and (i == 2 or i == 3)) then
          window(x, y, 17, 26, "5f8a7a", (i + floor) % 3 == 0); window(x + 23, y, 17, 26, "5f8a7a", (i + floor) % 3 == 1)
        end
      end
      for x = 12, 372, 60 do
        rect(x, y - 10, 5, 58, WHITE); line(x + 4, y - 10, x + 4, y + 47, hex("bfb59c")); line(x, y - 10, x, y + 47, INK)
        rect(x - 2, y - 10, 9, 4, hex("e8dcc0")); rect(x - 2, y + 44, 9, 4, hex("e8dcc0"))
      end
    end
    rect(10, 104, 364, 4, hex("e8dcc0")); line(10, 108, 373, 108, INK); shade(11, 109, 362, 7, hex("a8906c"))
    for x = 14, 370, 6 do line(x, 92, x, 103, hex("3f6a5a")); px(x + 1, 93, hex("79b49a")) end
    rect(10, 89, 364, 3, hex("5f8a7a")); line(10, 88, 373, 88, INK)
    for _, x in ipairs({ 46, 112, 270, 336 }) do pot(x, 104, 10) end
    rect(10, 154, 364, 16, RED); rect(10, 154, 364, 2, hex("e06a60")); rect(10, 166, 364, 4, hex("8c2c30"))
    for x = 16, 366, 12 do line(x, 157, x, 165, hex("9c3234")) end
    box(164, 126, 56, 44, hex("6a4a36"), INK); line(192, 127, 192, 169, INK)
    for _, x in ipairs({ 169, 197 }) do
      box(x, 130, 18, 16, hex("4c6486"), hex("3c2a20")); line(x + 3, 144, x + 12, 133, hex("a8c4da"))
      box(x, 150, 18, 14, hex("7c5a44"), hex("3c2a20"))
    end
    px(188, 149, LAMP); px(196, 149, LAMP)
    box(150, 112, 84, 13, RED, INK); text(166, 116, "SEKOLAH DASAR", WHITE)
    for _, x in ipairs({ 94, 252 }) do
      box(x, 126, 36, 26, hex("a9764c"), INK); rect(x + 2, 128, 32, 22, hex("5d7a5a"))
      for i = 0, 5 do
        box(x + 4 + (i % 3) * 10, 130 + (i // 3) * 10, 8, 8, WHITE, hex("3c4c3c"))
        rect(x + 6 + (i % 3) * 10, 133 + (i // 3) * 10, 4, 3, hex(({ "d8605a", "5a9ad8", "e9b95a" })[i % 3 + 1]))
      end
    end
    bunting(14, 190, 46, 9); bunting(194, 370, 46, 9)
  end

  local function fence()
    rect(0, 38, 64, 14, hex("e8dcc0")); grain(0, 38, 64, 14, hex("cfc0a0"), 60); line(0, 37, 63, 37, INK)
    rect(0, 39, 64, 2, WHITE); rect(0, 47, 64, 5, RED); line(0, 47, 63, 47, hex("8c2c30"))
    for x = 3, 61, 7 do
      rect(x, 14, 2, 23, hex("2f4a68")); line(x, 14, x, 36, hex("6a8ab0")); px(x, 12, LAMP); px(x + 1, 12, hex("c09040")); px(x, 13, LAMP)
    end
    rect(0, 18, 64, 2, hex("3c5a78")); line(0, 18, 63, 18, hex("6a8ab0")); rect(0, 32, 64, 2, hex("3c5a78"))
  end

  local function gate()
    for _, x in ipairs({ 0, 88 }) do
      box(x, 30, 16, 78, CREAM, INK); grain(x + 1, 31, 14, 76, hex("d5c49e"), 70); rect(x + 12, 31, 3, 76, hex("d5c49e"))
      for y = 44, 80, 12 do line(x + 2, y, x + 13, y, hex("cfbf9a")) end
      rect(x + 1, 88, 14, 19, RED); rect(x + 1, 88, 14, 2, hex("e06a60"))
      box(x - (x == 0 and 0 or 4), 23, 20, 8, RED, INK)
      box(x + 3, 10, 10, 13, hex("3a3040"), INK); rect(x + 5, 12, 6, 9, LAMP); px(x + 6, 13, WHITE); line(x + 3, 9, x + 12, 9, INK)
    end
    box(12, 8, 80, 20, hex("24586a"), INK); rect(14, 10, 76, 2, hex("3f8098"))
    text(27, 16, "SDN   ARUNIKA", WHITE)
    line(44, 16, 44, 20, WHITE); px(43, 17, WHITE); line(43, 20, 45, 20, WHITE)
  end

  local function flagpole()
    rect(10, 8, 2, 154, hex("d8d8e0")); line(9, 8, 9, 161, INK); line(12, 8, 12, 161, hex("8b8f9a")); disc(10, 5, 3, hex("c09040")); px(9, 4, WHITE)
    for i = 0, 25 do
      local wave = math.floor(math.sin(i / 4.5) * 2 + 0.5)
      line(13 + i, 10 + wave, 13 + i, 18 + wave, hex((i // 5) % 2 == 0 and "d8383c" or "b02830"))
      line(13 + i, 19 + wave, 13 + i, 27 + wave, (i // 5) % 2 == 0 and WHITE or hex("d0d2cc"))
      px(13 + i, 9 + wave, INK); px(13 + i, 28 + wave, INK)
    end
    box(2, 158, 18, 6, hex("a8aab2"), INK); box(0, 163, 22, 7, hex("8b8f9a"), INK)
  end

  ---------------------------------------------------------------- Janji Jawa, 236 x 160
  local function cafe()
    local wood, dark, light = hex("6a4832"), hex("43302a"), hex("8c6244")
    rect(6, 30, 224, 130, wood); line(6, 30, 6, 159, INK); line(229, 30, 229, 159, INK)
    for x = 6, 229, 7 do line(x, 31, x, 159, dark); line(x + 1, 31, x + 1, 159, light) end
    grain(6, 30, 224, 130, dark, 700)
    box(2, 24, 232, 10, hex("2f2a2e"), INK); rect(4, 26, 228, 2, hex("5a5058"))
    box(46, 2, 144, 30, hex("241c20"), INK); box(49, 5, 138, 24, hex("241c20"), hex("c09850"))
    word(80, 9, "JANJI JAWA", 2, hex("a8782c")); word(79, 8, "JANJI JAWA", 2, hex("f6dc9a"))
    text(100, 21, "KOPI SUSU", hex("c8a878"))
    box(55, 14, 13, 10, hex("f3ead7"), INK); rect(68, 16, 3, 5, hex("f3ead7")); rect(56, 15, 11, 2, hex("6a3c24"))
    for i = 0, 2 do px(58 + i * 3, 12, hex("c8a878")); px(59 + i * 3, 10, hex("c8a878")); px(58 + i * 3, 9, hex("8a7a68")) end
    for i = 0, 223 do
      local green = (i // 14) % 2 == 0
      line(6 + i, 36, 6 + i, 50, green and hex("3f6a52") or hex("efe2c2"))
      line(6 + i, 36, 6 + i, 38, green and hex("2c4c3c") or hex("cfc0a0"))
      if i % 14 == 0 then line(6 + i, 36, 6 + i, 50, hex("2c4c3c")) end
      local drop = 4 - math.abs(i % 14 - 7) // 2
      line(6 + i, 51, 6 + i, 50 + drop, green and hex("3f6a52") or hex("efe2c2")); px(6 + i, 51 + drop, INK)
    end
    line(6, 35, 229, 35, INK); shade(8, 56, 220, 9, dark)
    box(14, 66, 142, 86, hex("c99c5c"), INK); rect(16, 68, 138, 24, hex("e9bc72")); rect(16, 68, 138, 8, hex("f8dc9c"))
    for _, y in ipairs({ 80, 96 }) do
      line(18, y, 100, y, dark); line(18, y + 1, 100, y + 1, light)
      for x = 20, 96, 7 do
        local kind = rnd(3)
        if kind == 0 then box(x, y - 9, 5, 9, hex("7a4a30"), INK); px(x + 1, y - 7, LAMP)
        elseif kind == 1 then box(x, y - 6, 6, 6, WHITE, INK); px(x + 2, y - 3, hex("6a3c24"))
        else box(x, y - 8, 5, 8, hex("5a7a6a"), INK); rect(x + 1, y - 6, 3, 2, CREAM) end
      end
    end
    box(108, 74, 38, 30, hex("c6c9d0"), INK); rect(110, 76, 34, 5, hex("e8e8ee"))
    box(112, 84, 12, 9, hex("2f2a2e"), INK); box(130, 84, 12, 9, hex("2f2a2e"), INK)
    px(115, 80, RED); px(120, 80, hex("68b870")); line(117, 93, 117, 98, hex("5d6a80")); line(135, 93, 135, 98, hex("5d6a80"))
    rect(114, 99, 7, 5, WHITE); rect(132, 99, 7, 5, WHITE)
    rect(16, 110, 138, 40, hex("7c5236")); rect(16, 107, 138, 4, hex("c08a58")); line(16, 111, 153, 111, INK)
    for x = 22, 148, 9 do line(x, 114, x, 148, hex("62402c")); line(x + 1, 114, x + 1, 148, hex("946444")) end
    box(52, 118, 66, 22, hex("241c20"), hex("c09850")); word(63, 122, "JANJI JAWA", 1, hex("f6dc9a")); text(65, 131, "SEJAK PAGI", hex("c8a878"))
    line(62, 67, 62, 106, dark); line(106, 67, 106, 106, dark)
    for i = 0, 34 do px(52 - i // 2, 70 + i, hex("fff0cc")); px(98 - i // 2, 70 + i, hex("fff0cc")) end
    for _, x in ipairs({ 38, 84, 128 }) do line(x, 66, x, 72, INK); rect(x - 4, 72, 9, 4, hex("2f2a2e")); rect(x - 2, 76, 5, 2, hex("fff3c4")) end
    box(164, 70, 40, 90, hex("2f4a40"), INK); box(168, 74, 32, 82, hex("3f6a52"), hex("24382f"))
    disc(184, 92, 11, INK); disc(184, 92, 10, hex("c99c5c")); disc(182, 90, 5, hex("f8dc9c")); line(184, 82, 184, 102, hex("24382f"))
    box(172, 106, 25, 11, WHITE, INK); text(177, 109, "BUKA", RED); rect(195, 118, 3, 9, LAMP)
    box(208, 86, 21, 36, hex("241c20"), hex("8c6244")); text(211, 90, "MENU", hex("f6dc9a"))
    for y = 99, 117, 4 do line(211, y, 219, y, hex("a8a0a0")); line(223, y, 225, y, hex("e9b95a")) end
    for x = 16, 220, 12 do
      local y = 58 + ((x // 12) % 2) * 2
      line(x - 6, 57, x, y, hex("2f2a2e")); rect(x - 1, y + 1, 3, 3, hex("fff3c4")); px(x, y + 4, hex("e9b95a"))
    end
    for _, x in ipairs({ 11, 160, 223 }) do
      box(x - 5, 66, 11, 6, hex("a8603c"), INK)
      for _ = 0, 26 do
        local dx = rnd(13) - 6
        rect(x + dx, 70 + rnd(16 - math.abs(dx)), 2, 2, hex(({ "356a3a", "52914a", "86bc5a" })[rnd(3) + 1]))
      end
    end
    pot(12, 159, 20); pot(159, 159, 16); pot(216, 159, 22)
  end

  ---------------------------------------------------------------- shops, 128 x 150
  local function shop(label, wall, deep, trim, goods)
    return function()
      rect(3, 26, 122, 124, hex(wall)); grain(3, 26, 122, 124, hex(deep), 420); rect(116, 26, 9, 124, hex(deep))
      line(3, 26, 3, 149, INK); line(124, 26, 124, 149, INK)
      roof(0, 10, 128, 14, 0.9)
      shade(4, 27, 120, 8, hex("7a6450"))
      window(16, 38, 22, 28, "7c5a48", true); window(53, 38, 22, 28, "7c5a48"); window(90, 38, 22, 28, "7c5a48", true)
      pot(27, 72, 7); pot(101, 72, 7)
      box(14, 76, 100, 13, hex(trim), INK); box(16, 78, 96, 9, hex(trim), hex("f3ead7")); text(64 - #label * 2, 80, label, WHITE)
      for i = 0, 119 do
        local c = (i // 10) % 2 == 0 and hex(trim) or CREAM
        line(4 + i, 91, 4 + i, 99, c); line(4 + i, 100, 4 + i, 100 + 3 - math.abs(i % 10 - 5) // 2, c)
      end
      line(4, 90, 123, 90, INK); shade(5, 104, 118, 7, hex("5a4438"))
      box(8, 108, 80, 42, hex("3a2c30"), INK)
      goods(10, 110)
      box(94, 108, 26, 42, hex("7c5a48"), INK); box(98, 112, 18, 18, hex("4c6486"), hex("3c2a20")); line(100, 128, 112, 114, hex("a8c4da")); px(97, 134, LAMP)
    end
  end

  local function stationery(x, y)
    for row = 0, 2 do
      local base = y + 11 + row * 13
      line(x, base, x + 75, base, hex("8c6244"))
      for i = 0, 17 do
        local c = hex(({ "d8605a", "e9b95a", "6ab0c8", "72a67c", "c878c8" })[rnd(5) + 1])
        if row == 0 then
          local h = 6 + rnd(4)
          rect(x + 2 + i * 4, base - h, 3, h, c); px(x + 3 + i * 4, base - h + 1, WHITE)
        elseif row == 1 then
          if i % 3 == 0 then box(x + 2 + i * 4, base - 9, 10, 9, c, INK); rect(x + 4 + i * 4, base - 6, 6, 2, WHITE) end
        else
          line(x + 3 + i * 4, base - 9, x + 3 + i * 4, base - 1, c); px(x + 3 + i * 4, base - 10, hex("f3ead7"))
        end
      end
    end
  end

  local function bakery(x, y)
    rect(x, y, 76, 39, hex("f0cc8c")); rect(x, y, 76, 10, hex("f8e0a8"))
    for row = 0, 2 do
      local base = y + 12 + row * 13
      rect(x, base, 76, 2, hex("8c6244"))
      for i = 0, 6 do
        local bx = x + 6 + i * 11
        disc(bx, base - 4, 4, hex("8a5228")); disc(bx, base - 5, 3, hex("d8913c")); px(bx - 1, base - 7, hex("f8d488"))
        if row == 2 then rect(bx - 3, base - 3, 7, 2, hex("f3ead7")) end
      end
    end
  end

  ---------------------------------------------------------------- the carts
  local function cartWheel(x, y, r)
    disc(x, y, r, INK); disc(x, y, r - 1, hex("34333b")); disc(x, y, r - 3, hex("c6c9d0")); disc(x, y, r - 5, hex("8b8f9a")); disc(x, y, 1, INK)
  end

  local function toys()
    local colours = cols({ "e8585c", "f2c45a", "5a9ad8", "68b870", "c878c8", "f08a48" })
    local shine = cols({ "ffa0a0", "fff0b0", "a8d0ff", "b0f0a8", "f0b8f0", "ffc088" })
    for i, b in ipairs({ { 17, 14 }, { 32, 9 }, { 48, 15 }, { 62, 11 }, { 24, 27 }, { 40, 25 }, { 56, 28 } }) do
      local c = (i - 1) % 6 + 1
      line(b[1], b[2] + 8, 38, 54, hex("e8dcc0")); disc(b[1], b[2], 8, INK); disc(b[1], b[2], 7, colours[c])
      disc(b[1] - 3, b[2] - 3, 2, shine[c]); px(b[1] - 3, b[2] - 3, WHITE); px(b[1], b[2] + 8, colours[c])
    end
    line(68, 52, 68, 30, hex("7a5636"))
    for i = 0, 3 do
      local a = i * math.pi / 2
      for r = 1, 7 do line(68, 30, math.floor(68 + math.cos(a + r * 0.12) * r + 0.5), math.floor(30 + math.sin(a + r * 0.12) * r + 0.5), colours[i + 1]) end
    end
    px(68, 30, INK)
    for i = 0, 5 do
      local x = 9 + i * 10
      box(x, 43, 9, 11, colours[i + 1], INK); px(x + 2, 46, WHITE); px(x + 6, 46, WHITE); px(x + 2, 47, INK); px(x + 6, 47, INK)
      line(x + 3, 50, x + 5, 50, INK); px(x + 1, 44, shine[i + 1])
    end
    box(4, 54, 68, 22, hex("3c7a9a"), INK); rect(6, 56, 64, 3, hex("64a4c4")); rect(6, 71, 64, 3, hex("2c5a72"))
    box(21, 60, 34, 10, hex("e9b95a"), INK); text(27, 63, "MAINAN", INK)
    cartWheel(18, 79, 8); cartWheel(58, 79, 8)
  end

  local function teci()
    for i = -34, 34 do
      local h = math.floor((1 - (i / 35) ^ 2) * 17)
      local c = ((i + 34) // 11) % 2 == 0 and RED or WHITE
      line(38 + i, 20 - h, 38 + i, 20, c); px(38 + i, 20 - h, INK)
      px(38 + i, 21 + (((i + 34) % 11 > 2 and (i + 34) % 11 < 8) and 2 or 0), c)
    end
    line(4, 20, 72, 20, hex("8c2c30")); rect(37, 21, 2, 32, hex("7a5636"))
    box(6, 34, 32, 22, hex("9ab4cc"), INK); line(8, 45, 36, 45, hex("5d6a80"))
    for x = 11, 33, 6 do
      disc(x, 41, 2, hex("d8913c")); px(x - 1, 40, hex("fff3c4")); disc(x, 52, 2, hex("f3ead7")); px(x - 1, 51, WHITE)
    end
    line(9, 36, 16, 36, WHITE)
    box(45, 40, 24, 16, hex("a8aab2"), INK); rect(44, 38, 26, 4, hex("d8d8e0")); line(44, 37, 69, 37, INK); rect(47, 44, 3, 10, hex("e8e8ee"))
    for _, s in ipairs({ { 53, 34 }, { 57, 29 }, { 52, 26 }, { 62, 32 } }) do disc(s[1], s[2], 2, hex("e8e8ee", 170)) end
    box(3, 56, 70, 20, hex("c8783c"), INK); rect(5, 58, 66, 3, hex("e89c5c")); rect(5, 71, 66, 3, hex("94522a"))
    box(14, 61, 48, 10, CREAM, INK); text(18, 64, "TECI CILOK", INK)
    cartWheel(17, 77, 8); cartWheel(59, 77, 8)
  end

  ---------------------------------------------------------------- the truck, 176 x 104
  -- Facing right. Wheels are separate so they can turn; their centres are (40, 90) and (142, 90).
  local function truck()
    local white, mid, dim, blue = hex("f7f8f4"), hex("dde0dd"), hex("b4b8bc"), hex("1c48b0")
    box(2, 4, 112, 72, white, INK); rect(3, 5, 110, 4, mid); line(3, 9, 112, 9, dim)
    rect(3, 68, 110, 7, mid); line(3, 68, 112, 68, dim)
    for x = 16, 100, 14 do line(x, 10, x, 67, mid); line(x + 1, 10, x + 1, 67, hex("ffffff")) end
    for x = 7, 108, 7 do px(x, 7, dim); px(x, 72, hex("8b8f9a")) end
    rect(3, 10, 3, 58, dim); line(6, 10, 6, 67, hex("ffffff"))
    for y = 18, 58, 20 do box(2, y, 4, 6, hex("8b8f9a"), INK) end
    local function letters(dx, dy, c)
      rect(16 + dx, 18 + dy, 6, 34, c); rect(38 + dx, 18 + dy, 6, 34, c)
      for i = 0, 8 do rect(21 + i + dx, 19 + i * 2 + dy, 6, 5, c); rect(33 - i + dx, 19 + i * 2 + dy, 6, 5, c) end
      rect(50 + dx, 18 + dy, 6, 34, c); rect(50 + dx, 18 + dy, 18, 6, c); rect(50 + dx, 32 + dy, 18, 6, c); rect(50 + dx, 46 + dy, 18, 6, c)
      rect(65 + dx, 21 + dy, 6, 13, c); rect(65 + dx, 36 + dy, 6, 13, c)
      rect(77 + dx, 21 + dy, 6, 28, c); rect(80 + dx, 18 + dy, 20, 6, c); rect(80 + dx, 46 + dy, 20, 6, c)
      rect(94 + dx, 34 + dy, 6, 14, c); rect(88 + dx, 34 + dy, 12, 5, c)
    end
    letters(2, 2, hex("b8c4e4")); letters(0, 0, blue)
    line(17, 19, 17, 49, hex("5a84e0")); line(51, 19, 51, 49, hex("5a84e0")); line(78, 22, 78, 46, hex("5a84e0"))
    rect(16, 56, 84, 9, blue); text(24, 58, "MAKAN BARENG GUYS", white)
    for x = 6, 94, 14 do rect(x, 70, 7, 3, RED); rect(x + 7, 70, 7, 3, white) end
    -- The cab: air deflector, door, and a window with only the sky in it.
    for j = 0, 9 do line(122 + (9 - j), 14 + j, 150 + j, 14 + j, mid); px(122 + (9 - j), 14 + j, INK); px(151 + j, 14 + j, INK) end
    line(131, 13, 150, 13, INK)
    box(117, 24, 56, 56, white, INK); rect(118, 25, 54, 3, mid)
    for j = 0, 24 do
      local right = 166 + math.min(j // 4, 4)
      line(138, 30 + j, right, 30 + j, hex(j < 8 and "a4c8e8" or (j < 16 and "6c94c0" or "46668e")))
      px(right + 1, 30 + j, INK)
    end
    line(137, 29, 166, 29, INK); line(137, 55, 171, 55, INK); line(137, 29, 137, 55, INK); line(152, 30, 152, 54, INK)
    for i = 0, 18 do px(140 + i // 2, 52 - i, hex("e8f4ff")); px(141 + i // 2, 52 - i, hex("c4dcf4")); px(156 + i // 2, 52 - i, hex("c4dcf4")) end
    line(134, 27, 134, 76, dim); line(169, 57, 169, 76, dim); line(134, 58, 169, 58, mid)
    box(140, 61, 10, 4, hex("34333b"), INK)
    line(171, 36, 174, 34, INK); box(171, 34, 5, 16, hex("34333b"), INK); rect(172, 36, 2, 11, hex("a4c8e8"))
    for y = 30, 46, 4 do line(121, y, 130, y, dim) end
    box(167, 62, 6, 9, hex("fff3c4"), INK); px(169, 64, WHITE); box(167, 72, 6, 5, hex("f0903c"), INK)
    box(112, 76, 64, 12, hex("3a3942"), INK); rect(113, 77, 62, 2, hex("6a6874")); rect(168, 81, 6, 4, hex("fff3c4"))
    rect(4, 76, 108, 8, hex("34333b")); line(4, 76, 111, 76, INK); rect(5, 77, 106, 1, hex("5a5866"))
    box(76, 79, 30, 14, hex("8b8f9a"), INK); rect(78, 81, 26, 3, hex("c6c9d0")); line(86, 80, 86, 92, hex("5d6a80")); line(96, 80, 96, 92, hex("5d6a80"))
    box(3, 82, 4, 8, RED, INK); box(15, 82, 5, 20, hex("24232b"), INK)
    for _, cx in ipairs({ 40, 142 }) do
      for a = 100, 200 do
        local t = a * math.pi / 100
        for r = 15, 18 do px(math.floor(cx + math.cos(t) * r + 0.5), math.floor(90 + math.sin(t) * r + 0.5), r == 18 and INK or hex("24232b")) end
      end
    end
  end

  local function truckWheel()
    disc(14, 14, 14, INK); disc(14, 14, 13, hex("2b2a33")); disc(14, 14, 10, hex("17161d"))
    for a = 0, 19 do local t = a * math.pi / 10; px(math.floor(14 + math.cos(t) * 12 + 0.5), math.floor(14 + math.sin(t) * 12 + 0.5), hex("56545e")) end
    disc(14, 14, 8, hex("8b8f9a")); disc(14, 14, 7, hex("d8d8e0")); disc(14, 14, 3, hex("8b8f9a"))
    for i = 0, 4 do local t = i * math.pi * 2 / 5; disc(math.floor(14 + math.cos(t) * 5 + 0.5), math.floor(14 + math.sin(t) * 5 + 0.5), 1, hex("34333b")) end
    px(12, 10, hex("ffffff")); px(13, 9, hex("ffffff")); px(14, 14, INK)
  end

  local function trays()
    for i = 0, 3 do box(1, 10 - i * 3, 16, 4, hex("c6c9d0"), INK); px(3, 11 - i * 3, WHITE) end
  end

  local function roadSign()
    rect(30, 22, 3, 42, hex("a8aab2")); line(29, 22, 29, 63, INK); line(33, 22, 33, 63, INK)
    box(1, 2, 62, 22, hex("2f6a4a"), INK); box(3, 4, 58, 18, hex("2f6a4a"), WHITE)
    text(10, 7, "SDN ARUNIKA", WHITE)
    line(16, 16, 46, 16, WHITE); line(42, 13, 46, 16, WHITE); line(42, 19, 46, 16, WHITE)
  end

  local function bicycle()
    local frame, steel = hex("3f7a78"), hex("c6c9d0")
    for _, x in ipairs({ 11, 39 }) do
      for a = 0, 99 do
        local t = a * math.pi / 50
        px(math.floor(x + math.cos(t) * 10 + 0.5), math.floor(21 + math.sin(t) * 10 + 0.5), INK)
        px(math.floor(x + math.cos(t) * 9 + 0.5), math.floor(21 + math.sin(t) * 9 + 0.5), steel)
      end
      line(x - 6, 15, x + 6, 27, hex("8b8f9a")); line(x - 6, 27, x + 6, 15, hex("8b8f9a")); line(x, 13, x, 29, hex("8b8f9a"))
    end
    for d = 0, 1 do
      line(11, 21 + d, 18, 9 + d, frame); line(18, 9 + d, 34, 8 + d, frame); line(34, 8 + d, 24, 21 + d, frame)
      line(24, 21 + d, 11, 21 + d, frame); line(18, 9 + d, 24, 21 + d, frame); line(33, 6 + d, 39, 21 + d, frame)
    end
    line(33, 7, 32, 2, steel); line(32, 1, 38, 0, INK); rect(14, 6, 9, 2, INK); rect(1, 10, 13, 2, steel); line(3, 11, 11, 21, hex("8b8f9a"))
  end

  -- A wide, deep shade tree, 190 x 180: trunk, boughs, then leaves in layers.
  local function tree()
    local bark = cols({ "3a261e", "5c3c2a", "7e5636", "a27448" })
    for y = 96, 179 do
      local flare = y > 160 and (y - 160) // 2 or 0
      local half = 11 + flare - (y < 120 and (120 - y) // 8 or 0)
      for x = -half, half do
        local u = (x + half) / (half * 2)
        px(95 + x, y, u < 0.18 and bark[4] or (u < 0.55 and bark[3] or (u < 0.85 and bark[2] or bark[1])))
      end
      px(95 - half, y, INK); px(95 + half, y, INK)
    end
    for _ = 0, 40 do local x, y = 87 + rnd(16), 104 + rnd(68); line(x, y, x + rnd(3) - 1, y + 4 + rnd(6), bark[1 + rnd(2)]) end
    for _, b in ipairs({ { 90, 112, 42, 74 }, { 100, 108, 150, 72 }, { 93, 100, 72, 46 }, { 97, 100, 122, 44 }, { 95, 104, 96, 30 } }) do
      for d = -3, 3 do line(b[1] + d, b[2], b[3] + d // 2, b[4], d < -1 and bark[4] or (d < 2 and bark[3] or bark[2])) end
    end
    local leaf = cols({ "16302a", "234a34", "33663c", "4c8844", "74ac4e", "a8d066" })
    local function clump(cx, cy, r, tone)
      for y = -r, r do
        for x = -r - 2, r + 2 do
          local d = (x * x) / ((r + 2) ^ 2) + (y * y) / (r * r)
          if d < 0.78 or (d < 1.08 and rnd(3) == 0) then
            local up = (-y - x // 2) / r
            local t = up > 0.55 and 4 or (up > 0.05 and 3 or (up > -0.55 and 2 or 1))
            px(cx + x, cy + y, leaf[math.max(1, t + tone)])
          end
        end
      end
      for _ = 1, r * r // 3 do
        local x, y = rnd(r * 2 + 5) - r - 2, rnd(r * 2 + 1) - r
        if (x * x) / ((r + 2) ^ 2) + (y * y) / (r * r) <= 1.15 then
          local up = (-y - x // 2) / r
          local c = leaf[math.max(1, math.min(6, (up > 0.4 and 5 or (up > -0.2 and 4 or 2)) + tone + (rnd(7) == 0 and 1 or 0)))]
          local way = rnd(2) == 0 and -1 or 1
          px(cx + x, cy + y, c); px(cx + x + way, cy + y, c); px(cx + x + way, cy + y + 1, c); px(cx + x + way * 2, cy + y + 1, c)
        end
      end
    end
    for _, c in ipairs({ { 40, 78, 24 }, { 150, 76, 26 }, { 70, 42, 26 }, { 122, 40, 26 }, { 96, 68, 32 }, { 26, 98, 17 }, { 166, 98, 18 } }) do clump(c[1], c[2], c[3], -1) end
    for _, c in ipairs({ { 50, 58, 23 }, { 96, 28, 25 }, { 140, 58, 24 }, { 36, 88, 20 }, { 154, 88, 20 }, { 74, 80, 24 }, { 120, 82, 24 } }) do clump(c[1], c[2], c[3], 0) end
    for _, c in ipairs({ { 66, 46, 17 }, { 108, 40, 18 }, { 92, 58, 20 }, { 134, 72, 17 }, { 48, 74, 16 }, { 100, 94, 18 }, { 70, 102, 12 }, { 132, 100, 13 } }) do clump(c[1], c[2], c[3], 0) end
    for _, x in ipairs({ 22, 38, 56, 134, 152, 170 }) do
      local from = 104 + rnd(8)
      for y = from, from + 8 + rnd(10) do
        px(x + (y % 5 == 0 and 1 or 0), y, leaf[2])
        if y % 3 == 0 then px(x + 1, y, leaf[4]); px(x - 1, y + 1, leaf[3]) end
      end
    end
    for _, r in ipairs({ { -24, 3 }, { -17, 5 }, { 18, 4 }, { 26, 2 } }) do
      line(95 + r[1] // 3, 172, 95 + r[1], 179, bark[2]); line(95 + r[1] // 3, 171, 95 + r[1], 178, bark[3])
    end
  end

  local function leafBit(a, b)
    return function() px(1, 1, hex(a)); px(2, 0, hex(a)); px(2, 1, hex(a)); px(3, 1, hex(b)); px(3, 2, hex(b)); px(4, 2, hex(b)); px(0, 2, hex("5c3c2a")) end
  end

  ---------------------------------------------------------------- street furniture
  local function caution()
    rect(33, 36, 4, 60, hex("a8aab2")); line(32, 36, 32, 95, INK); line(37, 36, 37, 95, INK)
    box(1, 1, 68, 38, hex("f2c230"), INK); box(3, 3, 64, 34, hex("f2c230"), INK)
    for _, kid in ipairs({ { 11, 9, 0 }, { 19, 13, 1 } }) do
      local kx, ky = kid[1], kid[2]
      disc(kx, ky, 2, INK); line(kx, ky + 3, kx, ky + 9, INK); line(kx - 1, ky + 3, kx - 1, ky + 8, INK)
      line(kx, ky + 9, kx - 3, ky + 15, INK); line(kx, ky + 9, kx + 3, ky + 14, INK); line(kx - 3, ky + 6, kx + 3, ky + 4 + kid[3], INK)
    end
    text(27, 7, "HATI HATI", INK); rect(42, 9, 2, 1, INK)
    text(27, 15, "BANYAK", INK); text(27, 22, "ANAK", INK); text(27, 29, "SEKOLAH", INK)
  end

  local function banner()
    line(4, 4, 33, 79, hex("8b8f9a")); line(33, 4, 4, 79, hex("8b8f9a"))
    box(2, 2, 34, 70, hex("f7f8f4"), INK); rect(3, 3, 32, 20, hex("d8383c")); rect(3, 23, 32, 2, hex("f2c230"))
    text(11, 6, "STOP", WHITE); text(4, 15, "BULLYING", WHITE)
    for i, c in ipairs({ "e8a070", "c48a68", "f4c69e" }) do
      local cx = 3 + i * 8
      disc(cx, 34, 3, hex(c)); rect(cx - 3, 30, 7, 3, hex("34242a")); px(cx - 1, 34, INK); px(cx + 1, 34, INK); line(cx - 1, 36, cx + 1, 36, INK)
      rect(cx - 3, 38, 7, 8, hex(({ "5a9ad8", "68b870", "f08a48" })[i]))
    end
    line(8, 45, 30, 45, hex("f4c69e"))
    text(9, 50, "KITA", hex("d8383c")); text(5, 57, "SEMUA", hex("1c48b0")); text(5, 64, "TEMAN", hex("1c48b0"))
  end

  local function zebra()
    for i = 0, 5 do
      for y = 0, 41 do
        local skew = y // 6
        local worn = rnd(9) == 0
        rect(i * 12 + skew, y + 1, 7, 1, hex(worn and "b8bac0" or "dcdee0", worn and 150 or 215))
      end
    end
  end

  local function puddle(w, h)
    return function()
      local cx, cy, rx, ry = w // 2, h // 2, w // 2 - 1, h // 2 - 1
      for y = -ry, ry do
        for x = -rx, rx do
          local d = (x / rx) ^ 2 + (y / ry) ^ 2 + math.sin(x * 0.5) * 0.12
          if d <= 1 then
            local c = d > 0.72 and hex("23222c", 190) or (y < -ry // 3 and hex("7ea6cc", 220) or (y < ry // 3 and hex("56789e", 225) or hex("3c5478", 230)))
            px(cx + x, cy + y, c)
          end
        end
      end
      line(cx - rx // 2, cy - 1, cx - rx // 6, cy - 1, hex("e8f4ff", 220)); line(cx + rx // 5, cy + 1, cx + rx // 2, cy + 1, hex("c4dcf4", 200))
      px(cx + rx // 3, cy - 2, WHITE); px(cx - rx // 4, cy + 2, hex("d8b84c")); px(cx - rx // 4 + 1, cy + 2, hex("c87a3c"))
    end
  end

  local function tuft(flower)
    return function()
      for _ = 1, 22 do
        local x, tall = 2 + rnd(12), 2 + rnd(6)
        line(x, 9, x + rnd(5) - 2, 9 - tall, hex(({ "356a3a", "52914a", "86bc5a", "a8d066" })[rnd(4) + 1]))
      end
      if flower then for _, x in ipairs({ 4, 9, 12 }) do local y = 2 + rnd(4); px(x, y, hex(flower)); px(x + 1, y, hex(flower)); px(x, y - 1, hex("fff3c4")) end end
    end
  end

  local function crack()
    local x, y = 2, 6
    while x < 44 do
      local nx, ny = x + 3 + rnd(4), math.max(2, math.min(10, y + rnd(5) - 2))
      line(x, y, nx, ny, hex("1c1b24", 200))
      if rnd(3) == 0 then line(nx, ny, nx + rnd(5) - 2, ny + 2, hex("1c1b24", 160)) end
      if rnd(4) == 0 then px(nx, ny - 1, hex("52914a")); px(nx + 1, ny - 2, hex("86bc5a")); px(nx - 1, ny - 1, hex("356a3a")) end
      x, y = nx, ny
    end
  end

  local function manhole()
    for y = -4, 4 do for x = -13, 13 do
      local d = (x / 13) ^ 2 + (y / 4.5) ^ 2
      if d <= 1 then px(14 + x, 5 + y, d > 0.7 and hex("23222c") or ((x % 4 == 0 or y % 3 == 0) and hex("34333b") or hex("5a5866"))) end
    end end
  end

  local function bench()
    for _, y in ipairs({ 3, 9, 18 }) do box(2, y, 50, 5, hex("a9764c"), INK); line(4, y + 1, 49, y + 1, hex("c99c6c")) end
    for _, x in ipairs({ 6, 45 }) do rect(x, 3, 3, 27, hex("34333b")); line(x, 3, x, 29, hex("6a6874")); rect(x - 2, 29, 7, 2, INK) end
  end

  local function bins()
    for i, c in ipairs({ { "3f8a5a", "2c6442", "68b880" }, { "d8a830", "a47a20", "f2cc60" } }) do
      local x = 1 + (i - 1) * 18
      box(x, 9, 15, 21, hex(c[1]), INK); rect(x + 11, 10, 3, 19, hex(c[2])); rect(x + 2, 11, 2, 17, hex(c[3]))
      box(x - 1, 4, 17, 6, hex(c[2]), INK); rect(x + 5, 2, 5, 2, INK)
      line(x + 5, 16, x + 10, 16, WHITE); line(x + 5, 16, x + 7, 21, WHITE); line(x + 10, 16, x + 8, 21, WHITE); line(x + 7, 21, x + 8, 21, WHITE)
    end
  end

  local function lamp()
    rect(10, 14, 3, 100, hex("3a4a54")); line(9, 14, 9, 113, INK); line(13, 14, 13, 113, INK); line(10, 14, 10, 113, hex("6a8290"))
    box(7, 108, 9, 8, hex("2f3c44"), INK); box(4, 4, 15, 11, hex("2f3c44"), INK); box(6, 7, 11, 6, hex("f4d492"), INK)
    px(8, 8, WHITE); rect(8, 2, 7, 2, INK); box(14, 34, 9, 12, hex("2f6a4a"), INK); text(17, 37, "P", WHITE)
  end

  local function wallNews()
    box(1, 1, 50, 32, hex("8c6244"), INK); rect(4, 4, 44, 26, hex("5d7a5a")); text(16, 6, "MADING", WHITE)
    for i = 0, 5 do
      local x, y = 6 + (i % 3) * 14, 13 + (i // 3) * 9
      box(x, y, 12, 8, hex(({ "f7f8f4", "ffe8a0", "c8e0ff" })[i % 3 + 1]), INK)
      line(x + 2, y + 2, x + 9, y + 2, hex("d8605a")); line(x + 2, y + 4, x + 8, y + 4, hex("5a5866"))
    end
  end

  local function bell()
    rect(6, 1, 3, 3, hex("8b8f9a"))
    for y = 0, 9 do local half = 3 + y // 3; rect(7 - half, 4 + y, half * 2 + 1, 1, hex("d8a830")); px(7 - half, 4 + y, INK); px(7 + half, 4 + y, INK) end
    line(1, 14, 13, 14, INK); line(4, 6, 4, 11, hex("fff0b0")); disc(7, 16, 1, INK)
  end

  ---------------------------------------------------------------- shade that sits on the ground
  local function soft(w, h, strength)
    return function()
      local rx, ry = (w - 1) / 2, (h - 1) / 2
      for y = 0, h - 1 do for x = 0, w - 1 do
        local d = ((x - rx) / rx) ^ 2 + ((y - ry) / ry) ^ 2
        if d < 1 then px(x, y, hex("14101c", math.floor(strength * math.min(1, (1 - d) * 1.8)))) end
      end end
    end
  end

  local function along()
    for y = 0, 7 do rect(0, y, 64, 1, hex("14101c", ({ 130, 105, 82, 62, 44, 30, 18, 9 })[y + 1])) end
  end

  local function truckShade()
    soft(190, 14, 150)()
    for _, x in ipairs({ 41, 143 }) do
      for y = 3, 11 do for i = -15, 15 do if (i / 15) ^ 2 + ((y - 7) / 4) ^ 2 < 1 then px(x + i, y, hex("0a0810", 190)) end end end
    end
  end

  local x, slices, list = 0, {}, {
    { "sdn", 384, 170, sdn }, { "pagar", 64, 52, fence }, { "gerbang", 104, 108, gate }, { "bendera", 40, 170, flagpole },
    { "kafe", 236, 160, cafe }, { "toko_tulis", 128, 150, shop("ALAT TULIS", "c8d8c0", "a0b498", "4f6a5c", stationery) },
    { "toko_roti", 128, 150, shop("ROTI HANGAT", "e8c8a0", "c8a478", "a9653f", bakery) },
    { "gerobak_mainan", 76, 88, toys }, { "gerobak_teci", 76, 86, teci }, { "truk", 176, 104, truck },
    { "roda_truk", 29, 29, truckWheel }, { "ompreng", 18, 15, trays }, { "papan_sdn", 64, 64, roadSign },
    { "sepeda", 52, 32, bicycle }, { "rindang", 190, 180, tree },
    { "daun_a", 6, 4, leafBit("74ac4e", "4c8844") }, { "daun_b", 6, 4, leafBit("d8b84c", "a8822c") }, { "daun_c", 6, 4, leafBit("c87a3c", "944e28") },
    { "rambu_hati", 70, 96, caution }, { "banner_bully", 38, 80, banner }, { "zebra", 82, 44, zebra },
    { "genangan1", 58, 13, puddle(58, 13) }, { "genangan2", 40, 10, puddle(40, 10) }, { "genangan3", 26, 7, puddle(26, 7) },
    { "rumput1", 16, 10, tuft() }, { "rumput2", 16, 10, tuft("f4f4ec") }, { "rumput3", 16, 10, tuft("e86a9a") },
    { "retak", 52, 13, crack }, { "got", 28, 11, manhole }, { "bangku", 54, 31, bench }, { "tong_sampah", 36, 31, bins },
    { "lampu_jalan", 24, 116, lamp }, { "mading", 52, 34, wallNews }, { "lonceng", 15, 18, bell },
    { "ao_bulat", 64, 10, soft(64, 10, 140) }, { "ao_rata", 64, 8, along }, { "bayang_truk", 190, 14, truckShade },
  }
  for _, e in ipairs(list) do slices[#slices + 1] = { e[1], x, e[2], e[3] }; x = x + e[2] + 2 end
  k.save("desa_sekolah", x, 180, { { "street", function()
    for i, e in ipairs(list) do state = 11 + i; k.at(slices[i][2], 0); e[4]() end
    k.at(0, 0)
  end } }, slices)
end

dofile(app.fs.joinPath(DIR, "../../station_arunika/source/build_city.lua"))
