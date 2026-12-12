-- Creates the first version of dust.aseprite. Refuses to overwrite hand edits.
local out = app.params["out"]
assert(not app.fs.isFile(out), "dust.aseprite already exists")
local s = Sprite(32, 12)
local light = app.pixelColor.rgba(214, 208, 196, 255)
local shade = app.pixelColor.rgba(154, 148, 142, 255)
-- Each frame: circles as {x, y, radius}. The cloud bursts, spreads and breaks up.
local frames = {
  { {13, 9, 2}, {18, 9, 2} },
  { {10, 8, 3}, {21, 8, 3}, {15, 9, 2} },
  { {7, 7, 3}, {24, 7, 3}, {12, 10, 1}, {19, 10, 1} },
  { {5, 6, 2}, {27, 6, 2}, {9, 9, 1}, {22, 9, 1} },
  { {3, 5, 1}, {29, 5, 1}, {8, 7, 0}, {24, 7, 0} },
}
for i = 2, #frames do s:newEmptyFrame(i) end
for i, circles in ipairs(frames) do
  local img = Image(32, 12)
  for _, c in ipairs(circles) do
    for y = -c[3], c[3] do
      for x = -c[3], c[3] do
        local px, py = c[1] + x, c[2] + y
        if x * x + y * y <= c[3] * c[3] + c[3] * 0.5 and px >= 0 and px < 32 and py >= 0 and py < 12 then
          img:drawPixel(px, py, y > 0 and shade or light)
        end
      end
    end
  end
  s:newCel(s.layers[1], i, img, Point(0, 0))
  s.frames[i].duration = 0.07
end
s:saveAs(out)
