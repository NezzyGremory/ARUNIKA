-- The people of Aloen Aloen Arunika, drawn with the station's people kit (people_kit.lua is its
-- copy with headdresses added): the carnival's performers in long robes, masks and horned or
-- crowned headdresses, the road crew, the official driver, and the crowd. idle 4, walk 4, sit 4,
-- act 4 for each, one row per person. The performers are costumes in a made-up show.
-- Never overwrites a file.
--   Aseprite.exe -b --script-param dir=<this folder> --script build_alun_warga.lua

local DIR = app.params["dir"]
assert(DIR, "pass --script-param dir=<source folder>")

local T

local function robe_rows()
  local rows = { "......ssSs......" }
  for j = 1, 15 do
    local r = {}
    for i = 1, 16 do
      local c = "C"
      if i == 1 or i == 16 then c = "."
      elseif i == 2 or i == 15 then c = "c"
      elseif i == 8 or i == 9 then c = (j % 4 == 0) and "Y" or "a"
      elseif i == 3 and j > 3 then c = "D"
      elseif (i == 7 or i == 10) and j > 2 then c = "Y"
      elseif j == 14 then c = "c" end
      if j == 1 and (i < 4 or i > 13) then c = "." end
      if j == 1 and (i == 4 or i == 13) then c = "c" end
      r[#r + 1] = c
    end
    rows[#rows + 1] = table.concat(r)
  end
  rows[#rows + 1] = "..cccccccccccc.."
  rows[#rows + 1] = "................"
  return rows
end

local ACT = {
  -- A slow theatrical dance: one arm high and then the other, the body swaying.
  tari = function(p, top, step, pal)
    local lift = ({ 0, 2, 0, -2 })[step + 1]
    T.stamp(T.sleeve(T.ARM_UP, p), 18 + lift, top + 14 + (step % 2))
    T.rect(26 + lift, top + 11 + (step % 2), 2, 3, pal.S)
    T.rect(14 - lift, top + 24, 2, 6, pal.C)
    return true
  end,
  -- Holding a phone up in front of the face.
  photo = function(p, top, step, pal)
    T.stamp(T.sleeve(T.ARM_UP, p), 18, top + 17)
    T.rect(28, top + 8, 5, 8, pal.K); T.rect(29, top + 9, 3, 6, T.hex("9ac0d8"))
    if step == 2 then T.rect(29, top + 9, 3, 6, T.hex("ffffff")) end
    return true
  end,
  -- Clapping: both hands meet in front of the chest and part again.
  clap = function(p, top, step, pal)
    local gap = ({ 5, 2, 0, 3 })[step + 1]
    T.stamp(T.sleeve(T.ARM_BENT, p), 18, top + 18)
    T.rect(27 + gap // 2, top + 20, 3, 3, pal.S); T.rect(24 - gap // 2 + 4, top + 20, 3, 3, pal.s)
    if step == 2 then T.px(31, top + 18, T.hex("ffe27a")); T.px(32, top + 21, T.hex("ffe27a")) end
    return true
  end,
  -- Smoothing wet concrete with a long float held low.
  cor = function(p, top, step, pal)
    local reach = ({ 0, 3, 5, 2 })[step + 1]
    T.stamp(T.sleeve(T.ARM_BENT, p), 18, top + 19)
    T.line(27, top + 24, 31 + reach, top + 40, T.hex("8a6a3a"))
    T.rect(29 + reach, top + 39, 10, 2, T.hex("c6c9d0"))
    return true
  end,
  -- Pointing and shouting.
  tegur = function(p, top, step, pal)
    T.stamp(T.sleeve(T.ARM_UP, p), 18, top + 17 - step % 2)
    T.rect(28 + step % 2, top + 13, 2, 2, pal.S)
    return true
  end,
}

local GEARS = {
  -- Two curved horns and a plain white mask with a smile.
  tanduk_putih = function(p, top, pose, step)
    for k = 0, 8 do
      T.rect(18 - k // 2 - (k > 5 and 1 or 0), top + 1 - k, 3 - k // 4, 1, T.hex(k < 6 and "3a2048" or "d89ac0"))
      T.rect(28 + k // 2 + (k > 5 and 1 or 0), top + 1 - k, 3 - k // 4, 1, T.hex(k < 6 and "3a2048" or "d89ac0"))
    end
    T.rect(18, top + 4, 12, 11, T.hex("f0e8e0")); T.rect(18, top + 4, 12, 1, T.hex("ffffff")); T.rect(29, top + 4, 1, 11, T.hex("b8aca8"))
    T.rect(20, top + 7, 3, 2, T.hex("1c1a26")); T.rect(26, top + 7, 3, 2, T.hex("1c1a26"))
    T.rect(21, top + 12, 7, 1, T.hex("c8283c")); T.px(20, top + 11, T.hex("c8283c")); T.px(28, top + 11, T.hex("c8283c"))
    T.rect(18, top + 15, 12, 1, T.hex("e0a834"))
  end,
  -- A halo of golden spikes and a pale mask with a painted tear.
  mahkota = function(p, top, pose, step)
    for k = -5, 5 do
      local len = 5 + (k % 2 == 0 and 3 or 0) - math.abs(k) // 3
      T.line(24 + k * 2, top - 1, 24 + k * 3, top - 1 - len, T.hex(k % 2 == 0 and "ffe27a" or "e0a834"))
    end
    T.rect(18, top + 3, 12, 12, T.hex("ece4ec")); T.rect(18, top + 3, 12, 1, T.hex("ffffff"))
    T.rect(20, top + 7, 3, 2, T.hex("1c1a26")); T.rect(26, top + 7, 3, 2, T.hex("1c1a26"))
    T.px(21, top + 10, T.hex("c8283c")); T.px(21, top + 11, T.hex("c8283c")); T.rect(22, top + 12, 5, 1, T.hex("5a2a48"))
    T.rect(18, top + 3, 12, 1, T.hex("e0a834"))
  end,
  -- Black mask, gold eyes, and horns that sweep back.
  tanduk_hitam = function(p, top, pose, step)
    for k = 0, 9 do
      T.rect(19 - k, top - 1 - k // 2, 3, 1, T.hex("1c1a26")); T.rect(27 + k, top - 1 - k // 2, 3, 1, T.hex("1c1a26"))
    end
    T.rect(9, top - 6, 2, 1, T.hex("a02a5a")); T.rect(37, top - 6, 2, 1, T.hex("a02a5a"))
    T.rect(18, top + 4, 12, 11, T.hex("1c1a26")); T.rect(18, top + 4, 12, 1, T.hex("3a3648"))
    T.rect(20, top + 7, 3, 1, T.hex("ffe27a")); T.rect(26, top + 7, 3, 1, T.hex("ffe27a"))
    T.rect(21, top + 12, 7, 1, T.hex("a02a5a"))
  end,
  -- A deep hood with half a mask under it.
  tudung = function(p, top, pose, step)
    T.rect(14, top - 2, 20, 6, T.hex("3a1020")); T.rect(13, top + 2, 4, 14, T.hex("3a1020")); T.rect(31, top + 2, 4, 14, T.hex("3a1020"))
    T.rect(14, top - 2, 20, 1, T.hex("8a2a40"))
    T.rect(18, top + 5, 12, 10, T.hex("1c1a26")); T.rect(24, top + 5, 6, 10, T.hex("ece4ec"))
    T.rect(26, top + 8, 3, 2, T.hex("1c1a26")); T.rect(25, top + 12, 5, 1, T.hex("c8283c"))
    T.rect(18, top + 7, 4, 1, T.hex("e0a834"))
  end,
}

local TONE = { light = 1, tan = 2, brown = 3, fair = 4 }

local function robe(A, a, D2, C, c, D, gear, face, tone)
  return { head = "bun", torso = "jubah", A = A, a = a, D2 = D2, C = C, c = c, D = D, P = C, p = c,
    skirt = true, short = false, face = face, tone = tone, act = "tari", gear = gear }
end

local PEOPLE = {
  -- 0 to 3: the performers.
  robe("3a1020", "24080f", "5a2030", "7a1830", "50101f", "b8283c", "tanduk_putih", 3, TONE.tan),
  robe("14121c", "0c0a12", "2a2634", "1c1a26", "100e18", "5a2a48", "mahkota", 7, TONE.light),
  robe("3a2060", "261444", "5a3a8a", "4a2878", "341a58", "8a5ac0", "tanduk_hitam", 12, TONE.brown),
  robe("5a1020", "3a0a14", "8a2a40", "6a1428", "460e1c", "a83048", "tudung", 5, TONE.tan),
  -- 4, 5: the road crew in orange vests. 6: the official driver. 7: a clerk in khaki.
  { head = "cap", torso = "jacket", A = "e8902c", a = "b0661c", D2 = "ffc060", C = "e8902c", c = "b0661c", D = "ffc060",
    P = "3f4f6e", p = "2b3550", sandals = false, short = true, face = 10, tone = TONE.brown, act = "cor" },
  { head = "cap", torso = "jacket", A = "e8902c", a = "b0661c", D2 = "ffc060", C = "e8902c", c = "b0661c", D = "ffc060",
    P = "4d4848", p = "34333b", short = true, face = 13, tone = TONE.tan, act = "tegur" },
  { head = "officer", torso = "uniform", A = "b8a070", a = "8a7a50", D2 = "d8c890", C = "b8a070", c = "8a7a50", D = "d8c890",
    P = "5a4a30", p = "3f3220", face = 15, tone = TONE.light, act = "tegur" },
  { head = "hijab", torso = "tunic", A = "b8a070", a = "8a7a50", D2 = "d8c890", C = "b8a070", c = "8a7a50", D = "d8c890",
    P = "5a4a30", p = "3f3220", skirt = true, sandals = true, face = 2, tone = TONE.fair },
  -- 8, 9: students. 10: a youth with a phone. 11, 12: watching and clapping. 13: a child.
  { head = "short", torso = "shirt", A = "34333b", a = "24232b", D2 = "5a5866", C = "88a8c0", c = "627e98", D = "b4d0e0",
    P = "3f4f6e", p = "2b3550", pack = true, short = true, face = 13, tone = TONE.tan, act = "proud" },
  { head = "pony", torso = "tunic", A = "e9b95a", a = "bd8a3f", D2 = "ffdc8a", C = "6ab0c8", c = "4a8098", D = "a0d8e4",
    P = "4c3926", p = "34333b", skirt = true, sandals = true, face = 8, tone = TONE.light, act = "photo" },
  { head = "cap", torso = "jacket", A = "4a6a8a", a = "34506c", D2 = "6b8cb0", C = "c8483c", c = "943430", D = "e8785c",
    P = "2b3550", p = "1c2338", short = true, face = 11, tone = TONE.tan, act = "photo" },
  { head = "hijab", torso = "tunic", A = "d88a9a", a = "a85a70", D2 = "f0b0bc", C = "6a8ab0", c = "4a6688", D = "98b8d8",
    P = "54708f", p = "3a5070", skirt = true, sandals = true, carry = "tas", face = 4, tone = TONE.fair, act = "clap" },
  { head = "peci", torso = "batik", A = "6b6e54", a = "4a4d38", D2 = "8c9070", C = "3f7d78", c = "2c5a5c", D = "68a69a",
    P = "4c3926", p = "34333b", sandals = true, short = true, face = 19, tone = TONE.tan, act = "clap" },
  { head = "kuncir", torso = "shirt", A = "f2b84a", a = "c48a30", D2 = "ffdc8a", C = "c8586a", c = "963f52", D = "f090a0",
    P = "3f4f6e", p = "2b3550", shorts = true, sandals = true, short = true, small = true, face = 8, tone = TONE.light, act = "clap" },
  -- 14: a young man. 15: a buyer. 16: the meatball seller. 17: a woman visiting.
  { head = "bald", torso = "jacket", A = "4d4848", a = "34333b", D2 = "756e68", C = "4a6a8a", c = "34506c", D = "6b8cb0",
    P = "3c3a44", p = "2b2a33", short = true, face = 12, tone = TONE.brown, act = "proud" },
  { head = "short", torso = "shirt", A = "34333b", a = "24232b", D2 = "5a5866", C = "c8783c", c = "94522a", D = "e89c5c",
    P = "3f4f6e", p = "2b3550", sandals = true, short = true, face = 15, tone = TONE.tan, act = "proud" },
  { head = "peci", torso = "apron", A = "8b6440", a = "64452f", D2 = "ad8457", C = "f0e8d4", c = "c0b8a4", D = "fffbee",
    P = "4d4848", p = "34333b", short = true, face = 18, tone = TONE.brown, act = "cook" },
  { head = "bun", torso = "tunic", A = "5a4a80", a = "40355e", D2 = "8674ae", C = "e0d4bc", c = "b0a48c", D = "fbf4e0",
    P = "3c3a44", p = "2b2a33", skirt = true, sandals = true, carry = "tas", face = 6, tone = TONE.light },
}

local traits = {}
for i, p in ipairs(PEOPLE) do traits[i] = { tone = p.tone, act = p.act, seated = p.seated, face = p.face } end

KIT = {
  path = DIR .. "/alun_warga.aseprite",
  people = PEOPLE,
  traits = traits,
  extend = function(torsos, activities, tools)
    T = tools
    torsos.jubah = robe_rows()
    for name, act in pairs(ACT) do activities[name] = act end
    for name, gear in pairs(GEARS) do tools.GEAR[name] = gear end
  end,
}
dofile(app.fs.joinPath(DIR, "people_kit.lua"))
