-- Assembles the layer PNGs from build_castle.py into layered .aseprite sources.
-- aseprite -b --script-param work=<dir> --script-param root=<asset dir> --script build_ase.lua
local work, root = app.params.work, app.params.root

for line in io.lines(work .. "/manifest.tsv") do
  local cat, name, w, h, n, ms, layers = line:match("([^\t]+)\t([^\t]+)\t(%d+)\t(%d+)\t(%d+)\t(%d+)\t([^\r\n]+)")
  local spr = Sprite(tonumber(w), tonumber(h), ColorMode.RGB)
  for i = 2, tonumber(n) do spr:newEmptyFrame(i) end
  for i = 1, tonumber(n) do spr.frames[i].duration = tonumber(ms) / 1000 end
  local first = true
  for lname in layers:gmatch("[^,]+") do
    local layer = first and spr.layers[1] or spr:newLayer()
    first = false
    layer.name = lname
    for i = 1, tonumber(n) do
      local img = Image{ fromFile = string.format("%s/%s/%s_%d.png", work, name, lname, i - 1) }
      spr:newCel(layer, i, img, Point(0, 0))
    end
  end
  spr:saveAs(root .. "/aseprite_sources/" .. name .. ".aseprite")
  spr:close()
end
