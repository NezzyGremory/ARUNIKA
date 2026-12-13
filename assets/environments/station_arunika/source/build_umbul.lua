-- Umbul-umbul: tall festival pennants on a bent bamboo pole, in two colourings.
-- The pole is the left six columns, which cloth.gdshader keeps still.
-- Never overwrites an existing file.
--   Aseprite.exe -b --script-param dir=<this folder> --script build_umbul.lua

local DIR = app.params["dir"]
assert(DIR, "pass --script-param dir=<folder>")
local function hex(h)
  return app.pixelColor.rgba(tonumber(h:sub(1, 2), 16), tonumber(h:sub(3, 4), 16), tonumber(h:sub(5, 6), 16), 255)
end
local INK = hex("2a2433")
local W, H = 22, 92

local function build(name, main, shade, light, trim)
  local path = DIR .. "/" .. name .. ".aseprite"
  if app.fs.isFile(path) then print("kept existing " .. name) return end
  local img = Image(W, H)
  local function px(x, y, c) if x >= 0 and y >= 0 and x < W and y < H then img:drawPixel(x, y, c) end end
  -- bamboo, with a joint every fourteen pixels
  for y = 2, H - 1 do
    px(1, y, INK); px(2, y, hex("c9a25a")); px(3, y, hex("94713c")); px(4, y, INK)
    if y % 14 == 0 then px(2, y, hex("94713c")); px(3, y, INK) end
  end
  px(2, 1, INK); px(3, 1, INK)
  -- the cloth: widest at the top, tapering to a tongue
  local function right(y)
    if y < 6 or y > 66 then return 0 end
    local t = (y - 6) / 60
    return 4 + math.floor(15 * (1 - t * t * 0.75) + 0.5)
  end
  for y = 6, 66 do
    local r = right(y)
    for x = 5, r do
      local c = main
      if x <= 6 then c = shade elseif x == r - 1 then c = trim end
      -- a kawung motif down the middle: four petals around a dot
      local mx, my = math.abs(x - 10), math.abs((y - 10) % 12 - 6)
      if y > 10 and y < 52 and mx < 3 and my < 3 then
        if mx == my and mx == 0 then c = trim
        elseif mx == my or mx + my == 3 then c = light end
      end
      if x == r or x > right(y - 1) or x > right(y + 1) then c = INK end
      px(x, y, c)
    end
  end
  -- ties
  for _, y in ipairs({ 9, 24, 39, 54 }) do px(4, y, trim); px(5, y, trim) end
  local s = Sprite(W, H)
  s:newCel(s.layers[1], 1, img, Point(0, 0))
  s:saveAs(path)
  print("made " .. name)
end

build("umbul_a", hex("b5443c"), hex("8a2f36"), hex("d8705a"), hex("f2c45a"))
build("umbul_b", hex("2f7a76"), hex("235a5e"), hex("58a59a"), hex("f3ead7"))
