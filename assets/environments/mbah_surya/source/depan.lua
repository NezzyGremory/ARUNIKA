-- What hangs nearest the eye, out of the light: leaves in the two top corners of what the
-- camera sees. 426 x 240. Loaded by build_mbah.lua; returns the image.
local DIR = ...
local K = dofile(DIR .. "/../../desa_pendek/source/kanvas.lua")(426, 240)
local seed = 41
local function rnd(n) seed = (seed * 1103515245 + 12345) % 2147483648; return (seed >> 8) % n end
for _, side in ipairs({ { 0, 1 }, { 425, -1 } }) do
  for v = 0, 5 do
    local x0 = side[1] + side[2] * (2 + v * 7)
    local len = 58 - v * 8 + rnd(12)
    for y = 40, 46 + len do
      local x = x0 + math.sin(y * .12 + v) * 2
      K.px(x, y, "0f1608")
      if y % 4 == v % 3 then
        local d = (y // 4) % 2 == 0 and 1 or -1
        K.oval(x + d * 3, y + 1, 3, 2, ({ "14210b", "1d3010", "273f14" })[rnd(3) + 1])
        K.px(x + d * 4, y, "3e5c1c")
      end
    end
  end
end
local img = Image(426, 240)
for y = 0, 239 do for x = 0, 425 do
  local c = K.get(x, y)
  if c then img:drawPixel(x, y, app.pixelColor.rgba(c[1], c[2], c[3], 255)) end
end end
return img
