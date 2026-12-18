-- Fillya, cut from her reference sheet and finished by hand here: face, glasses, skin, legs
-- in motion. Never overwrites fillya.aseprite; after this that file is the source of truth.
--   Aseprite.exe -b --script-param dir=<this folder> --script build_fillya.lua

local DIR = app.params["dir"]
assert(DIR, "pass --script-param dir=<source folder>")
local OUT = app.fs.joinPath(DIR, "fillya.aseprite")
if app.fs.isFile(OUT) then print("kept existing fillya") return end
local R = dofile(app.fs.joinPath(DIR, "../../shared/from_reference.lua"))
local F = dofile(app.fs.joinPath(DIR, "../../shared/figure.lua"))
F.use(R)

local sheet = R.open(app.fs.joinPath(DIR, "../reference/fillya_reference.png"))
local INK = R.hex("100c18")
local SKIN, SHADE = R.hex("f6cfb8"), R.hex("cf998c")
local standing = R.cut(sheet, 40, 815, 96, 164)
local palette = R.palette({ standing }, 24)
local base = F.place(R.reduce(standing, 0.345, palette, INK), 12)

local C = { k = INK, s = SKIN, d = SHADE, R = R.hex("6d5c98"), w = R.hex("fbf4f6"), e = R.hex("1e1434"), b = R.hex("eea69c"),
  m = R.hex("a8505a"), o = R.hex("6c2838"), H = R.hex("3a2a52"), h = R.hex("553c74"), l = R.hex("7a5c9c"),
  t = R.hex("f4eef2"), g = R.hex("c9bccc"), j = R.hex("3a3450"), J = R.hex("4c4666"), n = R.hex("262038") }

-- Her hands and neck came out as pale as the shirt: left of the shirt, pale means skin.
for y = 24, 52 do for x = 0, 47 do
  local c = F.get(base, x, y)
  if c and R.luma(c) > 150 and (x < 25 or y > 43) then F.set(base, x, y, c[1] > 215 and SKIN or SHADE) end
end end

local TOP = 64
for i in pairs(base) do TOP = math.min(TOP, i // F.W) end
local FX, FY = 23, TOP + 11

-- Eleven wide, under the fringe. Two lines change with the mood: the eyes and the mouth.
local EYES = {
  open = { "sRweRRRweRk", "dRweRsRweRk" },
  shut = { "sRssRRRssRk", "dReeRsReeRk" },
  wide = { "sRwwRRRwwRk", "dRweRsRweRk" },
}
local MOUTHS = { calm = "..dsssmmsk.", talk = "..dssommsk.", open = "..dssoossk.", smile = "..dsbmmmbk.", pout = "..bbsmmsbk." }
local function face(g, eyes, mouth, dx, dy)
  local e = EYES[eyes]
  F.stamp(g, { "HhHsHhssHHk", "Hsssssssshk", "sRRRRsRRRRk", e[1], e[2], "dsRRRsRRRsk", ".sbsssssbsk", MOUTHS[mouth], "...ddsssk..", "....kkkk..." },
    FX + (dx or 0), FY + (dy or 0), C)
end

local HIP, NECK = 45, FY + 9
local LEGS = { light = R.hex("7c7a8c"), mid = R.hex("625f72"), dark = R.hex("484558"), ink = INK, shoe = R.hex("6a5560"), sole = R.hex("a08c92"),
  cx = 24, hip = HIP, half = 3.4, toe = 4 }

local function hand_up(g, dx, dy, high)
  local y = 33 - (high and 5 or 0) + (dy or 0)
  F.limb(g, 25 + dx, 39 + (dy or 0), 31 + dx, y + 3, 1, C.J, INK)
  F.limb(g, 32 + dx, y, 32 + dx, y + 1, 1, SKIN, INK)
end

-- Half of her in motion: leaning into it, knees up, arms going. `hold` gives the far hand to
-- whoever leads her; i runs from 0 to count - 1.
local SLEEVE = { R.hex("5c557c"), C.j, C.n, cuff = C.n, skin = { SKIN, SKIN, SHADE } }
local FAR_SLEEVE = { C.j, C.n, C.n, cuff = INK, skin = { SHADE, SHADE, SHADE } }
local TROUSERS = { light = LEGS.light, mid = LEGS.mid, dark = LEGS.dark, ink = INK, shoe = LEGS.shoe, sole = LEGS.sole, thick = 2.5 }
local function moving(i, count, way, o)
  local g, phase = F.blank(), i / count
  local a = phase * 2 * math.pi
  local running = way == F.RUN
  -- Lowest as a foot takes the weight, highest between two steps.
  local dy = (running and 2 or 0) + math.floor((running and 1.1 or 0.6) * math.cos(2 * a - 2.2) + 0.5)
  local lean = running and 0.17 or 0.04
  local function slant(y) return math.floor((HIP + 1 - y) * lean + 0.5) end
  local sx, sy = 23 + slant(35), 36 + dy
  local swing = math.cos(a)
  local far_x, far_y = 29 + slant(35), 36 + dy
  if o.hold then
    F.sleeve(g, far_x, far_y, 24 + F.HOLD.reach + 2, F.HOLD.y[i + 1], FAR_SLEEVE, INK, 1, 6.5, 7, "clasp")
  elseif running then
    F.sleeve(g, far_x, far_y, far_x + 3 + swing * 6, far_y + 6 - swing * 2, FAR_SLEEVE, INK, 1)
  else
    F.sleeve(g, far_x - 1, far_y, far_x - 1 + swing * 4, far_y + 10, FAR_SLEEVE, INK, 1)
  end
  F.stride_leg(g, way, phase + 0.5, 26, HIP + 1 + dy, TROUSERS, true)
  -- Her bag bounces a moment after she does.
  local bag = math.floor(1.2 * math.cos(2 * a - 3.4) + 0.5)
  F.copy(g, base, function(x, y) return x < 22 and y >= 44 and y <= 51 and x > 15 end, running and -1 or 0, dy + bag)
  F.stride_leg(g, way, phase, 24, HIP + 1 + dy, TROUSERS, false)
  for y = NECK, HIP + 1 do for x = 0, F.W - 1 do
    local c = F.get(base, x, y)
    if c and x >= 18 and not (y > 42 and x < 20) then
      -- Where her hand and the bag hung there is only coat now.
      if y > 41 and x < 27 and R.luma(c) > 75 then c = C.j end
      F.set(g, x + slant(y), y + dy, c)
    end
  end end
  local nod = math.floor(0.7 * math.cos(2 * a - 2.9) + 0.5)
  local hx, hy = slant(NECK), dy + (running and nod or 0)
  -- Loose hair trails, and follows her up and down late and gently.
  local trail, rise = running and -2 or 0, math.floor(1.1 * math.cos(2 * a - 4.0) + 0.5)
  F.copy(g, base, function(x, y) return y < NECK and x > 12 and x < 17 end, hx, hy)
  F.copy(g, base, function(x, y) return y < NECK and x < 17 end, hx + trail, hy + (running and rise or 0))
  F.copy(g, base, function(x, y) return y < NECK and x >= 16 - (running and 1 or 0) end, hx, hy)
  face(g, o.eyes or "open", o.mouth or "calm", hx, hy)
  if running then F.sleeve(g, sx, sy, sx + 2 - swing * 7, sy + 7 + swing * 1.5, SLEEVE, INK, 1)
  else F.sleeve(g, sx, sy, sx - swing * 4, sy + 10, SLEEVE, INK, 1) end
  return g
end

-- Standing, the far hand on its way to his.
local function taking(x, y, lean)
  local g = F.blank()
  F.copy(g, base, function(_, yy) return yy >= HIP end)
  F.sleeve(g, 29 + lean, 36, x, y, FAR_SLEEVE, INK, 1, 6.5, 7, "reach")
  F.copy(g, base, function(_, yy) return yy >= NECK and yy < HIP + 2 end, lean)
  F.copy(g, base, function(_, yy) return yy < NECK end, lean)
  face(g, "wide", "open", lean, 0)
  return g
end

-- upper: how far the body above the hips sinks; head: extra {dx, dy}; legs: nil keeps her own.
local function pose(o)
  local g = F.blank()
  local dx, dy = o.dx or 0, o.dy or 0
  local hx, hy = dx + (o.hx or 0), dy + (o.hy or 0)
  if o.phase then F.legs(g, o.phase, o.stride or 6, o.lift or 3, LEGS)
  else F.copy(g, base, function(_, y) return y >= HIP end, o.lx or 0, o.ly or 0) end
  F.copy(g, base, function(_, y) return y >= NECK and y < HIP + 2 end, dx, dy)
  -- The loose hair behind her moves on its own.
  F.copy(g, base, function(x, y) return y < NECK and x > 12 and x < 17 end, hx, hy)
  F.copy(g, base, function(x, y) return y < NECK and x < 17 end, hx + (o.hair or 0), hy + (o.hair_y or 0))
  F.copy(g, base, function(x, y) return y < NECK and x >= 16 end, hx, hy)
  face(g, o.eyes or "open", o.mouth or "calm", hx, hy)
  if o.hand then hand_up(g, dx, dy, o.hand == "high") end
  return g
end

-- Head down over her phone, a thumb going.
local function typing(o)
  o.hy = 1
  local g = pose(o)
  F.limb(g, 25, 39, 30, 41, 1, C.J, INK)
  for y = 36, 41 do for x = 31, 34 do F.set(g, x, y, (x == 31 or x == 34 or y == 36 or y == 41) and INK or R.hex("bfe6e0")) end end
  F.set(g, 30, 41, SKIN); F.set(g, 31, 41, SKIN); F.set(g, 32, 41, SKIN); F.set(g, 31, 42, INK); F.set(g, 32, 42, INK)
  F.set(g, 32, o.thumb and 40 or 39, SKIN)
  return g
end

local walk, run, led = {}, {}, {}
for i = 0, 11 do
  walk[i + 1] = moving(i, 12, F.WALK, {})
  run[i + 1] = moving(i, 12, F.RUN, { eyes = "wide", mouth = "open" })
  led[i + 1] = moving(i, 12, F.RUN, { hold = true, mouth = "open" })
end

F.save(OUT, "fillya", {
  { "idle", 0.28, { pose({}), pose({}), pose({ dy = 1 }), pose({ dy = 1, hair = -1 }), pose({ hair = -1 }), pose({ eyes = "shut" }) } },
  -- As long as the stride takes at the pace she goes: 42 and 96 pixels a second.
  { "walk", F.WALK_STRIDE / 42 / 12, walk },
  { "run", F.RUN_STRIDE / 96 / 12, run },
  { "talk", 0.16, { pose({ mouth = "talk" }), pose({ mouth = "open", hand = true }), pose({ mouth = "talk", hand = true, hy = 1 }), pose({ hand = true }) } },
  { "react", 0.12, { pose({ eyes = "wide", mouth = "open", hx = -1, dy = -1, hair_y = -1 }), pose({ eyes = "wide", mouth = "open", hx = -1, dx = -1 }) } },
  { "scared", 0.14, { pose({ eyes = "wide", hy = 1, hand = true }), pose({ eyes = "wide", hy = 1, dx = -1, hand = true }), pose({ eyes = "shut", hy = 2, hand = true }), pose({ eyes = "wide", hy = 1, dx = -1, hand = true }) } },
  { "glasses", 0.3, { pose({ hand = "high" }), pose({ hand = "high", eyes = "shut", hy = 1 }) } },
  { "raih", 0.11, { taking(34, 43, 0), taking(39, 42, 1), taking(42, 41, 1) } },
  { "gandeng", F.RUN_STRIDE / 96 / 12, led },
  { "ketik", 0.14, { typing({}), typing({ thumb = true }), typing({}), typing({ thumb = true }), typing({}), typing({ eyes = "shut" }) } },
  -- Getting her breath back, hand on her chest.
  { "lega", 0.24, { pose({ hand = true, mouth = "open" }), pose({ dy = 1, hand = true, eyes = "shut", mouth = "open" }), pose({ dy = 2, hand = true, eyes = "shut" }), pose({ dy = 1, hand = true, mouth = "talk" }) } },
  -- Looking twice at him.
  { "heran", 0.34, { pose({ hx = 1 }), pose({ hx = 1, hy = 1 }), pose({ hx = 1, hy = 1, eyes = "shut" }), pose({ hx = 0, mouth = "talk" }) } },
  { "cemberut", 0.3, { pose({ eyes = "shut", mouth = "pout", hy = -1 }), pose({ eyes = "shut", mouth = "pout" }), pose({ mouth = "pout", hx = 1 }), pose({ mouth = "pout", hx = 1 }) } },
})
