-- Adds the "fidget" animation to raka.aseprite: he takes out his phone while waiting.
-- The new frames are copies of his idle frames with only the near arm and a phone drawn
-- over them; no existing frame is touched. Does nothing if the tag already exists.
--   Aseprite.exe -b raka.aseprite --script add_fidget.lua

local s = app.activeSprite
assert(s, "open raka.aseprite")
for _, tag in ipairs(s.tags) do
  if tag.name == "fidget" then print("fidget already there") return end
end

local function hex(h)
  return app.pixelColor.rgba(tonumber(h:sub(1, 2), 16), tonumber(h:sub(3, 4), 16), tonumber(h:sub(5, 6), 16), 255)
end
local INK, COAT, COAT_S, SKIN, SKIN_S = hex("0e0e15"), hex("efbf47"), hex("c2903a"), hex("f4c69e"), hex("c49278")
local img
local function rect(x, y, w, h, c)
  for j = y, y + h - 1 do for i = x, x + w - 1 do img:drawPixel(i, j, c) end end
end
-- A sleeve from the elbow to the wrist.
local function forearm(x0, y0, x1, y1)
  local n = math.max(math.abs(x1 - x0), math.abs(y1 - y0))
  for pass = 1, 2 do
    for i = 0, n do
      local x = math.floor(x0 + (x1 - x0) * i / n + 0.5)
      local y = math.floor(y0 + (y1 - y0) * i / n + 0.5)
      if pass == 1 then rect(x - 1, y - 2, 3, 6, INK) else rect(x, y - 1, 2, 3, COAT); img:drawPixel(x, y + 2, COAT_S) end
    end
  end
end

-- Sprite frames are 1-based; idle is the first eight. The fidget is three whole idle
-- loops at idle's own pace, so the wind in his jacket never jumps: it starts as idle
-- does, the arm comes up in three steps, holds, and goes down again.
local count = #s.frames
local POSES = { 0, 1, 2, 3, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 3, 2, 1, 0 }
-- Wrist positions from just off the hip to reading height.
local WRIST = { { 21, 46 }, { 26, 44 }, { 28, 41 }, { 28, 39 } }
local OLD_HAND = hex("f4dfc6")

-- The breathing moves the whole body a pixel; find the hanging hand to follow it.
local function bob()
  for y = 44, 52 do
    for x = 17, 22 do
      if img:getPixel(x, y) == OLD_HAND then return y - 47 end
    end
  end
  return 0
end

local first = count + 1
for i, pose in ipairs(POSES) do
  local n = count + i
  s:newEmptyFrame(n)
  img = Image(s.width, s.height)
  img:drawSprite(s, (i - 1) % 8 + 1)
  if pose > 0 then
    local dy = bob()
    -- take away the hand that hung at his side, or he would have two near arms
    rect(17, 46 + dy, 4, 1, hex("cb9c3f")); rect(18, 47 + dy, 4, 1, hex("cb9c3f")); rect(17, 48 + dy, 5, 1, INK)
    local w = WRIST[pose]
    local x, y = w[1], w[2] + dy
    forearm(19, 42 + dy, x, y)
    if pose < 4 then
      rect(x, y - 2, 4, 4, INK); rect(x + 1, y - 1, 2, 2, SKIN)
      if pose > 1 then rect(x + 1, y - 7, 6, 7, INK); rect(x + 2, y - 6, 4, 5, hex("34333b")) end
    else
      rect(29, 32 + dy, 6, 9, INK); rect(30, 33 + dy, 4, 7, hex("a8e0e0"))
      -- something scrolling past on the screen
      rect(31, 34 + dy + (i // 3) % 3 * 2, 2, 1, hex("f0f4fa"))
      rect(28, 38 + dy, 4, 4, INK); rect(29, 39 + dy, 2, 2, SKIN)
      img:drawPixel(31, (i // 4) % 2 == 0 and 38 + dy or 39 + dy, SKIN_S)
    end
  end
  s:newCel(s.layers[1], n, img, Point(0, 0))
  s.frames[n].duration = s.frames[(i - 1) % 8 + 1].duration
end
-- Frames added at the end stretch the tag that was last; give it back its own length.
for _, old in ipairs(s.tags) do
  if old.toFrame.frameNumber > count then old.toFrame = s.frames[count] end
end
local tag = s:newTag(first, count + #POSES)
tag.name = "fidget"
s:saveAs(s.filename)
print("added fidget")
