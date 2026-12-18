-- Raka at home: white T-shirt, black shorts and sandals, no jacket or bag. Made from
-- raka.aseprite frame by frame, so every pose, tag and timing stays the same; the face and
-- hair are not touched. raka.aseprite is only read. Never overwrites raka_santai.aseprite.
--   Aseprite.exe -b raka.aseprite --script build_santai.lua

local source = app.activeSprite
assert(source, "open raka.aseprite")
local OUT = app.fs.joinPath(app.fs.filePath(source.filename), "raka_santai.aseprite")
if app.fs.isFile(OUT) then print("kept raka_santai") return end

local dress = dofile(app.fs.joinPath(app.fs.filePath(source.filename), "santai_dress.lua")).dress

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
