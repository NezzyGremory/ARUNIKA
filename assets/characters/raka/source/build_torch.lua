-- Adds a torch-holding set to Raka from his existing 48x64 frames. His face, hair, clothes,
-- body and stride are copied from raka.aseprite; only the near arm and the hand-lit torch are
-- redrawn. The result is saved separately so the production source is never overwritten here.
--   Aseprite.exe -b --script-param dir=<this folder> --script build_torch.lua
local DIR = app.params["dir"]
assert(DIR, "pass --script-param dir=<source folder>")
local SOURCE = app.fs.joinPath(DIR, "raka.aseprite")
local OUT = app.fs.joinPath(DIR, "raka_with_torch_v2.aseprite")
assert(not app.fs.isFile(OUT), OUT .. " exists; move it away first")

local R = dofile(app.fs.joinPath(DIR, "../../shared/from_reference.lua"))
local F = dofile(app.fs.joinPath(DIR, "../../shared/figure.lua"))
F.use(R)
local sprite = assert(app.open(SOURCE), "cannot open raka.aseprite")
assert(sprite.width == 48 and sprite.height == 64, "Raka's canvas must stay 48x64")
assert(#sprite.layers == 1, "expected Raka's single art layer")

local pc = app.pixelColor
local H = R.hex
local INK = H("0e0e15")
local WOOD_DARK, WOOD, WOOD_LIGHT = H("4c3926"), H("795b32"), H("a47a39")
local FIRE = { k = WOOD_DARK, o = H("c2903a"), y = H("ffdc7a"), w = H("f0f4fa") }
local SLEEVE = {
  H("ffdc7a"), H("efbf47"), H("cb9c3f"),
  cuff = WOOD_LIGHT,
  skin = { H("f4c69e"), H("c49278"), H("a0685a") },
}
local FLAMES = {
  { "...k...", "..kok..", ".koyok.", ".koywk.", "..oywk.", "...yw.." },
  { "..k....", "..kok..", ".koyok.", "..oywk.", ".koywk.", "..yw..." },
  { "....k..", "...kok.", "..koyok", "..koywk", "...oywk", "....yw." },
  { "...k...", "..kok..", ".koyok.", "..koywk", "...oywk", "....yw." },
}

local function tag_range(name)
  for _, tag in ipairs(sprite.tags) do
    if tag.name == name then
      return tag.fromFrame.frameNumber, tag.toFrame.frameNumber
    end
  end
  error("missing Raka animation tag: " .. name)
end

local function read_figure(frame_number)
  local image, g = Image(F.W, F.H, ColorMode.RGB), F.blank()
  image:drawSprite(sprite, frame_number)
  for y = 0, F.H - 1 do
    for x = 0, F.W - 1 do
      local p = image:getPixel(x, y)
      if pc.rgbaA(p) > 127 then
        F.set(g, x, y, { pc.rgbaR(p), pc.rgbaG(p), pc.rgbaB(p) })
      end
    end
  end
  return g
end

local function px(g, x, y, colour)
  F.set(g, x, y, colour)
end

local function erase_old_near_arm(g)
	-- Keep the jacket body at x<=32, remove only the hanging near arm outside its silhouette.
	for y = 36, 48 do
		for x = 33, 40 do g[y * F.W + x] = nil end
  end
end

local function torch(g, hand_y, phase)
  local shaft_x = 38
  local shaft_top = hand_y - 18
  for y = shaft_top, hand_y do
    px(g, shaft_x - 1, y, INK)
    px(g, shaft_x, y, (y + phase) % 4 == 0 and WOOD_LIGHT or WOOD)
    px(g, shaft_x + 1, y, WOOD_DARK)
    px(g, shaft_x + 2, y, INK)
  end
  -- A compact pixel flame with a hot center; only its silhouette shifts between frames.
  local flame = FLAMES[phase % #FLAMES + 1]
  for y, row in ipairs(flame) do
    for x = 1, #row do
      local colour = FIRE[row:sub(x, x)]
      if colour then px(g, shaft_x - 3 + x, shaft_top - #flame + y - 1, colour) end
    end
  end
  -- The old shoulder remains; a new, continuous jacket sleeve reaches to the torch grip.
  F.sleeve(g, 30, 37, shaft_x, hand_y, SLEEVE, INK, -1, 7.0, 6.0, "clasp")
end

local function image_for(base_frame, hand_y, phase)
  local g = read_figure(base_frame)
  erase_old_near_arm(g)
  torch(g, hand_y, phase)
  local image = Image(F.W, F.H, ColorMode.RGB)
  for i, colour in pairs(g) do image:drawPixel(i % F.W, i // F.W, R.colour(colour)) end
  return image
end

local original_frame_count = #sprite.frames
local torch_ranges = {}

local function add_animation(name, base_name, hand_heights)
  local first_base, last_base = tag_range(base_name)
  local base_count = last_base - first_base + 1
  local first = #sprite.frames + 1
  for i, hand_y in ipairs(hand_heights) do
    local base_frame = first_base + ((i - 1) % base_count)
    local new_frame = #sprite.frames + 1
    sprite:newEmptyFrame(new_frame)
    sprite:newCel(sprite.layers[1], new_frame, image_for(base_frame, hand_y, i - 1), Point(0, 0))
    sprite.frames[new_frame].duration = sprite.frames[base_frame].duration
  end
  torch_ranges[#torch_ranges + 1] = { name, first, #sprite.frames }
end

assert(original_frame_count == #sprite.frames, "unexpected source frame count")
add_animation("torch_idle", "idle", { 31, 30, 30, 31, 32, 31, 30, 30 })
add_animation("torch_walk", "walk", { 31, 30, 29, 30, 31, 32, 31, 30 })
add_animation("torch_run", "run", { 30, 29, 28, 29, 30, 31 })
add_animation("torch_jump", "jump", { 29, 28, 29 })
add_animation("torch_fall", "fall", { 30, 31 })
add_animation("torch_interact", "interact", { 31, 30 })
add_animation("torch_pickup", "idle", { 44, 40, 36, 33, 31 })

-- Add tags after all frames exist. Aseprite expands a tag whose end is the current
-- last frame when later frames are appended, which would otherwise merge every set.
for _, range in ipairs(torch_ranges) do
  sprite:newTag(range[2], range[3]).name = range[1]
end

sprite:saveAs(OUT)
sprite:close()
print("RAKA_TORCH=OK")
