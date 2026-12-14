-- Cuts a figure out of a painted reference sheet and reduces it to the game's pixel size,
-- inside Aseprite. The sheet is only read. Used by fillya/ and gang/ build scripts.
-- A "cut" is {w, h, [y*w+x] = colour or nil}. Colours are {r, g, b}.

local R = {}
local pc = app.pixelColor

function R.open(path)
  local s = assert(app.open(path), "cannot open " .. path)
  local img = Image(s.width, s.height, ColorMode.RGB)
  img:drawSprite(s, 1)
  s:close()
  return img
end

-- Everything in the box that the pale backdrop cannot reach from the edge, biggest piece only.
function R.cut(img, x0, y0, w, h, keep_all)
  local px, out = {}, {}
  for y = 0, h - 1 do
    for x = 0, w - 1 do
      local c = img:getPixel(x0 + x, y0 + y)
      px[y * w + x] = { pc.rgbaR(c), pc.rgbaG(c), pc.rgbaB(c) }
    end
  end
  local function pale(i)
    local c = px[i]
    local hi, lo = math.max(c[1], c[2], c[3]), math.min(c[1], c[2], c[3])
    return lo > 158 and hi - lo < 40
  end
  local stack = {}
  local function try(x, y)
    local i = y * w + x
    if x >= 0 and y >= 0 and x < w and y < h and not out[i] and pale(i) then out[i] = true; stack[#stack + 1] = i end
  end
  for x = 0, w - 1 do try(x, 0); try(x, h - 1) end
  for y = 0, h - 1 do try(0, y); try(w - 1, y) end
  while #stack > 0 do
    local i = table.remove(stack)
    local x, y = i % w, i // w
    try(x - 1, y); try(x + 1, y); try(x, y - 1); try(x, y + 1)
  end
  local label, best, size = {}, nil, 0
  for i = 0, w * h - 1 do
    if not out[i] and not label[i] then
      local n, todo = 0, { i }
      label[i] = i
      while #todo > 0 do
        local j = table.remove(todo)
        local x, y = j % w, j // w
        n = n + 1
        for dy = -1, 1 do for dx = -1, 1 do
          local nx, ny = x + dx, y + dy
          local m = ny * w + nx
          if nx >= 0 and ny >= 0 and nx < w and ny < h and not out[m] and not label[m] then label[m] = i; todo[#todo + 1] = m end
        end end
      end
      if n > size then best, size = i, n end
    end
  end
  local a, b, c, d = w, h, -1, -1
  for i = 0, w * h - 1 do
    if label[i] == best or (keep_all and label[i]) then
      local x, y = i % w, i // w
      a, b, c, d = math.min(a, x), math.min(b, y), math.max(c, x), math.max(d, y)
    end
  end
  local cut = { w = c - a + 1, h = d - b + 1 }
  for y = b, d do for x = a, c do
    local i = y * w + x
    if label[i] == best or (keep_all and label[i]) then cut[(y - b) * cut.w + x - a] = px[i] end
  end end
  return cut
end

-- One palette for every frame, so colours cannot flicker between them.
function R.palette(cuts, count, fixed)
  local sample = {}
  for _, cut in ipairs(cuts) do
    for i = 0, cut.w * cut.h - 1, 3 do if cut[i] then sample[#sample + 1] = cut[i] end end
  end
  local mid = {}
  for k = 1, count do mid[k] = { table.unpack(sample[1 + (k - 1) * (#sample - 1) // (count - 1)]) } end
  for _ = 1, 10 do
    local sum = {}
    for k = 1, count do sum[k] = { 0, 0, 0, 0 } end
    for _, c in ipairs(sample) do
      local s = sum[R.nearest(mid, c)]
      s[1], s[2], s[3], s[4] = s[1] + c[1], s[2] + c[2], s[3] + c[3], s[4] + 1
    end
    for k = 1, count do local s = sum[k]; if s[4] > 0 then mid[k] = { s[1] / s[4], s[2] / s[4], s[3] / s[4] } end end
  end
  for _, c in ipairs(fixed or {}) do mid[#mid + 1] = c end
  return mid
end

function R.nearest(palette, c)
  local best, at = 1e9, 1
  for k, p in ipairs(palette) do
    local d = (p[1] - c[1]) ^ 2 + (p[2] - c[2]) ^ 2 + (p[3] - c[3]) ^ 2
    if d < best then best, at = d, k end
  end
  return at
end

function R.luma(c) return c[1] * 0.299 + c[2] * 0.587 + c[3] * 0.114 end

-- Each pixel takes the commonest palette colour of its block; light edges become ink.
function R.reduce(cut, scale, palette, ink)
  local w, h = math.floor(cut.w * scale + 0.5), math.floor(cut.h * scale + 0.5)
  local out = { w = w, h = h }
  for y = 0, h - 1 do
    for x = 0, w - 1 do
      local a, b = math.floor(x * cut.w / w), math.max(math.floor(x * cut.w / w) + 1, math.floor((x + 1) * cut.w / w + 0.5))
      local c, d = math.floor(y * cut.h / h), math.max(math.floor(y * cut.h / h) + 1, math.floor((y + 1) * cut.h / h + 0.5))
      local votes, solid, total = {}, 0, 0
      for j = c, math.min(d, cut.h) - 1 do
        for i = a, math.min(b, cut.w) - 1 do
          total = total + 1
          local p = cut[j * cut.w + i]
          if p then
            solid = solid + 1
            local k = R.nearest(palette, p)
            votes[k] = (votes[k] or 0) + (R.luma(palette[k]) < 60 and 1.25 or 1)
          end
        end
      end
      if solid >= total * 0.45 then
        local best, at = 0, nil
        for k = 1, #palette do if votes[k] and votes[k] > best then best, at = votes[k], k end end
        out[y * w + x] = palette[at]
      end
    end
  end
  if ink then
    local edge = {}
    for y = 0, h - 1 do for x = 0, w - 1 do
      local i = y * w + x
      if out[i] and R.luma(out[i]) > 62 and (x == 0 or y == 0 or x == w - 1 or y == h - 1
          or not out[i - 1] or not out[i + 1] or not out[i - w] or not out[i + w]) then edge[#edge + 1] = i end
    end end
    for _, i in ipairs(edge) do out[i] = ink end
  end
  return out
end

function R.colour(c) return pc.rgba(math.floor(c[1] + 0.5), math.floor(c[2] + 0.5), math.floor(c[3] + 0.5), 255) end

function R.hex(h) return { tonumber(h:sub(1, 2), 16), tonumber(h:sub(3, 4), 16), tonumber(h:sub(5, 6), 16) } end

return R
