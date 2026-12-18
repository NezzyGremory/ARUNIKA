-- Builds the art of Mbah Surya's house: dalam (the room), tirai (its curtains), depan (leaves nearest us), mbah (nine poses of four frames) and
-- keris. All of it is drawn by the .lua files beside this one; the reference pictures here are
-- only what they were drawn after. An existing .aseprite is never overwritten: move it away.
--   Aseprite.exe -b --script-param dir=<this folder> --script build_mbah.lua
local DIR = app.params["dir"]
assert(DIR, "pass --script-param dir=<source folder>")
for _, name in ipairs({ "dalam", "tirai", "depan", "mbah", "keris" }) do
  local path = DIR .. "/" .. name .. ".aseprite"
  assert(not app.fs.isFile(path), path .. " exists; move it away first")
  local img = assert(loadfile(DIR .. "/" .. name .. ".lua"))(DIR)
  local s = Sprite(img.width, img.height)
  s.cels[1].image = img
  s.cels[1].position = Point(0, 0)
  s:saveAs(path)
  s:close()
end
print("built")
