-- Repaints the bread stall's signboard from ROTI SENJA to ROTI A, in place. Only the
-- board's own pixels change; safe to run twice.
--   Aseprite.exe -b station_buildings.aseprite --script rename_bread_sign.lua

local s = app.activeSprite
assert(s, "open station_buildings.aseprite")

local function hex(h)
  return app.pixelColor.rgba(tonumber(h:sub(1, 2), 16), tonumber(h:sub(3, 4), 16), tonumber(h:sub(5, 6), 16), 255)
end
local INK, SUN = hex("2a2433"), hex("e9b95a")
local FONT = {
  R = "110101110101101", O = "010101101101010", T = "111010010010010", I = "111010010010111",
  A = "010101111101101", [" "] = "000000000000000",
}

local slice
for _, candidate in ipairs(s.slices) do
  if candidate.name == "bread_stall" then slice = candidate end
end
assert(slice, "no bread_stall slice")
-- The board sits at (10, 2) in the stall and is 68 x 15.
local bx, by = slice.bounds.x + 10, slice.bounds.y + 2

local cel
for _, candidate in ipairs(s.cels) do
  if candidate.layer.name == "bread_stall" then cel = candidate end
end
cel = cel or s.cels[1]
local image = cel.image:clone()
local function put(x, y, c) image:drawPixel(x - cel.position.x, y - cel.position.y, c) end

-- Blank the lettering, leaving the board's frame, then paint the new name centred.
for y = by + 3, by + 11 do
  for x = bx + 3, bx + 64 do put(x, y, SUN) end
end
local words = "ROTI A"
local left = bx + (68 - (#words * 4 - 1)) // 2
for n = 1, #words do
  local glyph = FONT[words:sub(n, n)]
  for i = 0, 14 do
    if glyph:sub(i + 1, i + 1) == "1" then put(left + (n - 1) * 4 + i % 3, by + 5 + i // 3, INK) end
  end
end
cel.image = image
s:saveAs(s.filename)
print("sign repainted")
