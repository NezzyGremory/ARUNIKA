-- Builds gunung.aseprite, the art of the path up to Mbah Surya's hut: cut out of the two
-- reference pictures beside this file and brought down to the game's pixel size, plus the
-- animals from hewan.lua. An existing file is never overwritten: move it away first.
--   Aseprite.exe -b --script-param dir=<this folder> --script build_gunung.lua
local DIR = app.params["dir"]
assert(DIR, "pass --script-param dir=<source folder>")
local ENV = DIR .. "/../.."
local canvas = dofile(ENV .. "/desa_pendek/source/kanvas.lua")
local lembar = dofile(ENV .. "/shared/source/lembar.lua")
local pc = app.pixelColor
local out = {}

local function load_rgb(file)
  local img = Image{ fromFile = DIR .. "/" .. file }
  assert(img, "cannot open " .. file)
  return img
end

-- A crop as a flat table of {r, g, b}; with key, the sheet's navy paper connected to the
-- crop's edge is left out.
local function crop(img, x0, y0, x1, y1, key)
  local w, h = x1 - x0, y1 - y0
  local p, gone = {}, {}
  for y = 0, h - 1 do for x = 0, w - 1 do
    local c = img:getPixel(x0 + x, y0 + y)
    p[y * w + x] = { pc.rgbaR(c), pc.rgbaG(c), pc.rgbaB(c) }
  end end
  if key then
    local function paper(i)
      local c = p[i]
      return (c[1] - 3) ^ 2 + (c[2] - 17) ^ 2 + (c[3] - 35) ^ 2 < 30 * 30
    end
    local stack = {}
    local function try(x, y)
      if x < 0 or y < 0 or x >= w or y >= h then return end
      local i = y * w + x
      if not gone[i] and paper(i) then gone[i] = true; stack[#stack + 1] = i end
    end
    for x = 0, w - 1 do try(x, 0); try(x, h - 1) end
    for y = 0, h - 1 do try(0, y); try(w - 1, y) end
    while #stack > 0 do
      local i = table.remove(stack)
      local x, y = i % w, i // w
      try(x + 1, y); try(x - 1, y); try(x, y + 1); try(x, y - 1)
    end
    -- Paper shut in between leaves and rails goes too, where it is exactly paper.
    for i = 0, w * h - 1 do
      local c = p[i]
      if (c[1] - 3) ^ 2 + (c[2] - 17) ^ 2 + (c[3] - 35) ^ 2 < 14 * 14 then gone[i] = true end
    end
  end
  return p, gone, w, h
end

-- Patches a keyed crop: scraps of the neighbours on the sheet go (anything that reaches the
-- crop's edge and is not the main drawing, and loose specks), and holes the keying punched
-- into the drawing are filled. With shut, everything enclosed is filled with that colour.
local function patch(p, gone, w, h, shut, whole)
  local function parts(want)
    local seen, found = {}, {}
    for s = 0, w * h - 1 do
      if not seen[s] and (gone[s] or false) == want then
        local cells, edge, stack = {}, false, { s }
        seen[s] = true
        while #stack > 0 do
          local i = table.remove(stack)
          cells[#cells + 1] = i
          local x, y = i % w, i // w
          if x == 0 or y == 0 or x == w - 1 or y == h - 1 then edge = true end
          local function try(nx, ny)
            if nx < 0 or ny < 0 or nx >= w or ny >= h then return end
            local k = ny * w + nx
            if not seen[k] and (gone[k] or false) == want then seen[k] = true; stack[#stack + 1] = k end
          end
          try(x + 1, y); try(x - 1, y); try(x, y + 1); try(x, y - 1)
        end
        found[#found + 1] = { cells = cells, edge = edge }
      end
    end
    return found
  end
  local solid, biggest = parts(false), 0
  for _, c in ipairs(solid) do biggest = math.max(biggest, #c.cells) end
  for _, c in ipairs(solid) do
    if #c.cells < 40 or (c.edge and #c.cells < biggest * .3) or (whole and #c.cells < biggest) then
      for _, i in ipairs(c.cells) do gone[i] = true end
    end
  end
  for _, c in ipairs(parts(true)) do
    if not c.edge then
      if #c.cells < 70 then
        for _, i in ipairs(c.cells) do
          gone[i] = nil
          local k = p[i]
          if k[1] + k[2] + k[3] < 110 then p[i] = { 22, 58, 30 } end
        end
      elseif shut then
        for _, i in ipairs(c.cells) do gone[i] = nil; p[i] = shut end
      end
    end
  end
end

-- erase: rectangles of the source that belong to a neighbour on the sheet.
local function cut(img, name, x0, y0, x1, y1, scale, key, erase, shut, whole)
  local p, gone, w, h = crop(img, x0, y0, x1, y1, key)
  for _, r in ipairs(erase or {}) do
    for y = math.max(y0, r[2]), math.min(y1, r[4]) - 1 do for x = math.max(x0, r[1]), math.min(x1, r[3]) - 1 do gone[(y - y0) * w + x - x0] = true end end
  end
  if key then patch(p, gone, w, h, shut, whole) end
  local W, H = math.floor(w * scale + 0.5), math.floor(h * scale + 0.5)
  -- Room round what bends in the wind, or its crown is cut off square as it leans.
  local pad = (name:find("^pohon") or name == "pisang") and 14 or 0
  local K = canvas(W + 2 * pad, H + pad)
  for j = 0, H - 1 do for i = 0, W - 1 do
    local ax, bx = math.floor(i * w / W), math.floor((i + 1) * w / W) - 1
    local ay, by = math.floor(j * h / H), math.floor((j + 1) * h / H) - 1
    local r, g, b, n, all = 0, 0, 0, 0, 0
    for y = ay, by do for x = ax, bx do
      all = all + 1
      local k = y * w + x
      if not gone[k] then local c = p[k]; r, g, b, n = r + c[1], g + c[2], b + c[3], n + 1 end
    end end
    if n * 2 >= all and n > 0 then
      -- The average softens; leaning towards the middle sample keeps the drawing crisp.
      local m = p[((ay + by) // 2) * w + (ax + bx) // 2]
      local mk = not gone[((ay + by) // 2) * w + (ax + bx) // 2]
      r, g, b = r / n, g / n, b / n
      if mk then r, g, b = (r + m[1]) / 2, (g + m[2]) / 2, (b + m[3]) / 2 end
      K.px(i + pad, j + pad, string.format("%02x%02x%02x", math.floor(r + 0.5), math.floor(g + 0.5), math.floor(b + 0.5)))
    end
  end end
  out[#out + 1] = { name, K }
end

local aset = load_rgb("referensi_aset.webp")
for _, s in ipairs({
  { "rumah", 8, 10, 562, 403, .42, { { 527, 90, 562, 330 } }, shut = { 34, 22, 20 }, whole = true }, { "pohon_besar", 758, 5, 1086, 406, .68, { { 758, 292, 826, 406 }, { 975, 302, 1086, 406 } } },
  { "pohon_a", 758, 5, 1086, 406, .56, { { 758, 292, 826, 406 }, { 975, 302, 1076, 406 } } }, { "pohon_b", 1087, 38, 1384, 411, .56, { { 1087, 302, 1166, 411 }, { 1284, 314, 1384, 411 } } }, { "pisang", 1379, 98, 1662, 411, .42, { { 1379, 300, 1442, 411 }, { 1562, 318, 1662, 411 } } },
  { "semak_putih", 980, 308, 1163, 405, .32 }, { "semak_kuning", 1289, 320, 1437, 409, .32 }, { "bunga_ungu", 1565, 320, 1664, 411, .3 },
  { "rumput_a", 795, 426, 886, 529, .42 }, { "rumput_b", 886, 426, 969, 529, .42 }, { "rumput_c", 970, 436, 1056, 529, .42 },
  { "rumput_d", 267, 553, 367, 661, .42 }, { "rumput_e", 754, 548, 836, 661, .42 }, { "rumput_f", 13, 676, 113, 784, .42 },
  { "bunga_putih", 1061, 428, 1166, 523, .3 }, { "bunga_putih2", 1175, 434, 1281, 523, .3 }, { "bunga_putih3", 1295, 440, 1392, 523, .3 },
  { "bunga_pink", 1407, 437, 1546, 547, .32 }, { "bunga_mawar", 1005, 648, 1122, 738, .32 },
  { "bunga_kuning", 929, 576, 1013, 661, .34 }, { "bunga_lila", 841, 553, 929, 661, .34 },
  { "lampu", 1565, 425, 1657, 715, .42 }, { "pagar", 1019, 541, 1333, 641, .34 },
  { "tembok", 1345, 565, 1567, 644, .34 }, { "batu", 633, 686, 859, 805, .34 }, { "papan", 897, 672, 979, 807, .34 },
  { "semak_bulat", 1131, 666, 1227, 738, .32 }, { "undakan", 1237, 664, 1419, 740, .34 },
  { "awan_a", 1308, 6, 1529, 88, .42 }, { "awan_b", 1546, 18, 1664, 74, .42 },
}) do cut(aset, s[1], s[2], s[3], s[4], s[5], s[6], true, s[7], s.shut, s.whole) end
cut(aset, "tanah", 16, 800, 1058, 916, .4, true)

local view = load_rgb("referensi_pemandangan.webp")
cut(view, "gunung", 448, 0, 1095, 590, .36, false)

dofile(DIR .. "/hewan.lua")(canvas, out)
lembar(DIR .. "/gunung.aseprite", out, 900)
