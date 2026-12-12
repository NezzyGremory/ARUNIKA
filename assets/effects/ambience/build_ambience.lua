-- Small living details for outdoor areas. Never overwrites an existing file.
--   Aseprite.exe -b --script-param dir=<this folder> --script build_ambience.lua

local DIR = app.params["dir"]
assert(DIR, "pass --script-param dir=<folder>")

local function hex(h, a)
  return app.pixelColor.rgba(tonumber(h:sub(1, 2), 16), tonumber(h:sub(3, 4), 16), tonumber(h:sub(5, 6), 16), a or 255)
end

local function animation(name, width, height, palette, frames, ms)
  local path = DIR .. "/" .. name .. ".aseprite"
  if app.fs.isFile(path) then print("kept existing " .. name) return end
  local s = Sprite(width, height)
  for n, rows in ipairs(frames) do
    if n > 1 then s:newEmptyFrame(n) end
    local img = Image(width, height)
    for j, row in ipairs(rows) do
      for i = 1, #row do
        local colour = palette[row:sub(i, i)]
        if colour then img:drawPixel(i - 1, j - 1, colour) end
      end
    end
    s:newCel(s.layers[1], n, img, Point(0, 0))
    s.frames[n].duration = ms / 1000
  end
  s:saveAs(path)
  print("made " .. name)
end

animation("bird", 9, 5, { k = hex("3a3550") }, {
  { "k.......k", ".k.....k.", "..kk.kk..", "....k....", "........." },
  { ".........", "kk.....kk", "..kkkkk..", "....k....", "........." },
  { ".........", ".........", "kkkkkkkkk", "....k....", "........." },
  { ".........", ".........", "..kkkkk..", ".k..k..k.", "k.......k" },
}, 110)

animation("leaf", 5, 4, { a = hex("d08a45"), b = hex("9c5a3a"), c = hex("e9b95a") }, {
  { ".ca..", "caab.", ".abb.", "...b." },
  { ".....", "ccaab", ".abbb", "....." },
  { "...c.", ".caa.", "baa..", "b...." },
  { "..c..", "..a..", "..a..", "..b.." },
}, 180)

-- The station cat: sleeping, sitting, washing and stretching, four frames each.
do
  local path = DIR .. "/cat.aseprite"
  if app.fs.isFile(path) then print("kept existing cat")
  else
    local K, O, D, L = hex("2a1d22"), hex("e09a4e"), hex("b0663a"), hex("f6c27c")
    local W, P, G, C = hex("fbf1dd"), hex("e78f86"), hex("9ccf6a"), hex("c8483c")
    local img
    local function px(x, y, c) if x >= 0 and y >= 0 and x < img.width and y < img.height then img:drawPixel(x, y, c) end end
    local function oval(cx, cy, rx, ry, c)
      for y = -ry, ry do for x = -rx, rx do
        if (x / (rx + 0.4)) ^ 2 + (y / (ry + 0.4)) ^ 2 <= 1 then px(cx + x, cy + y, c) end
      end end
    end
    local function tail(points)
      for i = 1, #points - 1 do
        local a, b = points[i], points[i + 1]
        for t = 0, 8 do
          local x = math.floor(a[1] + (b[1] - a[1]) * t / 8 + 0.5)
          local y = math.floor(a[2] + (b[2] - a[2]) * t / 8 + 0.5)
          px(x, y, i == #points - 1 and D or O); px(x, y + 1, i == #points - 1 and D or O)
        end
      end
    end
    -- eyes: "open", "shut" or "blink"
    local function head(x, y, eyes, ear, mouth)
      oval(x, y, 4, 3, O)
      for i = 0, 2 do
        px(x - 4 + i, y - 3 - i, O); px(x - 3 + i, y - 3, O)
        px(x + 4 - i, y - 3 - i + ear, O); px(x + 3 - i, y - 3, O)
      end
      px(x - 3, y - 4, P); px(x + 3, y - 4 + ear, P)
      px(x, y - 3, D); px(x - 1, y - 2, D); px(x + 1, y - 2, D)
      oval(x + 1, y + 2, 2, 1, W)
      px(x + 1, y + 1, P)
      if eyes == "open" then px(x - 2, y, G); px(x - 2, y - 1, K); px(x + 3, y, G); px(x + 3, y - 1, K)
      else px(x - 3, y, K); px(x - 2, y, K); px(x + 2, y, K); px(x + 3, y, K) end
      if mouth then px(x + 1, y + 2, C); px(x + 1, y + 3, C) end
      px(x - 5, y + 1, W); px(x + 6, y + 1, W); px(x - 5, y + 3, W); px(x + 6, y + 3, W)
    end
    local function stripes(x, y, n)
      for i = 0, n - 1 do px(x + i * 3, y, D); px(x + i * 3, y + 1, D); px(x + i * 3 + 1, y + 2, D) end
    end
    local function outline()
      local edge = {}
      for y = 0, img.height - 1 do for x = 0, img.width - 1 do
        if app.pixelColor.rgbaA(img:getPixel(x, y)) == 0 then
          for _, d in ipairs({ { 1, 0 }, { -1, 0 }, { 0, 1 }, { 0, -1 } }) do
            local nx, ny = x + d[1], y + d[2]
            if nx >= 0 and ny >= 0 and nx < img.width and ny < img.height and app.pixelColor.rgbaA(img:getPixel(nx, ny)) > 0 then
              local v = img:getPixel(nx, ny)
              if v ~= K and v ~= W then edge[#edge + 1] = { x, y } break end
            end
          end
        end
      end end
      for _, e in ipairs(edge) do px(e[1], e[2], K) end
    end

    local poses = {
      sleep = function(i)
        local b = (i == 2 or i == 3) and 1 or 0
        oval(12, 13 - b, 9, 4 + b, O); oval(12, 11 - b, 7, 2, L); stripes(8, 9 - b, 3)
        head(19, 13, "shut", (i == 4) and 1 or 0)
        tail({ { 4, 14 }, { 6, 17 }, { 14, 17 }, { 16 + (i % 2), 16 } })
        if i >= 2 then px(24, 8 - i, W); px(25, 7 - i, W) end
      end,
      sit = function(i)
        local tips = { { 2, 15 }, { 1, 12 }, { 2, 9 }, { 1, 12 } }
        tail({ { 9, 16 }, { 4, 17 }, tips[i] })
        oval(12, 13, 5, 4, O); oval(14, 10, 4, 4, O); oval(15, 13, 2, 3, W); stripes(8, 11, 2)
        oval(14, 17, 1, 0, W); oval(18, 17, 1, 0, W)
        head(16, 6, i == 4 and "shut" or "open", 0)
        px(13, 10, C); px(14, 10, C); px(15, 10, C); px(16, 10, C); px(15, 11, hex("f0c850"))
      end,
      lick = function(i)
        tail({ { 9, 16 }, { 5, 17 }, { 2, 16 - i % 2 } })
        oval(12, 13, 5, 4, O); oval(14, 10, 4, 4, O); oval(15, 13, 2, 3, W); stripes(8, 11, 2)
        oval(14, 17, 1, 0, W)
        local dip = (i == 2 or i == 4) and 1 or 0
        head(15, 7 + dip, "shut", 0)
        oval(19, 11 - (i % 2), 1, 2, O); px(19, 9 - (i % 2), W); px(20, 9 - (i % 2), W)
        if dip == 1 then px(17, 11, P); px(18, 11, P) end
      end,
      stretch = function(i)
        local r = ({ 1, 2, 3, 2 })[i]
        tail({ { 4, 12 - r }, { 2, 7 - r }, { 4 + (i % 2), 3 } })
        oval(8, 12 - r, 4, 3, O); oval(13, 14 - r // 2, 5, 2, O); oval(17, 15, 3, 2, O); stripes(8, 9 - r, 3)
        for j = 12 - r, 17 do px(6, j, O); px(7, j, O); px(9, j, D) end
        oval(6, 17, 1, 0, W)
        for x = 18, 24 do px(x, 17, x > 21 and W or O); px(x, 16, x > 21 and W or O) end
        head(19, 11 + (i == 3 and 1 or 0), i == 3 and "shut" or "open", 0, i == 3)
      end,
    }
    local order = { "sleep", "sit", "lick", "stretch" }
    local s = Sprite(26, 19)
    local frame = 0
    for _, name in ipairs(order) do
      local first = frame + 1
      for i = 1, 4 do
        frame = frame + 1
        if frame > 1 then s:newEmptyFrame(frame) end
        img = Image(26, 19)
        poses[name](i)
        outline()
        s:newCel(s.layers[1], frame, img, Point(0, 0))
        s.frames[frame].duration = 0.3
      end
      s:newTag(first, frame).name = name
    end
    s:saveAs(path)
    print("made cat")
  end
end

-- A pigeon: standing, pecking, stepping and flapping.
animation("pigeon", 11, 9, { k = hex("2a2433"), g = hex("8f96a8"), d = hex("5f667c"), w = hex("dfe2e8"), t = hex("5f9a8a"), o = hex("d98a3c") }, {
  { "......kk...", ".....kggko.", ".....kttk..", "..kkkggtk..", ".kdggggggk.", "kddddggwk..", ".kkddggk...", "....ko.o...", "....o..o..." },
  { "...........", "...........", "...kkk.....", "..kgggkk...", ".kdggggtkk.", "kddddggttgk", ".kkddggkkgk", "....ko.o.o.", "....o..o..." },
  { "......kk...", ".....kggko.", ".....kttk..", "..kkkggtk..", ".kdggggggk.", "kddddggwk..", ".kkddggk...", "...o....o..", "...o....o.." },
  { "..kk.......", "..kdk......", "..kddk.kk..", "...kddkggko", ".kkkddkttk.", "kggggggtk..", ".kkgggwk...", "....kkk....", "..........." },
  { "...........", "......kk...", ".....kggko.", ".....kttk..", ".kkkkggtk..", "kggdddggk..", ".kkkdddwk..", "....kddk...", ".....kk...." },
}, 140)

-- The soft contact shadow under a person.
animation("shadow", 22, 5, { a = hex("1a1626", 70), b = hex("1a1626", 120) }, { {
  ".....aaaaaaaaaaaa.....", "..aaabbbbbbbbbbbbaaa..", "aaabbbbbbbbbbbbbbbbaaa",
  "..aaabbbbbbbbbbbbaaa..", ".....aaaaaaaaaaaa.....",
} }, 100)
