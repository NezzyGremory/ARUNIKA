-- Assembles raka.aseprite from the seed PNG frames. Refuses to overwrite an existing file.
-- aseprite -b --script-param frames=<folder> --script-param out=<raka.aseprite> --script build_aseprite.lua
local frames_dir, out = app.params["frames"], app.params["out"]
if app.fs.isFile(out) then
  print("Refusing to overwrite " .. out)
  return
end

-- name, frame count, milliseconds per frame
local animations = {
  { "idle", 4, 300 }, { "walk", 8, 100 }, { "run", 6, 90 },
  { "jump", 3, 120 }, { "fall", 2, 150 }, { "interact", 2, 250 },
}

local sprite = Sprite(48, 64, ColorMode.RGB)
local layer = sprite.layers[1]
layer.name = "raka"
local index = 0
local ranges = {}
for _, animation in ipairs(animations) do
  local name, count, ms = animation[1], animation[2], animation[3]
  local first = index + 1
  for i = 0, count - 1 do
    index = index + 1
    if index > 1 then sprite:newEmptyFrame(index) end
    local image = Image { fromFile = app.fs.joinPath(frames_dir, name .. "_" .. i .. ".png") }
    sprite:newCel(layer, index, image, Point(0, 0))
    sprite.frames[index].duration = ms / 1000
  end
  ranges[#ranges + 1] = { name, first, index }
end
for _, range in ipairs(ranges) do
  local tag = sprite:newTag(range[2], range[3])
  tag.name = range[1]
end
sprite:saveAs(out)
print("Saved " .. out .. " with " .. #sprite.frames .. " frames")
