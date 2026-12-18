-- Students of Universitas Arunika and the people of GARKA, drawn with the station's people
-- kit: same canvas, ink and frame order (idle 4, walk 4, sit 4, act 4). Never overwrites.
--   Aseprite.exe -b --script-param dir=<this folder> --script build_mahasiswa.lua
local DIR = app.params["dir"]
assert(DIR, "pass --script-param dir=<source folder>")
local T
local TONE = { light = 1, tan = 2, brown = 3, fair = 4 }

local ACT = {
  -- A paper cup, lifted now and then.
  kopi = function(p, top, step, pal)
    local up = step == 1 or step == 2
    T.stamp(T.sleeve(up and T.ARM_UP or T.ARM_BENT, p), 18, top + (up and 17 or 20))
    local y = up and top + 13 or top + 18
    T.rect(28, y, 5, 8, pal.K); T.rect(29, y + 1, 3, 6, T.hex("f3ead7")); T.rect(29, y + 3, 3, 2, T.hex("7e4c3e")); T.rect(28, y, 5, 2, T.hex("4a2c30"))
    return true
  end,
  ngobrol = function(p, top, step, pal)
    if step % 2 == 0 then T.stamp(T.sleeve(T.ARM_BENT, p), 18, top + 18 + step // 2) else T.stamp(T.sleeve(T.ARM_UP, p), 18, top + 18) end
    return true
  end,
  -- Typing on a laptop that stands on the table in front.
  laptop = function(p, top, step, pal)
    T.stamp(T.sleeve(T.ARM_BENT, p), 17, top + 21 + step % 2)
    T.line(37, top + 16, 34, top + 27, T.hex("c6c9d0")); T.line(38, top + 16, 35, top + 27, pal.K); T.rect(26, top + 27, 9, 2, T.hex("8b8f9a"))
    return true
  end,
  -- Drying a cup behind the bar.
  lap = function(p, top, step, pal)
    T.stamp(T.sleeve(T.ARM_BENT, p), 18, top + 18)
    T.rect(27 + step % 2, top + 18, 5, 6, T.hex("f3ead7")); T.rect(26 + step % 2, top + 21, 4, 4, T.hex("c8483c"))
    return true
  end,
}

local ORANG = {
  -- 0: black hoodie, jeans, rucksack.
  { head = "short", torso = "hoodie", A = "4a4a5e", a = "32324a", D2 = "6c6c84", C = "34343f", c = "22222e", D = "54546a", P = "4a6a96", p = "344e74", pack = true, tone = TONE.light, act = "phone", face = 6 },
  -- 1: plum hijab, white jacket.
  { head = "hijab", torso = "jacket", A = "6a4a78", a = "4a3358", D2 = "946ca2", C = "ece6dc", c = "bcb2ac", D = "ffffff", P = "4f7a96", p = "365a74", pack = true, tone = TONE.fair, act = "ngobrol", face = 2 },
  -- 2: glasses, open jacket, eyes on the telephone.
  { head = "short", torso = "jacket", A = "3c4a60", a = "28344a", D2 = "5c6e8c", C = "3f4a62", c = "2b3448", D = "647694", P = "8aa8c8", p = "6484a6", pack = true, tone = TONE.tan, act = "phone", face = 14 },
  -- 3: a long skirt and a cloth bag.
  { head = "pony", torso = "shirt", A = "d8c49a", a = "a8926a", D2 = "f2e4c0", C = "f0e6d2", c = "c4b49c", D = "fffaf0", P = "4a5a90", p = "34426e", skirt = true, pack = true, tone = TONE.light, act = "ngobrol", face = 5 },
  -- 4: white shirt with sleeves rolled.
  { head = "short", torso = "shirt", A = "32364a", a = "222638", D2 = "505670", C = "f2f2ee", c = "c2c4c8", D = "ffffff", P = "32364e", p = "222438", short = true, pack = true, tone = TONE.tan, act = "ngobrol", face = 3 },
  -- 5: campus jacket in its green.
  { head = "short", torso = "jacket", A = "8a6a3c", a = "64492a", D2 = "b8925c", C = "2a7358", c = "1b4e40", D = "4fa07c", P = "3a3a46", p = "282832", tone = TONE.brown, act = "kopi", face = 10 },
  -- 6: green hijab, tunic, coffee.
  { head = "hijab", torso = "tunic", A = "3f7d68", a = "2b5a4c", D2 = "6aa890", C = "e0c8a4", c = "b09874", D = "f6e6c8", P = "5a4a5e", p = "40344a", skirt = true, tone = TONE.tan, act = "kopi", face = 11 },
  -- 7: mustard hoodie at a laptop.
  { head = "short", torso = "hoodie", A = "4a4a5e", a = "32324a", D2 = "6c6c84", C = "c8923c", c = "96682a", D = "e8bc68", P = "3f4f6e", p = "2b3550", tone = TONE.light, act = "laptop", seated = true, face = 8 },
  -- 8: hair up, knitted top, laughing.
  { head = "bun", torso = "kaos", A = "e0b04a", a = "a87c30", D2 = "f8dc8a", C = "b8586a", c = "863c50", D = "dc8494", P = "3f4f6e", p = "2b3550", tone = TONE.fair, act = "ngobrol", seated = true, face = 5 },
  -- 9: the barista of GARKA.
  { head = "cap", torso = "apron", A = "4a2c30", a = "32202a", D2 = "7e4c3e", C = "efe2d0", c = "c0ae9c", D = "fffaf0", P = "34343f", p = "22222e", tone = TONE.tan, act = "lap", face = 13 },
  -- 10: a lecturer in batik.
  { head = "short", torso = "batik", A = "7a5636", a = "543a26", D2 = "a47a4c", C = "3f5f86", c = "2b3f5e", D = "d8b060", P = "34343f", p = "22222e", tone = TONE.brown, act = "ngobrol", face = 9 },
  -- 11: rose hijab, denim, over a cup.
  { head = "hijab", torso = "shirt", A = "d89aa0", a = "a86c78", D2 = "f2c4c8", C = "5a7aa4", c = "3e5a80", D = "84a4cc", P = "e0d8cc", p = "b4a8a0", skirt = true, tone = TONE.light, act = "kopi", seated = true, face = 4 },
}

local traits = {}
for i, p in ipairs(ORANG) do traits[i] = { tone = p.tone, act = p.act, seated = p.seated, face = p.face } end
KIT = {
  path = DIR .. "/mahasiswa.aseprite", people = ORANG, traits = traits,
  extend = function(torsos, activities, tools)
    T = tools
    for name, act in pairs(ACT) do activities[name] = act end
    torsos.hoodie = {
      "....ccssSscc....", "...cCCcssccCc...", "..cCCCCccCCCCc..", ".cCDCCXCCXCCCDc.", ".cCDCCXCCXCCCDc.", ".cCCCCXCCCCCCCc.",
      ".cCCCCCCCCCCCCc.", ".cCCcCCCCCCcCCc.", ".cCCcCCCCCCcCCc.", ".cCCCCCCCCCCCCc.", ".cCCCccccccCCCc.", ".cCCcCCCCCCcCCc.", ".cCCcCDDDDCcCCc.",
      ".cCCcccccccCCCc.", "..cccccccccccc..", "..PPPPPPPPPPPP..", "................", "................",
    }
    torsos.kaos = {
      "......ssSs......", "....cCsSSsCc....", "..cCCCCssCCCCc..", ".cCDCCCCCCCCCDc.", ".cCDCCCCCCCCCDc.", ".cCCCCCCCCCCCCc.", ".cCcCcCcCcCcCCc.",
      ".cCCCCCCCCCCCCc.", ".cCcCcCcCcCcCCc.", ".cCCCCCCCCCCCCc.", ".cCCcCCCCCCcCCc.", ".cCCcCCCCCCcCCc.", ".cCCCCCCCCCCCCc.", ".ccCCCCCCCCCCcc.", "..cccccccccccc..",
      "..PPPPPPPPPPPP..", "................", "................",
    }
  end,
}
dofile(app.fs.joinPath(DIR, "../../../environments/station_arunika/source/build_npcs.lua"))
