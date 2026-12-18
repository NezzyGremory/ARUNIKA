-- Adds the jlamprang cloth to items.aseprite: cell 11.
-- Does nothing once it is there.
--   Aseprite.exe -b --script-param dir=<this folder> --script add_kain.lua

local DIR = app.params["dir"]
assert(DIR, "pass --script-param dir=<folder>")
local s = assert(app.open(DIR .. "/items.aseprite"))
if s.width > 176 then print("already there") return end
s:crop(Rectangle(0, 0, 192, 16))
local old = s.layers[1]:cel(1)
local img = Image(192, 16)
img:drawImage(old.image, old.position)

local function hex(h) return app.pixelColor.rgba(tonumber(h:sub(1, 2), 16), tonumber(h:sub(3, 4), 16), tonumber(h:sub(5, 6), 16), 255) end
local ox = 176
local function px(x, y, c) img:drawPixel(ox + x, y, c) end
local function rect(x, y, w, h, c) for j = y, y + h - 1 do for i = x, x + w - 1 do px(i, j, c) end end end
local INK = hex("1b1424")
local RED, BLUE, YEL, WHITE = hex("c8382c"), hex("2c4f9a"), hex("f0c038"), hex("f3ead7")

-- a folded cloth: dark blue ground, jlamprang stars and circles in red, yellow and white
rect(1, 3, 14, 11, INK)
rect(2, 4, 12, 9, BLUE)
for _, c in ipairs({ { 4, 6 }, { 10, 6 }, { 4, 11 }, { 10, 11 } }) do
  rect(c[1] - 1, c[2] - 1, 3, 3, RED)
  px(c[1], c[2], YEL)
end
rect(7, 8, 2, 2, WHITE)
px(7, 5, YEL) px(8, 5, YEL) px(7, 12, YEL) px(8, 12, YEL)
px(6, 8, WHITE) px(9, 9, WHITE)
-- the fold at the top and a hem line
rect(2, 4, 12, 1, hex("5a78c0"))
rect(2, 12, 12, 1, hex("1c3470"))
-- a thread of red tied round it
rect(7, 2, 2, 1, RED) rect(7, 14, 2, 1, RED)

s.cels[1].image = img
s.cels[1].position = Point(0, 0)
s:saveAs(DIR .. "/items.aseprite")
s:saveCopyAs(DIR .. "/items.png")
print("added kain")
