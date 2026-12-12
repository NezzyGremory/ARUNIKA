-- Close-up of Raka asleep by the train window. Same colours, hair and jacket as his sprite.
-- Never overwrites an existing file.
--   Aseprite.exe -b --script-param dir=<this folder> --script build_closeup.lua

local DIR = app.params["dir"]
assert(DIR, "pass --script-param dir=<folder>")
local W, H = 426, 240

local function hex(h)
  return app.pixelColor.rgba(tonumber(h:sub(1, 2), 16), tonumber(h:sub(3, 4), 16), tonumber(h:sub(5, 6), 16), 255)
end

local img
local function px(x, y, c)
  if x >= 0 and y >= 0 and x < img.width and y < img.height then img:drawPixel(x, y, c) end
end
local function rect(x, y, w, h, c)
  for j = y, y + h - 1 do for i = x, x + w - 1 do px(i, j, c) end end
end
local function disc(cx, cy, r, c)
  for y = -r, r do for x = -r, r do
    if x * x + y * y <= r * r + r then px(cx + x, cy + y, c) end
  end end
end
local function line(x0, y0, x1, y1, c)
  local n = math.floor(math.max(math.abs(x1 - x0), math.abs(y1 - y0), 1))
  for i = 0, n do px(math.floor(x0 + (x1 - x0) * i / n + 0.5), math.floor(y0 + (y1 - y0) * i / n + 0.5), c) end
end

-- A smooth curve through the points (Catmull-Rom), closed or open.
local function curve(points, closed)
  local out, n = {}, #points
  local function at(i)
    if closed then return points[(i - 1) % n + 1] end
    return points[math.max(1, math.min(n, i))]
  end
  for i = 1, closed and n or n - 1 do
    local a, b, c, d = at(i - 1), at(i), at(i + 1), at(i + 2)
    for s = 0, 11 do
      local t = s / 12
      local t2, t3 = t * t, t * t * t
      local function f(k)
        return 0.5 * (2 * b[k] + (c[k] - a[k]) * t + (2 * a[k] - 5 * b[k] + 4 * c[k] - d[k]) * t2
          + (3 * b[k] - a[k] - 3 * c[k] + d[k]) * t3)
      end
      out[#out + 1] = { f(1), f(2) }
    end
  end
  if not closed then out[#out + 1] = points[n] end
  return out
end

local function fill(points, colour)
  local top, bottom = math.huge, -math.huge
  for _, p in ipairs(points) do top = math.min(top, p[2]); bottom = math.max(bottom, p[2]) end
  for y = math.floor(top), math.ceil(bottom) do
    local cuts, mid = {}, y + 0.5
    for i, a in ipairs(points) do
      local b = points[i % #points + 1]
      if (a[2] <= mid) ~= (b[2] <= mid) then cuts[#cuts + 1] = a[1] + (mid - a[2]) / (b[2] - a[2]) * (b[1] - a[1]) end
    end
    table.sort(cuts)
    for i = 1, #cuts - 1, 2 do
      for x = math.floor(cuts[i] + 0.5), math.floor(cuts[i + 1] + 0.5) - 1 do px(x, y, colour) end
    end
  end
end

local function stroke(points, colour, closed)
  for i = 1, #points - (closed and 0 or 1) do
    local a, b = points[i], points[i % #points + 1]
    line(a[1], a[2], b[1], b[2], colour)
  end
end

-- A filled, outlined smooth shape.
local function shape(points, colour, ink)
  local c = curve(points, true)
  fill(c, colour)
  if ink then stroke(c, ink, true) end
end
local function patch(points, colour) fill(curve(points, true), colour) end

-- One lock of hair: wide at the root, sharp at the tip, bent through the middle.
local function lock(root, mid, tip, width, colour, ink, shine)
  local dx, dy = tip[1] - root[1], tip[2] - root[2]
  local len = math.sqrt(dx * dx + dy * dy)
  local nx, ny = -dy / len * width, dx / len * width
  local points = curve({ { root[1] + nx, root[2] + ny }, { mid[1] + nx * 0.6, mid[2] + ny * 0.6 }, tip,
    { mid[1] - nx * 0.6, mid[2] - ny * 0.6 }, { root[1] - nx, root[2] - ny } }, false)
  fill(points, colour)
  if ink then stroke(points, ink, false) end
  if shine then
    stroke(curve({ { root[1] + nx * 0.2, root[2] + ny * 0.2 }, { mid[1] + nx * 0.15, mid[2] + ny * 0.15 },
      { (mid[1] + tip[1]) / 2, (mid[2] + tip[2]) / 2 } }, false), shine, false)
  end
end

local function save(name, frames, draw)
  local path = DIR .. "/" .. name .. ".aseprite"
  if app.fs.isFile(path) then print("kept existing " .. name) return end
  local s = Sprite(W, H)
  for n = 1, frames do
    if n > 1 then s:newEmptyFrame(n) end
    img = Image(W, H)
    draw(n)
    s:newCel(s.layers[1], n, img, Point(0, 0))
  end
  s:saveAs(path)
  print("made " .. name)
end

local INK = hex("0e0e15")
local SKIN, SKIN_S, SKIN_D, SKIN_L = hex("f4c69e"), hex("dba583"), hex("b57f6c"), hex("ffdfbd")
local BLUSH = hex("e8a088")
local HAIR0, HAIR1, HAIR2, HAIR3, HAIR4 = hex("12141c"), hex("212128"), hex("2b2b36"), hex("3f3d48"), hex("6a6878")
local COAT, COAT_S, COAT_D, COAT_L = hex("efbf47"), hex("c2903a"), hex("8a6430"), hex("ffdd7a")

---------------------------------------------------------------- the carriage behind, soft
save("closeup_bg", 1, function()
  rect(0, 0, W, H, hex("6b5a5e"))
  -- wall with a little light falling off to the left
  local tones = { "4a3f4c", "574953", "64545a", "735f5f", "826b65" }
  for i, tone in ipairs(tones) do
    local x = (i - 1) * 60
    for y = 0, H - 1 do
      rect(x + ((y // 2) % 2), y, 62, 1, hex(tone))
    end
  end
  -- the seat back he leans against
  shape({ { -20, 78 }, { 40, 62 }, { 92, 74 }, { 108, 130 }, { 112, 260 }, { -20, 260 } }, hex("6e3a62"), INK)
  patch({ { -20, 92 }, { 36, 74 }, { 80, 84 }, { 92, 130 }, { 88, 260 }, { -20, 260 } }, hex("8f4a78"))
  for x = 8, 80, 18 do line(x, 92, x + 6, 239, hex("7a3f68")) end
  -- window: sky, far hills and fields, all soft
  rect(292, 18, 134, 176, INK); rect(297, 23, 129, 166, hex("a9a69a")); rect(303, 29, 123, 154, hex("2f2a3c"))
  local sky = { "5f9bd2", "86b8dc", "b9d6dc", "e8e2b8", "ffe6a8" }
  for i, tone in ipairs(sky) do rect(306, 32 + (i - 1) * 19, 120, 20, hex(tone)) end
  patch({ { 306, 122 }, { 340, 104 }, { 372, 118 }, { 400, 100 }, { 440, 114 }, { 440, 150 }, { 306, 150 } }, hex("7d97b4"))
  patch({ { 306, 134 }, { 350, 126 }, { 390, 138 }, { 440, 128 }, { 440, 182 }, { 306, 182 } }, hex("8fae5a"))
  rect(306, 152, 120, 3, hex("a9c46a")); rect(306, 166, 120, 4, hex("789a4a")); rect(306, 176, 120, 4, hex("678841"))
  for _, b in ipairs({ { 338, 62, 9 }, { 352, 58, 12 }, { 368, 64, 9 }, { 396, 84, 7 }, { 408, 80, 9 } }) do
    disc(b[1], b[2], b[3], hex("fff4dc"))
  end
  rect(297, 189, 129, 9, hex("e4d8bc")); rect(297, 198, 129, 2, INK)
  -- a drawn curtain beside the window
  shape({ { 280, 16 }, { 306, 18 }, { 302, 90 }, { 312, 150 }, { 298, 196 }, { 278, 198 }, { 286, 110 } }, hex("b0563a"), INK)
  for _, x in ipairs({ 285, 293 }) do line(x, 22, x + 4, 190, hex("8f4030")) end
  rect(282, 118, 26, 6, hex("e9b95a"))
  rect(0, 14, W, 3, hex("3a3040"))
end)

---------------------------------------------------------------- Raka: eyes shut, half, open
save("closeup_raka", 3, function(n)
  -- back of the hair, behind the face
  shape({ { 146, 128 }, { 132, 84 }, { 150, 48 }, { 196, 26 }, { 250, 30 }, { 288, 58 }, { 294, 96 },
    { 280, 120 }, { 262, 78 }, { 190, 80 }, { 176, 150 }, { 160, 176 } }, HAIR1, INK)
  lock({ 160, 70 }, { 122, 64 }, { 82, 78 }, 17, HAIR1, INK, HAIR3)
  lock({ 160, 96 }, { 124, 100 }, { 90, 122 }, 14, HAIR1, INK, HAIR3)
  lock({ 164, 124 }, { 140, 140 }, { 118, 166 }, 11, HAIR1, INK, HAIR3)
  lock({ 190, 48 }, { 168, 26 }, { 132, 22 }, 15, HAIR1, INK, HAIR3)
  lock({ 225, 42 }, { 220, 16 }, { 196, 2 }, 14, HAIR1, INK, HAIR3)
  lock({ 250, 46 }, { 268, 22 }, { 300, 20 }, 12, HAIR1, INK, HAIR3)

  -- hood lining, neck and jacket
  shape({ { 150, 190 }, { 178, 168 }, { 214, 188 }, { 262, 176 }, { 290, 196 }, { 280, 260 }, { 150, 260 } }, hex("262933"), INK)
  shape({ { 190, 158 }, { 242, 170 }, { 250, 202 }, { 224, 224 }, { 192, 204 } }, SKIN_S, INK)
  patch({ { 192, 162 }, { 226, 184 }, { 248, 180 }, { 244, 194 }, { 220, 204 }, { 194, 186 } }, SKIN_D)
  shape({ { 188, 204 }, { 224, 222 }, { 256, 200 }, { 252, 260 }, { 196, 260 } }, hex("eef0f6"), INK)
  patch({ { 188, 208 }, { 210, 228 }, { 204, 260 }, { 192, 260 } }, hex("bcc0d0"))
  line(226, 224, 228, 239, hex("bcc0d0"))
  shape({ { 70, 270 }, { 98, 214 }, { 140, 188 }, { 178, 186 }, { 204, 222 }, { 212, 270 } }, COAT, INK)
  shape({ { 238, 270 }, { 248, 220 }, { 266, 190 }, { 300, 198 }, { 338, 222 }, { 356, 270 } }, COAT, INK)
  patch({ { 74, 262 }, { 100, 220 }, { 128, 202 }, { 116, 232 }, { 112, 262 } }, COAT_S)
  patch({ { 300, 206 }, { 332, 226 }, { 348, 262 }, { 312, 262 } }, COAT_S)
  -- collar flaps, seams and folds
  shape({ { 150, 182 }, { 182, 174 }, { 208, 214 }, { 190, 224 }, { 168, 204 } }, COAT_L, INK)
  shape({ { 250, 186 }, { 276, 180 }, { 282, 196 }, { 254, 222 }, { 242, 214 } }, COAT_L, INK)
  stroke(curve({ { 130, 196 }, { 150, 214 }, { 158, 239 } }, false), COAT_D, false)
  stroke(curve({ { 292, 200 }, { 278, 218 }, { 276, 239 } }, false), COAT_D, false)
  stroke(curve({ { 150, 192 }, { 172, 210 }, { 196, 232 } }, false), COAT_L, false)
  for y = 220, 236, 8 do disc(262, y, 2, COAT_D); px(261, y - 1, COAT_L) end

  -- face, three-quarter view looking right
  shape({ { 182, 66 }, { 224, 56 }, { 262, 64 }, { 276, 88 }, { 278, 102 }, { 273, 112 }, { 280, 130 },
    { 277, 146 }, { 271, 164 }, { 256, 178 }, { 240, 181 }, { 214, 172 }, { 192, 156 }, { 180, 134 }, { 174, 100 } }, SKIN, INK)
  -- shade down the far side, under the jaw and beneath the fringe
  patch({ { 176, 100 }, { 190, 120 }, { 192, 146 }, { 212, 166 }, { 238, 178 }, { 216, 173 }, { 193, 156 }, { 181, 134 } }, SKIN_S)
  patch({ { 180, 82 }, { 204, 92 }, { 232, 88 }, { 258, 94 }, { 276, 90 }, { 262, 70 }, { 224, 60 }, { 186, 68 } }, SKIN_S)
  patch({ { 266, 148 }, { 275, 140 }, { 273, 158 }, { 262, 170 } }, SKIN_S)
  patch({ { 236, 62 }, { 256, 66 }, { 268, 82 }, { 244, 80 } }, SKIN_D)
  patch({ { 200, 132 }, { 214, 129 }, { 224, 135 }, { 210, 139 } }, BLUSH)
  patch({ { 262, 130 }, { 272, 128 }, { 274, 134 }, { 265, 135 } }, BLUSH)
  -- ear
  shape({ { 176, 112 }, { 188, 110 }, { 192, 124 }, { 188, 140 }, { 180, 142 }, { 174, 128 } }, SKIN_S, INK)
  stroke(curve({ { 180, 118 }, { 186, 122 }, { 183, 130 }, { 186, 135 } }, false), SKIN_D, false)
  -- nose
  stroke(curve({ { 250, 112 }, { 256, 128 }, { 262, 136 }, { 255, 139 } }, false), SKIN_D, false)
  patch({ { 244, 114 }, { 250, 130 }, { 247, 137 }, { 242, 126 } }, SKIN_S)
  line(252, 140, 257, 140, SKIN_D); px(258, 130, SKIN_L); px(258, 131, SKIN_L)
  -- mouth, a little open while asleep
  stroke(curve({ { 236, 154 }, { 246, 156 }, { 256, 153 } }, false), hex("8a4a44"), false)
  if n == 1 then patch({ { 241, 156 }, { 248, 157 }, { 252, 156 }, { 247, 160 } }, hex("8a4a44")) end
  line(242, 162, 250, 161, SKIN_S); line(244, 168, 252, 167, SKIN_L)

  -- brows
  lock({ 232, 102 }, { 214, 97 }, { 194, 101 }, 3, HAIR1, nil, nil)
  lock({ 253, 102 }, { 263, 98 }, { 275, 103 }, 2.5, HAIR1, nil, nil)

  -- eyes: near one on the left, far one narrower
  local function eye(cx, cy, rx, ry)
    if n == 1 then
      stroke(curve({ { cx - rx, cy }, { cx - rx * 0.4, cy + 4 }, { cx + rx * 0.4, cy + 4 }, { cx + rx, cy - 1 } }, false), INK, false)
      stroke(curve({ { cx - rx + 1, cy + 1 }, { cx - rx * 0.4, cy + 5 }, { cx + rx * 0.4, cy + 5 }, { cx + rx - 1, cy } }, false), INK, false)
      for i = -2, 2 do line(cx + i * rx // 3, cy + 5, cx + i * rx // 3 + i, cy + 8, HAIR2) end
      stroke(curve({ { cx - rx + 2, cy - 5 }, { cx, cy - 7 }, { cx + rx - 2, cy - 5 } }, false), SKIN_D, false)
      return
    end
    local h = n == 2 and ry * 0.5 or ry
    local top = cy + ry - h * 2 + 1
    shape({ { cx - rx, cy }, { cx - rx * 0.5, top }, { cx + rx * 0.4, top - 1 }, { cx + rx, cy - 2 },
      { cx + rx * 0.5, cy + ry - 1 }, { cx - rx * 0.5, cy + ry } }, hex("f6f4f8"), nil)
    local iris = math.floor(math.min(rx * 0.5, h + 1))
    local ix, iy = cx + rx // 5, math.floor((top + cy + ry) / 2)
    disc(ix, iy, iris, hex("3a2a22")); disc(ix, iy + 1, math.max(iris - 2, 1), hex("6b4a2c"))
    line(ix - iris + 2, iy + iris - 2, ix + iris - 2, iy + iris - 2, hex("a5743c"))
    disc(ix, iy, math.max(iris // 2 - 1, 1), INK)
    if n == 3 then rect(ix - iris // 2 - 1, iy - iris // 2 - 1, 3, 3, hex("ffffff")); px(ix + iris // 2, iy + 2, hex("ffffff")) end
    local lid = curve({ { cx - rx - 1, cy }, { cx - rx * 0.5, top - 1 }, { cx + rx * 0.4, top - 2 }, { cx + rx + 1, cy - 3 } }, false)
    stroke(lid, INK, false)
    for _, p in ipairs(lid) do px(math.floor(p[1]), math.floor(p[2]) - 1, INK) end
    -- the lid covers the top of the iris
    stroke(curve({ { cx - rx + 2, top - 5 }, { cx, top - 7 }, { cx + rx - 2, top - 5 } }, false), SKIN_D, false)
    line(cx - rx // 2, cy + ry + 1, cx + rx // 2, cy + ry + 1, SKIN_D)
  end
  eye(214, 116, 17, 9)
  eye(263, 115, 9, 8)

  -- fringe over the forehead, in separate locks with a shine
  shape({ { 168, 110 }, { 170, 70 }, { 200, 44 }, { 248, 42 }, { 280, 66 }, { 284, 92 }, { 262, 68 }, { 220, 66 }, { 190, 78 } }, HAIR1, nil)
  lock({ 204, 54 }, { 182, 82 }, { 174, 134 }, 13, HAIR2, INK, HAIR4)
  lock({ 214, 50 }, { 200, 78 }, { 188, 100 }, 13, HAIR1, INK, HAIR3)
  lock({ 224, 48 }, { 222, 76 }, { 206, 96 }, 12, HAIR2, INK, HAIR4)
  lock({ 238, 46 }, { 246, 72 }, { 234, 98 }, 11, HAIR1, INK, HAIR3)
  lock({ 248, 50 }, { 264, 68 }, { 260, 94 }, 10, HAIR2, INK, HAIR4)
  lock({ 260, 56 }, { 282, 74 }, { 290, 108 }, 9, HAIR1, INK, HAIR3)
  lock({ 188, 62 }, { 170, 88 }, { 154, 108 }, 10, HAIR2, INK, HAIR3)
  -- crown
  lock({ 210, 56 }, { 182, 38 }, { 150, 44 }, 14, HAIR2, INK, HAIR4)
  lock({ 232, 52 }, { 228, 30 }, { 210, 16 }, 12, HAIR2, INK, HAIR4)
  lock({ 244, 52 }, { 262, 36 }, { 286, 38 }, 11, HAIR2, INK, HAIR4)
  for _, s in ipairs({ { 186, 52, 214, 40 }, { 222, 38, 248, 42 }, { 170, 66, 184, 54 } }) do
    line(s[1], s[2], s[3], s[4], HAIR4)
  end
  -- warm window light along the right edge of the face and hair
  stroke(curve({ { 270, 66 }, { 277, 88 }, { 277, 102 } }, false), hex("fff0c4"), false)
  stroke(curve({ { 279, 128 }, { 276, 146 }, { 270, 162 }, { 258, 175 } }, false), hex("fff0c4"), false)
  stroke(curve({ { 302, 201 }, { 326, 214 }, { 340, 232 } }, false), hex("fff0c4"), false)
end)

---------------------------------------------------------------- loose strands that stir
save("closeup_hair", 4, function(n)
  local sway = ({ 0, 2, 3, 1 })[n]
  lock({ 100, 80 }, { 82, 76 + sway }, { 62, 84 + sway * 2 }, 4, HAIR1, INK, nil)
  lock({ 104, 118 }, { 88, 122 + sway }, { 72, 134 + sway }, 3, HAIR1, INK, nil)
  lock({ 150, 26 }, { 134, 18 - sway }, { 116, 20 - sway * 2 }, 3, HAIR1, INK, nil)
  lock({ 206, 90 }, { 200 + sway, 104 }, { 196 + sway * 2, 114 }, 2.5, HAIR2, nil, nil)
  lock({ 252, 86 }, { 252 + sway, 98 }, { 249 + sway * 2, 108 }, 2, HAIR2, nil, nil)
end)
