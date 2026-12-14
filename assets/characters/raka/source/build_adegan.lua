-- Raka's acting for directed scenes: hesitating, startled, making up his mind, knocking
-- something over, holding out a hand, leading someone by it, getting his breath back.
-- Every frame is cut from raka.aseprite, so he is the Raka of the game; only the eyes,
-- mouth, head and one arm are moved. raka.aseprite is never written. Never overwrites
-- raka_adegan.aseprite.
--   Aseprite.exe -b --script-param dir=<this folder> --script build_adegan.lua

local DIR = app.params["dir"]
assert(DIR, "pass --script-param dir=<source folder>")
local OUT = app.fs.joinPath(DIR, "raka_adegan.aseprite")
if app.fs.isFile(OUT) then print("kept raka_adegan") return end
local R = dofile(app.fs.joinPath(DIR, "../../shared/from_reference.lua"))
local F = dofile(app.fs.joinPath(DIR, "../../shared/figure.lua"))
F.use(R)

local his = app.open(app.fs.joinPath(DIR, "raka.aseprite"))
local function frame(n)
  local img, g = Image(F.W, F.H, ColorMode.RGB), F.blank()
  img:drawSprite(his, n)
  for y = 0, F.H - 1 do for x = 0, F.W - 1 do
    local p = img:getPixel(x, y)
    if app.pixelColor.rgbaA(p) > 127 then F.set(g, x, y, { app.pixelColor.rgbaR(p), app.pixelColor.rgbaG(p), app.pixelColor.rgbaB(p) }) end
  end end
  return g
end
local function tagged(name) for _, t in ipairs(his.tags) do if t.name == name then return t.fromFrame.frameNumber end end end
local still, running = frame(tagged("idle")), {}
for i = 0, 5 do running[i + 1] = frame(tagged("run") + i) end

local H = R.hex
local INK, SKIN, SHADE, EYE, WHITE, COAT, DARK, MOUTH = H("0e0e15"), H("f4c69e"), H("c49278"), H("141018"), H("f0f4fa"), H("efbf47"), H("a47a39"), H("6c2838")
local NECK, HIP = 32, 49
local SLEEVE = { H("f8d878"), COAT, H("c8942f"), cuff = DARK, skin = { SKIN, SKIN, SHADE } }

-- Eyes at rows 26 to 28, mouth at 30: where they are in his standing frame.
local function face(g, eyes, mouth, dx, dy)
  local function set(x, y, c) F.set(g, x + dx, y + dy, c) end
  for _, x in ipairs({ 24, 30 }) do
    if eyes == "wide" then
      set(x, 25, EYE); set(x + 1, 25, EYE); set(x, 26, WHITE); set(x + 1, 26, EYE); set(x + 2, 26, SKIN); set(x, 27, WHITE); set(x + 1, 27, EYE); set(x, 28, WHITE); set(x + 1, 28, EYE)
    elseif eyes == "shut" then
      for i = 0, 2 do set(x + i, 26, SKIN); set(x + i, 27, SKIN); set(x + i, 28, i < 2 and EYE or SKIN) end
    elseif eyes == "back" then
      -- A look over the shoulder without turning the head.
      set(x, 27, EYE); set(x + 1, 27, WHITE); set(x, 28, EYE); set(x + 1, 28, SKIN)
    end
  end
  if mouth == "o" then set(28, 30, MOUTH); set(29, 30, MOUTH); set(28, 31, MOUTH); set(29, 31, MOUTH)
  elseif mouth == "open" then set(27, 30, MOUTH); set(28, 30, MOUTH); set(29, 30, MOUTH); set(28, 31, SHADE) 
  elseif mouth == "flat" then set(27, 30, SHADE); set(28, 30, MOUTH); set(29, 30, MOUTH); set(30, 30, SHADE) end
end

-- upper: dx, dy; head on top of that: hx, hy. arm {x, y}: the far hand, held out.
local function pose(o)
  local g = F.blank()
  local dx, dy = o.dx or 0, o.dy or 0
  local hx, hy = dx + (o.hx or 0), dy + (o.hy or 0)
  F.copy(g, still, function(_, y) return y >= HIP - 2 end)
  if o.arm then
    F.sleeve(g, 30 + dx, 37 + dy, o.arm[1], o.arm[2], SLEEVE, INK, 1, 6.5, 7)
  end
  -- With the arm out, the sleeve that hung there is gone.
  F.copy(g, still, function(x, y) return y >= NECK and y < HIP and not (o.arm and x > 32 and y > 35) end, dx, dy)
  if hy < dy then F.copy(g, still, function(_, y) return y == NECK - 1 end, dx, dy) end
  F.copy(g, still, function(_, y) return y < NECK end, hx, hy)
  face(g, o.eyes, o.mouth, hx, hy)
  -- A hand up at the back of the neck, the elbow out behind him.
  if o.nape then
    F.limb(g, 19 + dx, 37 + dy, 13 + dx, 36 + dy + o.nape, 2, COAT, INK)
    F.limb(g, 13 + dx, 35 + dy + o.nape, 17 + dx, 33 + dy + o.nape, 1, COAT, INK)
    F.limb(g, 18 + hx, 31 + hy + o.nape, 19 + hx, 30 + hy + o.nape, 1, SKIN, INK)
  end
  return g
end

-- His own run, two frames to each of his, with the near arm stretched back to whoever he is
-- leading. The arm that pumped there and the coat tail under it are taken out first.
local led = {}
for i = 0, 11 do
  local g, out = running[i // 2 + 1], F.blank()
  local flap = ({ 0, 0, 1, 1, 2, 2, 1, 1, 0, 0, 1, 1 })[i + 1]
  -- The tail of the coat, shorter, under the arm.
  F.tubes(out, { { 20, 46, 13, 47 + flap * 0.6, 2.0, 0.9, { COAT, SLEEVE[3], DARK } } }, INK)
  F.copy(out, g, function(x, y)
    local c = F.get(g, x, y)
    local coat = c[1] > 90 and c[1] > c[3] + 40
    if y >= 37 and y < 50 and x < 17 then return false end
    return not (y >= 41 and y < 50 and x < 20 and coat and c[3] > 100)
  end)
  local y = F.HOLD.y[i + 1]
  F.sleeve(out, 21, 41, 24 - F.HOLD.reach, y, SLEEVE, INK, -1, 8, 8)
  -- Fingers closed round hers.
  F.set(out, 24 - F.HOLD.reach, y, SHADE); F.set(out, 24 - F.HOLD.reach, y + 1, SHADE)
  led[i + 1] = out
end

F.save(OUT, "raka", {
  { "ragu", 0.38, { pose({ mouth = "flat" }), pose({ hx = 1, mouth = "flat" }), pose({ hx = 1, dy = 1, mouth = "flat" }), pose({ eyes = "back", mouth = "flat" }), pose({ eyes = "back", hx = -1, mouth = "flat" }), pose({ eyes = "shut", dy = 1 }) } },
  { "gugup", 0.2, { pose({ nape = 0, mouth = "flat" }), pose({ nape = 1, mouth = "flat" }), pose({ nape = 0, eyes = "back", mouth = "flat" }), pose({ nape = 1, eyes = "back", dy = 1, mouth = "flat" }) } },
  { "kaget", 0.09, { pose({ eyes = "wide", mouth = "o", hy = -1 }), pose({ eyes = "wide", mouth = "o", hx = -1, dx = -1, hy = -1 }), pose({ eyes = "wide", mouth = "o", hx = -1, dx = -2 }), pose({ eyes = "wide", mouth = "o", dx = -1 }) } },
  { "sadar", 0.22, { pose({ eyes = "shut", hy = 1 }), pose({ eyes = "wide", hy = -1, mouth = "open" }), pose({ eyes = "wide", mouth = "open" }) } },
  { "nekat", 0.3, { pose({ eyes = "shut", dy = 1 }), pose({ eyes = "shut", dy = 1, hy = 1, mouth = "flat" }), pose({ hx = 1, mouth = "flat" }) } },
  { "senggol", 0.1, { pose({ arm = { 37, 41 } }), pose({ arm = { 41, 43 }, dx = 1, dy = 1 }), pose({ arm = { 43, 42 }, dx = 2, dy = 1, eyes = "shut" }), pose({ arm = { 38, 40 }, dx = -1, eyes = "wide", mouth = "o" }) } },
  { "gapai", 0.11, { pose({ arm = { 37, 40 }, mouth = "open" }), pose({ arm = { 41, 41 }, dx = 1, mouth = "open" }), pose({ arm = { 42, 41 }, dx = 1, dy = 1, mouth = "open" }) } },
  { "gandeng", F.RUN_STRIDE / 96 / 12, led },
  { "napas", 0.22, { pose({ mouth = "open" }), pose({ dy = 1, mouth = "open" }), pose({ dy = 2, hy = 1, eyes = "shut", mouth = "o" }), pose({ dy = 1, eyes = "shut", mouth = "open" }) } },
  { "melongo", 0.4, { pose({ eyes = "wide", mouth = "o" }), pose({ eyes = "wide", mouth = "o", dy = 1 }), pose({ eyes = "shut", mouth = "open", dy = 1 }) } },
})
