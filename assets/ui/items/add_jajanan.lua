-- Adds the village's street food to items.aseprite: gorengan, sate, cilok (cells 8 to 10).
-- Does nothing once they are there.
--   Aseprite.exe -b --script-param dir=<this folder> --script add_jajanan.lua

local DIR = app.params["dir"]
assert(DIR, "pass --script-param dir=<folder>")
local s = assert(app.open(DIR .. "/items.aseprite"))
if s.width > 128 then print("already there") return end
s:crop(Rectangle(0, 0, 176, 16))
local old = s.layers[1]:cel(1)
local img = Image(176, 16)
img:drawImage(old.image, old.position)

local function hex(h) return app.pixelColor.rgba(tonumber(h:sub(1, 2), 16), tonumber(h:sub(3, 4), 16), tonumber(h:sub(5, 6), 16), 255) end
local ox = 128
local function px(x, y, c) img:drawPixel(ox + x, y, c) end
local function rect(x, y, w, h, c) for j = y, y + h - 1 do for i = x, x + w - 1 do px(i, j, c) end end end
local INK = hex("1b1424")
local function box(x, y, w, h, c) rect(x, y, w, h, INK); rect(x + 1, y + 1, w - 2, h - 2, c) end

-- gorengan: a paper bag with fritters looking out
box(2, 6, 12, 10, hex("e8dcc0")); rect(4, 10, 8, 1, hex("c8b890")); rect(4, 12, 8, 1, hex("c8b890"))
box(3, 2, 5, 6, hex("d8943c")); rect(4, 3, 2, 1, hex("f8d070")); box(8, 1, 5, 7, hex("b8702c")); rect(9, 2, 2, 2, hex("e8a850")); px(11, 5, hex("5f8a46"))
ox = 144 -- sate
for i, x in ipairs({ 3, 7, 11 }) do
  rect(x + 1, 1, 1, 14, hex("e8d0a0")); for k = 0, 2 do box(x - 1, 2 + k * 3 + i % 2, 5, 4, hex("8a4a2c")); px(x, 3 + k * 3 + i % 2, hex("d8883c")) end
end
ox = 160 -- cilok
box(3, 4, 10, 11, hex("cfe4ea")); for _, p in ipairs({ { 5, 10 }, { 9, 11 }, { 6, 6 }, { 10, 7 } }) do rect(p[1] - 1, p[2] - 1, 3, 3, hex("f3ead7")); px(p[1], p[2] + 1, hex("c8483c")) end
rect(9, 0, 1, 7, hex("d8b070")); rect(3, 4, 10, 1, INK)

s.cels[1].image = img
s.cels[1].position = Point(0, 0)
s:saveAs(DIR .. "/items.aseprite")
print("added street food")
