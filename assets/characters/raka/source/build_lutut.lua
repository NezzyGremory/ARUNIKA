-- Raka on his knees, beaten: the poses for the moment he has lost Fillya. Cut from the acting
-- sheets of whichever outfit is given, so only the legs are new; the body, arms and face
-- are his own, dropped and bowed. Never overwrites an existing file.
--   Aseprite.exe -b --script-param dir=<this folder> --script-param from=raka_adegan.aseprite
--     --script-param to=raka_lutut.aseprite --script build_lutut.lua
local DIR, FROM, TO = app.params["dir"], app.params["from"], app.params["to"]
assert(DIR and FROM and TO, "pass dir, from and to")
local OUT = app.fs.joinPath(DIR, TO)
if app.fs.isFile(OUT) then print("kept " .. TO) return end
local R = dofile(app.fs.joinPath(DIR, "../../shared/from_reference.lua"))
local F = dofile(app.fs.joinPath(DIR, "../../shared/figure.lua"))
F.use(R)

local his = app.open(app.fs.joinPath(DIR, FROM))
local still = F.blank()
do
  local img = Image(F.W, F.H, ColorMode.RGB)
  img:drawSprite(his, 1)
  for y = 0, F.H - 1 do for x = 0, F.W - 1 do
    local p = img:getPixel(x, y)
    if app.pixelColor.rgbaA(p) > 127 then F.set(still, x, y, { app.pixelColor.rgbaR(p), app.pixelColor.rgbaG(p), app.pixelColor.rgbaB(p) }) end
  end end
end
local NECK, HIP = 32, 49

-- Three tones of whatever he wears on his legs, and of his shoes, taken from the standing frame.
local function tones(x0, x1, y0, y1)
  local found, seen = {}, {}
  for y = y0, y1 do for x = x0, x1 do
    local c = F.get(still, x, y)
    if c then
      local key = c[1] * 65536 + c[2] * 256 + c[3]
      if not seen[key] and R.luma(c) > 38 then seen[key] = true; found[#found + 1] = c end
    end
  end end
  table.sort(found, function(a, b) return R.luma(a) > R.luma(b) end)
  local n = #found
  assert(n > 0, "no colours found")
  return { found[1], found[math.max(1, math.ceil(n / 2))], found[n] }
end
local leg = tones(17, 30, HIP + 3, 58)
local shoe = tones(14, 34, 60, 63)
local ink = R.hex("0e0e15")

-- dx, dy: how far the body has dropped and leant; hx, hy: the head on top of that.
local function pose(o)
  local g = F.blank()
  local dx, dy = o.dx, o.dy
  local hx, hy = dx + (o.hx or 0), dy + (o.hy or 0)
  -- legs first, folded under him: thigh forward and down to the knee, shin back along the ground.
  local hipx, hipy = 21 + dx * 0.4, HIP + dy - 1
  local kneex, kneey = 29, 59
  local footx, footy = 14 + (o.heel or 0), 61
  F.tubes(g, { { footx + 3, footy, footx - 3, footy + 1, 1.3, 1.1, { shoe[2], shoe[2], shoe[3] } } }, ink)
  F.tubes(g, { { hipx, hipy, kneex, kneey, 3.0, 2.4, leg }, { kneex, kneey, footx + 2, footy - 1, 2.4, 1.9, { leg[2], leg[3], leg[3] } } }, ink)
  -- the front foot, planted nowhere: he is on both knees
  F.copy(g, still, function(_, y) return y >= NECK and y < HIP end, dx, dy)
  F.copy(g, still, function(_, y) return y < NECK end, hx, hy)
  if o.dark then
    -- the face sunk into shadow, eyes shut
    for _, x in ipairs({ 24, 30 }) do for i = 0, 2 do
      F.set(g, x + i + hx, 26 + hy, F.get(still, 27, 25)); F.set(g, x + i + hx, 27 + hy, F.get(still, 27, 25)); F.set(g, x + i + hx, 28 + hy, i < 2 and R.hex("141018") or F.get(still, 27, 25))
    end end
  end
  return g
end

F.save(app.fs.joinPath(DIR, TO), "raka", {
  { "turun", 0.12, { pose({ dx = 0, dy = 3, heel = 3 }), pose({ dx = 1, dy = 6, hy = 1, heel = 1 }), pose({ dx = 2, dy = 8, hx = 1, hy = 2 }) } },
  { "lutut", 0.34, { pose({ dx = 3, dy = 8, hx = 2, hy = 3, dark = true }), pose({ dx = 3, dy = 9, hx = 2, hy = 4, dark = true }), pose({ dx = 3, dy = 8, hx = 2, hy = 3, dark = true }), pose({ dx = 3, dy = 9, hx = 3, hy = 4, dark = true }) } },
})
