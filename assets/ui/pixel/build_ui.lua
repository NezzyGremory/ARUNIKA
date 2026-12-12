-- The pixel font, the UI frames and the moving parts of the train.
--   Aseprite.exe -b --script-param dir=<this folder> --script build_ui.lua
-- Existing .aseprite files are left alone. The .fnt metrics are rewritten each run.

local DIR = app.params["dir"]
assert(DIR, "pass --script-param dir=<folder>")

local function hex(h, a)
  return app.pixelColor.rgba(tonumber(h:sub(1, 2), 16), tonumber(h:sub(3, 4), 16), tonumber(h:sub(5, 6), 16), a or 255)
end

local img
local function px(x, y, c)
  if x >= 0 and y >= 0 and x < img.width and y < img.height then img:drawPixel(x, y, c) end
end
local function rect(x, y, w, h, c)
  for j = y, y + h - 1 do for i = x, x + w - 1 do px(i, j, c) end end
end
local function disc(cx, cy, r, c)
  for y = -r, r do for x = -r, r do
    if x * x + y * y <= r * r + r * 0.6 then px(cx + x, cy + y, c) end
  end end
end

local function save(name, width, height, frames, draw)
  local path = DIR .. "/" .. name .. ".aseprite"
  if app.fs.isFile(path) then return end
  local s = Sprite(width, height)
  for n = 1, frames do
    if n > 1 then s:newEmptyFrame(n) end
    img = Image(width, height)
    draw(n)
    s:newCel(s.layers[1], n, img, Point(0, 0))
  end
  s:saveAs(path)
  print("made " .. name)
end

---------------------------------------------------------------- font
-- The classic 5 x 7 dot pattern, ASCII 32 to 126, five column bytes per glyph.
local DATA = [[
0000000000 00005f0000 0007000700 147f147f14 242a7f2a12 2313086462 3649552250 0005030000
001c224100 0041221c00 14083e0814 08083e0808 0050300000 0808080808 0060600000 2010080402
3e5149453e 00427f4000 4261514946 2141454b31 1814127f10 2745454539 3c4a494930 0171090503
3649494936 064949291e 0036360000 0056360000 0814224100 1414141414 0041221408 0201510906
324979413e 7e1111117e 7f49494936 3e41414122 7f4141221c 7f49494941 7f09090901 3e4149497a
7f0808087f 00417f4100 2040413f01 7f08142241 7f40404040 7f020c027f 7f0408107f 3e4141413e
7f09090906 3e4151215e 7f09192946 4649494931 01017f0101 3f4040403f 1f2040201f 3f4038403f
6314081463 0708700807 6151494543 007f414100 0204081020 0041417f00 0402010204 4040404040
0001020400 2054545478 7f48444438 3844444420 384444487f 3854545418 087e090102 0c5252523e
7f08040478 00447d4000 2040443d00 7f10284400 00417f4000 7c04180478 7c08040478 3844444438
7c14141408 081414187c 7c08040408 4854545420 043f444020 3c4040207c 1c2040201c 3c4030403c
4428102844 0c5050503c 4464544c44 0008364100 00007f0000 0041360800 0804081008
]]

local glyphs = {}
for word in DATA:gmatch("%x+") do glyphs[#glyphs + 1] = word end
assert(#glyphs == 95, "expected 95 glyphs, got " .. #glyphs)

local metrics = {}
for i, word in ipairs(glyphs) do
  local columns, first, last = {}, nil, nil
  for c = 0, 4 do
    columns[c] = tonumber(word:sub(c * 2 + 1, c * 2 + 2), 16)
    if columns[c] ~= 0 then first = first or c last = c end
  end
  local code = 31 + i
  metrics[i] = { code = code, columns = columns, first = first or 0, width = first and (last - first + 1) or 0 }
end

-- Letters with tails need two rows under the baseline.
local TAILS = {
  g = { ".....", ".....", ".####", "#...#", "#...#", "#...#", ".####", "....#", ".###." },
  j = { "...#", "....", "..##", "...#", "...#", "...#", "...#", "#..#", ".##." },
  p = { ".....", ".....", "####.", "#...#", "#...#", "#...#", "####.", "#....", "#...." },
  q = { ".....", ".....", ".####", "#...#", "#...#", "#...#", ".####", "....#", "....#" },
  y = { ".....", ".....", "#...#", "#...#", "#...#", "#...#", ".####", "....#", ".###." },
}

save("pixel_font", 96, 60, 1, function()
  for i, m in ipairs(metrics) do
    local ox, oy = ((i - 1) % 16) * 6, ((i - 1) // 16) * 10
    local tail = TAILS[string.char(m.code)]
    if tail then
      for row, line in ipairs(tail) do
        for c = 1, #line do
          if line:sub(c, c) == "#" then px(ox + c - 1, oy + row - 1, hex("ffffff")) end
        end
      end
    else
      for c = 0, m.width - 1 do
        for row = 0, 6 do
          if (m.columns[m.first + c] >> row) & 1 == 1 then px(ox + c, oy + row, hex("ffffff")) end
        end
      end
    end
  end
end)
for _, m in ipairs(metrics) do
  local tail = TAILS[string.char(m.code)]
  if tail then m.width = #tail[1] end
end

do
  local out = assert(io.open(DIR .. "/pixel_font.fnt", "w"))
  out:write('info face="arunika" size=10\n')
  out:write('common lineHeight=11 base=8 scaleW=96 scaleH=60 pages=1\n')
  out:write('page id=0 file="pixel_font.png"\n')
  out:write("chars count=" .. #metrics .. "\n")
  for i, m in ipairs(metrics) do
    out:write(string.format("char id=%d x=%d y=%d width=%d height=9 xoffset=0 yoffset=1 xadvance=%d page=0 chnl=15\n",
      m.code, ((i - 1) % 16) * 6, ((i - 1) // 16) * 10, math.max(1, m.width), m.width == 0 and 4 or m.width + 1))
  end
  out:close()
end

---------------------------------------------------------------- frames
local INK, WOOD, WOODL, GOLD = hex("14101e"), hex("7a5236"), hex("b98457"), hex("f2c45a")
local NAVY, NAVYL = hex("1d2444", 244), hex("2c3762", 244)

local function frame(w, h, fill, inner)
  rect(1, 0, w - 2, h, INK); rect(0, 1, w, h - 2, INK)
  rect(1, 1, w - 2, h - 2, WOOD)
  rect(2, 1, w - 4, 1, WOODL); rect(1, 2, 1, h - 4, WOODL)
  rect(3, 3, w - 6, h - 6, INK)
  rect(4, 4, w - 8, h - 8, fill)
  if inner then rect(4, 4, w - 8, 1, inner) end
end

local function corner(x, y)
  rect(x, y, 4, 4, INK); rect(x + 1, y + 1, 2, 2, GOLD); px(x + 1, y + 1, hex("fff0b8"))
end

save("panel", 24, 24, 1, function()
  frame(24, 24, NAVY, NAVYL)
  corner(0, 0); corner(20, 0); corner(0, 20); corner(20, 20)
end)

save("plate", 16, 14, 1, function()
  rect(1, 0, 14, 14, INK); rect(0, 1, 16, 12, INK)
  rect(1, 1, 14, 12, GOLD); rect(1, 1, 14, 1, hex("ffe39a")); rect(1, 11, 14, 2, hex("b98a34"))
end)

save("portrait_frame", 32, 32, 1, function()
  frame(32, 32, hex("8fc4d6"))
  rect(4, 16, 24, 12, hex("b9d9d2"))
  corner(0, 0); corner(28, 0); corner(0, 28); corner(28, 28)
end)

save("key", 11, 12, 1, function()
  rect(1, 0, 9, 12, INK); rect(0, 1, 11, 10, INK)
  rect(1, 1, 9, 8, hex("f4ead2")); rect(1, 9, 9, 2, hex("b4a488"))
end)

save("arrow", 7, 7, 2, function(n)
  local y = n
  for i = 0, 3 do rect(i, y + i, 7 - i * 2, 1, GOLD) end
end)

save("bell", 9, 10, 1, function()
  disc(4, 4, 3, GOLD); rect(1, 4, 7, 4, GOLD); rect(0, 7, 9, 2, hex("b98a34")); px(4, 0, GOLD); px(4, 9, GOLD); px(3, 2, hex("fff0b8"))
end)

---------------------------------------------------------------- train parts and balloon
save("wheel", 17, 17, 4, function(n)
  disc(8, 8, 8, hex("1c1824")); disc(8, 8, 6, hex("5b5560")); disc(8, 8, 4, hex("3a3542"))
  local a = (n - 1) * math.pi / 8
  for k = 0, 3 do
    local t = a + k * math.pi / 2
    for r = 1, 5 do px(math.floor(8 + math.cos(t) * r + 0.5), math.floor(8 + math.sin(t) * r + 0.5), hex("b8b2b0")) end
  end
  disc(8, 8, 1, hex("e8dcc0"))
end)

save("door_leaf", 13, 52, 1, function()
  rect(0, 0, 13, 52, hex("1c1824")); rect(1, 1, 11, 50, hex("356468")); rect(1, 1, 2, 50, hex("4f8a86"))
  rect(3, 6, 7, 18, hex("1c1824")); rect(4, 7, 5, 16, hex("9cc6c8")); rect(4, 7, 2, 8, hex("d8efe8"))
  rect(9, 30, 1, 6, hex("e9b95a"))
end)

save("balloon", 9, 20, 1, function()
  disc(4, 4, 4, hex("d9584e")); px(2, 2, hex("ffb0a0")); px(3, 2, hex("ffb0a0")); px(2, 3, hex("ffb0a0"))
  px(4, 9, hex("a83c3c"))
  for y = 10, 19 do px(4 + ((y // 2) % 2), y, hex("f3ead7")) end
end)

save("bubble", 12, 12, 1, function()
  rect(2, 0, 8, 12, INK); rect(0, 2, 12, 8, INK); rect(1, 1, 10, 10, INK)
  rect(2, 1, 8, 10, hex("fbf4e2")); rect(1, 2, 10, 8, hex("fbf4e2")); rect(2, 9, 8, 2, hex("e4d8bc"))
end)
