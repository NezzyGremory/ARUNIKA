-- Marks over somebody's head: startled, puzzled, a drop of sweat, a breath let go.
-- 16 x 16 a cell, one row. Never overwrites an existing file.
--   Aseprite.exe -b --script-param dir=<this folder> --script build_tanda.lua

local DIR = app.params["dir"]
assert(DIR, "pass --script-param dir=<source folder>")
local OUT = app.fs.joinPath(DIR, "tanda.aseprite")
if app.fs.isFile(OUT) then print("kept tanda") return end
local C = { k = "1a1622", y = "f8d048", Y = "fff0a0", o = "e08c30", b = "7cc4e8", B = "d8f0fc", c = "3c7cb0", w = "f4f4ec", g = "b8c0cc" }
local ART = {
  { "....kkkkkk......", "....kYyyok......", "....kYyyok......", "....kYyyok......", "....kYyyok......", "....kYyyok......", ".....kyok.......", ".....kyok.......", ".....kkkk.......", "....kkkkkk......", "....kYyyok......", "....kyyook......", "....kkkkkk......" },
  { "...kkkkkkkk.....", "..kBBbbbbcck....", "..kBbbkkbbck....", "..kkkkkkbbck....", "....kkbbbck.....", "....kBbbck......", "....kBbck.......", "....kkkkk.......", "....kkkkk.......", "....kBbck.......", "....kbbck.......", "....kkkkk......." },
  { "......kk........", ".....kBbk.......", ".....kBbk.......", "....kBbbck......", "....kBbbck......", "....kbbbck......", ".....kcck.......", "......kk........" },
  { "................", "..kkkk..........", ".kwwwwkkk.......", "kwwwwwwwgk......", "kwwwwwwggk.kk...", ".kgwwwggkkkwwk..", "..kkkkkk..kwgk..", "...........kk..." },
}
local s = Sprite(16 * #ART, 16, ColorMode.RGB)
s.layers[1].name = "tanda"
local img = Image(16 * #ART, 16, ColorMode.RGB)
for n, rows in ipairs(ART) do for y, row in ipairs(rows) do for x = 1, #row do
  local c = C[row:sub(x, x)]
  if c then img:drawPixel((n - 1) * 16 + x - 1, 15 - #rows + y, app.pixelColor.rgba(tonumber(c:sub(1, 2), 16), tonumber(c:sub(3, 4), 16), tonumber(c:sub(5, 6), 16), 255)) end
end end end
s:newCel(s.layers[1], 1, img, Point(0, 0))
s:saveAs(OUT)
print("made tanda")
