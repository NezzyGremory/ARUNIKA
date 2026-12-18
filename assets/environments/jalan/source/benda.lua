-- Small things carried through the afternoon: a lollipop whole, one half eaten, and its bare stick.
local canvas = dofile(ENV .. "/desa_pendek/source/kanvas.lua")
local INK = "2a2230"

return function(rnd)
  local out = {}
  local function piece(name, w, h, paint) local K = canvas(w, h); paint(K); out[#out + 1] = { name, K } end
  local function candy(K, bite)
    -- The stick first, then a disc of sugar wound round and round.
    K.rect(5, 10, 1, 10, "f4eee4"); K.rect(6, 10, 1, 10, "c8beb4")
    K.oval(5.5, 5.5, 5, 5, INK)
    for y = 0, 10 do for x = 0, 10 do
      local dx, dy = x - 5, y - 5
      local r = math.sqrt(dx * dx + dy * dy)
      if r <= 4.3 then
        local a = math.atan(dy, dx)
        local ring = math.floor((r * 1.0 + a * 0.9 / math.pi * 2.2) + 8) % 3
        K.px(x, y, ({ "e8404c", "fbf2e4", "f488a0" })[ring + 1])
      end
    end end
    K.px(3, 2, "ffffff"); K.px(4, 1, "ffe8ec"); K.px(2, 3, "ffe8ec")
    if bite then
      for _, p in ipairs({ { 8, 2 }, { 9, 3 }, { 9, 4 }, { 8, 3 }, { 10, 3 }, { 9, 2 }, { 8, 1 }, { 10, 4 }, { 10, 5 }, { 9, 5 } }) do K.px(p[1], p[2], "00000000") end
    end
  end

  -- Paint a small picture from rows of letters; "." is clear.
  local function sketch(K, rows, palette)
    for y, row in ipairs(rows) do
      for x = 1, #row do
        local c = palette[row:sub(x, x)]
        if c then K.px(x - 1, y - 1, c) end
      end
    end
  end
  -- A fist closed round the stick, drawn over it: the hand that holds the sweet.
  piece("genggam", 5, 4, function(K)
    sketch(K, { ".III.", "IsssI", "IshsI", ".III." }, { I = "15131d", s = "e8ac8a", h = "f6c8a8" })
  end)
  -- A small fish, tail up and tail down: silver back, orange belly.
  local fish = { t = "e8883c", d = "1c2136", b = "384464", o = "7480a4", e = "ffffff" }
  -- Head to the left, for they swim up against the current.
  piece("ikan_a", 10, 4, function(K) sketch(K, { "...ddddd.t", ".dddbbbbtt", "ebbbbbbbbt", ".ooooooo.." }, fish) end)
  piece("ikan_b", 10, 4, function(K) sketch(K, { "...ddddd..", ".dddbbbbt.", "ebbbbbbbtt", ".ooooooo.t" }, fish) end)
  -- What the wind lifts out of the ripe rice: pale petals, pollen, a husk.
  piece("serbuk_a", 3, 3, function(K) sketch(K, { ".p.", "pyp", ".p." }, { p = "fff4cc", y = "ffd878" }) end)
  piece("serbuk_b", 2, 2, function(K) sketch(K, { "pp", "pp" }, { p = "fffbe8" }) end)
  piece("serbuk_c", 4, 2, function(K) sketch(K, { "hhhy", ".hyy" }, { h = "f0d070", y = "d8a840" }) end)
  piece("lolipop", 11, 20, function(K) candy(K, false) end)
  piece("lolipop_gigit", 11, 20, function(K) candy(K, true) end)
  piece("lolipop_batang", 3, 12, function(K) K.rect(1, 0, 1, 12, "f4eee4"); K.rect(2, 0, 1, 12, "c8beb4") end)
  return out
end
