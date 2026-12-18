-- The flag over the school yard, waving: 12 frames of 54 x 42, flying to the right from a
-- pole at x 0. Folds travel out from the pole and grow towards the free end.
-- Never overwrites an existing file.
--   Aseprite.exe -b --script-param dir=<this folder> --script build_bendera.lua

local DIR = app.params["dir"]
assert(DIR, "pass --script-param dir=<source folder>")
local OUT = app.fs.joinPath(DIR, "bendera_kibar.aseprite")
if app.fs.isFile(OUT) then print("kept bendera_kibar") return end

local W, H, COUNT, LONG, HALF = 54, 42, 12, 46, 14
local function hex(h) return app.pixelColor.rgba(tonumber(h:sub(1, 2), 16), tonumber(h:sub(3, 4), 16), tonumber(h:sub(5, 6), 16), 255) end
local INK = hex("3a2234")
local RED = { hex("ee5a56"), hex("d8383c"), hex("b42a36"), hex("8c2032") }
local WHITE = { hex("ffffff"), hex("f2f0ea"), hex("d4d0d8"), hex("a8a4b8") }

local s = Sprite(W, H, ColorMode.RGB)
s.layers[1].name = "bendera"
for f = 2, COUNT do s:newEmptyFrame(f) end
for f = 1, COUNT do
  local turn = (f - 1) / COUNT * 2 * math.pi
  local img = Image(W, H, ColorMode.RGB)
  local function px(x, y, c) if x >= 0 and y >= 0 and x < W and y < H then img:drawPixel(x, y, c) end end
  local x, last = 0.0, -1
  for i = 0, LONG * 2 do
    -- u runs along the cloth; where it turns away from us it takes less room on the screen.
    local u = i / (LONG * 2)
    local grow = math.min(1, u * 1.5)
    local phase = u * 8.4 - turn
    local rise = math.sin(phase) * 3.4 * grow + math.sin(phase * 0.5 + 0.8) * 0 + u * 3.5
    local slope = math.cos(phase) * grow
    x = x + 0.5 * (1 - 0.18 * math.abs(slope))
    local column = math.floor(x)
    if column ~= last then
      last = column
      local tone = slope < -0.55 and 1 or slope < 0.2 and 2 or slope < 0.72 and 3 or 4
      local top = math.floor(5 + rise + 0.5)
      -- The free edge flutters a beat later than the rest.
      for y = 0, HALF * 2 - 1 do
        local c = y < HALF and RED or WHITE
        local t = tone
        -- Folds slant: lower down they come a little later.
        local lower = math.cos(phase - y * 0.035) * grow
        t = lower < -0.55 and 1 or lower < 0.2 and 2 or lower < 0.72 and 3 or 4
        if t == 3 and lower < 0.3 and (column + y) % 2 == 0 then t = 2 elseif t == 4 and lower < 0.8 and (column + y) % 2 == 0 then t = 3 end
        px(column + 1, top + y, c[t])
      end
      px(column + 1, top - 1, INK); px(column + 1, top + HALF * 2, INK)
      if i >= LONG * 2 - 2 then for y = -1, HALF * 2 do px(column + 2, top + y, INK) end end
    end
  end
  -- The hem on the rope.
  for y = 4, 5 + HALF * 2 do px(0, y, y % 13 == 5 and hex("c8a850") or hex("e8e4dc")) end
  s:newCel(s.layers[1], f, img, Point(0, 0))
  s.frames[f].duration = 0.085
end
s:newTag(1, COUNT).name = "kibar"
s:saveAs(OUT)
print("made bendera_kibar")
