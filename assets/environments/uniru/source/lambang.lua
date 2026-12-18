-- The mark of Universitas Arunika, and the ornament that goes with it: a pointed gateway
-- standing on an open book, with the rising sun in it ("arunika" is the light of dawn).
-- Drawn from its geometry, so it stays clean from 12 px to 60 px.

local M = {}

-- Half the width of a pointed arch at height up (0 foot, 1 tip), for a width of 1.
function M.lengkung(up, spring)
  spring = spring or 0.5
  if up < 0 or up > 1 then return -1 end
  if up <= spring then return 0.5 end
  return 0.5 * (1 - ((up - spring) / (1 - spring)) ^ 1.45)
end

-- How far in a pixel lies: 1 on the outline, 0 at the middle of the foot, nothing outside.
function M.dalam(dx, up, w, h, spring)
  if up < 0 then return nil end
  for s = 2, 40 do
    local k = s / 40
    if math.abs(dx) <= k * w * M.lengkung(up / (k * h), spring) then return k end
  end
end

-- Colours: gate, inner gate, sun, book.
M.WARNA = { "1f5c48", "6fae4a", "e0b23c", "1f5c48" }
M.PUTIH = { "f4f2e4", "cfe6b0", "f2cc5a", "f4f2e4" }

function M.lambang(K, cx, top, h, c)
  c = c or M.WARNA
  local w = math.floor(h * 0.78 / 2) * 2 + 1
  local gate = math.floor(h * 0.78)
  for y = 0, gate - 1 do for x = -(w // 2), w // 2 do
    local s = M.dalam(x, gate - 1 - y, w, gate, 0.42)
    if s then
      if h < 16 then if s > 0.74 then K.px(cx + x, top + y, c[1]) end
      elseif s > 0.80 then K.px(cx + x, top + y, c[1])
      elseif s > 0.48 and s <= 0.67 then K.px(cx + x, top + y, c[2]) end
    end
  end end
  -- The sun with its rays.
  local sy, r = top + gate * 0.62, h * 0.075
  K.oval(cx, sy, math.max(r, 0.9), math.max(r, 0.9), c[3])
  if h >= 22 then for a = 0, 7 do
    local far = r + 2
    K.px(cx + math.cos(a * math.pi / 4) * far, sy + math.sin(a * math.pi / 4) * far, c[3])
  end end
  -- The open book the gate stands on.
  local deep = math.max(2, math.floor(h * 0.16 + 0.5))
  for x = -(w // 2) - 1, w // 2 + 1 do
    -- Pages that rise from the spine, swell and fall a little at their edge.
    local lift = math.floor(math.sin(math.min(1, math.abs(x) / (w * 0.5 + 1)) * math.pi * 0.72) * deep * 0.55 + 0.5)
    for j = 0, deep // 2 do K.px(cx + x, top + h - 1 - lift - j, x == 0 and h >= 22 and c[3] or c[4]) end
  end
end

-- Gold lattice of eight-pointed stars, for a pixel counted from the middle.
function M.kisi(x, y, cell)
  cell = cell or 12
  local half = cell / 2
  local u, v = (x + half) % cell - half, (y + half) % cell - half
  local a, b = math.max(math.abs(u), math.abs(v)), math.abs(u) + math.abs(v)
  local star = math.min(a / (cell * 0.33), b / (cell * 0.46))
  if star > 0.86 and star < 1.18 then return 2 end
  if star >= 1.18 and (math.abs(u) < 0.6 or math.abs(v) < 0.6 or math.abs(math.abs(u) - math.abs(v)) < 0.6) then return 1 end
  if star < 0.3 then return 1 end
end

return M
