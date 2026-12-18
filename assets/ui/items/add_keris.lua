-- Adds the keris to items.aseprite: cell 12. Does nothing once it is there.
--   Aseprite.exe -b --script-param dir=<this folder> --script add_keris.lua
local DIR = app.params["dir"]
assert(DIR, "pass --script-param dir=<folder>")
local s = assert(app.open(DIR .. "/items.aseprite"))
if s.width > 192 then print("already there") return end
s:crop(Rectangle(0, 0, 208, 16))
local old = s.layers[1]:cel(1)
local img = Image(208, 16)
img:drawImage(old.image, old.position)
local function hex(h) return app.pixelColor.rgba(tonumber(h:sub(1, 2), 16), tonumber(h:sub(3, 4), 16), tonumber(h:sub(5, 6), 16), 255) end
local key = { k = hex("1b1424"), s = hex("aab0bc"), d = hex("5c5a68"), g = hex("e0b04a"), w = hex("8a5a2c"), b = hex("52301a") }
local rows = {
  "..............k.",
  ".............ksk",
  "............ksdk",
  "...........ksdk.",
  "..........kssk..",
  ".........ksdk...",
  "........ksdk....",
  ".......kssk.....",
  "......ksdk......",
  "...k.ksdk.......",
  "...kkssk........",
  "....kggk........",
  "...kwgggk.......",
  "..kwbk.kk.......",
  ".kwwbk..........",
  ".kkkk...........",
}
for y, row in ipairs(rows) do for x = 1, #row do
  local c = key[row:sub(x, x)]
  if c then img:drawPixel(192 + x - 1, y - 1, c) end
end end
s.cels[1].image = img
s.cels[1].position = Point(0, 0)
s:saveAs(DIR .. "/items.aseprite")
s:saveCopyAs(DIR .. "/items.png")
print("added keris")
