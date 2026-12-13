-- Raka at home: white T-shirt, black shorts and sandals, no jacket or bag. Made from
-- raka.aseprite frame by frame, so every pose, tag and timing stays the same; the face and
-- hair are not touched. raka.aseprite is only read. Never overwrites raka_santai.aseprite.
--   Aseprite.exe -b raka.aseprite --script build_santai.lua

local source = app.activeSprite
assert(source, "open raka.aseprite")
local OUT = app.fs.joinPath(app.fs.filePath(source.filename), "raka_santai.aseprite")
if app.fs.isFile(OUT) then print("kept raka_santai") return end

local function hex(h)
  return app.pixelColor.rgba(tonumber(h:sub(1, 2), 16), tonumber(h:sub(3, 4), 16), tonumber(h:sub(5, 6), 16), 255)
end
local function set(list) local s = {} for k, v in pairs(list) do s[hex(k)] = v == true and true or hex(v) end return s end

local JACKET = set({ efbf47 = "ececec", ffdc7a = "fbfbf8", cb9c3f = "c8cad4", c2903a = "c8cad4", a47a39 = "a2a4b2", ["795b32"] = "7c7e90", ["4c3926"] = "6a6870" })
local SKIN = set({ f4c69e = true, c49278 = true, f4dfc6 = true, a0685a = true })
local OUTLINE = set({ ["0e0e15"] = true, ["030306"] = true, ["080810"] = true, ["141018"] = true })
local DARK = set({ ["262933"] = true, ["212128"] = true, ["34333b"] = true, ["3f3d44"] = true, ["18161e"] = true, ["191a21"] = true, ["12141c"] = true })
local JEANS = set({ ["3c4c67"] = true, ["313e55"] = true, ["273245"] = true })
local SHORTS = set({ ["3c4c67"] = "3f3d44", ["313e55"] = "2b2a32", ["273245"] = "1f1e26", ["262933"] = "1f1e26" })
local LEG = set({ ["3c4c67"] = "f4c69e", ["313e55"] = "e0ac86", ["273245"] = "c49278", ["262933"] = "c49278" })
local SHOE = set({ ececec = true, bec0c8 = true, a79281 = true, d4bba4 = true, ["6a6870"] = true, ["746c69"] = true, f0f4fa = true, ["555153"] = true, f4dfc6 = true })
local SKIN_L, SKIN_D, SOLE, STRAP, INK = hex("f4c69e"), hex("c49278"), hex("6b4630"), hex("3a2c30"), hex("0e0e15")

local function dress(img)
  local w, h = img.width, img.height
  local function get(x, y) if x < 0 or y < 0 or x >= w or y >= h then return 0 end return img:getPixel(x, y) end
  local function each(f) for y = 0, h - 1 do for x = 0, w - 1 do local c = img:getPixel(x, y) if app.pixelColor.rgbaA(c) > 0 then f(x, y, c) end end end end

  -- The face places everything else.
  local top
  each(function(x, y, c) if SKIN[c] and not top then top = y end end)
  local sum, count, chin = 0, 0, top
  each(function(x, y, c) if SKIN[c] and y < top + 9 then sum, count, chin = sum + x, count + 1, math.max(chin, y) end end)
  local face = sum // count
  local waist, foot = h, 0
  each(function(x, y, c) if JEANS[c] then waist = math.min(waist, y) end foot = math.max(foot, y) end)
  if waist == h then waist = chin + 13 end
  local knee = waist + math.floor((foot - waist) * 0.45)

  -- Hands, to tell a sleeve from the jacket flying behind him.
  local hands = {}
  each(function(x, y, c) if SKIN[c] and y > chin + 3 and y < waist + 8 then hands[#hands + 1] = { x, y } end end)
  local shoulder = { face, chin + 4 }
  local function arm(x, y)
    local best, along = 99, 0
    for _, hand in ipairs(hands) do
      -- The far hand hangs from the far shoulder, or its arm would cross his chest.
      local ax, ay, bx, by = hand[1] > face and face + 4 or face - 5, shoulder[2], hand[1], hand[2]
      local length = (bx - ax) ^ 2 + (by - ay) ^ 2
      local t = length > 0 and math.max(0, math.min(1, ((x - ax) * (bx - ax) + (y - ay) * (by - ay)) / length)) or 0
      local d = math.sqrt((x - ax - t * (bx - ax)) ^ 2 + (y - ay - t * (by - ay)) ^ 2)
      if d < best then best, along = d, t end
    end
    return best, along
  end

  local out = img:clone()
  each(function(x, y, c)
    local torso = x >= face - 8 and x <= face + 6
    if JACKET[c] then
      local d, t = arm(x, y)
      if d <= 1.6 and t > 0.55 then out:drawPixel(x, y, (c == hex("efbf47") or c == hex("ffdc7a")) and SKIN_L or SKIN_D)
      elseif (torso and y > chin) or d <= 2.6 then out:drawPixel(x, y, JACKET[c])
      else out:drawPixel(x, y, 0) end
    elseif y >= waist - 1 and SHORTS[c] then
      out:drawPixel(x, y, y < knee and SHORTS[c] or LEG[c])
    elseif DARK[c] and y > chin + 2 and y < waist - 1 then
      -- The bag and the jacket's navy trim.
      if x < face - 8 and arm(x, y) > 2.6 then out:drawPixel(x, y, 0) else out:drawPixel(x, y, hex("c8cad4")) end
    elseif SHOE[c] and y > knee + 2 then
      local below = get(x, y + 1)
      if not SHOE[below] then out:drawPixel(x, y, SOLE)
      else out:drawPixel(x, y, (x + y) % 3 == 0 and STRAP or SKIN_L) end
    end
  end)

  -- Nothing of the bag or the jacket stays out behind his back.
  for y = chin + 4, math.min(h - 1, waist + 3) do for x = 0, face - 9 do
    local c = out:getPixel(x, y)
    if app.pixelColor.rgbaA(c) > 0 and not SKIN[c] and (arm(x, y) > 1.8 or DARK[c] or OUTLINE[c] or c == hex("1f1e26") or c == hex("2b2a32") or c == hex("3f3d44")) then out:drawPixel(x, y, 0) end
  end end

  -- Outlines left with nothing inside them.
  local cleaned = out:clone()
  for y = 0, h - 1 do for x = 0, w - 1 do
    local c = out:getPixel(x, y)
    if OUTLINE[c] then
      local holds = false
      for dy = -1, 1 do for dx = -1, 1 do
        local nx, ny = x + dx, y + dy
        if nx >= 0 and ny >= 0 and nx < w and ny < h then
          local n = out:getPixel(nx, ny)
          if app.pixelColor.rgbaA(n) > 0 and not OUTLINE[n] then holds = true end
        end
      end end
      if not holds then cleaned:drawPixel(x, y, 0) end
    end
  end end
  -- And a line round whatever lost its own.
  local lined = cleaned:clone()
  for y = 0, h - 1 do for x = 0, w - 1 do
    if app.pixelColor.rgbaA(cleaned:getPixel(x, y)) == 0 then
      for _, n in ipairs({ { 1, 0 }, { -1, 0 }, { 0, 1 }, { 0, -1 } }) do
        local nx, ny = x + n[1], y + n[2]
        if nx >= 0 and ny >= 0 and nx < w and ny < h then
          local c = cleaned:getPixel(nx, ny)
          if app.pixelColor.rgbaA(c) > 0 and not OUTLINE[c] then lined:drawPixel(x, y, INK) end
        end
      end
    end
  end end
  -- Loose crumbs, not joined to him.
  local seen = {}
  for sy = 0, h - 1 do for sx = 0, w - 1 do
    if not seen[sy * w + sx] and app.pixelColor.rgbaA(lined:getPixel(sx, sy)) > 0 then
      local part, queue = {}, { { sx, sy } }
      seen[sy * w + sx] = true
      while #queue > 0 do
        local p = table.remove(queue)
        part[#part + 1] = p
        for dy = -1, 1 do for dx = -1, 1 do
          local nx, ny = p[1] + dx, p[2] + dy
          if nx >= 0 and ny >= 0 and nx < w and ny < h and not seen[ny * w + nx] and app.pixelColor.rgbaA(lined:getPixel(nx, ny)) > 0 then
            seen[ny * w + nx] = true
            queue[#queue + 1] = { nx, ny }
          end
        end end
      end
      if #part < 40 then for _, p in ipairs(part) do lined:drawPixel(p[1], p[2], 0) end end
    end
  end end
  return lined
end

local images = {}
for i = 1, #source.frames do
  local img = Image(source.width, source.height, ColorMode.RGB)
  img:drawSprite(source, i)
  images[i] = dress(img)
end

local sprite = Sprite(source.width, source.height, ColorMode.RGB)
sprite.layers[1].name = "raka_santai"
for i, img in ipairs(images) do
  if i > 1 then sprite:newEmptyFrame(i) end
  sprite:newCel(sprite.layers[1], i, img, Point(0, 0))
  sprite.frames[i].duration = source.frames[i].duration
end
for _, tag in ipairs(source.tags) do
  local copy = sprite:newTag(tag.fromFrame.frameNumber, tag.toFrame.frameNumber)
  copy.name = tag.name
end
sprite:saveAs(OUT)
print("made raka_santai")
