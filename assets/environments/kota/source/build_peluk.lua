-- Fillya holding Raka's arm and crying against his shoulder, put together from their own
-- idle drawings so neither is redesigned. Four frames: a sob, and the breath after it.
--   Aseprite.exe -b --script-param dir=<this folder> --script build_peluk.lua
local DIR = app.params["dir"]
assert(DIR, "pass --script-param dir=<source folder>")
local path = DIR .. "/peluk.aseprite"
if app.fs.isFile(path) then print("kept peluk.aseprite") return end
local CHARS = DIR .. "/../../../characters"
local function frame_of(file)
  local spr = app.open(file)
  local img = Image(48, 64, ColorMode.RGB)
  local flat = Image(spr.width, spr.height, spr.colorMode)
  flat:drawSprite(spr, 1)
  if spr.colorMode ~= ColorMode.RGB then
    app.command.ChangePixelFormat { format = "rgb" }
    flat = Image(spr.width, spr.height, ColorMode.RGB)
    flat:drawSprite(spr, 1)
  end
  img:drawImage(flat, Point(0, 0))
  spr:close()
  return img
end
local raka = frame_of(CHARS .. "/raka/source/raka_adegan.aseprite")
local fillya = frame_of(CHARS .. "/fillya/source/fillya.aseprite")
local pc = app.pixelColor
local function c(h, a) return pc.rgba(tonumber(h:sub(1, 2), 16), tonumber(h:sub(3, 4), 16), tonumber(h:sub(5, 6), 16), a or 255) end
local out = Sprite(72, 64, ColorMode.RGB)
for n = 1, 4 do
  if n > 1 then out:newEmptyFrame() end
  local img = Image(72, 64, ColorMode.RGB)
  local function put(x, y, v) if x >= 0 and y >= 0 and x < 72 and y < 64 then img:drawPixel(x, y, v) end end
  local sob = ({ 0, 1, 1, 0 })[n]
  img:drawImage(raka, Point(24, 0))
  -- Her, close in at his side, her head tipped onto his shoulder.
  local at = 7
  for y = 0, 63 do for x = 0, 47 do
    local v = fillya:getPixel(x, y)
    if pc.rgbaA(v) > 0 then
      if y < 32 then
        local lean = 2 + math.floor((31 - y) / 12)
        put(at + x + lean, y + 2 + sob, v)
      else put(at + x, y, v) end
    end
  end end
  -- Her arms round his.
  local sleeve, shade, skin = c("3b3052"), c("241c36"), c("e8b49c")
  for i = 0, 20 do
    local x, y = at + 23 + i, 36 + math.floor(i * 0.36)
    put(x, y - 1, shade); put(x, y, sleeve); put(x, y + 1, sleeve); put(x, y + 2, sleeve); put(x, y + 3, shade)
  end
  for dx = 0, 3 do for dy = 0, 3 do put(at + 44 + dx, 43 + dy, skin) end end
  -- Tears under her glasses, falling.
  local tear, bright = c("9fdcff"), c("eef9ff")
  local ex, ey = at + 31, 28 + sob
  for t = 0, ({ 2, 4, 6, 8 })[n] do put(ex, ey + t, tear) end
  put(ex, ey + ({ 3, 5, 7, 9 })[n], bright)
  for t = 0, ({ 6, 8, 2, 4 })[n] do put(ex - 5, ey + t, tear) end
  out:newCel(out.layers[1], n, img, Point(0, 0))
  out.frames[n].duration = ({ 0.55, 0.35, 0.5, 0.7 })[n]
end
out:saveAs(path)
print("made peluk.aseprite")
