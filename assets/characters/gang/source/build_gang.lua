-- The five young men of the alley, each cut from his own figure on the reference sheet and
-- finished here: face, a plain star in place of the lettering, legs in motion. Never
-- overwrites gang.aseprite; after this that file is the source of truth.
--   Aseprite.exe -b --script-param dir=<this folder> --script build_gang.lua

local DIR = app.params["dir"]
assert(DIR, "pass --script-param dir=<source folder>")
local OUT = app.fs.joinPath(DIR, "gang.aseprite")
if app.fs.isFile(OUT) then print("kept existing gang") return end
local R = dofile(app.fs.joinPath(DIR, "../../shared/from_reference.lua"))
local F = dofile(app.fs.joinPath(DIR, "../../shared/figure.lua"))
F.use(R)

local sheet = R.open(app.fs.joinPath(DIR, "../reference/gang_reference.png"))
local INK = R.hex("100c18")
local C = { k = INK, s = R.hex("e6a681"), d = R.hex("b87858"), w = R.hex("f4eef2"), e = INK, b = R.hex("2a2030"), o = R.hex("5c2430"),
  t = R.hex("fbf7f4"), S = R.hex("cdbfe0"), P = R.hex("9d8cba"), n = R.hex("2c2440"), c = R.hex("d8b45c") }
local STAR = { "...S...", "...S...", "SSSSSSS", ".SSSSS.", "..SSS..", ".SS.SS.", ".P...P." }

-- left: where the cut is set down; face {x, y}; mouths are rows of the same width.
local GUYS = {
  { "ketua", { 50, 414, 90, 116 }, 0.485, 10, neck = 25, hip = 47, half = 4.6, cx = 24,
    star = { 22, 33 }, at = { 19, 18 },
    open = { "dbbsssssbbd", "dsbbsssbbsd", "sswessseWss", "sssssdsssss" }, blink = { "dbbsssssbbd", "dsbbsssbbsd", "ssbbsssbbss", "sssssdsssss" },
    mouths = { calm = { ".sktttttks.", "..skkkkks.." }, talk = { ".skoootks..", "..skkkks..." }, laugh = { ".ktttttttk.", ".skooooks.." } } },
  { "tudung", { 160, 533, 90, 105 }, 0.5, 13, neck = 30, hip = 49, half = 3.8, cx = 24,
    star = { 23, 36 }, at = { 30, 21 },
    open = { "nbbb", "ssws", "sses" }, blink = { "nbbb", "ssss", "sbbs" },
    mouths = { calm = { "dsss", "dskk" }, talk = { "dsss", "dsoo" }, laugh = { "dstt", "dsoo" } } },
  { "selempang", { 290, 533, 90, 105 }, 0.5, 14, neck = 30, hip = 49, half = 3.8, cx = 24,
    at = { 28, 21 },
    open = { "sbbssbbs", "swesswes", "ssssdsss" }, blink = { "sbbssbbs", "ssssssss", "sbbssbbs" },
    mouths = { calm = { "ssssosss", "dsssssss" }, talk = { "ssskooss", "dssskkss" }, laugh = { "ssktttks", "dsskooks" } } },
  { "kalung", { 405, 533, 90, 105 }, 0.5, 14, neck = 29, hip = 49, half = 3.8, cx = 24, pale = true,
    at = { 27, 21 },
    open = { "sbbssbbs", "sewssews", "ssssdsss" }, blink = { "sbbssbbs", "ssssssss", "sbbssbbs" },
    mouths = { calm = { "ssssooss", "dsssssss" }, talk = { "sssskoks", "dssskkss" }, laugh = { "ssktttks", "dsskooks" } } },
  { "abu", { 525, 533, 90, 105 }, 0.5, 9, neck = 28, hip = 49, half = 4.4, cx = 24, arm = true,
    at = { 22, 20 },
    open = { "bbbssbbbs", "sswesswes", "sssssdsss" }, blink = { "bbbssbbbs", "sssssssss", "ssbbssbbs" },
    mouths = { calm = { "ssssssoos", "dssssssss" }, talk = { "sssskooks", "dsssskkss" }, laugh = { "sssktttks", "dssskooks" } } },
}

local cuts = {}
for i, guy in ipairs(GUYS) do cuts[i] = R.cut(sheet, table.unpack(guy[2])) end
local palette = R.palette(cuts, 32)
local tags = {}

for i, guy in ipairs(GUYS) do
  local base = F.place(R.reduce(cuts[i], guy[3], palette, INK), guy[4])
  -- Daylight between the legs is backdrop, not trousers.
  for y = guy.hip + 1, 59 do for x = 0, 47 do
    local c = F.get(base, x, y)
    if c and R.luma(c) > 170 then base[y * F.W + x] = nil end
  end end
  if guy.pale then
    for y = 18, 33 do for x = 20, 40 do
      local c = F.get(base, x, y)
      if c and R.luma(c) > 120 then F.set(base, x, y, y > 29 and C.d or C.s) end
    end end
    -- The chain round his neck.
    for _, p in ipairs({ { 25, 31 }, { 26, 33 }, { 27, 34 }, { 28, 35 }, { 29, 34 }, { 30, 33 }, { 31, 31 } }) do F.set(base, p[1], p[2], C.w) end
  end
  -- Odd pale specks left on the face.
  for y = guy.at[2], guy.at[2] + 8 do for x = guy.at[1] - 2, guy.at[1] + 9 do
    local c = F.get(base, x, y)
    if c and R.luma(c) > 178 then F.set(base, x, y, C.s) end
  end end
  if guy.star then
    local x, y = guy.star[1], guy.star[2]
    for j = -1, 8 do for k = -2, 8 do
      local c = F.get(base, x + k, y + j)
      if c and R.luma(c) > 55 then F.set(base, x + k, y + j, C.n) end
    end end
    F.stamp(base, STAR, x, y, C)
  end
  local arm
  if guy.arm then
    -- The pointing arm is kept for the "point" pose and left off the rest.
    arm = F.blank()
    F.copy(arm, base, function() return true end)
    for y = 30, 48 do
      local edge = y < 42 and 33 or 32
      for x = edge + 1, 47 do base[y * F.W + x] = nil end
      if F.get(base, edge, y) then F.set(base, edge, y, INK) end
    end
  end
  local legs = { light = R.hex("5a5c8e"), mid = R.hex("454474"), dark = R.hex("302d54"), ink = INK, shoe = R.hex("221c30"), sole = R.hex("d8cfe0"),
    cx = guy.cx, hip = guy.hip, half = guy.half }
  local function pose(o)
    local g, from = F.blank(), o.arm or base
    local dx, dy = o.dx or 0, o.dy or 0
    local hx, hy = dx + (o.hx or 0), dy + (o.hy or 0)
    if o.phase then F.legs(g, o.phase, 8, 4, legs)
    else F.copy(g, base, function(_, y) return y >= guy.hip end) end
    F.copy(g, from, function(_, y) return y >= guy.neck and y < guy.hip + 2 end, dx, dy)
    F.copy(g, from, function(_, y) return y < guy.neck end, hx, hy)
    local rows = {}
    for _, r in ipairs(o.blink and guy.blink or guy.open) do rows[#rows + 1] = r:gsub("W", "w") end
    for _, r in ipairs(guy.mouths[o.mouth or "calm"]) do rows[#rows + 1] = r end
    F.stamp(g, rows, guy.at[1] + hx, guy.at[2] + hy, C)
    if o.scratch then
      -- One hand up behind the ear, in his own sleeve.
      local sleeve = F.get(base, guy.cx - 5, guy.neck + 10)
      if not sleeve or R.luma(sleeve) < 40 then sleeve = R.hex("454474") end
      local ex, ey = guy.at[1] - 5 + hx, guy.at[2] + 1 + hy + o.scratch
      F.limb(g, guy.cx - 5 + dx, guy.neck + 8 + dy, ex - 4, guy.neck + 3 + dy, 1, sleeve, INK)
      F.limb(g, ex - 4, guy.neck + 2 + dy, ex - 1, ey + 3, 1, sleeve, INK); F.limb(g, ex, ey, ex, ey + 1, 1, C.s, INK)
    end
    return g
  end
  local walk = {}
  for n = 0, 7 do walk[n + 1] = pose({ phase = n / 8, dy = (n % 4 == 1 or n % 4 == 2) and 0 or 1 }) end
  local name = guy[1]
  tags[#tags + 1] = { name .. "_idle", 0.3, { pose({}), pose({}), pose({ dy = 1 }), pose({ dy = 1 }), pose({ blink = true }) } }
  -- Four half-strides of 8 pixels at 42 pixels a second: the feet stay where they land.
  tags[#tags + 1] = { name .. "_walk", 0.095, walk }
  tags[#tags + 1] = { name .. "_talk", 0.17, { pose({ mouth = "talk" }), pose({ hy = 1 }), pose({ mouth = "talk", hx = 1 }), pose({}) } }
  tags[#tags + 1] = { name .. "_laugh", 0.13, { pose({ mouth = "laugh" }), pose({ mouth = "laugh", dy = 1, blink = true }), pose({ mouth = "laugh", hx = -1 }), pose({ mouth = "laugh", dy = 1, blink = true }) } }
  tags[#tags + 1] = { name .. "_react", 0.14, { pose({ mouth = "talk", hx = -1, dy = -1 }), pose({ mouth = "talk", hx = -1, dx = -1 }) } }
  tags[#tags + 1] = { name .. "_bingung", 0.2, { pose({ scratch = 0, hx = 1 }), pose({ scratch = 1, hx = 1 }), pose({ scratch = 0, hx = 1, blink = true }), pose({ scratch = 1, mouth = "talk" }) } }
  if arm then tags[#tags + 1] = { name .. "_point", 0.22, { pose({ arm = arm, mouth = "talk" }), pose({ arm = arm }) } } end
end
F.save(OUT, "gang", tags)
