-- What lies behind the road to the market at the end of a day: the sky with a low sun, the
-- mountain, two ranges of hills and the far paddies. All of it is painted from this file;
-- the .aseprite it makes is the source of ../exports/jalan_latar.*
local canvas = dofile(ENV .. "/desa_pendek/source/kanvas.lua")

local BAYER = { 0, 8, 2, 10, 12, 4, 14, 6, 3, 11, 1, 9, 15, 7, 13, 5 }
-- Top of the sky to the glow at the horizon.
local BANDS = { "2a3066", "353c78", "46468c", "5e529c", "7a5aa2", "9a64a2", "b8709c", "d4808e", "e8927e", "f4a874", "fcbc78", "ffd08a", "ffe4a4" }
local SUN_X, SUN_Y = 150, 86

local function hexn(h) return { tonumber(h:sub(1, 2), 16), tonumber(h:sub(3, 4), 16), tonumber(h:sub(5, 6), 16) } end
local function mix(a, b, t)
  a, b = hexn(a), hexn(b)
  return string.format("%02x%02x%02x", math.floor(a[1] + (b[1] - a[1]) * t + 0.5), math.floor(a[2] + (b[2] - a[2]) * t + 0.5), math.floor(a[3] + (b[3] - a[3]) * t + 0.5))
end

return function(rnd)
  local out = {}
  local function piece(name, w, h, paint) local K = canvas(w, h); paint(K); out[#out + 1] = { name, K } end
  local function unit() return rnd(1000) / 1000 end

  piece("langit", 426, 170, function(K)
    local n = #BANDS
    for y = 0, 169 do
      local f = y / 170 * (n - 1)
      local i = math.floor(f)
      local frac = f - i
      for x = 0, 425 do
        local thr = BAYER[(y % 4) * 4 + (x % 4) + 1] / 16
        K.px(x, y, frac > thr and BANDS[i + 2] or BANDS[i + 1])
      end
    end
    -- The sun and the glow round it, in whole steps.
    -- A big round sun: a broad soft halo in many faint rings, a hot rim, a white heart.
    for r = 96, 20, -1 do K.oval(SUN_X, SUN_Y, r, r, "ffe0a0", nil, 0.022) end
    for r = 46, 20, -2 do K.oval(SUN_X, SUN_Y, r, r, "fff0c0", nil, 0.07) end
    K.oval(SUN_X, SUN_Y, 21, 21, "ffd890", nil, 0.7)
    K.oval(SUN_X, SUN_Y, 19, 19, "ffeaa6")
    K.oval(SUN_X, SUN_Y, 16, 16, "fff4c8")
    K.oval(SUN_X - 1, SUN_Y - 1, 11, 11, "fffff2")
    -- Long streaks of cloud, warm where they face the sun.
    local function cloud(cx, cy, w, h, warm)
      local bits = {}
      for k = 1, math.floor(w / 4) do
        bits[k] = { cx + (unit() - 0.5) * w, cy + (unit() - 0.5) * h, w / 7 + rnd(math.floor(w / 9) + 1), h / 3 + unit() * 1.4 }
      end
      for _, b in ipairs(bits) do K.oval(b[1] + 1, b[2] + 2, b[3], b[4], warm and "b4709a" or "7a5896") end
      for _, b in ipairs(bits) do K.oval(b[1], b[2], b[3], b[4], warm and "f2a088" or "c0789c") end
      for _, b in ipairs(bits) do K.oval(b[1] - 1, b[2] - 1, b[3] - 2, math.max(1, b[4] - 1.4), warm and "ffcc94" or "e69a9c") end
      for _, b in ipairs(bits) do K.oval(b[1] - 2, b[2] - 1.6, b[3] * 0.5, math.max(1, b[4] * 0.4), warm and "fff0c0" or "f8c0a4", nil, 0.8) end
    end
    cloud(56, 32, 90, 9, false); cloud(188, 18, 130, 8, false); cloud(330, 36, 120, 10, false)
    cloud(70, 62, 70, 7, true); cloud(160, 50, 80, 8, true); cloud(268, 64, 96, 8, true); cloud(380, 74, 80, 7, true)
    cloud(30, 100, 60, 6, true); cloud(210, 106, 90, 6, true); cloud(350, 102, 90, 7, true)
    -- A few high clouds with their own pale rim.
    for i = 1, 5 do
      local x, y = 20 + rnd(380), 8 + rnd(30)
      K.oval(x, y, 18 + rnd(20), 2, "c27c9c", nil, 0.5)
      K.oval(x - 2, y - 1, 12 + rnd(14), 1, "f6b8a0", nil, 0.5)
    end
  end)

  -- The furthest range: pale, many-peaked, almost lost in the haze of the evening.
  piece("gunung_jauh", 900, 90, function(K)
    local peaks = {}
    for i = 1, 14 do peaks[i] = { 30 + (i - 1) * 62 + rnd(30), 22 + rnd(40), 40 + rnd(46) } end
    local function ridge(x)
      local top = 88
      for _, p in ipairs(peaks) do
        local d = math.abs(x - p[1]) / p[3]
        if d < 1 then top = math.min(top, 88 - p[2] * (1 - d) ^ 1.25) end
      end
      return math.floor(top + math.sin(x * 0.23) * 0.8 + 0.5)
    end
    for x = 0, 899 do
      local top = ridge(x)
      local lean = ridge(math.min(899, x + 4)) < ridge(math.max(0, x - 4))
      for y = top, 89 do
        local t = (y - top) / math.max(1, 89 - top)
        local c = mix("a690b8", "d8a4b0", math.min(1, t * 1.3))
        if lean and y - top < 3 then c = mix(c, "f8c8b0", 0.5) end
        K.px(x, y, c)
      end
    end
  end)

  -- The volcano: steep at the summit, widening into the haze of the plain, a little lopsided.
  piece("gunung", 700, 134, function(K)
    local PEAK, TOP = 320, 6
    local function ridge(x)
      local half = x < PEAK and 318 or 372
      local d = math.abs(x - PEAK) / half
      if d >= 1 then return 133 end
      local y = TOP + (130 - TOP) * (1 - (1 - d) ^ 1.7)
      -- A shoulder on the right and a small second cone on the left flank.
      y = y - 9 * math.exp(-((x - 470) / 38) ^ 2) - 6 * math.exp(-((x - 190) / 30) ^ 2)
      return math.floor(y + math.sin(x * 0.19) * 1.2 + math.sin(x * 0.067 + 1) * 2.2 + (x % 5 == 0 and unit() or 0) + 0.5)
    end
    for x = 0, 699 do
      local top = ridge(x)
      -- The sun is low on the left: the shade comes in gradually over the summit.
      local lean = math.max(0, math.min(1, (x - PEAK + 26) / 70))
      for y = top, 133 do
        local t = (y - top) / math.max(1, 133 - top)
        local lit = mix("f6c49c", "b8808c", math.min(1, t * 1.5))
        local dark = mix("8a6e9a", "6a5890", math.min(1, t * 1.4))
        local c = mix(lit, dark, lean)
        c = mix(c, "e49a8c", math.max(0, t - 0.55) * 1.3)
        K.px(x, y, c)
      end
    end
    -- Ravines that run down the faces, each from the ridge, not from one point.
    for i = 1, 26 do
      local x0 = 40 + rnd(620)
      local top0 = ridge(x0)
      if top0 < 124 then
        local x1 = x0 + (rnd(17) - 8)
        local y1 = math.min(131, top0 + 20 + rnd(60))
        local shade = x0 < PEAK and "a8707e" or "463670"
        K.line(x0, top0 + 2, x1, y1, shade, 0.5)
        K.line(x0 + 1, top0 + 3, x1 + 1, y1, x0 < PEAK and "fcd4aa" or "7a669c", 0.3)
      end
    end
    for x = 0, PEAK + 20 do local y = ridge(x); K.px(x, y, "ffe2b4"); K.px(x, y + 1, "f8c898", 0.7) end
    for x = PEAK - 9, PEAK + 10 do K.px(x, ridge(x) + 1, "6a5088", 0.55) end
    for x = 0, 699 do
      local top = ridge(x)
      if top > 92 then for y = top, 133 do if (x * 7 + y * 13) % 5 == 0 then K.px(x, y, "4a4a78", 0.5) end end end
    end
  end)

  local function hills(name, w, h, far, near, seed, amp, base, rim, trees)
    piece(name, w, h, function(K)
      local top, bump = {}, {}
      for i = 0, w // 3 + 1 do bump[i] = trees and rnd(4) or 0 end
      for x = 0, w - 1 do
        top[x] = math.floor(base + amp * (math.sin(x * 0.0123 + seed) + 0.6 * math.sin(x * 0.0291 + seed * 2.1) + 0.3 * math.sin(x * 0.0613 + seed * 0.7)) - bump[x // 3] + 0.5)
      end
      for x = 0, w - 1 do
        local lit = (top[math.min(w - 1, x + 3)] < top[math.max(0, x - 3)])
        for y = top[x], h - 1 do
          local t = (y - top[x]) / math.max(1, h - top[x])
          local c = mix(far, near, math.min(1, t * 1.2))
          if (y - top[x]) < 2 and lit then c = mix(c, rim, 0.7) end
          K.px(x, y, c)
        end
      end
      if trees then
        for i = 1, w * h // 110 do
          local x = rnd(w)
          local y = top[x] + 2 + rnd(math.max(1, h - top[x] - 3))
          K.px(x, y, mix(near, "20203c", 0.5), 0.8)
          K.px(x - 1, y - 1, mix(far, rim, 0.3), 0.5)
        end
      end
    end)
  end
  hills("bukit_jauh", 900, 72, "7a6aa0", "9a7a9c", 1.3, 11, 28, "f8b890", false)
  hills("bukit_dekat", 1280, 66, "4a4e78", "6c6488", 4.1, 9, 22, "f0a878", true)

  -- The paddies furthest away: rows of rice no taller than a stroke, with the palms of a
  -- farm standing among them.
  piece("padi_jauh", 1280, 40, function(K)
    for y = 0, 39 do
      local t = y / 39
      local c = mix("6c8c4c", "8aa646", t)
      for x = 0, 1279 do K.px(x, y, c) end
    end
    for x = 0, 1279 do
      local band = (x // 40 + 0) % 3
      for y = 0, 39 do
        local seed = (x * 31 + y * 17 + band * 5) % 11
        if seed == 0 then K.px(x, y, mix("456c3a", "3a5a34", y / 39), 0.9)
        elseif seed == 1 then K.px(x, y, "d6c25a", 0.55 + (y % 3) * 0.1)
        elseif seed == 2 then K.px(x, y, "b8d062", 0.55) end
      end
    end
    for i = 0, 1279, 40 do K.line(i, 0, i - 14 + rnd(10), 39, "3c5a38", 0.35) end
    -- The warm edge toward the sun and a darker edge where the near paddy begins.
    for x = 0, 1279 do K.px(x, 0, "d8cc78", 0.45); K.px(x, 39, "3a5a34", 0.5) end
    for i = 1, 24 do
      local x = rnd(1270)
      K.rect(x, 0, 1, 1, "30443a")
    end
  end)
  return out
end
