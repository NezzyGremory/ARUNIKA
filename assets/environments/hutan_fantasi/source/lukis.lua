-- A pixel-art drawing toolkit for the forest of the other world. Geometry is rasterized directly
-- onto the final pixel grid with hard edges; no upscaling, filtering, or alpha antialiasing.
-- Used by build_lukis.lua. Colours are {r, g, b} in 0..255.
local P = {}

P.SCALE = 1

-- ---------------------------------------------------------------------------------------------
-- random numbers and noise, repeatable
local seed = 1
function P.reseed(s) seed = s end
function P.rnd(n) seed = (seed * 1103515245 + 12345) % 2147483648; return (seed >> 8) % n end
function P.rand() seed = (seed * 1103515245 + 12345) % 2147483648; return ((seed >> 8) % 100000) / 100000 end
function P.range(a, b) return a + (b - a) * P.rand() end
function P.pick(t) return t[P.rnd(#t) + 1] end

local function hash2(ix, iy, s)
  local h = (ix * 374761393 + iy * 668265263 + s * 144665) % 2147483647
  h = (h ~ (h >> 13)) * 1274126177 % 2147483647
  return (h % 1000) / 1000
end
local function pnoise(x, y, wx, s)
  local ix, iy = math.floor(x), math.floor(y)
  local fx, fy = x - ix, y - iy
  fx, fy = fx * fx * (3 - 2 * fx), fy * fy * (3 - 2 * fy)
  local a, b = hash2(ix % wx, iy, s), hash2((ix + 1) % wx, iy, s)
  local c, d = hash2(ix % wx, iy + 1, s), hash2((ix + 1) % wx, iy + 1, s)
  return (a + (b - a) * fx) * (1 - fy) + (c + (d - c) * fx) * fy
end
-- wx is the period in cells of the first octave (so a strip can tile sideways)
function P.fbm(x, y, wx, s)
  return .55 * pnoise(x, y, wx, s) + .3 * pnoise(x * 2, y * 2, wx * 2, s + 1) + .15 * pnoise(x * 4, y * 4, wx * 4, s + 2)
end

-- ---------------------------------------------------------------------------------------------
-- colour
function P.hex(s) return { tonumber(s:sub(1, 2), 16), tonumber(s:sub(3, 4), 16), tonumber(s:sub(5, 6), 16) } end
function P.mix(a, b, t)
  t = math.max(0, math.min(1, t))
  return { a[1] + (b[1] - a[1]) * t, a[2] + (b[2] - a[2]) * t, a[3] + (b[3] - a[3]) * t }
end
-- a three stop gradient: dark at 0, middle at .5, light at 1
function P.ramp3(a, b, c, t)
  if t < .5 then return P.mix(a, b, t * 2) end
  return P.mix(b, c, t * 2 - 1)
end
function P.shade(c, k) return { c[1] * k, c[2] * k, c[3] * k } end
local function clamp(v, lo, hi) return v < lo and lo or (v > hi and hi or v) end
P.clamp = clamp

-- ---------------------------------------------------------------------------------------------
-- the picture: floats, premultiplied nowhere; "over" mixes a colour onto what is there
function P.canvas(W, H, wraps)
  local R, G, B, A = {}, {}, {}, {}
  for i = 1, W * H do R[i], G[i], B[i], A[i] = 0, 0, 0, 0 end
  local c = { W = W, H = H, ox = 0, oy = 0, cx0 = 0, cy0 = 0, cx1 = W, cy1 = H }
  -- Everything drawn afterwards is moved by (x, y) and cut to the w by h box there.
  function c.window(x, y, w, h) c.ox, c.oy, c.cx0, c.cy0, c.cx1, c.cy1 = x, y, x, y, x + w, y + h end
  function c.over(px, py, col, a)
    -- Snap every primitive to the game's pixel grid and keep the silhouette fully opaque.
    if a < 0.5 then return end
    local x, y = math.floor(px + 0.5) + c.ox, math.floor(py + 0.5) + c.oy
    if wraps then x = x % W end
    if x < c.cx0 or y < c.cy0 or x >= c.cx1 or y >= c.cy1 then return end
    local i = y * W + x + 1
    local a0 = A[i]
    local k = a0 * (1 - a)
    local na = a + k
    R[i] = (col[1] * a + R[i] * k) / na
    G[i] = (col[2] * a + G[i] * k) / na
    B[i] = (col[3] * a + B[i] * k) / na
    A[i] = na
  end
  function c.get(x, y) local i = y * W + x + 1; return R[i], G[i], B[i], A[i] end
  function c.alpha(x, y) return A[y * W + x + 1] end
  -- Write the picture into a new .aseprite at path, with named slices {name, x, y, w, h}.
  -- opts.step quantizes colour channels into deliberate pixel clusters; outline adds a one-pixel
  -- cool dark rim. The canvas is already at final size and is never resampled.
  function c.save(path, slices, opts)
    opts = opts or {}
    assert(not app.fs.isFile(path), path .. " exists; move it away first")
    local f = 1
    local OW, OH = math.floor(W * f + .5), math.floor(H * f + .5)
    local pr, pg, pb, pa = {}, {}, {}, {}
    for oy = 0, OH - 1 do
      for ox = 0, OW - 1 do
        local x0, x1, y0, y1 = ox / f, (ox + 1) / f, oy / f, (oy + 1) / f
        local sr, sg, sb, sa, sw = 0, 0, 0, 0, 0
        for y = math.floor(y0), math.min(H - 1, math.ceil(y1) - 1) do
          local wy = math.min(y + 1, y1) - math.max(y, y0)
          for x = math.floor(x0), math.min(W - 1, math.ceil(x1) - 1) do
            local wx = math.min(x + 1, x1) - math.max(x, x0)
            local i = y * W + x + 1
            local w = wx * wy
            local a = A[i]
            sr, sg, sb, sa, sw = sr + R[i] * a * w, sg + G[i] * a * w, sb + B[i] * a * w, sa + a * w, sw + w
          end
        end
        local i = oy * OW + ox + 1
        if sa > 0 and sw > 0 then pr[i], pg[i], pb[i], pa[i] = sr / sa, sg / sa, sb / sa, sa / sw else pr[i], pg[i], pb[i], pa[i] = 0, 0, 0, 0 end
      end
    end
    local step = opts.step or 1
    local solid = {}
    for i = 1, OW * OH do
      solid[i] = pa[i] > (opts.cut or .42)
      if solid[i] and step > 1 then
        pr[i], pg[i], pb[i] = math.floor(pr[i] / step + .5) * step, math.floor(pg[i] / step + .5) * step, math.floor(pb[i] / step + .5) * step
      end
    end
    local s = Sprite(OW, OH)
    local img = Image(OW, OH)
    local function put(x, y, r, g, b)
      img:drawPixel(x, y, app.pixelColor.rgba(math.floor(clamp(r, 0, 255) + .5), math.floor(clamp(g, 0, 255) + .5), math.floor(clamp(b, 0, 255) + .5), 255))
    end
    for y = 0, OH - 1 do
      for x = 0, OW - 1 do
        local i = y * OW + x + 1
        if solid[i] then
          put(x, y, pr[i], pg[i], pb[i])
        elseif opts.outline then
          -- the rim takes the colour of what it borders, darkened and cooled
          local best
          for _, d in ipairs({ { 1, 0 }, { -1, 0 }, { 0, 1 }, { 0, -1 } }) do
            local nx, ny = x + d[1], y + d[2]
            if wraps then nx = nx % OW end
            if nx >= 0 and nx < OW and ny >= 0 and ny < OH and solid[ny * OW + nx + 1] then
              local j = ny * OW + nx + 1
              local lum = pr[j] + pg[j] + pb[j]
              if not best or lum < best[4] then best = { pr[j], pg[j], pb[j], lum } end
            end
          end
          if best then put(x, y, best[1] * .3 + 5, best[2] * .3 + 4, best[3] * .34 + 14) end
        end
      end
    end
    s.cels[1].image = img
    s.cels[1].position = Point(0, 0)
    for _, sl in ipairs(slices or {}) do
      s:newSlice(Rectangle(math.floor(sl[2] * f + .5), math.floor(sl[3] * f + .5), math.floor(sl[4] * f + .5), math.floor(sl[5] * f + .5))).name = sl[1]
    end
    s:saveAs(path)
  end
  return c
end

-- ---------------------------------------------------------------------------------------------
-- A blade: a tapering stroke along a curve from the root (x0, y0) through (cx, cy) to the tip
-- (x1, y1), w wide at the root. It darkens toward the root, runs from the base colour through
-- the middle to the tip colour, is lighter along the side that faces the light (lit = 1 left,
-- -1 right) and has a faint rib.
function P.blade(c, x0, y0, cx, cy, x1, y1, w, cb, cm, ct, lit, rib)
  local len = math.sqrt((x1 - x0) ^ 2 + (y1 - y0) ^ 2)
  local N = clamp(math.floor(len / 5), 8, 28)
  local px_, py_ = {}, {}
  local minx, maxx, miny, maxy = 1e9, -1e9, 1e9, -1e9
  for i = 0, N do
    local t, u = i / N, 1 - i / N
    px_[i] = u * u * x0 + 2 * u * t * cx + t * t * x1
    py_[i] = u * u * y0 + 2 * u * t * cy + t * t * y1
    minx, maxx = math.min(minx, px_[i]), math.max(maxx, px_[i])
    miny, maxy = math.min(miny, py_[i]), math.max(maxy, py_[i])
  end
  local pad = w + 2
  local seg = {}
  for i = 0, N - 1 do
    local dx, dy = px_[i + 1] - px_[i], py_[i + 1] - py_[i]
    seg[i] = { px_[i], py_[i], dx, dy, dx * dx + dy * dy + 1e-9 }
  end
  lit = lit or 1
  for y = math.floor(miny - pad), math.ceil(maxy + pad) do
    for x = math.floor(minx - pad), math.ceil(maxx + pad) do
      local best, bt, bs = 1e18, 0, 0
      for i = 0, N - 1 do
        local s = seg[i]
        local tt = ((x - s[1]) * s[3] + (y - s[2]) * s[4]) / s[5]
        tt = tt < 0 and 0 or (tt > 1 and 1 or tt)
        local ex, ey = x - (s[1] + s[3] * tt), y - (s[2] + s[4] * tt)
        local d2 = ex * ex + ey * ey
        if d2 < best then best, bt, bs = d2, (i + tt) / N, s[3] * ey - s[4] * ex end
      end
      local wd = w * (1 - bt) ^ .72 * (.78 + .22 * math.min(1, bt * 5))
      local d = math.sqrt(best)
      if d < wd + 1 then
        local cov = clamp(wd - d + .5, 0, 1)
        local v = (bs > 0 and 1 or -1) * math.min(d / math.max(wd, .01), 1.1)
        local col = bt < .5 and P.mix(cb, cm, bt * 2 ^ .9) or P.mix(cm, ct, (bt - .5) * 2)
        local k = 1 + lit * -v * .26
        if rib and math.abs(v) < .16 then k = k * .9 end
        if bt < .22 then k = k * (.5 + bt / .22 * .5) end
        c.over(x, y, P.shade(col, k), cov)
      end
    end
  end
end

-- A leaf: base at (x, y), pointing at angle ang (radians, 0 to the right, -pi/2 up), len long
-- and wid wide, curling by curl (of its length) to one side. Pointed at both ends, shaded along
-- its length and across it, with a vein.
function P.leaf(c, x, y, ang, len, wid, cb, ct, lit, curl, vein)
  local ca, sa = math.cos(ang), math.sin(ang)
  local reach = len + wid + math.abs(curl or 0) * len
  curl = curl or 0
  lit = lit or 1
  for py = math.floor(y - reach), math.ceil(y + reach) do
    for px = math.floor(x - reach), math.ceil(x + reach) do
      local dx, dy = px - x, py - y
      local u = (dx * ca + dy * sa) / len
      if u > -.02 and u < 1.02 then
        local v = -dx * sa + dy * ca - curl * len * u * u
        local hw = wid * .5 * math.sin(math.pi * clamp(u, 0, 1) ^ .82) ^ .85
        local d = math.abs(v)
        if d < hw + 1 then
          local cov = clamp(hw - d + .5, 0, 1)
          local side = clamp(v / math.max(hw, .01), -1.1, 1.1)
          local col = P.mix(cb, ct, u ^ .9)
          local k = 1 + lit * -side * .24
          if vein and d < .7 and u > .08 and u < .92 then k = k * 1.14 end
          if u < .1 then k = k * (.6 + u * 4) end
          c.over(px, py, P.shade(col, k), cov)
        end
      end
    end
  end
end

-- A rounded body lit from the upper left: a stone, a pebble, a berry. Soft contact shadow below.
function P.sphere(c, cx, cy, rx, ry, cb, ct, shadow)
  if shadow then
    for y = math.floor(cy + ry * .2), math.ceil(cy + ry * 1.4) do
      for x = math.floor(cx - rx * 1.4), math.ceil(cx + rx * 1.4) do
        local nx, ny = (x - cx) / (rx * 1.25), (y - cy - ry * .55) / (ry * .7)
        local d = nx * nx + ny * ny
        if d < 1 then c.over(x, y, { 6, 8, 12 }, (1 - d) * (1 - d) * .5) end
      end
    end
  end
  for y = math.floor(cy - ry - 1), math.ceil(cy + ry + 1) do
    for x = math.floor(cx - rx - 1), math.ceil(cx + rx + 1) do
      local nx, ny = (x - cx) / rx, (y - cy) / ry
      local d = math.sqrt(nx * nx + ny * ny)
      if d < 1 + 1 / math.min(rx, ry) then
        local cov = clamp((1 - d) * math.min(rx, ry) + .5, 0, 1)
        local nz = math.sqrt(math.max(0, 1 - nx * nx - ny * ny))
        local l = clamp(-nx * .45 - ny * .6 + nz * .65, 0, 1)
        c.over(x, y, P.mix(cb, ct, l ^ 1.2), cov)
      end
    end
  end
end

-- A soft patch: colour col fading out from the middle, alpha at the centre.
function P.soft(c, cx, cy, rx, ry, col, alpha, hard)
  for y = math.floor(cy - ry), math.ceil(cy + ry) do
    for x = math.floor(cx - rx), math.ceil(cx + rx) do
      local nx, ny = (x - cx) / rx, (y - cy) / ry
      local d = nx * nx + ny * ny
      if d < 1 then c.over(x, y, col, alpha * (1 - d) ^ (hard or 1.5)) end
    end
  end
end


-- ---------------------------------------------------------------------------------------------
-- A trunk standing on (cx, base), h tall, wb wide (half) at the foot and wt at the top, leaning
-- by lean (of its height, at the top), flared into roots at the foot. Bark runs in vertical
-- ridges, is lit from the left and rounded, with moss on the lit side.
function P.trunk(c, cx, base, h, wb, wt, lean, flare, sd, bark, moss)
  local seedv = sd or 1
  local dark, mid, light = bark[1], bark[2], bark[3]
  for y = math.floor(base), math.floor(base - h), -1 do
    local t = (base - y) / h
    local grow = math.exp(-(base - y) / (wb * 1.6)) * (flare or 0)
    local hw = (wb + (wt - wb) * t ^ .8) * (1 + grow)
    local mid_x = cx + (lean or 0) * h * t * t + math.sin(t * 4.5 + seedv) * wb * .12
    for x = math.floor(mid_x - hw - 2), math.ceil(mid_x + hw + 2) do
      local u = (x - mid_x) / hw
      if math.abs(u) < 1 + 1 / hw then
        local cov = clamp((1 - math.abs(u)) * hw + .5, 0, 1)
        local nz = math.sqrt(math.max(0, 1 - u * u))
        local l = clamp(-u * .55 + nz * .5, 0, 1)
        local ridge = pnoise(x * .32 + math.sin(y * .02) * 3, y * .025, 4093, seedv + 3)
        local fine = pnoise(x * .9, y * .1, 4093, seedv + 5)
        local col = P.ramp3(dark, mid, light, .1 + l * .62 + (ridge - .5) * .5 + (fine - .5) * .12)
        if moss and u < .25 and P.fbm(x * .035, y * .03, 4093, seedv + 9) > .6 - (1 - t) * .08 then
          col = P.mix(col, P.ramp3(moss[1], moss[2], moss[3], l * .8 + (fine - .5) * .3), .55)
        end
        c.over(x, y, col, cov)
      end
    end
  end
end

-- A crown: ellipses {x, y, rx, ry} of leaves, each a heap of overlapping leaves with a dark
-- underside, lit from the upper left and from above. Leaves go on from dark to light, so the
-- light ones lie on top. tint nudges the lit leaves toward the aurora's cyan or violet.
function P.crown(c, lobes, leaf, tint, density)
  local dark, mid, light, spark = leaf[1], leaf[2], leaf[3], leaf[4]
  local size = leaf.size
  for _, lb in ipairs(lobes) do
    P.soft(c, lb[1], lb[2] + lb[4] * .22, lb[3] * 1.0, lb[4] * .85, dark, .95, .8)
    local n = math.floor(lb[3] * lb[4] * 3.1416 * (density or 1) / (size * size * .42))
    local list = {}
    for _ = 1, n do
      local a = P.rand() * math.pi * 2
      local r = math.sqrt(P.rand())
      local dx, dy = math.cos(a) * r, math.sin(a) * r
      local lt = clamp(.36 - dx * .26 - dy * .68 + r * .2 + (P.fbm((lb[1] + dx * lb[3]) * .03, (lb[2] + dy * lb[4]) * .03, 4093, 17) - .5) * .5, 0, 1)
      list[#list + 1] = { x = lb[1] + dx * lb[3], y = lb[2] + dy * lb[4], lt = lt, a = a }
    end
    table.sort(list, function(p, q) return p.lt < q.lt end)
    for _, l in ipairs(list) do
      local cb = P.ramp3(dark, mid, light, l.lt ^ 1.25 * .8)
      local ct = P.ramp3(mid, light, spark, l.lt ^ 1.1)
      if tint and l.lt > .55 then ct = P.mix(ct, tint, (l.lt - .55) * .5) end
      local sz = size * P.range(.8, 1.3)
      P.leaf(c, l.x, l.y, l.a + P.range(-1.1, 1.1) + math.pi * .15, sz, sz * .5, cb, ct, 1, P.range(-.2, .2), false)
    end
  end
end

-- A rock sitting on (cx, cy): a lumpy dome lit from the upper left, strata, cracks, moss on top.
function P.rock(c, cx, cy, rx, ry, sd, stone, moss)
  local function height(x, y)
    local nx, ny = (x - cx) / rx, (y - cy) / ry
    local ang = math.atan(ny, nx)
    local rmod = 1 + .1 * math.sin(3 * ang + sd) + .07 * math.sin(5 * ang + 2 * sd) + .04 * math.sin(9 * ang + sd)
    local d = math.sqrt(nx * nx + ny * ny) / rmod
    if ny > .55 then d = d + (ny - .55) * 2 end
    return d, nx, ny
  end
  P.soft(c, cx, cy + ry * .62, rx * 1.25, ry * .32, { 4, 6, 12 }, .6, 1)
  for y = math.floor(cy - ry * 1.2), math.ceil(cy + ry * .7) do
    for x = math.floor(cx - rx * 1.3), math.ceil(cx + rx * 1.3) do
      local d, nx, ny = height(x, y)
      if d < 1 + 1.5 / math.min(rx, ry) then
        local cov = clamp((1 - d) * math.min(rx, ry) * .8 + .5, 0, 1)
        local nzz = math.sqrt(math.max(0, 1 - d * d))
        local e = 2
        local g0 = P.fbm(x * .06, y * .06, 4093, sd + 2)
        local gx = (P.fbm((x + e) * .06, y * .06, 4093, sd + 2) - g0) * 6
        local gy = (P.fbm(x * .06, (y + e) * .06, 4093, sd + 2) - g0) * 6
        local Nx, Ny, Nz = nx * .85 - gx, ny * .85 - gy, nzz + .15
        local len = math.sqrt(Nx * Nx + Ny * Ny + Nz * Nz)
        local l = clamp(.12 + (-.5 * Nx - .62 * Ny + .6 * Nz) / len * .95, 0, 1)
        -- flat facets: the light steps rather than slides
        l = (math.floor(l * 5 + .5) / 5) * .55 + l * .45
        local strata = math.sin(y * .22 + P.fbm(x * .03, y * .03, 4093, sd) * 6) * .05
        local col = P.ramp3(stone[1], stone[2], stone[3], clamp(l + strata, 0, 1))
        if moss then
          local m = P.fbm(x * .05, y * .06, 4093, sd + 7) + (-ny) * .3 - .2
          if m > .5 then col = P.mix(col, P.ramp3(moss[1], moss[2], moss[3], l + (m - .5)), clamp((m - .5) / .08, 0, 1) * .9) end
        end
        c.over(x, y, col, cov)
      end
    end
  end
end

return P
