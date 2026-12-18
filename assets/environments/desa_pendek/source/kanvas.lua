-- A picture held in memory, so light can be mixed over what is already painted before it is
-- handed to the sheet. Used by kafe.lua, banner_bully.lua and everything of UNIRU and GARKA.
-- A colour is "rrggbb", or "rrggbbaa" for glass.

local FONT = {
  A = "010101111101101", B = "110101110101110", C = "011100100100011", D = "110101101101110",
  E = "111100110100111", F = "111100110100100", G = "011100101101011", H = "101101111101101",
  I = "111010010010111", J = "001001001101010", K = "101101110101101", L = "100100100100111",
  M = "101111111101101", N = "110101101101101", O = "010101101101010", P = "110101110100100",
  R = "110101110101101", S = "011100010001110", T = "111010010010010", U = "101101101101111", V = "101101101101010", ["&"] = "010101010101011", Z = "111001010100111",
  ["0"] = "111101101101111", ["1"] = "010110010010111", ["2"] = "110001010100111", ["3"] = "110001010001110", [":"] = "000010000010000", [")"] = "010001001001010",
 
  W = "101101111111101", Y = "101101010010010", [" "] = "000000000000000",
}

return function(W, H)
  local K, grid = { W = W, H = H }, {}
  local function rgb(h) return { tonumber(h:sub(1, 2), 16), tonumber(h:sub(3, 4), 16), tonumber(h:sub(5, 6), 16), #h > 6 and tonumber(h:sub(7, 8), 16) or nil } end
  function K.get(x, y) return x >= 0 and y >= 0 and x < W and y < H and grid[y * W + x] or nil end
  -- amount: how much of c covers what is there, 1 when left out.
  function K.px(x, y, c, amount)
    x, y = math.floor(x + 0.5), math.floor(y + 0.5)
    if x < 0 or y < 0 or x >= W or y >= H then return end
    c = type(c) == "string" and rgb(c) or c
    local was = grid[y * W + x]
    if c[4] and was and not amount then amount = c[4] / 255 end
    if amount and was then
      local m = {}
      for i = 1, 3 do m[i] = math.floor(was[i] + (c[i] - was[i]) * amount + 0.5) end
      m[4] = was[4]
      grid[y * W + x] = m
    elseif not amount then grid[y * W + x] = c end
  end
  function K.rect(x, y, w, h, c, amount) c = rgb(c); for j = y, y + h - 1 do for i = x, x + w - 1 do K.px(i, j, c, amount) end end end
  function K.box(x, y, w, h, fill, ink) K.rect(x, y, w, h, ink); K.rect(x + 1, y + 1, w - 2, h - 2, fill) end
  function K.line(x0, y0, x1, y1, c, amount)
    c = rgb(c)
    local n = math.max(math.abs(x1 - x0), math.abs(y1 - y0), 1)
    for i = 0, n do K.px(x0 + (x1 - x0) * i / n, y0 + (y1 - y0) * i / n, c, amount) end
  end
  function K.oval(cx, cy, rx, ry, c, keep, amount)
    c = rgb(c)
    for y = math.floor(cy - ry), math.ceil(cy + ry) do for x = math.floor(cx - rx), math.ceil(cx + rx) do
      if ((x - cx) / rx) ^ 2 + ((y - cy) / ry) ^ 2 <= 1 and (not keep or keep(x, y)) then K.px(x, y, c, amount) end
    end end
  end
  function K.solid(cx, cy, rx, ry, c, ink) K.oval(cx, cy, rx + 1, ry + 1, ink); K.oval(cx, cy, rx, ry, c) end
  function K.thick(x0, y0, x1, y1, r, c)
    local n = math.max(math.abs(x1 - x0), math.abs(y1 - y0), 1)
    for k = 0, n do K.oval(x0 + (x1 - x0) * k / n, y0 + (y1 - y0) * k / n, r, r, c) end
  end
  -- Rows of text; every letter names a colour in `key`, anything else is left alone.
  function K.stamp(x, y, rows, key) for j, row in ipairs(rows) do for i = 1, #row do
    local c = key[row:sub(i, i)]
    if c then K.px(x + i - 1, y + j - 1, c) end
  end end end
  -- Checkered light: whole steps, as a painter lays them.
  function K.dither(x, y, w, h, c, amount, every)
    c = rgb(c)
    for j = y, y + h - 1 do for i = x, x + w - 1 do if (i + j * 2) % (every or 4) == 0 or (i + j) % 2 == 0 and not every then K.px(i, j, c, amount) end end end
  end
  -- Capitals three dots wide and five high; scale makes every dot larger.
  function K.word3(x, y, s, c, scale)
    scale = scale or 1
    for n = 1, #s do
      local glyph = assert(FONT[s:sub(n, n)], "no glyph for " .. s:sub(n, n))
      for i = 0, 14 do if glyph:sub(i + 1, i + 1) == "1" then K.rect(x + ((n - 1) * 4 + i % 3) * scale, y + i // 3 * scale, scale, scale, c) end end
    end
  end
  function K.flush(hex, put) for y = 0, H - 1 do for x = 0, W - 1 do
    local c = grid[y * W + x]
    if c then put(x, y, hex(string.format("%02x%02x%02x", c[1], c[2], c[3]), c[4])) end
  end end end
  return K
end
