-- Raka on his old bicycle with his little sister on the carrier. Raka is cut from his own
-- frames (raka.aseprite and raka_santai.aseprite) and she from the sheet of the school children, so both look
-- exactly as they do on foot; only the legs, arms on the bars and the bicycle are drawn here.
-- The character files are only read. Never overwrites bonceng.aseprite.
--   Aseprite.exe -b --script-param dir=<this folder> --script build_bonceng.lua

local DIR = app.params["dir"]
assert(DIR, "pass --script-param dir=<source folder>")
local OUT = app.fs.joinPath(DIR, "bonceng.aseprite")
if app.fs.isFile(OUT) then print("kept existing bonceng") return end

local W, H = 80, 74
local rgba = app.pixelColor.rgba
local alpha = app.pixelColor.rgbaA
local function hex(h) return rgba(tonumber(h:sub(1, 2), 16), tonumber(h:sub(3, 4), 16), tonumber(h:sub(5, 6), 16), 255) end
local INK = hex("0e0e15")
local SKIN = {}
for _, h in ipairs({ "f4c69e", "c49278", "f4dfc6", "a0685a" }) do SKIN[hex(h)] = true end

local function frames(path)
  local sprite = app.open(path)
  assert(sprite, "cannot open " .. path)
  local list = {}
  for i = 1, #sprite.frames do
    local img = Image(sprite.width, sprite.height, ColorMode.RGB)
    img:drawSprite(sprite, i)
    list[i] = img
  end
  local first
  for _, tag in ipairs(sprite.tags) do if tag.name == "idle" then first = tag.fromFrame.frameNumber end end
  local out = {}
  for i = 0, 7 do out[i + 1] = list[(first or 1) + i] end
  sprite:close()
  return out
end

local raka = app.fs.joinPath(DIR, "../../../characters/raka/source/")
local people = app.open(app.fs.joinPath(DIR, "../../../characters/anak_sd/source/anak_sd.aseprite"))
assert(people, "build anak_sd first")
local seat
for _, tag in ipairs(people.tags) do if tag.name == "adik_sit" then seat = tag.fromFrame.frameNumber end end
local sister = {}
for i = 0, 3 do
  local img = Image(people.width, people.height, ColorMode.RGB)
  img:drawSprite(people, seat + i)
  sister[i + 1] = img
end
people:close()

local LOOKS = {
  { "jaket", frames(raka .. "raka.aseprite"), sleeve = "efbf47", shade = "c2903a", leg = "3c4c67", far = "273245", shin = "3c4c67", shoe = "ececec" },
  { "santai", frames(raka .. "raka_santai.aseprite"), sleeve = "ececec", shade = "c8cad4", leg = "2b2a32", far = "1f1e26", shin = "f4c69e", shoe = "6b4630" },
}

local img
local function px(x, y, c) if x >= 0 and y >= 0 and x < W and y < H then img:drawPixel(x, y, c) end end
local function rect(x, y, w, h, c) for j = y, y + h - 1 do for i = x, x + w - 1 do px(i, j, c) end end end
local function line(x0, y0, x1, y1, c, thick)
  local steps = math.max(math.abs(x1 - x0), math.abs(y1 - y0), 1)
  for i = 0, steps do
    local x, y = math.floor(x0 + (x1 - x0) * i / steps + 0.5), math.floor(y0 + (y1 - y0) * i / steps + 0.5)
    for d = 0, (thick or 1) - 1 do px(x + d, y, c) end
  end
end
-- A limb with a dark edge, so it reads against the frame and the other leg.
local function limb(x0, y0, x1, y1, c, thick)
  line(x0 - 1, y0, x1 - 1, y1, INK, thick + 2); line(x0, y0, x1, y1, c, thick)
end
local function ring(cx, cy, r, c)
  for a = 0, 199 do
    local t = a * math.pi / 100
    px(math.floor(cx + math.cos(t) * r + 0.5), math.floor(cy + math.sin(t) * r + 0.5), c)
  end
end

local REAR, FRONT, AXLE = 21, 61, 60
local function wheel(cx, turn)
  ring(cx, AXLE, 11, INK); ring(cx, AXLE, 10, hex("2b2a33")); ring(cx, AXLE, 9, hex("c6c9d0")); ring(cx, AXLE, 8, hex("8b8f9a"))
  for k = 0, 3 do
    local t = turn + k * math.pi / 4
    local dx, dy = math.floor(math.cos(t) * 7 + 0.5), math.floor(math.sin(t) * 7 + 0.5)
    line(cx - dx, AXLE - dy, cx + dx, AXLE + dy, hex("a8aab2"))
  end
  rect(cx - 1, AXLE - 1, 3, 3, hex("e8e8ee"))
  -- Mudguard.
  for a = 100, 180 do
    local t = a * math.pi / 100
    px(math.floor(cx + math.cos(t) * 12.5 + 0.5), math.floor(AXLE + math.sin(t) * 12.5 + 0.5), hex("4f8a86"))
  end
end

local function frame_of()
  local c, light = hex("3f7a78"), hex("79b4aa")
  local function tube(x0, y0, x1, y1) line(x0, y0 + 1, x1, y1 + 1, INK, 2); line(x0, y0, x1, y1, c, 2); line(x0, y0, x1, y1, light) end
  tube(REAR, AXLE, 34, 50); tube(34, 50, 53, 48); tube(53, 48, 41, AXLE); tube(41, AXLE, REAR, AXLE); tube(34, 50, 41, AXLE)
  tube(52, 44, FRONT, AXLE)
  line(52, 44, 51, 39, hex("c6c9d0"), 2); line(51, 39, 56, 38, INK, 2); rect(55, 37, 3, 2, hex("2b2a33"))
  rect(30, 47, 11, 3, INK); rect(31, 47, 9, 1, hex("5d4236"))
  -- Lamp and bell.
  rect(57, 43, 4, 4, INK); rect(58, 44, 3, 2, hex("f4d492")); rect(48, 37, 3, 3, hex("e9b95a"))
  -- Carrier for the passenger.
  rect(9, 49, 17, 2, INK); rect(10, 49, 15, 1, hex("c6c9d0")); line(12, 51, REAR, AXLE, hex("8b8f9a")); line(23, 51, REAR, AXLE, hex("8b8f9a"))
end

local function leg(look, turn, colour, shin)
  local fx, fy = 41 + math.floor(math.cos(turn) * 6 + 0.5), AXLE + math.floor(math.sin(turn) * 5 + 0.5)
  -- The knee stays forward and lifts with the pedal.
  local kx, ky = math.floor((36 + fx) / 2 + 7), math.floor((48 + fy) / 2 - 2)
  limb(34, 47, kx, ky, colour, 4)
  limb(kx, ky, fx - 1, fy - 1, shin, 3)
  rect(fx - 3, fy - 1, 7, 3, INK); rect(fx - 2, fy - 1, 5, 2, hex(look.shoe))
  rect(fx - 3, fy + 2, 7, 1, hex("8b8f9a"))
end

local function outline_under(src, dx, dy, keep)
  for y = 0, src.height - 1 do
    for x = 0, src.width - 1 do
      local c = src:getPixel(x, y)
      if alpha(c) > 0 and (not keep or keep(x, y, c)) then px(x + dx, y + dy, c) end
    end
  end
end

-- Contact shade on the road, darkest where the tyres touch, so the bicycle sits on it.
local function grounding()
  local function pool(cx, cy, rx, ry, a)
    for y = cy - ry, math.min(H - 1, cy + ry) do
      for x = cx - rx, cx + rx do
        local d = ((x - cx) / rx) ^ 2 + ((y - cy) / (ry + 0.5)) ^ 2
        if d < 1 then px(x, y, rgba(20, 16, 28, math.floor(a * math.min(1, (1 - d) * 1.8)))) end
      end
    end
  end
  pool(41, 71, 37, 3, 130); pool(REAR, 71, 10, 2, 200); pool(FRONT, 71, 10, 2, 200)
end

local function draw(look, step, together)
  grounding()
  local turn = step * math.pi / 4
  local bob = (step == 1 or step == 2 or step == 5 or step == 6) and 1 or 0
  leg(look, turn + math.pi, hex(look.far), hex(look.shin == "f4c69e" and "c49278" or look.far))
  wheel(REAR, turn * 0.5); wheel(FRONT, turn * 0.5)
  frame_of()
  -- Her: sitting on the carrier, holding on to him.
  if together then outline_under(sister[(step // 2) % 4 + 1], -8, 1 - bob) end
  -- Him: everything above the hips, from his own idle frame. The hanging hands are left out
  -- because he holds the bars.
  outline_under(look[2][step + 1], 10, -1 + bob, function(x, y, c) return y < 47 and not (y > 39 and SKIN[c]) end)
  leg(look, turn, hex(look.leg), hex(look.shin))
  -- Her arm round his waist.
  if together then limb(19, 44 - bob, 30, 45 + bob, hex("f4f4ec"), 2); rect(31, 45 + bob, 3, 2, hex("f4c69e")) end
  -- His arm to the handlebar.
  limb(40, 35 + bob, 46, 40 + bob, hex(look.sleeve), 3); limb(46, 40 + bob, 53, 38, hex(look.sleeve), 3)
  line(41, 37 + bob, 46, 42 + bob, hex(look.shade))
  rect(53, 36, 4, 3, hex("f4c69e")); rect(53, 39, 4, 1, hex("c49278"))
end

local s = Sprite(W, H)
s.layers[1].name = "bonceng"
local n = 0
-- With her, then on his own once she has got down.
for row = 1, 4 do
  local look, together = LOOKS[(row - 1) % 2 + 1], row <= 2
  local first = n + 1
  for step = 0, 7 do
    n = n + 1
    if n > 1 then s:newEmptyFrame(n) end
    img = Image(W, H, ColorMode.RGB)
    draw(look, step, together)
    s:newCel(s.layers[1], n, img, Point(0, 0))
    s.frames[n].duration = 0.09
  end
  s:newTag(first, n).name = look[1] .. (together and "" or "_sendiri")
end
s:saveAs(OUT)
print("made bonceng")
