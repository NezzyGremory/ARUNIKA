-- Art for the morning after the market: Raka asleep at his desk, the computer still on, the phone,
-- his hand, and the close-up of his face in a white shirt. Same colours, hair and face as the
-- other close-up (build_closeup.lua, whose drawing helpers this script borrows).
-- Never overwrites an existing file; delete the .aseprite to draw it again.
--   Aseprite.exe -b --script-param dir=<this folder> --script build_bangun.lua

local DIR = app.params["dir"]
assert(DIR, "pass --script-param dir=<folder>")

-- The helpers of build_closeup.lua, up to where its own drawing starts.
local f = assert(io.open(DIR .. "/build_closeup.lua", "r"))
local src = f:read("*a")
f:close()
src = src:sub(1, src:find("local INK =", 1, true) - 1)
src = src .. "\nreturn { hex = hex, px = px, rect = rect, disc = disc, line = line, curve = curve, fill = fill,"
  .. " stroke = stroke, shape = shape, patch = patch, lock = lock, use = function(i) img = i end,"
  .. " image = function() return img end }"
local K = assert(load(src, "closeup_helpers"))()
local hex, px, rect, disc, line, shape, patch, curve, fill, stroke, lock = K.hex, K.px, K.rect, K.disc, K.line,
  K.shape, K.patch, K.curve, K.fill, K.stroke, K.lock

local function save(name, w, h, frames, draw)
  local path = DIR .. "/" .. name .. ".aseprite"
  if app.fs.isFile(path) then print("kept existing " .. name) return end
  local s = Sprite(w, h)
  for n = 1, frames do
    if n > 1 then s:newEmptyFrame(n) end
    local img = Image(w, h)
    K.use(img)
    draw(n, img)
    s:newCel(s.layers[1], n, img, Point(0, 0))
  end
  s:saveAs(path)
  print("made " .. name)
end

local function rgb(c) return app.pixelColor.rgbaR(c), app.pixelColor.rgbaG(c), app.pixelColor.rgbaB(c), app.pixelColor.rgbaA(c) end

-- Lightens or tints what is already there, in four steps so it reads as pixel shading.
local PROTECT = nil -- {x, y, w, h}: the lit screen itself is not tinted again
local function mix(x, y, col, a)
  local img = K.image()
  if PROTECT and x >= PROTECT[1] and y >= PROTECT[2] and x < PROTECT[1] + PROTECT[3] and y < PROTECT[2] + PROTECT[4] then return end
  if x < 0 or y < 0 or x >= img.width or y >= img.height or a <= 0 then return end
  local r, g, b, al = rgb(img:getPixel(x, y))
  if al == 0 then return end
  local cr, cg, cb = rgb(col)
  a = math.floor(a * 10 + 0.5) / 10
  if a <= 0 then return end
  img:drawPixel(x, y, app.pixelColor.rgba(math.floor(r + (cr - r) * a), math.floor(g + (cg - g) * a), math.floor(b + (cb - b) * a), al))
end
local function glow(cx, cy, rx, ry, col, strength)
  for y = math.floor(cy - ry), math.ceil(cy + ry) do
    for x = math.floor(cx - rx), math.ceil(cx + rx) do
      local d = ((x - cx) / rx) ^ 2 + ((y - cy) / ry) ^ 2
      if d < 1 then mix(x, y, col, strength * (1 - d) ^ 2.4) end
    end
  end
end
local function ellipse(cx, cy, rx, ry, c)
  for y = -ry, ry do for x = -rx, rx do
    if (x / rx) ^ 2 + (y / ry) ^ 2 <= 1 then px(cx + x, cy + y, c) end
  end end
end
local function box(x, y, w, h, c, ink) rect(x, y, w, h, ink or hex("0e0e15")); rect(x + 1, y + 1, w - 2, h - 2, c) end

local INK = hex("0e0e15")
local SKIN, SKIN_S, SKIN_D, SKIN_L = hex("f4c69e"), hex("dba583"), hex("b57f6c"), hex("ffdfbd")
local HAIR1, HAIR2, HAIR3, HAIR4 = hex("212128"), hex("2b2b36"), hex("3f3d48"), hex("6a6878")
-- the cool light of a screen at night, and the white shirt under it
local SCREEN, SCREEN_L = hex("7fd8ff"), hex("cdf3ff")
local SHIRT, SHIRT_S, SHIRT_D, SHIRT_L = hex("c9d0ea"), hex("9aa3cc"), hex("6a72a0"), hex("eef2ff")

-- A deterministic pseudo-random, so a rebuild looks the same.
local seed = 7
local function rnd(n) seed = (seed * 1103515245 + 12345) % 2147483648; return seed % n end

---------------------------------------------------------------- the monitor's code, four frames
-- Lines of code scrolling up inside a 160 x 110 screen.
save("bangun_layar", 160, 110, 4, function(n, img)
  rect(0, 0, 160, 110, hex("0d2230"))
  local tones = { hex("7fd8ff"), hex("9be8a8"), hex("f2c45a"), hex("e8e8f4"), hex("f08a9a") }
  seed = 11
  local shift = (n - 1) * 3
  for row = 0, 16 do
    local y = 4 + row * 7 - shift
    if y > -6 and y < 108 then
      local indent = (rnd(3)) * 8
      local x = 6 + indent
      local pieces = 2 + rnd(4)
      for _ = 1, pieces do
        local w = 6 + rnd(22)
        rect(x, y, w, 3, tones[1 + rnd(#tones)])
        x = x + w + 4
        if x > 140 then break end
      end
    end
  end
  -- the line being written, with its cursor
  rect(6, 98 - shift // 2, 40, 3, hex("e8e8f4"))
  if n % 2 == 1 then rect(48, 97 - shift // 2, 3, 5, hex("ffffff")) end
  -- a faint scan across it
  for y = 0, 109, 2 do for x = 0, 159, 1 do mix(x, y, hex("000000"), 0.25) end end
end)

---------------------------------------------------------------- the room: the desk and the computer
save("bangun_kamar", 426, 240, 1, function(n, img)
  -- wall and floor, a blue before sunrise
  rect(0, 0, 426, 176, hex("232b58"))
  for x = 0, 425, 14 do rect(x, 0, 1, 176, hex("29326a")) end
  rect(0, 0, 426, 14, hex("151a3c"))
  rect(0, 168, 426, 8, hex("1a2048"))
  rect(0, 176, 426, 64, hex("3a2f4a"))
  for x = 0, 425, 40 do rect(x, 176, 1, 64, hex("2e2540")) end
  for y = 188, 238, 14 do rect(0, y, 426, 1, hex("2e2540")) end

  -- the window, still night with a thin line of dawn
  box(26, 26, 88, 100, hex("101a45"), hex("0b0b1a"))
  for y = 28, 123 do
    local t = (y - 28) / 95
    local c = t < 0.55 and hex("141f50") or (t < 0.8 and hex("2f3f7e") or hex("a8627a"))
    rect(28, y, 84, 1, c)
  end
  for _, s in ipairs({ { 40, 40 }, { 58, 52 }, { 82, 36 }, { 96, 60 }, { 48, 72 }, { 70, 46 } }) do px(s[1], s[2], hex("dfe6ff")) end
  shape({ { 28, 120 }, { 50, 104 }, { 74, 112 }, { 96, 100 }, { 112, 116 }, { 112, 124 }, { 28, 124 } }, hex("0e1230"), nil)
  rect(68, 28, 3, 96, hex("0b0b1a"))
  rect(28, 74, 84, 3, hex("0b0b1a"))
  shape({ { 18, 20 }, { 42, 20 }, { 38, 130 }, { 16, 130 } }, hex("4a3868"), INK)
  shape({ { 100, 20 }, { 124, 20 }, { 124, 130 }, { 104, 130 } }, hex("4a3868"), INK)

  -- the shelf of books
  box(130, 40, 54, 132, hex("3b2a46"))
  for shelf = 0, 3 do
    local y = 44 + shelf * 32
    rect(133, y + 26, 48, 3, hex("57405c"))
    local x = 135
    while x < 176 do
      local w = 3 + rnd(4)
      local h = 14 + rnd(11)
      rect(x, y + 26 - h, w, h, ({ hex("c8584c"), hex("e0b04a"), hex("4a8aa8"), hex("6aa07a"), hex("8a6aa8") })[1 + rnd(5)])
      x = x + w + 1
    end
  end

  -- the board with its sums, and a poster
  box(194, 38, 62, 44, hex("48537e"))
  stroke({ { 200, 46 }, { 222, 46 } }, hex("9fb0e0"), false)
  stroke({ { 200, 54 }, { 240, 54 } }, hex("9fb0e0"), false)
  stroke({ { 200, 62 }, { 228, 62 } }, hex("9fb0e0"), false)
  line(236, 62, 248, 72, hex("e08a7a"))
  box(366, 36, 38, 52, hex("6a4a7a"))
  rect(372, 44, 26, 18, hex("e6b45a")); rect(372, 66, 26, 3, hex("cfd6f0")); rect(372, 72, 18, 3, hex("cfd6f0"))

  -- string lights along the top, nearly out
  for i = 0, 22 do
    local x = i * 19
    local y = 20 + math.floor(math.sin(i * 0.9) * 3 + 3)
    px(x, y, hex("0b0b1a")); px(x + 1, y, hex("0b0b1a"))
    px(x, y + 1, ({ hex("e8b858"), hex("e0806a"), hex("8ad0e8") })[1 + i % 3])
    px(x + 1, y + 1, hex("40384a"))
  end

  -- the desk: top, drawers, legs
  rect(218, 146, 208, 7, hex("8a6450"))
  rect(218, 146, 208, 1, hex("b08a6a"))
  rect(218, 153, 208, 3, hex("5a3e34"))
  box(354, 156, 60, 18, hex("5a3e34"))
  rect(366, 162, 36, 3, hex("c8a878"))
  rect(222, 156, 6, 20, hex("4a3328"))
  rect(406, 156, 6, 20, hex("4a3328"))
  rect(216, 174, 200, 3, hex("1a2048"))

  -- the monitor, its stand, the keyboard and a mug
  box(266, 84, 84, 54, hex("14141f"))
  rect(270, 88, 76, 46, hex("0d2230"))
  rect(302, 138, 10, 8, hex("2a2a38"))
  rect(288, 144, 38, 3, hex("1c1c28"))
  box(262, 140, 76, 6, hex("1d2236"))
  for x = 265, 334, 4 do rect(x, 141, 3, 2, hex("39466a")) end
  box(344, 141, 9, 5, hex("1d2236"))
  rect(360, 130, 14, 16, hex("d8d0c0")); rect(361, 131, 12, 3, hex("6a4a3a")); rect(374, 134, 3, 7, hex("d8d0c0"))
  -- his phone, lying by the keyboard
  box(246, 142, 14, 6, hex("20243a"))
  rect(248, 143, 10, 4, hex("0c0e18"))

  -- the chair, pushed back a little
  shape({ { 206, 100 }, { 244, 98 }, { 246, 150 }, { 208, 154 } }, hex("2a2448"), INK)
  rect(222, 154, 4, 22, hex("1a1a28"))
  rect(206, 174, 36, 3, hex("1a1a28"))

  -- Raka, asleep over the desk: his back in a white shirt, his head down on his arms
  shape({ { 204, 112 }, { 226, 104 }, { 248, 114 }, { 256, 140 }, { 250, 172 }, { 214, 176 }, { 204, 150 } }, SHIRT_S, INK)
  patch({ { 214, 114 }, { 232, 108 }, { 244, 118 }, { 238, 150 }, { 222, 146 } }, SHIRT)
  patch({ { 224, 112 }, { 236, 110 }, { 242, 120 }, { 232, 124 } }, SHIRT_L)
  stroke(curve({ { 216, 150 }, { 228, 156 }, { 244, 154 } }, false), SHIRT_D, false)
  shape({ { 236, 136 }, { 262, 134 }, { 270, 142 }, { 256, 148 }, { 236, 148 } }, SHIRT, INK)
  ellipse(246, 124, 14, 11, HAIR1)
  line(236, 118, 230, 112, HAIR1); line(244, 114, 244, 106, HAIR1); line(254, 118, 260, 112, HAIR1)
  rect(238, 120, 18, 2, HAIR3)
  patch({ { 244, 132 }, { 258, 132 }, { 258, 138 }, { 246, 138 } }, SKIN_S)

  -- the light: the screen fills the desk, the keyboard, his shirt and the wall behind
  PROTECT = { 266, 84, 84, 54 }
  glow(308, 112, 120, 90, hex("6ac8ff"), 0.22)
  glow(300, 146, 70, 12, SCREEN_L, 0.5)
  glow(246, 128, 34, 28, hex("8ad8ff"), 0.25)
  glow(380, 142, 36, 18, hex("8ad8ff"), 0.2)
  glow(300, 178, 100, 18, hex("5ab8f0"), 0.16)
  PROTECT = nil
end)

---------------------------------------------------------------- the desk, close (his head is laid over it in the game)
save("bangun_meja", 426, 240, 1, function(n, img)
  rect(0, 0, 426, 240, hex("1c2350"))
  for x = 0, 425, 18 do rect(x, 0, 1, 150, hex("232b60")) end
  seed = 5
  for i = 0, 11 do
    local x, y = 10 + i * 36 + rnd(14), 12 + rnd(36)
    local c = ({ hex("e8b858"), hex("e0806a"), hex("8ad0e8") })[1 + i % 3]
    ellipse(x, y, 6, 6, hex("2a3068"))
    glow(x, y, 10, 10, c, 0.6)
  end
  -- the monitor, big in the corner: bezel, stand, and the screen is the sheet laid over it
  box(246, 16, 190, 130, hex("12121c"))
  rect(250, 20, 182, 122, hex("0d2230"))
  rect(320, 146, 30, 18, hex("20202c"))
  rect(306, 160, 58, 4, hex("181824"))
  -- the desk, going away from us
  rect(0, 164, 426, 76, hex("7a5642"))
  for y = 170, 238, 9 do rect(0, y, 426, 1, hex("694837")) end
  rect(0, 164, 426, 3, hex("a67c5c"))
  -- the keyboard at the right, keys catching the screen
  local board = { { 304, 186 }, { 424, 182 }, { 430, 226 }, { 300, 232 } }
  fill(board, hex("171c30")); stroke(board, INK, true)
  for row = 0, 3 do
    local y = 190 + row * 9
    local x0 = 310 + row * 2
    for k = 0, 8 do
      local x = x0 + k * 13
      rect(x, y + row // 2, 11, 6, row == 0 and hex("33406a") or hex("2b3558"))
      rect(x, y + row // 2, 11, 1, hex("55689a"))
    end
  end
  -- a mug, a notebook and a pen
  box(392, 150, 22, 26, hex("d8d0c0"))
  rect(414, 156, 4, 10, hex("d8d0c0"))
  box(206, 204, 62, 30, hex("e8e0c4"))
  for y = 210, 228, 5 do rect(212, y, 50, 1, hex("a8a090")) end
  line(258, 208, 296, 230, hex("c8584c"))
  -- the light from the screen across the desk
  PROTECT = { 250, 20, 182, 122 }
  glow(340, 100, 200, 130, hex("6ac8ff"), 0.2)
  glow(360, 196, 90, 30, SCREEN_L, 0.4)
  glow(270, 190, 70, 40, hex("7fd8ff"), 0.22)
  glow(250, 170, 40, 10, SCREEN_L, 0.2)
  PROTECT = nil
end)

---------------------------------------------------------------- his phone on the desk: dark, then lit
save("bangun_hp", 64, 40, 2, function(n, img)
  box(2, 4, 60, 32, hex("23273d"), INK)
  rect(4, 6, 56, 28, n == 1 and hex("0b0d16") or hex("5aa0e0"))
  if n == 2 then
    rect(4, 6, 56, 28, hex("6ab0f0"))
    rect(6, 8, 52, 6, hex("a8d4ff"))
    ellipse(14, 24, 5, 5, hex("f2c45a"))
    rect(24, 20, 20, 3, hex("e8f4ff")); rect(24, 26, 14, 2, hex("c0dcff"))
    rect(48, 20, 8, 8, hex("4fc46a"))
  else
    for i = 0, 4 do px(10 + i * 9, 12, hex("151a2a")) end
  end
  rect(2, 4, 60, 1, hex("3a3f5c"))
end)

---------------------------------------------------------------- his hand, open then closed on the phone
save("bangun_tangan", 128, 96, 2, function(n, img)
  -- a white sleeve coming in from the left, the wrist, the back of the hand
  shape({ { -4, 34 }, { 36, 28 }, { 50, 34 }, { 50, 66 }, { 36, 72 }, { -4, 78 } }, SHIRT, INK)
  patch({ { 0, 40 }, { 30, 34 }, { 44, 40 }, { 30, 46 }, { 0, 50 } }, SHIRT_L)
  patch({ { 0, 66 }, { 30, 62 }, { 44, 62 }, { 30, 72 }, { 0, 76 } }, SHIRT_S)
  shape({ { 48, 36 }, { 66, 34 }, { 82, 38 }, { 82, 64 }, { 66, 68 }, { 48, 64 } }, SKIN, INK)
  patch({ { 52, 54 }, { 80, 52 }, { 80, 64 }, { 52, 64 } }, SKIN_S)
  if n == 1 then
    -- fingers stretched out, reaching, and the thumb a little apart
    for i, y in ipairs({ 36, 46, 56, 64 }) do
      shape({ { 80, y - 1 }, { 112 - i * 2, y - 2 }, { 118 - i * 3, y + 3 }, { 112 - i * 2, y + 7 }, { 80, y + 6 } }, SKIN, INK)
      line(84, y, 108 - i * 2, y - 1, SKIN_L)
    end
    shape({ { 56, 66 }, { 80, 72 }, { 96, 84 }, { 90, 90 }, { 70, 82 }, { 54, 74 } }, SKIN, INK)
  else
    -- fingers curled round the phone's edge: bent knuckles, the thumb over the top
    for i, y in ipairs({ 36, 46, 56, 64 }) do
      shape({ { 80, y - 1 }, { 98, y - 3 }, { 106, y + 2 }, { 100, y + 8 }, { 80, y + 6 } }, SKIN, INK)
      line(86, y, 98, y - 1, SKIN_L)
      line(100, y + 2, 100, y + 7, SKIN_D)
    end
    shape({ { 56, 64 }, { 84, 70 }, { 108, 60 }, { 110, 68 }, { 84, 80 }, { 58, 74 } }, SKIN, INK)
  end
  glow(90, 50, 50, 40, hex("8ad8ff"), 0.2)
end)

---------------------------------------------------------------- his phone, held up: the back of it, in his fingers
save("bangun_hp_pegang", 140, 200, 1, function(n, img)
  box(30, 6, 86, 168, hex("2a2e48"), INK)
  rect(34, 10, 78, 160, hex("23273d"))
  rect(34, 10, 78, 2, hex("5a6090"))
  box(44, 18, 22, 22, hex("14162a"), INK)
  disc(55, 29, 6, hex("0a0a14")); disc(55, 29, 3, hex("2a3a6a")); px(53, 27, hex("a8c8ff"))
  rect(70, 22, 4, 4, hex("e8e0c0"))
  -- the light of its screen leaks round the edges
  rect(116, 20, 2, 140, hex("8ad8ff")); rect(28, 20, 2, 140, hex("5a98d8"))
  -- the fingers wrapped from the right, the thumb at the left edge
  for i, y in ipairs({ 90, 112, 134, 154 }) do
    shape({ { 140, y - 8 }, { 112, y - 9 }, { 98, y - 4 }, { 98, y + 6 }, { 112, y + 10 }, { 140, y + 10 } }, SKIN, INK)
    line(104, y - 5, 124, y - 6, SKIN_L)
    line(100, y, 100, y + 5, SKIN_D)
  end
  shape({ { 18, 110 }, { 40, 100 }, { 44, 130 }, { 34, 156 }, { 16, 150 } }, SKIN, INK)
  patch({ { 22, 140 }, { 36, 130 }, { 34, 152 }, { 20, 148 } }, SKIN_S)
  glow(120, 90, 40, 70, hex("8ad8ff"), 0.25)
end)

---------------------------------------------------------------- his face half asleep, a white shirt: shut, half, open
do
  local src2 = nil
  local g = assert(io.open(DIR .. "/build_closeup.lua", "r"))
  src2 = g:read("*a")
  g:close()
  src2 = src2:gsub('save%("closeup_raka", 3', 'save("closeup_raka_kaos", 3')
  -- the jacket becomes a white shirt, and the hood a shadow under the collar
  src2 = src2:gsub('local COAT, COAT_S, COAT_D, COAT_L = [^\n]*',
    'local COAT, COAT_S, COAT_D, COAT_L = hex("e6eaf8"), hex("b4bcdc"), hex("7e86b0"), hex("ffffff")')
  src2 = src2:gsub('hex%("262933"%)', 'hex("8e96bc")')
  local chunk = assert(load(src2, "closeup_variant"))
  chunk()
end
