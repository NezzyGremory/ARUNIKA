-- Pasar Arunika, painted a pixel at a time: the gate, the stalls with their counters, the
-- goods, the batik workshop, the houses behind and the paving. Lit from the left by a low
-- sun, like the road that leads here. Every stall is two pieces: the back, with its roof, sign
-- and shelves, and the counter, which stands in front of whoever keeps the stall. The
-- origin of a piece is its foot unless the builder says otherwise.
local canvas = dofile(ENV .. "/desa_pendek/source/kanvas.lua")
local batik = dofile(ENV .. "/pasar/source/batik.lua")
local huruf = dofile(ENV .. "/pasar/source/huruf.lua")

local function hexn(h) return { tonumber(h:sub(1, 2), 16), tonumber(h:sub(3, 4), 16), tonumber(h:sub(5, 6), 16) } end
local function mix(a, b, t)
  a, b = hexn(a), hexn(b)
  return string.format("%02x%02x%02x", math.floor(a[1] + (b[1] - a[1]) * t + 0.5), math.floor(a[2] + (b[2] - a[2]) * t + 0.5), math.floor(a[3] + (b[3] - a[3]) * t + 0.5))
end
local WOOD = { "3a2820", "5a3e2a", "7a5638", "a07a50", "c49c6c" }
local TILE = { "7a3328", "9a4a34", "b8603c", "d07a48" }

return function(rnd)
  local out = {}
  local function piece(name, w, h, paint) local K = canvas(w, h); paint(K); out[#out + 1] = { name, K } end

  ---------------------------------------------------------------- parts
  -- A wooden post three dots wide, lit on its left side.
  local function post(K, x, y0, y1)
    for y = y0, y1 do
      K.px(x, y, WOOD[4]); K.px(x + 1, y, WOOD[3]); K.px(x + 2, y, WOOD[2])
      if (y * 7 + x) % 11 == 0 then K.px(x + 1, y, WOOD[2]) end
    end
  end
  -- A board with a lit top edge and a shaded underside.
  local function board(K, x, y, w, h, c)
    K.rect(x, y, w, h, c or WOOD[3])
    K.rect(x, y, w, 1, mix(c or WOOD[3], "ffffff", 0.25))
    K.rect(x, y + h - 1, w, 1, mix(c or WOOD[3], "000000", 0.4))
  end
  -- A hip roof of clay tiles seen from the front: courses with offset joints, narrower at the
  -- ridge, a dark eave beneath. Tiles are picked by their place so the roof is never regular.
  local function roof_tile(K, x0, x1, y0, depth, tint)
    for r = 0, depth - 1 do
      local inset = math.floor((depth - 1 - r) * 0.32)
      local course = r // 3
      for x = x0 + inset, x1 - inset do
        local id = (x + (course % 2) * 3) // 6
        local c = TILE[(id * 7 + course * 5) % 4 + 1]
        if tint then c = mix(c, tint, 0.35) end
        local row = r % 3
        if row == 0 then c = mix(c, "ffffff", 0.18) elseif row == 2 then c = mix(c, "000000", 0.32) end
        if (x + (course % 2) * 3) % 6 == 0 then c = mix(c, "000000", 0.38) end
        K.px(x, y0 + r, c)
      end
    end
    K.rect(x0 + 1, y0 + depth, x1 - x0 - 1, 2, "3a2220")
    K.rect(x0 + 1, y0 + depth + 2, x1 - x0 - 1, 1, "5a3228", 0.6)
    -- Ridge cap and its end ornaments.
    local half = math.floor((depth - 1) * 0.32)
    K.rect(x0 + half, y0 - 1, x1 - x0 - half * 2 + 1, 2, "8a3f2e")
    K.rect(x0 + half, y0 - 1, x1 - x0 - half * 2 + 1, 1, "c8683f")
    K.px(x0 + half, y0 - 2, "8a3f2e"); K.px(x1 - half, y0 - 2, "8a3f2e")
  end
  -- A tarpaulin stretched from the stall's front beam up to the back: stripes in two colours
  -- with a scalloped hem and a few creases.
  local function tarp(K, x0, x1, y0, depth, c1, c2)
    for r = 0, depth - 1 do
      local inset = math.floor((depth - 1 - r) * 0.28)
      for x = x0 + inset, x1 - inset do
        local c = ((x - x0) // 6 % 2 == 0) and c1 or c2
        local lit = 1 - r / depth
        c = mix(c, lit > 0.5 and "ffffff" or "000000", math.abs(lit - 0.5) * 0.35)
        if (x * 3 + r * 5) % 23 == 0 then c = mix(c, "000000", 0.22) end
        K.px(x, y0 + r, c)
      end
    end
    -- The scalloped hem: each stripe sags a little in the middle.
    for x = x0, x1 do
      local c = ((x - x0) // 6 % 2 == 0) and c1 or c2
      local k = (x - x0) % 6
      local sag = (k == 0 or k == 5) and 0 or ((k == 2 or k == 3) and 2 or 1)
      for s = 0, sag do K.px(x, y0 + depth + s, mix(c, "000000", 0.28 + s * 0.12)) end
    end
    K.rect(x0, y0 + depth - 1, x1 - x0 + 1, 1, WOOD[2])
  end
  local function lampion(K, x, y, c1, c2)
    K.px(x, y - 3, "2a2230"); K.px(x, y - 2, "2a2230")
    K.rect(x - 1, y - 1, 3, 1, "d8a032")
    K.rect(x - 2, y, 5, 5, c1); K.rect(x - 1, y + 5, 3, 1, c1)
    K.rect(x - 2, y, 1, 5, mix(c1, "000000", 0.3)); K.rect(x + 1, y, 1, 5, mix(c1, "ffffff", 0.3))
    K.rect(x - 2, y + 2, 5, 1, c2, 0.8)
    K.rect(x - 1, y + 6, 3, 1, "d8a032"); K.px(x, y + 7, "d8a032"); K.px(x, y + 8, "d8a032")
  end
  local function ball(K, cx, cy, r, c, hi)
    K.oval(cx, cy, r + 0.6, r + 0.6, mix(c, "000000", 0.45))
    K.oval(cx, cy, r, r, c)
    if hi then K.px(cx - r // 2, cy - r // 2, hi) end
  end

  ---------------------------------------------------------------- goods
  local G = {}
  -- Food laid on a banana leaf. y is the row the food stands on; the leaf is 20 wide.
  local function leaf(K, x, y, w)
    K.rect(x, y - 1, w, 2, "3c7a36"); K.rect(x + 1, y + 1, w - 2, 1, "28542a")
    for i = 0, w - 1, 4 do K.px(x + i, y, "5aa04a") end
  end
  function G.klepon(K, x, y)
    leaf(K, x, y, 20)
    for i = 0, 3 do
      ball(K, x + 3 + i * 4, y - 3, 2, "5ab040", "c8e890")
      K.px(x + 2 + i * 4, y - 4, "fff4d8"); K.px(x + 4 + i * 4, y - 2, "fff4d8")
    end
    ball(K, x + 5, y - 6, 2, "5ab040", "c8e890"); ball(K, x + 9, y - 6, 2, "5ab040", "c8e890"); ball(K, x + 13, y - 6, 2, "5ab040", "c8e890")
  end
  function G.cenil(K, x, y)
    leaf(K, x, y, 20)
    local cols = { "f08aa8", "fff4e0", "8ac860", "f4d850" }
    for i = 0, 4 do for j = 0, 1 do
      K.rect(x + 1 + i * 4, y - 3 - j * 3, 3, 3, cols[(i + j) % 4 + 1])
      K.px(x + 1 + i * 4, y - 3 - j * 3, "ffffff")
    end end
  end
  function G.getuk(K, x, y)
    leaf(K, x, y, 20)
    for i = 0, 2 do
      K.rect(x + 1 + i * 6, y - 5, 5, 5, ({ "8a5a3a", "f0e8d4", "e87898" })[i + 1])
      K.rect(x + 1 + i * 6, y - 5, 5, 1, "ffffff", 0.3)
    end
    for i = 0, 1 do K.rect(x + 4 + i * 6, y - 9, 5, 4, ({ "f0e8d4", "8a5a3a" })[i + 1]); K.rect(x + 4 + i * 6, y - 9, 5, 1, "ffffff", 0.3) end
  end
  function G.wajik(K, x, y)
    leaf(K, x, y, 20)
    for i = 0, 3 do
      local cx = x + 3 + i * 4
      for d = 0, 2 do K.rect(cx - d, y - 4 + d, d * 2 + 1, 1, "5a3018"); K.rect(cx - d, y - 4 - d, d * 2 + 1, 1, "5a3018") end
      K.px(cx - 1, y - 5, "a8683a"); K.px(cx, y - 6, "c88a52")
    end
    for i = 0, 2 do K.px(x + 5 + i * 4, y - 7, "6a3a22") end
  end
  function G.apem(K, x, y)
    leaf(K, x, y, 20)
    for i = 0, 3 do
      K.oval(x + 3 + i * 4, y - 2, 2.4, 2, "d8b070"); K.oval(x + 3 + i * 4, y - 3, 2.2, 1.4, "f4e0b0"); K.px(x + 2 + i * 4, y - 4, "fffbe8")
    end
    for i = 0, 2 do K.oval(x + 5 + i * 4, y - 5.5, 2, 1.4, "f4e0b0"); K.px(x + 4 + i * 4, y - 6, "fffbe8") end
  end
  function G.serabi(K, x, y)
    leaf(K, x, y, 20)
    for i = 0, 3 do
      K.oval(x + 3 + i * 4, y - 2, 2.2, 1.6, "c88a3a"); K.oval(x + 3 + i * 4, y - 3, 2, 1, "f0d080")
      K.px(x + 3 + i * 4, y - 3, "9ac860")
    end
    for i = 0, 2 do K.oval(x + 5 + i * 4, y - 5, 2, 1.2, "f0d080"); K.px(x + 5 + i * 4, y - 5, "e8a0b0") end
  end
  function G.onde(K, x, y)
    leaf(K, x, y, 20)
    for i = 0, 3 do ball(K, x + 3 + i * 4, y - 3, 2, "e0a838", "f8e090"); K.px(x + 2 + i * 4, y - 3, "fff4d8"); K.px(x + 4 + i * 4, y - 4, "fff4d8") end
    for i = 0, 2 do ball(K, x + 5 + i * 4, y - 6, 2, "e0a838", "f8e090"); K.px(x + 4 + i * 4, y - 5, "fff4d8") end
  end
  function G.lapis(K, x, y)
    leaf(K, x, y, 20)
    local cols = { "d8486a", "fff0e0", "f4a0b8", "fff0e0", "8ac860", "fff0e0" }
    for k = 0, 5 do K.rect(x + 2, y - 2 - k, 16, 1, cols[k + 1]) end
    K.rect(x + 2, y - 8, 16, 1, "ffffff", 0.25)
    K.rect(x + 2, y - 2, 16, 1, "000000", 0.12)
  end
  -- Folded batik laid in stacks: each stack shows a stripe of its motif.
  function G.batik(K, x0, x1, y)
    local names = batik.NAMES
    local x, n = x0, 0
    while x + 15 <= x1 do
      n = n + 1
      local h = 6 + (n * 3) % 6
      batik.kain(K, x, y - h, 15, h, names[n % 6 + 1], true)
      K.rect(x, y - h, 15, 1, "ffffff", 0.35)
      x = x + 17
    end
  end
  -- A pot with its lid and handles, steel in the sun.
  function G.panci(K, x, y, w, h)
    K.rect(x, y - h, w, h, "5a6068"); K.rect(x + 1, y - h + 1, w - 2, h - 1, "9aa2ac")
    K.rect(x + 1, y - h + 1, 2, h - 1, "d4dae0"); K.rect(x + w - 3, y - h + 1, 2, h - 1, "6a727c")
    K.rect(x - 1, y - h - 1, w + 2, 2, "6a727c"); K.rect(x + w // 2 - 2, y - h - 3, 4, 2, "5a6068")
    K.rect(x - 2, y - h + 3, 2, 2, "5a6068"); K.rect(x + w, y - h + 3, 2, 2, "5a6068")
  end
  function G.basket(K, x, y, w, h, fill)
    K.rect(x, y - h, w, h, "5a3e2a")
    for j = 0, h - 2 do for i = 0, w - 2 do K.px(x + 1 + i, y - h + 1 + j, ((i + j) % 3 == 0) and "8a6244" or "b08a5a") end end
    K.rect(x, y - h, w, 1, "7a5638")
    if fill then fill(K, x, y - h, w) end
  end
  local function veg_cabbage(K, x, y, w) for i = 0, w // 5 do ball(K, x + 3 + i * 5, y - 1, 3, "8ac860", "d8f0a0"); K.px(x + 3 + i * 5, y, "5a9a40") end end
  local function veg_chili(K, x, y, w) for i = 1, w - 2, 2 do K.px(x + i, y - 1 - i % 3, "d8302c"); K.px(x + i, y - i % 3, "a82024"); K.px(x + i + 1, y - 2 - i % 2, "e85040") end end
  local function veg_tomato(K, x, y, w) for i = 0, w // 4 do ball(K, x + 3 + i * 4, y - 1, 2, "e0483c", "ff9080") end end
  local function veg_carrot(K, x, y, w) for i = 1, w - 3, 3 do K.line(x + i, y, x + i + 1, y - 5, "f08a2c"); K.px(x + i + 1, y - 6, "4a9a3a"); K.px(x + i, y - 6, "6ac05a") end end
  local function veg_greens(K, x, y, w) for i = 0, w - 1 do K.px(x + i, y - (i * 7) % 4, "4a9a3a"); K.px(x + i, y - 1 - (i * 5) % 4, "7ac860"); K.px(x + i, y, "3c7a36") end end
  G.veg = { veg_cabbage, veg_chili, veg_tomato, veg_carrot, veg_greens }
  function G.fish(K, x, y, w)
    K.rect(x, y - 3, w, 3, "9ab4c8"); K.rect(x, y - 3, w, 1, "dff0f8"); K.rect(x, y, w, 1, "5a7088")
    for i = 0, w // 9 do
      local fx = x + 1 + i * 9
      K.oval(fx + 3, y - 5, 4, 1.8, "8a9cb4"); K.oval(fx + 3, y - 4.5, 3.4, 1, "dfe8f0")
      K.px(fx, y - 5, "2a2230"); K.rect(fx + 6, y - 6, 2, 3, "6a7c94"); K.px(fx + 1, y - 6, "ffffff")
    end
  end
  function G.jars(K, x0, x1, y)
    local cols = { "e8b838", "d8486a", "8ac860", "f4e0b0" }
    local n = 0
    for x = x0, x1 - 8, 10 do
      n = n + 1
      K.rect(x, y - 12, 8, 12, "c8dce0", 0.6); K.rect(x, y - 12, 8, 12, cols[n % 4 + 1], 0.5)
      K.rect(x + 1, y - 11, 1, 10, "ffffff", 0.5); K.rect(x - 1, y - 14, 10, 2, "8a6a4a"); K.rect(x, y - 15, 8, 1, "a88a5a")
      K.rect(x, y, 8, 1, "5a4a3a")
    end
  end
  function G.sacks(K, x0, x1, y)
    local n = 0
    for x = x0, x1 - 14, 16 do
      n = n + 1
      K.oval(x + 7, y - 7, 8, 7.4, "5a4a38"); K.oval(x + 7, y - 7, 7, 6.4, n % 2 == 0 and "d8c090" or "c8a870")
      K.px(x + 4, y - 11, "f4e8c0"); K.rect(x + 5, y - 15, 5, 3, "8a7a58"); K.rect(x + 4, y - 14, 7, 1, "5a4a38")
      K.px(x + 3, y - 6, "a08858"); K.px(x + 11, y - 4, "a08858")
    end
  end
  function G.buckets(K, x0, x1, y)
    local cols = { "d8484a", "4a78c8", "e8b838", "58a858" }
    local n = 0
    for x = x0, x1 - 10, 12 do
      n = n + 1
      local c = cols[n % 4 + 1]
      K.rect(x, y - 11, 10, 11, mix(c, "000000", 0.4)); K.rect(x + 1, y - 10, 8, 10, c)
      K.rect(x + 1, y - 10, 2, 10, mix(c, "ffffff", 0.35)); K.rect(x - 1, y - 12, 12, 2, mix(c, "ffffff", 0.2))
    end
  end

  ---------------------------------------------------------------- stalls
  local function board_text(K, x, y, w, h, text, fg, bg)
    board(K, x, y, w, h, bg)
    K.rect(x, y, 1, h, mix(bg, "000000", 0.35)); K.rect(x + w - 1, y, 1, h, mix(bg, "000000", 0.35))
    if huruf.lebar(text) + 4 <= w then huruf.tengah(K, x + w // 2, y + (h - 7) // 2, text, fg, mix(bg, "000000", 0.5))
    else K.word3(x + (w - (#text * 4 - 1)) // 2, y + (h - 5) // 2, text, fg) end
  end

  -- o: width, height, roof ("tile" or "tarp"), roof depth, colours, sign {text, fg, bg},
  -- wall colour, shelves (function), lamps (list of x), hang (function drawn from the eave)
  local function stall_back(name, o)
    piece(name, o.w, o.h, function(K)
      local W, H = o.w, o.h
      local roofH = o.roof_h or 24
      local signH = o.sign and 13 or 0
      -- The back wall, shaded as an inside is.
      for y = roofH, H - 1 do
        for x = 4, W - 5 do
          local c = o.wall or "3b2a2e"
          if (x - 4) % 6 == 0 then c = mix(c, "ffffff", 0.07) end
          if (x * 5 + y * 3) % 13 == 0 then c = mix(c, "000000", 0.2) end
          c = mix(c, "000000", 0.25 * (y - roofH) / math.max(1, H - roofH))
          K.px(x, y, c)
        end
      end
      -- Shelves, two of them, with whatever the stall keeps.
      if o.shelves then
        for k, sy in ipairs({ roofH + signH + 16, roofH + signH + 33 }) do
          if sy < H - 22 then
            board(K, 5, sy, W - 10, 2, WOOD[2])
            o.shelves(K, 7, W - 8, sy, k)
          end
        end
      end
      post(K, 1, roofH - 2, H - 1); post(K, W - 4, roofH - 2, H - 1)
      -- The roof.
      if o.roof == "tarp" then tarp(K, 0, W - 1, 3, roofH - 4, o.c1, o.c2) else roof_tile(K, 0, W - 1, 4, roofH - 5, o.tint) end
      board(K, 0, roofH - 1, W, 2, WOOD[2])
      if o.sign then
        K.px(8, roofH + 1, WOOD[1]); K.px(W - 9, roofH + 1, WOOD[1])
        board_text(K, 6, roofH + 1, W - 12, signH - 1, o.sign[1], o.sign[2], o.sign[3])
      end
      if o.hang then o.hang(K, roofH + signH) end
      if o.utensils then
        -- A rail under the sign with ladles, strainers and a kettle hung from it.
        local ry = roofH + signH + 5
        K.rect(6, ry, W - 12, 1, WOOD[3])
        for x = 12, W - 14, 11 do
          local kind = (x // 11) % 3
          K.line(x, ry + 1, x, ry + 5, "8a8e96")
          if kind == 0 then K.rect(x - 2, ry + 6, 5, 3, "b8bcc4"); K.px(x - 2, ry + 6, "e8ecf0")
          elseif kind == 1 then K.oval(x, ry + 8, 3, 3, "8a8e96"); K.oval(x, ry + 8, 2, 2, "3a3a40")
          else K.rect(x - 1, ry + 6, 3, 6, "8a6a3a"); K.px(x, ry + 12, "5a4a2a") end
        end
      end
      for _, lx in ipairs(o.lamps or {}) do lampion(K, lx, roofH + signH + 2, o.lamp_a or "d8402c", "f4c84a") end
      K.rect(0, H - 1, W, 1, "000000", 0.25)
    end)
  end

  -- The counter: its top 18 rows above the foot, goods above it, a front of planks or a cloth skirt.
  local function counter(name, o)
    piece(name, o.w, o.h or 40, function(K)
      local W, H = o.w, o.h or 40
      local top = H - 18
      for y = top + 3, H - 1 do
        for x = 0, W - 1 do
          local c
          if o.skirt then
            c = ((x // 5) % 2 == 0) and o.skirt[1] or o.skirt[2]
            if y == top + 3 then c = mix(c, "ffffff", 0.2) end
            if (y - top) % 4 == 0 then c = mix(c, "000000", 0.12) end
          else
            c = WOOD[2 + (x // 7 + 1) % 2]
            if x % 7 == 0 then c = WOOD[1] end
            if (x * 3 + y) % 17 == 0 then c = mix(c, "000000", 0.25) end
          end
          K.px(x, y, c)
        end
      end
      board(K, 0, top, W, 3, WOOD[4])
      K.rect(0, top + 3, W, 1, "000000", 0.3)
      K.rect(0, H - 1, W, 1, "000000", 0.35)
      if o.goods then o.goods(K, 3, W - 4, top) end
    end)
  end

  local function trays(kinds)
    return function(K, x0, x1, y)
      local x = x0
      for _, k in ipairs(kinds) do
        if x + 20 > x1 + 1 then break end
        G[k](K, x, y); x = x + 23
      end
    end
  end

  -- Batik: the big stall named for the coast of Arunika and a second one under a tarp.
  stall_back("kios_batik_b", { w = 156, h = 104, roof = "tile", roof_h = 26, wall = "3a2a30", lamps = { 16, 140 },
    sign = { "BATIK PESISIR ARUNIKA", "f4d86a", "5a2a22" }, shelves = function(K, x0, x1, y, k) G.batik(K, x0 + (k * 4) % 6, x1, y) end })
  counter("meja_batik_b", { w = 156, h = 40, skirt = { "3c5a9e", "e8e0d0" }, goods = function(K, x0, x1, y) G.batik(K, x0 + 2, x1, y) end })
  stall_back("kios_batik_a", { w = 128, h = 96, roof = "tarp", roof_h = 22, c1 = "3c5a9e", c2 = "ece6d8", wall = "40303a",
    shelves = function(K, x0, x1, y) G.batik(K, x0, x1, y) end, lamps = { 14 } })
  counter("meja_batik_a", { w = 128, h = 40, skirt = { "a8384c", "ece6d8" }, goods = function(K, x0, x1, y) G.batik(K, x0 + 4, x1, y) end })

  -- Pasar snacks: two stalls with the dishes laid out on leaves.
  stall_back("kios_jajan_a", { utensils = true, w = 112, h = 92, roof = "tarp", roof_h = 22, c1 = "c8383c", c2 = "ece6d8", wall = "3a2c2e",
    sign = { "JAJANAN PASAR", "fff4d8", "8a3a2a" }, lamps = { 12, 98 } })
  counter("meja_jajan_a", { w = 112, h = 40, skirt = { "58a858", "f0e8d4" }, goods = trays({ "klepon", "cenil", "getuk", "wajik" }) })
  stall_back("kios_jajan_b", { utensils = true, w = 108, h = 88, roof = "tile", roof_h = 22, tint = "e8b078", wall = "3a2e2a",
    sign = { "SERABI APEM", "fff4d8", "5a3a2a" }, lamps = { 12, 94 }, lamp_a = "e8a838" })
  counter("meja_jajan_b", { w = 108, h = 40, skirt = { "e8b838", "f0e8d4" }, goods = trays({ "apem", "serabi", "onde", "lapis" }) })

  -- Meals: megono, tauto, garang asem and nasi uwet, each at its own stall with pots on the counter.
  local function pots(K, x0, x1, y)
    G.panci(K, x0 + 4, y, 22, 14); G.panci(K, x0 + 30, y, 18, 11)
    for x = x0 + 56, x1 - 14, 14 do G.basket(K, x, y, 12, 8, function(K2, bx, by, bw) K2.rect(bx + 1, by - 2, bw - 2, 3, "f4ecd0"); K2.rect(bx + 2, by - 3, bw - 4, 2, "8ac860") end) end
  end
  stall_back("kios_megono", { utensils = true, w = 118, h = 94, roof = "tile", roof_h = 22, wall = "34282c", sign = { "NASI MEGONO", "fff4d8", "3a5a38" }, lamps = { 12, 104 } })
  counter("meja_megono", { w = 118, h = 40, skirt = { "6a9a48", "f0e8d4" }, goods = pots })
  stall_back("kios_tauto", { utensils = true, w = 108, h = 90, roof = "tarp", roof_h = 22, c1 = "3c8a6a", c2 = "ece6d8", wall = "34282c", sign = { "TAUTO", "fff4d8", "2a4a3c" }, lamps = { 12 } })
  counter("meja_tauto", { w = 108, h = 40, skirt = { "3c8a6a", "ece6d8" }, goods = function(K, x0, x1, y)
    G.panci(K, x0 + 6, y, 24, 16); G.panci(K, x0 + 40, y, 20, 12); K.rect(x0 + 70, y - 4, 22, 4, "d8c090")
    for i = 0, 3 do ball(K, x0 + 74 + i * 5, y - 7, 3, "f4ecd0", "ffffff") end end })
  stall_back("kios_garang", { utensils = true, w = 104, h = 88, roof = "tile", roof_h = 22, tint = "c87858", wall = "34282c", sign = { "GARANG ASEM", "fff4d8", "5a3a22" }, lamps = { 14, 90 }, lamp_a = "e8a838" })
  counter("meja_garang", { w = 104, h = 40, goods = function(K, x0, x1, y)
    G.panci(K, x0 + 4, y, 26, 16)
    for i = 0, 2 do G.basket(K, x0 + 40 + i * 18, y, 14, 9, function(K2, bx, by, bw) K2.rect(bx + 1, by - 4, bw - 2, 5, "5a9a3c"); K2.rect(bx + 3, by - 5, bw - 6, 2, "e8d070") end) end end })
  stall_back("kios_uwet", { utensils = true, w = 100, h = 86, roof = "tarp", roof_h = 22, c1 = "8a5a3a", c2 = "ece6d8", wall = "34282c", sign = { "NASI UWET", "fff4d8", "4a3022" }, lamps = { 12 } })
  counter("meja_uwet", { w = 100, h = 40, skirt = { "8a5a3a", "d8c090" }, goods = function(K, x0, x1, y)
    G.panci(K, x0 + 4, y, 22, 14)
    for i = 0, 3 do K.rect(x0 + 34 + i * 14, y - 6, 12, 6, "3c7a36"); K.rect(x0 + 35 + i * 14, y - 5, 10, 3, "6a5a4a"); K.px(x0 + 36 + i * 14, y - 6, "8ac860") end end })

  -- Daily goods: vegetables, fish and the little shop that sells the rest.
  stall_back("kios_sayur", { w = 124, h = 88, roof = "tarp", roof_h = 22, c1 = "58a858", c2 = "ece6d8", wall = "34302c", sign = { "SAYUR", "fff4d8", "3a5a30" },
    hang = function(K, y)
      for i = 0, 3 do
        local x = 14 + i * 26
        K.rect(x, y, 1, 4, "5a4a2a")
        for k = 0, 5 do K.px(x - 1 + k % 3, y + 4 + k // 3 * 2, "5aa04a"); K.px(x + k % 2, y + 5 + k // 2, "8ac860") end
      end
    end })
  counter("meja_sayur", { w = 124, h = 40, goods = function(K, x0, x1, y)
    local n = 0
    for x = x0, x1 - 18, 20 do n = n + 1; G.basket(K, x, y, 18, 9, G.veg[n % 5 + 1]) end end })
  stall_back("kios_ikan", { w = 104, h = 86, roof = "tarp", roof_h = 22, c1 = "3c78b8", c2 = "ece6d8", wall = "2c3238", sign = { "IKAN", "fff4d8", "2a4a68" }, lamps = { 14 } })
  counter("meja_ikan", { w = 104, h = 40, skirt = { "3c78b8", "ece6d8" }, goods = function(K, x0, x1, y) G.fish(K, x0 + 2, y, 44); G.fish(K, x0 + 52, y, 40) end })
  stall_back("kios_harian", { w = 116, h = 92, roof = "tile", roof_h = 22, tint = "a89078", wall = "36302e", sign = { "TOKO MAKMUR", "fff4d8", "5a4a2a" }, lamps = { 12 },
    shelves = function(K, x0, x1, y, k) if k == 1 then G.jars(K, x0, x1, y) else G.buckets(K, x0, x1, y) end end })
  counter("meja_harian", { w = 116, h = 40, goods = function(K, x0, x1, y) G.sacks(K, x0, x0 + 50, y); G.jars(K, x0 + 56, x1, y) end })

  -- The workshop: an open veranda under tiles, a work table and a stove, cloth drying outside.
  stall_back("sanggar", { w = 196, h = 100, roof = "tile", roof_h = 28, wall = "3a2c30", lamps = { 18, 176 }, lamp_a = "e8a838",
    sign = { "SANGGAR BATIK", "f4d86a", "4a2a22" },
    shelves = function(K, x0, x1, y) G.batik(K, x0 + 4, x1 - 40, y) end })
  piece("meja_canting", 60, 40, function(K)
    K.rect(2, 12, 2, 28, WOOD[2]); K.rect(30, 12, 2, 28, WOOD[2])
    K.rect(0, 6, 36, 2, WOOD[3])
    batik.kain(K, 4, 8, 26, 18, "liong", true)
    K.line(14, 6, 24, 2, WOOD[4]); K.rect(24, 1, 3, 3, "8a6a3a"); K.px(27, 4, "2a2a30")
    K.rect(40, 16, 14, 4, "4a4a50"); K.rect(41, 20, 12, 14, "6a6e76"); K.rect(41, 20, 2, 14, "9aa0a8")
    K.rect(42, 12, 12, 5, "8a6a3a"); K.rect(43, 13, 10, 2, "e8d070")
    K.rect(38, 34, 18, 6, "5a5a60"); K.rect(40, 36, 14, 2, "e8783c")
    K.rect(39, 39, 16, 1, "000000", 0.3)
  end)
  piece("tiang_jemur", 100, 86, function(K)
    -- Two bamboo uprights and a pole across them, where the finished cloth is hung to dry.
    for _, x in ipairs({ 3, 94 }) do
      for y = 0, 85 do K.px(x, y, "b8a060"); K.px(x + 1, y, "8a7a44"); if y % 18 == 0 then K.rect(x - 1, y, 4, 1, "5a4a2a") end end
    end
    for x = 2, 97 do K.px(x, 8, "c8b070"); K.px(x, 9, "8a7a44") end
    K.rect(0, 85, 100, 1, "000000", 0.25)
  end)
  for i, name in ipairs({ "semen", "liong", "jlamprang", "encim" }) do
    piece("kain_jemur_" .. i, 24, 46, function(K) batik.kain(K, 0, 0, 24, 46, name, true) end)
  end

  ---------------------------------------------------------------- cloth that sways
  for _, n in ipairs(batik.NAMES) do
    piece("kain_" .. n, 18, 36, function(K) batik.kain(K, 0, 0, 18, 36, n, true); K.rect(0, 0, 18, 1, WOOD[2]) end)
  end
  piece("kain_pagisore", 18, 36, function(K) batik.kain(K, 0, 0, 18, 36, "pagisore", true); K.rect(0, 0, 18, 1, WOOD[2]) end)
  piece("tiang_kain", 150, 10, function(K)
    K.rect(0, 0, 150, 2, "c8b070"); K.rect(0, 2, 150, 1, "8a7a44")
    for x = 0, 149, 30 do K.rect(x, 0, 2, 10, WOOD[2]) end
  end)

  ---------------------------------------------------------------- the gate
  piece("gerbang", 132, 112, function(K)
    -- Two stout posts, a heavy beam, a board with the name, a small tiled roof and carved ends.
    post(K, 6, 22, 111); post(K, 123, 22, 111)
    K.rect(2, 80, 10, 3, WOOD[3]); K.rect(120, 80, 10, 3, WOOD[3])
    K.line(9, 60, 24, 44, WOOD[3]); K.line(10, 60, 25, 44, WOOD[2]); K.line(122, 60, 107, 44, WOOD[3]); K.line(121, 60, 106, 44, WOOD[2])
    board(K, 4, 40, 124, 5, WOOD[3]); K.rect(4, 45, 124, 1, WOOD[1])
    -- The name: gold letters on a dark board, framed.
    K.rect(20, 14, 92, 26, WOOD[1]); K.rect(21, 15, 90, 24, "4a2e24")
    K.rect(21, 15, 90, 1, WOOD[4]); K.rect(21, 38, 90, 1, "2a1a14")
    huruf.tengah(K, 66, 18, "PASAR", "f4d86a", "1a0e0a")
    huruf.tengah(K, 66, 28, "ARUNIKA", "f4d86a", "1a0e0a")
    for _, x in ipairs({ 23, 108 }) do K.px(x, 17, "d8a032"); K.px(x, 36, "d8a032") end
    -- The roof over the sign, in tiles, its ridge ending in small horns.
    roof_tile(K, 14, 118, 4, 11)
    K.line(14, 3, 11, -1, "8a3f2e"); K.line(118, 3, 121, -1, "8a3f2e")
    K.rect(1, 38, 4, 7, WOOD[3]); K.rect(127, 38, 4, 7, WOOD[3])
    lampion(K, 24, 50, "d8402c", "f4c84a"); lampion(K, 108, 50, "d8402c", "f4c84a")
    K.rect(0, 111, 132, 1, "000000", 0.25)
  end)

  ---------------------------------------------------------------- the houses behind
  local function house(name, w, h, wall, trim, roof_tint)
    piece(name, w, h, function(K)
      local roofH = 26
      -- Scattered by place rather than by the sheet's dice, so the other pieces stay as they are.
      local function spot(x, y) return (x * 73 + y * 151 + x * y * 7 + w) % 97 end
      for y = roofH, h - 1 do for x = 3, w - 4 do
        local c = wall
        if spot(x // 3, y // 2) < 12 then c = mix(wall, "ffffff", 0.14) elseif spot(x // 4, y // 2) > 84 then c = mix(wall, "6a5238", 0.13) end
        -- Damp climbing from the ground, shade under the eaves and on the far side.
        local damp = y - (h - 13 + spot(x // 2, 1) % 7)
        if damp > 0 and (damp > 4 or (x + y) % 2 == 0) then c = mix(c, "5a6448", 0.3) end
        if y < roofH + 7 then c = mix(c, "3a2838", 0.34 - (y - roofH) * 0.04) end
        if x > w - 10 then c = mix(c, "3a2838", 0.14) elseif x < 6 then c = mix(c, "ffffff", 0.12) end
        K.px(x, y, c)
      end end
      -- Bricks where the plaster fell off.
      local function bare(cx, cy, rx, ry)
        for y = cy - ry, cy + ry do for x = cx - rx, cx + rx do
          local e = ((x - cx) / rx) ^ 2 + ((y - cy) / ry) ^ 2 + (spot(x, y) % 10) / 24
          if e <= 1 and x > 3 and x < w - 4 and y < h - 4 then
            local row = (y - roofH) // 3
            local c = ((y - roofH) % 3 == 2 or (x + row % 2 * 3) % 6 == 0) and "8c7460" or ((x // 6 + row) % 3 == 0 and "c07850" or "a85f42")
            K.px(x, y, e > 0.82 and mix(wall, "4a3428", 0.45) or c)
          end
        end end
      end
      bare(13, h - 18, 8, 6); bare(w - 18, h - 14, 10, 5); bare(w // 2 + 17, roofH + 9, 4, 3)
      -- Windows: louvred shutters, a sill, a curtain behind glass that holds a little sky.
      local n = (w - 12) // 26
      for i = 0, n - 1 do
        local x, y = 14 + i * 26 + (w - 12 - n * 26) // 2, roofH + 10
        K.rect(x, y, 14, 20, mix(trim, "000000", 0.25)); K.rect(x, y, 14, 1, mix(trim, "ffffff", 0.25)); K.rect(x, y, 1, 20, mix(trim, "ffffff", 0.12))
        K.rect(x + 1, y + 1, 12, 18, "30404c")
        for j = 1, 18 do K.rect(x + 1, y + j, 12, 1, mix("6f8ea0", "2a3844", j / 18)) end
        if i % 2 == 0 then for j = 1, 12 do local cw = 5 - j // 5; K.rect(x + 1, y + j, cw, 1, "d8c8a4"); K.px(x + 2, y + j, "b09c78"); K.rect(x + 13 - cw, y + j, cw, 1, "c4b28c"); K.px(x + 11, y + j, "9c8864") end
        else K.line(x + 2, y + 12, x + 6, y + 2, "a8c4cc"); K.line(x + 3, y + 12, x + 7, y + 2, "8caab4"); K.rect(x + 9, y + 14, 3, 5, "a85f48"); K.oval(x + 10, y + 12, 2, 2, "5f8a52") end
        K.rect(x + 6, y + 1, 2, 18, trim); K.rect(x + 1, y + 9, 12, 1, trim); K.rect(x + 6, y + 1, 1, 18, mix(trim, "ffffff", 0.2))
        for s = 0, 1 do
          local sx = s == 0 and x - 5 or x + 14
          K.rect(sx, y, 5, 20, mix(trim, "000000", s == 0 and 0.1 or 0.28))
          for j = 1, 18 do if j ~= 9 and j ~= 10 then K.rect(sx + 1, y + j, 3, 1, mix(trim, j % 2 == 0 and "ffffff" or "000000", j % 2 == 0 and (s == 0 and 0.26 or 0.12) or 0.36)) end end
        end
        -- A low house has no room for a sill over its door.
        if h > 88 or math.abs(x + 7 - w // 2) > 16 then K.rect(x - 2, y + 20, 18, 2, mix(wall, "ffffff", 0.35)); K.rect(x - 2, y + 22, 18, 1, mix(wall, "3a2838", 0.45)) end
        -- A rain streak under one end of the sill.
        for j = 0, 9 + spot(i, 3) % 6 do if j % 3 < 2 then K.px(x - 1, y + 23 + j, "5a5040", 0.3) end end
      end
      -- The door: two leaves with sunk panels and a fanlight, a worn step and two pots.
      local m = w // 2
      local top = h > 88 and h - 31 or h - 26
      K.rect(m - 8, top, 16, h - top, "4a3224"); K.rect(m - 8, top, 16, 1, WOOD[4]); K.rect(m - 8, top, 1, h - top - 1, WOOD[3])
      for s = 0, 1 do
        local x = m - 6 + s * 6
        K.rect(x, h - 24, 6, 23, WOOD[3]); K.rect(x, h - 24, 1, 23, WOOD[4]); K.rect(x + 5, h - 24, 1, 23, WOOD[1])
        for _, py in ipairs({ h - 22, h - 12 }) do K.rect(x + 1, py, 4, 8, WOOD[2]); K.rect(x + 1, py, 4, 1, WOOD[1]); K.rect(x + 2, py + 7, 3, 1, WOOD[4]) end
      end
      if h > 88 then
        K.rect(m - 6, h - 29, 12, 4, "e0b468"); K.rect(m - 6, h - 29, 12, 1, "f4d890"); for x = m - 3, m + 4, 3 do K.rect(x, h - 29, 1, 4, WOOD[1]) end
      end
      K.px(m + 1, h - 13, "e0a834"); K.px(m - 2, h - 13, "e0a834")
      K.rect(m - 11, h - 3, 22, 3, "a89c8c"); K.rect(m - 11, h - 3, 22, 1, "d0c6b4")
      for _, x in ipairs({ m - 17, m + 12 }) do
        K.rect(x, h - 8, 7, 7, "a85f48"); K.rect(x, h - 8, 7, 1, "d08a64"); K.rect(x + 5, h - 7, 2, 6, "7e4238")
        for l = -3, 3 do K.line(x + 3, h - 9, x + 3 + l * 2, h - 19 + math.abs(l) * 2, l % 2 == 0 and "4f7a48" or "7fa860") end
      end
      -- A downpipe at the corner, its brackets, and grass along the foot.
      K.rect(w - 8, roofH, 3, h - roofH - 3, "8a8478"); K.rect(w - 8, roofH, 1, h - roofH - 3, "b8b2a4"); K.rect(w - 6, roofH, 1, h - roofH - 3, "5c564e")
      for y = roofH + 10, h - 10, 18 do K.rect(w - 9, y, 5, 2, "5c564e") end
      for x = 4, w - 5 do if spot(x, 5) < 34 and math.abs(x - m) > 11 then local t = 1 + spot(x, 9) % 3; K.rect(x, h - 1 - t, 1, t, spot(x, 2) % 2 == 0 and "5f8a46" or "40683a") end end
      roof_tile(K, 0, w - 1, 3, roofH - 4, roof_tint)
      K.rect(0, h - 1, w, 1, "000000", 0.2)
    end)
  end
  house("rumah_a", 124, 92, "e4cfa0", "6a4a34", nil)
  house("rumah_b", 104, 84, "c8d0b0", "5a4234", "d8a078")
  house("rumah_c", 144, 96, "e8d8b8", "4a5a6a", "b08868")

  ---------------------------------------------------------------- small things
  piece("peti", 28, 20, function(K)
    for j = 0, 19 do for i = 0, 27 do K.px(i, j, ((j // 5) % 2 == 0) and WOOD[3] or WOOD[2]) end end
    for j = 0, 19, 5 do K.rect(0, j, 28, 1, WOOD[1]) end
    K.rect(1, 1, 26, 1, "ffffff", 0.2); K.rect(0, 19, 28, 1, "000000", 0.35)
    for i = 0, 3 do ball(K, 4 + i * 6, 1, 3, ({ "e8783c", "e0483c", "f4d84a", "8ac860" })[i + 1]) end
  end)
  piece("keranjang", 24, 24, function(K)
    G.basket(K, 0, 22, 24, 14, function(K2, bx, by, bw)
      K2.rect(bx + 1, by - 5, bw - 2, 6, "d8a838")
      for i = 0, 4 do ball(K2, bx + 4 + i * 4, by - 5, 2, "f0c040", "fff0a0") end
    end)
    K.rect(0, 23, 24, 1, "000000", 0.3)
  end)
  piece("gerobak", 64, 44, function(K)
    -- A handcart with a canopy of striped cloth and a big spoked wheel.
    K.rect(4, 22, 52, 14, WOOD[2]); K.rect(4, 22, 52, 2, WOOD[4]); K.rect(4, 35, 52, 1, WOOD[1])
    for x = 8, 52, 9 do K.rect(x, 24, 1, 11, WOOD[1]) end
    K.rect(2, 8, 2, 28, WOOD[3]); K.rect(54, 8, 2, 28, WOOD[3])
    tarp(K, 0, 59, 4, 8, "c8383c", "ece6d8")
    K.line(56, 30, 63, 20, WOOD[3]); K.line(57, 30, 63, 21, WOOD[2])
    local cx = 14
    for a = 0, 47 do local t = a * math.pi / 24; K.px(math.floor(cx + math.cos(t) * 8 + 0.5), math.floor(34 + math.sin(t) * 8 + 0.5), "2a2230") end
    for k = 0, 3 do local t = k * math.pi / 4; K.line(cx - math.cos(t) * 7, 34 - math.sin(t) * 7, cx + math.cos(t) * 7, 34 + math.sin(t) * 7, "b8b0a0") end
    K.rect(cx - 1, 33, 3, 3, "6a6258")
    G.batik(K, 8, 50, 22)
  end)
  piece("papan_info", 44, 44, function(K)
    K.rect(20, 36, 4, 8, WOOD[2])
    K.rect(0, 0, 44, 38, WOOD[1]); K.rect(1, 1, 42, 36, "e8dcc0"); K.rect(1, 1, 42, 1, "ffffff", 0.3)
    for k, n in ipairs(batik.NAMES) do
      local x, y = 3 + ((k - 1) % 3) * 13, 4 + ((k - 1) // 3) * 16
      batik.kain(K, x, y, 11, 13, n, false)
      K.rect(x - 1, y - 1, 13, 1, WOOD[1]); K.rect(x - 1, y + 13, 13, 1, WOOD[1]); K.rect(x - 1, y - 1, 1, 15, WOOD[1]); K.rect(x + 11, y - 1, 1, 15, WOOD[1])
    end
    K.rect(0, 43, 44, 1, "000000", 0.25)
  end)
  piece("bendera", 20, 78, function(K)
    K.rect(1, 0, 2, 78, "8a7a50"); K.rect(1, 0, 1, 78, "b8a870")
    for y = 2, 26 do for x = 3, 18 do
      local c = (y < 14) and "d8302c" or "f4f0e8"
      if (x + y // 3) % 5 == 0 then c = mix(c, "000000", 0.12) end
      K.px(x, y, c)
    end end
    K.rect(0, 77, 4, 1, "000000", 0.3)
  end)
  piece("pisang", 64, 72, function(K)
    -- A banana plant: a thick pseudo-stem and broad leaves that arch over.
    for y = 30, 71 do for x = 28, 35 do K.px(x, y, (x < 31) and "8ab058" or ((x < 33) and "6a9a44" or "4a7a34")) end end
    K.rect(27, 71, 9, 1, "000000", 0.25)
    local function frond(x0, y0, dx, dy, len, lit)
      for t = 0, len do
        local u = t / len
        local x = x0 + dx * t + (u * u) * (dx > 0 and 1 or -1) * 6
        local y = y0 + dy * t + (u * u) * 16
        local half = math.floor(math.sin(u * math.pi) * 5 + 1)
        for k = -half, half do
          local c = (k == 0) and "c8e07a" or (((t + k) % 5 == 0) and "3c7a36" or (lit and "6aa845" or "4a8a3a"))
          if math.abs(k) == half then c = "2c5a2c" end
          K.px(x, y + k, c)
        end
      end
    end
    frond(31, 30, -1.4, -0.6, 26, true); frond(32, 30, 1.4, -0.6, 26, false)
    frond(31, 30, -1.0, -1.0, 24, true); frond(32, 30, 1.0, -1.0, 24, false); frond(32, 28, 0.1, -1.2, 22, true)
  end)

  ---------------------------------------------------------------- ground
  -- 256 wide and the same at both ends: warm paving stones with moss in the joints.
  piece("paving", 256, 34, function(K)
    for y = 0, 33 do for x = 0, 255 do
      local row = y // 8
      local off = (row % 2) * 12
      local cell = (x + off) // 24
      local h = (cell * 37 + row * 53) % 7
      local c = ({ "9a8672", "a89480", "8e7a68", "a4907a", "968270", "b09c84", "8a7662" })[h + 1]
      if (x + off) % 24 == 0 or y % 8 == 0 then c = "5a4a40" end
      if y < 3 then c = mix(c, "c8b090", 0.4) end
      if (x * 5 + y * 9) % 23 == 0 then c = mix(c, "000000", 0.12) end
      K.px(x, y, c)
    end end
    for i = 1, 40 do local x, y = 8 + rnd(240), 4 + rnd(28); K.px(x, y, "6a8a48", 0.8); K.px(x + 1, y, "4a6a38", 0.7) end
  end)

  return out
end
