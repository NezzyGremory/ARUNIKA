-- Draws the normal map of an exported sheet, the way PixelCore authors normals: by form, not
-- from the colours. Each slice (or the whole sheet when there are none) is given a form by its
-- name: "round" swells from its silhouette like a stone or a crown of leaves, "plane" is a flat
-- face with a lit top edge (a path, a wall), "flat" faces the viewer. The swell is cut into a
-- few directions and two slopes, so the normals sit in the same pixel clusters as the art
-- instead of a smooth airbrushed bump. Nothing in the colours is read but the alpha.
--
-- Writes <sheet>_n.aseprite next to this run's source folder and <sheet>_n.png into exports.
-- Never overwrites the .aseprite.
--   Aseprite.exe -b --script-param exports=<folder> --script-param source=<folder>
--     --script-param sheet=<name> --script-param forms="pohon:round:10,batu:round:6,*:round:3"
--     --script normal_forms.lua
local P = app.params
local EXPORTS, SOURCE, SHEET = P["exports"], P["source"], P["sheet"]
assert(EXPORTS and SOURCE and SHEET, "pass exports, source and sheet")

local rules = {}
for rule in string.gmatch(P["forms"] or "*:round:4", "[^,]+") do
  local prefix, form, size = rule:match("([^:]+):([^:]+):?(%d*)")
  rules[#rules + 1] = { prefix, form, tonumber(size) or 4 }
end
local function form_of(name)
  for _, r in ipairs(rules) do
    if r[1] == "*" or name:sub(1, #r[1]) == r[1] then return r[2], r[3] end
  end
  return "round", 4
end

local image = Image { fromFile = EXPORTS .. "/" .. SHEET .. ".png" }
local W, H = image.width, image.height
local function solid(x, y)
  if x < 0 or y < 0 or x >= W or y >= H then return false end
  return app.pixelColor.rgbaA(image:getPixel(x, y)) > 40
end

-- The slices, from the exported json if there is one.
local slices = {}
local f = io.open(EXPORTS .. "/" .. SHEET .. ".json", "r")
if f then
  local text = f:read("a"); f:close()
  for name, x, y, w, h in text:gmatch('"name"%s*:%s*"([^"]+)".-"bounds"%s*:%s*{%s*"x"%s*:%s*(%d+)%s*,%s*"y"%s*:%s*(%d+)%s*,%s*"w"%s*:%s*(%d+)%s*,%s*"h"%s*:%s*(%d+)') do
    slices[#slices + 1] = { name, tonumber(x), tonumber(y), tonumber(w), tonumber(h) }
  end
end
if #slices == 0 then slices[1] = { SHEET, 0, 0, W, H } end

local out = Image(W, H, ColorMode.RGB)
out:clear(app.pixelColor.rgba(0, 0, 0, 0))
local function put(x, y, nx, ny)
  local nz = math.sqrt(math.max(0, 1 - nx * nx - ny * ny))
  out:drawPixel(x, y, app.pixelColor.rgba(math.floor((nx * .5 + .5) * 255 + .5), math.floor((ny * .5 + .5) * 255 + .5), math.floor((nz * .5 + .5) * 255 + .5), 255))
end

-- Cut a direction into eight and a slope into two steps.
local function quantise(nx, ny)
  local len = math.sqrt(nx * nx + ny * ny)
  if len < .18 then return 0, 0 end
  local a = math.atan(ny, nx)
  a = math.floor(a / (math.pi / 4) + .5) * (math.pi / 4)
  local slope = len < .5 and .42 or .78
  return math.cos(a) * slope, math.sin(a) * slope
end

for _, s in ipairs(slices) do
  local name, x0, y0, w, h = s[1], s[2], s[3], s[4], s[5]
  local form, size = form_of(name)
  -- distance from the edge of the silhouette, two-pass chamfer
  local d = {}
  local BIG = 1e6
  for y = 0, h - 1 do
    d[y] = {}
    for x = 0, w - 1 do d[y][x] = solid(x0 + x, y0 + y) and BIG or 0 end
  end
  local function at(x, y) if x < 0 or y < 0 or x >= w or y >= h then return 0 end return d[y][x] end
  for y = 0, h - 1 do for x = 0, w - 1 do
    if d[y][x] > 0 then
      d[y][x] = math.min(d[y][x], at(x - 1, y) + 1, at(x, y - 1) + 1, at(x - 1, y - 1) + 1.41, at(x + 1, y - 1) + 1.41)
    end
  end end
  for y = h - 1, 0, -1 do for x = w - 1, 0, -1 do
    if d[y][x] > 0 then
      d[y][x] = math.min(d[y][x], at(x + 1, y) + 1, at(x, y + 1) + 1, at(x + 1, y + 1) + 1.41, at(x - 1, y + 1) + 1.41)
    end
  end end
  local function height(x, y)
    local v = at(x, y)
    if v <= 0 then return 0 end
    local t = math.min(v, size) / size
    return math.sqrt(1 - (1 - t) * (1 - t))
  end
  for y = 0, h - 1 do for x = 0, w - 1 do
    if d[y][x] > 0 then
      local nx, ny = 0, 0
      if form == "round" then
        nx = (height(x - 1, y) - height(x + 1, y)) * 1.6
        -- image rows run down; the map's green points up
        ny = (height(x, y + 1) - height(x, y - 1)) * 1.6
        nx, ny = quantise(nx, ny)
      elseif form == "plane" then
        -- the top few rows of solid ground face up, the rest faces out
        local top = 0
        while top < 6 and at(x, y - top - 1) > 0 do top = top + 1 end
        if top < size then nx, ny = 0, .78 else nx, ny = 0, .18 end
      end
      put(x0 + x, y0 + y, nx, ny)
    end
  end end
end

local path = SOURCE .. "/" .. SHEET .. "_n.aseprite"
assert(not app.fs.isFile(path), path .. " exists; move it away first")
local sprite = Sprite(W, H, ColorMode.RGB)
sprite.cels[1].image = out
sprite:saveAs(path)
sprite:saveCopyAs(EXPORTS .. "/" .. SHEET .. "_n.png")
sprite:close()
print("NORMAL=OK " .. SHEET)
