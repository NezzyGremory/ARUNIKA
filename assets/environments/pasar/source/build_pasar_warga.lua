-- The people of Pasar Arunika, drawn with the station's people kit: same canvas, ink and frame
-- order (idle 4, walk 4, sit 4, act 4), one row per person. Sellers fold cloth, stir pots and
-- weigh fish; the craftsmen draw wax on cloth; buyers browse. Never overwrites a file.
--   Aseprite.exe -b --script-param dir=<this folder> --script build_pasar_warga.lua

local DIR = app.params["dir"]
assert(DIR, "pass --script-param dir=<source folder>")

local T

local ACT = {
  -- Turning fritters, or stirring a pan: a long handled tool moving over the fire.
  cook = function(p, top, step)
    local reach = ({ 0, 2, 3, 1 })[step + 1]
    T.stamp(T.sleeve(T.ARM_BENT, p), 18, top + 18)
    T.line(27, top + 21, 34 + reach, top + 26 - step % 2, T.hex("8b8f9a"))
    T.rect(34 + reach, top + 25 - step % 2, 4, 3, T.hex("c6c9d0"))
    return true
  end,
  -- A parcel held out to the customer.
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
  wave = function(p, top, step, pal)
    for k = 0, 2 do T.line(24 + k, top + 22, 29 + k, top + 10, pal.S) end
    T.line(24, top + 22, 26, top + 17, pal.C); T.line(25, top + 22, 27, top + 17, pal.C)
    T.rect(28 + step % 2, top + 7, 4, 4, pal.S)
    return true
  end,
  -- Folding a length of batik: the cloth held between both hands, lifted and laid down.
  fold = function(p, top, step, pal)
    local lift = ({ 0, 2, 3, 1 })[step + 1]
    T.stamp(T.sleeve(T.ARM_BENT, p), 18, top + 19)
    local c1, c2 = T.hex("b8282c"), T.hex("1c4a7c")
    T.rect(25, top + 24 - lift, 12, 6, c1); T.rect(25, top + 24 - lift, 12, 1, T.hex("f4c84a"))
    for i = 0, 11, 3 do T.rect(25 + i, top + 26 - lift, 2, 2, c2) end
    T.rect(25, top + 29 - lift, 12, 1, T.hex("000000"))
    return true
  end,
  -- Drawing hot wax on cloth with a canting: a small pen moving along a line on the lap.
  canting = function(p, top, step, pal)
    T.rect(24, top + 25, 14, 9, T.hex("f0e4c0")); T.rect(24, top + 25, 14, 1, T.hex("ffffff"))
    for i = 0, 3 do T.px(26 + i * 3, top + 28 + (i + step) % 2, T.hex("4a2a1a")) end
    T.stamp(T.sleeve(T.ARM_BENT, p), 18, top + 20)
    T.line(29 + step % 3, top + 22, 33 + step % 3, top + 26, T.hex("8a6a3a"))
    T.px(33 + step % 3, top + 27, T.hex("2a2a30"))
    return true
  end,
  -- Weighing out: a hand over a small scale.
  weigh = function(p, top, step, pal)
    T.stamp(T.sleeve(T.ARM_BENT, p), 18, top + 19)
    local tip = ({ 0, 1, 0, -1 })[step + 1]
    T.line(24, top + 22, 36, top + 22 + tip, T.hex("8b8f9a")); T.rect(24, top + 23, 4, 2, T.hex("c6c9d0")); T.rect(33, top + 23 + tip, 4, 2, T.hex("c6c9d0"))
    T.rect(29, top + 22, 1, 6, T.hex("5a6068"))
    return true
  end,
}

local TONE = { light = 1, tan = 2, brown = 3, fair = 4 }

-- Head, torso, cloth, legs, then what is particular. Faces count from 1.
local WARGA = {
  -- 0: sells batik. 1: draws the wax. 2: keeps the megono. 3: stirs the tauto.
  { head = "hijab", torso = "batik", A = "a8486a", a = "7a3048", D2 = "d07a9a", C = "3f5f86", c = "2b3f5e", D = "6b8cb0",
    P = "5a3a4a", p = "40262f", skirt = true, sandals = true, face = 2, tone = TONE.light, act = "fold" },
  { head = "bun", torso = "apron", A = "5a4a3a", a = "40342a", D2 = "7a6a58", C = "e0d4bc", c = "b0a48c", D = "fbf4e0",
    P = "4a3a5a", p = "33283f", skirt = true, sandals = true, short = true, face = 5, tone = TONE.tan, act = "canting", seated = true },
  { head = "bun", torso = "apron", A = "6a9a48", a = "47773f", D2 = "a4c25a", C = "a8485a", c = "7a3146", D = "cf7080",
    P = "3c4c67", p = "313e55", skirt = true, short = true, face = 11, tone = TONE.tan, act = "cook" },
  { head = "cap", torso = "apron", A = "3c8a6a", a = "2a5a46", D2 = "5ab08a", C = "f0e8d4", c = "c0b8a4", D = "fffbee",
    P = "4d4848", p = "34333b", short = true, face = 10, tone = TONE.brown, act = "cook" },
  -- 4: sells snacks. 5, 6: buying.
  { head = "hijab", torso = "tunic", A = "e0a838", a = "b07c28", D2 = "f8d070", C = "d8402c", c = "a02a20", D = "ec7060",
    P = "5a3a22", p = "3f281a", skirt = true, sandals = true, face = 4, tone = TONE.fair, act = "serve" },
  { head = "hijab", torso = "tunic", A = "6a8ab0", a = "4a6688", D2 = "98b8d8", C = "f0d8e0", c = "c0a4b0", D = "fff0f4",
    P = "5a4a5e", p = "40344a", skirt = true, sandals = true, face = 7, tone = TONE.light, act = "proud" },
  { head = "short", torso = "shirt", A = "34333b", a = "24232b", D2 = "5a5866", C = "88a8c0", c = "627e98", D = "b4d0e0",
    P = "8a7a5a", p = "665a42", sandals = true, short = true, face = 13, tone = TONE.tan, act = "haggle" },
  -- 7: greens. 8: fish. 9: carries sacks.
  { head = "caping", torso = "apron", A = "8b6440", a = "64452f", D2 = "ad8457", C = "58a858", c = "3c7a3c", D = "8ad28a",
    P = "5a3a22", p = "40281a", skirt = true, sandals = true, face = 9, tone = TONE.brown, act = "fan" },
  { head = "cap", torso = "apron", A = "1c48b0", a = "14347c", D2 = "4a78d8", C = "e0e8f0", c = "a8b4c0", D = "ffffff",
    P = "2b3550", p = "1c2338", face = 3, tone = TONE.tan, act = "weigh" },
  { head = "short", torso = "jacket", A = "4d4848", a = "34333b", D2 = "756e68", C = "8f6a3c", c = "66472a", D = "bb8a56",
    P = "3f4f6e", p = "2b3550", shorts = true, sandals = true, short = true, carry = "karung", face = 12, tone = TONE.brown },
  -- 10 to 12: a family out shopping, the child small.
  { head = "kuncir", torso = "shirt", A = "f2b84a", a = "c48a30", D2 = "ffdc8a", C = "6ab0c8", c = "4a8098", D = "a0d8e4",
    P = "c8586a", p = "963f52", shorts = true, sandals = true, short = true, small = true, face = 8, tone = TONE.light, act = "wave" },
  { head = "hijab", torso = "tunic", A = "d88a9a", a = "a85a70", D2 = "f0b0bc", C = "e6d8b0", c = "bda878", D = "fff0c8",
    P = "54708f", p = "3a5070", skirt = true, sandals = true, carry = "tas", face = 4, tone = TONE.fair },
  { head = "short", torso = "shirt", A = "34333b", a = "24232b", D2 = "5a5866", C = "c8783c", c = "94522a", D = "e89c5c",
    P = "3f4f6e", p = "2b3550", sandals = true, short = true, face = 15, tone = TONE.tan, act = "proud" },
  -- 13: an old man who has come to sit. 14: the master of the workshop.
  { head = "peci", torso = "batik", A = "6b6e54", a = "4a4d38", D2 = "8c9070", C = "3f7d78", c = "2c5a5c", D = "68a69a",
    P = "4c3926", p = "34333b", sandals = true, short = true, face = 19, tone = TONE.tan, act = "newspaper", seated = true },
  { head = "peci", torso = "batik", A = "8b6440", a = "64452f", D2 = "ad8457", C = "8a4a34", c = "633425", D = "b87050",
    P = "3f4f6e", p = "2b3550", sarong = true, sandals = true, short = true, face = 17, tone = TONE.brown, act = "canting", seated = true },
  -- 15: the workshop's helper. 16: keeps the little shop. 17: shopper with a basket.
  { head = "bun", torso = "apron", A = "5a4a3a", a = "40342a", D2 = "7a6a58", C = "d9b25a", c = "a47a39", D = "efd58a",
    P = "4c3926", p = "34333b", skirt = true, sandals = true, short = true, face = 6, tone = TONE.light, act = "fold" },
  { head = "peci", torso = "apron", A = "8b6440", a = "64452f", D2 = "ad8457", C = "d9b25a", c = "a47a39", D = "efd58a",
    P = "4d4848", p = "34333b", short = true, face = 18, tone = TONE.brown, act = "weigh" },
  { head = "hijab", torso = "tunic", A = "5a4a80", a = "40355e", D2 = "8674ae", C = "e0d4bc", c = "b0a48c", D = "fbf4e0",
    P = "3c3a44", p = "2b2a33", skirt = true, sandals = true, carry = "tas", face = 2, tone = TONE.light, act = "proud" },
  -- 18 to 20: three more at the fire, a serabi seller, the nasi uwet and the garang asem.
  { head = "hijab", torso = "apron", A = "4a8a6a", a = "2f5a46", D2 = "78b896", C = "f0d8b0", c = "c0a888", D = "fff0d4",
    P = "5a3a22", p = "3f281a", skirt = true, sandals = true, face = 16, tone = TONE.tan, act = "cook" },
  { head = "bun", torso = "apron", A = "5a4a3a", a = "40342a", D2 = "7a6a58", C = "8a5a3a", c = "623c24", D = "b88458",
    P = "3c4c67", p = "313e55", skirt = true, sandals = true, short = true, face = 14, tone = TONE.brown, act = "cook" },
  { head = "peci", torso = "apron", A = "34333b", a = "24232b", D2 = "5a5866", C = "c8483c", c = "943430", D = "e8785c",
    P = "2b3550", p = "1c2338", short = true, face = 3, tone = TONE.tan, act = "cook" },
}

local traits = {}
for i, p in ipairs(WARGA) do traits[i] = { tone = p.tone, act = p.act, seated = p.seated, face = p.face } end

KIT = {
  path = DIR .. "/pasar_warga.aseprite",
  people = WARGA,
  traits = traits,
  extend = function(torsos, activities, tools)
    T = tools
    for name, act in pairs(ACT) do activities[name] = act end
  end,
}
dofile(app.fs.joinPath(DIR, "../../station_arunika/source/build_npcs.lua"))
