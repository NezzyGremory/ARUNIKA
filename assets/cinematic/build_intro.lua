-- Art for the opening: the carriage and Raka asleep. Depth layers are in build_layers.lua.
-- Never overwrites an existing file.
--   Aseprite.exe -b --script-param dir=<this folder> --script build_intro.lua

local DIR = app.params["dir"]
assert(DIR, "pass --script-param dir=<folder>")
local W, H = 426, 240

local function hex(h, a)
  return app.pixelColor.rgba(tonumber(h:sub(1, 2), 16), tonumber(h:sub(3, 4), 16), tonumber(h:sub(5, 6), 16), a or 255)
end

local img
local function px(x, y, c)
  if x >= 0 and y >= 0 and x < img.width and y < img.height then img:drawPixel(x, y, c) end
end
local function rect(x, y, w, h, c)
  for j = y, y + h - 1 do for i = x, x + w - 1 do px(i, j, c) end end
end
local function box(x, y, w, h, fill, ink)
  rect(x, y, w, h, ink); rect(x + 1, y + 1, w - 2, h - 2, fill)
end
local function disc(cx, cy, r, c)
  for y = -r, r do for x = -r, r do
    if x * x + y * y <= r * r + r then px(cx + x, cy + y, c) end
  end end
end
local function line(x0, y0, x1, y1, c)
  local n = math.max(math.abs(x1 - x0), math.abs(y1 - y0), 1)
  for i = 0, n do px(math.floor(x0 + (x1 - x0) * i / n + 0.5), math.floor(y0 + (y1 - y0) * i / n + 0.5), c) end
end
-- Vertical blend through a list of colours, with a checkered seam between bands.
local function bands(y0, y1, colours)
  local n = #colours
  for y = y0, y1 - 1 do
    local at = (y - y0) / (y1 - y0) * n
    local i = math.min(math.floor(at), n - 1)
    for x = 0, img.width - 1 do
      local next = at - i > 0.75 and (x + y) % 2 == 0 and math.min(i + 1, n - 1) or i
      px(x, y, hex(colours[next + 1]))
    end
  end
end

local function save(name, width, height, frames, draw)
  local path = DIR .. "/" .. name .. ".aseprite"
  if app.fs.isFile(path) then print("kept existing " .. name) return end
  local s = Sprite(width, height)
  for n = 1, frames do
    if n > 1 then s:newEmptyFrame(n) end
    img = Image(width, height)
    draw(n)
    s:newCel(s.layers[1], n, img, Point(0, 0))
  end
  s:saveAs(path)
  print("made " .. name)
end

---------------------------------------------------------------- the carriage
save("carriage", W, H, 1, function()
  local ink = hex("221a28")
  rect(0, 0, W, H, hex("c9b690"))
  -- ceiling, lamps and luggage rack
  rect(0, 0, W, 30, hex("8f8368")); rect(0, 28, W, 3, ink)
  for x = 30, W, 130 do box(x, 8, 66, 9, hex("fff0c4"), ink); rect(x + 3, 10, 60, 2, hex("ffffff")) end
  rect(0, 42, W, 4, hex("6d6e7a")); rect(0, 46, W, 1, ink)
  for x = 10, W, 52 do line(x, 46, x + 8, 56, hex("6d6e7a")) end
  box(52, 31, 40, 12, hex("8f4a3c"), ink); rect(68, 29, 8, 3, ink)
  box(262, 33, 30, 10, hex("3f6f78"), ink); box(298, 30, 22, 13, hex("7a5636"), ink)
  -- windows: the outside shows through
  for _, x in ipairs({ 24, 162, 300 }) do
    box(x - 5, 62, 112, 90, hex("a9a69a"), ink); box(x - 1, 66, 104, 82, hex("5a5866"), ink)
    for j = 67, 146 do for i = x, x + 101 do img:drawPixel(i, j, hex("000000", 0)) end end
    rect(x, 67, 102, 5, hex("b56a4a")); for i = x, x + 101, 6 do rect(i, 72, 3, 2, hex("b56a4a")) end
    line(x + 8, 140, x + 34, 84, hex("ffffff", 60)); line(x + 14, 140, x + 40, 84, hex("ffffff", 60))
    rect(x - 7, 152, 116, 4, hex("e4d8bc")); rect(x - 7, 156, 116, 1, ink)
  end
  -- wall panel and floor
  rect(0, 162, W, 32, hex("3f7d78")); rect(0, 162, W, 3, hex("e9b95a"))
  for x = 14, W, 46 do rect(x, 168, 1, 24, hex("2c5a5c")) end
  rect(0, 194, W, 46, hex("5a4a44")); rect(0, 194, W, 2, ink)
  for x = 0, W, 24 do line(x, 196, x - 20, H - 1, hex("493a36")) end
  -- two facing seats; Raka's is on the left
  local function seat(x, flip)
    local back = flip and x + 30 or x - 12
    -- a padded back with a headrest, piping and buttons
    box(back + 2, 112, 34, 80, hex("8f4a78"), ink)
    box(back, 116, 38, 60, hex("8f4a78"), ink); rect(back + 1, 113, 36, 4, hex("8f4a78"))
    rect(back + 4, 118, 3, 70, hex("b56c9c")); rect(back + 31, 118, 3, 70, hex("6a3459"))
    for j = 128, 170, 14 do disc(back + 13, j, 1, hex("5a2a4a")); disc(back + 25, j, 1, hex("5a2a4a")) end
    line(back + 19, 118, back + 19, 184, hex("7a3f68"))
    box(back + 6, 101, 26, 15, hex("e4d8bc"), ink); rect(back + 8, 112, 22, 2, hex("c9bb9c"))
    local arm = flip and back - 4 or back + 32
    box(arm, 164, 10, 7, hex("a9764c"), ink); box(arm + 2, 170, 6, 20, hex("5a3a2c"), ink)
    box(x, 188, 56, 9, hex("8f4a78"), ink); rect(x + 2, 190, 52, 2, hex("b56c9c"))
    rect(x + 8, 197, 6, 5, ink); rect(x + 42, 197, 6, 5, ink)
  end
  seat(84, false); seat(196, true); seat(330, false)
  -- a small table with a bottle and a paper ticket
  box(160, 168, 30, 5, hex("a9764c"), ink); rect(173, 173, 4, 21, ink)
  box(166, 154, 8, 15, hex("8fbace"), ink); rect(168, 151, 4, 3, hex("c9785a"))
  rect(177, 165, 10, 3, hex("f3ead7"))
end)

---------------------------------------------------------------- Raka on the seat
-- His head and jacket are copied from his own idle frame, so his design is unchanged.
-- Frames: 1-2 asleep (breathing), 3 awake.
save("sleeper", 48, 64, 3, function(n)
  local source = Image { fromFile = DIR .. "/../characters/raka/exports/raka_sheet.png" }
  local jeans, jeansS = source:getPixel(21, 52), source:getPixel(19, 56)
  local skin, lid, ink = hex("f4c69e"), hex("18161e"), hex("0e0e15")
  local drop = n == 2 and 1 or 0
  for y = 0, 46 do for x = 0, 47 do
    local c = source:getPixel(x, y)
    if app.pixelColor.rgbaA(c) > 0 then
      -- Asleep, the head sinks a pixel with each breath.
      px(x, y + 6 + (y < 32 and drop or 0), c)
    end
  end end
  if n < 3 then
    local oy = 6 + drop
    for _, x in ipairs({ 23, 24, 25, 26, 29, 30, 31, 32, 33 }) do
      for y = 26, 28 do
        local c = source:getPixel(x, y)
        if c ~= skin and x <= 32 then px(x, y + oy, skin) end
      end
    end
    for x = 23, 26 do px(x, 28 + oy, lid) end
    for x = 29, 31 do px(x, 28 + oy, lid) end
    px(22, 27 + oy, lid); px(32, 27 + oy, lid)
  end
  -- thighs along the seat, shins down, shoes on the floor
  rect(18, 51, 22, 8, ink); rect(19, 52, 20, 6, jeans); rect(19, 56, 20, 2, jeansS)
  rect(32, 56, 8, 7, ink); rect(33, 56, 6, 7, jeans); rect(33, 56, 2, 7, jeansS)
  rect(32, 61, 12, 3, ink); rect(33, 61, 9, 2, hex("e8e2d4"))
end)
