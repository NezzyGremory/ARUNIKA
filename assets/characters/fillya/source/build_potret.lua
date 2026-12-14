-- Fillya's dialogue portraits, 72 x 72, reduced from the expressions on her reference sheet.
-- "happy" has no drawing of its own there: it is the thin smile, opened and blushing.
-- Never overwrites fillya_potret.aseprite.
--   Aseprite.exe -b --script-param dir=<this folder> --script build_potret.lua

local DIR = app.params["dir"]
assert(DIR, "pass --script-param dir=<source folder>")
local OUT = app.fs.joinPath(DIR, "fillya_potret.aseprite")
if app.fs.isFile(OUT) then print("kept existing fillya_potret") return end
local R = dofile(app.fs.joinPath(DIR, "../../shared/from_reference.lua"))
local sheet = R.open(app.fs.joinPath(DIR, "../reference/fillya_reference.png"))

local SIZE = 72
-- mood, the top left corner of its box, width
local MOODS = {
  { "normal", 674, 38 }, { "grateful", 874, 38 }, { "angry", 1085, 38 }, { "relieved", 1298, 38 },
  { "scared", 676, 296 }, { "annoyed", 884, 296 }, { "confused", 1086, 296 }, { "surprised", 1294, 296 }, { "happy", 874, 38 },
}
local BOX = 183

local function whole(x0, y0)
  local cut = { w = BOX, h = BOX }
  local pc = app.pixelColor
  for y = 0, BOX - 1 do for x = 0, BOX - 1 do
    local c = sheet:getPixel(x0 + x, y0 + y)
    cut[y * BOX + x] = { pc.rgbaR(c), pc.rgbaG(c), pc.rgbaB(c) }
  end end
  return cut
end

local cuts = {}
for i, m in ipairs(MOODS) do cuts[i] = whole(m[2], m[3]) end
local palette = R.palette({ cuts[1], cuts[4], cuts[6], cuts[8] }, 36, { { 240, 176, 72 }, { 200, 60, 70 } })

-- The paper behind her becomes a dusk-coloured wall; white inside the figure stays.
local function backdrop(q, marks)
  local seen, todo = {}, {}
  local function try(x, y)
    local i = y * SIZE + x
    if x < 0 or y < 0 or x >= SIZE or y >= SIZE or seen[i] then return end
    local c = q[i]
    local lo, hi = math.min(c[1], c[2], c[3]), math.max(c[1], c[2], c[3])
    if lo < 205 or hi - lo > 26 then return end
    seen[i] = true
    todo[#todo + 1] = i
  end
  for k = 0, SIZE - 1 do try(k, 0); try(0, k); try(SIZE - 1, k) end
  while #todo > 0 do
    local i = table.remove(todo)
    local x, y = i % SIZE, i // SIZE
    try(x - 1, y); try(x + 1, y); try(x, y - 1); try(x, y + 1)
  end
  -- Paper showing through the loose hair, where the fill could not reach.
  for y = 0, 59 do for x = 0, SIZE - 1 do
    local i = y * SIZE + x
    local c = q[i]
    local lo, hi = math.min(c[1], c[2], c[3]), math.max(c[1], c[2], c[3])
    if lo > 120 and hi - lo < 24 and not (x > 27 and x < 58 and y > 24 and y < 49) then seen[i] = true end
  end end
  for i in pairs(seen) do
    local x, y = i % SIZE, i // SIZE
    local band = (y + (x + y) % 2 * 3) // 18
    q[i] = R.hex(({ "c9bfe0", "c9bfe0", "d8cbe2", "e6d4de", "efdcd8" })[math.min(band, 4) + 1])
  end
end

local s = Sprite(SIZE, SIZE, ColorMode.RGB)
s.layers[1].name = "potret"
for i, m in ipairs(MOODS) do
  if i > 1 then s:newEmptyFrame(i) end
  local q = R.reduce(cuts[i], SIZE / BOX, palette)
  backdrop(q)
  local function row(x, y, n, h) for k = x, x + n - 1 do q[y * SIZE + k] = R.hex(h) end end
  if m[1] == "grateful" then row(37, 46, 1, "8c4a58"); row(38, 47, 5, "8c4a58"); row(43, 46, 1, "8c4a58") end
  if m[1] == "happy" then
    row(37, 47, 8, "5a2438"); row(38, 48, 6, "fbf4f6"); row(38, 49, 6, "b84a5c"); row(39, 50, 4, "5a2438")
    for _, b in ipairs({ { 30, 45 }, { 46, 46 } }) do row(b[1], b[2], 4, "f0a8a0"); row(b[1] - 1, b[2] + 1, 4, "f0a8a0") end
  end
  local img = Image(SIZE, SIZE, ColorMode.RGB)
  for k = 0, SIZE * SIZE - 1 do img:drawPixel(k % SIZE, k // SIZE, R.colour(q[k])) end
  s:newCel(s.layers[1], i, img, Point(0, 0))
  s:newTag(i, i).name = m[1]
end
s:saveAs(OUT)
print("made fillya_potret")
