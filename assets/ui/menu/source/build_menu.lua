-- Draws the art of the main menu after referensi_menu.webp beside it: a dusk valley seen from
-- under a big tree. One .aseprite per layer or piece; layers are 458 x 240 with 16 pixels of
-- margin at each side for the parallax. An existing .aseprite is never overwritten.
--   Aseprite.exe -b --script-param dir=<this folder> --script build_menu.lua
local DIR = app.params["dir"]
assert(DIR, "pass --script-param dir=<source folder>")
local canvas = dofile(DIR .. "/../../../environments/desa_pendek/source/kanvas.lua")
local W, H, O = 458, 240, 16
local seed = 11
local function rnd(n) seed = (seed * 1103515245 + 12345) % 2147483648; return (seed >> 8) % n end
local function pick(t) return t[rnd(#t) + 1] end
local function save(name, K)
  local path = DIR .. "/" .. name .. ".aseprite"
  assert(not app.fs.isFile(path), path .. " exists; move it away first")
  local s = Sprite(K.W, K.H)
  local img = Image(K.W, K.H)
  for y = 0, K.H - 1 do for x = 0, K.W - 1 do
    local c = K.get(x, y)
    if c then img:drawPixel(x, y, app.pixelColor.rgba(math.floor(c[1]), math.floor(c[2]), math.floor(c[3]), 255)) end
  end end
  s.cels[1].image = img
  s.cels[1].position = Point(0, 0)
  s:saveAs(path)
  s:close()
end
local function mix(a, b, t)
  local out = {}
  for i = 1, 3 do
    local x, y = tonumber(a:sub(i * 2 - 1, i * 2), 16), tonumber(b:sub(i * 2 - 1, i * 2), 16)
    out[i] = math.floor(x + (y - x) * t + .5)
  end
  return string.format("%02x%02x%02x", out[1], out[2], out[3])
end
local bayer = { { 0, 8, 2, 10 }, { 12, 4, 14, 6 }, { 3, 11, 1, 9 }, { 15, 7, 13, 5 } }
local function ramp(stops, t, x, y)
  t = math.max(0, math.min(.9999, t)) * (#stops - 1)
  local i = math.floor(t)
  if t - i > (bayer[y % 4 + 1][x % 4 + 1] + .5) / 16 then i = i + 1 end
  return stops[i + 1]
end
local function smooth(stops, n)
  local out = {}
  for i = 1, #stops - 1 do for k = 0, n - 1 do out[#out + 1] = mix(stops[i], stops[i + 1], k / n) end end
  out[#out + 1] = stops[#stops]
  return out
end

-- sky
do
  local K = canvas(W, H)
  local sky = smooth({ "6d65a8", "7b6db0", "8f79b5", "a986b6", "c992ad", "e59fa0", "f3b192", "f9c495" }, 5)
  for y = 0, H - 1 do for x = 0, W - 1 do
    local d = math.sqrt(((x - 232) / 1.9) ^ 2 + (y - 138) ^ 2)
    K.px(x, y, ramp(sky, y / 190 + math.max(0, 1 - d / 120) * .34, x, y))
  end end
  for _, c in ipairs({ { 300, 76, 70, "c48fb0" }, { 130, 108, 60, "f2a99a" }, { 210, 116, 48, "fbbd98" }, { 330, 98, 52, "eca2a4" }, { 90, 92, 40, "c48fb0" }, { 290, 50, 40, "9d80b6" } }) do
    for row = 0, 4 do
      local half = math.floor(c[3] * math.sin((row + 1) / 6 * 3.14))
      local off = rnd(20) - 10
      K.rect(c[1] - half + off, c[2] + row, half * 2, 1, c[4], .55)
    end
  end
  save("langit", K)
end

-- clouds, 512 wide so they can go round; each puff is shaded as a ball lit from the sunset
do
  local K = canvas(512, 150)
  local tones = { "7d69a6", "8f75ad", "a783b3", "c592b4", "dfa0b0", "efb0ac", "f9c3ae", "fdd8bd", "ffebcf" }
  local function bank(cx, cy, s, n, floor_at)
    -- big quiet masses first, then lobes along their edges; light follows the whole mass
    -- and each lobe only bends it a little, so it reads as one cloud
    local puffs = {}
    for k = 1, n do
      local a = rnd(628) / 100
      local d = math.sqrt(rnd(1000) / 1000) * s * .72
      puffs[k] = { cx + math.cos(a) * d * 1.3, cy + math.sin(a) * d * .62, s * .24 + rnd(math.floor(s * .2)) }
    end
    for _ = 1, n * 5 do
      local p = puffs[rnd(n) + 1]
      local a = -rnd(400) / 100 + .43
      puffs[#puffs + 1] = { p[1] + math.cos(a) * p[3] * .92, p[2] + math.sin(a) * p[3] * .92, 2 + rnd(math.max(2, math.floor(p[3] * .38))) }
    end
    local best = {}
    for _, p in ipairs(puffs) do
      local r = p[3]
      for y = math.floor(p[2] - r), math.min(floor_at, math.ceil(p[2] + r)) do
        for x = math.floor(p[1] - r), math.ceil(p[1] + r) do
          local dx, dy = x - p[1], y - p[2]
          local q = r * r - dx * dx - dy * dy
          if q > 0 and y >= 0 then
            local z = math.sqrt(q) + r * .5
            local key = y * 4096 + x
            if not best[key] or best[key][1] < z then best[key] = { z, dx / r, dy / r, math.sqrt(q) / r, x, y } end
          end
        end
      end
    end
    for _, b in pairs(best) do
      local gx, gy = (b[5] - cx) / (s * 1.3), (b[6] - cy) / s
      local lobe = -b[2] * .5 - b[3] * .32 + b[4] * .2
      local v = .56 - gx * .22 - gy * .3 + lobe * .3 - math.max(0, gy - .25) * .55
      K.px(b[5] % 512, b[6], ramp(tones, v, b[5], b[6]))
    end
  end
  bank(428, 84, 58, 16, 138); bank(468, 48, 38, 10, 100); bank(376, 122, 30, 8, 142)
  -- thin streaks trailing off the big one
  for _, c in ipairs({ { 300, 104, 74 }, { 330, 116, 60 }, { 270, 90, 40 }, { 58, 121, 46 }, { 150, 112, 34 } }) do
    for row = 0, 3 do
      local half = math.floor(c[3] * (1 - math.abs(row - 1.5) / 2.6))
      for x = -half, half do
        if math.abs(x) < half - rnd(10) then K.px((c[1] + x + row * 7) % 512, c[2] + row, row < 2 and "eaa6ae" or "f7bca8") end
      end
    end
  end
  save("awan", K)
end

-- far mountains, the big one on the right
local function ridge(name, top_at, base, light, dark, haze, fade)
  local K = canvas(W, H)
  for x = 0, W - 1 do
    local top = math.floor(top_at(x - O) + 1.5 * math.sin(x * .7) + rnd(2))
    for y = math.max(0, top), base do
      local d = y - top
      local rib = math.sin((x + d * .9) * .11 + 2 * math.sin(x * .023)) + .6 * math.sin((x - d * 1.2) * .19 + 1.7)
      local c = mix(dark, light, math.max(0, math.min(1, math.floor((rib * .28 + .5 - d * .004) * 5) / 5)))
      local facing = (top_at(x - O + 2) - top_at(x - O - 2)) * (x - O < 232 and 1 or -1)
      if d < 3 and facing > .3 then c = mix(c, "f0b0b4", (3 - d) * .22) elseif d == 0 then c = mix(c, light, .6) end
      local t = (y - (base - fade)) / fade
      if t > 0 then c = mix(c, haze, math.min(.9, t)) end
      K.px(x, y, c)
    end
  end
  save(name, K)
end
local function peak(x, cx, cy, l, r) return cy + (x < cx and (cx - x) * l or (x - cx) * r) end
ridge("gunung_jauh", function(x)
  return math.min(peak(x, 358, 104, .42, .55), peak(x, 182, 118, .3, .34), peak(x, 108, 125, .28, .3), peak(x, 20, 132, .2, .25), 168) end,
  196, "8f7ebb", "7566a6", "b09ac6", 55)
ridge("gunung_tengah", function(x)
  return math.min(peak(x, 310, 150, .42, .34), peak(x, 205, 156, .28, .4), peak(x, 440, 116, .36, .2), peak(x, 60, 150, .2, .3), 186) end,
  214, "6d6ca0", "55578c", "9b8ab9", 44)

-- woods: rounded crowns over a ridge line
local function crowns(K, top_at, base, tones, rim, size)
  for x = 0, W - 1 do
    local top = math.floor(top_at(x - O)) + size
    for y = top, base do K.px(x, y, mix(tones[2], tones[1], math.min(1, (y - top) / 40))) end
  end
  -- texture inside the wood: short strokes of light, and dark between
  for _ = 1, 1500 do
    local x = rnd(W)
    local top = math.floor(top_at(x - O)) + size
    if top < base then
      local y = top + rnd(base - top)
      local c = rnd(3) == 0 and tones[3] or tones[1]
      K.rect(x, y, 2 + rnd(3), 1, c, .7); K.px(x + 1, y - 1, c, .6)
    end
  end
  -- the trees standing along its top
  local x = -6
  while x < W + 6 do
    local y = math.floor(top_at(x - O))
    if y < base then
      if rnd(3) == 0 then
        local h = size * 3 + rnd(size * 2)
        for i = 0, h do
          local half = math.floor(i / h * h * .3 * (.55 + .45 * ((i % 4) / 3)))
          K.rect(x - half, y + size + 2 - h + i, half * 2 + 1, 1, tones[2])
          if half > 0 then K.px(x + half, y + size + 2 - h + i, rim) end
        end
      else
        local r = size + rnd(size)
        K.oval(x, y + r * .7, r, r * .9, tones[2]); K.oval(x + r * .3, y + r * .3, r * .45, r * .3, tones[3])
      end
    end
    x = x + size - 1 + rnd(size)
  end
end
local function pine(K, x, base, h, dark, lit)
  for i = 0, h do
    local half = math.floor(i / h * h * .3 * (.55 + .45 * ((i % 5) / 4)))
    K.rect(x - half, base - h + i, half * 2 + 1, 1, dark)
    if half > 1 then K.px(x - half, base - h + i, lit) end
  end
end
do
  local K = canvas(W, H)
  local function top(x)
    return math.min(peak(x, 80, 148, .12, .3), peak(x, 290, 176, .25, .12), peak(x, 450, 118, .55, .2), 186) end
  crowns(K, top, H - 1, { "3c4670", "4a5680", "5f6b94" }, "8a86ad", 4)
  pine(K, 80 + O, 190, 46, "3c4670", "6b74a0")
  save("hutan_jauh", K)
end
do
  local K = canvas(W, H)
  local function top(x) return math.min(peak(x, 130, 186, .1, .2), 206 + 3 * math.sin(x * .05)) end
  crowns(K, function(x) return x < 300 and top(x) or 400 end, H - 1, { "2c3a55", "374a63", "4d6074" }, "7f8aa0", 5)
  -- rice terraces: flooded steps holding the sky, mud bunds, seedlings in rows
  local M = canvas(W, H)
  local function edge(k, x) return 192 + k * (5 + k * .55) + 4 * math.sin(x * .021 + k * 1.3) + 2 * math.sin(x * .063 + k) end
  for x = 268 + O, W - 1 do
    local u = x - O - 268
    local start = math.floor(202 - math.min(15, u * .13))
    for y = start, H - 1 do
      local k = 0
      while edge(k + 1, x) <= y do k = k + 1 end
      local into = y - math.floor(edge(k, x))
      local c
      if into == 0 then c = "b9b47e"
      elseif into == 1 then c = "5d6a3f"
      elseif into == 2 then c = "2f3d30"
      else
        local ripple = math.sin(y * 1.9 + math.sin(x * .09 + k) * 1.4)
        c = ramp({ "6f6f9c", "8a7fa8", "a98eae", "cda0ac", "e9b4a6" }, .42 + ripple * .25 - k * .045 + math.sin(x * .013 + k * 2) * .2, x, y)
        if (x + k * 3) % (4 + k // 2) == 0 and into % 3 == 0 then c = "6f9a48"
        elseif (x + k * 3) % (4 + k // 2) == 0 and into % 3 == 1 then c = "3f6a35"
        else M.px(x, y, "ffffff") end
      end
      K.px(x, y, c)
    end
  end
  save("air", M)
  local hx, hy = 396 + O, 188
  for _, t in ipairs({ { 418, 193, 9 }, { 429, 188, 11 }, { 374, 194, 7 }, { 363, 197, 5 } }) do
    K.oval(t[1] + O, t[2], t[3], t[3] * .85, "22343c"); K.oval(t[1] + O - 2, t[2] - 2, t[3] * .65, t[3] * .5, "37514f"); K.oval(t[1] + O - 4, t[2] - 4, t[3] * .3, t[3] * .25, "64806a")
  end
  K.rect(hx - 13, hy - 9, 27, 12, "4a3a52"); K.rect(hx - 13, hy + 2, 27, 2, "2a2035")
  for _, px_ in ipairs({ -13, -4, 5, 13 }) do K.rect(hx + px_, hy - 9, 1, 12, "241a2c") end
  for _, w in ipairs({ -10, 7 }) do
    K.rect(hx + w, hy - 6, 5, 5, "241a2c"); K.rect(hx + w + 1, hy - 5, 3, 3, "ffc968"); K.px(hx + w + 2, hy - 5, "fff0bc")
  end
  K.rect(hx - 1, hy - 6, 4, 9, "1c1422"); K.px(hx + 1, hy - 2, "ffc968")
  for i = 0, 13 do
    local half = i < 6 and 5 + i or 11 + (i - 6) * 1.35
    half = math.floor(half)
    local c = i % 3 == 2 and "3d2f4a" or (i < 6 and "8a5a5e" or "6e4652")
    K.rect(hx - half, hy - 22 + i, half * 2 + 1, 1, c)
    K.px(hx - half, hy - 22 + i, "d99a8a"); K.px(hx + half, hy - 22 + i, "2a2035")
    for s = -half + 2, half - 2, 4 do if i % 3 ~= 2 then K.px(hx + s + i % 2, hy - 22 + i, "4f3346") end end
  end
  K.rect(hx - 5, hy - 23, 11, 1, "e8b09a"); K.px(hx - 6, hy - 24, "e8b09a"); K.px(hx + 6, hy - 24, "e8b09a")
  pine(K, 160 + O, 208, 30, "26354e", "50627a"); pine(K, 270 + O, 236, 28, "26354e", "50627a")
  save("hutan_dekat", K)
end

-- foreground: bank, rocks, flowers, fences, the tree and the lantern on its post
local function rock(K, cx, base, rx, ry)
  cx = cx + O
  local seeds = {}
  for k = 1, 7 + rx // 4 do seeds[k] = { cx - rx + rnd(rx * 2), base - rnd(ry), (rnd(100) - 50) / 90, (rnd(100) - 50) / 120 } end
  local function inside(x, y)
    local u, v = (x - cx) / rx, (y - base) / ry
    return v <= 0 and math.abs(u) ^ 2.6 + math.abs(v) ^ 2.6 <= 1 + .07 * math.sin(x * .55) + .04 * math.sin(x * 1.7)
  end
  for y = math.floor(base - ry - 2), base do for x = math.floor(cx - rx - 2), math.floor(cx + rx + 2) do
    if inside(x, y) then
      local u, v = (x - cx) / rx, (y - base) / ry
      local d1, d2, cell = 1e9, 1e9, nil
      for _, s in ipairs(seeds) do
        local d = (x - s[1]) ^ 2 + ((y - s[2]) * 1.5) ^ 2
        if d < d1 then d2 = d1; d1 = d; cell = s elseif d < d2 then d2 = d end
      end
      local l = -v * .72 + u * .2 + cell[3] * .42 + cell[4]
      local c = ramp({ "211f33", "322f47", "474159", "5f566d", "7a6d80", "988793", "bda19f" }, l + .12, x, y)
      if math.sqrt(d2) - math.sqrt(d1) < .9 and rnd(5) > 0 then c = "26223a" end
      if not inside(x + 2, y - 1) and v < -.3 then c = "d9a996" end
      if not inside(x, y + 1) then c = "17131f" end
      -- moss hangs off the top in tongues
      local depth = 0
      while depth < 10 and inside(x, y - depth - 1) do depth = depth + 1 end
      local reach = 2.5 + 2.5 * math.sin(x * .31 + cx) + 2 * math.sin(x * .83)
      if depth < reach and v < -.45 then
        c = depth == 0 and "9aa851" or ramp({ "6f8a38", "4f6e31", "365129" }, depth / (reach + 1), x, y)
      end
      K.px(x, y, c)
    end
  end end
end
local function post(K, x, top, bottom)
  x = x + O
  K.rect(x - 1, top - 1, 9, bottom - top + 2, "17101a")
  for y = top, bottom - 1 do for i = 0, 6 do
    local c = ({ "4d332f", "5f4038", "6e4c3d", "64433a", "513530", "3b2529", "9c6b52" })[i + 1]
    if (i + math.floor(1.6 * math.sin(y * .23 + x))) % 3 == 1 and rnd(4) > 0 then c = mix(c, "17101a", .38) end
    K.px(x + i, y, c)
  end end
  K.rect(x, top, 7, 1, "d9a074"); K.rect(x + 1, top + 1, 5, 1, "8d6a50")
  local ky = top + 8 + rnd(math.max(1, (bottom - top) // 2))
  K.oval(x + 3, ky, 1.6, 2.4, "241418"); K.px(x + 3, ky, "6e4c3d")
  for i = 0, 6 do K.px(x + i, top + 2 + rnd(2), "4f6e31") end
  K.px(x + rnd(7), top, "9aa851")
end
local function rail(K, x0, y0, x1, y1)
  for x = x0, x1 do
    local y = math.floor(y0 + (y1 - y0) * (x - x0) / (x1 - x0))
    K.rect(x + O, y - 1, 1, 7, "17101a")
    K.px(x + O, y, "a5735a"); K.px(x + O, y + 1, "704e3e"); K.px(x + O, y + 2, "5a3b35"); K.px(x + O, y + 3, "4d332f"); K.px(x + O, y + 4, "2f1d23")
    if (x + math.floor(y * .7)) % 13 < 6 then K.px(x + O, y + 2, "39242a") end
    if (x * 7) % 23 == 0 then K.px(x + O, y, "6f8a38"); K.px(x + O + 1, y, "9aa851") end
  end
end
local function flower(K, x, y, petal)
  x = x + O
  for _, d in ipairs({ { 0, -2 }, { 0, -1 }, { 0, 1 }, { 0, 2 }, { -2, 0 }, { -1, 0 }, { 1, 0 }, { 2, 0 } }) do K.px(x + d[1], y + d[2], petal) end
  K.px(x, y, "e8a52e")
end
do
  local K = canvas(W, H)
  -- trunk
  for y = 20, 190 do
    local t = (y - 20) / 166
    local cx, half = 30 + 7 * math.sin(t * 2.4), 10 + t * t * 10 + math.max(0, y - 168) * .55
    for x = math.floor(cx - half), math.floor(cx + half) do
      local u = (x - cx) / half
      local plate = math.sin(x * .9 + 2.6 * math.sin(y * .055 + x * .08))
      local v = .2 + (u + 1) * .3 + plate * .16
      local c = ramp({ "160e16", "231720", "35222a", "4b302f", "644136", "80553f", "a06d4b" }, v, x, y)
      if plate < -.86 then c = "120b12" end
      if u > .88 then c = "d99a6c" elseif u > .76 and plate > 0 then c = "b57b55" end
      if u < -.25 and math.sin(y * .13 + x * .4) + math.sin(y * .041) > 1.15 then c = ramp({ "2b3f22", "3f5c29", "64802f" }, (u + 1), x, y) end
      K.px(x + O, y, c)
    end
  end
  for _, k in ipairs({ { 34, 122, 3, 5 }, { 25, 156, 2, 4 }, { 41, 90, 2, 3 } }) do
    K.oval(k[1] + O, k[2], k[3] + 1, k[4] + 1, "80553f"); K.oval(k[1] + O, k[2], k[3], k[4], "120b12")
  end
  local function branch(x0, y0, x1, y1, r, sag)
    for i = 0, 70 do
      local t = i / 70
      local x, y, rr = x0 + (x1 - x0) * t, y0 + (y1 - y0) * t - sag * math.sin(t * 3.14), r * (1 - t * .72)
      K.oval(x + O, y, rr + .8, rr + .8, "211820"); K.oval(x + O, y, rr, rr, "4d332f"); K.oval(x + O - rr * .3, y - rr * .35, rr * .45, rr * .4, "8a6450")
    end
  end
  branch(36, 98, 128, 46, 6, 12); branch(92, 58, 205, 30, 3.5, 6); branch(150, 40, 232, 14, 2, 3); branch(30, 70, 84, 6, 6, 8); branch(52, 82, 112, 80, 3.5, 3)
  -- bank of earth and leaves
  local function bank(x) return math.min(peak(x, 20, 172, .05, .16), peak(x, 160, 210, .1, .22), 231 + 3 * math.sin(x * .03)) end
  for x = 0, W - 1 do
    local top = math.floor(bank(x - O))
    for y = top, H - 1 do K.px(x, y, ramp({ "3b5140", "2e4035", "22302c", "181f24" }, (y - top) / 46, x, y)) end
  end
  -- left fence, lantern post, rocks
  rail(K, 0, 146, 55, 158); rail(K, 0, 161, 55, 174); rail(K, 58, 165, 118, 188); rail(K, 58, 178, 118, 199)
  post(K, -2, 138, 205); post(K, 50, 154, 205); post(K, 87, 171, 202); post(K, 117, 187, 204)
  -- the lantern: a carved wooden lamp house on a post, lit from inside
  local lx = 72 + O
  local INK = "140d15"
  -- post, round, with grain, iron bands and a stone foot
  for y = 134, 202 do for i = -3, 3 do
    local c = ({ "2a1b20", "3b2629", "513431", "64433a", "7c5443", "a06d4f", "d09067" })[i + 4]
    if math.sin(y * .31 + i * 1.9 + math.sin(y * .07) * 2) > .72 and i < 3 then c = mix(c, INK, .45) end
    K.px(lx + i, y, c)
  end; K.px(lx - 4, y, INK); K.px(lx + 4, y, INK) end
  for _, b in ipairs({ 142, 170 }) do
    K.rect(lx - 5, b - 1, 11, 5, INK)
    for i = -4, 4 do K.px(lx + i, b, mix("3a3a4a", "a9909a", (i + 4) / 8)); K.px(lx + i, b + 1, mix("262635", "6c5f70", (i + 4) / 8)); K.px(lx + i, b + 2, "1c1b29") end
    K.px(lx + 1, b + 1, "e2bda8"); K.px(lx - 2, b + 1, "8d7d8b")
  end
  for y = 195, 205 do
    local half = 6 + (y - 195) // 2
    for i = -half, half do
      local c = ramp({ "262235", "3f394f", "5b5266", "7e6e7d", "a48c8d" }, .2 + (i + half) / (half * 2) * .65 - (y - 195) * .025, lx + i, y)
      if y == 195 then c = "c9a096" elseif math.abs(i) == half or y == 205 then c = INK end
      if y < 198 and math.sin(i * 1.3) > .35 then c = y == 195 and "9aa851" or "4f6e31" end
      K.px(lx + i, y, c)
    end
  end
  -- finial
  K.rect(lx - 1, 80, 3, 6, INK); K.px(lx, 81, "ffe3a0"); K.px(lx, 82, "d9a24e"); K.px(lx, 83, "a06d2e"); K.px(lx, 84, "6e4a22")
  K.oval(lx, 86, 3, 2, INK); K.oval(lx, 86, 2, 1, "b98a42"); K.px(lx + 1, 85, "ffe3a0")
  -- roof: swept eaves, rows of shingles, ridge lit from the right
  for i = 0, 12 do
    local y = 88 + i
    local half = math.floor(3 + i * .75 + (i / 12) ^ 3 * 7)
    for x = -half, half do
      local row = i // 3
      local c = ramp({ "241722", "382230", "4f2e38", "6d3d40", "8f5449" }, .25 + (x + half) / (half * 2) * .6, lx + x, y)
      if i % 3 == 2 then c = mix(c, INK, .55)
      elseif (x + row * 2) % 4 == 0 then c = mix(c, INK, .38)
      elseif i % 3 == 0 and (x + row * 2) % 4 == 2 and x > 0 then c = "c07a5c" end
      if x == 0 then c = "a9684f" end
      if math.abs(x) == half then c = x > 0 and "e8a47a" or INK end
      K.px(lx + x, y, c)
    end
  end
  for _, way in ipairs({ -1, 1 }) do
    local tip = lx + way * 19
    K.px(tip, 98, INK); K.px(tip + way, 97, INK); K.px(tip + way, 96, way > 0 and "e8a47a" or "4f2e38"); K.px(tip + way * 2, 95, INK)
  end
  K.rect(lx - 19, 101, 39, 1, INK)
  for x = -17, 17 do K.px(lx + x, 102, x % 4 == 0 and "d99a5e" or "3a2128") end
  -- lamp house: corner posts, shoji glass hot in the middle, lattice over it
  K.rect(lx - 14, 103, 29, 27, INK)
  for y = 105, 127 do for x = -11, 11 do
    local d = math.sqrt((x / 11) ^ 2 + ((y - 117) / 13) ^ 2)
    local c = ramp({ "fffbe0", "fff0ae", "ffdc76", "ffc24c", "f49a32", "d9702a", "a84a27" }, d * .82, lx + x, y)
    K.px(lx + x, y, c)
  end end
  -- the flame behind the paper
  for y = 0, 8 do
    local half = math.floor(2.4 * math.sin((y + .6) / 9.5 * 3.14))
    K.rect(lx - half, 112 + y, half * 2 + 1, 1, "fffdf0")
  end
  local wood, edge = "4a2620", "8a4a2e"
  for _, x in ipairs({ -4, 4 }) do K.rect(lx + x, 105, 1, 23, wood) end
  for _, y in ipairs({ 112, 120 }) do K.rect(lx - 11, y, 23, 1, wood) end
  -- carved corners in the upper panes
  for _, c in ipairs({ { -11, 105, 1, 1 }, { 11, 105, -1, 1 }, { -11, 127, 1, -1 }, { 11, 127, -1, -1 } }) do
    for a = 0, 2 do for b = 0, 2 - a do K.px(lx + c[1] + a * c[3], c[2] + b * c[4], wood) end end
  end
  for y = 104, 128 do
    K.px(lx - 13, y, "3b2226"); K.px(lx - 12, y, "6b3a2a"); K.px(lx + 12, y, edge); K.px(lx + 13, y, "e8a060")
  end
  K.rect(lx - 12, 104, 25, 1, edge); K.rect(lx - 12, 128, 25, 1, edge)
  -- sill and brackets down to the post
  K.rect(lx - 17, 129, 35, 4, INK)
  for x = -16, 16 do K.px(lx + x, 130, mix("5a342c", "e8a060", (x + 16) / 32)); K.px(lx + x, 131, mix("2a1a1e", "8a4a2e", (x + 16) / 32)) end
  for i = 0, 9 do
    local half = 14 - i
    for _, way in ipairs({ -1, 1 }) do
      K.px(lx + way * half, 133 + i, INK); K.px(lx + way * (half - 1), 133 + i, way > 0 and "c07a4e" or "4a2c2a"); K.px(lx + way * (half - 2), 133 + i, INK)
    end
  end
  -- a paper charm tied under the sill
  K.px(lx + 15, 133, INK); K.px(lx + 15, 134, INK)
  K.rect(lx + 14, 135, 3, 12, "efe0cc"); K.rect(lx + 16, 135, 1, 12, "c9a99c"); K.px(lx + 15, 138, "b9413d"); K.px(lx + 15, 141, "b9413d"); K.px(lx + 15, 144, "b9413d")
  rock(K, 24, 232, 30, 34); rock(K, 116, 239, 44, 37); rock(K, 152, 242, 17, 24)
  -- right fence and its rocks
  rail(K, 372, 208, 428, 190); rail(K, 372, 222, 428, 204)
  post(K, 366, 201, 236); post(K, 402, 188, 228)
  rock(K, 418, 240, 34, 26); rock(K, 392, 246, 20, 18)
  -- low plants and flowers
  for _ = 1, 260 do
    local x = rnd(W)
    local y = math.floor(bank(x - O)) + rnd(math.max(1, H - math.floor(bank(x - O))))
    if rnd(3) == 0 or y > 222 then
      K.oval(x, y, 3 + rnd(4), 2 + rnd(2), pick({ "2f4a32", "3f6238", "587a3c", "223528" }))
      K.px(x - 1, y - 2, "7f9a4c")
    end
  end
  for _, f in ipairs({ { 14, 181, "f4efe2" }, { 29, 181, "f4efe2" }, { 41, 184, "e9e2f0" }, { 51, 215, "f4efe2" }, { 65, 217, "f4efe2" }, { 75, 221, "e9e2f0" },
    { 80, 190, "f4efe2" }, { 67, 186, "f4efe2" }, { 105, 220, "d9c6ea" }, { 137, 225, "d9c6ea" }, { 170, 229, "f7e28a" }, { 176, 231, "f7e28a" },
    { 228, 231, "d9a8d4" }, { 233, 233, "d9a8d4" }, { 263, 235, "f7e28a" } }) do flower(K, f[1], f[2], f[3]) end
  local function fern(x, y, len, way)
    for i = 0, len do
      local s = i / len
      local fx, fy = math.floor(x + O + way * i), math.floor(y - math.sin(s * 2.3) * len * .55)
      K.px(fx, fy, "4f6e31")
      local leaf = math.floor((1 - s) * 5) + 1
      if i % 2 == 0 then
        for j = 1, leaf do
          K.px(fx + way * (j // 2), fy - j, j == leaf and "9aa851" or "5f8233")
          K.px(fx + way * (j // 2), fy + j, "2f4a24")
        end
      end
    end
  end
  fern(2, 205, 26, 1); fern(160, 232, 22, 1); fern(78, 230, 20, -1); fern(424, 219, 24, -1); fern(196, 238, 16, 1); fern(52, 196, 18, -1)
  for _, m in ipairs({ { 61, 203, 3 }, { 67, 206, 2 }, { 156, 219, 2 }, { 392, 228, 3 } }) do
    local mx, r = m[1] + O, m[3]
    K.rect(mx, m[2], 2, r + 2, "d9c6b0"); K.px(mx + 1, m[2] + r + 1, "8a7468")
    for i = 0, r do K.rect(mx - i - 1, m[2] - r + i - 1, i * 2 + 4, 1, i == 0 and "e8735a" or "b9413d") end
    K.px(mx, m[2] - r + 1, "f6e6cc"); K.px(mx + 2, m[2] - 1, "f6e6cc")
  end
  save("depan", K)
end

-- the crown, on its own so the wind can move it
do
  local K = canvas(W, H)
  local greens = { "0d1512", "14221a", "1d3320", "2b4a25", "3f6529", "5b8030", "84993b", "b4ad4f" }
  local shapes = {
    { "..##.", ".###.", "###..", "#...." },
    { ".##..", ".###.", "..###", "....#" },
    { ".....", "####.", ".####", "....." },
    { "..#..", ".###.", ".###.", "..#.." },
  }
  local clumps = { { 6, 12, 42 }, { 58, 4, 44 }, { 114, 6, 40 }, { 168, 10, 32 }, { 212, 12, 25 }, { 244, 16, 16 },
    { 20, 56, 34 }, { 74, 46, 30 }, { 126, 42, 25 }, { 162, 42, 19 }, { 204, 46, 16 }, { 8, 104, 30 }, { 42, 98, 20 }, { 110, 72, 16 }, { 90, 74, 14 }, { -4, 140, 22 } }
  for _, cl in ipairs(clumps) do K.oval(cl[1] + O, cl[2], cl[3] * .72, cl[3] * .46, greens[2]) end
  local subs = {}
  for _, cl in ipairs(clumps) do
    for _ = 1, cl[3] * cl[3] // 55 + 3 do
      local a, d = rnd(628) / 100, math.sqrt(rnd(1000) / 1000) * cl[3] * .9
      subs[#subs + 1] = { cl[1] + O + math.cos(a) * d, cl[2] + math.sin(a) * d * .66, 7 + rnd(6), math.sin(a) * d / cl[3] }
    end
  end
  table.sort(subs, function(a, b) return a[2] < b[2] end)
  for _, s in ipairs(subs) do
    for _ = 1, s[3] * 7 do
      local a, d = rnd(628) / 100, math.sqrt(rnd(1000) / 1000)
      local x, y = math.floor(s[1] + math.cos(a) * d * s[3]), math.floor(s[2] + math.sin(a) * d * s[3] * .7)
      local l = .33 + (math.cos(a) * .3 - math.sin(a) * .5) * d - s[4] * .2 + (rnd(100) - 50) / 340
      local i = math.max(1, math.min(7, math.floor(l * 8) + 1))
      if math.cos(a) > .72 and d > .8 and rnd(3) == 0 then i = 8 end
      local sh = shapes[rnd(#shapes) + 1]
      for row, line in ipairs(sh) do
        for col = 1, #line do
          if line:sub(col, col) == "#" then
            local k = i
            if row == 1 then k = math.min(#greens, i + 1) elseif row >= 3 then k = math.max(1, i - 1) end
            K.px(x + col, y + row, greens[k])
          end
        end
      end
    end
  end
  -- vines
  for _, v in ipairs({ { 150, 52, 38 }, { 163, 50, 24 }, { 205, 52, 30 }, { 117, 82, 46 }, { 128, 58, 20 }, { 238, 28, 22 } }) do
    for i = 0, v[3] do
      local x = math.floor(v[1] + O + 2 * math.sin(i * .17 + v[1]))
      K.px(x, v[2] + i, "1d3320")
      if i % 5 == 2 then
        local way = (i // 5) % 2 == 0 and 1 or -1
        K.px(x + way, v[2] + i, "3f6529"); K.px(x + way * 2, v[2] + i + 1, "5b8030"); K.px(x + way * 2, v[2] + i, "84993b"); K.px(x + way * 3, v[2] + i + 1, "3f6529")
      end
    end
  end
  save("tajuk", K)
end

-- grass, in two layers: one standing on the bank behind the cat, one nearest the eye
local function grass(name, tufts, sets)
  local K = canvas(W, H)
  local function blade(x0, base, len, lean, set)
    for i = 0, len do
      local s = i / len
      local x = math.floor(x0 + lean * s * s * len * .55)
      local c = set[math.min(#set, math.floor(s * #set) + 1)]
      K.px(x, base - i, c)
      if s < .6 then K.px(x + 1, base - i, mix(c, "0c120e", .35)) end
      if s < .22 and len > 24 then K.px(x - 1, base - i, c) end
    end
    local x, y = math.floor(x0 + lean * len * .55), base - len
    if len > 34 and rnd(11) == 0 then
      -- a wild flower on a long stem
      local petal = pick({ { "f6f0e2", "d9cfc0" }, { "f7d96a", "d9a93a" }, { "d9b7ea", "a98ac9" }, { "f2a3b5", "d4708f" } })
      K.px(x, y + 1, "3f6126"); K.px(x, y + 2, "3f6126")
      for _, d in ipairs({ { 0, -2 }, { 1, -1 }, { 2, 0 }, { 1, 1 }, { 0, 2 }, { -1, 1 }, { -2, 0 }, { -1, -1 } }) do K.px(x + d[1], y + d[2], petal[1]) end
      K.px(x + 1, y + 1, petal[2]); K.px(x - 1, y + 1, petal[2]); K.px(x, y, "e8a52e"); K.px(x - 1, y, "f6d36a")
    elseif len > 28 and rnd(5) == 0 then
      for k = 0, 5 do K.px(x + (k % 2), y - k, "d8c277"); K.px(x + 1 - (k % 2), y - k, "9d8a43") end
      K.px(x, y - 6, "f1e7b0")
    elseif len > 40 and rnd(9) == 0 then
      -- a dandelion clock
      for _, d in ipairs({ { 0, -3 }, { 2, -2 }, { 3, 0 }, { 2, 2 }, { -2, 2 }, { -3, 0 }, { -2, -2 }, { 0, 3 } }) do K.px(x + d[1], y + d[2], "efe9dc") end
      K.px(x, y, "c9c0ae")
    end
  end
  for _, t in ipairs(tufts) do
    for _ = 1, t[3] do
      local h = t[4] // 3 + rnd(t[4] * 2 // 3 + 1)
      blade(t[1] + O + rnd(t[5] * 2 + 1) - t[5], t[2], h, (rnd(120) - 60) / 50, sets[rnd(#sets) + 1])
    end
  end
  save(name, K)
end
do
  local back = {}
  local function bank(x) return math.min(peak(x, 20, 172, .05, .16), peak(x, 160, 210, .1, .22), 231 + 3 * math.sin(x * .03)) end
  for x = -16, 450, 7 do
    local low = x > 90 and x < 152
    if not low then
      local cap = 1
      if x > 180 and x < 310 then cap = .42 elseif x > 370 then cap = .5 end
      back[#back + 1] = { x, math.floor(bank(x)) + 6 + rnd(8), 9, math.floor((26 + rnd(16)) * cap), 6 }
      back[#back + 1] = { x + 3, math.min(239, math.floor(bank(x)) + 20 + rnd(10)), 9, math.floor((34 + rnd(18)) * cap), 6 }
    end
  end
  grass("rumput_belakang", back, {
    { "1c2d20", "2b4326", "3c5b2a", "557430" }, { "17241d", "243a23", "33502a", "4a6a2e" }, { "22331f", "344c25", "4d6a2b", "728a36" } })
  local front = {}
  for x = -16, 446, 6 do
    local tall = 38 + 12 * math.sin(x * .043) + rnd(16)
    if x > 84 and x < 160 then tall = 17 + rnd(8)
    elseif x > 190 and x < 300 then tall = 24 + rnd(14)
    elseif x > 380 then tall = 22 + rnd(12) end
    front[#front + 1] = { x, H - 1, 13, math.floor(tall), 6 }
    if x % 12 == 0 then front[#front + 1] = { x + 3, H - 1, 6, math.floor(tall * .55), 7 } end
  end
  grass("rumput", front, {
    { "0d1611", "1b2e1c", "2f4d22", "55762c", "8fa343" }, { "0a110e", "142218", "223a1d", "3d5e27", "6d8a35" }, { "101a12", "233a1d", "3f6126", "6d8c31", "b4b057" } })
end

-- cat: body, head, one ear and the tail apart, so they can move smoothly
do
  local INK, fur, lite, stripe, cream = "241418", "d9823a", "f0a95c", "8f4a1e", "f6e6cc"
  local B = canvas(34, 16)
  B.oval(17, 10, 16, 6.4, INK); B.oval(17, 10, 15, 5.4, fur); B.oval(16, 7, 11, 2.4, lite)
  for i = 0, 3 do for k = 0, 4 do B.px(9 + i * 5 + k // 3, 5 + k, stripe); B.px(10 + i * 5 + k // 3, 5 + k, stripe) end end
  B.oval(25, 14, 7, 1.8, cream)
  save("kucing_badan", B)
  local K = canvas(17, 14)
  K.oval(8, 7, 8, 6.4, INK); K.oval(8, 7, 7, 5.4, fur); K.oval(9, 10, 5.5, 2.6, cream); K.oval(7, 3, 4, 1.4, lite)
  for _, e in ipairs({ 4, 11 }) do K.px(e, 6, INK); K.px(e + 1, 7, INK); K.px(e + 2, 6, INK) end
  K.px(8, 9, "c8625e"); K.px(9, 9, "c8625e")
  for i = 0, 3 do K.rect(12 - i // 2, i - 1, i + 2, 1, fur) end
  K.px(12, 0, INK); K.px(13, 1, INK); K.px(13, 2, "e8968a")
  save("kucing_kepala", K)
  local E = canvas(7, 7)
  for i = 0, 6 do
    local half = i // 2
    E.rect(3 - half, i, half * 2 + 1, 1, INK)
    if i > 1 then E.rect(4 - half, i, math.max(1, half * 2 - 1), 1, i > 3 and "e8968a" or fur) end
  end
  save("kucing_telinga", E)
  local T = canvas(24, 8)
  for pass = 1, 2 do
    for i = 0, 50 do
      local s = i / 50
      local x, y = 2 + s * 15, 5.2 - 3.4 * s ^ 3
      if pass == 1 then T.oval(x, y, 1.9, 1.8, INK)
      else T.oval(x, y, 1, .9, s > .82 and cream or (i % 16 < 5 and stripe or fur)) end
    end
  end
  save("kucing_ekor", T)
end

-- falling leaves: four kinds side by side
do
  local K = canvas(13 * 4, 7)
  local kinds = { { "5f7d38", "93a84e", "2e4a2b" }, { "4a682f", "7f9a40", "22361f" }, { "7c8a34", "b3b45a", "3e4a18" }, { "6c8c48", "a8be6e", "33501f" } }
  for k, c in ipairs(kinds) do
    local ox = (k - 1) * 13
    for x = 0, 12 do
      local half = math.floor(3.1 * math.sin(x / 12 * 3.14) + .3)
      for y = -half, half do K.px(ox + x, 3 + y, (y == 0) and c[3] or (y < 0 and c[2] or c[1])) end
    end
  end
  save("daun", K)
end
print("built")
