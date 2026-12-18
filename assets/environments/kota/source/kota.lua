-- The centre of Arunika after rain, by night: skyline layers, the street's buildings, the
-- alley and street furniture. The minimarket is in indomaret.lua, the brushes in kit.lua.
local INK = "15122a"
local PINK, CYAN, GOLD, LIME, VIOLET, EMBER = "ff5fa2", "58dcf8", "ffce54", "9be870", "b884ff", "ff8648"
local NEON = { PINK, CYAN, GOLD, LIME, VIOLET, EMBER }
local ROOM = { "f6e0ac", "f2cc88", "e8ae6c", "cf8a58", "8a5048" }

return function(T, piece)
  local mix, rnd, pick = T.mix, T.rnd, T.pick
  local daun = dofile(ENV .. "/shared/source/daun.lua")

  ---------------------------------------------------------------- sky and skyline
  piece("langit", 512, 240, function(K)
    local ramp = { "070a22", "0b1030", "111a42", "1a2656", "283468", "3c4078", "584a84", "7a5688" }
    for y = 0, 239 do for x = 0, 511 do
      K.px(x, y, ramp[math.min(8, math.floor(math.min(1, y / 190) ^ 1.5 * 7 + T.bayer(x, y)) + 1)])
    end end
    for _ = 1, 130 do K.px(rnd(512), rnd(120), pick({ "ffffff", "aab4e0", "6a78b8", "6a78b8" })) end
    for _ = 1, 9 do local x, y = rnd(500) + 5, rnd(90) + 5; K.px(x, y, "ffffff"); for _, d in ipairs({ { 1, 0 }, { -1, 0 }, { 0, 1 }, { 0, -1 } }) do K.px(x + d[1], y + d[2], "5a6ab0") end end
    for r = 40, 18, -2 do K.oval(392, 40, r, r, "b8c8ff", nil, 0.03) end
    K.oval(392, 40, 15, 15, "f4f2e6"); K.oval(395, 43, 12, 12, "e2e0dc"); K.oval(390, 38, 12.5, 12.5, "f4f2e6")
    for _, c in ipairs({ { 386, 34, 4, 3 }, { 397, 45, 3, 3 }, { 388, 47, 2.4, 2 }, { 398, 35, 2, 2 }, { 381, 42, 1.6, 2 } }) do K.oval(c[1], c[2], c[3], c[4], "cbcbd6"); K.oval(c[1] + 0.6, c[2] + 0.6, c[3] - 0.9, c[4] - 0.9, "dad9dc") end
    -- Clouds: a flat foot, a heaped top with the moon on it.
    for _, b in ipairs({ { 70, 62, 46 }, { 210, 38, 34 }, { 300, 84, 58 }, { 452, 74, 44 }, { 150, 104, 40 } }) do
      local lobes = {}
      for k = -3, 3 do lobes[#lobes + 1] = { b[1] + k * b[3] / 4, b[2] - (3 - math.abs(k)) * 2 - rnd(3), b[3] / 4.4, 5 + (3 - math.abs(k)) * 1.4 } end
      for pass, c in ipairs({ { "8a94cc", 0, -1 }, { "4a5490", 0, 0 }, { "343c74", 1, 2 } }) do
        for _, l in ipairs(lobes) do for y = -12, 3 do for x = -20, 20 do
          local yy = l[2] + y
          if yy <= b[2] + 1 and ((x / l[3]) ^ 2 + (y / l[4]) ^ 2) < (pass == 3 and 0.62 or 1) and (pass ~= 1 or x > -l[3] * 0.4) then K.px(math.floor(l[1] + x + c[2]), math.floor(yy + c[3]), c[1]) end
        end end end
      end
      for k = -b[3], b[3] do if rnd(4) > 0 then K.px(b[1] + k, b[2] + 2, "343c74") end end
    end
  end)

  piece("jauh", 512, 240, function(K)
    local x, n = 0, 0
    while x < 512 do
      n = n + 1
      local w = math.min(512 - x, 26 + rnd(34)); if 512 - x - w < 20 then w = 512 - x end
      local top = 34 + rnd(92)
      local body, lit, dark = pick({ "222a5c", "28305f", "1f2856" }), "3c4a8a", "161c44"
      local steps = n % 3
      for s = 0, steps do
        local i, t = s * 5, top - s * 9
        K.rect(x + i, t, w - i * 2, 200 - t, body); K.rect(x + i, t, 2, 200 - t, lit); K.rect(x + w - i - math.max(3, w // 5), t, math.max(3, w // 5), 200 - t, dark); K.rect(x + i, t, w - i * 2, 1, "6474b8")
      end
      local crown = top - steps * 9
      if n % 4 == 1 then K.rect(x + w // 2, crown - 18, 1, 18, "4a5898"); K.rect(x + w // 2 - 2, crown - 8, 5, 1, "4a5898"); K.rect(x + w // 2 - 1, crown - 20, 3, 3, "ff5a68"); K.nyala(x + w // 2 - 1, crown - 20, 3, 3)
      elseif n % 4 == 2 then local c = pick(NEON); K.rect(x + steps * 5 + 2, crown + 2, w - steps * 10 - 4, 2, c); K.nyala(x + steps * 5 + 2, crown + 2, w - steps * 10 - 4, 2); K.rect(x + steps * 5 + 2, crown + 4, w - steps * 10 - 4, 2, mix(c, body, 0.65))
      elseif n % 4 == 3 then K.oval(x + w // 2, crown, w // 4, 7, lit); K.rect(x + w // 4, crown, w // 2 + 1, 8, body) end
      -- Windows by floors: whole floors lit or dark, as offices are.
      local style, colour = n % 3, pick({ "ffd890", "ffc070", "a8dcff", "ffe6b0" })
      for y = top + 8, 186, style == 1 and 5 or 6 do
        local busy = rnd(4)
        for wx = x + 4, x + w - 5, style == 2 and 4 or 5 do
          local on = rnd(6) < busy
          local ww = style == 1 and 3 or 2
          K.rect(wx, y, ww, style == 2 and 3 or 2, on and (rnd(6) == 0 and "e0a0f0" or colour) or "18204a")
          if on and rnd(3) > 0 then K.nyala(wx, y, ww, 3) end
        end
      end
      x = x + w
    end
    for y = 110, 199 do for i = 0, 511 do if T.bayer(i, y) < (y - 110) / 110 then K.px(i, y, "584a84", 0.5) end end end
  end)

  piece("tengah", 512, 240, function(K)
    local x, n = 0, 0
    local words = { "HOTEL", "KARAOKE", "SATE", "BANK", "SOTO", "APOTEK", "PLAZA" }
    for _, w in ipairs({ 74, 62, 88, 66, 82, 70, 70 }) do
      n = n + 1
      local top = ({ 88, 118, 72, 108, 84, 122, 98 })[n]
      local wall = ({ "3a3564", "2e3a68", "443560", "34406c", "3c3260", "30406a", "423a66" })[n]
      T.plester(K, x, top, w, 200 - top, wall, 4)
      K.rect(x, top, w, 1, INK); K.rect(x, top + 1, w, 2, mix(wall, "ffffff", 0.28)); K.rect(x, top + 3, w, 1, mix(wall, INK, 0.5)); K.rect(x, top, 1, 200 - top, INK); K.rect(x + w - 6, top + 4, 6, 196 - top, mix(wall, INK, 0.3))
      -- Roofs: tanks, dishes, stair heads, masts.
      if n % 3 == 0 then K.rect(x + 10, top - 14, 18, 14, INK); K.rect(x + 11, top - 13, 16, 13, "4a4678"); K.rect(x + 11, top - 13, 16, 1, "7a78ac"); K.rect(x + 15, top - 9, 6, 9, "221f40")
      elseif n % 3 == 1 then for _, l in ipairs({ 12, 22 }) do K.rect(x + l, top - 5, 1, 5, INK) end; K.rect(x + 10, top - 16, 15, 12, INK); K.rect(x + 11, top - 15, 13, 10, "c0743c"); K.rect(x + 11, top - 15, 3, 10, "e89c58"); K.rect(x + 21, top - 15, 3, 10, "8a4c34"); K.rect(x + 12, top - 17, 11, 2, "a4603a"); K.rect(x + 11, top - 10, 13, 1, "8a4c34")
      else K.rect(x + w - 18, top - 10, 1, 10, "6a6c9c"); K.oval(x + w - 20, top - 11, 5, 4, "8a8cb8"); K.oval(x + w - 19, top - 10, 3.5, 2.8, "4a4c7c") end
      K.rect(x + w // 2, top - 22, 1, 22, "2c2c54"); K.rect(x + w // 2 - 4, top - 18, 9, 1, "2c2c54"); K.rect(x + w // 2 - 3, top - 14, 7, 1, "2c2c54")
      local step = ({ 14, 12, 16 })[n % 3 + 1]
      for y = top + 24, 184, n % 2 == 0 and 17 or 15 do
        if n % 2 == 1 then K.rect(x + 3, y + 11, w - 10, 1, mix(wall, INK, 0.4)) end
        for wx = x + 6, x + w - 18, step do
          local on = rnd(5) < 2
          T.jendela(K, wx, y, 9, 10, mix(wall, "ffffff", 0.2), on and pick({ "ffd88a", "f8b868", "ffe4ac", "9cd0f0" }) or nil, rnd(2) == 0 and "c06a5a" or nil)
        end
      end
      T.neon(K, x + w // 2, top + 10, words[n], NEON[n % #NEON + 1])
      x = x + w
    end
    for y = 150, 199 do for i = 0, 511 do if T.bayer(i, y) < (y - 150) / 120 then K.px(i, y, "584a84", 0.45) end end end
  end)

  ---------------------------------------------------------------- shops
  -- A lit room seen through a shop's open front, with what that shop is for.
  local function toko(K, x, y, w, h, kind)
    K.rect(x - 1, y - 1, w + 2, h + 1, INK)
    for j = 0, h - 1 do for i = 0, w - 1 do
      local v = 1 + j / h * 1.5 + math.abs(i - w / 2) / w * 1.4
      K.px(x + i, y + j, ROOM[math.max(1, math.min(5, math.floor(v + T.bayer(x + i, y + j))))])
    end end
    K.rect(x, y + h - 6, w, 6, ROOM[4]); K.rect(x, y + h - 6, w, 1, ROOM[5]); for i = 3, w - 3, 8 do K.line(x + i, y + h - 5, x + i + (i - w // 2) // 8, y + h - 1, ROOM[5]) end
    for i = 8, w - 8, 16 do K.rect(x + i - 3, y + 1, 7, 1, "ffffff"); K.rect(x + i - 2, y + 2, 5, 1, "fff6d8") end
    K.nyala(x, y, w, h)
    local foot = y + h - 4
    if kind == "komputer" then
      for k = 0, 2 do
        local a = x + 3 + k * ((w - 4) // 3)
        K.rect(a, foot - 13, 15, 2, "8a5a40"); K.rect(a, foot - 13, 15, 1, "c08a58"); K.rect(a + 1, foot - 11, 1, 11, "5a3430"); K.rect(a + 13, foot - 11, 1, 11, "5a3430")
        K.rect(a + 2, foot - 23, 11, 9, INK); K.rect(a + 3, foot - 22, 9, 7, ({ "58b8e8", "78d8a0", "7a8cf0" })[k + 1]); K.rect(a + 4, foot - 21, 5, 1, "ffffff"); K.rect(a + 4, foot - 19, 7, 1, "d0ecff"); K.rect(a + 6, foot - 14, 3, 1, INK)
        if k ~= 1 then T.orang(K, a + 7, foot, 24, "8ad0f8", k == 2) end
      end
      K.rect(x + w // 2 - 8, y + 7, 17, 8, "c8383c"); K.rect(x + w // 2 - 7, y + 8, 15, 6, "f6ead0"); K.rect(x + w // 2 - 5, y + 10, 11, 1, "c8383c"); K.rect(x + w // 2 - 5, y + 12, 7, 1, "7a6a68")
    elseif kind == "bakso" then
      K.rect(x + 2, y + 6, w - 4, 8, "f6ead0"); for i = 0, (w - 8) // 10 do K.oval(x + 8 + i * 10, y + 10, 2.4, 2.4, i % 2 == 0 and "c8383c" or "5a9a5a") end
      K.rect(x + 3, foot - 17, 22, 17, "8a3c34"); K.rect(x + 3, foot - 17, 22, 2, "c86a4c"); K.rect(x + 5, foot - 12, 18, 3, "f0c060"); K.rect(x + 4, foot - 28, 20, 11, "bfe0e8"); K.rect(x + 4, foot - 28, 1, 11, "8a3c34"); K.rect(x + 23, foot - 28, 1, 11, "8a3c34"); K.rect(x + 2, foot - 30, 24, 2, "8a3c34")
      for i = 0, 4 do K.oval(x + 7 + i * 3.4, foot - 20, 1.6, 1.6, "8a5a48") end; K.oval(x + 14, foot - 18, 5, 2, "c8ccdc")
      for j = 0, 9 do K.px(x + 13 + (j // 2) % 3, foot - 31 - j, "ffffff", 0.6); K.px(x + 17 - (j // 3) % 2, foot - 33 - j, "ffffff", 0.4) end
      T.orang(K, x + 36, foot, 28, "f8c080")
      K.rect(x + 44, foot - 12, w - 46, 2, "3c6a98"); K.rect(x + 44, foot - 12, w - 46, 1, "7aa8d0"); K.rect(x + 47, foot - 10, 1, 10, INK); K.rect(x + w - 6, foot - 10, 1, 10, INK); K.oval(x + 51, foot - 14, 3, 1.6, "f4f0ea"); K.rect(x + w - 10, foot - 17, 2, 5, "c8383c")
      T.orang(K, x + w - 8, foot, 24, "f8c080", true)
    elseif kind == "baju" then
      K.rect(x + 3, y + 8, w - 6, 1, "5a5470")
      for i = 0, (w - 12) // 9 do
        local c = ({ "2f4058", "c8443c", "e8e0d0", "3c7a68", "d8a038", "6a4a80" })[i % 6 + 1]
        local a = x + 4 + i * 9
        K.rect(a, y + 10, 8, 3, c); K.rect(a + 1, y + 13, 6, 9, c); K.rect(a + 1, y + 10, 1, 11, mix(c, "ffffff", 0.3)); K.rect(a + 6, y + 13, 1, 9, mix(c, INK, 0.35)); K.rect(a + 3, y + 10, 2, 1, "f4d8a8"); K.rect(a + 3, y + 15, 2, 3, i % 2 == 0 and "ffce54" or "f4f0ea"); K.px(a + 4, y + 9, "5a5470")
      end
      K.rect(x + 4, foot - 10, 20, 10, "8a5a40"); K.rect(x + 4, foot - 10, 20, 2, "c08a58"); for i = 0, 3 do K.rect(x + 5 + i * 5, foot - 14, 4, 4, ({ "c8443c", "3c7a68", "d8a038", "2f4058" })[i + 1]); K.rect(x + 5 + i * 5, foot - 14, 4, 1, "f0e8d8") end
      T.orang(K, x + w - 12, foot, 27, "f8c080")
    elseif kind == "kain" then
      for i = 0, (w - 6) // 11 do
        local c = ({ "8a4a2c", "2a4a7c", "a83a40", "d0a040", "3a6a54" })[i % 5 + 1]
        local a = x + 3 + i * 11
        K.rect(a, y + 5, 10, 24, c); K.rect(a, y + 5, 1, 24, mix(c, "ffffff", 0.35)); K.rect(a + 9, y + 5, 1, 24, mix(c, INK, 0.35))
        for r = 0, 5 do local yy = y + 8 + r * 4; if i % 2 == 0 then K.px(a + 2 + r % 2 * 3, yy, "f4dca0"); K.px(a + 3 + r % 2 * 3, yy - 1, "f4dca0"); K.px(a + 4 + r % 2 * 3, yy, "f4dca0"); K.px(a + 3 + r % 2 * 3, yy + 1, "f4dca0") else K.line(a + 2, yy + 1, a + 7, yy - 1, "e8ecf4") end end
        K.rect(a, y + 27, 10, 2, "f4dca0")
      end
      K.rect(x + 4, foot - 11, w - 8, 11, "8a5a40"); K.rect(x + 4, foot - 11, w - 8, 2, "c08a58"); for i = 0, (w - 14) // 7 do K.rect(x + 6 + i * 7, foot - 14, 6, 3, ({ "a83a40", "2a4a7c", "d0a040" })[i % 3 + 1]); K.rect(x + 6 + i * 7, foot - 14, 6, 1, "f4dca0") end
    elseif kind == "salon" then
      for k = 0, 2 do
        local a = x + 4 + k * ((w - 6) // 3)
        K.rect(a, y + 8, 14, 18, "c07088"); K.rect(a + 1, y + 9, 12, 16, "bfe0ee"); K.line(a + 3, y + 20, a + 10, y + 11, "ffffff"); for b = 0, 3 do K.px(a + b * 4 + 1, y + 7, "ffffff") end
        K.rect(a, foot - 12, 14, 2, "f4f0ea"); K.rect(a + 2, foot - 15, 2, 3, "c8443c"); K.rect(a + 6, foot - 16, 2, 4, "58b8c8"); K.rect(a + 10, foot - 14, 2, 2, "ffce54")
        K.rect(a + 3, foot - 8, 9, 5, "8a3450"); K.rect(a + 3, foot - 8, 9, 1, "d06a88"); K.rect(a + 7, foot - 3, 2, 3, "8a8ca8")
      end
      T.orang(K, x + w // 2 + 1, foot, 27, "ffb8c8", true)
    else -- martabak
      K.rect(x + 2, y + 5, w - 4, 10, "f0b838"); K.rect(x + 2, y + 5, w - 4, 1, "ffe694"); T.mini(K, x + w - 26, y + 7, "Manis", "a83028")
      K.rect(x + 4, foot - 16, w - 8, 16, "3c6a98"); K.rect(x + 4, foot - 16, w - 8, 3, "c8ccdc"); K.rect(x + 4, foot - 9, w - 8, 3, "f0b838")
      for k = 0, 2 do K.oval(x + 13 + k * 13, foot - 17, 5, 2, "2a2638"); K.oval(x + 13 + k * 13, foot - 18, 4, 1.4, "f0b050"); K.px(x + 12 + k * 13, foot - 18, "8a4a28") end
      for k = 0, 5 do K.rect(x + 48 + k * 2 % 8, foot - 22 - k // 4 * 4, 7, 4, "f4f0ea"); K.rect(x + 48 + k * 2 % 8, foot - 19 - k // 4 * 4, 7, 1, "c8383c") end
      T.orang(K, x + 25, foot - 14, 22, "f8c080")
      for j = 0, 8 do K.px(x + 38 + (j // 2) % 3, foot - 21 - j, "ffffff", 0.5) end
    end
    -- Light spilling over the threshold.
    K.rect(x, y + h - 1, w, 1, "fff2c8")
  end

  ---------------------------------------------------------------- shop fronts, built like Janji Jawa
  local CREAM, CREAM_LIT, CREAM_LOW, CREAM_DEEP = "efe2d2", "fbf3e6", "d8c5b4", "a9948e"
  -- Raised letters: a deep shadow, a coloured plate round them, white faces.
  local function timbul(K, cx, y, text, c, s)
    s = s or 1
    local lw = T.huruf.lebar(text)
    local t = T.canvas(lw, 7); T.huruf.tulis(t, 0, 0, text, "ffffff")
    local x = cx - lw * s // 2
    local function each(f) for j = 0, 6 do for i = 0, lw - 1 do if t.get(i, j) then f(x + i * s, y + j * s, j) end end end end
    local r = s + 1
    each(function(a, b) K.rect(a - r + 1, b - r + 2, s + r * 2 - 1, s + r * 2 - 1, mix(c, INK, 0.62)) end)
    each(function(a, b) K.rect(a - r, b - r, s + r * 2, s + r * 2, c); K.nyala(a - r, b - r, s + r * 2, s + r * 2) end)
    each(function(a, b, j) K.rect(a, b, s, s, j > 5 and "f4e8b0" or "ffffff") end)
  end
  local function pilar(K, x, w, top, foot)
    K.rect(x, top, w, foot - top, "f2e8dc"); K.rect(x, top, 1, foot - top, INK); K.rect(x + w - 1, top, 1, foot - top, INK)
    K.rect(x + 1, top, 1, foot - top, "ffffff"); K.rect(x + w - 3, top, 2, foot - top, CREAM_LOW)
    K.rect(x, top, w, 4, CREAM_DEEP); K.rect(x, top, w, 1, CREAM_LIT)
    K.rect(x, foot - 5, w, 5, "b8a296"); K.rect(x, foot - 5, w, 1, CREAM_LIT)
  end
  local function soffit(K, x, y, w)
    K.rect(x, y, w, 5, "6a5560"); K.rect(x, y, w, 1, "3d3040"); K.rect(x, y + 4, w, 1, "8d7474")
    for a = x + 12, x + w - 8, 19 do K.rect(a - 1, y + 3, 4, 1, "fff3c4"); K.nyala(a - 1, y + 3, 4, 1) end
  end
  local function kaca(K, x, y, w, h)
    for j = 0, h - 1 do for i = 0, w - 1 do
      local d = (x + i + j * 0.7) % 47
      if d < 9 then K.px(x + i, y + j, "cfe2ee", 0.17) elseif d > 12 and d < 15 then K.px(x + i, y + j, "cfe2ee", 0.22) end
    end end
    K.rect(x, y, w, 1, "3a3038"); K.rect(x, y, 1, h, "3a3038"); K.rect(x + w - 1, y, 1, h, "3a3038"); K.rect(x, y + h - 1, w, 1, "3a3038")
  end
  local function undakan(K, x, y, w)
    K.rect(x, y, w, 12, "8d7f86"); K.rect(x, y, w, 3, "c4b4aa"); K.rect(x, y, w, 1, "efe4d8"); K.rect(x, y + 3, w, 1, "6a5c68")
    for i = x + 5, x + w - 2, 14 do K.rect(i, y + 4, 1, 4, "6f626c"); K.rect(i + 1, y + 5, 8, 1, "a3959a") end
    for i = 0, w - 1 do local k = (x + i) % 22; K.rect(x + i, y + 8, 1, 4, k >= 20 and "4a4250" or (((x + i) // 22) % 2 == 0 and "d8d0c8" or "5d5560")) end
    K.rect(x, y + 11, w, 1, INK)
  end
  local function potputih(K, cx, base, D)
    for y = base - 10, base do
      local half = math.floor(5 - (y - base + 10) / 10 * 1.6 + 0.5)
      for i = -half, half do K.px(cx + i, y, i < -half + 2 and "ffffff" or i > half - 2 and "b8aab0" or "e8e0de") end
      K.px(cx - half - 1, y, "5d5560"); K.px(cx + half + 1, y, "5d5560")
    end
    D.gumpal(cx, base - 17, 8, 9, 0)
    for k, p in ipairs({ { -4, -19 }, { 3, -22 }, { 5, -14 }, { -1, -13 } }) do K.px(cx + p[1], base + p[2], k % 2 == 0 and "ff9ab0" or "fff0d0"); K.px(cx + p[1] + 1, base + p[2], k % 2 == 0 and "e8607c" or "ffce54") end
  end
  local function muka(K, x, w, name, c, kind)
    local D = daun(K, rnd)
    K.rect(x, 105, w, 24, INK); K.rect(x + 1, 106, w - 2, 22, CREAM)
    K.rect(x + 1, 106, w - 2, 3, CREAM_LIT); K.rect(x + 1, 109, w - 2, 1, CREAM_LOW); K.rect(x + 1, 125, w - 2, 3, CREAM_LOW); K.rect(x + 1, 124, w - 2, 1, CREAM_LIT)
    for i = 0, 3 do local sx = x + 5 + i * (w - 10) // 3; for j = 110, 113 + (sx * 7) % 9 do if (sx + j) % 2 == 0 then K.px(sx, j, CREAM_LOW) end end end
    timbul(K, x + w // 2, 113, name, c, 1)
    soffit(K, x, 129, w)
    toko(K, x + 9, 135, w - 18, 37, kind)
    for p = 0, 1 do
      local lx = x + 9 + (w - 18) * (p * 2 + 1) // 4
      K.rect(lx, 135, 1, 3, INK); K.rect(lx - 3, 138, 7, 2, "2f2a36"); K.rect(lx - 2, 140, 5, 1, "fff3c4")
    end
    kaca(K, x + 8, 134, w - 16, 39)
    pilar(K, x, 9, 129, 172); pilar(K, x + w - 9, 9, 129, 172)
    undakan(K, x, 172, w)
    potputih(K, x + 8, 177, D)
  end

  local function ruko(name, units)
    piece(name, 232, 184, function(K)
      local x = 0
      for n, u in ipairs(units) do
        local w, top, wall = u.w, u.top, u.wall
        local trim, deep = mix(wall, "ffffff", 0.32), mix(wall, INK, 0.45)
        if u.bata then T.bata(K, x, top, w, 184 - top, u.bata) else T.plester(K, x, top, w, 184 - top, wall, 6) end
        -- roof line
        if u.roof == "genteng" then
          T.genteng(K, x - 1, top - 12, w + 2, 14, 0.5); K.rect(x, top + 2, w, 2, deep); K.rect(x + 7, top - 13, w - 14, 1, "e89a68")
        elseif u.roof == "mahkota" then
          for i = 0, w - 1 do local r = math.floor(9 * (1 - ((i - w / 2) / (w / 2)) ^ 2)); K.rect(x + i, top - r - 1, 1, r + 4, wall); K.px(x + i, top - r - 1, trim); K.px(x + i, top - r - 2, INK) end
          K.oval(x + w // 2, top + 1, 4.5, 4.5, trim); K.oval(x + w // 2, top + 1, 3, 3, deep); K.rect(x, top + 8, w, 2, trim); K.rect(x, top + 10, w, 1, deep)
        else
          K.rect(x, top - 2, w, 6, INK); K.rect(x, top - 1, w, 3, trim); K.rect(x, top + 2, w, 2, deep)
          K.rect(x + w - 26, top - 13, 16, 11, INK); K.rect(x + w - 25, top - 12, 14, 10, "c0743c"); K.rect(x + w - 25, top - 12, 3, 10, "e89c58"); K.rect(x + w - 14, top - 12, 3, 10, "8a4c34"); K.rect(x + w - 24, top - 14, 12, 2, "a4603a")
          K.rect(x + 10, top - 20, 1, 18, "6a6c8c"); K.rect(x + 5, top - 18, 11, 1, "6a6c8c"); K.rect(x + 7, top - 14, 7, 1, "6a6c8c")
        end
        K.rect(x, top + 2, 1, 182 - top, INK); K.rect(x + w - 1, top + 2, 1, 182 - top, INK); K.rect(x + 1, top + 6, 1, 170 - top, trim); K.rect(x + w - 3, top + 6, 2, 170 - top, deep)
        -- upper floor: a balcony with doors or two windows with shutters
        local wy = top + 16
        if u.balkon then
          T.jendela(K, x + w // 2 - 14, wy, 28, 34, "d8ccc0", u.lit, "b8584c")
          K.rect(x + 9, wy + 32, w - 18, 3, INK); K.rect(x + 9, wy + 32, w - 18, 2, trim)
          for i = 11, w - 12, 4 do K.rect(x + i, wy + 20, 1, 12, INK); K.px(x + i + 1, wy + 26, "5a5c84") end; K.rect(x + 9, wy + 19, w - 18, 1, "8a8cb0"); K.rect(x + 9, wy + 20, w - 18, 1, INK)
          local D = daun(K, rnd)
          for _, px in ipairs({ 14, w - 18 }) do K.rect(x + px, wy + 27, 8, 5, "a85a3c"); K.rect(x + px, wy + 27, 8, 1, "d88a5c"); D.gumpal(x + px + 4, wy + 24, 6, 5, 0) end
          K.line(x + 10, wy + 8, x + w // 2 - 16, wy + 6, "b8b8cc"); K.rect(x + 12, wy + 8, 5, 6, "d8dce8"); K.rect(x + 12, wy + 8, 1, 6, "ffffff")
        else
          for k, px in ipairs({ 10, w - 30 }) do
            local on = (k == 1) == (n % 2 == 1)
            T.jendela(K, x + px, wy, 20, 28, "c8c0c4", on and u.lit or nil, on and "8a5a90" or nil)
            for _, s in ipairs({ px - 6, px + 20 }) do K.rect(x + s, wy, 6, 28, INK); K.rect(x + s + 1, wy + 1, 4, 26, u.daunan); for j = 3, 24, 3 do K.rect(x + s + 1, wy + j, 4, 1, mix(u.daunan, INK, 0.4)) end; K.rect(x + s + 1, wy + 1, 4, 1, mix(u.daunan, "ffffff", 0.3)) end
          end
        end
        if u.ac then T.ac(K, x + u.ac, wy + 40, 14) end
        -- downpipe, where no shutter is in its way
        if u.balkon then K.rect(x + w - 8, top + 8, 3, 168 - top, "3c3c60"); K.rect(x + w - 8, top + 8, 1, 168 - top, "7a7ca4"); for j = top + 20, 160, 34 do K.rect(x + w - 9, j, 5, 2, "5a5c84") end end
        muka(K, x, w, u.name, u.tenda, u.kind)
        x = x + w
      end
    end)
  end
  ruko("ruko_a", {
    { name = "WARNET", w = 74, top = 24, wall = "5c5488", c = CYAN, kind = "komputer", roof = "datar", tenda = "2c7a98", lit = "a8d4f0", daunan = "4a7a88", ac = 26 },
    { name = "BAKSO", w = 84, top = 40, wall = "8a6a78", c = EMBER, kind = "bakso", roof = "genteng", tenda = "c84438", lit = "ffcf88", balkon = true },
    { name = "DISTRO", w = 74, top = 30, wall = "4a5680", bata = { "2c2440", "5c3c48", "734a50", "855858" }, c = LIME, kind = "baju", roof = "mahkota", tenda = "3c8058", lit = "ffdc9c", daunan = "4c6a54", ac = 12 },
  })
  ruko("ruko_b", {
    { name = "BATIK", w = 76, top = 38, wall = "a08a70", c = GOLD, kind = "kain", roof = "genteng", tenda = "8a4a2c", lit = "ffd48c", balkon = true },
    { name = "SALON", w = 74, top = 24, wall = "8a5a80", c = PINK, kind = "salon", roof = "mahkota", tenda = "c8587c", lit = "ffc8d0", daunan = "7a4a70", ac = 28 },
    { name = "MARTABAK", w = 82, top = 34, wall = "4c6a8a", c = GOLD, kind = "martabak", roof = "datar", tenda = "d89a30", lit = "ffe0a0", daunan = "a87848", ac = 14 },
  })

  ---------------------------------------------------------------- the corner cafe
  piece("kafe_senja", 216, 184, function(K)
    local D = daun(K, rnd)
    T.bata(K, 0, 34, 216, 148, { "2a1c34", "6a3c40", "7e4a48", "935a50" })
    K.rect(0, 28, 216, 8, INK); K.rect(0, 29, 216, 3, "b08a80"); K.rect(0, 32, 216, 3, "6a4a58"); for i = 4, 212, 10 do K.rect(i, 35, 5, 3, "4a3040"); K.rect(i, 35, 5, 1, "8a6468") end
    K.rect(0, 34, 1, 148, INK); K.rect(215, 34, 1, 148, INK)
    -- roof garden behind a rail, with bulbs on strings
    for i = 2, 213, 8 do K.rect(i, 14, 1, 15, "3a3458") end; K.rect(0, 14, 216, 1, "7a749c"); K.rect(0, 21, 216, 1, "3a3458")
    for _, b in ipairs({ { 14, 22, 11, 8 }, { 38, 24, 8, 6 }, { 176, 22, 11, 8 }, { 200, 23, 10, 7 } }) do D.gumpal(b[1], b[2], b[3], b[4], -0.2) end
    T.orang(K, 92, 30, 25, "ffcf88", true); T.orang(K, 120, 30, 26, "ffcf88"); K.rect(101, 20, 10, 2, "b08a60"); K.rect(105, 22, 2, 8, "5a4048")
    for s = 0, 2 do for i = 0, 71 do
      local y = 2 + math.floor(math.sin(i / 71 * 3.14) * 7); K.px(s * 72 + i, y, INK)
      if i % 9 == 4 then K.rect(s * 72 + i, y + 1, 2, 3, "ffd878"); K.px(s * 72 + i, y + 1, "fff8e0"); K.nyala(s * 72 + i, y + 1, 2, 3) end
    end end
    -- upper windows, round headed
    for _, x in ipairs({ 14, 60, 136, 182 }) do
      T.jendela(K, x, 48, 20, 24, "d8c4b0", x ~= 60 and "ffd08a" or nil, "a84a50")
      for i = -1, 20 do local r = math.floor(5 * math.sqrt(math.max(0, 1 - ((i - 9.5) / 11) ^ 2))); K.rect(x + i, 48 - r, 1, r, i < 10 and "d8c4b0" or "b09a94"); K.px(x + i, 47 - r, INK) end
      K.rect(x - 1, 73, 22, 5, "8a4a38"); K.rect(x - 1, 73, 22, 1, "c07a54"); for k = 0, 4 do D.spray(x + 2 + k * 4, 72, 3 + k % 3); K.px(x + 2 + k * 4, 70 + k % 2, k % 2 == 0 and "ff8aa0" or "fff0d0") end
    end
    K.rect(2, 80, 212, 31, INK); K.rect(3, 81, 210, 29, CREAM); K.rect(3, 81, 210, 3, CREAM_LIT); K.rect(3, 84, 210, 1, CREAM_LOW); K.rect(3, 106, 210, 4, CREAM_LOW); K.rect(3, 105, 210, 1, CREAM_LIT)
    for i = 34, 190, 38 do K.rect(i, 85, 1, 20, CREAM_LOW); K.rect(i + 1, 85, 1, 20, CREAM_LIT) end
    timbul(K, 108, 89, "KOPI SENJA", "c8394a", 2)
    -- cup in tube beside the name
    -- front: two wide windows, a door between them
    for _, x in ipairs({ 10, 132 }) do
      local w = 74
      K.rect(x - 2, 118, w + 4, 52, INK); K.rect(x - 1, 119, w + 2, 50, "a87a54"); K.rect(x - 1, 119, w + 2, 1, "dca878")
      for j = 0, 45 do for i = 0, w - 3 do K.px(x + 1 + i, 121 + j, ROOM[math.min(5, math.floor(1.3 + j / 46 * 1.7 + T.bayer(x + i, j)))]) end end
      K.rect(x + 1, 130, w - 2, 1, ROOM[4]); for k = 0, 8 do K.rect(x + 4 + k * 8, 125 + k % 2, 3, 5 - k % 2, ({ "8a4a38", "f4f0ea", "5a8a6a" })[k % 3 + 1]) end
      K.nyala(x + 1, 121, w - 2, 46)
      for p = 0, 2 do local lx = x + 12 + p * 24; K.rect(lx, 121, 1, 10, INK); K.rect(lx - 2, 131, 5, 1, "7a2c38"); K.rect(lx - 4, 132, 9, 2, "c84c50"); K.rect(lx - 3, 134, 7, 1, "fff6d0"); for j = 0, 8 do for i = -3 - j // 2, 3 + j // 2 do if T.bayer(lx + i, j) < 0.35 - j * 0.03 then K.px(lx + i, 135 + j, "fffbe0") end end end end
      for _, t in ipairs({ 18, 54 }) do
        T.orang(K, x + t - 9, 168, 27, "ffcf88", t == 18); T.orang(K, x + t + 9, 168, 26, "ffcf88", t == 54)
        K.rect(x + t - 6, 156, 13, 2, "8a5238"); K.rect(x + t - 6, 156, 13, 1, "d89a68"); K.rect(x + t, 158, 1, 9, "4a2a30"); K.rect(x + t - 4, 153, 3, 3, "f4f0ea"); K.rect(x + t + 2, 153, 3, 3, "f4f0ea"); K.px(x + t - 3, 151, "ffffff"); K.px(x + t + 3, 150, "ffffff")
      end
      K.rect(x + w // 2, 119, 2, 50, "a87a54"); K.rect(x + w // 2 + 1, 119, 1, 50, "5a3a3c")
      for j = 121, 166 do for i = 0, 8 do if i ~= 3 then local gx = x + 10 + i + (166 - j) // 3; K.px(gx, j, "ffffff", 0.14) end end end
    end
    soffit(K, 0, 111, 216)
    K.rect(92, 114, 32, 68, INK); K.rect(93, 115, 30, 67, "5a3a3c"); K.rect(93, 115, 30, 1, "a87a54"); K.rect(96, 118, 24, 44, "ffdf9c"); K.rect(96, 118, 24, 10, "fff2c8"); K.rect(107, 118, 2, 64, "5a3a3c"); K.rect(96, 150, 24, 12, "e0a868"); K.rect(104, 144, 2, 8, "f0d080"); K.nyala(96, 118, 11, 44); K.nyala(109, 118, 11, 44)
    K.rect(99, 132, 8, 6, "7a2c38"); K.rect(100, 134, 6, 1, "f4f0ea")
    K.rect(0, 170, 92, 12, "4a3448"); K.rect(124, 170, 92, 12, "4a3448"); K.rect(0, 170, 92, 1, "8a6a78"); K.rect(124, 170, 92, 1, "8a6a78")
    for _, x in ipairs({ 8, 34, 74, 138, 170, 206 }) do K.rect(x - 7, 173, 14, 10, INK); K.rect(x - 6, 174, 12, 8, "b0623e"); K.rect(x - 6, 174, 12, 1, "e89a68"); K.rect(x + 3, 175, 3, 7, "7a3c34"); D.gumpal(x, 167, 8, 7, 0); if x % 4 == 2 then for k = 0, 4 do K.px(x - 5 + k * 2, 163 + k % 3 * 2, "ff9ab0") end end end
    pilar(K, 0, 9, 116, 172); pilar(K, 84, 9, 116, 172); pilar(K, 123, 9, 116, 172); pilar(K, 207, 9, 116, 172)
    undakan(K, 0, 172, 216)
    for _, x in ipairs({ 18, 76, 140, 198 }) do potputih(K, x, 179, D) end
    -- chalkboard on the pavement
    K.rect(52, 162, 16, 21, INK); K.rect(53, 163, 14, 19, "a87a54"); K.rect(55, 165, 10, 13, "26303c"); K.rect(56, 167, 7, 1, "f4f0ea"); K.rect(56, 170, 8, 1, "ffce54"); K.rect(56, 173, 5, 1, "f4f0ea"); K.rect(56, 175, 7, 1, "ff9ab0")
    for _, x in ipairs({ 91, 125 }) do K.rect(x - 1, 124, 3, 2, INK); K.rect(x - 2, 126, 5, 7, "ffe0a0"); K.rect(x - 1, 127, 3, 4, "fffbe8"); K.nyala(x - 2, 126, 5, 7) end
  end)

  ---------------------------------------------------------------- the picture house
  -- The corner minimarket, pink and mint: a canopy with a round-shouldered crest over lit glass,
  -- and everything such a shop stands outside its door.
  piece("minimarket", 284, 172, function(K)
    local D = daun(K, rnd)
    local O, W, WL, P1, P2, P3 = "1c2050", "e6ecff", "ffffff", "aebcf0", "7486cc", "45539c"
    local MINT, MINTL, PINKL, PINKM, HOT = "6fe8cf", "c8fff0", "ff9fd2", "ffd2ec", "ff3d9b"
    local function duaempat(x, y, c)
      local rows = { "####..#..#", "...#..#..#", "...#..#..#", "####..####", "#........#", "#........#", "####.....#" }
      for j, line in ipairs(rows) do for i = 1, #line do if line:sub(i, i) == "#" then K.px(x + i - 1, y + j - 1, c) end end end
    end
    local function kotak(x, y, w, h, c) K.rect(x, y, w, h, O); K.rect(x + 1, y + 1, w - 2, h - 2, c) end
    local function terang(x, y, w, h, c) K.rect(x, y, w, h, c); K.nyala(x, y, w, h) end

    -- stars over the roof
    for _, s in ipairs({ { 24, 16, 3 }, { 58, 6, 2 }, { 92, 22, 2 }, { 196, 12, 3 }, { 236, 24, 2 }, { 266, 7, 2 }, { 44, 33, 1 }, { 218, 32, 1 } }) do
      local x, y, r = s[1], s[2], s[3]
      terang(x - r, y, r * 2 + 1, 1, PINKM); terang(x, y - r, 1, r * 2 + 1, PINKM); terang(x, y, 1, 1, WL)
    end

    -- walls
    kotak(46, 76, 204, 73, P1)
    K.rect(47, 77, 202, 3, P3); K.rect(47, 80, 202, 1, P2)
    for _, x in ipairs({ 47, 241 }) do K.rect(x, 81, 8, 67, W); K.rect(x, 81, 1, 67, WL); K.rect(x + 6, 81, 2, 67, P1) end
    K.rect(47, 143, 202, 5, P2); K.rect(47, 143, 202, 1, W)

    -- glass, lit pink from inside, with the shelves showing through
    local function kaca(x0, x1, y0, y1)
      kotak(x0 - 1, y0 - 1, x1 - x0 + 3, y1 - y0 + 3, PINKM)
      local ramp = { "fff6fc", "ffe4f4", "ffcdeb", "ffb4e0", "f294d0" }
      for y = y0, y1 do for x = x0, x1 do
        local v = 1 + (y - y0) / (y1 - y0) * 2.6 + math.abs(x - 148) / 120
        K.px(x, y, ramp[math.max(1, math.min(5, math.floor(v + T.bayer(x, y))))])
      end end
      for x = x0 + 8, x1 - 8, 18 do K.rect(x, y0 + 1, 9, 2, WL) end
      for r = 0, 3 do
        local y = y0 + 14 + r * 11
        K.rect(x0 + 3, y + 7, x1 - x0 - 5, 1, "e078ba")
        for x = x0 + 4, x1 - 5, 4 do
          local c = ({ "ff7ab8", "8fe8da", "c79af0", "ffc0a0", "9ab4f8" })[(x // 4 + r * 2) % 5 + 1]
          local h = 4 + (x + r) % 3
          K.rect(x, y + 7 - h, 3, h, c); K.rect(x, y + 7 - h, 3, 1, mix(c, WL, 0.5))
        end
      end
      for y = y0, y1 do for x = x0, x1 do
        local d = (x + y * 0.8) % 61
        if d < 7 or (d > 11 and d < 14) then K.px(x, y, WL, 0.28) end
      end end
      K.nyala(x0, y0, x1 - x0 + 1, y1 - y0 + 1)
    end
    kaca(57, 117, 84, 141)
    kaca(179, 239, 84, 141)
    -- inside: a wall of drink fridges on the left, the till and its clerk on the right
    for k = 0, 1 do
      local x = 58 + k * 14
      kotak(x, 86, 14, 24, "bfe8f4"); K.rect(x + 11, 95, 1, 7, P3)
      for r = 0, 2 do
        K.rect(x + 2, 93 + r * 7, 9, 1, "6a9ab8")
        for i = 0, 2 do local c = ({ "ff5fa8", "6fe8cf", "ffd070", "8ab0ff" })[(i + r + k) % 4 + 1]; K.rect(x + 2 + i * 3, 89 + r * 7, 2, 4, c); K.px(x + 2 + i * 3, 89 + r * 7, WL) end
      end
      K.rect(x + 1, 87, 12, 1, WL)
    end
    T.orang(K, 225, 134, 30, "ff9fd2", true)
    kotak(210, 122, 29, 20, "e886c0"); K.rect(211, 123, 27, 2, PINKM); for x = 215, 235, 5 do K.rect(x, 127, 1, 13, "b85a98") end
    kotak(212, 113, 11, 10, P3); K.rect(214, 115, 7, 4, MINTL)
    K.rect(86, 84, 2, 58, P2); K.rect(208, 84, 2, 58, P2)
    -- paper lanterns strung inside the windows
    for _, x in ipairs({ 92, 110, 189, 203, 231 }) do
      K.rect(x, 84, 1, 4, P3); K.oval(x + 0.5, 91, 3.6, 3.6, O); K.oval(x + 0.5, 91, 2.7, 2.7, "ff6fae"); K.px(x - 1, 90, WL); K.rect(x - 1, 95, 3, 2, "ffd070")
    end

    -- posters stuck to the glass
    local function poster(x, y, w, h, c)
      kotak(x, y, w, h, WL); K.rect(x + 2, y + 2, w - 4, 3, c)
      for j = y + 7, y + h - 3, 3 do K.rect(x + 2, j, w - 4 - (j % 2) * 2, 1, "7486cc") end
      K.nyala(x + 1, y + 1, w - 2, h - 2)
    end
    poster(101, 88, 13, 11, HOT); poster(104, 102, 10, 15, "6fb8f0"); poster(182, 90, 11, 16, HOT); poster(196, 104, 13, 12, "c060e0")

    -- tiles up the corner pillars
    for _, x in ipairs({ 47, 241 }) do for y = 88, 140, 7 do K.rect(x, y, 6, 1, P1); K.px(x + 2 + (y // 7) % 2 * 2, y - 3, P1) end end

    -- the door
    kotak(119, 80, 59, 69, W)
    K.rect(121, 82, 55, 10, P1); K.rect(121, 82, 55, 2, WL); K.rect(141, 86, 15, 3, P3)
    for y = 94, 146 do for x = 123, 173 do
      local v = 1 + (y - 94) / 52 * 2.4 + math.abs(x - 148) / 40
      K.px(x, y, ({ "ffffff", "ffeaf7", "ffd0ec", "ffaede", "f48ccc" })[math.max(1, math.min(5, math.floor(v + T.bayer(x, y))))])
    end end
    for k = 0, 4 do local y = 100 + k * 6; K.rect(126, y, 17 - k, 1, "ee9ed0"); K.rect(154 + k, y, 17 - k, 1, "ee9ed0") end
    for k = 0, 8 do K.rect(148 - 4 - k * 2, 130 + k * 2, 9 + k * 4, 1, "ffc0e4") end
    K.nyala(123, 94, 51, 53)
    for _, x in ipairs({ 122, 147, 149, 174 }) do K.rect(x, 93, 1, 55, P3) end
    K.rect(122, 93, 53, 1, P3); K.rect(143, 116, 2, 9, P2); K.rect(152, 116, 2, 9, P2)
    kotak(123, 101, 23, 11, HOT); T.huruf.tengah(K, 134, 103, "BUKA", WL); K.nyala(124, 102, 21, 9)
    for _, x in ipairs({ 126, 156 }) do K.rect(x, 130, 13, 1, P2); K.rect(x + 2, 133, 9, 1, P2) end
    K.oval(148, 86, 2.2, 2.2, O); terang(147, 85, 3, 3, MINT)

    -- meter boxes and a drainpipe on the right-hand wall
    kotak(242, 86, 9, 14, P2); terang(244, 89, 5, 5, PINKL)
    K.rect(246, 100, 2, 43, O); kotak(243, 112, 8, 9, P3)

    -- canopy: two striped wings and the crest between them
    kotak(22, 44, 252, 36, W)
    K.rect(23, 45, 250, 3, WL); K.rect(23, 74, 250, 5, P1); K.rect(23, 78, 250, 1, P2)
    K.rect(19, 41, 258, 4, O); K.rect(20, 42, 256, 2, W)
    for _, s in ipairs({ { 26, 85 }, { 185, 85 } }) do
      terang(s[1], 51, s[2], 7, MINT); K.rect(s[1], 51, s[2], 2, MINTL)
      terang(s[1], 62, s[2], 8, PINKL); K.rect(s[1], 62, s[2], 2, PINKM)
      K.rect(s[1], 58, s[2], 1, P1); K.rect(s[1], 70, s[2], 1, P1)
    end
    local cx = 148
    for x = -36, 36 do
      local t = math.abs(x) / 36
      local top = math.floor(25 + 16 * t ^ 2.6 + 0.5)
      K.rect(cx + x, top, 1, 78 - top, W); K.px(cx + x, top, O); K.px(cx + x, top + 1, WL); K.px(cx + x, top + 2, P1)
    end
    for x = -30, 30 do
      local top = math.floor(31 + 13 * (math.abs(x) / 30) ^ 2.6 + 0.5)
      terang(cx + x, top, 1, 74 - top, "fffaff"); K.px(cx + x, top, PINKM)
    end
    -- the mark: a pale block and a hot slash
    for j = 0, 25 do
      local lean = (25 - j) * 9 // 25
      terang(cx + 1 + lean, 41 + j, 8, 1, j < 3 and "ff7cbc" or HOT)
      if j < 10 or j > 13 then terang(cx - 14 + lean, 41 + j, 11, 1, j < 10 and "ff8fb0" or "ffa8c4") end
    end
    -- small print on the canopy, rivets, and the lamps under it
    T.huruf.tengah(K, 67, 71, "TOKO SENJA", P3); duaempat(208, 71, P3); T.huruf.tengah(K, 237, 71, "JAM", P3)
    for x = 28, 268, 24 do if math.abs(x - cx) > 40 then K.px(x, 48, P2); K.px(x + 1, 48, WL) end end
    for x = 34, 262, 22 do
      if math.abs(x - cx) > 30 then
        K.rect(x - 2, 80, 7, 2, O); terang(x - 1, 81, 5, 1, WL)
        for j = 0, 3 do K.rect(x - 2 - j, 82 + j, 7 + j * 2, 1, PINKM, 0.55 - j * 0.12) end
      end
    end
    -- on the roof: two air conditioners, a vent and an aerial
    local function ac(x)
      kotak(x, 26, 30, 16, W); K.rect(x + 1, 27, 28, 2, WL); K.rect(x + 25, 29, 4, 12, P1)
      K.oval(x + 10, 34, 6, 6, P3); K.oval(x + 10, 34, 4.6, 4.6, O)
      for k = -4, 4 do K.px(x + 10 + k, 34, P2); K.px(x + 10, 34 + k, P2) end
      for j = 30, 38, 2 do K.rect(x + 19, j, 5, 1, P2) end
    end
    ac(40); ac(194)
    kotak(79, 31, 16, 11, P1); for j = 34, 39, 2 do K.rect(81, j, 12, 1, P3) end
    K.rect(247, 8, 1, 33, O); K.rect(240, 14, 15, 1, O); K.rect(242, 20, 11, 1, O); K.rect(244, 26, 7, 1, O); terang(246, 5, 3, 3, HOT)
    -- a blade sign off the right-hand end
    K.rect(274, 84, 5, 2, O); kotak(264, 84, 16, 40, HOT); K.rect(266, 86, 12, 36, "d0267c")
    for k, l in ipairs({ "B", "U", "K", "A" }) do T.huruf.tengah(K, 272, 79 + k * 9, l, "ffe0f2") end
    K.nyala(265, 85, 14, 38)

    -- pavement, curb, and the shop's light lying on it
    kotak(8, 148, 268, 24, "6f83c8")
    K.rect(9, 149, 266, 1, "a8bcf0")
    for j = 153, 164, 5 do K.rect(9, j, 266, 1, "55669f") end
    for x = 16, 270, 14 do K.line(x, 150, x + (x - 142) // 16, 165, "55669f") end
    for j = 149, 165 do for x = 40, 254 do
      local a = 0.62 - (j - 149) / 30 - math.abs(x - 148) / 260
      if a > T.bayer(x, j) * 0.5 then K.px(x, j, "ffb0e2", math.min(0.6, a)) end
    end end
    K.nyala(114, 149, 68, 9)
    K.rect(9, 166, 266, 2, "c4d4ff"); K.rect(9, 168, 266, 3, "3c4884")
    kotak(134, 150, 29, 6, "c0508c"); for x = 137, 159, 3 do K.rect(x, 152, 1, 2, "7a2c60") end

    -- the low white wall on the left
    kotak(10, 121, 31, 36, W); K.rect(11, 122, 29, 2, WL); K.rect(35, 124, 5, 32, P1); terang(11, 150, 24, 3, PINKM)

    -- two tubs of shrub
    local function pot(x)
      D.gumpal(x + 9, 134, 11, 10, 0)
      kotak(x, 140, 19, 17, "c06aa0"); K.rect(x + 1, 141, 17, 3, "e898c4"); for i = 4, 15, 4 do K.rect(x + i, 145, 1, 10, "8a3c78") end
      for _, p in ipairs({ { 4, 130 }, { 12, 127 }, { 15, 135 }, { 7, 136 } }) do K.px(x + p[1], p[2], PINKL); K.px(x + p[1] + 1, p[2], PINKM) end
    end
    pot(29); pot(50)

    -- rack of magazines and snacks
    kotak(62, 109, 37, 48, "303a7c")
    for r = 0, 4 do
      local y = 112 + r * 9
      for i = 0, 7 do
        local c = ({ "ff5fa8", "6fe8cf", "ffd070", "8ab0ff", "d080f0" })[(i + r * 2) % 5 + 1]
        K.rect(64 + i * 4, y, 3, 6, c); K.rect(64 + i * 4, y, 3, 2, mix(c, WL, 0.5))
      end
      K.rect(63, y + 6, 35, 2, P1); K.rect(63, y + 8, 35, 1, O)
    end

    -- the standing kiosk
    kotak(101, 105, 16, 52, "7fa4e8"); K.rect(102, 106, 3, 50, "b8d4ff")
    kotak(103, 109, 12, 7, PINKM); K.nyala(104, 110, 10, 5)
    terang(104, 119, 10, 26, "bfe0ff"); for j = 123, 141, 6 do K.rect(105, j, 8, 1, "8ab0ea") end

    -- cash machine
    kotak(160, 105, 21, 52, "3c8fa8"); K.rect(161, 106, 3, 50, "6fd0d8")
    terang(163, 109, 15, 7, PINKL)
    kotak(163, 118, 15, 15, O); terang(164, 119, 13, 13, "a8f4e8"); K.rect(166, 122, 9, 2, "3c8fa8"); K.rect(166, 126, 6, 2, "3c8fa8")
    kotak(163, 137, 15, 8, "2c6488"); terang(165, 139, 11, 3, PINKM); K.rect(163, 148, 15, 5, "2c6488")

    -- A-board
    kotak(182, 121, 15, 36, "4f7cb0"); kotak(184, 125, 11, 20, "d8ecff"); K.nyala(185, 126, 9, 18)
    K.oval(189.5, 133, 3, 3, "4f7cb0"); K.rect(186, 139, 7, 1, "4f7cb0"); K.rect(187, 141, 5, 1, "4f7cb0")

    -- drinks machine
    kotak(199, 92, 29, 65, "4fc0b8"); K.rect(200, 93, 3, 63, "9ff0e4")
    kotak(202, 96, 23, 7, PINKM); K.nyala(203, 97, 21, 5)
    kotak(202, 105, 23, 33, "182858"); K.nyala(203, 106, 21, 31)
    for r = 0, 4 do
      for i = 0, 4 do
        local c = ({ "ff5fa8", "6fe8cf", "ffd070", "8ab0ff", "f4f0ff" })[(i + r) % 5 + 1]
        K.rect(204 + i * 4, 108 + r * 6, 3, 4, c); K.px(204 + i * 4, 108 + r * 6, WL)
      end
    end
    kotak(204, 141, 19, 6, "2c6488"); terang(206, 143, 15, 2, PINKL); kotak(204, 149, 19, 6, O)

    -- the mauve stand at the end
    kotak(235, 115, 24, 42, "a86aa8"); K.rect(236, 116, 3, 40, "d898d0"); K.rect(254, 117, 4, 39, "704078")
    kotak(239, 119, 15, 8, "704078"); kotak(239, 131, 15, 12, "c888c0"); K.oval(246.5, 137, 4, 4, "704078"); K.rect(241, 147, 11, 6, "704078")

    -- bollards
    for _, x in ipairs({ 2, 277 }) do
      kotak(x, 119, 5, 49, PINKL); K.rect(x + 1, 120, 1, 47, PINKM); terang(x + 1, 126, 3, 4, "ffe0f2")
    end
  end)

  ---------------------------------------------------------------- the painted wall
  piece("grafiti", 248, 184, function(K)
    local D = daun(K, rnd)
    T.bata(K, 0, 12, 248, 172, { "2c2038", "5a3c48", "6a464c", "7c5452" })
    K.rect(0, 8, 248, 6, INK); K.rect(0, 9, 248, 3, "8a7688"); K.rect(0, 12, 248, 2, "4a3850"); K.rect(0, 14, 1, 170, INK); K.rect(247, 14, 1, 170, INK)
    for _, x in ipairs({ 18, 76, 148, 204 }) do T.jendela(K, x, 24, 24, 30, "a89aa8", (x == 76 or x == 204) and "ffcf88" or nil, "6a7a9c"); for j = 28, 50, 6 do K.rect(x + 1, j, 22, 1, INK) end; for i = 4, 20, 5 do K.rect(x + i, 25, 1, 27, INK) end end
    T.ac(K, 112, 30, 20)
    for _ = 1, 9 do local x, y = 4 + rnd(236), 62 + rnd(110); K.rect(x, y, 9 + rnd(8), 6, "8a6a60"); K.rect(x, y, 8, 1, "a8867a") end
    -- A cloud of colour first, then the word in fat rounded letters.
    for j = 58, 150 do for i = 4, 226 do
      local d = ((i - 115) / 112) ^ 2 + ((j - 104) / 46) ^ 2 + 0.16 * math.sin(i * 0.12) + 0.12 * math.sin(j * 0.31 + i * 0.05)
      if d < 0.8 then K.px(i, j, d < 0.5 and "34307c" or T.bayer(i, j) < (0.8 - d) / 0.3 and "34307c" or "4a5ab0") end
    end end
    for k = 0, 30 do local x, y = 14 + rnd(204), 64 + rnd(74); K.px(x, y, "c8d8ff"); if k % 5 == 0 then K.px(x + 1, y, "ffffff"); K.px(x - 1, y, "8a9af0"); K.px(x, y + 1, "8a9af0"); K.px(x, y - 1, "8a9af0") end end
    local ramps = { { "ff8ab8", "f04a8c", "a82468" }, { "ffc070", "f88a34", "b85024" }, { "fff08a", "f8c430", "c08420" }, { "b8f48c", "5cc860", "2c8050" }, { "a0f0fc", "3cb8e0", "20709c" }, { "a8b8ff", "5c78f0", "3444a8" }, { "dcb0ff", "a060e8", "64349c" } }
    local x = 14
    local cells = {}
    for n = 1, 7 do
      local t = T.canvas(5, 7); T.huruf.tulis(t, 0, 0, ("ARUNIKA"):sub(n, n), "ffffff")
      local w = n == 5 and 3 or 5
      for j = 0, 6 do for i = 0, w - 1 do if t.get(i, j) then cells[#cells + 1] = { x + i * 6, 80 + j * 7 + (n % 2) * 4 + (i - 2) * (n % 3 - 1), n, j } end end end
      x = x + w * 6 + 2
    end
    for k = 5, 0, -1 do for _, c in ipairs(cells) do K.oval(c[1] + k, c[2] + k, 5.4, 5.6, k == 0 and "f6f4ee" or INK) end end
    for _, c in ipairs(cells) do K.oval(c[1], c[2], 4.3, 4.6, INK) end
    for _, c in ipairs(cells) do K.oval(c[1], c[2], 3.5, 3.9, ramps[c[3]][c[4] < 2 and 1 or c[4] < 5 and 2 or 3]) end
    for _, c in ipairs(cells) do if c[4] == 0 then K.rect(c[1] - 2, c[2] - 2, 3, 1, "ffffff") end end
    for _ = 1, 12 do local c = cells[rnd(#cells) + 1]; if c[4] == 6 then for j = 0, 8 + rnd(14) do K.px(c[1], c[2] + 4 + j, ramps[c[3]][2]); if j < 6 then K.px(c[1] + 1, c[2] + 4 + j, ramps[c[3]][3]) end end end end
    -- the line under it, brushed
    T.huruf.tulis(K, 33, 152, "JAGA AKAL", INK); T.huruf.tulis(K, 32, 151, "JAGA AKAL", "fff0cc"); K.line(30, 161, 88, 160, "f04a8c"); K.line(34, 162, 80, 162, "f04a8c")
    -- an eye, open
    K.oval(206, 154, 17, 10, INK); K.oval(206, 154, 15, 8, "fff0cc"); K.oval(206, 154, 7, 7.4, "3cb8e0"); K.oval(206, 154, 5, 5.4, "20709c"); K.oval(206, 154, 2.6, 3, INK); K.rect(203, 150, 2, 2, "ffffff")
    for k = -3, 3 do K.line(206 + k * 4, 143 + math.abs(k), 206 + k * 6, 137 + math.abs(k) * 2, INK) end
    -- pasted bills, torn
    for k, p in ipairs({ { 106, 148, "e8dcc8" }, { 122, 151, "c8d8e0" }, { 138, 147, "f0c8a0" } }) do K.rect(p[1], p[2], 14, 19, INK); K.rect(p[1], p[2], 13, 18, p[3]); K.rect(p[1] + 2, p[2] + 2, 9, 5, ({ "a84a40", "3c5a88", "5a7a48" })[k]); for j = 9, 15, 2 do K.rect(p[1] + 2, p[2] + j, 9 - j % 4, 1, "7a6a70") end; K.rect(p[1] + 9, p[2] + 14, 4, 4, "6a464c") end
    -- pipe, meters, weeds
    K.rect(236, 14, 5, 168, INK); K.rect(237, 14, 3, 168, "7a7ca4"); K.rect(237, 14, 1, 168, "b8bad4"); for y = 36, 170, 32 do K.rect(234, y, 9, 3, INK); K.rect(235, y, 7, 1, "8a8cb0") end
    K.rect(160, 160, 14, 16, INK); K.rect(161, 161, 12, 14, "8a8ca8"); K.rect(163, 163, 8, 5, "d8ecf0"); K.rect(164, 165, 6, 1, "3a3c5c"); K.rect(161, 161, 12, 1, "c8cadc")
    for k = 0, 9 do D.rumput(8 + k * 26 + rnd(8), 183, 5, 7, 4) end
    for i = 0, 247 do if T.bayer(i, 0) < 0.5 then K.px(i, 181, "4a5a48"); K.px(i, 180, "4a5a48", 0.5) end end
  end)

  ---------------------------------------------------------------- the alley, in three depths
  piece("lorong_muka", 176, 190, function(K)
    local D = daun(K, rnd)
    for side, x in ipairs({ 0, 128 }) do
      if side == 1 then T.plester(K, x, 8, 48, 180, "6a6490", 6) else T.bata(K, x, 8, 48, 180, { "241c38", "4c3c50", "5e4a5a", "705a64" }) end
      K.rect(x, 6, 48, 3, INK); K.rect(x, 7, 48, 1, "a8a0c0"); K.rect(x, 8, 1, 180, INK); K.rect(x + 47, 8, 1, 180, INK)
      K.rect(side == 1 and 45 or 129, 9, 2, 178, side == 1 and "d08a90" or "8a6a98")
      T.jendela(K, x + 12, 28, 22, 26, "b8b0c0", side == 1 and "ffcf88" or nil, "a86a58")
      T.ac(K, x + 14, 72, 22)
      K.rect(x + 12, 124, 24, 62, INK); K.rect(x + 13, 125, 22, 61, side == 1 and "4a7a80" or "8a5a44"); K.rect(x + 13, 125, 22, 1, side == 1 and "8ac0c0" or "c88a64"); K.rect(x + 15, 130, 8, 22, side == 1 and "3a6268" or "6a4238"); K.rect(x + 25, 130, 8, 22, side == 1 and "3a6268" or "6a4238"); K.rect(x + 15, 157, 8, 24, side == 1 and "3a6268" or "6a4238"); K.rect(x + 25, 157, 8, 24, side == 1 and "3a6268" or "6a4238"); K.rect(x + 31, 154, 2, 3, "ffd878")
      K.rect(x + 20, 116, 8, 2, INK); K.rect(x + 21, 118, 6, 3, "ffe6a8"); K.nyala(x + 21, 118, 6, 3)
      for j = 0, 12 do for i = -3 - j // 2, 3 + j // 2 do if T.bayer(x + i, j) < 0.4 - j * 0.03 then K.px(x + 24 + i, 121 + j, "ffe6a8", 0.5) end end end
    end
    K.rect(4, 8, 3, 178, "3c3c60"); K.rect(4, 8, 1, 178, "7a7ca4"); K.rect(168, 60, 5, 8, "8a8ca8"); K.line(170, 8, 170, 60, INK)
    -- the arch
    K.rect(40, 14, 96, 20, INK); K.rect(41, 15, 94, 18, "3a2c54"); K.rect(41, 15, 94, 2, "8a6aa8"); K.rect(41, 31, 94, 2, "241a3c"); T.genteng(K, 38, 4, 100, 11, 0.8)
    T.neon(K, 88, 21, "LORONG", CYAN)
    for i = 0, 79 do local y = 38 + math.floor(math.sin(i / 79 * math.pi) * 9); K.px(48 + i, y, INK); if i % 10 == 5 then local c = NEON[i // 10 % 6 + 1]; K.rect(47 + i, y + 1, 3, 4, c); K.px(47 + i, y + 2, "ffffff"); K.rect(48 + i, y + 5, 1, 1, mix(c, INK, 0.4)); K.nyala(47 + i, y + 1, 3, 4) end end
    for _, x in ipairs({ 8, 168 }) do K.rect(x - 5, 178, 11, 9, INK); K.rect(x - 4, 179, 9, 8, "b0623e"); K.rect(x - 4, 179, 9, 1, "e89a68"); D.gumpal(x, 171, 8, 9, 0) end
  end)

  piece("lorong_tengah", 150, 190, function(K)
    for y = 0, 189 do for x = 0, 149 do
      local a = math.abs(x - 75)
      if a > 27 + y * 0.02 then
        local near = (a - 27) / 48
        local base = x < 75 and "3c3560" or "453258"
        local c = (y + (a * (y - 110)) // 160) % 6 == 0 and mix(base, INK, 0.45) or base
        if a < 33 then c = mix(c, "ff9a78", 0.4 - (a - 27) * 0.05) end
        K.px(x, y, mix(c, INK, near * 0.35))
      end
    end end
    for _, w in ipairs({ { 8, 24, true }, { 30, 30, false }, { 108, 28, true }, { 128, 22, false }, { 8, 78, false }, { 30, 80, true }, { 108, 82, true } }) do T.jendela(K, w[1], w[2], 13, 17, "8a80a0", w[3] and "ffc87c" or nil, "a85a58") end
    -- washing across the gap
    for i = 0, 99 do K.px(25 + i, 58 + math.floor(math.sin(i / 99 * math.pi) * 5), "b8b8d0") end
    for k, c in ipairs({ "c86a68", "e8e0d8", "5a8ab0", "d8b060", "8a6aa8" }) do local x = 40 + k * 11; local y = 60 + math.floor(math.sin((x - 25) / 99 * math.pi) * 5); K.rect(x, y, 8, k % 2 == 0 and 12 or 9, c); K.rect(x, y, 1, 9, mix(c, "ffffff", 0.35)); K.rect(x + 6, y, 2, k % 2 == 0 and 12 or 9, mix(c, INK, 0.3)) end
    T.neon(K, 22, 108, "MIE", EMBER); T.neon(K, 127, 114, "KOS", LIME)
    for i = 0, 149 do K.px(i, 88 + math.floor(math.sin(i / 149 * math.pi) * 13), INK) end
    for i = 10, 140, 13 do local y = 89 + math.floor(math.sin(i / 149 * math.pi) * 13); K.oval(i, y + 3, 2.6, 3.4, "e8483c"); K.rect(i - 1, y + 1, 1, 4, "ffb070"); K.px(i, y + 7, "ffce54"); K.nyala(i - 3, y, 7, 8) end
    K.rect(6, 150, 22, 38, INK); K.rect(7, 151, 20, 37, "5a3c40"); K.rect(8, 152, 18, 12, "ffcf88"); K.rect(8, 164, 18, 3, "c84c3c"); K.nyala(8, 152, 18, 12); T.orang(K, 17, 166, 15, "ffe6b0")
    K.rect(112, 170, 14, 18, INK); K.rect(113, 171, 12, 17, "4a7a5a"); K.rect(112, 168, 14, 4, "6aa07a"); K.rect(132, 164, 12, 24, INK); K.rect(133, 165, 10, 23, "8a6a4c"); for j = 168, 186, 5 do K.rect(133, j, 10, 1, "5a4038") end
  end)

  piece("lorong_dalam", 130, 190, function(K)
    local ramp = { "ffc890", "f09a80", "c06a84", "84508a", "503c74", "302a58" }
    for y = 0, 189 do for x = 0, 129 do K.px(x, y, ramp[math.min(6, math.floor(math.sqrt((x - 65) ^ 2 + ((y - 120) * 0.8) ^ 2) / 95 * 6 + T.bayer(x, y)) + 1)]) end end
    -- a lane running back to a house with its lamp on
    for j = 150, 189 do local w = 12 + (j - 150) * 1.1; for x = math.floor(65 - w), math.ceil(65 + w) do local u = math.abs(x - 65) / w; K.px(x, j, (j % 7 == 0 or (x + j // 7 * 5) % 11 == 0) and "5a3c64" or u < 0.35 and "d08a78" or u < 0.7 and "a06878" or "7a5074") end end
    T.genteng(K, 34, 92, 62, 14, 0.7); T.plester(K, 40, 106, 50, 46, "a8788c", 2); K.rect(40, 106, 50, 2, "5a3450")
    T.jendela(K, 45, 114, 13, 16, "d8c0b0", "ffe094", "b85a50"); T.jendela(K, 73, 114, 13, 16, "d8c0b0", "ffe094", "b85a50"); K.rect(60, 122, 11, 30, INK); K.rect(61, 123, 9, 29, "8a4a3c"); K.rect(61, 123, 9, 1, "d08a64"); K.rect(64, 116, 3, 3, "fff6c8"); K.nyala(64, 116, 3, 3)
    local D = daun(K, rnd); D.gumpal(35, 142, 10, 10, -0.4); D.gumpal(96, 140, 10, 12, -0.4)
    for _, s in ipairs({ { 0, 20 }, { 110, 20 } }) do for y = 40, 189 do for i = 0, s[2] - 1 do K.px(s[1] + i, y, (y + i // 3) % 6 == 0 and "241f46" or "342c5a") end end; T.jendela(K, s[1] + 4, 70, 11, 14, "7a6a90", "ffc078"); T.jendela(K, s[1] + 4, 118, 11, 14, "7a6a90", nil) end
    K.rect(101, 96, 2, 80, INK); K.rect(96, 94, 8, 3, INK); K.rect(96, 97, 5, 2, "fff6c8"); K.nyala(96, 97, 5, 2)
  end)

  ---------------------------------------------------------------- street furniture
  piece("lampu_jalan", 40, 156, function(K)
    local I, M, L = INK, "3c4468", "8a96c0"
    K.rect(17, 20, 6, 130, I); K.rect(18, 20, 4, 130, M); K.rect(18, 20, 1, 130, L); K.rect(21, 20, 1, 130, "262c4c")
    for _, y in ipairs({ 38, 66, 118 }) do K.rect(16, y, 8, 4, I); K.rect(17, y + 1, 6, 2, L); K.rect(21, y + 1, 2, 2, M) end
    for j = 0, 11 do local w = 4 + j // 3; K.rect(20 - w, 138 + j, w * 2, 1, I); K.rect(21 - w, 138 + j, w * 2 - 2, 1, M); K.px(21 - w, 138 + j, L) end; K.rect(11, 150, 18, 6, I); K.rect(12, 151, 16, 2, L); K.rect(12, 153, 16, 2, M)
    for _, s in ipairs({ -1, 1 }) do
      for a = 0, 14 do local x = 20 + s * a; local y = 30 - math.floor(math.sin(a / 14 * 1.57) * 8 + 0.5); K.rect(x, y, 1, 3, I); K.px(x, y + 1, L) end
      for a = 0, 8 do local t = a / 8 * 4.2; K.px(math.floor(20 + s * (7 + math.cos(t) * 3)), math.floor(33 + math.sin(t) * 3), M) end
      local cx = 20 + s * 13
      K.rect(cx - 2, 2, 5, 1, I); K.rect(cx - 4, 3, 9, 2, I); K.rect(cx - 3, 3, 7, 1, L); K.rect(cx - 5, 5, 11, 1, I)
      for j = 0, 13 do local w = j < 10 and 5 or 5 - (j - 9); K.rect(cx - w, 6 + j, w * 2 + 1, 1, I); if w > 1 then K.rect(cx - w + 1, 6 + j, w * 2 - 1, 1, j < 3 and "ffe09a" or j < 9 and "fff2c4" or "ffc878") end end
      K.rect(cx - 1, 9, 3, 5, "ffffff"); K.rect(cx - 4, 6, 1, 10, "ffd080"); K.nyala(cx - 4, 6, 9, 13); K.rect(cx - 1, 20, 3, 4, I)
    end
    K.rect(18, 12, 4, 9, I); K.rect(19, 9, 2, 4, L)
  end)
  piece("tong", 46, 36, function(K)
    for i, c in ipairs({ { "3c9458", "7ccc7c", "1f5540" }, { "f0b428", "ffe07a", "a06a18" } }) do
      local x = (i - 1) * 24
      K.rect(x + 1, 7, 20, 27, INK); K.rect(x + 2, 8, 18, 25, c[1]); K.rect(x + 2, 8, 3, 25, c[2]); K.rect(x + 16, 8, 4, 25, c[3]); K.rect(x + 2, 29, 18, 2, c[3]); for j = 12, 26, 14 do K.rect(x + 5, j, 11, 1, mix(c[1], INK, 0.25)) end
      K.rect(x, 1, 22, 8, INK); K.rect(x + 1, 2, 20, 5, c[1]); K.rect(x + 1, 2, 20, 1, c[2]); K.rect(x + 5, 4, 12, 3, INK); K.rect(x + 6, 15, 9, 9, "f4f0ea"); K.rect(x + 8, 17, 5, 1, c[3]); K.rect(x + 8, 19, 1, 3, c[3]); K.rect(x + 12, 19, 1, 3, c[3]); K.rect(x + 8, 22, 5, 1, c[3]); K.rect(x + 3, 34, 4, 2, INK); K.rect(x + 15, 34, 4, 2, INK)
    end
    K.rect(13, 0, 5, 3, "f4f0ea"); K.px(14, 0, "c8c4d0"); K.rect(31, 33, 5, 2, "d8d0c8")
  end)
  piece("bangku", 58, 32, function(K)
    local w = { "c88a58", "a06a44", "6a4034" }
    for _, x in ipairs({ 6, 49 }) do K.rect(x, 0, 4, 32, INK); K.rect(x + 1, 1, 2, 30, "4a5480"); K.rect(x + 1, 1, 1, 30, "8a96c0"); K.rect(x - 3, 29, 9, 3, INK); K.rect(x - 2, 29, 7, 1, "8a96c0") end
    for i = 0, 2 do K.rect(0, 1 + i * 6, 58, 5, INK); K.rect(1, 2 + i * 6, 56, 3, w[2]); K.rect(1, 2 + i * 6, 56, 1, w[1]); for k = 0, 5 do K.rect(4 + (k * 13 + i * 7) % 48, 4 + i * 6, 5, 1, w[3]) end end
    K.rect(0, 19, 58, 6, INK); K.rect(1, 20, 56, 2, "e0a870"); K.rect(1, 22, 56, 2, w[2]); for k = 0, 4 do K.rect(5 + k * 11, 21, 6, 1, w[1]) end
    for _, x in ipairs({ 3, 50 }) do K.rect(x, 14, 5, 2, INK); K.rect(x + 1, 14, 3, 1, "8a96c0") end
  end)
  piece("untai", 256, 40, function(K)
    for i = 0, 255 do
      local y = 4 + math.floor(math.sin(i / 255 * math.pi) * 22)
      K.px(i, y, "2a2848")
      if i % 16 == 8 then
        local c = NEON[i // 16 % #NEON + 1]
        K.rect(i - 1, y + 1, 3, 2, INK); K.rect(i - 2, y + 3, 5, 5, c); K.rect(i - 1, y + 8, 3, 1, mix(c, INK, 0.25)); K.rect(i - 1, y + 4, 2, 2, "ffffff"); K.rect(i + 2, y + 4, 1, 4, mix(c, INK, 0.25)); K.nyala(i - 2, y + 3, 5, 6)
      end
    end
  end)
  piece("tiang_listrik", 64, 190, function(K)
    K.rect(27, 4, 8, 186, INK); K.rect(28, 5, 6, 185, "6a6488"); K.rect(28, 5, 2, 185, "a8a0bc"); K.rect(32, 5, 2, 185, "443f64"); for j = 12, 186, 9 do K.rect(30 + j % 2, j, 2, 1, "565074") end
    for _, y in ipairs({ 12, 24 }) do K.rect(4, y, 54, 4, INK); K.rect(5, y + 1, 52, 1, "a8a0bc"); K.rect(5, y + 2, 52, 1, "565074"); for _, x in ipairs({ 6, 18, 42, 53 }) do K.rect(x, y - 5, 3, 5, INK); K.rect(x, y - 5, 2, 3, "d8dcf0") end end
    K.rect(38, 34, 16, 26, INK); K.rect(39, 35, 14, 24, "7a80a4"); K.rect(39, 35, 3, 24, "b8bcd8"); K.rect(49, 35, 4, 24, "4c5078"); for j = 40, 54, 4 do K.rect(39, j, 14, 1, "5a5e86") end; K.rect(41, 30, 2, 4, "d8dcf0"); K.rect(48, 30, 2, 4, "d8dcf0"); K.line(42, 30, 43, 16, INK); K.rect(35, 44, 3, 3, INK)
    K.rect(24, 108, 14, 17, INK); K.rect(25, 109, 12, 15, "f4f0ea"); K.rect(27, 111, 8, 5, "c8443c"); K.rect(27, 118, 8, 1, "7a7890"); K.rect(27, 120, 5, 1, "7a7890"); K.rect(22, 183, 18, 7, INK); K.rect(23, 184, 16, 2, "8a86a8"); K.rect(23, 186, 16, 4, "565074")
  end)

  -- Janji Jawa after dark: only what shines, laid over the daytime painting from the school street.
  piece("kafe_nyala", 264, 168, function(K)
    local img = Image{ fromFile = ENV .. "/desa_pendek/exports/desa_sekolah.png" }
    local pc = app.pixelColor
    local function at(x, y)
      local c = img:getPixel(600 + x, y)
      if pc.rgbaA(c) < 200 then return nil end
      return pc.rgbaR(c), pc.rgbaG(c), pc.rgbaB(c)
    end
    local function salin(x0, y0, x1, y1, alpha, pilih)
      for y = y0, y1 do for x = x0, x1 do
        local r, g, b = at(x, y)
        if r and (not pilih or pilih(r, g, b)) then K.px(x, y, string.format("%02x%02x%02x%02x", r, g, b, alpha)) end
      end end
    end
    local function merah(r, g) return r - g > 25 end
    local function huruf(r, g, b) return r - g > 25 or (r > 249 and b > 244) or (r > 240 and g > 215 and b < 205) end
    salin(136, 44, 220, 74, 255, huruf)
    -- then the halo, on the empty paper round them
    local jarak = {}
    for y = 44, 74 do for x = 136, 220 do
      local r, g = at(x, y)
      if r and merah(r, g) then
        for dy = -6, 6 do for dx = -6, 6 do
          local d = math.sqrt(dx * dx + dy * dy)
          local k = (y + dy) * 264 + x + dx
          if d <= 6 and d < (jarak[k] or 99) then jarak[k] = d end
        end end
      end
    end end
    for k, d in pairs(jarak) do
      if not K.get(k % 264, k // 264) then K.px(k % 264, k // 264, string.format("ff5a6e%02x", math.floor(120 * (1 - d / 6.5) ^ 1.6))) end
    end
    salin(1, 82, 24, 106, 255)                -- the round sign
    salin(199, 98, 217, 108, 255)             -- BUKA
    salin(17, 79, 125, 146, 150)              -- the two bays of glass
    salin(138, 79, 193, 146, 150)
    salin(195, 85, 220, 144, 135)             -- the door
    salin(128, 90, 136, 105, 235)             -- lantern on the middle pillar
  end)

  piece("tangga", 34, 98, function(K)
    local function tiang(x0, x1)
      K.line(x0 - 1, 97, x1 - 1, 0, INK); K.line(x0, 97, x1, 0, "e0a860"); K.line(x0 + 1, 97, x1 + 1, 0, "a8703c"); K.line(x0 + 2, 97, x1 + 2, 0, INK)
    end
    for y = 8, 92, 10 do
      local x = math.floor(1 + (97 - y) * 19 / 97)
      K.rect(x, y - 1, 13, 1, INK); K.rect(x, y, 13, 1, "e0a860"); K.rect(x, y + 1, 13, 1, "8a5a30"); K.rect(x, y + 2, 13, 1, INK)
    end
    tiang(1, 20); tiang(12, 31)
  end)
  piece("mangkuk", 16, 8, function(K)
    K.oval(8, 4.5, 7.5, 3.4, INK); K.oval(8, 4.5, 6.3, 2.5, "d8545c"); K.oval(8, 3, 6, 1.6, "f4a0a0"); K.oval(8, 3, 5, 1.1, "8a5a38"); K.px(6, 2, "c08a50"); K.px(9, 2, "c08a50"); K.px(8, 1, "c08a50")
  end)

  piece("jalan", 512, 48, function(K)
    for y = 0, 47 do for x = 0, 511 do
      local c
      if y < 12 then
        -- paving laid in bond, some stones darker with wet
        local row = y // 4
        local u, v = (x + row * 8) % 16, y % 4
        c = (u == 0 or v == 3) and "28264a" or v == 0 and "66628a" or "4f4c74"
        local id = ((x + row * 8) // 16 * 7 + row * 5) % 13
        if c == "4f4c74" and id < 3 then c = "444168" elseif c == "4f4c74" and id == 7 then c = "5a5680" end
        if y == 0 then c = "8480a4" end
      elseif y < 17 then
        local light = (x // 24) % 2 == 0
        c = y == 12 and (light and "f0ecf0" or "4a4668") or y == 16 and "0e0c1e" or y > 14 and (light and "9a96b0" or "1c1a34") or (light and "cfcbd8" or "2a2748")
        if x % 24 == 0 then c = "16142a" end
      else
        -- asphalt: grain in clusters, wetter and bluer towards the kerb
        local g = (x * 13 + y * 29 + (x // 3) * (y // 2) * 7) % 23
        c = g == 0 and "343a5e" or g < 4 and "20243f" or g == 9 and "141729" or "1a1d35"
        if y < 20 then c = y == 17 and "0e0f20" or "242a4c" end
      end
      K.px(x, y, c)
    end end
    for x = 0, 511 do if x % 56 < 30 then local worn = (x * 7) % 11 == 0; for y = 33, 35 do if not (worn and y ~= 34) then K.px(x, y, y == 33 and "c8c8d8" or "8e90ac") end end end end
    for _, g in ipairs({ 96, 352 }) do K.rect(g, 17, 18, 5, INK); for i = 1, 16, 3 do K.rect(g + i, 18, 2, 3, "5a6088") end; K.rect(g, 17, 18, 1, "8a90b4") end
    K.oval(232, 41, 13, 3.6, INK); K.oval(232, 41, 11.5, 2.8, "343a5e"); for i = -9, 9, 3 do K.rect(232 + i, 40, 1, 3, "5a6088") end
    for _, c in ipairs({ { 30, 40 }, { 160, 26 }, { 300, 44 }, { 430, 27 } }) do local x, y = c[1], c[2]; for _ = 1, 26 do K.px(x, y, "0e1020"); K.px(x, y + 1, "2c3156"); x = x + 1; y = math.max(20, math.min(46, y + rnd(3) - 1)) end end
    for _, p in ipairs({ { 60, 6 }, { 205, 3 }, { 338, 7 }, { 470, 4 } }) do K.line(p[1], p[2], p[1] + 6, p[2] + 2, "1c1a38"); K.line(p[1] + 6, p[2] + 2, p[1] + 9, p[2] + 1, "1c1a38") end
    for x = 0, 511 do if (x * 5) % 17 < 3 and (x // 40) % 3 == 1 then K.px(x, 11, "4a6a50") end end
  end)
end
