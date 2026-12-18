-- Brushes for the city: materials, lit windows, goods on shelves and small lettering. A piece
-- may mark what gives its own light with K.nyala(); those pixels are also put on a second
-- piece, <name>_nyala, which the game draws without the darkness of the night.
local canvas = dofile(ENV .. "/desa_pendek/source/kanvas.lua")
local BAYER = { 0, 8, 2, 10, 12, 4, 14, 6, 3, 11, 1, 9, 15, 7, 13, 5 }

-- Lower case, six dots from cap to foot and one below. Capitals are as tall as the ascenders.
local MINI = {
  a = { "...", "...", ".##", "#.#", "#.#", ".##" }, b = { "#..", "#..", "##.", "#.#", "#.#", "##." }, d = { "..#", "..#", ".##", "#.#", "#.#", ".##" },
  e = { "...", "...", ".#.", "###", "#..", ".##" }, h = { "#..", "#..", "##.", "#.#", "#.#", "#.#" }, i = { "#", ".", "#", "#", "#", "#" },
  j = { ".#", "..", ".#", ".#", ".#", ".#", "#." }, k = { "#..", "#..", "#.#", "##.", "##.", "#.#" }, m = { ".....", ".....", "####.", "#.#.#", "#.#.#", "#.#.#" },
  n = { "...", "...", "##.", "#.#", "#.#", "#.#" }, o = { "...", "...", ".#.", "#.#", "#.#", ".#." }, p = { "...", "...", "##.", "#.#", "#.#", "##.", "#.." },
  s = { "...", "...", ".##", "#..", "..#", "##." }, r = { "...", "...", "#.#", "##.", "#..", "#.." }, t = { ".#.", ".#.", "###", ".#.", ".#.", ".##" }, y = { "...", "...", "#.#", "#.#", ".##", "..#", "##." },
  A = { ".#.", "#.#", "#.#", "###", "#.#", "#.#" }, B = { "##.", "#.#", "##.", "#.#", "#.#", "##." }, D = { "##.", "#.#", "#.#", "#.#", "#.#", "##." },
  H = { "#.#", "#.#", "###", "#.#", "#.#", "#.#" }, I = { "###", ".#.", ".#.", ".#.", ".#.", "###" }, J = { "..#", "..#", "..#", "..#", "#.#", ".#." },
  K = { "#.#", "#.#", "##.", "##.", "#.#", "#.#" }, L = { "#..", "#..", "#..", "#..", "#..", "###" }, M = { "#...#", "##.##", "#.#.#", "#.#.#", "#...#", "#...#" },
  P = { "##.", "#.#", "#.#", "##.", "#..", "#.." }, S = { ".##", "#..", "#..", ".#.", "..#", "##." }, T = { "###", ".#.", ".#.", ".#.", ".#.", ".#." },
  ["2"] = { "##.", "..#", "..#", ".#.", "#..", "###" }, ["4"] = { "#.#", "#.#", "#.#", "###", "..#", "..#" }, ["!"] = { "#", "#", "#", "#", ".", "#" }, [" "] = { "..", "..", "..", "..", "..", ".." },
}

return function(rnd)
  local T = { canvas = canvas, rnd = rnd }
  local function rgb(h) return { tonumber(h:sub(1, 2), 16), tonumber(h:sub(3, 4), 16), tonumber(h:sub(5, 6), 16) } end
  function T.mix(a, b, t)
    a, b = rgb(a), rgb(b)
    return string.format("%02x%02x%02x", math.floor(a[1] + (b[1] - a[1]) * t + 0.5), math.floor(a[2] + (b[2] - a[2]) * t + 0.5), math.floor(a[3] + (b[3] - a[3]) * t + 0.5))
  end
  local mix = T.mix
  function T.pick(t) return t[rnd(#t) + 1] end
  function T.bayer(x, y) return BAYER[(math.floor(y) % 4) * 4 + math.floor(x) % 4 + 1] / 16 end

  -- A canvas that remembers what shines.
  function T.kertas(w, h)
    local K, mask = canvas(w, h), {}
    local function mark(x, y, w2, h2, on)
      for j = math.max(0, y), math.min(h - 1, y + h2 - 1) do for i = math.max(0, x), math.min(w - 1, x + w2 - 1) do mask[j * w + i] = on or nil end end
    end
    function K.nyala(x, y, w2, h2) mark(x, y, w2, h2, true) end
    function K.padam(x, y, w2, h2) mark(x, y, w2, h2, false) end
    function K.terang()
      local E, any = canvas(w, h), false
      for j = 0, h - 1 do for i = 0, w - 1 do
        local c = mask[j * w + i] and K.get(i, j)
        if c then E.px(i, j, c); any = true end
      end end
      return any and E or nil
    end
    return K
  end

  function T.poly(K, pts, c, amount)
    local lo, hi = 1e9, -1e9
    for _, p in ipairs(pts) do lo, hi = math.min(lo, p[2]), math.max(hi, p[2]) end
    for y = math.floor(lo), math.ceil(hi) do
      local xs = {}
      for i = 1, #pts do
        local a, b = pts[i], pts[i % #pts + 1]
        if (a[2] <= y and b[2] > y) or (b[2] <= y and a[2] > y) then xs[#xs + 1] = a[1] + (y - a[2]) / (b[2] - a[2]) * (b[1] - a[1]) end
      end
      table.sort(xs)
      for i = 1, #xs - 1, 2 do for x = math.ceil(xs[i]), math.floor(xs[i + 1]) do K.px(x, y, c, amount) end end
    end
  end

  -- A lit block: pale top and left, dark right and underside, outlined in its own dark.
  function T.balok(K, x, y, w, h, base, edge)
    K.rect(x, y, w, h, edge or mix(base, "0a0818", 0.72))
    K.rect(x + 1, y + 1, w - 2, h - 2, base)
    K.rect(x + 1, y + 1, w - 2, 1, mix(base, "ffffff", 0.34)); K.rect(x + 1, y + 2, 1, h - 3, mix(base, "ffffff", 0.16))
    K.rect(x + w - 2, y + 2, 1, h - 3, mix(base, "0a0818", 0.3)); K.rect(x + 1, y + h - 2, w - 2, 1, mix(base, "0a0818", 0.42))
  end

  -- Render: falls darker towards the foot, stained in soft patches, streaked under ledges.
  function T.plester(K, x, y, w, h, base, streaks)
    local lo, hi = mix(base, "100c22", 0.26), mix(base, "ffffff", 0.1)
    local seeds = {}
    for i = 1, math.max(2, w * h // 900) do seeds[i] = { x + rnd(w), y + rnd(h), 6 + rnd(14), 3 + rnd(7), rnd(3) } end
    for j = y, y + h - 1 do for i = x, x + w - 1 do
      local v = (j - y) / h * 0.7 + (i - x) / w * 0.2
      for _, s in ipairs(seeds) do
        local d = ((i - s[1]) / s[3]) ^ 2 + ((j - s[2]) / s[4]) ^ 2
        if d < 1 then v = v + (s[5] == 0 and -0.2 or 0.16) * (1 - d) end
      end
      local q = v + (T.bayer(i, j) - 0.5) * 0.16
      K.px(i, j, q < 0.12 and hi or q < 0.74 and base or lo)
    end end
    for _ = 1, streaks or 0 do
      local sx, sh = x + 2 + rnd(w - 4), 5 + rnd(math.max(1, h // 3))
      for j = 0, sh do if j < sh * 0.6 or j % 2 == 0 then K.px(sx, y + j, lo) end end
    end
  end

  function T.bata(K, x, y, w, h, ramp)
    K.rect(x, y, w, h, ramp[1])
    for row = 0, (h - 1) // 4 do
      local off = row % 2 * 5
      for col = -1, w // 10 do
        local bx, by = x + col * 10 + off, y + row * 4
        local c = rnd(5) > 0 and ramp[3] or ramp[2 + rnd(#ramp - 1)]
        for i = 0, 8 do for j = 0, 2 do
          if bx + i >= x and bx + i < x + w and by + j < y + h then
            K.px(bx + i, by + j, j == 0 and mix(c, "ffffff", 0.1) or (i == 8 or j == 2) and mix(c, "0a0818", 0.18) or c)
          end
        end end
      end
    end
  end

  -- Clay tiles in courses, each a small curve: light crown, dark gap.
  function T.genteng(K, x, y, w, h, lean, ramp)
    ramp = ramp or { "3a1c22", "6b2e2c", "8f4034", "b1563c", "d07a50" }
    for j = 0, h - 1 do
      local l = math.floor((h - 1 - j) * (lean or 0))
      local course = j // 5
      for i = x + l, x + w - 1 - l do
        local u, v = (i + course * 3) % 6, j % 5
        local c = v == 4 and 1 or u == 0 and 2 or u < 3 and 4 or 3
        if v == 0 and u > 0 and u < 3 then c = 5 end
        if ((i + course * 3) // 6 * 7 + course * 5) % 11 == 0 and c > 2 then c = c - 1 end
        K.px(i, y + j, ramp[c])
      end
    end
  end

  -- Window in a frame with a sill. `lit` is a colour, or nil for a dark room.
  function T.jendela(K, x, y, w, h, frame, lit, curtain)
    K.rect(x, y, w, h, mix(frame, "0a0818", 0.6)); K.rect(x + 1, y + 1, w - 2, h - 2, frame)
    for j = 2, h - 3 do for i = 2, w - 3 do
      local c
      if lit then
        c = mix(lit, "ffffff", j < h * 0.35 and 0.25 or 0)
        if j > h * 0.7 then c = mix(lit, "7a3a30", 0.28) end
      else
        c = j < h * 0.45 and "2c3560" or "1a2044"
        if (i + j) % w > w // 3 and (i + j) % w < w // 3 + 3 then c = "465490" end
      end
      K.px(x + i, y + j, c)
    end end
    if curtain and lit then
      for j = 2, h - 3 do
        local cw = math.floor((w - 4) * (0.34 - 0.12 * math.sin(j / (h - 4) * 3.1)))
        for i = 0, cw do local c = i % 3 == 0 and mix(curtain, "0a0818", 0.3) or curtain; K.px(x + 2 + i, y + j, c); K.px(x + w - 3 - i, y + j, c) end
      end
    end
    K.rect(x + w // 2, y + 2, 1, h - 4, frame); K.rect(x + 2, y + h // 3 + 1, w - 4, 1, frame)
    K.rect(x - 1, y + h - 1, w + 2, 2, mix(frame, "ffffff", 0.18)); K.rect(x - 1, y + h + 1, w + 2, 1, mix(frame, "0a0818", 0.65))
    if lit then K.nyala(x + 2, y + 2, w - 4, h - 4) end
  end

  -- Air conditioner on brackets, with its stain below.
  function T.ac(K, x, y, drip)
    T.balok(K, x, y, 20, 13, "a9aec2")
    K.oval(x + 7, y + 6, 4.5, 4.5, "4a5068"); K.oval(x + 7, y + 6, 3.2, 3.2, "262a40")
    for k = -3, 3 do K.px(x + 7 + k, y + 6, "6a708a"); K.px(x + 7, y + 6 + k, "6a708a") end
    for j = 3, 9, 2 do K.rect(x + 14, y + j, 4, 1, "6a708a") end
    K.rect(x + 2, y + 13, 2, 3, "2a2c40"); K.rect(x + 16, y + 13, 2, 3, "2a2c40")
    for j = 0, drip or 0 do if j % 3 ~= 2 then K.px(x + 17, y + 16 + j, "0a0818", 0.3) end end
  end

  -- A striped awning with a scalloped edge, shaded where it folds under.
  function T.tenda(K, x, y, w, h, a, b, stripe)
    stripe = stripe or 7
    for j = 0, h + 2 do for i = 0, w - 1 do
      local s, u = i // stripe, i % stripe
      local c = s % 2 == 0 and a or b
      if j < h - 3 then
        local t = j / h
        c = t < 0.14 and mix(c, "ffffff", 0.35) or t > 0.6 and mix(c, "0a0818", 0.16) or c
        if u == 0 then c = mix(c, "0a0818", 0.16) end
        K.px(x + i, y + j, c)
      else
        local drop = (u == 0 or u == stripe - 1) and h - 1 or (u == 1 or u == stripe - 2) and h + 1 or h + 2
        if j <= drop then K.px(x + i, y + j, j == h - 3 and mix(c, "0a0818", 0.45) or mix(c, "0a0818", j == drop and 0.4 or 0.1)) end
      end
    end end
  end

  local GOODS = { { "c8323c", "f06a5a", "7a1a2c" }, { "2c5cc0", "6a9cf0", "1a2f70" }, { "f0b428", "ffe07a", "a06a18" }, { "3c9458", "7ccc7c", "1f5540" }, { "e87838", "ffb070", "9a4424" },
    { "f0ece0", "ffffff", "a8a4b0" }, { "8a50b0", "c08ae0", "4a2868" }, { "6a3c28", "a86a44", "38201c" }, { "48b0c8", "a0e4ee", "246078" } }
  T.GOODS = GOODS
  -- One shelf of goods standing on `foot`: the same thing two or three times over, then the next.
  function T.barang(K, x, foot, w, tall)
    local i = 0
    while i < w - 1 do
      local g, kind, n = GOODS[rnd(#GOODS) + 1], rnd(4), 2 + rnd(2)
      for _ = 1, n do
        local bw = kind == 0 and 2 or kind == 2 and 4 or 3
        if i + bw > w then return end
        local h = kind == 0 and tall or kind == 1 and tall - 1 or tall - 2
        K.rect(x + i, foot - h, bw, h, g[1]); K.rect(x + i, foot - h, 1, h, g[2]); K.rect(x + i + bw - 1, foot - h, 1, h, g[3])
        if kind == 0 then K.px(x + i, foot - h, "f0ece0"); K.px(x + i + 1, foot - h, "f0ece0")
        elseif h > 4 then K.rect(x + i + 1, foot - h // 2 - 1, math.max(1, bw - 2), 2, g == GOODS[6] and "c8323c" or "f0ece0") end
        i = i + bw
      end
      if rnd(3) == 0 then i = i + 1 end
    end
  end

  function T.mini(K, x, y, s, c)
    for n = 1, #s do
      local g = assert(MINI[s:sub(n, n)], "no small letter " .. s:sub(n, n))
      for j, row in ipairs(g) do for i = 1, #row do if row:sub(i, i) == "#" then K.px(x + i - 1, y + j - 1, c) end end end
      x = x + #g[1] + 1
    end
    return x - 1
  end

  -- Letters bent from glass tube: a dark board, a coloured halo, a tube, a white heart.
  local huruf = dofile(ENV .. "/pasar/source/huruf.lua")
  T.huruf = huruf
  function T.neon(K, cx, y, text, c, s, plain)
    s = s or 1
    local w = huruf.lebar(text) * s
    local x = cx - w // 2
    local t = canvas(huruf.lebar(text), 7); huruf.tulis(t, 0, 0, text, "ffffff")
    if not plain then T.balok(K, x - 5, y - 4, w + 10, 7 * s + 8, "191428"); K.rect(x - 3, y - 2, w + 6, 1, mix(c, "191428", 0.35)); K.rect(x - 3, y + 7 * s + 1, w + 6, 1, mix(c, "191428", 0.35)) end
    local function each(f) for j = 0, 6 do for i = 0, t.W - 1 do if t.get(i, j) then f(x + i * s, y + j * s) end end end end
    if not plain then each(function(a, b) K.rect(a - 1, b, s + 2, s, mix(c, "191428", 0.62)); K.rect(a, b - 1, s, s + 2, mix(c, "191428", 0.62)) end) end
    each(function(a, b) K.rect(a, b, s, s, s > 1 and c or mix(c, "ffffff", 0.35)) end)
    if s > 1 then each(function(a, b) K.px(a, b, mix(c, "ffffff", 0.75)) end) end
    K.nyala(x - 4, y - 3, w + 8, 7 * s + 6)
    return x, w
  end

  -- Someone seen from outside, sitting or standing in lamplight: a dark shape with a warm rim.
  function T.orang(K, x, foot, tall, rim, hair)
    local d = "3a2234"
    K.oval(x, foot - tall + 5, 4.5, 5, d); if hair then K.oval(x - 2, foot - tall + 4, 4.5, 5.5, d) end
    K.rect(x - 1, foot - tall + 9, 3, 3, d)
    for j = 0, tall - 12 do local w = math.min(6, 3 + j); K.rect(x - w, foot - tall + 11 + j, w * 2 + 1, 1, d) end
    for j = 1, 8 do K.px(x + (j < 2 and 2 or j > 7 and 3 or 4), foot - tall + j, rim) end
    for j = 2, math.min(9, tall - 12) do K.px(x + 6, foot - tall + 11 + j, rim) end
  end
  return T
end
