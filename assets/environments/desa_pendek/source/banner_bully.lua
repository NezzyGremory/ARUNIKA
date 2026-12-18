-- The school's banner against bullying, 92 x 112: painted cloth laced into a bamboo frame.
-- Three pupils with their arms round each other, one of them holding up a hand to say stop.

local INK = "2a2036"
local WHITE, RED, RED_LOW, YELLOW = "f8f6ee", "d23a42", "9c2436", "f6c544"

return function(_, canvas, rnd)
  local K = canvas(92, 112)
  local px, rect, box, line, oval, solid, thick = K.px, K.rect, K.box, K.line, K.oval, K.solid, K.thick

  -- Two bamboo poles and a rail, tied with rope.
  local function bamboo(x)
    rect(x, 1, 4, 108, "c8a45c"); line(x, 1, x, 108, "8a6a38"); line(x + 1, 1, x + 1, 108, "e8cc84"); line(x + 3, 1, x + 3, 108, "7a5a30")
    for y = 9, 100, 17 do line(x, y, x + 3, y, "7a5a30"); line(x, y + 1, x + 3, y + 1, "f0dca0") end
    rect(x, 0, 4, 1, INK); for j = 0, 3 do px(x - 1 - j // 2, 105 + j, "7a6a58"); px(x + 4 + j // 2, 105 + j, "7a6a58") end
  end
  -- A back stay, so it does not fall over in the wind.
  line(14, 92, 4, 110, "8a6a38"); line(78, 92, 88, 110, "8a6a38")
  bamboo(3); bamboo(85)

  -- The cloth: a shade darker where it sags away from the light.
  local X, Y, W, H = 10, 4, 72, 94
  box(X, Y, W, H, "8ecbe4", INK)
  for y = Y + 24, Y + 50 do local t = (y - Y - 24) / 26; for x = X + 1, X + W - 2 do px(x, y, t > 0.72 and "d8eef0" or t > 0.4 and ((x + y) % 2 == 0 and "d8eef0" or "b4dfea") or t > 0.2 and ((x + y) % 2 == 0 and "b4dfea" or "8ecbe4") or "8ecbe4") end end
  -- Sun, clouds, the school with its flag, the yard.
  for a = 0, 11 do local t = a * math.pi / 6; line(X + 62 + math.cos(t) * 8, Y + 32 + math.sin(t) * 8, X + 62 + math.cos(t) * 10, Y + 32 + math.sin(t) * 10, YELLOW) end
  oval(X + 62, Y + 32, 6, 6, YELLOW); oval(X + 61, Y + 31, 4, 4, "fce08a")
  for _, c in ipairs({ { 11, 31 }, { 40, 28 } }) do oval(X + c[1], Y + c[2], 6, 2.4, WHITE); oval(X + c[1] - 2, Y + c[2] - 2, 3, 2.4, WHITE); oval(X + c[1] + 2, Y + c[2] - 1, 3, 2, WHITE); line(X + c[1] - 5, Y + c[2] + 2, X + c[1] + 5, Y + c[2] + 2, "c4dce8") end
  for y = 0, 6 do rect(X + 21 - y, Y + 36 + y, 30 + y * 2, 1, y % 2 == 0 and "c8644c" or "a84a40") end
  rect(X + 17, Y + 43, 38, 14, "f4e6c4"); for x = 19, 49, 6 do rect(X + x, Y + 46, 4, 5, "5a86a8"); px(X + x, Y + 46, "c8e4f0") end
  line(X + 14, Y + 33, X + 14, Y + 60, "8a8a98"); rect(X + 15, Y + 33, 6, 2, RED); rect(X + 15, Y + 35, 6, 2, WHITE)
  for y = Y + 56, Y + 73 do for x = X + 1, X + W - 2 do px(x, y, (x * 3 + y * 5) % 11 == 0 and "5c9a4a" or y < Y + 58 and "9ccc68" or "78b454") end end
  for i = 0, 8 do local fx = X + 4 + i * 8; px(fx, Y + 60 + i % 3, ({ WHITE, YELLOW, "f08ab0" })[i % 3 + 1]) end

  -------------------------------------------------------------- the three
  local function shirt(cx, top, sleeve)
    for y = top, Y + 73 do
      local half = math.min(9, 5 + (y - top) * 1.2)
      for x = cx - half - 1, cx + half + 1 do px(x, y, INK) end
      for x = cx - half, cx + half do px(x, y, x > cx + half - 3 and "d4d4e0" or WHITE) end
    end
    line(cx, top + 3, cx, Y + 73, "c4c4d4")
    -- Collar and the red tie of primary school.
    line(cx - 4, top, cx - 1, top + 3, INK); line(cx + 4, top, cx + 1, top + 3, INK)
    rect(cx - 1, top + 2, 3, 2, RED); rect(cx - 1, top + 4, 3, 7, RED); line(cx + 1, top + 4, cx + 1, top + 10, RED_LOW); px(cx, top + 11, RED)
    rect(cx + 4, top + 7, 3, 3, sleeve)
  end
  local function face(cx, cy, skin, low, mood)
    solid(cx, cy, 9, 8.4, skin, INK)
    oval(cx, cy, 9, 8.4, low, function(x, y) return y > cy + 5 or x > cx + 7 end)
    solid(cx - 9, cy + 1, 1.3, 1.8, skin, INK); solid(cx + 9, cy + 1, 1.3, 1.8, low, INK); oval(cx - 8, cy + 1, 1, 1.6, skin)
    for _, e in ipairs({ cx - 4, cx + 3 }) do
      if mood == "laugh" then line(e - 1, cy + 2, e, cy + 1, INK); line(e + 1, cy + 1, e + 2, cy + 2, INK)
      else rect(e, cy, 2, 3, INK); px(e, cy, "ffffff"); line(e - 1, cy - 1, e + 1, cy - 1, INK) end
      line(e - 1, cy - 3 + (mood == "firm" and (e < cx and -1 or 0) or 0), e + 1, cy - 3 + (mood == "firm" and (e < cx and 0 or -1) or 0), "4a3038")
    end
    for _, b in ipairs({ cx - 7, cx + 5 }) do rect(b, cy + 3, 2, 1, "ee8f80") end
    if mood == "laugh" then rect(cx - 2, cy + 4, 5, 1, INK); rect(cx - 2, cy + 5, 5, 1, WHITE); rect(cx - 1, cy + 6, 3, 1, "d8545c")
    elseif mood == "firm" then line(cx - 1, cy + 5, cx + 2, cy + 5, "8a3a3c")
    else px(cx - 2, cy + 4, "8a3a3c"); line(cx - 1, cy + 5, cx + 1, cy + 5, "8a3a3c"); px(cx + 2, cy + 4, "8a3a3c") end
  end
  local L, M, R = X + 14, X + 36, X + 58
  local HY = Y + 52
  shirt(L, HY + 9, "e0863c"); shirt(R, HY + 9, "4a86c8")
  -- Arms round the one in the middle: they go behind, the hands come over the shoulders.
  thick(L + 7, HY + 14, M - 8, HY + 12, 3.2, INK); thick(L + 7, HY + 14, M - 8, HY + 12, 2.2, "e4e4ec")
  thick(R - 7, HY + 14, M + 8, HY + 12, 3.2, INK); thick(R - 7, HY + 14, M + 8, HY + 12, 2.2, "d4d4e0")
  shirt(M, HY + 8, YELLOW)
  solid(M - 9, HY + 11, 2.4, 2, "e8b088", INK); solid(M + 9, HY + 11, 2.4, 2, "c88c64", INK)
  line(M - 10, HY + 12, M - 8, HY + 12, "c08a68"); line(M + 8, HY + 12, M + 10, HY + 12, "a06c4c")
  -- Left: a boy with a cowlick.
  face(L, HY, "f0bd94", "d89a74", "laugh")
  oval(L, HY - 3, 10.4, 7.6, INK, function(x, y) return y < HY - 3 - math.abs(x - L - 2) * 0.1 + (x < L - 7 and 5 or 0) end)
  oval(L, HY - 3, 9.4, 6.6, "4a3440", function(x, y) return y < HY - 4 - ((x + 40) % 4 == 0 and 1 or 0) + (x < L - 7 and 4 or 0) end)
  line(L - 5, HY - 8, L + 1, HY - 9, "7a5866"); line(L - 6, HY - 7, L - 3, HY - 8, "7a5866"); line(L + 2, HY - 10, L + 5, HY - 13, INK); line(L + 3, HY - 10, L + 6, HY - 12, "4a3440"); px(L + 6, HY - 13, INK)
  -- Right: a boy with tight curls.
  face(R, HY, "c88c64", "a56c4a", "laugh")
  for i = -4, 4 do oval(R + i * 2.2, HY - 5 - math.sqrt(math.max(0, 16 - i * i)) * 1.1, 3, 3, INK) end
  for i = -4, 4 do oval(R + i * 2.1, HY - 5 - math.sqrt(math.max(0, 16 - i * i)) * 1.05, 2, 2, "38282e") end
  rect(R - 7, HY - 8, 15, 3, "38282e"); for i = -3, 3 do px(R + i * 2, HY - 8 - (i % 2) * 2, "6a4c52"); px(R + i * 2 + 1, HY - 5, i % 2 == 0 and INK or "38282e") end
  -- Middle: a girl in a white headscarf, her hand up.
  solid(M, HY + 1, 11, 11, "f4f2f8", INK); oval(M, HY + 1, 11, 11, "ccc8dc", function(x, y) return x > M + 7 or y > HY + 9 end)
  oval(M, HY + 1, 7.6, 7.4, INK); oval(M, HY + 1, 7, 6.8, "e8b088"); oval(M, HY + 1, 7, 6.8, "cc8f6c", function(_, y) return y > HY + 6 end)
  for _, e in ipairs({ M - 4, M + 3 }) do rect(e, HY, 2, 3, INK); px(e, HY, "ffffff") end
  line(M - 5, HY - 3, M - 3, HY - 2, "5a3a38"); line(M + 5, HY - 3, M + 3, HY - 2, "5a3a38")
  px(M - 6, HY + 3, "ee8f80"); px(M + 6, HY + 3, "ee8f80"); line(M - 1, HY + 5, M + 1, HY + 5, "8a3a3c")
  line(M - 5, HY - 8, M + 3, HY - 9, "ffffff"); line(M - 9, HY + 4, M - 7, HY + 8, "dcd8e8"); line(M - 4, HY + 10, M + 3, HY + 11, "b4b0c8")
  thick(M + 1, HY + 22, M + 1, HY + 19, 4, INK); thick(M + 1, HY + 22, M + 1, HY + 20, 3, "e4e4ec")
  for _, f in ipairs({ -4, -1, 2, 5 }) do local tall = ({ [-4] = 2, [-1] = 0, [2] = 0, [5] = 2 })[f]; rect(M + f - 1, HY + 10 + tall, 4, 8 - tall, INK) end
  rect(M - 4, HY + 15, 10, 7, INK); rect(M - 7, HY + 16, 4, 4, INK)
  for _, f in ipairs({ -4, -1, 2, 5 }) do local tall = ({ [-4] = 2, [-1] = 0, [2] = 0, [5] = 2 })[f]; rect(M + f, HY + 11 + tall, 2, 7 - tall, "f0bd94") end
  rect(M - 4, HY + 16, 11, 5, "f0bd94"); rect(M - 6, HY + 17, 3, 2, "f0bd94"); line(M - 2, HY + 18, M + 4, HY + 18, "d0946c"); line(M, HY + 20, M + 4, HY + 20, "d0946c"); line(M + 7, HY + 15, M + 7, HY + 21, INK)

  -------------------------------------------------------------- the words
  -- A torn brush stroke of red with the two words across it.
  for x = X + 1, X + W - 2 do
    local low = Y + 24 + math.floor(math.sin(x * 0.35) * 1.2 + math.sin(x * 0.9) * 0.8 + 0.5)
    for y = Y + 1, low do px(x, y, y > low - 2 and RED_LOW or (x * 5 + y * 3) % 23 == 0 and "e05a58" or RED) end
  end
  for _, d in ipairs({ { 2, 3, RED_LOW }, { 1, 1, INK }, { 0, 0, WHITE } }) do K.word3(X + 22 + d[1], Y + 3 + d[2], "STOP", d[3], 2) end
  for _, d in ipairs({ { 1, 1, INK }, { 0, 0, YELLOW } }) do K.word3(X + 4 + d[1], Y + 14 + d[2], "BULLYING", d[3], 2) end
  -- The octagon of a stop sign and an exclamation mark, either side.
  for j = 0, 8 do local cut = math.max(0, 2 - j, j - 6); rect(X + 6 + cut, Y + 3 + j, 9 - cut * 2, 1, WHITE) end
  rect(X + 10, Y + 5, 1, 3, RED); px(X + 10, Y + 9, RED)
  for j, w in ipairs({ ".##.##.", "#######", "#######", ".#####.", "..###..", "...#..." }) do for i = 1, 7 do if w:sub(i, i) == "#" then px(X + 57 + i, Y + 3 + j, "ffd4d0") end end end
  -- What to do about it.
  rect(X + 1, Y + 74, W - 2, 19, "fbf4dc"); rect(X + 1, Y + 74, W - 2, 1, INK); rect(X + 1, Y + 75, W - 2, 1, YELLOW)
  K.word3(X + 5, Y + 78, "BERANI BICARA", "23407e")
  K.word3(X + 5, Y + 86, "KITA", RED); K.word3(X + 25, Y + 86, "SEMUA TEMAN", "23407e")
  -- Folds in the cloth and the wear along its edges.
  for y = Y + 1, Y + H - 2 do for _, f in ipairs({ { 19, 0.05 }, { 47, 0.06 } }) do px(X + f[1] + math.floor(math.sin(y * 0.05) * 2), y, "2a2036", f[2] + 0.06); px(X + f[1] + 1 + math.floor(math.sin(y * 0.05) * 2), y, "ffffff", 0.14) end end
  for y = Y + 1, Y + H - 2 do px(X + W - 2, y, "2a2036", 0.16); px(X + 1, y, "ffffff", 0.25) end
  for _ = 1, 24 do px(X + 2 + rnd(W - 4), Y + H - 2 - rnd(5), "b8a888", 0.5) end
  -- Eyelets and lacing to the poles.
  for y = Y + 3, Y + H - 4, 14 do
    line(7, y - 1, X + 2, y + 1, "f0e8d0"); line(7, y + 1, X + 2, y, "a89878"); px(X + 2, y, "c8a850")
    line(X + W - 3, y + 1, 85, y - 1, "f0e8d0"); line(X + W - 3, y, 85, y + 1, "a89878"); px(X + W - 3, y, "c8a850")
  end
  return K
end
