-- The station people, placed pixel by pixel. Same canvas, ink and skin tones as Raka.
--   Aseprite.exe -b --script-param dir=<this folder> --script build_npcs.lua
-- 48 x 64, facing right, feet on the bottom row. Twelve frames per person:
-- idle 4 (breathing, wind, blink), walk 4, sit 4, act 4 (what that person is busy with). Never overwrites an existing file.

-- Another area draws its own people with this script by setting the global KIT first:
--   path, people, traits, and extend(heads, head, faces, torsos, activities, tools).
-- See assets/environments/desa_pendek/source/build_warga.lua.

local DIR = app.params["dir"]
assert(DIR, "pass --script-param dir=<source folder>")
local PATH = KIT and KIT.path or DIR .. "/station_npcs.aseprite"
assert(not app.fs.isFile(PATH), PATH .. " already exists")

local function hex(h)
  return app.pixelColor.rgba(tonumber(h:sub(1, 2), 16), tonumber(h:sub(3, 4), 16), tonumber(h:sub(5, 6), 16), 255)
end

-- Shared with Raka's sprite.
local BASE = {
  K = "0e0e15", S = "f4c69e", s = "c49278", L = "f4dfc6", B = "e09a80",
  H = "262933", h = "34333b", G = "555153", E = "18161e", W = "f0f4fa", M = "a0685a",
  X = "ececec", x = "bec0c8", Y = "efbf47", y = "a47a39", O = "34333b", o = "a79281",
}

---------------------------------------------------------------- heads (18 wide, 18 tall)

local FACE = {
  "..HhsSSSSSSSSSs...",
  "..HhsSSSSSSSSSS...",
  "..HhsSSSSSSSSSS...",
  "..HhsSSSSSSSSSS...",
  "...LsSSSSSSSSSS...",
  "...ssSSSSSSSSSs...",
  "....sSSSSSSSSs....",
  ".....ssSSSSSs.....",
}

-- Ten columns by six rows: brows, two eye rows, nose, mouth, chin.
-- z stubble, r lips, g spectacle frame, e iris, n laugh line.
local FACES = {
  -- 0: stubble, heavy brows, narrow eyes.
  { "..HHH..HHH", "..EWE..EWE", "..s.....s.", "......ss..", "..zzMMMzz.", "...zzzzz.." },
  -- 1: long lashes, warm smile, rosy cheeks.
  { "...hh...hh", "..EEE..EEE", "..We....We", ".BB...s.BB", "...rrrr...", "....rr...." },
  -- 2: big round eyes and a wide grin.
  { "..hhh..hhh", "..EWE..EWE", "..EeE..EeE", "......s...", "...MWWWM..", "....MMM..." },
  -- 3: slanted almond eyes, small red mouth, a mole.
  { ".hhh....hh", "..EEEE..EE", "...We...We", "......s..K", ".....rr...", ".........." },
  -- 4: eyes closed in a laugh, open smile.
  { "..hhh..hhh", "...EE...EE", "..E..E.E.E", ".BBn..snBB", "...MrrrM..", "....MMM..." },
  -- 5: straight brows, square jaw, set mouth.
  { ".EEEE.EEEE", "..WE...WE.", "..ss...ss.", "......ss..", "....MMMM..", "..s.....s." },
  -- 6: spectacles, white brows and moustache, wrinkles.
  { "..XXX..XXX", ".gggg.gggg", ".gWEgggWEg", "..gg.ss.gg", ".nXXXXXXXn", "...x.MM.x." },
  -- 7: large bright eyes, tiny mouth.
  { "...h....h.", "..EEE..EEE", "..WEE..WEE", "..eWe..eWe", ".BB..s..BB", ".....rr..." },
  -- 8: full moustache, deep-set eyes, lined face.
  { "..HHHH.HHH", "..ss....ss", "..EW....EW", ".n....ss.n", "..HHHHHHH.", "....nMM..." },
  -- 10 to 15: more faces.
  { "...HH...HH", "..EE....EE", "..EWE..EWE", "......s...", "....MM....", ".........." },
  { "..hh....hh", ".hEEE.hEEE", "..eWe..eWe", ".BB..ss.BB", "...MrrM...", ".........." },
  { "..HHH..HHH", "..........", "..EEE..EEE", "......ss..", "..nMMMMn..", "....zz...." },
  { "...h....h.", "..We....We", "..Ee....Ee", "......s...", "...MWWM...", ".........." },
  { ".gggg.gggg", ".gWEggWEg.", ".gggg.gggg", "......ss..", "....rrr...", ".........." },
  { "..HH....HH", "..EE....EE", "...E.....E", ".z....ss.z", "..zMMMMz..", "..zzzzzz.." },
  -- 16 to 19: the seller and the homecomers.
  { ".hh.....hh", "h..h...h..", "..EE...EE.", "BBB.....BB", "..rWWWWr..", "...rrrr..." },
  { ".HHHH.HHHH", "..EE...EE.", ".s..s.s..s", "....ssss..", ".zMMWWMMz.", ".zzzzzzzz." },
  { "..........", ".EEEE.EEEE", ".EWeE.EWeE", ".EEEE.EEEE", "......s...", "....rr...." },
  { ".XXX...XXX", "XX......XX", "..s.E..E.s", ".nn.sss.nn", "..XXXXXX..", "...XXXX..." },
}

local function head(top)
  local rows = {}
  for _, r in ipairs(top) do rows[#rows + 1] = r end
  for _, r in ipairs(FACE) do rows[#rows + 1] = r end
  return rows
end

local HEADS = {
  cap = head({
    "..................",
    "......AAAAAA......",
    "....AADDDAAAAA....",
    "...AADDAAAAAAAA...",
    "...ADAAAAAAAAAaa..",
    "..aAAAAAAXXAAAAa..",
    "..aaaaaaaaaaaaaaaa",
    "..HhhhHHHaaaaaaaa.",
    "..HhGhHHhhHhhH....",
    "..HhhhHsSSSHsS....",
  }),
  short = head({
    ".......H..H.......",
    ".....HHhHHhHH.....",
    "...HHhhGGhhhhHH...",
    "..HhhGGhhhhGGhhH..",
    ".HhhGhhhhhhhhGhH..",
    ".HhhhhhHhhhhhhhhH.",
    "..HhhHhhhhHhhhhH..",
    ".HhhHhhHhhhHhhHh..",
    "..HhhhHsHhhsHhhH..",
    "..HhhHsSSHsSSHh...",
  }),
  bun = head({
    "..................",
    "......HHHHHH......",
    "....HHhhGGhhHH....",
    "..hhHhGGhhhhhhH...",
    ".hGhhhhhhhhGGhhH..",
    "hGhhHhhhhhhhhhhH..",
    "hhhHHhhhHhhhhhhhH.",
    "hhHHhhhHsHhhhhhhH.",
    ".HHhhhHsSSHHhhhH..",
    "..HhhHsSSSSSSHhH..",
  }),
  bob = head({
    "..................",
    "......HHHHHHH.....",
    "....HHhhhGGhhH....",
    "...HhhGGGhhhhhH...",
    "..HhGGhhhhhhhhhH..",
    "..HhhhhhhhhhAAhhH.",
    ".HhhhhhhhhhhaahhH.",
    ".HhhHhhhhHhhhhhhH.",
    ".HhhhHhhhhhhhhhhH.",
    ".HhhHsSSSSSSSSHhH.",
  }),
  peci = head({
    "..................",
    "..................",
    ".....KKKKKKKK.....",
    "....KHHHHhhHHK....",
    "....KHHHHHHHhhK...",
    "....KHHHHHHHHHK...",
    "...KKKKKKKKKKKKK..",
    "..xXxxsSSSSSSSs...",
    "..XxxsSSSSSSSSS...",
    "..xXxsSSssSSSss...",
  }),
  officer = head({
    "..................",
    ".....AAAAAAAA.....",
    "...AADDDDDAAAAA...",
    "..ADDAAAAAAAAAAA..",
    "..aAAAAAAYYAAAAa..",
    "...aaaaaaYyaaaaa..",
    "...YyYyYyYyYyYy...",
    "..HHKKKKKKKKKKKKK.",
    "..HhHHsSSSSSsKKK..",
    "..HhhHsSSSSSSSs...",
  }),
}

local HIJAB = {
  "..................",
  "......AAAAAA......",
  "....AADDDAAAAA....",
  "...ADDAAAAAAAAA...",
  "..ADAAAAAAAAAAAa..",
  "..AAAaaaaaaaaAAa..",
  ".AAAaXXsssssssAa..",
  ".AAaasSSSSSSSSaA..",
  ".AAaSSSSSSSSSSaa..",
  ".AAaSSSSSSSSSSaa..",
  ".AAaSSSSSSSSSSa...",
  ".AAaSSSSSSSSSSa...",
  ".AAaLSSSSSSSSSa...",
  ".AAAaSSSSSSSSa....",
  ".AAAAaaSSSSSaa....",
  "..AAAAaassaaAA....",
  "..AADAAAAAAAAAa...",
  "..aADAAAAAAAAAaa..",
}

HEADS.bald = head({
  "..................", "..................", "..................", "......SSSSSS......",
  "....SSSLLLSSSS....", "...SSSSLSSSSSSs...", "..sSSSSSSSSSSSSs..", "..HSSSSSSSSSSSs...",
  "..HHSSSSSSSSSSs...", "..HHsSSSSSSSSSs...",
})
HEADS.caping = head({
  "..................", "........yy........", "......yyYYyy......", "....yyYYYYYYyy....",
  "..yyYYyYYYyYYYyy..", "yyYYYYyYYYyYYYYYYy", "yyyyyyyyyyyyyyyyyy", "..HhsssssssssSs...",
  "..HhsSSSSSSSSSS...", "..HhsSSSSSSSSSS...",
})
HEADS.pony = head({
  "..................", "......HHHHHH......", "....HHhhGGhhHH....", "...HhhGGhhhhhhH...",
  "..AAhhhhhhhGhhhH..", ".HAAhhhhhhhhhhhH..", "HHHhhHhhhhHhhhhH..", "HH.HhhhHsHhhhhhH..",
  "H..HhhHsSSHhhhhH..", "...HhHsSSSSSSHhH..",
})

---------------------------------------------------------------- torsos (16 wide, 18 tall)

local TORSOS = {
  -- Open work jacket over a light shirt.
  jacket = {
    "......ssSs......",
    "....cCXssXCc....",
    "..ccCCCXXXCCCc..",
    ".cCDCCcXXXcCCDc.",
    ".cCDCCcXxXcCCDc.",
    ".cCCCCcXXXcCCCc.",
    ".cCCcccXxXcccCc.",
    ".cCCCCcXXXcCCCc.",
    ".cCCCCcXxXcDDCc.",
    ".cCCCCcXXXcccCc.",
    ".cCCcCcXxXcCCCc.",
    ".cCCcCcXXXcCCCc.",
    ".cCCCCcXXXcCCCc.",
    ".cccccccccccccc.",
    "..KyyyyYYyyyyK..",
    "..PPPPPPPPPPPP..",
    "................",
    "................",
  },
  -- Buttoned shirt with a pocket.
  shirt = {
    "......ssSs......",
    "....cXXssXXc....",
    "..cCCCXccXCCCc..",
    ".cCDCCCcDCCCCDc.",
    ".cCDCCCcDCCCCDc.",
    ".cCCCCCxDCCCCCc.",
    ".cCCCCCcDCcccCc.",
    ".cCCCCCcDCcDcCc.",
    ".cCCCCCxDCcccCc.",
    ".cCCcCCcDCCCCCc.",
    ".cCCcCCcDCCcCCc.",
    ".cCCCCCxDCCcCCc.",
    "..cCCCCcDCCCCc..",
    "..ccccccccccccc.",
    "..KOOOOYyOOOOK..",
    "..PPPPPPPPPPPP..",
    "................",
    "................",
  },
  -- Long tunic that falls over the legs.
  tunic = {
    "......aAAa......",
    "....cCAAAACc....",
    "..cCCCCAACCCCc..",
    ".cCDCCCCCCCCCDc.",
    ".cCDCCCCDCCCCDc.",
    ".cCCCCCCDCCCCCc.",
    ".cCCCcCCDCCcCCc.",
    ".cCCCcCCDCCcCCc.",
    "..cCCCCCDCCCCc..",
    "..cCCCCCDCCCCc..",
    "..cCCXCCDCCXCCc.",
    "..cCCCCCDCCCCCc.",
    ".cCCCCCCDCCCCCc.",
    ".cCCcCCCDCCCcCCc",
    ".cCCcCCCDCCCcCCc",
    ".cCXXCCXXCCXXCCc",
    ".cccccccccccccc.",
    "................",
  },
  -- Kitchen apron over a blouse.
  apron = {
    "......aAAa......",
    "....cCAAAACc....",
    "..cCCCACCACCCc..",
    ".cCDCCACCACCCDc.",
    ".cCDCXXXXXXCCDc.",
    ".cCCCXXXXXXCCCc.",
    ".cCCcXxxxxXcCCc.",
    ".cCCcXXXXXXcCCc.",
    "..cxxxxxxxxxxc..",
    "..cXXXXXXXXXXc..",
    "..cXXxxxxxXXXc..",
    "..cXXxXXXxXXXc..",
    "..cXXxxxxxXXXc..",
    "..cXXXXXXXXXXc..",
    "..cXxXXXXXXxXc..",
    "..cxxxxxxxxxxc..",
    "................",
    "................",
  },
  -- Station uniform: tie, epaulettes, badge.
  uniform = {
    "......ssSs......",
    "....cXXaaXXc....",
    ".YYCCCXaaXCCCYY.",
    ".cCDCCCaaCCCCDc.",
    ".cCDCCCaaCCCCDc.",
    ".cCCCCCaaCYYyCc.",
    ".cCCcccaaCyyyCc.",
    ".cCCcDcaaCCCCCc.",
    ".cCCcccaaCcccCc.",
    ".cCCCCCaYCCCCCc.",
    ".cCCCCCCYCCCCCc.",
    ".cCCCCCCYCCCCCc.",
    "..cCCCCCYCCCCc..",
    "..ccccccccccccc.",
    "..KOOOOYYOOOOK..",
    "..PPPPPPPPPPPP..",
    "................",
    "................",
  },
  -- Batik shirt: a repeating motif.
  batik = {
    "......ssSs......",
    "....cCCssCCc....",
    "..cCyCCccCCyCc..",
    ".cCyDyCcCCCyCyc.",
    ".cCCyCCcCyCCyCc.",
    ".cCyCCCxCCyCCCc.",
    ".cyDyCCcCyDyCyc.",
    ".cCyCCCcCCyCCCc.",
    ".cCCCyCxCCCCyCc.",
    ".cCCyDycCCCyDyc.",
    ".cCCCyCcCyCCyCc.",
    ".cyCCCCxyDyCCCc.",
    "..cCyCCcCyCCyc..",
    "..ccccccccccccc.",
    "..KCCyCCCyCCCK..",
    "..cccccccccccc..",
    "................",
    "................",
  },
  -- School uniform.
  school = {
    "......ssSs......",
    "....xXXssXXx....",
    "..xXXXXaaXXXXx..",
    ".xXXXXXaaXXXXXx.",
    ".xXXXXXaaXXXXXx.",
    ".xXXXXxaaXxxxXx.",
    ".xXXXXxaaXxaxXx.",
    ".xXXXXXaaXxxxXx.",
    ".xXXxXXXaXXXXXx.",
    "..xXXXXXXXXXXx..",
    "..xxxxxxxxxxxx..",
    "..CCCCCCCCCCCC..",
    "..cCCcCCcCCcCC..",
    ".cCCCcCCcCCcCCc.",
    ".cCDCcCDcCDcCDc.",
    ".cccccccccccccc.",
    "................",
    "................",
  },
}

-- Near arm, drawn over the torso: sleeve, cuff, hand.
local ARM = {
  ".kCCk.",
  "kCDCCk",
  "kCDCck",
  "kCDCck",
  "kCCCck",
  ".kCCck",
  ".kCCck",
  ".kCDck",
  ".kCCck",
  ".kccck",
  ".kSSsk",
  ".kSLsk",
  "..kskk",
}

local ARM_BENT = {
  ".kCCk.....",
  "kCDCCk....",
  "kCDCck....",
  "kCDCckkkk.",
  "kCCCCCCSLk",
  ".kccccsSSk",
  "..kkkkkkk.",
}

local ARM_UP = {
  ".kCCk.....",
  "kCDCCk.kk.",
  "kCDCckkSLk",
  "kCDCcCCSsk",
  "kCCCCCck..",
  ".kcccck...",
  "..kkkk....",
}

---------------------------------------------------------------- legs (16 wide, 17 tall)
-- P near leg, p far leg and shading.

local LEGS = {
  stand = {
    "..PPPPPPPPPPPP..", "..pPPPPppPPPPP..", "..pPPPp..pPPPP..", "..pPPPp..pPPPP..",
    "..pPPPp..pPPPP..", "..pPPp....pPPP..", "..pPPp....pPPP..", "..pPPp....pPPP..",
    "..pPPp....pPPP..", "..pPPp....pPPP..", "..pPPp....pPPP..", "..ppPp....ppPP..",
    "..pppp....pppp..", "..OOOo....OOOo..", ".OOOOoo...OOOOo.", ".OOOOOoo..OOOOoo",
    ".XXXXXXX..XXXXXX",
  },
  stepA = {
    "..PPPPPPPPPPPP..", "..pPPPPPPPPPPP..", "..pppPPp.PPPPP..", "..ppppp..pPPPP..",
    ".pppp.....pPPPP.", ".pppp.....pPPPP.", ".ppp.......pPPP.", "pppp.......pPPP.",
    "ppp.........pPPP", "ppp.........pPPP", "ppp.........pPPp", "pp..........pPPp",
    "OO..........pppp", "OOO.........OOOo", "OOOo........OOOO", ".OOo........OOOO",
    "..XX........XXXX",
  },
  pass = {
    "..PPPPPPPPPPPP..", "..pPPPPPPPPPPP..", "...pPPPPPPPPP...", "...ppPPPPPPp....",
    "....ppPPPPPp....", "....pppPPPPp....", "...pppp.PPPp....", "..pppp..PPPp....",
    "..ppp...PPPp....", "..OOp...PPPp....", "..OOO...PPPp....", "...OO...pPPp....",
    "........pppp....", "........OOOo....", "........OOOOo...", "........OOOOOo..",
    "........XXXXXX..",
  },
  stepB = {
    "..PPPPPPPPPPPP..", "..PPPPPPPPpppp..", "..PPPPP.pPPppp..", "..PPPPp..ppppp..",
    ".PPPPp.....pppp.", ".PPPPp.....pppp.", ".PPPp.......ppp.", "PPPp........pppp",
    "PPPp.........ppp", "PPPp.........ppp", "pPPp.........ppp", "pPPp..........pp",
    "pppp..........OO", "OOOo.........OOO", "OOOO........oOOO", "OOOO........oOO.",
    "XXXX........XX..",
  },
  -- Hips sit about 11 px up, matching the bench seat.
  sit = {
    "..PPPPPPPPPP....", "..pPPPPPPPPPPPP.", "..ppPPPPPPPPPPPp", "..pppppppppPPPPp",
    "..........ppPPPp", "..........ppPPPp", "..........ppPPPp", "..........ppPPPp",
    "..........ppPPPp", "..........ppPPPp", "..........ppPPPp", "..........ppPPpp",
    "..........OOOOOo", "..........OOOOOO", "..........XXXXXX",
  },
}

---------------------------------------------------------------- people

local PEOPLE = {
  -- 0: young man in a cap, work jacket.
  { head = "cap", torso = "jacket", A = "a85f48", a = "7e4238", D2 = "cf8a5e",
    C = "3f5f86", c = "2b3f5e", D = "6b8cb0", P = "4d4848", p = "34333b" },
  -- 1: woman in a long tunic and hijab.
  { head = "hijab", torso = "tunic", A = "c9a27a", a = "9c7a5c", D2 = "e4c9a2",
    C = "3f7d78", c = "2c5a5c", D = "68a69a", P = "3c4c67", p = "313e55", skirt = true },
  -- 2: student traveller with a backpack.
  { head = "short", torso = "shirt", A = "795b32", a = "4c3926", D2 = "a47a39",
    C = "6c8a5a", c = "496346", D = "92a96c", P = "64452f", p = "4c3926", pack = true },
  -- 3: woman with her hair tied up.
  { head = "bun", torso = "shirt", A = "d9b25a", a = "a47a39", D2 = "efd58a",
    C = "b56a4a", c = "854639", D = "d8906a", P = "3f4f6e", p = "2b3550" },
  -- 4: the bread seller.
  { head = "hijab", torso = "apron", A = "a8485a", a = "7a3146", D2 = "cf7080",
    C = "d9b25a", c = "a47a39", D = "efd58a", P = "4c3926", p = "34333b", skirt = true },
  -- 5: station officer.
  { head = "officer", torso = "uniform", A = "2b3550", a = "1c2238", D2 = "4a5a80",
    C = "354262", c = "222b45", D = "56688e", P = "273245", p = "1c2238" },
  -- 6: an older man in a peci and batik.
  { head = "peci", torso = "batik", A = "8b6440", a = "64452f", D2 = "ad8457",
    C = "7a4a36", c = "57321f", D = "a06a48", P = "5d6b58", p = "42503f", skirt = true, old = true },
  -- 7: school girl.
  { head = "bob", torso = "school", A = "b5544c", a = "7e3a38", D2 = "d8766a",
    C = "54708f", c = "3a5070", D = "7b96b4", P = "54708f", p = "3a5070", skirt = true },
  -- 8: the platform sweeper.
  { head = "cap", torso = "shirt", A = "6c8a5a", a = "496346", D2 = "92a96c",
    C = "c4763a", c = "8f5128", D = "e2985a", P = "4d4848", p = "34333b" },
  -- 9: a lanky office worker.
  { head = "bald", torso = "shirt", A = "5a6a8a", a = "3f4f6e", D2 = "8090b0",
    C = "b9c4d6", c = "8d9ab2", D = "e4eaf4", P = "3c3a44", p = "2b2a33" },
  -- 10: a mother out shopping.
  { head = "hijab", torso = "batik", A = "5a4a80", a = "40355e", D2 = "8674ae",
    C = "8f4a78", c = "6a3459", D = "b56c9c", P = "7a4a36", p = "57321f", skirt = true },
  -- 11: the drink seller.
  { head = "caping", torso = "apron", A = "3f7d78", a = "2c5a5c", D2 = "68a69a",
    C = "6c8a5a", c = "496346", D = "92a96c", P = "4c3926", p = "34333b" },
  -- 12: the gate officer.
  { head = "officer", torso = "uniform", A = "3f5a3c", a = "2c402a", D2 = "66885e",
    C = "6b6e54", c = "4a4d38", D = "8c9070", P = "3c3a2c", p = "2b2a20" },
  -- 13: a woman heading home.
  { head = "pony", torso = "tunic", A = "e9b95a", a = "bd8a3f", D2 = "ffdc8a",
    C = "c4586a", c = "933f52", D = "e88090", P = "34333b", p = "272630" },
  -- 14 to 17: passers-by.
  { head = "pony", torso = "shirt", A = "4f8a86", a = "36626a", D2 = "79aca0",
    C = "e6e2d4", c = "bdb8a8", D = "fffbee", P = "54708f", p = "3a5070" },
  { head = "caping", torso = "batik", A = "8b6440", a = "64452f", D2 = "ad8457",
    C = "3f5f86", c = "2b3f5e", D = "6b8cb0", P = "64452f", p = "4c3926", old = true },
  { head = "bald", torso = "jacket", A = "4d4848", a = "34333b", D2 = "756e68",
    C = "8f4a3c", c = "66332c", D = "bb6a56", P = "3f4f6e", p = "2b3550" },
  { head = "hijab", torso = "shirt", A = "d8d0bc", a = "aca48e", D2 = "f6f0de",
    C = "4f7a72", c = "385a54", D = "7aa89c", P = "4d4848", p = "34333b", skirt = true },
  -- 18: the nasi megono seller.
  { head = "bun", torso = "apron", A = "6a9a48", a = "47773f", D2 = "a4c25a",
    C = "a8485a", c = "7a3146", D = "cf7080", P = "3c4c67", p = "313e55", skirt = true },
  -- 19: home for the holidays, a carton in his arms and a full rucksack.
  { head = "cap", torso = "jacket", A = "4a6a8a", a = "34506c", D2 = "6b8cb0",
    C = "a8583c", c = "7e3a2a", D = "c87a58", P = "3a3a44", p = "282832", carry = "kardus" },
  -- 20: a young mother with bags of gifts.
  { head = "hijab", torso = "tunic", A = "d88a9a", a = "a85a70", D2 = "f0b0bc",
    C = "e6d8b0", c = "bda878", D = "fff0c8", P = "54708f", p = "3a5070", skirt = true, carry = "tas" },
  -- 21: an old man with a sack over his shoulder.
  { head = "peci", torso = "batik", A = "6b6e54", a = "4a4d38", D2 = "8c9070",
    C = "3f7d78", c = "2c5a5c", D = "68a69a", P = "4c3926", p = "34333b", old = true, carry = "karung" },
}

-- Skin: base, shade, light.
local TONES = {
  { "f4c69e", "c49278", "f4dfc6" }, { "e2ab7c", "b07a58", "f0c59a" },
  { "c98d62", "9c6646", "dfa87a" }, { "f7d2b0", "d09c80", "fbe8d6" },
}
local TRAITS = {
  { tone = 2, act = "smoke" },
  { tone = 1, act = "phone", seated = true },
  { tone = 2, act = "drink" },
  { tone = 4, act = "read", seated = true },
  { tone = 1, act = "fan" },
  { tone = 3, act = "watch" },
  { tone = 2, act = "newspaper", seated = true },
  { tone = 4, act = "phone" },
  { tone = 3, act = "sweep" },
  { tone = 4, face = 10 }, { tone = 2, act = "haggle", face = 11 }, { tone = 3, face = 12 },
  { tone = 1, act = "watch", face = 9 }, { tone = 4, face = 13 },
  { tone = 2, act = "pet", face = 2 }, { tone = 3, face = 15 }, { tone = 1, face = 14 }, { tone = 2, face = 8 },
  { tone = 2, act = "fan", face = 16 }, { tone = 3, face = 17 }, { tone = 1, face = 18 }, { tone = 2, face = 19 },
}

if KIT then PEOPLE, TRAITS = KIT.people, KIT.traits end
local ACTIVITIES = {}

local img, pal

local function px(x, y, c)
  if x >= 0 and y >= 0 and x < img.width and y < img.height then img:drawPixel(x, y, c) end
end

local function stamp(rows, ox, oy, map)
  for j, row in ipairs(rows) do
    for i = 1, #row do
      local ch = row:sub(i, i)
      if ch == "k" then px(ox + i - 1, oy + j - 1, pal.K)
      elseif ch ~= "." then
        local key = map and map[ch] or ch
        local colour = pal[key]
        assert(colour, "no colour for " .. ch)
        px(ox + i - 1, oy + j - 1, colour)
      end
    end
  end
end

-- With short sleeves the arm is bare from the elbow down.
local function sleeve(rows, p)
  if not p.short then return rows end
  local out = {}
  for j, row in ipairs(rows) do
    out[j] = j < 4 and row or row:gsub("[CD]", "S"):gsub("c", "s")
  end
  return out
end

-- Shorts end at the knee; sandals show the foot.
local function legs(name, p)
  local out = {}
  for j, row in ipairs(LEGS[name]) do
    if p.shorts and j > 6 then row = row:gsub("P", "S"):gsub("p", "s") end
    if p.sandals then row = row:gsub("O", "S"):gsub("o", "s"):gsub("X", "y") end
    out[j] = row
  end
  if p.small then for _ = 1, 4 do table.remove(out, 8) end end
  return out
end

local function outline()
  local edge = {}
  for y = 0, img.height - 1 do for x = 0, img.width - 1 do
    if app.pixelColor.rgbaA(img:getPixel(x, y)) == 0 then
      for _, d in ipairs({ { 1, 0 }, { -1, 0 }, { 0, 1 }, { 0, -1 } }) do
        local nx, ny = x + d[1], y + d[2]
        if nx >= 0 and ny >= 0 and nx < img.width and ny < img.height
            and app.pixelColor.rgbaA(img:getPixel(nx, ny)) > 0 then
          edge[#edge + 1] = { x, y }
          break
        end
      end
    end
  end end
  for _, e in ipairs(edge) do px(e[1], e[2], pal.K) end
end

-- Cloth or hair streaming behind, the same wind that moves Raka.
local function streamer(x, y, length, lift, fill, shade)
  for n = 1, length do
    local yy = y + math.floor(lift * n / 4 + 0.5)
    px(x - n, yy, fill); px(x - n, yy + 1, n < length and shade or fill)
    if n < length - 1 then px(x - n, yy + 2, shade) end
  end
end

local GUST = { 2, 4, 5, 3 }

local function rect(x, y, w, h, c)
  for j = y, y + h - 1 do for i = x, x + w - 1 do px(i, j, c) end end
end

local function line(x0, y0, x1, y1, c)
  local steps = math.max(math.abs(x1 - x0), math.abs(y1 - y0), 1)
  for i = 0, steps do
    px(math.floor(x0 + (x1 - x0) * i / steps + 0.5), math.floor(y0 + (y1 - y0) * i / steps + 0.5), c)
  end
end

local function features(p, top, blink)
  local rows = FACES[p.face]
  local oy = top + (p.head == "hijab" and 9 or 11)
  if blink then
    local lid = rows[2]:gsub("[^E]", "."):gsub("E", "E")
    rows = { rows[1], "..........", lid, rows[4], rows[5], rows[6] }
  end
  local extra = { z = hex("8a6a62"), r = hex("b5544c"), g = hex("5a5560"), e = hex("6a4a34"), n = pal.s }
  for k, v in pairs(extra) do pal[k] = v end
  stamp(rows, 20, oy)
end

-- What the near arm is doing while the person is busy. Returns false if it just hangs.
local function activity(p, top, step)
  local kind = p.act
  local ink, white, pale = pal.K, hex("f3ead7"), hex("c9c1ae")
  if ACTIVITIES[kind] then return ACTIVITIES[kind](p, top, step, pal) end
  if kind == "smoke" then
    if step == 1 or step == 2 then
      stamp(sleeve(ARM_UP, p), 18, top + 17)
      local mx = step == 2 and 29 or 30
      line(mx, top + 18, mx + 3, top + 18, white)
      px(mx + 4, top + 18, step == 2 and hex("ff9a3c") or hex("b5544c"))
    else
      stamp(sleeve(ARM, p), 17, top + 19)
      line(21, top + 31, 25, top + 31, white); px(26, top + 31, hex("b5544c"))
    end
  elseif kind == "drink" then
    if step == 1 or step == 2 then
      stamp(sleeve(ARM_UP, p), 18, top + 17)
      local tip = step == 2 and 3 or 0
      rect(29, top + 15 - tip, 4, 7, hex("8fc6d6")); rect(29, top + 15 - tip, 4, 2, hex("36626a"))
    else
      stamp(sleeve(ARM, p), 17, top + 19)
      rect(19, top + 30, 4, 7, hex("8fc6d6")); rect(19, top + 29, 4, 2, hex("36626a"))
    end
  elseif kind == "phone" then
    stamp(sleeve(ARM_BENT, p), 18, top + 19)
    rect(27, top + 19, 5, 8, ink); rect(28, top + 20, 3, 5, hex("a8e0e0"))
    px(28 + step % 3, top + 21 + step % 2, hex("f3ead7"))
  elseif kind == "read" then
    stamp(sleeve(ARM_BENT, p), 18, top + 20)
    local open = step == 2
    rect(25, top + 20, 11, 8, pal.A); rect(26, top + 21, 9, 6, white)
    line(30, top + 21, 30, top + 26, pale)
    for j = 22, 25, 2 do line(27, top + j, 29, top + j, pale); line(31, top + j, 33, top + j, pale) end
    if open then line(30, top + 21, 34, top + 17, white); line(31, top + 21, 34, top + 19, pale) end
  elseif kind == "newspaper" then
    local lift = step == 1 and 1 or 0
    local oy = top + 17 - lift
    rect(23, oy, 17, 15, ink); rect(24, oy + 1, 15, 13, white)
    rect(25, oy + 2, 13, 2, hex("4d4848")); rect(25, oy + 5, 6, 4, pale)
    for j = 5, 12, 2 do line(32, oy + j, 37, oy + j, pale) end
    for j = 10, 12, 2 do line(25, oy + j, 30, oy + j, pale) end
    if step == 2 then line(31, oy + 1, 36, oy - 3, white); line(31, oy + 2, 36, oy - 1, pale) end
    stamp(sleeve(ARM_BENT, p), 16, top + 23)
  elseif kind == "fan" then
    stamp(sleeve(ARM_BENT, p), 18, top + 19)
    local tilt = ({ -4, -1, 2, -1 })[step + 1]
    local cx, cy = 29, top + 23
    for i = -5, 5 do
      line(cx, cy, cx + i + 4, cy - 8 + tilt + math.abs(i) // 2, (i % 2 == 0) and hex("d9b25a") or hex("a47a39"))
    end
  elseif kind == "watch" then
    if step == 0 then stamp(sleeve(ARM, p), 17, top + 19)
    else
      stamp(sleeve(ARM_BENT, p), 18, top + 18)
      rect(24, top + 21, 2, 3, hex("e9b95a")); px(24, top + 22, white)
      if step == 2 then px(25, top + 20, white) end
    end
  elseif kind == "haggle" then
    if step == 0 or step == 2 then
      stamp(sleeve(ARM_BENT, p), 18, top + 19)
    else
      stamp(sleeve(ARM_UP, p), 19, top + 17)
      px(30, top + 15, pale); px(32, top + 17, pale)
    end
  elseif kind == "pet" then
    local dip = ({ 0, 1, 2, 1 })[step + 1]
    for k = -1, 1 do line(22, top + 21 + k, 34, top + 20 + dip + k, pal.C) end
    line(22, top + 23, 34, top + 22 + dip, pal.c)
    rect(35, top + 19 + dip, 4, 3, pal.S); px(39, top + 20 + dip, pal.S); line(35, top + 22 + dip, 38, top + 22 + dip, pal.s)
  elseif kind == "sweep" then
    local reach = ({ 0, 4, 7, 3 })[step + 1]
    line(24, top + 22, 33 + reach, 57, hex("64452f")); line(25, top + 22, 34 + reach, 57, hex("8b6440"))
    for i = -4, 4 do line(34 + reach, 57, 34 + reach + i, 63, (i % 2 == 0) and hex("c9a25a") or hex("8f7038")) end
    line(31 + reach, 58, 37 + reach, 58, hex("b5544c"))
    stamp(sleeve(ARM_BENT, p), 18, top + 19)
    if step == 2 then px(40 + reach, 61, pale); px(42 + reach, 59, pale) end
  else
    return false
  end
  return true
end

local function draw(p, pose, step)
  local acting = pose == "act"
  local sit = pose == "sit" or (acting and p.seated)
  local breathe = (pose == "walk") and (step % 2) or ((step == 2 or step == 3) and 1 or 0)
  local drop = sit and 6 or 0
  if p.old and not sit then drop = 2 end
  if p.small and not sit then drop = 4 end
  local top = 13 + drop + breathe
  local gust = GUST[step + 1]

  if p.pack and not sit then
    stamp({ ".AAAa", "AD2AAa", "AAAAAa", "AAaaAa", "AAAAAa", "AaAAaa", "AAAAaa", "AAAAaa", ".aaaa" }, 12, top + 19, { ["2"] = "A" })
  end
  if p.head == "bun" or p.head == "bob" then streamer(18, top + 11, gust, 1, pal.h, pal.H) end
  if p.head == "hijab" then streamer(18, top + 17, gust + 2, 2, pal.A, pal.a) end

  -- Far arm, peeking out behind the chest.
  local swing = pose == "walk" and ({ 3, 0, -3, 0 })[step + 1] or 0
  stamp(sleeve(ARM, p), 24 - swing, top + 19, { C = "c", D = "c", c = "c", S = "s", L = "s" })

  local hips = sit and 49 or (p.small and 51 or 47)
  if sit then
    stamp(legs("sit", p), 17, 49)
  else
    local name = pose == "walk" and ({ "stepA", "pass", "stepB", "pass" })[step + 1] or "stand"
    stamp(legs(name, p), 16, hips)
    if p.skirt then
      -- Long skirt or sarong, swaying with each step and the wind.
      local sway = pose == "walk" and ({ 1, 0, -1, 0 })[step + 1] or (gust > 3 and -1 or 0)
      for j = 0, p.small and 8 or 12 do
        local half = 6 + j // 4
        local cx = 23 + (j > 6 and sway or 0)
        for i = -half, half do
          local c = pal.P
          if i == -half or i == half - 3 or i == 1 then c = pal.p end
          if (p.old or p.sarong) and (j % 4 == 1 or (i + 16) % 5 == 0) then c = pal.p end
          if j == 12 then c = pal.p end
          px(cx + i, hips + j, c)
        end
      end
    end
  end

  -- What they brought home, the part that rides behind them.
  if p.carry == "kardus" or p.carry == "tas" then
    local big = p.carry == "kardus" and 0 or 3
    rect(8 + big, top + 14, 13 - big, 24 - big, pal.K); rect(9 + big, top + 15, 11 - big, 22 - big, hex("5a6b46"))
    rect(10 + big, top + 27, 9 - big, 8, hex("46543a")); rect(9 + big, top + 15, 11 - big, 3, hex("7a8c5c"))
    rect(8 + big, top + 10, 12 - big, 5, pal.K); rect(9 + big, top + 11, 10 - big, 3, hex("b5544c"))
    rect(14, top + 27, 3, 2, hex("e9b95a"))
  elseif p.carry == "karung" then
    for j = 0, 17 do
      local half = j < 3 and 3 + j or (j > 14 and 8 - (j - 14) or 8)
      rect(14 - half, top + 8 + j, half * 2, 1, j % 4 == 0 and hex("bda878") or hex("d8c496"))
    end
    line(17, top + 9, 27, top + 20, hex("8a7a52"))
  end
  stamp(TORSOS[p.torso], 16, top + 16)
  local busy = acting
  if p.carry == "kardus" then
    -- a carton of instant noodles, tied with raffia, hugged to the chest
    rect(22, top + 25, 19, 15, pal.K); rect(23, top + 26, 17, 13, hex("c99a5a"))
    rect(23, top + 26, 17, 3, hex("e0b878")); rect(25, top + 30, 13, 6, hex("c8483c"))
    for i, dots in ipairs({ { 0, 1, 2, 3, 4 }, { 0, 2, 4 }, { 0, 2, 4 } }) do
      for _, d in ipairs(dots) do px(29 + d, top + 30 + i, hex("fff0c4")) end
    end
    line(31, top + 25, 31, top + 39, hex("5a8ac8")); line(22, top + 37, 40, top + 37, hex("5a8ac8"))
    stamp(sleeve(ARM_BENT, p), 19, top + 24)
  elseif not busy then
    stamp(sleeve(ARM, p), 17 + swing, top + 19)
    if (p.carry == "tas" and not p.satchel) or p.carry == "karung" then
      local hx = 17 + swing
      rect(hx - 1, top + 33, 12, 12, pal.K); rect(hx, top + 34, 10, 10, p.carry == "tas" and hex("e9b95a") or hex("7a5636"))
      rect(hx + 1, top + 37, 8, 3, p.carry == "tas" and hex("c8483c") or hex("a9764c"))
      line(hx + 2, top + 33, hx + 4, top + 30, pal.K); line(hx + 7, top + 33, hx + 4, top + 30, pal.K)
    end
  end
  local headRows = p.head == "hijab" and HIJAB or HEADS[p.head]
  stamp(headRows, 15, top)

  local blink = pose ~= "walk" and step == 3
  features(p, top, blink)
  if p.head == "short" or p.head == "cap" then
    for n = 0, gust - 2 do px(16 - n, top + 7, pal.H); px(16 - n, top + 8, pal.h) end
  end
  if p.torso == "jacket" or p.torso == "shirt" or p.torso == "batik" then
    if not sit and gust > 2 then streamer(18, top + 28, gust - 1, -1, pal.C, pal.c) end
  end
  if busy then activity(p, top, step) end
  outline()
end

if KIT then
  KIT.extend(HEADS, head, FACES, TORSOS, ACTIVITIES, {
    px = px, rect = rect, line = line, hex = hex, sleeve = sleeve, stamp = stamp,
    ARM = ARM, ARM_BENT = ARM_BENT, ARM_UP = ARM_UP, HIJAB = HIJAB, features = features, outline = outline,
  })
end

local s = Sprite(48, 64)
s.layers[1].name = "people"
local frame = 0
for n, p in ipairs(PEOPLE) do
  pal = {}
  for k, v in pairs(BASE) do pal[k] = hex(v) end
  local trait = TRAITS[n]
  p.face, p.act, p.seated = trait.face or n, trait.act, trait.seated
  local tone = TONES[trait.tone]
  pal.S, pal.s, pal.L = hex(tone[1]), hex(tone[2]), hex(tone[3])
  for _, k in ipairs({ "A", "a", "C", "c", "D", "P", "p" }) do pal[k] = hex(p[k]) end
  pal.D2 = hex(p.D2)
  -- Highlights on caps and hijabs use the accessory's own light tone.
  local accessoryLight = pal.D2
  for _, spec in ipairs({ { "idle", 500 }, { "walk", 160 }, { "sit", 650 }, { "act", 420 } }) do
    local first = frame + 1
    for step = 0, 3 do
      frame = frame + 1
      if frame > 1 then s:newEmptyFrame(frame) end
      img = Image(48, 64)
      local clothLight = pal.D
      if KIT and KIT.draw and KIT.draw(p, spec[1], step, pal) then
        outline()
      else
        draw(p, spec[1], step)
      end
      -- D inside a head grid means the accessory, not the shirt.
      if p.head == "cap" or p.head == "officer" or p.head == "hijab" then
        local top = 13 + ((spec[1] == "sit" or (spec[1] == "act" and p.seated)) and 6 or 0)
        for y = 0, top + 6 do for x = 0, 47 do
          if img:getPixel(x, y) == clothLight then img:drawPixel(x, y, accessoryLight) end
        end end
      end
      s:newCel(s.layers[1], frame, img, Point(0, 0))
      s.frames[frame].duration = spec[2] / 1000
    end
    s:newTag(first, frame).name = "person" .. (n - 1) .. "_" .. spec[1]
  end
end
s:saveAs(PATH)
print("made " .. PATH .. " with " .. frame .. " frames")
