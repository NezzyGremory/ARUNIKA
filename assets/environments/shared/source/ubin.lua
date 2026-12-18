-- The street as 16 x 16 tiles, eight to a row:
--   row 0  paving (plain, joints, worn, mossy, cracked, yellow guide, green band, drain)
--   row 1  kerb and gutter in the same order; the last one has the drain mouth
--   row 2  asphalt (plain x3, patched, cracked, lane mark, zebra, oil)
local canvas = dofile(ENV .. "/desa_pendek/source/kanvas.lua")
return function(rnd)
  local K = canvas(128, 48)
  for n = 0, 7 do
    local x = n * 16
    -- Paving: two courses of slabs, laid half over.
    for y = 0, 15 do for i = 0, 15 do
      local course = y // 8; local slab = (i + course * 8) // 16
      local c = ({ "a39aa8", "9b92a2", "aaa1ad" })[(n * 3 + course * 2 + slab) % 3 + 1]
      K.px(x + i, y, c)
    end end
    for _, y in ipairs({ 0, 8 }) do K.rect(x, y, 16, 1, "c2b9c0"); K.rect(x, y + 7, 16, 1, "756d82") end
    K.rect(x + 15, 0, 1, 8, "756d82"); K.rect(x + 7, 8, 1, 8, "756d82"); K.rect(x, 1, 1, 6, "b8afb8"); K.rect(x + 8, 9, 1, 6, "b8afb8")
    for _ = 1, 9 do K.px(x + rnd(16), rnd(16), rnd(2) == 0 and "8f8698" or "b4abb4", 0.7) end
    if n == 2 then for _ = 1, 26 do K.px(x + 3 + rnd(10), 2 + rnd(12), "8a8194", 0.7) end end
    if n == 3 then for i = 0, 15 do if rnd(3) > 0 then K.px(x + i, 7, "5c8a50"); if rnd(2) == 0 then K.px(x + i, 6, "78a85c") end end end; K.px(x + 7, 10, "5c8a50"); K.px(x + 7, 12, "78a85c") end
    if n == 4 then local cx = 4; for y = 1, 14 do cx = cx + rnd(3) - 1; K.px(x + cx, y, "645c74"); K.px(x + cx + 1, y, "bab1bc") end end
    if n == 5 then K.rect(x, 2, 16, 12, "d8ac48"); K.rect(x, 2, 16, 1, "f2d07c"); K.rect(x, 13, 16, 1, "9a7434"); for i = 1, 13, 4 do K.rect(x + i, 5, 2, 2, "f2d07c"); K.rect(x + i, 9, 2, 2, "f2d07c"); K.px(x + i + 1, 6, "a88038"); K.px(x + i + 1, 10, "a88038") end; K.rect(x + 15, 2, 1, 12, "a88038") end
    if n == 6 then K.rect(x, 0, 16, 16, "5f8f7c"); K.rect(x, 0, 16, 1, "8cb8a4"); K.rect(x, 7, 16, 1, "3f6a5c"); K.rect(x, 8, 16, 1, "8cb8a4"); K.rect(x, 15, 16, 1, "3f6a5c"); K.rect(x + 15, 0, 1, 8, "3f6a5c"); K.rect(x + 7, 8, 1, 8, "3f6a5c") end
    if n == 7 then K.box(x + 1, 3, 14, 10, "4c4860", "2b2638"); for i = 3, 12, 3 do K.rect(x + i, 4, 1, 8, "2b2638"); K.px(x + i + 1, 4, "8e88a0") end end
    -- Kerb: the last strip of paving, a pale edge, its face, the gutter, then the road.
    K.rect(x, 16, 16, 3, n == 6 and "5f8f7c" or "9b92a2"); K.rect(x, 18, 16, 1, "756d82"); K.rect(x, 19, 16, 2, "d4ccd0"); K.rect(x, 21, 16, 4, n % 2 == 0 and "a49cab" or "9890a2"); K.rect(x, 25, 16, 1, "4a445a"); K.rect(x + 15, 19, 1, 6, "6c647a"); K.rect(x, 19, 1, 6, "e4dcde")
    K.rect(x, 26, 16, 2, "5a566c"); K.rect(x, 28, 16, 4, "4b4a5e"); for _ = 1, 7 do K.px(x + rnd(16), 26 + rnd(6), rnd(2) == 0 and "5d5c72" or "3f3e52") end
    if n == 3 then for i = 0, 15 do if rnd(2) == 0 then K.px(x + i, 25, "5c8a50"); K.px(x + i, 24, "4a7444") end end end
    if n == 7 then K.rect(x + 2, 21, 12, 4, "241f32"); K.rect(x + 3, 24, 10, 1, "4a5a78"); for i = 4, 12, 3 do K.rect(x + i, 21, 1, 4, "6c647a") end end
    -- Asphalt.
    K.rect(x, 32, 16, 16, "4b4a5e")
    for _ = 1, 30 do K.px(x + rnd(16), 32 + rnd(16), ({ "565569", "42415463", "5f5e74", "3f3e52" })[rnd(4) + 1]:sub(1, 6)) end
    if n == 3 then K.rect(x + 2, 35, 12, 9, "42415a"); K.rect(x + 2, 35, 12, 1, "5d5c72") end
    if n == 4 then local cy = 38; for i = 0, 15 do cy = math.max(33, math.min(46, cy + rnd(3) - 1)); K.px(x + i, cy, "2f2d40"); K.px(x + i, cy + 1, "5f5e74") end end
    if n == 5 then K.rect(x, 39, 13, 3, "d4cfd0"); K.rect(x, 41, 13, 1, "a8a4ac"); for _ = 1, 6 do K.px(x + rnd(13), 39 + rnd(3), "6c6a7c") end end
    if n == 6 then for i = 0, 1 do K.rect(x + i * 8, 32, 5, 16, "d4cfd0"); for _ = 1, 8 do K.px(x + i * 8 + rnd(5), 32 + rnd(16), "8c8a98") end end end
    if n == 7 then K.oval(x + 8, 40, 5, 3, "3a3950"); K.oval(x + 7, 39, 2, 1, "5a5a86") end
  end
  return { { "ubin", K } }
end
