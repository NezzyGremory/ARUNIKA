-- The people of Desa Pendek and Raka's family, drawn with the station's people kit: same
-- canvas, ink and frame order (idle 4, walk 4, sit 4, act 4). Never overwrites a file.
--   Aseprite.exe -b --script-param dir=<this folder> --script build_warga.lua

local DIR = app.params["dir"]
assert(DIR, "pass --script-param dir=<source folder>")

local T

local function coffee(p, top, step, pal)
  if step == 1 or step == 2 then
    T.stamp(T.sleeve(T.ARM_UP, p), 18, top + 17)
    T.rect(28, top + 14, 6, 5, pal.W); T.rect(28, top + 14, 6, 1, T.hex("4c2f22")); T.px(34, top + 15, pal.x); T.px(34, top + 17, pal.x)
  else
    T.stamp(T.sleeve(T.ARM_BENT, p), 18, top + 20)
    T.rect(27, top + 19, 6, 5, pal.W); T.rect(27, top + 19, 6, 1, T.hex("4c2f22")); T.px(33, top + 20, pal.x); T.px(33, top + 22, pal.x)
    T.px(29, top + 16 - step % 2, pal.x); T.px(30, top + 14 - step % 2, pal.x)
  end
  return true
end

local ACT = {
  -- Chin in hand, then a piece is moved.
  chess = function(p, top, step, pal)
    if step < 2 then
      T.stamp(T.sleeve(T.ARM_UP, p), 17, top + 14)
    else
      T.stamp(T.sleeve(T.ARM_BENT, p), 18, top + 20)
      T.rect(27, top + 23, 6, 3, pal.S); T.rect(step == 3 and 34 or 33, top + 21, 2, 4, T.hex("f3ead7"))
    end
    return true
  end,
  coffee = coffee,
  -- Turning fritters, or stirring a pan: a long handled tool moving over the fire.
  cook = function(p, top, step)
    local reach = ({ 0, 2, 3, 1 })[step + 1]
    T.stamp(T.sleeve(T.ARM_BENT, p), 18, top + 18)
    T.line(27, top + 21, 34 + reach, top + 26 - step % 2, T.hex("8b8f9a"))
    T.rect(34 + reach, top + 25 - step % 2, 4, 3, T.hex("c6c9d0"))
    return true
  end,
  -- A bag held out to the customer.
  serve = function(p, top, step)
    T.stamp(T.sleeve(T.ARM_BENT, p), 18, top + 18)
    local out = step == 1 and 1 or (step == 2 and 2 or 0)
    T.rect(28 + out, top + 20, 6, 8, T.hex("f3ead7")); T.line(28 + out, top + 20, 33 + out, top + 20, T.hex("c8483c"))
    T.rect(29 + out, top + 24, 4, 3, T.hex("d8943c"))
    return true
  end,
  -- Talking with a hand in the air.
  proud = function(p, top, step, pal)
    if step == 0 then T.stamp(T.sleeve(T.ARM_BENT, p), 18, top + 18)
    else T.stamp(T.sleeve(T.ARM_UP, p), 18, top + 17 - step % 2) end
    T.rect(26, top + 18, 1, 2, T.hex("f2c45a"))
    return true
  end,
  -- Drawing in a sketchbook on her lap.
  draw = function(p, top, step, pal)
    T.rect(25, top + 24, 12, 8, pal.K); T.rect(26, top + 25, 10, 6, pal.W)
    T.line(28, top + 29, 30, top + 27, T.hex("c8483c")); if step > 1 then T.line(31, top + 27, 33, top + 29, T.hex("4f8a86")) end
    T.stamp(T.sleeve(T.ARM_BENT, p), 18, top + 19)
    T.line(28 + step % 3, top + 24, 31 + step % 3, top + 20, T.hex("e9b95a"))
    return true
  end,
  -- A spoon from the plate to the mouth.
  eat = function(p, top, step, pal)
    local up = step == 1 or step == 2
    T.stamp(T.sleeve(up and T.ARM_UP or T.ARM_BENT, p), 18, top + (up and 17 or 20))
    local y = up and top + 14 or top + 23
    T.line(29, y, 33, y - (up and 0 or 2), T.hex("c6c9d0")); T.rect(33, y - (up and 1 or 3), 3, 2, T.hex("d8943c"))
    return true
  end,
  wave = function(p, top, step, pal)
    for k = 0, 2 do T.line(24 + k, top + 22, 29 + k, top + 10, pal.S) end
    T.line(24, top + 22, 26, top + 17, pal.C); T.line(25, top + 22, 27, top + 17, pal.C)
    T.rect(28 + step % 2, top + 7, 4, 4, pal.S)
    return true
  end,
}

-- Riders: the whole body is drawn here, in every animation.
local SPIN = { 0, 1.571, 3.142, 4.712 }
local function ride(p, pose, step, pal)
  local turn = pose == "idle" and 0.6 or SPIN[step + 1]
  local dark, rim, steel = pal.K, T.hex("8b8f9a"), T.hex("c3bcae")
  for _, cx in ipairs({ 10, 37 }) do
    for a = 0, 63 do
      local t = a * math.pi / 32
      T.px(math.floor(cx + math.cos(t) * 8 + 0.5), math.floor(55 + math.sin(t) * 8 + 0.5), dark)
      T.px(math.floor(cx + math.cos(t) * 7 + 0.5), math.floor(55 + math.sin(t) * 7 + 0.5), rim)
    end
    for k = 0, 1 do
      local t = turn * 0.5 + k * 1.571
      local dx, dy = math.floor(math.cos(t) * 6 + 0.5), math.floor(math.sin(t) * 6 + 0.5)
      T.line(cx - dx, 55 - dy, cx + dx, 55 + dy, steel)
    end
  end
  local frame = T.hex(p.frame)
  -- The far leg goes under the frame, the near one over it.
  local function leg(angle, upper, lower)
    local fx, fy = 22 + math.floor(math.cos(angle) * 4 + 0.5), 56 + math.floor(math.sin(angle) * 4 + 0.5)
    local kx, ky = math.floor((20 + fx) / 2 + 5), math.floor((43 + fy) / 2)
    for k = -1, 2 do T.line(19 + k, 42, kx + k, ky, upper); T.line(kx + k, ky, fx + k - 1, fy, lower) end
    T.rect(fx - 2, fy, 6, 2, p.sandals and T.hex("a47a39") or pal.O)
  end
  leg(turn + math.pi, pal.p, p.shorts and pal.s or pal.p)
  T.line(10, 55, 17, 44, frame); T.line(17, 44, 32, 43, frame); T.line(32, 43, 22, 55, frame)
  T.line(22, 55, 10, 55, frame); T.line(17, 44, 22, 55, frame); T.line(32, 41, 37, 55, frame); T.line(33, 41, 38, 55, frame)
  T.line(31, 36, 33, 42, steel); T.line(31, 36, 36, 35, dark); T.rect(13, 42, 9, 2, dark)
  if p.basket then
    T.rect(34, 39, 10, 8, dark); T.rect(35, 40, 8, 6, T.hex("ad8457"))
    for x = 36, 42, 2 do T.line(x, 40, x, 45, T.hex("7a5636")) end
    T.rect(36, 37, 5, 3, T.hex("6c8a5a"))
  end
  T.disc(39, 43, 1)
  local top = 8 + (pose == "idle" and 0 or step % 2)
  T.stamp(p.rows, 14, top + 16)
  leg(turn, pal.P, p.shorts and pal.S or pal.P)
  T.stamp(T.sleeve(T.ARM_BENT, p), 20, top + 20)
  T.line(29, top + 25, 33, 35, pal.S); T.line(29, top + 26, 33, 36, pal.s)
  T.stamp(p.hat, 15, top)
  T.features(p, top, pose ~= "walk" and step == 3)
  return true
end

local TONE = { light = 1, tan = 2, brown = 3, fair = 4 }

-- Head, torso, accessory, cloth, legs, then what is particular. Faces count from 1.
local WARGA = {
  -- 0, 1: the chess players.
  { head = "peci", torso = "kaos", A = "8b6440", a = "64452f", D2 = "ad8457", C = "e6e2d4", c = "bdb8a8", D = "fffbee",
    P = "5a3f6e", p = "40305a", sarong = true, sandals = true, short = true, face = 9, tone = TONE.brown, act = "chess", seated = true },
  { head = "bald", torso = "kaos", A = "4d4848", a = "34333b", D2 = "756e68", C = "4a7a5a", c = "33583f", D = "72a67c",
    P = "4d5468", p = "363c50", shorts = true, sandals = true, short = true, face = 12, tone = TONE.tan, act = "chess", seated = true },
  -- 2: coffee and commentary. 3: on watch tonight.
  { head = "short", torso = "kaos", A = "5a6a8a", a = "3f4f6e", D2 = "8090b0", C = "c8783c", c = "94522a", D = "e89c5c",
    P = "2f5a6a", p = "21404e", sarong = true, sandals = true, short = true, face = 15, tone = TONE.tan, act = "coffee", seated = true },
  { head = "cap", torso = "kaos", A = "2f5a4a", a = "203f36", D2 = "4f8a70", C = "5a6a8a", c = "3f4b68", D = "8090b0",
    P = "7a3f3a", p = "572b2c", skirt = true, sarong = true, sandals = true, short = true, face = 1, tone = TONE.brown, act = "coffee" },
  -- 4: Ibu Balqis, dressed a little better than the evening asks for.
  { head = "hijab", torso = "gamis", A = "b8457e", a = "86305e", D2 = "e07aa8", C = "7a3f8a", c = "572c66", D = "b06cc0",
    P = "7a3f8a", p = "572c66", Y = "f2c45a", skirt = true, face = 16, tone = TONE.fair, act = "proud" },
  -- 5: Ibu. 6: Raka's little sister.
  { head = "hijab", torso = "daster", A = "d8b890", a = "ac8c68", D2 = "f2dcb8", C = "5a8a7a", c = "3f6658", D = "8ab8a4",
    P = "5a8a7a", p = "3f6658", skirt = true, sandals = true, face = 2, tone = TONE.light, act = "cook" },
  { head = "kuncir", torso = "kaos", A = "f2b84a", a = "c48a30", D2 = "ffdc8a", C = "6ab0c8", c = "4a8098", D = "a0d8e4",
    P = "c8586a", p = "963f52", shorts = true, sandals = true, short = true, small = true, face = 8, tone = TONE.light, act = "draw", seated = true },
  -- 7 to 9: fritters, satay, cilok.
  { head = "cap", torso = "apron", A = "c8483c", a = "943430", D2 = "e8785c", C = "d8c490", c = "a8945f", D = "f0e0b4",
    P = "4d4848", p = "34333b", short = true, face = 10, tone = TONE.tan, act = "cook" },
  { head = "peci", torso = "batik", A = "8b6440", a = "64452f", D2 = "ad8457", C = "8a4a34", c = "633425", D = "b87050",
    P = "3f4f6e", p = "2b3550", skirt = true, sarong = true, sandals = true, short = true, face = 17, tone = TONE.brown, act = "fan" },
  { head = "short", torso = "kaos", A = "795b32", a = "4c3926", D2 = "a47a39", C = "e0a83c", c = "a87a2c", D = "f8d070",
    P = "3c4c67", p = "2b3850", shorts = true, sandals = true, short = true, face = 3, tone = TONE.tan, act = "serve" },
  -- 10 to 12: customers.
  { head = "hijab", torso = "tunic", A = "6a8ab0", a = "4a6688", D2 = "98b8d8", C = "d8a0a0", c = "a87478", D = "f4c8c4",
    P = "5a4a5e", p = "40344a", skirt = true, sandals = true, face = 4, tone = TONE.light },
  { head = "short", torso = "kaos", A = "5a6a8a", a = "3f4f6e", D2 = "8090b0", C = "34333b", c = "24232b", D = "5a5866",
    P = "8a7a5a", p = "665a42", shorts = true, sandals = true, short = true, face = 13, tone = TONE.fair, act = "phone" },
  { head = "peci", torso = "kaos", A = "8b6440", a = "64452f", D2 = "ad8457", C = "88a8c0", c = "627e98", D = "b4d0e0",
    P = "6a5a34", p = "4c4026", skirt = true, sarong = true, sandals = true, short = true, face = 7, tone = TONE.tan },
  -- 13 to 15: on their porches.
  { head = "peci", torso = "batik", A = "6b6e54", a = "4a4d38", D2 = "8c9070", C = "6a5a80", c = "4a3f5e", D = "9484ac",
    P = "7a5a3a", p = "573f28", sarong = true, sandals = true, short = true, face = 19, tone = TONE.tan, act = "coffee", seated = true },
  { head = "hijab", torso = "daster", A = "8a9a5a", a = "64703f", D2 = "b4c484", C = "c87a4a", c = "945634", D = "eca470",
    P = "c87a4a", p = "945634", sandals = true, face = 5, tone = TONE.brown, act = "phone", seated = true },
  { head = "bun", torso = "daster", A = "d9b25a", a = "a47a39", D2 = "efd58a", C = "4a6aa0", c = "344c78", D = "7a9ad0",
    P = "4a6aa0", p = "344c78", skirt = true, sandals = true, short = true, face = 11, tone = TONE.light },
  -- 16 to 19: out for a walk.
  { head = "peci", torso = "shirt", A = "8b6440", a = "64452f", D2 = "ad8457", C = "ece8da", c = "c0bba8", D = "fffdf2",
    P = "3a5a4a", p = "283f36", skirt = true, sarong = true, sandals = true, face = 6, tone = TONE.tan, act = "wave" },
  { head = "hijab", torso = "tunic", A = "e0d4bc", a = "b0a48c", D2 = "fbf4e0", C = "8a5a9a", c = "643f72", D = "b488c4",
    P = "3c3a44", p = "2b2a33", skirt = true, sandals = true, face = 2, tone = TONE.light, act = "wave" },
  { head = "short", torso = "kaos", A = "5a6a8a", a = "3f4f6e", D2 = "8090b0", C = "b8483c", c = "84322e", D = "dc7460",
    P = "3f4f6e", p = "2b3550", shorts = true, sandals = true, short = true, face = 1, tone = TONE.brown, act = "wave" },
  { head = "short", torso = "kaos", A = "5a6a8a", a = "3f4f6e", D2 = "8090b0", C = "6ab87a", c = "478654", D = "9ce0a8",
    P = "5a5048", p = "403a34", shorts = true, sandals = true, short = true, small = true, face = 3, tone = TONE.tan, act = "wave" },
  -- 20: keeps the little shop.
  { head = "bun", torso = "apron", A = "d9b25a", a = "a47a39", D2 = "efd58a", C = "a86a8a", c = "7a4a64", D = "d098b4",
    P = "4c3926", p = "34333b", skirt = true, short = true, face = 5, tone = TONE.tan, act = "fan" },
  -- 21, 22: on bicycles.
  { head = "cap", torso = "kaos", A = "e0a83c", a = "a87a2c", D2 = "f8d070", C = "4f8a86", c = "36626a", D = "79aca0",
    P = "4d4848", p = "34333b", shorts = true, sandals = true, short = true, face = 15, tone = TONE.brown, act = "ride", frame = "b5544c" },
  { head = "caping", torso = "batik", A = "8b6440", a = "64452f", D2 = "ad8457", C = "9a5a3a", c = "6e3f28", D = "c88458",
    P = "3f4f6e", p = "2b3550", sandals = true, face = 17, tone = TONE.tan, act = "ride", frame = "4f7a9a", basket = true },
  -- 23: the little sister in her primary school uniform, white over red.
  { head = "kuncir", torso = "shirt", A = "f2b84a", a = "c48a30", D2 = "ffdc8a", C = "f4f4ec", c = "c4c6c0", D = "ffffff",
    P = "c02c30", p = "8c1c24", skirt = true, short = true, small = true, face = 8, tone = TONE.light, act = "eat" },
  -- 24 to 27: pupils of SDN 1 Arunika.
  { head = "cap", torso = "shirt", A = "c02c30", a = "8c1c24", D2 = "e0585c", C = "f4f4ec", c = "c4c6c0", D = "ffffff",
    P = "c02c30", p = "8c1c24", shorts = true, short = true, small = true, face = 3, tone = TONE.tan, act = "wave" },
  { head = "hijab", torso = "tunic", A = "f4f4ec", a = "c4c6c0", D2 = "ffffff", C = "f4f4ec", c = "c4c6c0", D = "ffffff",
    P = "c02c30", p = "8c1c24", skirt = true, small = true, face = 2, tone = TONE.light, act = "wave" },
  { head = "bun", torso = "shirt", A = "d9b25a", a = "a47a39", D2 = "efd58a", C = "f4f4ec", c = "c4c6c0", D = "ffffff",
    P = "c02c30", p = "8c1c24", skirt = true, short = true, small = true, face = 11, tone = TONE.brown, act = "wave" },
  { head = "short", torso = "shirt", A = "5a6a8a", a = "3f4f6e", D2 = "8090b0", C = "f4f4ec", c = "c4c6c0", D = "ffffff",
    P = "c02c30", p = "8c1c24", shorts = true, short = true, small = true, face = 1, tone = TONE.light, act = "wave" },
  -- 28: sells toys. 29: hands out the meals. 30: was nearly run over.
  { head = "caping", torso = "kaos", A = "8b6440", a = "64452f", D2 = "ad8457", C = "4a7a5a", c = "33583f", D = "72a67c",
    P = "4d4848", p = "34333b", sandals = true, short = true, face = 9, tone = TONE.brown, act = "proud" },
  { head = "cap", torso = "apron", A = "1c48b0", a = "14347c", D2 = "4a78d8", C = "f4f4ec", c = "c4c6c0", D = "ffffff",
    P = "2b3550", p = "1c2338", face = 13, tone = TONE.tan, act = "serve" },
  { head = "bald", torso = "kaos", A = "4d4848", a = "34333b", D2 = "756e68", C = "c8483c", c = "943430", D = "e8785c",
    P = "3f4f6e", p = "2b3550", shorts = true, sandals = true, short = true, face = 12, tone = TONE.tan, act = "wave" },
  -- 31 to 36: more pupils, satchels on their backs.
  { head = "cap", torso = "shirt", A = "c02c30", a = "8c1c24", D2 = "c02c30", C = "f4f4ec", c = "c4c6c0", D = "ffffff",
    P = "c02c30", p = "8c1c24", shorts = true, short = true, small = true, carry = "tas", satchel = true, face = 3, tone = TONE.tan, act = "wave" },
  { head = "hijab", torso = "tunic", A = "f4f4ec", a = "c4c6c0", D2 = "f4f4ec", C = "f4f4ec", c = "c4c6c0", D = "ffffff",
    P = "c02c30", p = "8c1c24", skirt = true, short = true, small = true, carry = "tas", satchel = true, face = 4, tone = TONE.fair, act = "wave" },
  { head = "kuncir", torso = "shirt", A = "f2b84a", a = "c48a30", D2 = "f2b84a", C = "f4f4ec", c = "c4c6c0", D = "ffffff",
    P = "c02c30", p = "8c1c24", skirt = true, short = true, small = true, carry = "tas", satchel = true, face = 2, tone = TONE.brown, act = "wave" },
  { head = "short", torso = "shirt", A = "5a6a8a", a = "3f4f6e", D2 = "5a6a8a", C = "f4f4ec", c = "c4c6c0", D = "ffffff",
    P = "c02c30", p = "8c1c24", shorts = true, short = true, small = true, carry = "tas", satchel = true, face = 6, tone = TONE.tan, act = "wave" },
  { head = "bun", torso = "shirt", A = "d9b25a", a = "a47a39", D2 = "d9b25a", C = "f4f4ec", c = "c4c6c0", D = "ffffff",
    P = "c02c30", p = "8c1c24", skirt = true, short = true, small = true, carry = "tas", satchel = true, face = 5, tone = TONE.light, act = "wave" },
  { head = "peci", torso = "shirt", A = "34333b", a = "24232b", D2 = "34333b", C = "f4f4ec", c = "c4c6c0", D = "ffffff",
    P = "c02c30", p = "8c1c24", shorts = true, short = true, small = true, carry = "tas", satchel = true, face = 7, tone = TONE.brown, act = "wave" },
}

local traits = {}
for i, p in ipairs(WARGA) do traits[i] = { tone = p.tone, act = p.act, seated = p.seated, face = p.face } end

KIT = {
  path = DIR .. "/desa_warga.aseprite",
  people = WARGA,
  traits = traits,
  extend = function(heads, head, faces, torsos, activities, tools)
    T = tools
    T.disc = function(cx, cy, r) T.rect(cx - r, cy - r, r * 2 + 1, r * 2 + 1, T.hex("f4e8b0")) end
    for name, act in pairs(ACT) do activities[name] = act end
    -- Two bunches tied with ribbons.
    heads.kuncir = head({
      "..................", "......HHHHHH......", "....HHhhGGhhHH....", "...HhhGGhhhhhhH...",
      "..Hhhhhhhhhhhhh H..", ".AAhhhhhhhhhhhhAA.", "HHAhhhhHhhhHhhhAHH", "HhHhHhhHsHhHhhhHhH",
      "HhHHhHsSSSsHhhHhhH", ".HHhHsSSSSSSsHhHH.",
    })
    for j, row in ipairs(heads.kuncir) do heads.kuncir[j] = row:gsub(" ", "h"):sub(1, 18) end
    -- Plain T-shirt with a round neck and a small print.
    torsos.kaos = {
      "......ssSs......", "....cCsSSsCc....", "..cCCCCssCCCCc..", ".cCDCCCCCCCCCDc.", ".cCDCCCCCCCCCDc.",
      ".cCCCCCCCCCCCCc.", ".cCCCCDDDDCCCCc.", ".cCCCCDccDCCCCc.", ".cCCCCDDDDCCCCc.", ".cCCCCCCCCCCCCc.",
      ".cCCcCCCCCCcCCc.", ".cCCcCCCCCCcCCc.", ".cCCCCCCCCCCCCc.", ".ccCCCCCCCCCCcc.", "..cccccccccccc..",
      "..PPPPPPPPPPPP..", "................", "................",
    }
    -- Loose house dress with small flowers.
    torsos.daster = {
      "......aAAa......", "....cCAAAACc....", "..cCCCCAACCCCc..", ".cCDCCCCCCCXCDc.", ".cCCCXCCCCCCCCc.",
      ".cCCCCCCXCCCCCc.", ".cCCCCCCCCCCXCc.", ".cCXCCCCCCCCCCc.", ".cCCCCXCCCCCCCc.", ".cCCCCCCCCXCCCc.",
      ".cCCCCCCCCCCCCc.", ".cCCXCCCCCCCXCc.", ".cCCCCCCXCCCCCc.", ".cCCCCCCCCCCCCc.", ".cCXCCCCCCCXCCc.",
      ".cCCCCCXCCCCCCc.", ".cCCCCCCCCCCCCc.", "................",
    }
    -- Long dress with gold trim and a brooch.
    torsos.gamis = {
      "......aAAa......", "....cCAYAACc....", "..cCCCAYACCCCc..", ".cCDCCCYCCCCCDc.", ".cCDCCCYCCCCCDc.",
      ".cCCCCCYCCCCCCc.", ".cCCDCCYCCDCCCc.", ".cCCCCCYCCCCCCc.", ".cYYYYYYYYYYYYc.", ".cCCCCCYCCCCCCc.",
      ".cCCDCCYCCDCCCc.", ".cCCCCCYCCCCCCc.", ".cCCCCCYCCCCCCc.", ".cCDCCCYCCCCDCc.", ".cCCCCCYCCCCCCc.",
      ".cCCCCCYCCCCCCc.", ".cCCCCCYCCCCCCc.", "................",
    }
    for _, p in ipairs(WARGA) do
      if p.act == "ride" then p.rows, p.hat = torsos[p.torso], heads[p.head] end
    end
  end,
  draw = function(p, pose, step, pal)
    return p.act == "ride" and ride(p, pose, step, pal)
  end,
}
dofile(app.fs.joinPath(DIR, "../../station_arunika/source/build_npcs.lua"))
