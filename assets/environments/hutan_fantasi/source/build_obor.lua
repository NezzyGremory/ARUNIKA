-- Small, hand-drawn pixel torch for the first minutes in the forest. Four adjacent poses keep
-- the flame alive while the wooden shaft stays on the same 16x32 grid and foot anchor.
--   Aseprite.exe -b --script-param dir=<this folder> --script build_obor.lua
local DIR = app.params["dir"]
assert(DIR, "pass --script-param dir=<source folder>")
local PATH = DIR .. "/fantasi_obor.aseprite"
assert(not app.fs.isFile(PATH), PATH .. " exists; move it away first")

local W, H, COUNT = 16, 32, 4
local sprite = Sprite(W * COUNT, H)
local image = Image(W * COUNT, H)
local colours = {
  o = { 66, 31, 38 }, r = { 191, 67, 42 }, R = { 224, 91, 43 },
  g = { 244, 153, 58 }, y = { 255, 207, 91 }, w = { 255, 239, 166 },
}
local flames = {
  { "....o....", "...oroo..", "..orrRro.", ".orrRgryro", ".orRrgyyro", "..orRgyro.", "...orRro..", "....o....." },
  { ".....o...", "....oro..", "...orrRo.", "..orrRgryro", "..orRrgyyro", "...orRgyro.", "....orRo..", ".....o...." },
  { "...o.....", "..oroo...", ".orrRro..", "..orrRgryro", ".orRrgyyro.", "..orRgyro..", "...orrRo...", "....o......" },
  { "....o....", "...oroo..", "..orrRro.", ".orrRgryro", "..orRrgyyro", "...orRgyro.", "..orrRo....", ".....o....." },
}

local function put(x, y, colour)
  if x < 0 or x >= W * COUNT or y < 0 or y >= H then return end
  local c = colours[colour]
  if c then image:drawPixel(x, y, app.pixelColor.rgba(c[1], c[2], c[3], 255)) end
end

for frame = 0, COUNT - 1 do
  local ox = frame * W
  -- Flame silhouette and hot center; each pose shifts only the fire pixels by one.
  for y, row in ipairs(flames[frame + 1]) do
    for x = 1, #row do
      local key = row:sub(x, x)
      put(ox + x + 2, y, key)
    end
  end
  -- Dark outline, warm wood, and a narrow edge highlight on the shaft.
  for y = 10, 29 do
    local shift = y < 17 and 0 or 1
    put(ox + 6 + shift, y, "o")
    put(ox + 9 + shift, y, "o")
    put(ox + 7 + shift, y, y % 5 == 0 and "g" or "R")
    put(ox + 8 + shift, y, "r")
    if y == 11 or y == 12 then
      put(ox + 6 + shift, y, "o")
      put(ox + 7 + shift, y, "g")
      put(ox + 8 + shift, y, "R")
      put(ox + 9 + shift, y, "o")
    end
  end
  put(ox + 7, 30, "o"); put(ox + 8, 30, "o"); put(ox + 9, 30, "o")
  put(ox + 7, 29, "g")
end

sprite.cels[1].image = image
sprite.cels[1].position = Point(0, 0)
sprite:saveAs(PATH)
sprite:close()
print("OBOR=OK")
