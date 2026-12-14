-- Gang Kenanga, the lane between the houses beside the school: the arch at its mouth, Bu
-- Sri's little stall, house backs, old brick, the children's wall painting and an iron gate,
-- with the paint, damp and rubbish of a lane nobody looks after. All lettering and pictures
-- on the walls are our own. Never overwrites an existing file.
--   Aseprite.exe -b --script-param dir=<this folder> --script build_gang_kenanga.lua

local DIR = app.params["dir"]
assert(DIR, "pass --script-param dir=<source folder>")

KIT = function(k)
  local hex, px, rect, box, line, disc, text = k.hex, k.px, k.rect, k.box, k.line, k.disc, k.text
  local INK = k.INK
  local WHITE, CREAM, LAMP = hex("f4f4ec"), hex("e9dcc0"), hex("f4d492")
  local LEAF = { hex("1d3a30"), hex("2c5239"), hex("3f7446"), hex("62974e"), hex("94c05e") }
  local state = 7
  local function rnd(n) state = (state * 1103515245 + 12345) % 2147483648; return (state // 65536) % n end
  local function grain(x, y, w, h, c, n) for _ = 1, n do px(x + rnd(w), y + rnd(h), c) end end
  local function shade(x, y, w, h, c)
    for j = 0, h - 1 do for i = 0, w - 1 do
      if j < h // 3 or (j < h * 2 // 3 and (i + j) % 2 == 0) or (i + 2 * j) % 4 == 0 then px(x + i, y + j, c) end
    end end
  end
  -- Rising damp and moss along the foot of a wall.
  local function damp(x, base, w)
    for i = 0, w - 1 do
      local tall = 5 + math.floor(4 * math.sin(i * 0.13) + 3 * math.sin(i * 0.37 + 1)) + rnd(3)
      for j = 0, tall do if (i + j) % 2 == 0 or j < tall // 2 then px(x + i, base - j, hex(j < 2 and "2f4434" or (j < tall // 2 and "4c5c48" or "6c6a5c"))) end end
      if rnd(6) == 0 then px(x + i, base - rnd(5), LEAF[4]) end
    end
  end
  local function bricks(x, y, w, h, tones)
    rect(x, y, w, h, hex(tones[4]))
    for j = 0, h // 5 do
      for i = -1, w // 11 do
        local bx, by = x + i * 11 + (j % 2) * 5, y + j * 5
        local c = hex(tones[1 + rnd(3)])
        for yy = by, math.min(by + 3, y + h - 1) do for xx = math.max(bx, x), math.min(bx + 9, x + w - 1) do
          px(xx, yy, yy == by and rnd(3) == 0 and hex(tones[5]) or c)
        end end
      end
    end
  end
  local RED = { "8c5048", "7c443f", "985a4c", "54343a", "b0705a" }
  -- Old plaster over the brick, with its ragged edge and the shadow it throws.
  local function plaster(x, y, w, h, wall, dark, holes)
    rect(x, y, w, h, hex(wall)); grain(x, y, w, h, hex(dark), w * h // 16)
    for _, b in ipairs(holes) do
      for j = -b[4], b[4] do
        local half = math.floor(b[3] * math.sqrt(1 - (j / (b[4] + 1)) ^ 2)) + rnd(4) - 2
        for i = -half, half do
          local xx, yy = b[1] + i, b[2] + j
          if xx >= x and xx < x + w and yy >= y and yy < y + h then
            local row = yy // 5
            local mortar = yy % 5 == 4 or (xx + row % 2 * 5) % 11 == 10
            local c = mortar and hex(RED[4]) or hex(RED[1 + (row * 3 + (xx + row % 2 * 5) // 11) % 3])
            if j == -b[4] or i <= -half + 1 then c = hex("4a3038") end
            px(xx, yy, c)
          end
        end
      end
    end
    for _ = 1, w // 26 do
      local cx, cy = x + 6 + rnd(w - 12), y + 6 + rnd(h // 2)
      for _ = 1, 9 + rnd(10) do px(cx, cy, hex(dark)); cx = cx + rnd(3) - 1; cy = cy + 1 end
    end
  end
  local function coping(x, y, w)
    rect(x, y, w, 6, hex("a8a09c")); rect(x, y, w, 2, hex("c8c0b8")); rect(x, y + 5, w, 1, hex("6c6468")); line(x, y - 1, x + w - 1, y - 1, INK)
    for i = 0, w // 14 do local lx = x + rnd(w - 4); for _ = 1, 6 do px(lx + rnd(5), y - 1 - rnd(2), LEAF[2 + rnd(3)]) end end
  end
  local function leaves(cx, cy, rx, ry, n)
    for _ = 1, n do
      local a, d = rnd(628) / 100, rnd(100) / 100
      local x, y = math.floor(cx + math.cos(a) * rx * d), math.floor(cy + math.sin(a) * ry * d)
      local t = math.max(1, math.min(5, 3 - math.floor((y - cy) / ry * 2 + 0.5) + rnd(2) - 1))
      rect(x, y, 2 + rnd(2), 1, LEAF[t]); rect(x + 1, y + 1, 2, 1, LEAF[math.max(1, t - 1)])
    end
  end
  local function pot(cx, base, w, h, c, d)
    for j = 0, h - 1 do
      local half = w // 2 - j * 2 // h
      rect(cx - half, base - h + j, half * 2 + 1, 1, hex(j < 2 and c or (j % 4 == 0 and d or c)))
      rect(cx + half - 2, base - h + j, 3, 1, hex(d)); px(cx - half, base - h + j, INK); px(cx + half, base - h + j, INK)
    end
    line(cx - w // 2, base - h, cx + w // 2, base - h, INK); line(cx - w // 2 + 2, base, cx + w // 2 - 2, base, INK)
  end

  -- Spray paint. A letter is strokes in a box 4 wide and 6 high.
  local STROKES = {
    S = { { 4, 1, 2, 0, 0, 1, 1, 3, 3, 3, 4, 5, 2, 6, 0, 5 } }, E = { { 4, 0, 0, 0, 0, 6, 4, 6 }, { 0, 3, 3, 3 } }, N = { { 0, 6, 0, 0, 4, 6, 4, 0 } },
    J = { { 3, 0, 3, 5, 2, 6, 0, 5, 0, 4 } }, A = { { 0, 6, 2, 0, 4, 6 }, { 1, 4, 3, 4 } }, L = { { 0, 0, 0, 6, 4, 6 } }, I = { { 2, 0, 2, 6 } },
    R = { { 0, 6, 0, 0, 3, 0, 4, 1, 3, 3, 0, 3, 4, 6 } }, O = { { 2, 0, 0, 2, 0, 4, 2, 6, 4, 4, 4, 2, 2, 0 } }, W = { { 0, 0, 1, 6, 2, 2, 3, 6, 4, 0 } },
    G = { { 4, 1, 2, 0, 0, 2, 0, 5, 2, 6, 4, 5, 4, 3, 2, 3 } }, K = { { 0, 0, 0, 6 }, { 4, 0, 0, 3, 4, 6 } },
  }
  local clip = { 0, 0, 999, 999 }
  -- How much of the paint is left, 1 to 16.
  local left = 16
  local function put(x, y, c)
    if x >= clip[1] and x < clip[3] and y >= clip[2] and y < clip[4] and (left > 15 or (x * 7 + y * 11 + (x * y) % 5) % 16 < left) then px(x, y, c) end
  end
  local function stroke(points, at, r, c)
    for i = 1, #points - 3, 2 do
      local x0, y0 = at(points[i], points[i + 1]); local x1, y1 = at(points[i + 2], points[i + 3])
      local n = math.max(1, math.ceil(math.max(math.abs(x1 - x0), math.abs(y1 - y0))))
      for t = 0, n do
        local x, y = math.floor(x0 + (x1 - x0) * t / n + 0.5), math.floor(y0 + (y1 - y0) * t / n + 0.5)
        for dy = -r, r do for dx = -r, r do if dx * dx + dy * dy <= r * r + 1 then put(x + dx, y + dy, type(c) == "function" and c(x + dx, y + dy) or c) end end end
      end
    end
  end
  -- o: w, h of a letter, r brush, fill {top, middle, foot}, edge, block, glow, step between letters, drips
  local function piece(word, x, y, o)
    local function each(f)
      for n = 1, #word do
        local wob = ((n * 37) % 7 - 3) * 0.5
        local lean = ((n * 23) % 5 - 2) * 0.06
        f(STROKES[word:sub(n, n)], function(a, b) return x + (n - 1) * o.step + a / 4 * o.w + (3 - b) * lean * 6, y + wob + b / 6 * o.h end)
      end
    end
    local function layer(r, c, dx, dy) each(function(letter, at) for _, l in ipairs(letter) do stroke(l, function(a, b) local u, v = at(a, b); return u + dx, v + dy end, r, c) end end) end
    local wide = #word * o.step + o.r * 2
    for _ = 1, wide * 4 do local a, b = x - 10 + rnd(wide + 14), y - 9 + rnd(o.h + 20); if rnd(3) > 0 then put(a, b, hex(o.glow)) end end
    for i = 4, 1, -1 do layer(o.r + 1, hex(o.block), i, i) end
    layer(o.r + 2, hex(o.edge), 0, 0)
    layer(o.r, function(_, b) local t = (b - y + o.r) / (o.h + o.r * 2); return hex(o.fill[t < 0.36 and 1 or (t < 0.7 and 2 or 3)]) end, 0, 0)
    -- A lick of white where the can went over twice.
    each(function(letter, at) local u, v = at(letter[1][1], letter[1][2]); u, v = math.floor(u), math.floor(v); put(u - 1, v, WHITE); put(u, v - 1, WHITE); put(u - 1, v + 1, WHITE) end)
    for _ = 1, o.drips or 5 do local a = x + rnd(wide - 8); for b = 0, 5 + rnd(12) do put(a, y + o.h + o.r + b, hex(o.block)) end end
  end
  -- A name scrawled in one go. Points in pixels.
  local function tag(points, x, y, c, r) stroke(points, function(a, b) return x + a, y + b end, r or 0, hex(c)) end
  local SCRAWL = {
    { 0, 8, 4, 0, 6, 9, 10, 2, 12, 9, 16, 3, 20, 8, 28, 2, 24, 10, 6, 13, 32, 12 }, { 0, 2, 8, 0, 3, 6, 9, 7, 2, 12, 13, 3, 14, 10, 20, 3, 21, 10, 27, 1 },
    { 6, 0, 0, 5, 7, 9, 13, 1, 12, 10, 19, 4, 18, 10, 25, 4, 22, 13, 34, 7 }, { 0, 0, 5, 10, 9, 1, 12, 10, 18, 0, 17, 9, 26, 6, 30, 10, 2, 14 },
  }
  -- Water that has run down from the coping for years, soot, and dirt thrown up from the road.
  local function grime(x, y, w, h, n)
    for _ = 1, n do
      local sx, len, wide = x + rnd(w), h // 4 + rnd(h // 2), 2 + rnd(5)
      for j = 0, len do for i = 0, wide - 1 - j * wide // (len + 8) do if (sx + i) < x + w and ((sx + i + j) % 2 == 0 or (i == 1 and j < len // 2)) then px(sx + i, y + j, hex(j < len // 2 and "5c5450" or "766a62")) end end end
    end
    for j = 0, h // 4 do for i = 0, w - 1 do if rnd(h // 4) > j + 2 and (i + j) % 2 == 0 then px(x + i, y + h - 1 - j, hex(j < 8 and "3c3a3a" or "5a524c")) end end end
    for _ = 1, w * h // 240 do px(x + rnd(w), y + rnd(h), hex("4c4644")) end
  end
  -- Cracks run down and fork; something always grows in them.
  local function crack(x, y, n, dir)
    local a, b = x, y
    for i = 1, n do
      px(a, b, hex("2e2830")); if i % 3 > 0 then px(a + 1, b, hex("6c6058")) end
      if i == n // 2 then local c, d = a, b; for _ = 1, n // 3 do px(c, d, hex("2e2830")); c = c - dir; d = d + rnd(2) end end
      a = a + (rnd(3) > 0 and dir * rnd(2) or -dir); b = b + 1
    end
    for _ = 1, 5 do local i = rnd(6) - 3; line(a, b, a + i, b - 2 - rnd(4), LEAF[3 + rnd(2)]) end
  end
  -- Somebody's roller, a different tin than the wall, and never enough of it.
  local function rollered(x, y, w, h, c, d)
    for j = 0, h - 1 do local a, b = rnd(5), rnd(6); for i = a, w - 1 - b do if rnd(40) > 0 then px(x + i, y + j, hex((i // 9 + j // 13) % 4 == 0 and d or c)) end end end
  end

  -- 208 x 176. The back of a house: kitchen window, pipe, air conditioner, tiled eaves.
  local function houseBack(wall, dark, trim, label, holes, paint)
    return function()
      plaster(4, 30, 200, 146, wall, dark, holes)
      grime(5, 46, 198, 130, 16)
      paint()
      line(4, 30, 4, 175, INK); line(203, 30, 203, 175, INK)
      for j = 0, 27 do
        for x = 0, 207 do
          local row, col = j // 4, (x + (j // 4) * 3) % 6
          local c = (j % 4 == 3) and "4c2a34" or (col == 0 and "7a3a3a" or (col < 3 and "c07058" or "a45448"))
          if x >= (27 - j) // 3 and x <= 207 - (27 - j) // 3 then px(x, j + 2, hex((x // 6 * 7 + row * 13) % 11 == 0 and j % 4 ~= 3 and "8a4a42" or c)) end
        end
      end
      line(8, 1, 199, 1, INK); rect(0, 30, 208, 3, hex("6a4a3a")); line(0, 33, 207, 33, INK); shade(5, 34, 198, 12, hex("4a3c48"))
      -- Window with bars and a ledge of herbs.
      box(22, 62, 54, 42, hex(trim), INK); rect(25, 65, 48, 36, hex("3c4a64")); rect(25, 65, 48, 11, hex("5f7a9c"))
      for i = 0, 30 do local d = 42 - i // 2; px(25 + d, 66 + i, hex("8caac4")); px(24 + d, 66 + i, hex("7694b0")) end
      for i = 0, 9 do line(25 + i, 65, 25 + i, 99 - i * 2, hex(i % 2 == 0 and "d89a68" or "b87a50")) end
      for x = 31, 70, 7 do line(x, 65, x, 100, hex("d8d4cc")); px(x, 65, INK) end
      line(25, 83, 72, 83, hex("d8d4cc")); rect(18, 105, 62, 4, hex("c8bca4")); line(18, 109, 79, 109, hex("6c6468"))
      for _, x in ipairs({ 28, 46, 64 }) do pot(x, 105, 10, 7, "b0684a", "84483a"); leaves(x, 94, 7, 6, 26) end
      -- Air conditioner, dripping.
      box(112, 56, 34, 21, hex("d8dcd8"), INK); rect(114, 58, 30, 2, WHITE); disc(124, 67, 7, hex("6c7880")); disc(124, 67, 5, hex("a8b0b4")); line(119, 67, 129, 67, INK); line(124, 62, 124, 72, INK)
      for y = 60, 73, 3 do line(134, y, 143, y, hex("8c9498")) end
      line(116, 78, 116, 81, INK); line(142, 78, 142, 81, INK); line(128, 78, 128, 140, hex("a8a49c")); line(129, 78, 129, 140, INK)
      -- Kitchen door.
      box(152, 106, 30, 70, hex("5f7a72"), INK); box(156, 110, 22, 24, hex("4a625c"), hex("3a4c48")); box(156, 140, 22, 30, hex("4a625c"), hex("3a4c48"))
      line(157, 111, 176, 111, hex("84a098")); rect(177, 138, 2, 5, LAMP); rect(148, 100, 38, 5, hex("a8a09c")); line(148, 105, 185, 105, INK)
      box(160, 92, 12, 8, hex("2c4a6a"), WHITE); text(162, 94, label, WHITE)
      -- Rainwater pipe, meter box.
      rect(194, 34, 4, 138, hex("8c9ca4")); line(193, 34, 193, 171, INK); line(198, 34, 198, 171, INK); line(195, 34, 195, 171, hex("b8c8cc"))
      for y = 56, 160, 34 do rect(192, y, 8, 3, hex("5c6870")) end
      box(90, 112, 14, 18, hex("4c5460"), INK); rect(93, 115, 8, 6, hex("a8c4c8")); line(97, 112, 97, 34, INK)
      damp(5, 175, 198)
    end
  end
  -- Painted over once already, and written on again.
  local function overCream()
    left = 11; clip = { 6, 112, 88, 172 }
    piece("KENANG", 14, 122, { w = 8, h = 20, r = 1, step = 13, fill = { "8c5c78", "7c4c6c", "6c405c" }, edge = "4c3c4c", block = "5c4454", glow = "a08490" })
    left = 16; rollered(22, 114, 40, 24, "9c948a", "8c857c"); rollered(52, 124, 30, 17, "a39c8c", "938c7e")
    tag(SCRAWL[1], 30, 118, "2c2a38", 1); tag(SCRAWL[3], 108, 144, "7c3038"); tag(SCRAWL[2], 110, 88, "34405c")
    crack(104, 80, 30, 1); crack(60, 108, 26, -1)
  end
  local function overBlue()
    clip = { 6, 110, 88, 174 }
    piece("ROSO", 14, 122, { w = 13, h = 27, r = 2, step = 19, fill = { "f0b050", "e0803c", "b84c34" }, edge = "2c2034", block = "6c2c3c", glow = "c88c5c", drips = 7 })
    clip = { 0, 0, 999, 999 }
    tag(SCRAWL[4], 108, 148, "d8d4d0"); tag(SCRAWL[1], 108, 88, "2c3448"); crack(88, 48, 40, -1); crack(186, 60, 34, 1)
  end

  -- 180 x 150. Plain brick and plaster, coping on top.
  local function wall()
    bricks(0, 8, 180, 142, RED)
    plaster(0, 8, 180, 142, "8f857b", "7a7068", { { 34, 44, 26, 12 }, { 150, 34, 18, 9 }, { 92, 136, 30, 12 }, { 168, 112, 13, 24 }, { 8, 138, 20, 12 } })
    grime(0, 14, 180, 136, 22)
    for x = 59, 179, 60 do rect(x - 6, 8, 8, 142, hex("887c72")); line(x - 7, 8, x - 7, 149, hex("6c6064")); line(x + 2, 8, x + 2, 149, hex("7c7070")); line(x - 5, 8, x - 5, 149, hex("a09488")) end
    coping(0, 2, 180); shade(0, 8, 180, 8, hex("5c5058"))
    -- Broken glass of old: here only a wire for the climbing plant.
    leaves(20, 14, 26, 14, 190); leaves(44, 26, 14, 18, 90)
    for _, x in ipairs({ 12, 24, 36, 48 }) do for y = 24, 44 + rnd(16) do px(x + (y % 4 == 0 and 1 or 0), y, LEAF[2]); if y % 3 == 0 then px(x + 1, y, LEAF[4]); px(x - 1, y + 1, LEAF[3]) end end end
    -- Posters.
    box(96, 62, 25, 28, hex("e8d8a8"), hex("8c7c60")); rect(97, 64, 23, 7, hex("b84a44")); text(99, 65, "LOMBA", WHITE); for y = 75, 86, 3 do line(103, y, 118, y, hex("8c7c60")) end
    box(126, 66, 16, 20, hex("d0dce4"), hex("78889c")); disc(133, 73, 4, hex("4c7aa8")); line(128, 81, 139, 81, hex("78889c"))
    -- An old one nearly gone, the new one across it.
    left = 7; piece("WANI", 8, 58, { w = 14, h = 24, r = 2, step = 21, fill = { "7cb0b8", "5c8c9c", "4c7484" }, edge = "4c5c6c", block = "5c6c78", glow = "8c9c9c", drips = 2 })
    left = 16; clip = { 2, 40, 100, 146 }
    piece("LALI", 9, 88, { w = 16, h = 34, r = 2, step = 24, fill = { "f4a0bc", "d8587c", "94305c" }, edge = "f0e8e4", block = "3c2048", glow = "b87c90", drips = 8 })
    clip = { 0, 0, 999, 999 }
    -- A cloud that has had enough of the rain.
    for _, b in ipairs({ { 122, 108, 9 }, { 134, 102, 11 }, { 147, 107, 9 }, { 134, 111, 10 } }) do disc(b[1], b[2], b[3] + 1, hex("242c44")) end
    for _, b in ipairs({ { 122, 108, 9 }, { 134, 102, 11 }, { 147, 107, 9 }, { 134, 111, 10 } }) do disc(b[1], b[2], b[3] - 1, hex("9cc4d8")) end
    disc(134, 105, 5, WHITE); disc(135, 106, 2, hex("242c44")); line(128, 100, 140, 100, hex("242c44"))
    for i, x in ipairs({ 120, 127, 135, 142, 149 }) do for y = 121, 126 + (i * 5) % 11 do px(x, y, hex("4c88b0")) end end
    tag(SCRAWL[2], 146, 72, "c8c0a8"); tag(SCRAWL[4], 62, 30, "2c2838"); tag(SCRAWL[3], 138, 134, "2c2838")
    crack(84, 16, 38, 1); crack(152, 44, 24, -1)
    damp(0, 149, 180)
  end

  -- 204 x 146. The wall the children painted: sea, houses, kites. Others have been since.
  local function mural()
    rect(0, 8, 204, 138, hex("8f857b"))
    for j = 0, 66 do
      local tone = ({ "5c8cb8", "74a4c4", "94bccc", "bcd4cc", "e8d8b4" })[math.min(5, j // 14 + 1)]
      for x = 8, 195 do px(x, 18 + j, hex((x * 3 + j * 5) % 23 == 0 and "a8c8d0" or tone)) end
    end
    disc(44, 46, 11, hex("f0c060")); disc(44, 46, 8, hex("f8dc94"))
    for x = 8, 195 do
      local hill = 74 - math.floor(8 * math.sin(x * 0.035) + 4 * math.sin(x * 0.09))
      line(x, hill, x, 92, hex((x // 5) % 2 == 0 and "5a8c5c" or "52825a"))
      for y = 93, 112 do px(x, y, hex((x + y * 3) % 13 < 3 and "8cc0cc" or "3c7c9c")) end
    end
    for i, h in ipairs({ { 92, "d8705c" }, { 112, "e8b860" }, { 134, "6ca890" }, { 154, "c880a0" } }) do
      box(h[1], 78 + i % 2 * 3, 16, 16, hex(h[2]), INK); rect(h[1] + 5, 85 + i % 2 * 3, 5, 8, hex("5c4038"))
      for j = 0, 7 do line(h[1] + 1 - 2 + j, 77 + i % 2 * 3 - j, h[1] + 16 - j, 77 + i % 2 * 3 - j, hex("a44c44")) end
    end
    for _, b in ipairs({ { 70, 32, "e05c58" }, { 118, 26, "f4f4ec" }, { 168, 38, "e8b04c" } }) do
      for j = -7, 7 do local half = 5 - math.abs(j) * 5 // 8; rect(b[1] - half, b[2] + j, half * 2 + 1, 1, hex(b[3])) end
      line(b[1], b[2] - 7, b[1], b[2] + 7, INK); line(b[1] - 5, b[2], b[1] + 5, b[2], INK)
      for t = 0, 22 do px(b[1] + math.floor(math.sin(t * 0.5) * 2) - t // 3, b[2] + 8 + t, t % 5 < 2 and hex(b[3]) or INK) end
    end
    for _, b in ipairs({ { 26, 100 }, { 182, 104 } }) do rect(b[1], b[2], 16, 3, hex("a4583c")); line(b[1] + 2, b[2] + 3, b[1] + 13, b[2] + 3, INK); line(b[1] + 8, b[2] - 11, b[1] + 8, b[2], INK); for j = 0, 8 do rect(b[1] + 9, b[2] - 10 + j, j // 2 + 1, 1, WHITE) end end
    for i, c in ipairs({ "e05c58", "e8b04c", "6ca890", "5c8cb8", "c880a0", "f4f4ec", "e08c4c" }) do
      local hx = 14 + i * 24
      rect(hx, 120, 5, 5, hex(c)); for f = 0, 4 do px(hx + f, 118 + (f % 2), hex(c)) end; px(hx - 1, 122, hex(c))
    end
    text(62, 131, "KAMPUNG KITA BERSIH", hex("3c4a64"))
    for _ = 1, 900 do px(8 + rnd(188), 18 + rnd(120), hex(rnd(2) == 0 and "8f857b" or "7a7068")) end
    for _, b in ipairs({ { 24, 30, 12, 9 }, { 186, 70, 9, 16 }, { 88, 20, 16, 5 } }) do
      for j = -b[4], b[4] do local half = math.floor(b[3] * math.sqrt(1 - (j / (b[4] + 1)) ^ 2)) + rnd(4) - 2; for i = -half, half do px(b[1] + i, b[2] + j, hex((i <= -half + 1 or j == -b[4]) and "4a3038" or ((b[2] + j) % 5 == 4 and "54343a" or "7c443f"))) end end
    end
    grime(0, 14, 204, 132, 20)
    clip = { 4, 40, 200, 130 }
    piece("SENJA", 22, 66, { w = 23, h = 42, r = 4, step = 34, fill = { "f8d070", "f08c4c", "c8446c" }, edge = "1c1830", block = "3c3080", glow = "d8986c", drips = 12 })
    clip = { 0, 0, 999, 999 }
    for i = 0, 34 do disc(126 + i, 133 + (i * 3) % 5 // 2, 1, hex("c83444")) end
    tag(SCRAWL[3], 158, 44, "f0e8e4", 1); tag(SCRAWL[1], 60, 24, "2c2838"); tag(SCRAWL[2], 12, 118, "d8e070")
    crack(112, 18, 34, 1); crack(40, 98, 28, -1)
    line(7, 17, 196, 17, hex("6c6064")); line(7, 17, 7, 138, hex("6c6064")); line(196, 17, 196, 138, hex("6c6064"))
    coping(0, 2, 204); shade(0, 8, 204, 7, hex("5c5058"))
    damp(0, 145, 204)
  end

  -- 92 x 140. An iron gate that stays shut.
  local function gate()
    for _, x in ipairs({ 0, 76 }) do
      bricks(x, 16, 16, 124, { "9a5c50", "8a4e48", "a8685a", "5c3a40", "c07c66" })
      line(x, 16, x, 139, INK); line(x + 15, 16, x + 15, 139, INK); rect(x + 12, 16, 3, 124, hex("6a4044"))
      box(x - (x == 0 and 0 or 3), 10, 19, 7, hex("b8b0a4"), INK); box(x + 4, 0, 8, 10, hex("3a3040"), INK); rect(x + 6, 2, 4, 6, LAMP); px(x + 6, 3, WHITE)
    end
    rect(16, 30, 60, 106, hex("2c3844"))
    -- Roofing iron wired on behind, rusting from the foot up.
    for x = 16, 75 do for y = 34, 135 do px(x, y, hex(rnd(101) < (y - 70) and (rnd(2) == 0 and "7c4434" or "5c3430") or ({ "64707a", "545f6a", "444e5a", "545f6a" })[x % 4 + 1])) end end
    clip = { 17, 36, 75, 126 }; piece("GK", 26, 94, { w = 14, h = 24, r = 2, step = 24, fill = { "a8e0a0", "58b078", "34786c" }, edge = "182430", block = "20403c", glow = "5c8c78" }); clip = { 0, 0, 999, 999 }
    for x = 18, 74, 6 do rect(x, 24 + math.abs(x - 46) // 5, 2, 112 - math.abs(x - 46) // 5, hex("5c7484")); line(x, 26 + math.abs(x - 46) // 5, x, 135, hex("84a0ac")); px(x, 23 + math.abs(x - 46) // 5, hex("c09850")) end
    for _, y in ipairs({ 44, 84, 128 }) do rect(16, y, 60, 3, hex("46586a")); line(16, y, 75, y, hex("84a0ac")) end
    rect(45, 30, 2, 106, INK); box(40, 78, 12, 10, hex("c09850"), INK); rect(45, 82, 2, 3, INK)
    for _, x in ipairs({ 26, 60 }) do disc(x, 64, 7, hex("46586a")); disc(x, 64, 5, hex("2c3844")); disc(x, 64, 2, hex("c09850")) end
    tag({ 0, 0, 8, 3, 1, 8, 9, 12, 2, 16 }, 2, 60, "d8d4d0"); tag({ 0, 4, 5, 0, 9, 6, 3, 10, 8, 15 }, 78, 80, "2c2838", 1); grime(0, 20, 12, 120, 3); grime(80, 20, 12, 120, 3)
    damp(0, 139, 16); damp(76, 139, 16)
  end

  -- 150 x 150. Bu Sri's stall at the mouth of the lane, open early.
  local function stall()
    rect(4, 40, 142, 110, hex("7ca094")); grain(4, 40, 142, 110, hex("688c82"), 700); line(4, 40, 4, 149, INK); line(145, 40, 145, 149, INK)
    for j = 0, 25 do
      for x = 0, 149 do if x >= (25 - j) // 2 and x <= 149 - (25 - j) // 2 then px(x, 10 + j, hex(x % 8 == 0 and "5c6874" or (x % 8 < 3 and "a8b4bc" or "8494a0"))) end end
    end
    line(12, 9, 137, 9, INK); rect(0, 36, 150, 3, hex("5c6874")); line(0, 39, 149, 39, INK)
    for _ = 1, 60 do px(8 + rnd(134), 14 + rnd(20), hex("9c6450")) end
    box(34, 14, 82, 17, hex("a83c3c"), INK); box(36, 16, 78, 13, hex("a83c3c"), LAMP); text(45, 20, "WARUNG BU SRI", hex("fbeccc"))
    rect(10, 46, 130, 64, hex("4c3430")); rect(10, 46, 130, 26, hex("c08c54")); rect(10, 46, 130, 9, hex("e8bc74")); shade(10, 46, 130, 5, hex("6a4638"))
    for _, y in ipairs({ 74, 92 }) do
      rect(12, y, 126, 3, hex("8c6244")); line(12, y + 3, 137, y + 3, INK)
      for x = 15, 131, 8 do
        local kind, c = rnd(4), hex(({ "d8605a", "e9b95a", "6ab0c8", "72a67c", "c878a8", "f4f4ec" })[rnd(6) + 1])
        if kind == 0 then rect(x, y - 11, 5, 11, hex("a4c8cc")); rect(x, y - 8, 5, 6, c); line(x - 1, y - 11, x - 1, y - 1, INK)
        elseif kind == 1 then box(x - 1, y - 8, 7, 8, c, INK); px(x + 1, y - 6, WHITE)
        else rect(x, y - 9, 3, 9, c); rect(x, y - 11, 2, 2, INK); rect(x + 3, y - 9, 2, 9, hex("5c4038")) end
      end
    end
    -- Sachets hanging in strips.
    for i, x in ipairs({ 18, 28, 112, 122, 132 }) do for s = 0, 4 do rect(x, 48 + s * 5, 6, 4, hex(({ "e05c58", "5c9cc8", "68b078", "e8b04c", "b070b0" })[i])); rect(x + 1, 49 + s * 5, 3, 1, WHITE) end end
    line(70, 46, 70, 52, INK); rect(66, 52, 9, 3, hex("2c2630")); rect(68, 55, 5, 3, hex("fff3c4"))
    -- Counter: jars, a tray under a cover, iced tea.
    rect(8, 106, 134, 5, hex("b88050")); line(8, 105, 141, 105, hex("d8a470")); rect(8, 111, 134, 39, hex("8c5c3c")); line(8, 111, 141, 111, INK)
    for x = 16, 138, 12 do line(x, 113, x, 148, hex("704630")); line(x + 1, 113, x + 1, 148, hex("a4724c")) end
    for i, x in ipairs({ 14, 26, 38 }) do box(x, 93, 10, 13, hex("c4dce0"), INK); rect(x + 1, 98, 8, 7, hex(({ "e8b860", "d88c50", "f0dca8" })[i])); rect(x - 1, 91, 12, 3, hex("c83c3c")); px(x + 2, 95, WHITE) end
    for i = -13, 13 do local h = math.floor(math.sqrt(1 - (i / 14) ^ 2) * 11); line(74 + i, 105 - h, 74 + i, 105, hex(math.abs(i) % 3 == 0 and "6c98b8" or "8cb8d0")) end
    rect(73, 91, 3, 3, INK)
    for _, x in ipairs({ 104, 114, 124 }) do rect(x, 95, 6, 10, hex("c87c3c")); rect(x, 95, 6, 2, hex("f4dca8")); line(x + 3, 89, x + 5, 95, WHITE); line(x - 1, 95, x - 1, 104, INK); line(x + 6, 95, x + 6, 104, INK) end
    box(44, 118, 62, 20, hex("f0e4c4"), INK); text(52, 122, "ES TEH", hex("a83c3c")); text(52, 130, "GORENGAN", hex("3c5a48"))
    shade(9, 112, 132, 5, hex("4a2e2a"))
  end

  -- 150 x 150. The arch over the mouth of the lane.
  local function arch()
    for _, x in ipairs({ 6, 130 }) do
      box(x, 44, 14, 106, hex("d8cdb4"), INK); rect(x + 10, 45, 3, 104, hex("b0a48c")); line(x + 2, 45, x + 2, 148, hex("efe6d0"))
      box(x - 2, 132, 18, 18, hex("3c6a58"), INK); rect(x - 1, 133, 16, 2, hex("6c9c84")); box(x - 2, 38, 18, 7, hex("3c6a58"), INK)
    end
    box(0, 14, 150, 24, hex("2c5a4c"), INK); rect(2, 16, 146, 2, hex("5c9080")); box(4, 18, 142, 17, hex("24483e"), hex("c8a050"))
    for n, ch in ipairs({ "G", "A", "N", "G", " ", "K", "E", "N", "A", "N", "G", "A" }) do
      local g = k.FONT[ch]
      for i = 0, 14 do if g:sub(i + 1, i + 1) == "1" then rect(28 + (n - 1) * 8 + (i % 3) * 2, 22 + (i // 3) * 2, 2, 2, hex("f4e4b4")) end end
    end
    for j = 0, 9 do line(60 - j * 5, 13 - (9 - j), 90 + j * 5, 13 - (9 - j), hex(j % 3 == 2 and "7a3a3a" or "b4604c")) end
    line(60, 3, 90, 3, INK)
  end

  local function cans()
    local function can(x, y, w, h, c, d) box(x, y, w, h, hex(c), INK); rect(x + w - 4, y + 1, 3, h - 2, hex(d)); rect(x + 2, y + 1, 1, h - 2, WHITE); rect(x + 1, y + h // 2 - 2, w - 2, 4, hex("f0e4c4")); line(x, y, x + w - 1, y, hex("c8d0d4")) end
    can(0, 22, 14, 16, "c84c44", "943438"); can(15, 22, 14, 16, "4c84a8", "34607c"); can(30, 22, 14, 16, "d8a03c", "a87828")
    can(7, 6, 14, 16, "5c9c74", "407454"); can(23, 6, 14, 16, "c84c44", "943438")
  end
  local function can(c, d)
    return function() box(0, 0, 14, 16, hex(c), INK); rect(10, 1, 3, 14, hex(d)); rect(2, 1, 1, 14, WHITE); rect(1, 6, 12, 4, hex("f0e4c4")); line(0, 0, 13, 0, hex("c8d0d4")) end
  end
  -- What lies about. Each is drawn lying on its own bottom row.
  local function shadowed(x, y, w) for i = 0, w - 1 do px(x + i, y, hex("2a2630")) end end
  local function paper(c, d, n) return function()
    for j = 0, 4 do rect(2 - j // 2, j, n - j % 2, 1, hex(j == 0 and "ffffff" or c)) end
    line(1, 1, n - 3, 4, hex(d)); line(4, 2, n - 2, 2, hex(d)); shadowed(1, 5, n)
  end end
  local function newspaper()
    for j = 0, 6 do rect(j // 2, j, 19 - j // 3, 1, hex(j < 2 and "e0d8c4" or "c4bca8")) end
    rect(3, 1, 8, 1, hex("3c3840")); for j = 3, 5 do line(4, j, 9, j, hex("8c8678")); line(12, j, 17, j, hex("8c8678")) end; line(11, 0, 12, 6, hex("8c8678")); shadowed(2, 7, 18)
  end
  local function wrapper(c, d) return function()
    rect(1, 1, 8, 4, hex(c)); rect(0, 2, 1, 2, hex(d)); rect(9, 1, 1, 3, hex(d)); rect(3, 2, 4, 2, WHITE); px(2, 1, WHITE); px(5, 3, hex(d)); line(1, 4, 8, 4, hex(d)); shadowed(1, 5, 8)
  end end
  local function plasticBag()
    for j = 0, 9 do local half = ({ 2, 2, 4, 6, 7, 7, 8, 8, 8, 7 })[j + 1]; rect(9 - half, j, half * 2, 1, hex(j < 3 and "c8d4dc" or "a0b0bc")); px(9 - half, j, hex("5c6878")); px(8 + half, j, hex("5c6878")) end
    line(5, 4, 8, 8, hex("e4ecf0")); line(12, 3, 11, 8, hex("7c8c9c")); px(6, 0, hex("c8d4dc")); px(12, 0, hex("c8d4dc")); shadowed(2, 10, 15)
  end
  local function cardboard()
    rect(1, 6, 28, 14, hex("a87c50")); rect(1, 6, 28, 2, hex("c89c6c")); rect(22, 6, 7, 14, hex("7c5838")); line(0, 6, 0, 19, INK); line(29, 6, 29, 19, INK)
    for i = 0, 8 do rect(2 + i, 5 - i // 2, 9, 1, hex("c89c6c")); rect(17 + i // 2, 5 - i // 3, 9, 1, hex("8c6440")) end
    rect(3, 7, 18, 3, hex("3c2c28")); line(4, 14, 12, 14, hex("6c4c34")); line(4, 16, 9, 16, hex("6c4c34")); for _ = 1, 24 do px(2 + rnd(26), 12 + rnd(7), hex("5c4430")) end; shadowed(1, 20, 28)
  end
  local function flatCard() for j = 0, 6 do rect(6 - j, j, 28, 1, hex(j == 0 and "c89c6c" or (j % 3 == 2 and "8c6440" or "a87c50"))) end; for _ = 1, 22 do px(3 + rnd(26), 1 + rnd(5), hex("6c4c34")) end; line(18, 0, 13, 6, hex("6c4c34")); shadowed(1, 7, 28) end
  local function bottle() rect(0, 2, 4, 2, hex("d84c48")); rect(4, 1, 2, 4, hex("b8d4e0")); rect(6, 0, 11, 6, hex("94bccc")); rect(7, 1, 9, 1, hex("e4f4f8")); rect(9, 2, 5, 3, hex("4c84a8")); shadowed(2, 6, 15) end
  local function cup() for j = 0, 7 do rect(1 + j // 4, j, 7 - j // 4 * 2, 1, hex(j == 0 and "ffffff" or (j > 4 and "a0683c" or "c8d8e0"))) end; line(5, -0, 7, 0, hex("5c9c74")); shadowed(1, 8, 7) end
  local function sack(c, d)
    for j = 0, 20 do local half = math.floor(({ 3, 3, 2, 3, 5 })[math.min(j + 1, 5)] + math.max(0, math.min(j - 4, 10)) * 0.75); rect(14 - half, j, half * 2 + 1, 1, hex(c)); rect(14 + half - 4, j, 4, 1, hex(d)); px(14 - half, j, INK); px(14 + half, j, INK) end
    rect(11, 2, 7, 2, hex("c84c44")); for y = 8, 19, 3 do for x = 6, 22, 4 do if x > 4 + (20 - y) // 4 then px(x + y % 2, y, hex(d)) end end end; line(9, 8, 7, 17, hex("f4ece0")); shadowed(3, 21, 24)
  end
  local function heap()
    local base = k.x
    k.at(base + 2, 8); sack("8c8c84", "6c6c68"); k.at(base + 23, 3); sack("3c3c4c", "2c2c3a"); k.at(base + 44, 10); sack("c4b490", "a08c68"); k.at(base, 0)
    for _ = 1, 26 do local x, y = 2 + rnd(66), 25 + rnd(6); rect(x, y, 2 + rnd(4), 1 + rnd(2), hex(({ "c8d4dc", "d8705c", "a87c50", "e8e0cc", "4c84a8", "6c5c4c", "58784c" })[rnd(7) + 1])) end
    for _ = 1, 60 do px(rnd(72), 28 + rnd(4), hex(rnd(2) == 0 and "4c4038" or "3a3230")) end
  end
  local function dryLeaves() for _ = 1, 46 do local x = rnd(34); local y = 2 + rnd(6); if math.abs(x - 17) < 5 + y * 2 then rect(x, y, 2, 1, hex(({ "a06c38", "c89040", "7c4c30", "8c7c3c" })[rnd(4) + 1])) end end; shadowed(3, 8, 28) end
  local function rubble() for _, q in ipairs({ { 0, 3, 5, 3 }, { 7, 4, 3, 2 }, { 12, 2, 6, 4 }, { 20, 4, 2, 2 } }) do rect(q[1], q[2], q[3], q[4], hex("a05c50")); line(q[1], q[2], q[1] + q[3] - 1, q[2], hex("c08070")); end; shadowed(0, 6, 22) end
  -- Rice and fish on a banana leaf, for the dog.
  local function scraps() for j = 0, 4 do rect(3 - j // 2, 2 + j, 18 + j // 2 * 2 - 2, 1, hex(j < 2 and "62974e" or "3f7446")) end; for i = 0, 8 do rect(6 + i, 2 - (i > 1 and i < 7 and 1 or 0), 1, 3, hex(i % 3 == 0 and "e0d8c0" or "f4f0e0")) end; rect(14, 1, 4, 2, hex("c88c50")); px(17, 1, hex("8c5430")); shadowed(2, 7, 18) end
  local function fly(up) return function() px(2, 2, hex("14121c")); px(3, 2, hex("14121c")); if up then px(1, 1, hex("c8d0dc")); px(4, 1, hex("c8d0dc")) else px(1, 2, hex("98a0b0")); px(4, 2, hex("98a0b0")) end end end

  -- The road. Holes have a near edge that catches the light and a far one that throws shade.
  local TAR = { "4a4852", "43414b", "514f59", "3c3a44" }
  local function hole(w, h, wet) return function()
    local cx, cy = w / 2, h / 2
    for y = 0, h - 1 do for x = 0, w - 1 do
      local a = math.atan(y - cy, x - cx)
      local edge = 1 + 0.13 * math.sin(a * 3 + w) + 0.1 * math.sin(a * 7 + h)
      local d = math.sqrt(((x - cx) / (w / 2 - 1)) ^ 2 + ((y - cy) / (h / 2 - 1)) ^ 2) / edge
      if d < 0.97 then
        local c
        if d > 0.8 then c = y < cy and "211f28" or "77737a"
        elseif wet and d < 0.68 then c = ({ "3c5468", "466278", "34485c" })[(x // 5 + y) % 3 + 1]; if y == math.floor(cy) - 1 and x % 9 < 5 then c = "9cb8c8" end
        else c = rnd(5) == 0 and "8a7c6c" or (rnd(3) == 0 and "5c5048" or "4c423e") end
        px(x, y, hex(c))
      elseif d < 1.12 and rnd(3) == 0 then px(x, y, hex("2c2a34")) end
    end end
    for _ = 1, w // 5 do px(rnd(w), h - 1 - rnd(3), hex("6c6870")) end
  end end
  local function patch(w, h, c, d) return function()
    for y = 0, h - 1 do local a, b = (y * 7) % 4, (y * 5) % 5; for x = a, w - 1 - b do px(x, y, hex((y == 0 or x < a + 2) and d or (rnd(9) == 0 and d or c))) end end
    for x = 2, w - 4 do if rnd(3) > 0 then px(x, h - 1, hex("24222c")) end end
  end end
  local function web(w, h) return function()
    for i = 0, 5 do local x, y = w * i // 6 + rnd(6), 0; for _ = 1, h do px(x, y, hex("26242e")); px(x + 1, y, hex("5e5c66")); y = y + 1; x = x + rnd(5) - 2 end end
    for i = 1, 3 do local x, y = rnd(5), h * i // 4; while x < w - 3 do px(x, y, hex("26242e")); x = x + 1; if rnd(4) == 0 then y = math.max(0, math.min(h - 1, y + rnd(3) - 1)) end end end
  end end
  local function seam(w) return function() local y = 4; for x = 0, w - 1 do px(x, y, hex("26242e")); if rnd(3) > 0 then px(x, y + 1, hex("5e5c66")) end; if rnd(3) == 0 then y = math.max(1, math.min(8, y + rnd(3) - 1)) end; if rnd(14) == 0 then for t = 1, 4 do px(x + t, y + t, hex("26242e")) end end end end end
  local function moss(w) return function() for x = 0, w - 1 do local t = math.floor(2.6 * math.sin(x / w * math.pi) + rnd(2)); for y = 5 - t, 5 do if rnd(5) > 0 then px(x, y, LEAF[y < 4 and 3 or 2]) end end; if rnd(5) == 0 then px(x, 5 - t, LEAF[4]) end end end end
  local function weed(n, tall) return function()
    for i = 0, n - 1 do local x, l = 10 + (i - n // 2) * 2, tall - math.abs(i - n // 2) * 2; for t = 0, l do px(x + math.floor((i - n / 2) * t * t / (tall * 5)), 17 - t, LEAF[t > l * 2 // 3 and 4 or 2 + i % 2]) end end
    if n > 6 then px(8, 4, hex("e8d060")); px(13, 6, hex("e8d060")) end
  end end
  local function dirt() for _ = 1, 340 do local a, d = rnd(628) / 100, rnd(100) / 100; px(math.floor(32 + math.cos(a) * 31 * d), math.floor(6 + math.sin(a) * 5 * d), hex(rnd(3) == 0 and "6c5c4c" or "564a42")) end end
  local function crates()
    for i, c in ipairs({ { 0, 22, "c84c44", "943438" }, { 2, 8, "3c84a8", "2c607c" } }) do
      box(c[1], c[2], 30, 14, hex(c[3]), INK); rect(c[1] + 1, c[2] + 1, 28, 2, hex("f0a090"))
      for x = c[1] + 3, c[1] + 26, 6 do rect(x, c[2] + 5, 4, 6, hex(c[4])) end
      if i == 2 then for x = c[1] + 4, c[1] + 24, 5 do rect(x, c[2] - 6, 3, 6, hex("5c9c74")); px(x + 1, c[2] - 8, hex("5c9c74")); px(x + 1, c[2] - 7, WHITE) end end
    end
  end
  local function plants(tall, bloom)
    return function()
      pot(16, 47, 20, 14, "a8684c", "7c4638")
      for i = 0, 8 do
        local a = (i - 4) * 0.32
        local len = tall - math.abs(i - 4) * 2
        for t = 0, len do
          local x, y = math.floor(16 + math.sin(a) * t * 0.9), math.floor(34 - t + (t * t) / (len * 3) * math.abs(a) * 2)
          rect(x, y, 2, 1, LEAF[1 + (i + t // 6) % 3 + (t > len // 2 and 1 or 0)])
          if t > len // 3 then px(x - 1, y, LEAF[2]); px(x + 2, y, LEAF[4]) end
        end
      end
      if bloom then for _ = 1, 9 do local x, y = 6 + rnd(20), 6 + rnd(20); rect(x, y, 2, 2, hex(bloom)); px(x, y, WHITE) end end
    end
  end
  local function stool() rect(1, 0, 16, 4, hex("3c84a8")); line(1, 0, 16, 0, hex("8cc4dc")); line(0, 4, 17, 4, INK); for _, x in ipairs({ 2, 13 }) do rect(x, 5, 3, 13, hex("2c607c")); line(x, 5, x, 17, hex("5ca4c4")) end; rect(5, 10, 8, 2, hex("2c607c")) end
  local function broom()
    for y = 0, 44 do rect(8 + y // 14, y, 2, 1, hex("c8a060")) end
    for i = 0, 14 do line(11, 42, 3 + i, 63, hex(({ "a87c40", "8c6430", "c8a060" })[i % 3 + 1])) end
    rect(8, 42, 6, 3, hex("a83c3c"))
  end
  local function bucket() for j = 0, 17 do local half = 10 - j // 6; rect(10 - half, 4 + j, half * 2 + 1, 1, hex(j < 2 and "7cb0d0" or "4c84a8")); rect(10 + half - 4, 4 + j, 4, 1, hex("34607c")); px(10 - half, 4 + j, INK); px(10 + half, 4 + j, INK) end; line(3, 22, 17, 22, INK); for i = -9, 9 do px(10 + i, 4 - math.floor(math.sqrt(81 - i * i) / 3), hex("a8b0b4")) end end
  local function lantern()
    rect(0, 10, 12, 2, hex("3a3040")); line(0, 6, 8, 10, INK); line(11, 12, 11, 15, INK)
    box(6, 15, 12, 4, hex("3a3040"), INK); rect(8, 19, 8, 6, LAMP); rect(10, 20, 3, 3, WHITE); line(7, 25, 16, 25, INK)
  end
  local function laundry()
    local items = { { 6, "e8e0d0", 18, 24, "ccc2b0" }, { 30, "5c84b0", 20, 30, "4a6c94" }, { 56, "d87870", 16, 20, "b85e58" }, { 78, "e8b860", 22, 26, "c89844" }, { 106, "6ca890", 16, 30, "548a74" } }
    for _, i in ipairs(items) do
      rect(i[1], 5, i[3], i[4], hex(i[2])); for x = i[1] + 4, i[1] + i[3] - 2, 6 do line(x, 8, x, 2 + i[4], hex(i[5])) end
      line(i[1], 5 + i[4], i[1] + i[3] - 1, 5 + i[4], INK); line(i[1], 5, i[1], 4 + i[4], INK); line(i[1] + i[3], 5, i[1] + i[3], 4 + i[4], INK)
      rect(i[1] + 2, 2, 2, 4, hex("e05c58")); rect(i[1] + i[3] - 4, 2, 2, 4, hex("5c9cc8"))
    end
    for x = 0, 127 do px(x, 3 + math.floor(math.sin(x / 127 * math.pi) * 2), INK) end
  end
  local function sign()
    rect(28, 16, 3, 64, hex("5c6870")); line(27, 16, 27, 79, INK); line(31, 16, 31, 79, INK); line(28, 16, 28, 79, hex("98a8ac"))
    rect(26, 77, 7, 3, INK); box(0, 0, 60, 16, hex("2c5a4c"), INK); rect(1, 1, 58, 1, hex("5c9080"))
    text(4, 6, "GANG", hex("f4e4b4")); text(22, 6, "KENANGA", hex("f4e4b4")); rect(52, 8, 4, 1, WHITE); for i = -2, 2 do px(56 - math.abs(i), 8 + i, WHITE) end
  end
  -- Out of focus and close to the eye: leaves hanging into the top of the picture.
  local function near()
    for _, s in ipairs({ { 10, 30 }, { 34, 46 }, { 60, 34 }, { 84, 22 }, { 108, 12 } }) do
      for y = 0, s[2] do
        local x = s[1] + math.floor(math.sin(y * 0.2) * 3)
        rect(x, y, 2, 1, hex("101c20"))
        if y % 4 == 0 then for d = 1, 9 do rect(x - d, y + d // 2, 1, 3, hex(d < 6 and "142822" or "1c3830")); rect(x + 1 + d, y + d // 2 + 1, 1, 3, hex(d < 6 and "142822" or "1c3830")) end end
      end
    end
  end

  local x, slices, list = 0, {}, {
    { "rumah_krem", 208, 176, houseBack("a89880", "8c7c68", "6c5044", "12", { { 36, 156, 22, 11 }, { 170, 92, 13, 7 }, { 126, 165, 24, 8 } }, overCream), 1 }, { "rumah_biru", 208, 176, houseBack("7c8c94", "687880", "b0a894", "14", { { 92, 58, 12, 9 }, { 132, 152, 18, 12 }, { 16, 108, 11, 6 }, { 176, 60, 12, 10 } }, overBlue), 2 },
    { "tembok", 180, 150, wall, 3 }, { "mural", 204, 146, mural, 4 }, { "gerbang_besi", 92, 140, gate, 5 }, { "warung", 150, 150, stall, 6 }, { "gapura", 150, 150, arch, 7 },
    { "kaleng_tumpuk", 44, 38, cans, 8 }, { "kaleng_a", 14, 16, can("c84c44", "943438"), 9 }, { "kaleng_b", 14, 16, can("4c84a8", "34607c"), 9 }, { "kaleng_c", 14, 16, can("5c9c74", "407454"), 9 },
    { "krat", 32, 36, crates, 11 }, { "pot_a", 34, 48, plants(28), 12 }, { "pot_b", 34, 48, plants(20, "e86a8a"), 13 }, { "pot_c", 34, 48, plants(32), 14 },
    { "kursi", 18, 18, stool, 15 }, { "sapu", 20, 64, broom, 16 }, { "ember", 22, 23, bucket, 17 }, { "lampu_gang", 20, 27, lantern, 18 }, { "jemuran", 128, 40, laundry, 19 }, { "daun_dekat", 124, 64, near, 20 }, { "plang", 60, 80, sign, 21 },
    { "kertas_a", 14, 6, paper("e4e0d4", "a8a498", 10), 22 }, { "kertas_b", 11, 6, paper("d0c8b0", "948c78", 7), 23 }, { "koran", 22, 8, newspaper, 24 }, { "bungkus_a", 10, 6, wrapper("e0584c", "9c3038"), 25 },
    { "bungkus_b", 10, 6, wrapper("48a078", "2c6c54"), 26 }, { "bungkus_c", 10, 6, wrapper("e8b83c", "a87c24"), 27 }, { "kresek", 19, 11, plasticBag, 28 }, { "kardus", 32, 21, cardboard, 29 }, { "kardus_pipih", 36, 8, flatCard, 30 },
    { "botol", 18, 7, bottle, 31 }, { "gelas", 9, 9, cup, 32 }, { "karung", 30, 22, function() sack("c4b490", "a08c68") end, 33 }, { "tumpukan", 76, 33, heap, 34 }, { "daun_kering", 38, 9, dryLeaves, 35 }, { "pecahan", 24, 7, rubble, 36 },
    { "makanan", 24, 8, scraps, 37 }, { "lalat_a", 6, 4, fly(true), 38 }, { "lalat_b", 6, 4, fly(false), 38 },
    { "lubang_a", 52, 14, hole(52, 14, false), 40 }, { "lubang_b", 32, 9, hole(32, 9, false), 41 }, { "lubang_c", 66, 17, hole(66, 17, true), 42 }, { "lubang_d", 40, 11, hole(40, 11, true), 43 },
    { "tambalan_a", 64, 14, patch(64, 14, "36343e", "42404a"), 44 }, { "tambalan_b", 44, 12, patch(44, 12, "5e5a5e", "6c686a"), 45 }, { "tambalan_c", 86, 9, patch(86, 9, "3e3c48", "4c4a56"), 46 },
    { "retak_a", 56, 14, web(56, 14), 47 }, { "retak_b", 36, 12, web(36, 12), 48 }, { "retak_c", 92, 13, seam(92), 49 }, { "retak_d", 60, 13, seam(60), 50 },
    { "lumut_a", 46, 6, moss(46), 51 }, { "lumut_b", 28, 6, moss(28), 52 }, { "gulma_a", 22, 18, weed(5, 9), 53 }, { "gulma_b", 22, 18, weed(8, 15), 54 }, { "tanah", 64, 12, dirt, 55 },
  }
  for _, e in ipairs(list) do slices[#slices + 1] = { e[1], x, e[2], e[3] }; x = x + e[2] + 2 end
  -- The digits 1, 2 and 4 are not all in the shared font.
  k.FONT["1"] = k.FONT["1"] or "010110010010111"; k.FONT["2"] = k.FONT["2"] or "110001010100111"; k.FONT["4"] = k.FONT["4"] or "101101111001001"
  k.save("gang_kenanga", x, 176, { { "lane", function()
    for i, e in ipairs(list) do state = 7 + e[5] * 31; clip = { 0, 0, 999, 999 }; left = 16; k.at(slices[i][2], 0); k.x = slices[i][2]; e[4]() end
    k.at(0, 0)
  end } }, slices)

  -- 512 x 48, tiles sideways: old asphalt, worn to the gravel, with a broken gutter by the
  -- wall. Holes, patches and cracks are separate, so no two stretches are damaged alike.
  k.save("gang_jalan", 512, 48, { { "aspal", function()
    state = 99
    for y = 0, 47 do for x = 0, 511 do
      local t = math.sin(x * 2 * math.pi / 512 * 3 + y * 0.07) + math.sin(x * 2 * math.pi / 512 * 7 + 2 + y * 0.16) * 0.6
      local c = t > 0.7 and "504d56" or (t < -0.8 and "413f49" or "494750")
      local n = rnd(26)
      if n == 0 then c = "6a6670" elseif n < 3 then c = "5a5760" elseif n < 6 then c = "38363f" end
      if y > 33 and ((x + y) % 2 == 0 and y > 40 or (x + 2 * y) % 4 == 0) then c = "34323c" end
      px(x, y, hex(c))
    end end
    for x = 0, 511 do
      local edge = 5 + math.floor(1.4 * math.sin(x * 2 * math.pi / 512 * 9) + 1.2 * math.sin(x * 2 * math.pi / 512 * 23)) + rnd(2)
      for y = 0, edge do px(x, y, hex(y == 0 and "6e6a68" or (y < 3 and "55504f" or (y == edge and "222029" or "2f2c33")))) end
      if rnd(4) == 0 then px(x, edge - 1, hex("54483e")) end
      if rnd(7) == 0 then px(x, 1 + rnd(3), LEAF[1 + rnd(3)]) end
    end
    for x = 0, 511, 37 do rect(x, 0, 1, 4, hex("25222b")); if x % 2 == 0 then rect(x + 9, 0, 7, 3, hex("2f2c33")) end end
  end } })
end

dofile(app.fs.joinPath(DIR, "../../station_arunika/source/build_city.lua"))
