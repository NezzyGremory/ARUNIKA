-- Batik cloth for the market, painted a pixel at a time. Each motif keeps what makes it
-- recognisable at a few dots to a flower: Jlamprang the lattice of stars and rings, Buketan
-- the bouquets with their stems, Liong the gold dragon on black, Encim the small pastel
-- flowers of the peranakan kain, Semen the vines with birds and mountains, Jawa Hokokai the
-- garlands with butterflies. They are drawings in the manner of each, not copies of any cloth.
-- paint(K, x, y, w, h, name) fills the rectangle; "pagisore" is two motifs on either side of a
-- diagonal, the "morning and evening" cloth.
local M = {}

local function ink() return "2a2230" end

-- Jlamprang: a lattice of rings round a star, the cells alternating between red and blue.
local function jlamprang(K, x, y, w, h)
  local N = 10
  for j = 0, h - 1 do for i = 0, w - 1 do
    local cx, cy = (i // N), (j // N)
    local u, v = (i % N) - 4.5, (j % N) - 4.5
    local odd = (cx + cy) % 2 == 1
    local bg, ring, star, dot = "b8282c", "1c5a8c", "f4c84a", "fff4d8"
    if odd then bg, ring, star = "1c4a7c", "c8402c", "f4c84a" end
    local d = math.sqrt(u * u + v * v)
    local c = bg
    local diag = math.abs(math.abs(u) - math.abs(v))
    if d < 1.3 then c = star
    elseif d < 2.3 then c = dot
    elseif d < 3.4 then c = ring
    elseif diag < 0.8 and d < 6.5 then c = star
    elseif d > 5.4 and (math.abs(u) > 4 and math.abs(v) > 4) then c = dot end
    K.px(x + i, y + j, c)
  end end
end

-- Buketan: dark ground, bouquets of flowers on a stem with leaves, offset row by row.
local function buketan(K, x, y, w, h)
  for j = 0, h - 1 do for i = 0, w - 1 do K.px(x + i, y + j, "4a1c44") end end
  local flowers = { "f08a3c", "f4a0c0", "58a4e0", "f4d84a" }
  local n = 0
  for row = 0, h // 13 + 1 do
    for col = -1, w // 12 + 1 do
      n = n + 1
      local bx = col * 12 + (row % 2) * 6 + 5
      local by = row * 13 + 11
      for s = 0, 7 do K.px(x + bx, y + by - s, "4a9a4a") end
      for _, leaf in ipairs({ { -1, -3 }, { -2, -4 }, { 1, -5 }, { 2, -6 } }) do K.px(x + bx + leaf[1], y + by + leaf[2], "6ac05a") end
      for k, p in ipairs({ { 0, -9 }, { -3, -6 }, { 3, -6 } }) do
        local c = flowers[(n + k) % 4 + 1]
        K.px(x + bx + p[1], y + by + p[2], "fff4d8")
        for _, o in ipairs({ { -1, 0 }, { 1, 0 }, { 0, -1 }, { 0, 1 } }) do K.px(x + bx + p[1] + o[1], y + by + p[2] + o[2], c) end
      end
    end
  end
end

-- Liong: a golden dragon winding over black, with a red eye and scales, and white blossoms.
local function liong(K, x, y, w, h)
  for j = 0, h - 1 do for i = 0, w - 1 do K.px(x + i, y + j, "1c1420") end end
  local px, py
  for t = 0, 1, 0.01 do
    local cx = w / 2 + math.sin(t * math.pi * 3.2) * (w * 0.32)
    local cy = 2 + t * (h - 6)
    local r = 1.6 - t * 0.5
    for dy = -1, 1 do for dx = -1, 1 do
      if dx * dx + dy * dy <= r * r + 0.6 then K.px(x + cx + dx, y + cy + dy, (math.floor(t * 100) % 3 == 0) and "f4d86a" or "d8a032") end
    end end
    if math.floor(t * 100) % 6 == 0 then K.px(x + cx + 2, y + cy - 1, "c8302c"); K.px(x + cx - 2, y + cy + 1, "c8302c") end
    px, py = cx, cy
  end
  -- The head at the top, a flame, and a few blossoms between the coils.
  local hx, hy = w / 2 + math.sin(0) * 0, 2
  K.rect(x + hx - 2, y + hy - 1, 5, 3, "f4d86a"); K.px(x + hx - 1, y + hy, "c8302c"); K.px(x + hx + 2, y + hy - 2, "c8302c")
  for k = 0, 5 do
    local bx, by = 3 + (k * 7) % (w - 5), 6 + (k * 11) % (h - 9)
    K.px(x + bx, y + by, "fff4d8"); K.px(x + bx + 1, y + by, "e8789a"); K.px(x + bx, y + by + 1, "e8789a")
  end
end

-- Encim: a pastel ground packed with small flowers, with a deeper band along the foot.
local function encim(K, x, y, w, h)
  for j = 0, h - 1 do for i = 0, w - 1 do K.px(x + i, y + j, ((i + j) % 7 == 0) and "dfa4c0" or "ecbcd2") end end
  local colours = { "5ab8c8", "a07ad0", "fff0a8", "6aa8e0" }
  for row = 0, h // 7 do for col = 0, w // 7 do
    local bx, by = col * 7 + (row % 2) * 3 + 2, row * 7 + 3
    local c = colours[(row + col) % 4 + 1]
    for _, o in ipairs({ { 0, -1 }, { 0, 1 }, { -1, 0 }, { 1, 0 } }) do K.px(x + bx + o[1], y + by + o[2], c) end
    K.px(x + bx, y + by, "fff4d8")
    K.px(x + bx + 2, y + by + 2, "78b878"); K.px(x + bx - 2, y + by + 2, "78b878")
  end end
  for j = h - 5, h - 1 do for i = 0, w - 1 do K.px(x + i, y + j, ((i + j) % 4 < 2) and "8a5a9a" or "c88ab0") end end
end

-- Semen: warm ground, a vine that winds through, leaves, a small bird and a peak.
local function semen(K, x, y, w, h)
  for j = 0, h - 1 do for i = 0, w - 1 do K.px(x + i, y + j, ((i * 3 + j * 5) % 11 == 0) and "b87c40" or "c88c50") end end
  for k = 0, 1 do
    for t = 0, 1, 0.01 do
      local cx = w * (0.25 + 0.5 * k) + math.sin(t * math.pi * 4 + k) * (w * 0.2)
      local cy = t * (h - 1)
      K.px(x + cx, y + cy, "5a3420")
      if math.floor(t * 100) % 9 == 0 then
        K.px(x + cx + 1, y + cy - 1, "3a6a3a"); K.px(x + cx + 2, y + cy - 1, "3a6a3a"); K.px(x + cx + 2, y + cy, "5a9a4a")
        K.px(x + cx - 1, y + cy + 1, "3a6a3a"); K.px(x + cx - 2, y + cy + 1, "5a9a4a")
      end
    end
  end
  for k = 0, h // 12 do
    local bx, by = 3 + (k * 5) % (w - 6), 5 + k * 12
    K.px(x + bx, y + by, "2a1a14"); K.px(x + bx + 1, y + by - 1, "2a1a14"); K.px(x + bx + 2, y + by, "2a1a14"); K.px(x + bx + 1, y + by, "c8402c")
    local mx, my = (bx + 9) % (w - 5), by + 6
    K.px(x + mx + 2, y + my, "5a3420"); K.px(x + mx + 1, y + my + 1, "5a3420"); K.px(x + mx + 3, y + my + 1, "5a3420"); K.px(x + mx + 2, y + my + 1, "f4d86a")
  end
end

-- Jawa Hokokai: garlands of flowers running aslant, butterflies among them, on a pale ground
-- with a gold band at the foot.
local function hokokai(K, x, y, w, h)
  for j = 0, h - 1 do for i = 0, w - 1 do K.px(x + i, y + j, "f0e4c0") end end
  local colours = { "d8403c", "3c78b8", "e89a3c", "6aa850" }
  for g = -1, (w + h) // 9 do
    for t = 0, 1, 0.02 do
      local bx = g * 9 + t * h * 0.6
      local by = t * (h - 1)
      local k = math.floor(t * 50)
      local c = k % 4 == 0 and colours[(g + 2) % 4 + 1] or "6aa850"
      K.px(x + bx, y + by, c)
      if k % 8 == 0 then K.px(x + bx + 1, y + by, colours[(g + 1) % 4 + 1]); K.px(x + bx - 1, y + by, colours[(g + 1) % 4 + 1]); K.px(x + bx, y + by - 1, "fff4d8") end
    end
  end
  for k = 0, 3 do
    local bx, by = 4 + (k * 9) % (w - 8), 4 + (k * 13) % (h - 12)
    K.px(x + bx - 1, y + by, "e8789a"); K.px(x + bx + 1, y + by, "e8789a"); K.px(x + bx - 1, y + by + 1, "f4a0c0"); K.px(x + bx + 1, y + by + 1, "f4a0c0"); K.px(x + bx, y + by, "2a2230")
  end
  for j = h - 4, h - 1 do for i = 0, w - 1 do K.px(x + i, y + j, ((i // 2 + j) % 2 == 0) and "d8a032" or "8a5a2a") end end
end

local MOTIF = { jlamprang = jlamprang, buketan = buketan, liong = liong, encim = encim, semen = semen, hokokai = hokokai }
M.NAMES = { "jlamprang", "buketan", "liong", "encim", "semen", "hokokai" }

function M.paint(K0, x, y, w, h, name)
  -- Nothing strays over the edge of its cloth.
  local K = setmetatable({ px = function(i, j, c, amount)
    i, j = math.floor(i + 0.5), math.floor(j + 0.5)
    if i >= x and i < x + w and j >= y and j < y + h then K0.px(i, j, c, amount) end
  end }, { __index = K0 })
  if name == "pagisore" then
    -- Two cloths cut along the diagonal and sewn together: the lattice above, bouquets below.
    jlamprang(K, x, y, w, h)
    local half = setmetatable({ px = function(i, j, c, amount)
      if (j - y) * w > (i - x) * h then K.px(i, j, c, amount) end
    end }, { __index = K })
    buketan(half, x, y, w, h)
    for t = 0, w - 1 do K.px(x + t, y + t * h / w, "f4d86a") end
    return
  end
  MOTIF[name](K, x, y, w, h)
end

-- A cloth with its edge: lit on the left, shaded on the right, hems at top and foot.
function M.kain(K, x, y, w, h, name, hem)
  M.paint(K, x, y, w, h, name)
  for j = 0, h - 1 do K.px(x, y + j, "ffffff", 0.18); K.px(x + w - 1, y + j, "000000", 0.28) end
  if hem then for i = 0, w - 1 do K.px(x + i, y, "000000", 0.25); K.px(x + i, y + h - 1, "000000", 0.3) end end
end
return M
