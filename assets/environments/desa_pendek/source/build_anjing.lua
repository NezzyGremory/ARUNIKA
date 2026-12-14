-- The strays: long low dogs with floppy ears, facing right, 48 x 32 a cell, paws on the
-- bottom row. Columns: idle 4, sit 4, walk 8, bark 4, sleep 4; one row a coat.
-- Never overwrites an existing file. Another script may set DOG = {file, coats, poses(tools)}
-- before running this one; see build_anjing_gang.lua.
--   Aseprite.exe -b --script-param dir=<this folder> --script build_anjing.lua

local DIR = app.params["dir"]
assert(DIR, "pass --script-param dir=<source folder>")
local NAME = DOG and DOG.file or "anjing"
local OUT = app.fs.joinPath(DIR, NAME .. ".aseprite")
if app.fs.isFile(OUT) then print("kept " .. NAME) return end

local W, H, COLUMNS = 48, 32, 24
local poses
local function hex(h)
  return app.pixelColor.rgba(tonumber(h:sub(1, 2), 16), tonumber(h:sub(3, 4), 16), tonumber(h:sub(5, 6), 16), 255)
end
local INK = hex("140f14")

-- coat, coat shade, coat light, tan, tan shade
local COATS = {
  { "2e2a32", "1f1c24", "4a4450", "b8703c", "8a4e2a" },
  { "a85a2c", "83401f", "c8783c", "e0a060", "b87840" },
  { "6b4632", "4c3024", "8a604a", "e8cca0", "c4a074" },
}

local cell
local function px(x, y, c) if x >= 0 and x < W and y >= 0 and y < H then cell[y * W + x] = c end end
local function rect(x, y, w, h, c) for j = y, y + h - 1 do for i = x, x + w - 1 do px(i, j, c) end end end
-- A row by row shape: { y, from x, to x }.
local function shape(rows, dx, dy, c) for _, r in ipairs(rows) do rect(r[2] + dx, r[1] + dy, r[3] - r[2] + 1, 1, c) end end

local coat, shade, light, tan, tanD

-- A short leg from the hip to a paw dx away, lifted off the ground.
local function leg(hip, dx, lift, far)
  local top, bottom = 22, 30 - lift
  for y = top, bottom do
    local x = hip + math.floor(dx * (y - top) / math.max(1, bottom - top) + 0.5)
    local upper = y < top + 3
    rect(x, y, 3, 1, upper and (far and shade or coat) or (far and tanD or tan))
  end
  local x = hip + dx
  rect(x, bottom, 4, 1, far and tanD or tan); px(x + 3, bottom, far and shade or tanD)
  -- A line between this leg and whatever is behind it.
  if not far then for y = top + 3, bottom do local lx = hip + math.floor(dx * (y - top) / math.max(1, bottom - top) + 0.5); px(lx - 1, y, INK) end end
end

-- Stance for five frames, the paw going back 2 px a frame, then three frames forward.
local GAIT = { { 4, 0 }, { 2, 0 }, { 0, 0 }, { -2, 0 }, { -4, 0 }, { -2, 2 }, { 1, 3 }, { 3, 1 } }
local function step(phase) return GAIT[phase % 8 + 1][1], GAIT[phase % 8 + 1][2] end

local function tail(bx, by, wag)
  local paths = {
    { { 9, 16 }, { 8, 15 }, { 7, 14 }, { 6, 13 }, { 5, 12 }, { 5, 11 }, { 4, 10 }, { 4, 9 } },
    { { 9, 16 }, { 8, 15 }, { 7, 15 }, { 6, 14 }, { 4, 13 }, { 3, 12 }, { 2, 11 }, { 2, 10 } },
    { { 9, 16 }, { 8, 16 }, { 7, 16 }, { 5, 15 }, { 4, 15 }, { 3, 14 }, { 2, 14 }, { 1, 13 } },
  }
  for i, p in ipairs(paths[wag]) do rect(p[1] + bx, p[2] + by, i < 6 and 3 or 2, 2, coat); px(p[1] + bx, p[2] + by + 1, shade) end
end

local function body(dy)
  shape({ { 14, 12, 30 }, { 15, 10, 33 }, { 16, 9, 34 }, { 17, 9, 35 }, { 18, 9, 35 }, { 19, 9, 35 }, { 20, 9, 34 }, { 21, 10, 34 }, { 22, 11, 33 }, { 23, 13, 20 } }, 0, dy, coat)
  shape({ { 14, 13, 29 }, { 15, 12, 20 } }, 0, dy, light)
  shape({ { 20, 10, 16 }, { 21, 11, 26 }, { 22, 12, 24 } }, 0, dy, shade)
  shape({ { 19, 31, 35 }, { 20, 30, 34 }, { 21, 29, 34 }, { 22, 28, 32 } }, 0, dy, tan)
  shape({ { 22, 28, 30 } }, 0, dy, tanD)
  -- The haunch, curved against the belly.
  px(17, 17 + dy, shade); px(18, 18 + dy, shade); px(18, 19 + dy, shade); px(18, 20 + dy, shade); px(17, 21 + dy, shade)
end

-- dx, dy move the head; mouth 0 shut, 1 open; ear swings the flap; eyes false shuts them.
local function head(dx, dy, mouth, ear, open)
  shape({ { 11, 30, 37 }, { 12, 29, 37 }, { 13, 29, 36 }, { 14, 28, 36 }, { 15, 28, 35 } }, dx, dy, coat)
  shape({ { 5, 33, 37 }, { 6, 32, 39 }, { 7, 31, 40 }, { 8, 31, 40 }, { 9, 31, 41 }, { 10, 32, 45 }, { 11, 33, 46 }, { 12, 33, 46 } }, dx, dy, coat)
  shape({ { 5, 34, 36 }, { 6, 34, 37 } }, dx, dy, light)
  shape({ { 11, 39, 44 }, { 12, 37, 45 }, { 13, 36, 44 } }, dx, dy, tan)
  if mouth == 1 then
    shape({ { 14, 37, 42 }, { 15, 37, 41 } }, dx, dy, hex("7a2430")); shape({ { 15, 38, 40 } }, dx, dy, hex("e06a6a"))
    shape({ { 16, 36, 40 }, { 17, 35, 38 } }, dx, dy, tanD)
  else
    shape({ { 14, 35, 41 } }, dx, dy, tanD); line_y = 13
    rect(38 + dx, 13 + dy, 6, 1, shade)
  end
  -- Nose.
  rect(45 + dx, 9 + dy, 3, 3, INK); px(46 + dx, 9 + dy, hex("5a505e"))
  -- Eye, with the tan dot above it.
  if open then rect(37 + dx, 8 + dy, 2, 2, INK); px(38 + dx, 8 + dy, hex("ffffff")) else rect(36 + dx, 9 + dy, 3, 1, INK) end
  rect(37 + dx, 6 + dy, 2, 1, tan)
  -- The ear, hanging long, outlined against the head.
  local rows = { { 6, 31, 33 }, { 7, 30, 34 }, { 8, 30, 34 }, { 9, 30, 35 }, { 10, 30, 35 }, { 11, 30, 35 }, { 12, 30, 35 }, { 13, 30, 35 }, { 14, 31, 35 }, { 15, 31, 34 }, { 16, 32, 34 } }
  for _, r in ipairs(rows) do
    local swing = r[1] > 11 and ear or 0
    for x = r[2] + swing, r[3] + swing do px(x + dx, r[1] + dy, shade) end
    if r[1] > 6 then px(r[2] + swing - 1 + dx, r[1] + dy, INK); px(r[3] + swing + 1 + dx, r[1] + dy, INK) end
  end
  rect(32 + ear + dx, 17 + dy, 3, 1, INK); rect(31 + dx, 7 + dy, 2, 3, coat)
end

local function stand(bob, legs, wag, hx, hy, mouth, ear, open)
  local f1, f2 = legs[1], legs[2]
  leg(14, f1[1], f1[2], true); leg(29, f2[1], f2[2], true)
  tail(0, bob, wag); body(bob)
  leg(10, legs[3][1], legs[3][2], false); leg(26, legs[4][1], legs[4][2], false)
  head(hx, hy + bob, mouth, ear, open)
end

local REST = { { 0, 0 }, { 0, 0 }, { 0, 0 }, { 0, 0 } }

local function idle(f)
  stand(f >= 2 and 1 or 0, REST, ({ 1, 2, 1, 2 })[f + 1], 0, 0, 0, 0, f ~= 3)
end
local function walk(f)
  local legs = {}
  -- far hind, far fore, near hind, near fore: a walking order, never two on one side.
  for i, offset in ipairs({ 4, 6, 0, 2 }) do local dx, lift = step(f + offset); legs[i] = { dx, lift } end
  stand((f % 4 == 1 or f % 4 == 2) and 1 or 0, legs, ({ 1, 1, 2, 2, 1, 1, 2, 2 })[f + 1], 0, 0, 0, ({ 0, 0, -1, -1, 0, 0, -1, -1 })[f + 1], true)
end
local function bark(f)
  local open = f == 1 or f == 2
  stand(0, REST, open and 1 or 2, open and 0 or 0, open and -2 or 0, open and 1 or 0, open and -1 or 0, true)
end
local function sit(f)
  local wag = ({ 3, 2, 3, 2 })[f + 1]
  leg(29, 0, 0, true)
  tail(-1, 11, wag)
  -- Rump on the ground, back sloping up to the chest.
  shape({ { 15, 26, 33 }, { 16, 24, 34 }, { 17, 21, 35 }, { 18, 18, 35 }, { 19, 16, 35 }, { 20, 14, 35 }, { 21, 12, 34 }, { 22, 10, 34 }, { 23, 9, 33 }, { 24, 8, 30 }, { 25, 8, 27 }, { 26, 8, 27 }, { 27, 8, 27 }, { 28, 8, 26 }, { 29, 9, 25 } }, 0, 0, coat)
  shape({ { 18, 19, 25 }, { 19, 17, 23 } }, 0, 0, light)
  shape({ { 27, 9, 18 }, { 28, 9, 17 } }, 0, 0, shade)
  shape({ { 18, 31, 35 }, { 19, 30, 35 }, { 20, 30, 34 }, { 21, 29, 33 }, { 22, 29, 32 } }, 0, 0, tan)
  px(19, 23, shade); px(20, 24, shade); px(20, 25, shade); px(20, 26, shade); px(19, 27, shade)
  rect(18, 29, 6, 2, tan); px(23, 30, tanD)
  leg(26, 0, 0, false)
  head(0, (f >= 2 and 1 or 0) - 0, 0, 0, f ~= 3)
end
local function sleep(f)
  local up = f >= 2 and 1 or 0
  shape({ { 21 - up, 14, 28 }, { 22 - up, 11, 31 }, { 23, 9, 33 }, { 24, 8, 34 }, { 25, 7, 34 }, { 26, 7, 34 }, { 27, 7, 34 }, { 28, 7, 33 }, { 29, 8, 33 }, { 30, 10, 32 } }, 0, 0, coat)
  if up == 1 then shape({ { 21, 14, 28 }, { 22, 11, 31 } }, 0, 0, coat) end
  shape({ { 22 - up, 15, 26 } }, 0, 0, light); shape({ { 29, 10, 22 }, { 30, 11, 20 } }, 0, 0, shade)
  -- Tail wrapped round the front, head laid on the paws.
  rect(8, 30, 14, 1, tanD)
  head(-1, 16, 0, 0, false)
  rect(36, 30, 8, 1, tan)
end

poses = { { idle, 4 }, { sit, 4 }, { walk, 8 }, { bark, 4 }, { sleep, 4 } }
if DOG then
  poses = DOG.poses({ idle = idle, sit = sit, stand = stand, rest = REST, px = px, rect = rect, shape = shape, hex = hex })
  COATS = DOG.coats(COATS)
  COLUMNS = 0
  for _, p in ipairs(poses) do COLUMNS = COLUMNS + p[2] end
end
local image = Image(W * COLUMNS, H * #COATS, ColorMode.RGB)
for row, c in ipairs(COATS) do
  coat, shade, light, tan, tanD = hex(c[1]), hex(c[2]), hex(c[3]), hex(c[4]), hex(c[5])
  local column = 0
  for _, p in ipairs(poses) do
    for f = 0, p[2] - 1 do
      cell = {}
      p[1](f)
      -- One dark line round the whole dog.
      for y = 0, H - 1 do for x = 0, W - 1 do
        local i = y * W + x
        local c_ = cell[i]
        if c_ then image:drawPixel(column * W + x, (row - 1) * H + y, c_)
        elseif (x > 0 and cell[i - 1]) or (x < W - 1 and cell[i + 1]) or cell[i - W] or cell[i + W] then
          image:drawPixel(column * W + x, (row - 1) * H + y, INK)
        end
      end end
      column = column + 1
    end
  end
end

local sprite = Sprite(W * COLUMNS, H * #COATS, ColorMode.RGB)
sprite.layers[1].name = "anjing"
sprite:newCel(sprite.layers[1], 1, image, Point(0, 0))
sprite:saveAs(OUT)
print("made " .. NAME)
