-- The round head everybody in the village and the school shares: big eyes low in the face,
-- one set of hair and hats, and for grown-ups what the years add. Draws with the
-- painter of whoever asks, about the middle of the head, facing right.
--   K: px, rect, ink, skin, hair
--   p: hair, skin, pita, cloth, hat, rambut, and for grown-ups: dewasa, lashes, kumis,
--      jenggot, kacamata, keriput, alis
--   face: {eyes, mouth, look}; eyes = buka, kedip, senang, kaget; mouth = diam, buka, tawa, o
return function(K)
local px, rect = K.px, K.rect
return function(p, cx, cy, face, back)
  local s = type(p.skin) == "table" and p.skin or K.skin[p.skin]
  local h = p.rambut or K.hair
  local INK = K.ink
  local cloth = p.cloth or { "f4f4f0", "d4d8e0", "ffffff" }
  local cap3 = p.hat or { "c8343a", "8c2028", "e8686a" }
  local function oval(x0, y0, rx, ry, c, test)
    for j = -ry, ry do for i = -rx, rx do
      if (i * i) / (rx * rx + 0.5 * rx) + (j * j) / (ry * ry + 0.5 * ry) <= 1 and (not test or test(i, j)) then px(x0 + i, y0 + j, c) end
    end end
  end
  -- What hangs behind the head.
  if p.hair == "ekor" then oval(cx - 11, cy + 1, 4, 7, INK); oval(cx - 11, cy + 1, 3, 6, h[2]); rect(cx - 12, cy - 2, 2, 5, h[3]) end
  if p.hair == "kuncir" then
    for _, x in ipairs(back and { -11, 11 } or { -11, 10 }) do oval(cx + x, cy + 3, 4, 5, INK); oval(cx + x, cy + 3, 3, 4, h[2]); px(cx + x - 1, cy + 1, h[3]); px(cx + x - 1, cy + 2, h[3]) end
  end
  if p.hair == "kerudung" then oval(cx - 1, cy + 5, 11, 8, INK); oval(cx - 1, cy + 5, 10, 7, cloth[2]) end
  oval(cx, cy, 10, 9, INK)
  if back then
    local c = p.hair == "kerudung" and cloth or { h[2], h[1], h[3] }
    if p.hair == "topi" then c = cap3 end
    oval(cx, cy, 9, 8, c[1]); oval(cx, cy, 9, 8, c[2], function(_, j) return j > 4 end)
    oval(cx - 2, cy - 3, 5, 2, c[3], function(i, j) return (i + j) % 2 == 0 end)
    if p.hair ~= "kerudung" and p.hair ~= "bob" and p.hair ~= "ekor" then rect(cx - 4, cy + 7, 9, 2, s[2]) end
    if p.hair == "bob" then rect(cx - 9, cy + 3, 19, 6, h[2]); rect(cx - 9, cy + 8, 19, 1, INK) end
    if p.hair == "ekor" then oval(cx, cy + 4, 4, 7, INK); oval(cx, cy + 4, 3, 6, h[2]); rect(cx - 2, cy - 2, 5, 2, p.pita[1]) end
    if p.hair == "kuncir" then rect(cx, cy - 8, 1, 14, h[1]); for _, x in ipairs({ -9, 8 }) do rect(cx + x, cy - 1, 2, 3, p.pita[1]) end end
    return
  end
  oval(cx, cy, 9, 8, s[1])
  oval(cx, cy, 9, 8, s[2], function(i, j) return i < -6 and j > -2 or j > 6 end)
  -- Ear.
  if p.hair ~= "kerudung" and p.hair ~= "bob" then rect(cx - 7, cy + 1, 3, 4, s[1]); rect(cx - 6, cy + 2, 1, 2, s[2]); px(cx - 8, cy + 2, INK); px(cx - 8, cy + 3, INK) end
  -- Big eyes low in the face, a dot of a nose, round cheeks.
  local look = face[3] or 0
  for k, x in ipairs({ cx - 1, cx + 5 }) do
    if face[1] == "kedip" then rect(x, cy + 3, 3, 1, INK)
    elseif face[1] == "senang" then px(x, cy + 3, INK); px(x + 1, cy + 2, INK); px(x + 2, cy + 3, INK)
    else
      local tall = (face[1] == "kaget" and 5 or 4) - (p.dewasa and 1 or 0)
      rect(x, cy + 5 - tall, 2 + (k == 1 and 1 or 0), tall, "ffffff"); rect(x + (k == 1 and 1 or 0) + look, cy + 5 - tall, 2, tall, "2a2030")
      px(x + (k == 1 and 1 or 0) + look, cy + 5 - tall, "ffffff"); px(x + (k == 1 and 2 or 1) + look, cy + 4, "6a4a58")
    end
  end
  if p.dewasa then
    -- Lashes or heavier brows, and what the years have added.
    local brow = p.alis or h[2]
    rect(cx - 2, cy - 1, 4, 1, brow); rect(cx + 5, cy - 1, 3, 1, brow)
    if p.lashes then px(cx - 2, cy + 1, INK); px(cx + 7, cy + 1, INK) else px(cx - 2, cy, brow); px(cx + 7, cy, brow) end
    if p.keriput then px(cx - 3, cy + 3, s[2]); px(cx - 4, cy + 4, s[2]); px(cx, cy + 5, s[2]); px(cx + 6, cy + 5, s[2]); rect(cx, cy - 3, 4, 1, s[2]) end
  else rect(cx - 1, cy - 1, 3, 1, h[2]); rect(cx + 5, cy - 1, 2, 1, h[2]) end
  if not p.dewasa or p.lashes then rect(cx - 3, cy + 5, 2, 1, s[3]); rect(cx + 7, cy + 5, 2, 1, s[3]) end
  px(cx + 4, cy + 4, s[2])
  local m = face[2]
  if m == "buka" then rect(cx + 2, cy + 6, 3, 2, "7a2a34"); rect(cx + 2, cy + 7, 3, 1, "e87a7a")
  elseif m == "tawa" then rect(cx + 1, cy + 6, 5, 1, "ffffff"); rect(cx + 1, cy + 7, 5, 1, "7a2a34"); rect(cx + 2, cy + 8, 3, 1, "c85860")
  elseif m == "o" then rect(cx + 2, cy + 6, 2, 2, "7a2a34")
  else px(cx + 1, cy + 6, "9a4a44"); rect(cx + 2, cy + 7, 2, 1, "9a4a44"); px(cx + 4, cy + 6, "9a4a44") end
  if p.lashes and m == "diam" then rect(cx + 1, cy + 6, 4, 1, "b8485c"); rect(cx + 2, cy + 7, 2, 1, "b8485c") end
  if p.jenggot then for i = -2, 7 do if (i % 2 == 0) == (math.abs(i - 2) % 2 == 0) then px(cx + i, cy + 8 - (math.abs(i - 2) > 3 and 1 or 0), p.jenggot) end end end
  if p.kumis then rect(cx, cy + 5, 6, 1, p.kumis); px(cx - 1, cy + 6, p.kumis); px(cx + 6, cy + 6, p.kumis) end
  if p.kacamata then
    for _, x in ipairs({ cx - 2, cx + 4 }) do rect(x, cy, 5, 1, p.kacamata); rect(x, cy + 5, 5, 1, p.kacamata); rect(x, cy + 1, 1, 4, p.kacamata); rect(x + 4, cy + 1, 1, 4, p.kacamata) end
    rect(cx - 6, cy + 1, 4, 1, p.kacamata); px(cx + 3, cy + 2, p.kacamata)
  end
  -- Hair over it.
  local function cap(c, low, test) oval(cx, cy, 9, 8, c, function(i, j) return j <= low(i) and (not test or test(i, j)) end) end
  local function strands() for i = -6, 6, 3 do px(cx + i, cy - 6 + math.abs(i) // 3, h[3]); px(cx + i + 1, cy - 5 + math.abs(i) // 3, h[3]) end end
  local side = function(i) return i < -5 and 1 or -3 end
  if p.hair == "pendek" then
    cap(h[2], function(i) return i < -5 and 1 or -3 - (i + 20) % 3 end); cap(h[1], function() return -7 end); strands()
    for _, t in ipairs({ { -4, -10 }, { 0, -11 }, { 4, -10 } }) do rect(cx + t[1], cy + t[2], 2, 2, INK); px(cx + t[1], cy + t[2] + 2, h[2]); px(cx + t[1] + 1, cy + t[2] + 2, h[2]) end
  elseif p.hair == "belah" then
    cap(h[2], function(i) return i < -5 and 2 or (i < 2 and -5 + (i + 5) // 3 or -2 - (9 - i) // 4) end); strands()
    for j = -8, -4 do px(cx + 2 + (j + 8) // 3, cy + j, INK) end
  elseif p.hair == "keriting" then
    for _, t in ipairs({ { -8, -3 }, { -6, -7 }, { -2, -9 }, { 3, -9 }, { 7, -6 }, { 8, -3 } }) do oval(cx + t[1], cy + t[2], 3, 3, INK) end
    for _, t in ipairs({ { -8, -3 }, { -6, -7 }, { -2, -9 }, { 3, -9 }, { 7, -6 }, { 8, -3 }, { -3, -6 }, { 2, -6 } }) do oval(cx + t[1], cy + t[2], 2, 2, h[2]); px(cx + t[1] - 1, cy + t[2] - 1, h[3]) end
    cap(h[2], side)
  elseif p.hair == "topi" then
    cap(h[2], function(i) return i < -5 and 1 or -4 end)
    oval(cx, cy - 4, 10, 6, INK, function(_, j) return j <= 1 end); oval(cx, cy - 4, 9, 5, cap3[1], function(_, j) return j <= 0 end)
    oval(cx - 2, cy - 7, 5, 1, cap3[3]); rect(cx + 1, cy - 4, 13, 3, INK); rect(cx + 1, cy - 4, 12, 1, cap3[2]); if not p.dewasa then rect(cx + 1, cy - 8, 4, 3, "f4f4f0") end
  elseif p.hair == "ekor" then
    cap(h[2], function(i) return i < -5 and 3 or -3 - math.max(0, i - 3) // 3 end); strands()
    rect(cx - 10, cy - 5, 3, 4, p.pita[1]); px(cx - 9, cy - 5, p.pita[2])
  elseif p.hair == "bob" then
    cap(h[2], function(i) return -2 end); strands()
    rect(cx - 10, cy - 2, 5, 10, INK); rect(cx - 9, cy - 3, 4, 10, h[2]); rect(cx - 8, cy - 2, 1, 7, h[3]); rect(cx + 8, cy - 3, 2, 8, h[2]); rect(cx + 10, cy - 3, 1, 8, INK)
    rect(cx - 5, cy - 6, 4, 2, p.pita[1]); px(cx - 4, cy - 6, p.pita[2])
  elseif p.hair == "kuncir" then
    cap(h[2], function(i) return i < -5 and 1 or -3 - math.abs(i - 1) // 4 end); strands(); for j = -8, -5 do px(cx + 1, cy + j, INK) end
    rect(cx - 10, cy - 2, 3, 3, p.pita[1]); px(cx - 10, cy - 2, p.pita[2]); rect(cx + 8, cy - 2, 2, 3, p.pita[1])
  elseif p.hair == "sanggul" then
    oval(cx - 8, cy - 7, 5, 4, INK); oval(cx - 8, cy - 7, 4, 3, h[2]); px(cx - 10, cy - 8, h[3]); px(cx - 9, cy - 9, h[3])
    cap(h[2], function(i) return i < -5 and 2 or -3 - math.max(0, 4 - math.abs(i - 2)) // 3 end); strands()
    if p.pita then rect(cx - 6, cy - 6, 2, 3, p.pita[1]) end
  elseif p.hair == "peci" then
    cap(h[2], function(i) return i < -5 and 1 or -4 end)
    rect(cx - 8, cy - 10, 17, 8, INK); rect(cx - 7, cy - 9, 15, 6, "2c2a36"); rect(cx - 7, cy - 9, 15, 1, "565064"); rect(cx - 5, cy - 8, 5, 1, "403c4c"); rect(cx - 7, cy - 4, 15, 1, "1c1a24")
  elseif p.hair == "botak" then
    cap(p.alis or h[2], function(i) return i < -6 and 1 or -20 end); rect(cx - 3, cy - 6, 4, 1, s[4] or "ffffff"); px(cx - 4, cy - 5, s[4] or "ffffff")
  elseif p.hair == "caping" then
    cap(h[2], function(i) return i < -5 and 1 or -4 end)
    for j = 0, 9 do
      local half = 2 + j * 13 // 9
      rect(cx - half - 1, cy - 13 + j, half * 2 + 3, 1, INK); rect(cx - half, cy - 13 + j, half * 2 + 1, 1, j % 3 == 2 and "b8842c" or "e0b04a")
      rect(cx - half // 2, cy - 13 + j, 2, 1, "f6d884"); if j > 7 then rect(cx - half, cy - 13 + j, half * 2 + 1, 1, "a8762a") end
    end
    rect(cx - 2, cy - 14, 5, 1, INK); rect(cx - 15, cy - 3, 31, 1, INK)
  else
    oval(cx, cy, 10, 9, cloth[1], function(i, j) return (i / 7.6) ^ 2 + ((j - 2) / 6.6) ^ 2 > 1 or j < -4 end)
    oval(cx, cy, 10, 9, cloth[2], function(i, j) return i < -6 and (i + j) % 2 == 0 end)
    oval(cx, cy, 10, 9, INK, function(i, j) return (i * i) / 88 + (j * j) / 72 > 1 end)
    oval(cx - 3, cy - 7, 4, 1, cloth[3])
    rect(cx - 5, cy + 9, 12, 4, cloth[1]); rect(cx - 5, cy + 12, 12, 1, cloth[2]); px(cx + 2, cy + 10, cloth[2])
  end
end
end
