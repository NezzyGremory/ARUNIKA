-- The rubbish, the banana trees and the blankets of those asleep. Drawn with the
-- station town's brushes. Never overwrites an existing file.
--   Aseprite.exe -b --script-param dir=<this folder> --script build_malam.lua

local DIR = app.params["dir"]
assert(DIR, "pass --script-param dir=<source folder>")

KIT = function(k)
  local hex, px, rect, box, line, disc, text = k.hex, k.px, k.rect, k.box, k.line, k.disc, k.text
  local INK = k.INK

  -------------------------------------------------------------- under the blanket, 64 x 32, two breaths

  -- Nobody's face shows: only the shape, and a tuft of hair on the pillow.
  local function sleeper(breath, blanket, light)
    local c, l = hex(blanket), hex(light)
    box(3, 22, 16, 7, hex("f3ead7"), INK)
    disc(13, 22, 4, hex("2a2430")); rect(9, 19, 2, 2, hex("2a2430")); px(15, 17, hex("2a2430"))
    for x = 14, 58 do
      local head = x < 26 and math.floor(math.sin((x - 14) / 12 * 3.14) * 4) or 0
      local top = 21 - math.floor(math.sin((x - 14) / 44 * 3.14) * 4) - head - (x > 24 and x < 44 and breath or 0)
      rect(x, top, 1, 31 - top, c); px(x, top, INK); px(x, top + 1, l); px(x, 30, INK)
    end
    line(14, 23, 14, 30, INK); line(58, 21, 58, 30, INK)
    for x = 24, 54, 9 do rect(x, 26, 3, 3, l) end
  end
  k.save("tidur", 128, 64, { { "tidur", function()
    for i, f in ipairs({ { "3f5f8a", "7a9ac4" }, { "c8586a", "f0a0a8" } }) do
      for breath = 0, 1 do k.at(breath * 64, (i - 1) * 32); sleeper(breath, f[1], f[2]) end
    end
    k.at(0, 0)
  end } })

  -------------------------------------------------------------- rubbish and greenery, on the ground at y 192

  local function bottle(x, y, c, lying)
    if lying then box(x, y - 4, 10, 4, hex(c), INK); rect(x + 10, y - 3, 2, 2, hex("c8483c")); rect(x + 3, y - 3, 3, 2, hex("f3ead7")); px(x + 1, y - 3, hex("ffffff"))
    else box(x, y - 10, 5, 10, hex(c), INK); rect(x + 1, y - 12, 3, 2, hex("c8483c")); rect(x + 1, y - 6, 3, 2, hex("f3ead7")) end
  end
  local function bag(x, y, c, l)
    for j = 0, 9 do local half = j < 3 and 2 + j or 6 - (j > 7 and 1 or 0); rect(x + 6 - half, y - 10 + j, half * 2, 1, hex(c)); px(x + 6 - half, y - 10 + j, INK); px(x + 5 + half, y - 10 + j, INK) end
    line(x + 1, y - 1, x + 10, y - 1, INK); rect(x + 4, y - 13, 2, 3, hex(c)); rect(x + 7, y - 12, 2, 2, hex(c)); line(x + 3, y - 6, x + 5, y - 4, hex(l))
  end
  local function cardboard(x, y, w, h, flap)
    box(x, y - h, w, h, hex("b98a5c"), INK); rect(x + 1, y - h + 1, w - 2, 2, hex("d4a878")); line(x + w // 2, y - h + 1, x + w // 2, y - 2, hex("8a5f3e"))
    if flap then line(x, y - h, x - 4, y - h - 4, INK); line(x + 1, y - h, x - 3, y - h - 4, hex("c99a6a")); line(x + w - 1, y - h, x + w + 3, y - h - 3, INK) end
    text(x + 3, y - h + 5, "MIE", hex("8a3f3a"))
  end
  local function paper(x, y, c) rect(x, y - 2, 4, 2, hex(c)); px(x + 1, y - 3, hex(c)); px(x + 3, y - 3, hex("ffffff")) end

  local function scraps()
    bottle(2, 192, "8fd0e8", true); paper(16, 192, "f3ead7"); paper(23, 191, "e0a83c"); bottle(30, 192, "8cc58a", false)
    paper(38, 192, "d9746a"); bottle(44, 191, "bfe0ee", true)
  end
  local function pile()
    cardboard(4, 192, 20, 16, true); bag(22, 192, "34333b", "6d6a80"); bag(32, 191, "e8e6dc", "ffffff")
    bottle(46, 192, "8fd0e8", false); bottle(52, 192, "bfe0ee", true); paper(1, 192, "e0a83c"); paper(26, 182, "c8483c")
  end
  local function boxes()
    cardboard(2, 192, 24, 10, false); cardboard(8, 182, 16, 10, true); bottle(30, 192, "8cc58a", true); paper(42, 192, "f3ead7")
  end
  local function bin(x, y, c, l, label)
    box(x, y - 20, 16, 20, hex(c), INK); rect(x + 2, y - 18, 2, 16, hex(l)); box(x - 2, y - 24, 20, 5, hex(c), INK); rect(x + 6, y - 26, 4, 2, INK)
    text(x + 5, y - 12, label, hex("fff0c4"))
  end
  local function bin_full()
    bin(6, 192, "4f7a4a", "7cab6e", "A"); bag(1, 169, "e8e6dc", "ffffff"); bottle(20, 168, "8fd0e8", false); paper(15, 167, "e0a83c")
    paper(26, 192, "f3ead7")
  end
  local function bin_down()
    box(14, 178, 22, 14, hex("c8a23c"), INK); rect(16, 180, 18, 2, hex("f2d06a")); box(36, 176, 5, 18, hex("c8a23c"), INK)
    disc(13, 185, 6, INK); disc(13, 185, 4, hex("34333b"))
    bag(0, 192, "34333b", "6d6a80"); bottle(2, 182, "bfe0ee", true); paper(10, 192, "d9746a"); paper(44, 192, "f3ead7"); bottle(48, 192, "8cc58a", true)
  end
  local function sign()
    for _, x in ipairs({ 5, 58 }) do rect(x, 148, 3, 44, INK); rect(x + 1, 148, 1, 44, hex("a9764c")) end
    box(1, 140, 64, 26, hex("f3ead7"), INK); rect(2, 141, 62, 8, hex("b5443c"))
    text(17, 142, "DILARANG", hex("fff0c4")); text(9, 152, "BUANG SAMPAH", INK); text(21, 159, "DI SINI", INK)
  end

  local LEAF, LEAF_D, LEAF_L = hex("4f8a46"), hex("2f5a34"), hex("7cb85a")
  local function banana(cx, tall, seed)
    local crown = 192 - tall
    for y = crown + 8, 191 do
      local half = 2 + (y - crown) // 34
      rect(cx - half, y, half * 2 + 1, 1, hex((y + seed) % 9 == 0 and "6a7a3a" or "8a9a52")); px(cx - half, y, INK); px(cx + half, y, INK); px(cx - 1, y, hex("a8b86a"))
    end
    -- Broad torn leaves on long ribs.
    for i, leaf in ipairs({ { -34, -6 }, { -26, -30 }, { -6, -40 }, { 18, -34 }, { 33, -10 }, { 24, 12 }, { -22, 14 } }) do
      local ex, ey = cx + leaf[1], crown + leaf[2] + (seed * i) % 5
      for t = 0, 40 do
        local u = t / 40
        local x = math.floor(cx + (ex - cx) * u + 0.5)
        local y = math.floor(crown + 6 + (ey - crown - 6) * u - math.sin(u * 3.14) * 10 + 0.5)
        local half = math.floor(math.sin(math.min(1, u * 0.9 + 0.1) * 3.14) * 8)
        for d = -half, half do
          if (t + seed + i * 3) % 11 ~= 0 or math.abs(d) < 3 then
            px(x, y + d, d < 0 and LEAF_L or (d > half - 2 and LEAF_D or LEAF))
          end
        end
        px(x, y, hex("a8c86a")); px(x, y + half + 1, INK)
      end
    end
    -- A hand of bananas and the purple heart below it.
    line(cx + 2, crown + 4, cx + 10, crown + 20, hex("6a7a3a"))
    for row = 0, 2 do for q = 0, 3 do box(cx + 4 + q * 3 + row, crown + 8 + row * 5 + q % 2, 3, 6, hex("c8c04a"), INK) end end
    for j = 0, 7 do local half = math.floor(math.sin((j + 1) / 9 * 3.14) * 3); rect(cx + 11 - half, crown + 24 + j, half * 2 + 1, 1, hex("8a3a5a")) end
  end
  local function banana_a() banana(34, 92, 1); banana(52, 58, 4) end
  local function banana_b() banana(30, 74, 7) end

  local function weeds()
    for i = 0, 13 do
      local x, h = 2 + i * 3, 4 + (i * 7) % 8
      line(x, 191, x - 2 + i % 5, 191 - h, i % 2 == 0 and hex("5c9452") or hex("3f7048"))
      line(x + 1, 191, x + 1, 192 - h // 2, hex("2f5a34"))
    end
    px(10, 183, hex("f3ead7")); px(28, 181, hex("f2d06a"))
  end
  local function cage()
    line(10, 128, 10, 134, INK)
    for j = 0, 4 do rect(10 - j - 2, 134 + j, j * 2 + 5, 1, hex("c99a6a")) end
    for x = 4, 16, 3 do line(x, 139, x, 154, hex("a9764c")) end
    rect(3, 154, 15, 2, hex("6b4630")); rect(3, 139, 15, 1, INK); box(7, 147, 6, 5, hex("f2d06a"), INK); px(13, 148, hex("e0702c"))
  end
  local function chairs()
    for _, x in ipairs({ 2, 24 }) do
      local c = x == 2 and hex("b5483c") or hex("3f6f9a")
      box(x, 172, 3, 9, c, INK); box(x, 180, 15, 4, c, INK); line(x + 1, 184, x - 1, 191, INK); line(x + 13, 184, x + 15, 191, INK); line(x + 4, 184, x + 4, 189, INK)
    end
  end
  local function water()
    box(3, 172, 16, 20, hex("3f6f78"), INK); rect(4, 176, 14, 1, hex("5a8e94")); rect(4, 186, 14, 1, hex("5a8e94"))
    line(1, 176, 4, 170, INK); line(18, 170, 22, 166, INK); rect(5, 172, 12, 2, hex("bfe0ee"))
    box(24, 176, 11, 16, hex("4f8a56"), INK); rect(27, 172, 5, 4, INK); rect(28, 173, 3, 2, hex("8b8f9a"))
  end

  local x, slices, list = 0, {}, {
    { "sampah_a", 56, scraps }, { "sampah_b", 60, pile }, { "kardus", 48, boxes }, { "tong_penuh", 32, bin_full },
    { "tong_rebah", 62, bin_down }, { "papan_sampah", 66, sign }, { "pisang_a", 92, banana_a }, { "pisang_b", 72, banana_b },
    { "rumput", 44, weeds }, { "sangkar", 22, cage }, { "kursi", 42, chairs }, { "ember", 38, water },
  }
  for _, e in ipairs(list) do slices[#slices + 1] = { e[1], x, e[2], 144 }; x = x + e[2] + 2 end
  k.save("desa_sampah", x, 144, { { "sampah", function()
    for i, e in ipairs(list) do k.at(slices[i][2], -48); e[3]() end
    k.at(0, 0)
  end } }, slices)
end

dofile(app.fs.joinPath(DIR, "../../station_arunika/source/build_city.lua"))
