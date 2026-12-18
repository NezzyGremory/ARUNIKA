-- The animals of the mountain path: a rabbit that sits, sniffs and bounds in eight frames, a
-- macaque that sits on a branch and leaps in four, a bird in flight and a falling leaf. The
-- rabbit and the leaping macaque are posed from a few shapes, so frames stay on model.
return function(canvas, out)
  local function lukis(name, rows, pal)
    local K = canvas(#rows[1], #rows)
    for j, row in ipairs(rows) do
      assert(#row == #rows[1], name .. " row " .. j)
      for i = 1, #row do local c = pal[row:sub(i, i)]; if c then K.px(i - 1, j - 1, c) end end
    end
    out[#out + 1] = { name, K }
  end

  local function sketsa(W, H, line)
    local S, px = {}, {}
    local function dot(x, y, c)
      x, y = math.floor(x + .5), math.floor(y + .5)
      if x >= 1 and y >= 1 and x < W - 1 and y < H then px[y * W + x] = c end
    end
    S.dot = dot
    function S.oval(cx, cy, rx, ry, c)
      for y = math.floor(cy - ry), math.ceil(cy + ry) do for x = math.floor(cx - rx), math.ceil(cx + rx) do
        if ((x - cx) / rx) ^ 2 + ((y - cy) / ry) ^ 2 <= 1 then dot(x, y, c) end
      end end
    end
    function S.limb(x0, y0, x1, y1, r, c)
      for s = 0, 24 do
        local t = s / 24
        local x, y = x0 + (x1 - x0) * t, y0 + (y1 - y0) * t
        if r < 1 then dot(x, y, c) else S.oval(x, y, r, r, c) end
      end
    end
    function S.done(name, after)
      local K = canvas(W, H)
      for y = 0, H - 1 do for x = 0, W - 1 do
        local c = px[y * W + x]
        if c then K.px(x, y, c)
        elseif px[y * W + x - 1] or px[y * W + x + 1] or px[(y - 1) * W + x] or px[(y + 1) * W + x] then K.px(x, y, line) end
      end end
      if after then after(K) end
      out[#out + 1] = { name, K }
    end
    return S
  end

  -- Rabbit, facing right. body: centre and radii; head: centre; ear: lean; legs: paw points.
  local function kelinci(n, q)
    local S = sketsa(30, 24, "4a3c3c")
    local bx, by, rx, ry = q[1], q[2], q[3], q[4]
    local hx, hy, lean = q[5], q[6], q[7]
    local rear, front = q[8], q[9]
    S.limb(bx - rx * .45, by + ry * .3, rear[1], rear[2], 1.4, "d0c2b8")
    S.limb(bx + rx * .55, by + ry * .3, front[1], front[2], 1.1, "d0c2b8")
    S.limb(hx - 1, hy - 3, hx - 2 + math.sin(lean - .22) * 8, hy - 3 - math.cos(lean - .22) * 8, 1.2, "d0c2b8")
    S.oval(bx, by, rx, ry, "f8f2ea")
    S.oval(bx + rx * .1, by + ry * .55, rx * .75, ry * .4, "e2d6cc")
    S.oval(bx - rx * .5, by + ry * .15, rx * .48, ry * .7, "f8f2ea")
    S.oval(bx - rx - .5, by - ry * .25, 2.1, 2.1, "ffffff")
    S.oval(hx, hy, 4.3, 3.9, "f8f2ea")
    S.limb(hx + 1, hy - 3, hx + 1 + math.sin(lean) * 9, hy - 3 - math.cos(lean) * 9, 1.4, "f8f2ea")
    S.limb(hx + 1 + math.sin(lean) * 2, hy - 3 - math.cos(lean) * 2, hx + 1 + math.sin(lean) * 7.5, hy - 3 - math.cos(lean) * 7.5, .5, "f2a0a8")
    S.done("kelinci_" .. n, function(K)
      local ex, ey = math.floor(hx + 1.6), math.floor(hy - .6)
      if q.kedip then K.px(ex, ey, "4a3c3c"); K.px(ex + 1, ey, "4a3c3c")
      else K.px(ex, ey, "1c1212"); K.px(ex, ey + 1, "1c1212"); K.px(ex + 1, ey + 1, "1c1212"); K.px(ex + 1, ey, "ffffff") end
      K.px(math.floor(hx + 4), math.floor(hy + 1 + (q.hidung or 0)), "f2a0a8")
    end)
  end
  -- 0 sitting, 1 sniffing, 2 ears pricked and blinking, 3 nibbling
  kelinci(0, { 11, 17, 7.5, 5.2, 19, 12, -.25, { 10, 22 }, { 17, 22 } })
  kelinci(1, { 11, 17, 7.6, 5.4, 19.5, 11.4, -.38, { 10, 22 }, { 17, 22 }, hidung = -1 })
  kelinci(2, { 11, 16.6, 7.2, 5.6, 18.6, 10.6, .02, { 10, 22 }, { 17, 22 }, kedip = true })
  kelinci(3, { 11, 16.8, 7.6, 5, 20.5, 16, -.85, { 10, 22 }, { 18, 22 }, hidung = 1 })
  -- 4..11 one bound: gather, push, stretch, rise, float, reach, land, recover
  kelinci(4, { 11, 17.8, 7.8, 4.5, 19.5, 14, -.75, { 10, 22 }, { 17, 22 } })
  kelinci(5, { 12, 15.8, 8.2, 4.5, 20.5, 10.5, -.7, { 6, 22 }, { 19, 19 } })
  kelinci(6, { 13, 13.8, 9, 3.9, 22, 9.6, -1.05, { 2.5, 20 }, { 23, 16 } })
  kelinci(7, { 13, 12.6, 9, 3.8, 22, 9.4, -1.25, { 2, 16.5 }, { 25, 14 } })
  kelinci(8, { 13, 12.4, 8.3, 4.2, 21.5, 9.6, -1.1, { 5, 17 }, { 24, 16 } })
  kelinci(9, { 13, 14.2, 8.2, 4.2, 21.3, 12.2, -.85, { 7.5, 19 }, { 24, 21 } })
  kelinci(10, { 12.5, 17.3, 7.8, 4.6, 20.5, 14.8, -.55, { 10, 21 }, { 21, 22 } })
  kelinci(11, { 11.5, 17.6, 7.4, 4.9, 19.6, 13.2, -.4, { 10, 22 }, { 18, 22 } })

  local M = { o = "2a1a14", d = "5c3a24", b = "8a5a34", l = "b88050", f = "e8b890", p = "c88a70", e = "140c0a", w = "fff4e4" }
  local kepala = {
    "......oooooo........",
    ".....obllllbo.......",
    "....oblllllllbo.....",
    "...fobllffffllbof...",
    "..ffobfffffffffboff.",
    "..fpobfefffffefbopf.",
    "...fobfwffpffwfbof..",
    "....obfffffffffbo...",
    "....odffpooopffdo...",
    ".....odffffffffdo...",
  }
  local kedip = "..fpobfoffffffobopf."
  local badan = {
    "......odbbbbbdo.....",
    ".....obblllllbbo....",
    "....obbllfffllbbo...",
    "...obdbllfffllbdbo..",
    "...obdblfffffllbdbo.",
    "...obobllfffllbobo..",
    "...ofoobllllllbofo..",
    "...offobbbbbbbboffo.",
    "....ooobbdddbbbooo..",
  }
  local ekor = {
    { "....ofbbo..obbfo..d.", "....offo....offo..d.", ".....oo......oo..dd.", "................dd..", "...............dd...", "..............dd....", "..............d.....", "..............dd....", "...............ddd.." },
    { "....ofbbo..obbfo.d..", "....offo....offo.d..", ".....oo......oo.dd..", "...............dd...", "...............d....", "...............d....", "...............d....", "...............dd...", "................dd.." },
    { "....ofbbo..obbfod...", "....offo....offod...", ".....oo......oodd...", "..............dd....", "..............d.....", ".............dd.....", ".............d......", ".............dd.....", "..............dd...." },
    { "....ofbbo..obbfo.d..", "....offo....offo.d..", ".....oo......oo.dd..", "...............dd...", "...............d....", "...............d....", "...............d....", "...............dd...", "................dd.." },
  }
  for n = 1, 4 do
    local rows = {}
    for j, r in ipairs(kepala) do rows[#rows + 1] = (n == 4 and j == 6) and kedip or r end
    for _, r in ipairs(badan) do rows[#rows + 1] = r end
    for _, r in ipairs(ekor[n]) do rows[#rows + 1] = r end
    lukis("monyet_" .. (n - 1), rows, M)
  end

  -- The leap, seen from the side, facing right.
  local function loncat(n, q)
    local S = sketsa(42, 32, "2a1a14")
    local hip, sh, head = q.hip, q.sh, q.head
    for s = 0, 30 do
      local t = s / 30
      S.oval(hip[1] - q.tail[1] * t, hip[2] + q.tail[2] * t + math.sin(t * 3.14) * q.tail[3], .8, .8, "5c3a24")
    end
    S.limb(hip[1], hip[2], q.foot[1] - 1, q.foot[2] - 1, 1.5, "5c3a24")
    S.limb(sh[1], sh[2], q.hand[1] - 1, q.hand[2] - 1, 1.4, "5c3a24")
    S.limb(hip[1], hip[2], sh[1], sh[2], 4.2, "8a5a34")
    S.limb(hip[1] + 1, hip[2] + 2, sh[1] - 1, sh[2] + 2, 1.8, "b88050")
    S.limb(hip[1], hip[2] + 1, q.foot[1], q.foot[2], 1.6, "8a5a34")
    S.oval(q.foot[1], q.foot[2], 1.8, 1.5, "e8b890")
    S.limb(sh[1], sh[2] + 1, q.hand[1], q.hand[2], 1.5, "8a5a34")
    S.oval(q.hand[1], q.hand[2], 1.8, 1.5, "e8b890")
    S.oval(head[1], head[2], 5.2, 5, "8a5a34")
    S.oval(head[1] + 1.8, head[2] + 1, 3.6, 3.6, "e8b890")
    S.oval(head[1] - 2.6, head[2] - .5, 1.8, 2.1, "e8b890")
    S.done("monyet_" .. n, function(K)
      local x, y = math.floor(head[1] + 2.5), math.floor(head[2])
      K.px(x, y, "140c0a"); K.px(x, y + 1, "140c0a"); K.px(x + 2, y, "140c0a"); K.px(x + 2, y + 1, "140c0a")
      K.px(x + 1, y + 3, "c88a70"); K.px(x + 2, y + 3, "c88a70")
      K.px(math.floor(head[1] - 2.6), math.floor(head[2]), "c88a70")
    end)
  end
  loncat(4, { hip = { 15, 24 }, sh = { 23, 20 }, head = { 28, 15 }, foot = { 18, 30 }, hand = { 29, 29 }, tail = { 13, -10, -5 } })
  loncat(5, { hip = { 14, 19 }, sh = { 25, 14 }, head = { 30, 9 }, foot = { 3, 27 }, hand = { 38, 9 }, tail = { 12, -3, 5 } })
  loncat(6, { hip = { 16, 16 }, sh = { 25, 16 }, head = { 30, 12 }, foot = { 14, 25 }, hand = { 35, 22 }, tail = { 14, -9, 3 } })
  loncat(7, { hip = { 17, 17 }, sh = { 24, 20 }, head = { 29, 15 }, foot = { 27, 29 }, hand = { 37, 26 }, tail = { 14, -14, -2 } })

  -- A deer, facing right, twenty frames: eight of walking, six from head up to head in the
  -- grass, six of running. Kinds: stag, doe, young stag, young doe, fawn. Slim, tan, spotted, with a cream belly and dark hooves.
  local function rusa(n, size, tanduk, langkah, tunduk, lari)
    local S = sketsa(60, 56, "2a1510")
    local function X(v) return 27 + (v - 38) * size end
    local function Y(v) return 54 - (70 - v) * size end
    local function limb(a, b, c, d, r, col) S.limb(X(a), Y(b), X(c), Y(d), r * size, col) end
    local function oval(x, y, rx, ry, col) S.oval(X(x), Y(y), rx * size, ry * size, col) end
    local bob = langkah and math.sin(langkah * 2) * .8 or (lari and math.sin(lari) * -2.2 or 0)
    local function kaki(x, shift, col)
      local lx, up = 0, 0
      if langkah then lx = math.sin(langkah + shift) * 6; up = math.max(0, math.cos(langkah + shift)) * 4 end
      if lari then
        -- Fore and hind pairs reach out together and gather together.
        local fore = x > 38 and 1 or -1
        local q = lari + shift * .12
        lx = math.sin(q) * 13 * fore
        up = 3 + (math.sin(q) + 1) * 3.5
      end
      local kx, ky = x + lx * .45, 57 - up * .6
      limb(x, 46 + bob, kx, ky, 1.5, col)
      limb(kx, ky, x + lx, 66 - up, .9, col)
      limb(x + lx, 66.5 - up, x + lx + 1.5, 69 - up, .9, "241210")
    end
    kaki(24, math.pi, "7d431f"); kaki(48, 0, "7d431f")
    oval(36, 41 + bob, 18, 8.5, "b9692c")
    oval(37, 46 + bob, 14, 3.6, "ecd2a6")
    oval(23, 40 + bob, 8, 8.5, "b9692c"); oval(49, 39.5 + bob, 7.5, 9, "b9692c")
    oval(36, 35.5 + bob, 16, 3, "d0853c")
    oval(17, 37 + bob, 3, 4.5, "f8eedc"); oval(16, 33.5 + bob, 2, 3, "8a4a20")
    for _, p in ipairs({ { 24, 36 }, { 30, 34 }, { 36, 36 }, { 42, 34 }, { 28, 40 }, { 40, 40 } }) do
      oval(p[1], p[2] + bob, 1, 1, "f6e3bd")
    end
    kaki(28, 0, "9c5524"); kaki(52, math.pi, "9c5524")
    local e = tunduk * tunduk * (3 - 2 * tunduk)
    local a = .42 + e * 2.13
    local nx, ny = 50, 35 + bob
    local hx, hy = nx + math.sin(a) * 21, ny - math.cos(a) * 21
    limb(nx, ny, hx, hy, 3.8, "b9692c")
    limb(nx + 3, ny + 1, hx + 2, hy + 3, 1.6, "ecd2a6")
    local f = .3 + e * 1.0
    local mx, my = hx + math.cos(f) * 10, hy + math.sin(f) * 10
    oval(hx, hy, 4.8, 4.5, "b9692c")
    limb(hx, hy, mx, my, 2.6, "c87b36")
    oval(mx - 1, my + 1, 2.6, 1.8, "f3dfba")
    limb(hx - 3, hy - 2, hx - 10, hy - 8, 1.6, "8a4a20")
    limb(hx - 5, hy - 3, hx - 8, hy - 6, .6, "f3dfba")
    if tanduk then
      local c = "4f2a2c"
      local tx, ty = hx - 1, hy - 4
      limb(tx, ty, tx - 5, ty - 13, .9, c); limb(tx - 5, ty - 13, tx - 3, ty - 23, .7, c)
      limb(tx - 4, ty - 9, tx - 12, ty - 15, .7, c); limb(tx - 5, ty - 16, tx - 11, ty - 23, .7, c)
      limb(tx + 3, ty, tx + 6, ty - 13, .9, c); limb(tx + 6, ty - 13, tx + 4, ty - 23, .7, c)
      limb(tx + 5, ty - 9, tx + 13, ty - 15, .7, c); limb(tx + 6, ty - 16, tx + 12, ty - 23, .7, c)
    end
    S.done("rusa_" .. n, function(K)
      local ex, ey = math.floor(X(hx + math.cos(f) * 2.5)), math.floor(Y(hy + math.sin(f) * 2.5 - 1))
      K.px(ex, ey, "0e0605"); K.px(ex, ey + 1, "0e0605")
      K.px(math.floor(X(mx + math.cos(f) * 2)), math.floor(Y(my + math.sin(f) * 2)), "0e0605")
    end)
  end
  local jenis = { { .65, true }, { .57, false }, { .51, true }, { .45, false }, { .36, false } }
  for k, j in ipairs(jenis) do
    local base = (k - 1) * 20
    for i = 0, 5 do rusa(base + 14 + i, j[1], j[2], nil, .12, i / 6 * 2 * math.pi) end
    for i = 0, 7 do rusa(base + i, j[1], j[2], i / 8 * 2 * math.pi, 0) end
    for i = 0, 5 do rusa(base + 8 + i, j[1], j[2], nil, i / 5) end
  end

  -- Chickens, facing right. Per kind thirteen frames: standing, four of walking, four down
  -- to the ground for a peck, four of flapping. Kinds: white hen, brown hen, rooster.
  local function ayam(n, C, jago, langkah, patuk, kepak)
    local S = sketsa(32, 30, "3a1c16")
    if C.kecil then
      -- A chick is the same bird drawn small about its feet.
      local k, oval, limb, dot = C.kecil, S.oval, S.limb, S.dot
      local function X(v) return 16 + (v - 15) * k end
      local function Y(v) return 28 - (28 - v) * k end
      S.oval = function(x, y, rx, ry, c) oval(X(x), Y(y), rx * k, ry * k, c) end
      S.dot = function(x, y, c) dot(X(x), Y(y), c) end
      S.limb = function(x0, y0, x1, y1, r, c)
        for s = 0, 16 do
          local t = s / 16
          local x, y = x0 + (x1 - x0) * t, y0 + (y1 - y0) * t
          if r * k < 1 then dot(X(x), Y(y), c) else oval(X(x), Y(y), r * k, r * k, c) end
        end
      end
    end
    local bob = langkah and math.sin(langkah * 2) * .6 or 0
    local e = patuk * patuk * (3 - 2 * patuk)
    local by = 19 + bob
    local function kaki(x, shift)
      local lx, up = 0, 0
      if langkah then lx = math.sin(langkah + shift) * 3; up = math.max(0, math.cos(langkah + shift)) * 2 end
      S.limb(x, by + 4, x + lx, 28 - up, .5, "e8901c")
      S.dot(x + lx + 1, 28 - up, "e8901c"); S.dot(x + lx + 2, 28 - up, "c46c10")
    end
    kaki(13, math.pi)
    local ty = e * -3
    if jago then
      for k = 0, 4 do
        local ex, ey = 2 + k * .7, 7 + k * 2.6 + ty
        S.limb(9, by - 2 + ty * .5, ex + 1, ey - 3, 1.2, C.ekor[k % 2 + 1])
        S.limb(ex + 1, ey - 3, ex - 1, ey + 4, 1, C.ekor[k % 2 + 1])
      end
    else
      S.limb(9, by - 1 + ty * .5, 4, by - 7 + ty, 2.2, C.badan)
      S.limb(8, by + ty * .5, 3, by - 3 + ty, 1.6, C.teduh)
    end
    S.oval(15, by, 8.5, 6, C.badan)
    S.oval(15, by + 3.3, 6.5, 2.5, C.teduh)
    local hx = 22 + e * 3.5
    local hy = by - 9.5 + e * 15
    S.limb(19, by - 3, hx, hy + 1, 3, C.leher)
    S.oval(hx, hy, 3.6, 3.5, C.leher)
    local top = jago and 1.6 or 1.1
    if not C.kecil then
      S.oval(hx - 1.5, hy - 3.8, top, top + .4, "e0231c"); S.oval(hx + .5, hy - 4.5, top, top + .8, "e0231c"); S.oval(hx + 2.3, hy - 3.6, top, top + .2, "e0231c")
      S.oval(hx + 2.5, hy + 3.4, 1.1, jago and 2.2 or 1.6, "c01812")
    end
    S.limb(hx + 3.5, hy + .5, hx + 6, hy + 1.3 + e, .7, "f2a51c")
    if kepak then
      local w = math.sin(kepak)
      S.limb(13, by - 2, 10, by - 2 - w * 10, 2.8, C.sayap)
      S.limb(10, by - 2 - w * 10, 5, by - 2 - w * 13, 1.8, C.sayap)
    else
      S.oval(13.5, by + .3, 5.5, 3.4, C.sayap)
      S.limb(10, by + 2, 8, by + 1, 1, C.teduh)
    end
    kaki(17, 0)
    S.done("ayam_" .. n, function(K)
      local k = C.kecil or 1
      local x, y = math.floor((C.kecil and 16 or 15) + (hx + 1 - 15) * k), math.floor(28 - (29 - hy) * k)
      K.px(x, y, "120808"); K.px(x, y + 1, "120808")
    end)
  end
  local bulu = {
    { badan = "f1ecd8", teduh = "bdb99a", leher = "f8f4e4", sayap = "ddd8bd" },
    { badan = "c98a45", teduh = "8f5a26", leher = "dda05a", sayap = "a96c30" },
    { badan = "8a2f1c", teduh = "4f1c16", leher = "e59326", sayap = "5b2418", ekor = { "123a38", "1f6a5c" } },
    { badan = "ffe25a", teduh = "e8ac22", leher = "fff08a", sayap = "f4c634", kecil = .56 },
  }
  for k, C in ipairs(bulu) do
    local base, jago = (k - 1) * 13, k == 3
    ayam(base, C, jago, nil, 0, nil)
    for i = 0, 3 do ayam(base + 1 + i, C, jago, i / 4 * 2 * math.pi, 0, nil) end
    for i = 0, 3 do ayam(base + 5 + i, C, jago, nil, (i + 1) / 4, nil) end
    for i = 0, 3 do ayam(base + 9 + i, C, jago, nil, 0, i / 4 * 2 * math.pi + .6) end
  end

  local Bd = { o = "1c2438", b = "34486c", w = "e8eef8", y = "f0b040" }
  lukis("burung_0", { "..o.........", "..oo....o...", "...obo.oo...", "....obbo....", "..oobbbbby..", "....owwo....", "............", "............" }, Bd)
  lukis("burung_1", { "............", "............", "..oo...oo...", "...obobo....", "..oobbbbby..", "....owwo....", "............", "............" }, Bd)
  lukis("burung_2", { "............", "............", "............", "....obbo....", "..oobbbbby..", "...obwwbo...", "..oo...oo...", "............" }, Bd)
  lukis("burung_3", { "............", "............", "............", "....obbo....", "..oobbbbby..", "....obbo....", "...obo.oo...", "..oo....o..." }, Bd)

  local daun = {
    { "..ll...", ".lllm..", "lllmmd.", ".lmmdd.", "..mddk.", "....k.." },
    { ".......", "lll....", "llllmm.", ".mmmddk", "...dd..", "......." },
    { "...m...", "..mm...", "..md...", "..dd...", "...d...", "...k..." },
    { "....lll", "..llllm", ".mllmm.", ".dmmd..", "kdd....", "......." },
  }
  local rows = {}
  for j = 1, 6 do rows[j] = daun[1][j] .. daun[2][j] .. daun[3][j] .. daun[4][j] end
  lukis("daun", rows, { l = "c6e64b", m = "7fc433", d = "4f962b", k = "5e3823" })
end
