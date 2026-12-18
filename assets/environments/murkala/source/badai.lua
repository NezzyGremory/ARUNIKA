-- The storm over the blessed water: a sky, a roof of cloud that tiles sideways, three bolts of
-- lightning and the crown a raindrop throws up off asphalt.
local canvas = dofile(ENV .. "/desa_pendek/source/kanvas.lua")
local BAYER = { 0, 8, 2, 10, 12, 4, 14, 6, 3, 11, 1, 9, 15, 7, 13, 5 }
local function dither(x, y) return BAYER[(y % 4) * 4 + x % 4 + 1] / 16 end

return function(rnd)
  local out = {}
  local function piece(name, w, h, paint) local K = canvas(w, h); paint(K); out[#out + 1] = { name, K } end

  -- Value noise that repeats every 512 pixels across.
  local grid = {}
  for i = 0, 64 * 40 do grid[i] = rnd(1000) / 1000 end
  local function noise(x, y, cell)
    local cols = 512 // cell
    local gx, gy = x / cell, y / cell
    local x0, y0 = math.floor(gx), math.floor(gy)
    local fx, fy = gx - x0, gy - y0
    fx, fy = fx * fx * (3 - 2 * fx), fy * fy * (3 - 2 * fy)
    local function at(i, j) return grid[((j + cell) % 40) * 64 + i % cols] end
    local a = at(x0, y0) + (at(x0 + 1, y0) - at(x0, y0)) * fx
    local b = at(x0, y0 + 1) + (at(x0 + 1, y0 + 1) - at(x0, y0 + 1)) * fx
    return a + (b - a) * fy
  end
  local function fbm(x, y) return noise(x, y * 1.8, 128) * 0.55 + noise(x, y * 1.8, 32) * 0.3 + noise(x, y * 1.6, 8) * 0.15 end

  piece("langit", 512, 240, function(K)
    local ramp = { "070912", "0b0e1b", "111627", "182034", "212c42", "2e3b50", "3e4d5d", "536266" }
    for y = 0, 239 do for x = 0, 511 do
      local v = math.min(1, y / 190) ^ 1.5 * 6.2 + (fbm(x, y) - 0.45) * 3.2
      local i = math.floor(v + dither(x, y)) + 1
      K.px(x, y, ramp[math.max(1, math.min(#ramp, i))])
    end end
  end)

  piece("awan", 512, 240, function(K)
    local ramp = { "080a12", "10131f", "1a1f2f", "272f42", "394356", "505b6c" }
    for y = 0, 175 do for x = 0, 511 do
      local n = fbm(x, y)
      local body = n + 0.62 - y / 150
      if body > 0.42 + dither(x, y) * 0.07 then
        -- Lit from below by the pale horizon: bright where the cloud thins downwards.
        local under = fbm(x, y + 9) + 0.62 - (y + 9) / 150
        local v = 1.2 + (n - 0.3) * 6 + (body > under and (body - under) * 22 or 0)
        local i = math.floor(v + dither(x, y)) + 1
        K.px(x, y, ramp[math.max(1, math.min(#ramp, i))])
      end
    end end
  end)

  for b = 0, 2 do
    piece("petir_" .. b, 96, 170, function(K)
      local function bolt(x, y, stop, width, depth)
        while y < stop do
          local nx, ny = x + rnd(21) - 10, y + 7 + rnd(12)
          nx = math.max(6, math.min(89, nx))
          if width > 1 then
            K.thick(x, y, nx, ny, width + 4, "8f8cff", 0.10)
            K.thick(x, y, nx, ny, width + 2, "b9b4ff", 0.22)
            K.thick(x, y, nx, ny, width, "e4e1ff", 0.9)
          else
            K.line(x, y, nx, ny, "b9b4ff", 0.85)
          end
          K.line(x, y, nx, ny, "ffffff")
          if depth > 0 and rnd(3) == 0 then bolt(nx, ny, math.min(stop, ny + 25 + rnd(50)), 0, depth - 1) end
          x, y = nx, ny
        end
      end
      bolt(30 + rnd(36), 0, 150 + rnd(18), 1.6, 2)
    end)
  end

  for f = 0, 4 do
    piece("cipratan_" .. f, 22, 14, function(K)
      local a = ({ 0.95, 0.9, 0.75, 0.5, 0.25 })[f + 1]
      local r = 2 + f * 2
      for t = 0, 60 do
        local q = t / 60 * 2 * math.pi
        K.px(11 + math.floor(math.cos(q) * r + 0.5), 10 + math.floor(math.sin(q) * r * 0.36 + 0.5), "c9dcf0", a * 0.8)
      end
      if f == 0 then K.rect(10, 5, 2, 6, "eef6ff", a) end
      if f >= 1 and f <= 3 then
        local h = ({ 7, 9, 6 })[f]
        for _, s in ipairs({ -1, 1 }) do
          K.line(11 + s * f, 9, 11 + s * (f * 2 + 1), 9 - h, "dbeaff", a)
          K.px(11 + s * (f * 2 + 2), 8 - h, "ffffff", a)
        end
        K.line(11, 9, 11, 10 - h, "eef6ff", a * 0.8)
        K.px(11, 8 - h, "ffffff", a)
      end
    end)
  end

  return out
end
