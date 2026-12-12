-- Repaints the sky and clouds layers of station_background.aseprite.
--   Aseprite.exe -b --script-param dir=<this folder> --script build_sky.lua
-- Run once on purpose: it overwrites those two layers (the first version is in
-- station_background_v1.aseprite).

local DIR = app.params["dir"]
assert(DIR, "pass --script-param dir=<source folder>")

local function hex(h)
  return app.pixelColor.rgba(tonumber(h:sub(1, 2), 16), tonumber(h:sub(3, 4), 16), tonumber(h:sub(5, 6), 16), 255)
end

local s = app.open(DIR .. "/station_background.aseprite")
local W, H = s.width, s.height

-- Ordered dithering, so the blue deepens upward without visible stripes.
local BAYER = { { 0, 8, 2, 10 }, { 12, 4, 14, 6 }, { 3, 11, 1, 9 }, { 15, 7, 13, 5 } }
local STOPS = {
  { 0, "1f63ac" }, { 30, "2573b8" }, { 58, "2f88c4" }, { 84, "46a0cb" },
  { 106, "6db8cc" }, { 126, "9fcfc8" }, { 146, "d3ddb8" }, { 170, "f1d9a2" },
}

local sky = Image(W, H)
for y = 0, H - 1 do
  local i = 1
  while i < #STOPS and y >= STOPS[i + 1][1] do i = i + 1 end
  local a, b = STOPS[i], STOPS[i + 1] or STOPS[i]
  local u = b[1] > a[1] and (y - a[1]) / (b[1] - a[1]) or 0
  for x = 0, W - 1 do
    -- Only the last part of each band mixes, keeping flat clean areas.
    local mix = math.max(0, (u - 0.55) / 0.45)
    local use = mix * 16 > BAYER[y % 4 + 1][x % 4 + 1] and b or a
    sky:drawPixel(x, y, hex(use[2]))
  end
end

-- Cumulus: flat base, round tops, lit from the upper right, four tones.
local TONES = { hex("7fa6cf"), hex("aecbe0"), hex("d9e8e6"), hex("fff6e0") }
local clouds = Image(W, H)

local function cloud(cx, base, puffs)
  local lowest = {}
  local function inside(x, y, dx, dy, shrink)
    for _, p in ipairs(puffs) do
      local ex, ey, r = cx + p[1] + dx, base + p[2] + dy, p[3] - shrink
      if r > 0 and (x - ex) ^ 2 + (y - ey) ^ 2 <= r * r then return true end
    end
    return false
  end
  for y = base - 60, base do for x = cx - 80, cx + 80 do
    if inside(x, y, 0, 0, 0) then
      local tone = 1
      if inside(x, y, 1, -2, 1) and y < base - 2 then tone = 2 end
      if inside(x, y, 2, -4, 3) and y < base - 5 then tone = 3 end
      if inside(x, y, 3, -5, 6) and y < base - 9 then tone = 4 end
      -- Broken edge between tones.
      if tone > 1 and (x + y) % 2 == 0 and not inside(x, y + 2, 2, -3, tone * 2 - 2) then tone = tone - 1 end
      clouds:drawPixel(x % W, y, TONES[tone])
      lowest[x] = y
    end
  end end
  -- Thin wisps trailing off the base.
  for x, y in pairs(lowest) do
    if y >= base - 1 and x % 11 < 7 then clouds:drawPixel(x % W, base + 2, TONES[2]) end
  end
end

cloud(92, 78, { { -34, -5, 9 }, { -19, -10, 14 }, { 0, -18, 20 }, { 21, -11, 15 }, { 37, -5, 9 }, { -6, -4, 12 }, { 12, -3, 11 } })
cloud(268, 44, { { -18, -3, 6 }, { -6, -7, 10 }, { 9, -5, 8 }, { 20, -2, 5 } })
cloud(392, 100, { { -44, -4, 8 }, { -28, -9, 13 }, { -8, -12, 16 }, { 12, -20, 22 }, { 34, -10, 15 }, { 50, -4, 9 }, { 2, -5, 12 } })
cloud(186, 116, { { -14, -2, 5 }, { -2, -5, 8 }, { 12, -3, 6 } })
cloud(486, 34, { { -12, -2, 5 }, { 0, -4, 7 }, { 13, -2, 4 } })

local function cel(name, image)
  for _, layer in ipairs(s.layers) do
    if layer.name == name then
      s:newCel(layer, 1, image, Point(0, 0))
      return
    end
  end
  error("no layer " .. name)
end

cel("sky", sky)
cel("clouds", clouds)
s:saveAs(s.filename)
print("sky repainted")
