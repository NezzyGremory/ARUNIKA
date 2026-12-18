-- Keris Urtaman Ketip, 110 x 156, drawn here after the photograph: the wooden sheath with
-- its boat-shaped head on the left, the bare blade with its pamor on the right, carved hilt
-- below. Loaded by build_mbah.lua; returns the image.
local DIR = ...
local K = dofile(DIR .. "/../../desa_pendek/source/kanvas.lua")(110, 156)
local function run(y, a, b, f)
  for x = math.floor(a + .5), math.floor(b + .5) do K.px(x, y, f(x, y, a, b)) end
end
local function wood(x, y, a, b)
  local t = (x - a) / math.max(1, b - a)
  if (y + math.floor(3 * math.sin(x * .7))) % 17 == 0 and t > .2 and t < .85 then return "6e431c" end
  if t < .16 then return "d9a45c" elseif t < .5 then return "b57b38" elseif t < .8 then return "8f5a25" end
  return "613914"
end
-- sheath stem, narrowing to its foot
for y = 30, 150 do
  local t = (y - 30) / 120
  run(y, 27 + t * 1.5, 39 - t * 2, wood)
end
for x = 29, 37 do K.px(x, 151, "4a2a0e") end
-- the head: a boat, its prow curling up on the right
for x = 8, 58 do
  local t = (x - 8) / 50
  local top = 13 + 5 * math.sin(t * 3.3) - 14 * t * t
  local bot = 24 + 9 * math.sin(t * 3.14) - 9 * t * t
  if t < .08 then top = top + (0.08 - t) * 60 end
  if t > .93 then bot = bot - (t - .93) * 60 end
  for y = math.floor(top + .5), math.floor(bot + .5) do
    local v = (y - top) / math.max(1, bot - top)
    local c = v < .18 and "d9a45c" or (v < .55 and "b57b38" or (v < .84 and "8f5a25" or "613914"))
    if (x + y * 3) % 23 == 0 then c = "6e431c" end
    K.px(x, y, c)
  end
end
-- blade: straight, widening to the ganja, pamor in ladders down its spine
local CX = 82
for y = 3, 118 do
  local t = (y - 3) / 115
  local half = .6 + 4.2 * t
  if y > 98 then half = half + ((y - 98) / 20) ^ 2 * 9 end
  local shift = y > 98 and -((y - 98) / 20) ^ 2 * 2.5 or 0
  run(y, CX + shift - half, CX + shift + half, function(x, yy, a, b)
    local u = x - (CX + shift)
    if x <= math.floor(a + .5) then return "c9cfda" end
    if x >= math.floor(b + .5) then return "24222c" end
    if math.abs(u) < 2.2 and yy > 14 and yy < 104 then
      local k = yy % 6
      if k == 0 then return "2c2a36" end
      if k == 3 and math.abs(u) < 1.2 then return "e2e6ee" end
      return "8b909e"
    end
    if (x * 5 + yy * 3) % 19 == 0 then return "9aa0ae" end
    return u < 0 and "646674" or "43414f"
  end)
end
-- ganja and the collar under it
for y = 119, 122 do run(y, 67, 94, function(x, yy, a, b) return yy == 119 and "8b909e" or "35323e" end) end
for y = 123, 127 do run(y, 76, 85, function(x, yy, a, b) return yy % 2 == 0 and "e0b04a" or "9a6c1e" end) end
-- the hilt, bent to the left like a bowed head, carved
for i = 0, 27 do
  local t = i / 27
  local cx, cy = 81 - 17 * t * t, 128 + 25 * math.sin(t * 1.35) 
  local r = 4.2 + 2.4 * math.sin(t * 3.14)
  K.oval(cx, cy, r, r * .75, t < .25 and "8f5a25" or "6e431c")
  K.oval(cx - r * .35, cy - r * .3, r * .45, r * .3, "b57b38")
  if i % 5 == 2 then K.oval(cx + r * .3, cy + r * .2, r * .4, 1, "3d200a") end
end
-- one ink line round everything
local img = Image(110, 156)
local function put(x, y, c) img:drawPixel(x, y, app.pixelColor.rgba(c[1], c[2], c[3], 255)) end
for y = 0, 155 do for x = 0, 109 do
  local c = K.get(x, y)
  if c then put(x, y, c)
  elseif K.get(x - 1, y) or K.get(x + 1, y) or K.get(x, y - 1) or K.get(x, y + 1) then put(x, y, { 26, 16, 10 }) end
end end
return img
