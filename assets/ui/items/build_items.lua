-- Icons for what Raka carries, 16 x 16 each, in one row. Never overwrites an existing file.
--   Aseprite.exe -b --script-param dir=<this folder> --script build_items.lua
-- Order: laptop, hp, roti, air, charger, dompet, baju, megono.

local DIR = app.params["dir"]
assert(DIR, "pass --script-param dir=<folder>")
local PATH = DIR .. "/items.aseprite"
if app.fs.isFile(PATH) then print("kept existing items") return end

local function hex(h)
  return app.pixelColor.rgba(tonumber(h:sub(1, 2), 16), tonumber(h:sub(3, 4), 16), tonumber(h:sub(5, 6), 16), 255)
end
local img = Image(128, 16)
local ox = 0
local function px(x, y, c) img:drawPixel(ox + x, y, c) end
local function rect(x, y, w, h, c) for j = y, y + h - 1 do for i = x, x + w - 1 do px(i, j, c) end end end
local INK = hex("1b1424")
local function box(x, y, w, h, c) rect(x, y, w, h, INK); rect(x + 1, y + 1, w - 2, h - 2, c) end

-- laptop
box(2, 2, 12, 9, hex("4a4a5e")); rect(4, 4, 8, 5, hex("7ac4d8")); rect(5, 5, 4, 1, hex("e8fbff"))
box(1, 11, 14, 3, hex("b9bfcc")); rect(6, 12, 4, 1, hex("6d7280"))
ox = 16 -- hp
box(4, 1, 8, 14, hex("34333b")); rect(5, 3, 6, 9, hex("7ac4d8")); rect(6, 4, 3, 1, hex("e8fbff")); rect(7, 13, 2, 1, hex("b9bfcc"))
ox = 32 -- roti
box(1, 5, 14, 9, hex("d8943c")); rect(3, 4, 10, 1, INK); rect(3, 6, 10, 2, hex("f0c060")); for _, x in ipairs({ 4, 8, 12 }) do rect(x, 9, 1, 3, hex("a8682c")) end
ox = 48 -- air
box(5, 3, 7, 12, hex("8fd0e8")); box(6, 1, 5, 3, hex("c8483c")); rect(6, 8, 5, 3, hex("f3ead7")); rect(6, 5, 1, 2, hex("e8fbff"))
ox = 64 -- charger
box(3, 2, 8, 7, hex("e8e2d4")); rect(5, 0, 1, 2, INK); rect(8, 0, 1, 2, INK)
rect(7, 9, 1, 3, INK); rect(7, 12, 6, 1, INK); rect(12, 8, 1, 4, INK); rect(11, 6, 3, 3, hex("b9bfcc"))
ox = 80 -- dompet
box(1, 4, 14, 10, hex("8a5a36")); rect(2, 6, 12, 1, hex("a9764c")); box(9, 7, 6, 5, hex("6b4630")); rect(11, 9, 2, 1, hex("f2c45a"))
rect(3, 3, 9, 1, hex("6c8a5a"))
ox = 96 -- baju
box(4, 2, 8, 13, hex("4f7a9a")); box(1, 3, 4, 6, hex("4f7a9a")); box(11, 3, 4, 6, hex("4f7a9a")); rect(4, 4, 8, 4, hex("4f7a9a")); rect(6, 2, 4, 2, INK)
ox = 112 -- nasi megono
box(1, 7, 14, 8, hex("2f5a34")); rect(3, 5, 10, 3, hex("e8e2d4")); rect(5, 3, 6, 2, hex("fbf4e2"))
for _, p in ipairs({ { 4, 6 }, { 7, 4 }, { 10, 6 }, { 8, 6 }, { 6, 7 } }) do px(p[1], p[2], hex("8fae5a")) end
px(9, 5, hex("c8483c")); rect(3, 10, 10, 1, hex("6a9a48"))

local s = Sprite(128, 16)
s:newCel(s.layers[1], 1, img, Point(0, 0))
s:saveAs(PATH)
print("made items")
