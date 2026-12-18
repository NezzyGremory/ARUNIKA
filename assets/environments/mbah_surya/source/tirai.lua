-- The two curtains of the window, 74 x 50, on their own so the wind can move them. Placed at
-- 182, 92 in the room. Loaded by build_mbah.lua; returns the image.
local img = Image(74, 50)
local function hex(h) return app.pixelColor.rgba(tonumber(h:sub(1, 2), 16), tonumber(h:sub(3, 4), 16), tonumber(h:sub(5, 6), 16), 255) end
local folds = { "5e5878", "7d7698", "a49cbc", "d6cee4", "bdb4d0", "8f87aa" }
for _, c in ipairs({ { 2 }, { 59 } }) do
  for x = 0, 12 do
    local len = 44 + math.floor(2 * math.sin(x * 1.1))
    for y = 0, len do
      -- gathered by a tie two thirds down
      local pinch = math.floor(3 * math.exp(-((y - 29) / 8) ^ 2))
      if x >= pinch and x <= 12 - pinch then
        local f = folds[(x + y // 15) % #folds + 1]
        if y > 27 and y < 31 then f = x % 3 == 0 and "7a5a1c" or "d9ab46" end
        if y > len - 2 or x == pinch or x == 12 - pinch then f = "3f3a56" end
        if y < 4 then f = folds[x % 3 + 1] end
        img:drawPixel(c[1] + x, y, hex(f))
      end
    end
  end
end
return img
