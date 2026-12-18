-- Poses a 48 x 64 figure whose upper body came from from_reference.lua: legs, stamps, limbs
-- and the tagged timeline. Faces right, feet on the bottom row, like Raka.
local F = { W = 48, H = 64 }
local R

function F.use(reference) R = reference end

function F.blank() return {} end
function F.get(g, x, y) return x >= 0 and x < F.W and y >= 0 and y < F.H and g[y * F.W + x] or nil end
function F.set(g, x, y, c) if x >= 0 and x < F.W and y >= 0 and y < F.H then g[y * F.W + x] = c end end

-- A reduced cut placed with its feet on the ground, then whatever `tidy` changes.
function F.place(cut, left)
  local g = F.blank()
  for y = 0, cut.h - 1 do for x = 0, cut.w - 1 do F.set(g, x + left, y + F.H - cut.h, cut[y * cut.w + x]) end end
  return g
end

-- Rows of text, one letter a pixel; "." leaves what is there, "_" clears.
function F.stamp(g, rows, x, y, colours)
  for j, row in ipairs(rows) do
    for i = 1, #row do
      local k = row:sub(i, i)
      if k == "_" then g[(y + j - 1) * F.W + x + i - 1] = nil
      elseif k ~= "." then F.set(g, x + i - 1, y + j - 1, assert(colours[k], "no colour " .. k)) end
    end
  end
end

-- Copies the part of `from` that `take(x, y)` picks, moved by dx, dy.
function F.copy(to, from, take, dx, dy)
  for y = 0, F.H - 1 do for x = 0, F.W - 1 do
    local c = from[y * F.W + x]
    if c and take(x, y) then F.set(to, x + (dx or 0), y + (dy or 0), c) end
  end end
end

function F.limb(g, x0, y0, x1, y1, r, c, ink)
  local n = math.max(math.abs(x1 - x0), math.abs(y1 - y0), 1)
  for pass = 1, 2 do
    local w = pass == 1 and r + 1 or r
    for i = 0, n do
      local x, y = math.floor(x0 + (x1 - x0) * i / n + 0.5), math.floor(y0 + (y1 - y0) * i / n + 0.5)
      for dy = -w, w do for dx = -w, w do
        if math.abs(dx) + math.abs(dy) <= w + (w > 1 and 1 or 0) then F.set(g, x + dx, y + dy, pass == 1 and ink or c) end
      end end
    end
  end
end

-- Loose trousers in mid-stride. phase 0..1; stride and lift in pixels.
-- style: {light, mid, dark, ink, shoe, sole, cx, hip, half}
function F.legs(g, phase, stride, lift, style)
  for k = 1, 0, -1 do -- far leg first
    local p = (phase + k * 0.5) * 2 * math.pi
    local up = math.max(0, -math.sin(p)) * lift
    local fx, fy = style.cx + math.cos(p) * stride, F.H - 4 - up
    local knee_y = (style.hip + fy) / 2
    local knee_x = (style.cx + fx) / 2 + 1 + up * 0.5
    local light, mid, dark = style.light, style.mid, style.dark
    if k == 1 then light, mid = style.mid, style.dark end
    local ax = math.floor(fx + 0.5)
    local sy = math.floor(fy + 0.5)
    local toe = style.toe or 6
    for y = sy - 1, sy + 3 do
      for x = ax - 4, ax + toe do
        local c = style.ink
        if y > sy - 1 and y < sy + 3 and x > ax - 4 and x < ax + toe then c = x > ax + toe - 3 and y > sy and style.sole or style.shoe end
        if not ((y == sy - 1 and x > ax + toe - 3) or (y == sy - 1 and x == ax - 4)) then F.set(g, x, y, c) end
      end
    end
    for y = style.hip, sy do
      local t = y < knee_y and (y - style.hip) / (knee_y - style.hip) or (y - knee_y) / math.max(1, fy - knee_y)
      local c = y < knee_y and style.cx + (knee_x - style.cx) * t or knee_x + (fx - knee_x) * t
      local half = style.half + (y > sy - 4 and 0.6 or 0)
      local a, b = math.floor(c - half + 0.5), math.floor(c + half + 0.5)
      for x = a - 1, b + 1 do
        local col = mid
        if x == a - 1 or x == b + 1 or y == sy then col = style.ink
        elseif x >= b - 1 then col = dark
        elseif x <= a + 2 and x > a then col = light end
        if (y * 5 + x * 3) % 17 == 0 and col == mid then col = dark end
        F.set(g, x, y, col)
      end
    end
  end
end

local function round(v) return math.floor(v + 0.5) end

-- A rounded limb from one point to another, r0 thick at the start and r1 at the end, lit
-- from above. c: {light, mid, dark}. Ink goes round all the given parts together, so a
-- joint shows no line across it. parts: { {x0, y0, x1, y1, r0, r1, c}, ... }
function F.tubes(g, parts, ink)
  for pass = 1, 2 do
    for _, p in ipairs(parts) do
      local x0, y0, x1, y1, r0, r1, c = table.unpack(p)
      local lx, ly = x1 - x0, y1 - y0
      local long = math.max(lx * lx + ly * ly, 0.01)
      local n = math.sqrt(long)
      for y = math.floor(math.min(y0, y1) - 5), math.ceil(math.max(y0, y1) + 5) do
        for x = math.floor(math.min(x0, x1) - 5), math.ceil(math.max(x0, x1) + 5) do
          local t = math.max(0, math.min(1, ((x - x0) * lx + (y - y0) * ly) / long))
          local dx, dy = x - x0 - lx * t, y - y0 - ly * t
          local d, r = math.sqrt(dx * dx + dy * dy), r0 + (r1 - r0) * t
          if pass == 1 then
            if d <= r + 1 then F.set(g, x, y, ink) end
          elseif d <= r then
            -- Which side of the limb this is: up and to the left is lit.
            local side = (dy * 1.0 + dx * 0.6) / math.max(r, 1)
            F.set(g, x, y, side < -0.45 and c[1] or (side > 0.5 and c[3] or c[2]))
          end
        end
      end
    end
  end
end

-- Where the middle joint of a two-part limb goes; bend 1 or -1 picks the side.
function F.joint(x0, y0, x1, y1, a, b, bend)
  local dx, dy = x1 - x0, y1 - y0
  local d = math.max(0.1, math.min(math.sqrt(dx * dx + dy * dy), a + b - 0.05))
  local along = (a * a - b * b + d * d) / (2 * d)
  local off = math.sqrt(math.max(0, a * a - along * along)) * bend
  local ux, uy = dx / d, dy / d
  return x0 + ux * along - uy * off, y0 + uy * along + ux * off
end

-- A foot's way round one stride: {phase, forward of the hip, lift, toe pointing down}.
-- The part on the ground moves back at an even pace, which is what keeps feet from sliding.
F.RUN = { { 0, 8, 0, 0 }, { 0.36, -9, 0, 0.25 }, { 0.48, -11, 6, 1 }, { 0.62, -7, 10, 1.1 }, { 0.78, 4, 8, 0.4 }, { 0.92, 10, 3, -0.2 }, { 1, 8, 0, 0 } }
F.WALK = { { 0, 7, 0, -0.1 }, { 0.6, -7, 0, 0.3 }, { 0.7, -6, 3, 0.6 }, { 0.84, 2, 3, 0.1 }, { 1, 7, 0, -0.1 } }
-- Pixels a whole stride covers on the ground.
F.RUN_STRIDE, F.WALK_STRIDE = 17 / 0.36, 14 / 0.6

local function along(way, phase)
  phase = phase % 1
  for i = 1, #way - 1 do
    local a, b = way[i], way[i + 1]
    if phase <= b[1] then
      local t = (phase - a[1]) / (b[1] - a[1])
      return a[2] + (b[2] - a[2]) * t, a[3] + (b[3] - a[3]) * t, a[4] + (b[4] - a[4]) * t
    end
  end
  return way[1][2], way[1][3], way[1][4]
end

-- One leg of a stride, hip to toe. style: light, mid, dark, ink, shoe, sole, thick
function F.stride_leg(g, way, phase, hx, hy, style, far)
  local x, lift, tip = along(way, phase)
  local fx, fy = hx + x, F.H - 4 - lift
  local leg = way == F.WALK and 7.7 or 8.2
  local kx, ky = F.joint(hx, hy, fx, fy, leg, leg, -1)
  local c = far and { style.mid, style.dark, style.dark } or { style.light, style.mid, style.dark }
  local toe_x, toe_y = fx + math.cos(tip) * 4, fy + 1 + math.sin(tip) * 4
  F.tubes(g, { { fx - 1, fy + 1, toe_x, toe_y, 1.2, 1.1, { style.sole, style.shoe, style.sole } } }, style.ink)
  local t = style.thick or 2.6
  F.tubes(g, { { hx, hy, kx, ky, t, t - 0.3, c }, { kx, ky, fx, fy - 1, t - 0.3, t - 0.4, c } }, style.ink)
end

-- Hands, seen from the side with the tip at the right: W glint, L light, M mid, D dark, k ink, rows from the
-- thumb down. "reach" is held out, open, thumb up; "clasp" closes round another's hand.
local HANDS = {
  reach = { rows = { "..LL.", ".LLLL", "LLLLk", "MMMM.", ".DDD." }, top = 2 },
  clasp = { rows = { ".LLL", "LLLL", "MMkM", ".DDD" }, top = 1 },
}

-- Draws a hand whose fingertips are at hx, hy, on the end of an arm pointing along ux, uy.
-- Only where nothing is drawn yet does the outline go, so the sleeve keeps its own.
function F.hand(g, hx, hy, ux, uy, skin, ink, kind)
  local hand = HANDS[kind]
  local width, sgn = #hand.rows[1], ux < 0 and -1 or 1
  local slope = math.abs(ux) > 0.2 and uy / math.abs(ux) or 0
  local cells = {}
  for j, row in ipairs(hand.rows) do
    for i = 1, width do
      local k = row:sub(i, i)
      if k ~= "." then
        local back = width - i
        local x = hx - sgn * back
        local y = hy + (j - 1 - hand.top) - math.floor(slope * back * sgn + 0.5)
        cells[#cells + 1] = { x, y, k == "k" and ink or (k == "W" and skin[1] or (k == "L" and skin[1] or (k == "M" and skin[2] or skin[3]))) }
      end
    end
  end
  local filled = {}
  for _, c in ipairs(cells) do filled[c[2] * F.W + c[1]] = true end
  for _, c in ipairs(cells) do
    for dy = -1, 1 do for dx = -1, 1 do
      local x, y = c[1] + dx, c[2] + dy
      if not filled[y * F.W + x] and not F.get(g, x, y) then F.set(g, x, y, ink) end
    end end
  end
  for _, c in ipairs(cells) do F.set(g, c[1], c[2], c[3]) end
end

-- A sleeved arm, shoulder to fingers. style: {light, mid, dark}, cuff, skin {light, mid, dark}.
-- grip: nil for the small closed hand of a swinging arm, or a HANDS kind for a drawn one.
function F.sleeve(g, sx, sy, hx, hy, style, ink, bend, upper, lower, grip)
  local ex, ey = F.joint(sx, sy, hx, hy, upper or 6, lower or 6.5, bend or 1)
  local d = math.max(1, math.sqrt((hx - ex) ^ 2 + (hy - ey) ^ 2))
  local ux, uy = (hx - ex) / d, (hy - ey) / d
  local wx, wy = hx - ux * 2.6, hy - uy * 2.6
  if grip then wx, wy = hx - ux * 3.4, hy - uy * 3.4 end
  F.tubes(g, {
    { wx, wy, hx, hy, 1.0, 1.1, style.skin },
    { sx, sy, ex, ey, 1.9, 1.6, style }, { ex, ey, wx - ux * 0.6, wy - uy * 0.6, 1.6, 1.4, style },
  }, ink)
  if style.cuff then F.tubes(g, { { wx - ux, wy - uy, wx - ux * 0.5, wy - uy * 0.5, 1.2, 1.2, { style.cuff, style.cuff, style.cuff } } }, ink) end
  if grip then F.hand(g, round(hx), round(hy), ux, uy, style.skin, ink, grip)
  else F.tubes(g, { { hx - ux * 0.6, hy - uy * 0.6, hx, hy, 1.0, 1.1, style.skin } }, style.skin[2]) end
end

-- Two people running hand in hand share these twelve frames: how high the clasped hands
-- are, and how far each is from the middle of whoever it belongs to.
F.HOLD = { y = { 41, 41, 42, 42, 42, 41, 41, 41, 42, 42, 42, 41 }, reach = 18 }

-- tags: { {name, seconds, {grid, ...}}, ... }
function F.save(out, layer, tags)
  local s = Sprite(F.W, F.H, ColorMode.RGB)
  s.layers[1].name = layer
  local n, ranges = 0, {}
  for _, tag in ipairs(tags) do
    local first = n + 1
    for _, g in ipairs(tag[3]) do
      n = n + 1
      if n > 1 then s:newEmptyFrame(n) end
      local img = Image(F.W, F.H, ColorMode.RGB)
      for i, c in pairs(g) do img:drawPixel(i % F.W, i // F.W, R.colour(c)) end
      s:newCel(s.layers[1], n, img, Point(0, 0))
      s.frames[n].duration = tag[2]
    end
    ranges[#ranges + 1] = { tag[1], first, n }
  end
  for _, r in ipairs(ranges) do s:newTag(r[2], r[3]).name = r[1] end
  s:saveAs(out)
  print("made " .. out .. " with " .. n .. " frames")
end

return F
