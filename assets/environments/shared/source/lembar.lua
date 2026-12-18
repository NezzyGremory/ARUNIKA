-- Puts finished paintings on one sheet: each gets its own layer and a slice of its name, so
-- it can be found and touched up in Aseprite. Never overwrites a file.
--   lembar(path, { { "name", K }, ... }, sheet width)

local function rgba(h, a)
  return app.pixelColor.rgba(tonumber(h:sub(1, 2), 16), tonumber(h:sub(3, 4), 16), tonumber(h:sub(5, 6), 16), a or 255)
end

return function(path, pieces, wide)
  assert(not app.fs.isFile(path), path .. " already exists")
  -- Tallest first, in rows, with a clear pixel between neighbours.
  local order = {}
  for i, piece in ipairs(pieces) do order[i] = { piece[1], piece[2], i } end
  table.sort(order, function(a, b) if a[2].H == b[2].H then return a[3] < b[3] end return a[2].H > b[2].H end)
  local x, y, row, places = 0, 0, 0, {}
  for _, piece in ipairs(order) do
    local K = piece[2]
    if x > 0 and x + K.W > wide then x, y, row = 0, y + row + 1, 0 end
    places[#places + 1] = { piece[1], K, x, y }
    x, row = x + K.W + 1, math.max(row, K.H)
  end
  local sheet = Sprite(wide, y + row, ColorMode.RGB)
  for n, place in ipairs(places) do
    local name, K = place[1], place[2]
    local layer = n == 1 and sheet.layers[1] or sheet:newLayer()
    layer.name = name
    local img = Image(K.W, K.H, ColorMode.RGB)
    K.flush(rgba, function(i, j, c) img:drawPixel(i, j, c) end)
    sheet:newCel(layer, 1, img, Point(place[3], place[4]))
    sheet:newSlice(Rectangle(place[3], place[4], K.W, K.H)).name = name
  end
  sheet:saveAs(path)
  print("made " .. app.fs.fileName(path) .. " " .. wide .. "x" .. (y + row))
end
