-- Raka's acting for directed scenes, in his house clothes. Every frame of raka_adegan.aseprite
-- goes through the same dressing as his walking (santai_dress.lua), so the same Raka comes
-- out whatever he was wearing when the scene began. Never overwrites raka_adegan_santai.aseprite.
--   Aseprite.exe -b raka_adegan.aseprite --script build_adegan_santai.lua

local source = app.activeSprite
assert(source, "open raka_adegan.aseprite")
local DIR = app.fs.filePath(source.filename)
local OUT = app.fs.joinPath(DIR, "raka_adegan_santai.aseprite")
if app.fs.isFile(OUT) then print("kept raka_adegan_santai") return end
local dress = dofile(app.fs.joinPath(DIR, "santai_dress.lua")).dress

local sprite = Sprite(source.width, source.height, ColorMode.RGB)
sprite.layers[1].name = "raka_adegan_santai"
for i = 1, #source.frames do
  local img = Image(source.width, source.height, ColorMode.RGB)
  img:drawSprite(source, i)
  if i > 1 then sprite:newEmptyFrame(i) end
  sprite:newCel(sprite.layers[1], i, dress(img), Point(0, 0))
  sprite.frames[i].duration = source.frames[i].duration
end
for _, tag in ipairs(source.tags) do
  sprite:newTag(tag.fromFrame.frameNumber, tag.toFrame.frameNumber).name = tag.name
end
sprite:saveAs(OUT)
print("made raka_adegan_santai")
