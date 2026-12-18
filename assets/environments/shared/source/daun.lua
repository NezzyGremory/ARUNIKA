-- Brushes for everything that grows: leaf masses with their own light, bark and grass.
local HIJAU = { "14252f", "1c3a38", "29553a", "3c7341", "5c9747", "8dbc50", "c4da6a" }
local KULIT = { "2a2028", "46313a", "664a42", "8a6850", "ab8a68" }
local M = { HIJAU = HIJAU, KULIT = KULIT }

return function(K, rnd)
  local D = { HIJAU = HIJAU, KULIT = KULIT }
  local function tone(set, t) return set[math.max(1, math.min(#set, math.floor(t + 0.5)))] end

  -- One spray of leaves: a lit fan over its own shade.
  local FAN = { { { -2, 1 }, { -1, 0 }, { 0, -1 }, { 1, 0 }, { 2, 1 } }, { { -2, 0 }, { -1, 0 }, { 0, 0 }, { 1, 1 } }, { { -1, 1 }, { 0, 0 }, { 1, 0 }, { 2, 0 } }, { { -1, 0 }, { 0, -1 }, { 1, 0 } } }
  function D.spray(x, y, t, set)
    set = set or HIJAU
    local fan = FAN[rnd(#FAN) + 1]
    for _, p in ipairs(fan) do K.px(x + p[1], y + p[2] + 1, tone(set, t - 1.6)) end
    for n, p in ipairs(fan) do K.px(x + p[1], y + p[2], tone(set, n <= #fan // 2 and t + 0.6 or t)) end
  end

  -- A rosette: leaves thrown out from one point, the upper ones catching the sun.
  function D.kipas(x, y, t, size, set)
    set = set or HIJAU
    for k = -1, size do K.px(x + k - 1, y + 2, tone(set, t - 1.9)); if k < size - 1 then K.px(x + k, y + 3, tone(set, t - 1.9)) end end
    local turn = rnd(60) / 100
    for n = 0, 7 do
      local a = math.pi * (0.92 + n / 7 * 1.22) + turn * 0.3 - 0.15
      local ux, uy = math.cos(a), math.sin(a) * 0.82
      local lit = -uy * 0.9 - ux * 0.45
      for s = 0, size do
        K.px(x + ux * s, y + uy * s + (s / size) ^ 2 * 1.4, tone(set, t + lit * 0.9 - (s == 0 and 1.2 or 0) + (s >= size - 1 and lit > 0.3 and 0.9 or 0)))
      end
    end
  end

  -- A mass of leaves: dark below and right, bright where the sun comes in from the upper left.
  function D.gumpal(cx, cy, rx, ry, lift, set)
    set, lift = set or HIJAU, (lift or 0) + 0.35
    for y = math.floor(-ry - 1), math.ceil(ry + 1) do for x = math.floor(-rx - 1), math.ceil(rx + 1) do
      local d = (x / rx) ^ 2 + (y / ry) ^ 2
      if d < 0.82 or (d < 1.12 and rnd(5) < 2) then
        local light = -(y / ry) * 0.75 - (x / rx) * 0.45
        K.px(cx + x, cy + y, tone(set, 2.4 + light * 1.1 + lift))
      end
    end end
    -- Rosettes from the bottom up, so each lies over the shade of the one above it.
    local tufts = {}
    for _ = 1, math.floor(rx * ry * 0.088) + 2 do
      local a, r = rnd(628) / 100, math.sqrt(rnd(1000) / 1000)
      tufts[#tufts + 1] = { math.cos(a) * r, math.sin(a) * r }
    end
    table.sort(tufts, function(a, b) return a[2] > b[2] end)
    for _, p in ipairs(tufts) do
      local light = -p[2] * 0.8 - p[1] * 0.5
      if light > -0.55 or rnd(3) == 0 then
        D.kipas(cx + p[1] * rx, cy + p[2] * ry, 3.3 + light * 1.5 + lift + (rnd(10) - 4) * 0.13, math.min(rx, ry) > 9 and 4 + rnd(2) or 3, set)
      end
    end
    for _ = 1, math.floor(rx * ry * 0.06) do
      local a, r = rnd(628) / 100, math.sqrt(rnd(1000) / 1000)
      local light = -math.sin(a) * r * 0.8 - math.cos(a) * r * 0.5
      if light > 0 then D.spray(cx + math.cos(a) * r * rx, cy + math.sin(a) * r * ry, 3.9 + light * 2 + lift, set) end
    end
  end

  -- Lobes of a crown, { x, y, rx, ry }: first the shade they stand in, then each in turn.
  function D.tajuk(lobes, set, lift)
    for _, l in ipairs(lobes) do D.gumpal(l[1] + 2, l[2] + l[4] * 0.3, l[3] * 0.96, l[4] * 0.9, -1.5 + (lift or 0), set) end
    for _, l in ipairs(lobes) do D.gumpal(l[1], l[2], l[3], l[4], (l[5] or 0) + (lift or 0), set) end
  end

  -- A limb from thick to thin, lit from the left, with furrows.
  function D.dahan(x0, y0, x1, y1, r0, r1, bend, set)
    set = set or KULIT
    local n = math.floor(math.max(math.abs(x1 - x0), math.abs(y1 - y0)) * 1.5) + 1
    for i = 0, n do
      local t = i / n
      local x, y, r = x0 + (x1 - x0) * t + math.sin(t * math.pi) * (bend or 0), y0 + (y1 - y0) * t, r0 + (r1 - r0) * t
      for k = -math.floor(r + 0.5), math.floor(r + 0.5) do
        local u = k / math.max(r, 0.7)
        local c = u < -0.55 and 5 or u < 0.05 and 4 or u < 0.6 and 3 or 2
        if (math.floor(x + k) * 5 + math.floor(y * 0.45)) % 7 == 0 then c = c - 1 end
        if math.abs(x1 - x0) > math.abs(y1 - y0) * 1.4 then K.px(x, y + k, set[c]) else K.px(x + k, y, set[c]) end
      end
    end
  end

  -- Roots spreading at the foot.
  function D.akar(cx, base, r, set)
    set = set or KULIT
    for _, side in ipairs({ -1, 1 }) do
      for j = 0, 9 do
        local out = r + (j / 9) ^ 2 * r * 0.9
        for k = 0, math.floor(out - r) + 1 do K.px(cx + side * (r - 1 + k), base - 9 + j, set[side < 0 and 4 or 2]) end
      end
    end
  end

  -- Blades of grass from one foot.
  function D.rumput(cx, base, n, tall, spread, set)
    set = set or HIJAU
    for i = 1, n do
      local lean = (rnd(200) / 100 - 1) * spread
      local high = tall * (0.5 + rnd(50) / 100)
      local from = cx + lean * 0.25
      for s = 0, math.floor(high) do
        local t = s / high
        K.px(from + lean * 0.75 * t * t, base - s + (t > 0.8 and math.abs(lean) > spread * 0.6 and 1 or 0), tone(set, 2.6 + t * 2.6 + i % 3 * 0.5))
      end
    end
  end

  -- Broad arching leaves: ferns, birds of paradise, dracaena.
  function D.lembar(cx, base, long, wide, angles, set)
    set = set or HIJAU
    for n, a in ipairs(angles) do
      local back = n <= #angles // 2
      for s = 0, math.floor(long * 1.6) do
        local t = s / (long * 1.6)
        local x, y = cx + math.sin(a) * long * t, base - math.cos(a) * long * t + t * t * math.abs(math.sin(a)) * long * 0.55
        local w = math.sin(math.min(1, t * 1.05) * math.pi) * wide
        for k = -math.floor(w + 0.5), math.floor(w + 0.5) do
          local c = (back and 2.4 or 3.6) + (k < 0 and 1.2 or 0) + t * 0.6
          if s % 4 == 0 and k ~= 0 then c = c - 0.9 end
          K.px(x + k * math.cos(a), y + k * math.sin(a) * 0.6 + math.abs(k) * 0.4, tone(set, c))
        end
        K.px(x, y, tone(set, back and 3 or 5.2))
      end
    end
  end

  function D.kembang(x, y, c, lit)
    K.px(x, y, c); K.px(x + 1, y, c); K.px(x, y + 1, c); K.px(x + 1, y + 1, c); K.px(x, y, lit or "fff3c4")
  end
  return D
end
