-- The running cat and the big sewer rat (wirog) it is after. Four frames each, facing
-- right. Never overwrites an existing file.
--   Aseprite.exe -b --script-param dir=<this folder> --script build_chase.lua

local DIR = app.params["dir"]
assert(DIR, "pass --script-param dir=<folder>")

local function hex(h)
  return app.pixelColor.rgba(tonumber(h:sub(1, 2), 16), tonumber(h:sub(3, 4), 16), tonumber(h:sub(5, 6), 16), 255)
end

local img
local function px(x, y, c) if x >= 0 and y >= 0 and x < img.width and y < img.height then img:drawPixel(x, y, c) end end
local function oval(cx, cy, rx, ry, c)
  for y = -ry, ry do for x = -rx, rx do
    if (x / (rx + 0.4)) ^ 2 + (y / (ry + 0.4)) ^ 2 <= 1 then px(cx + x, cy + y, c) end
  end end
end
local function line(x0, y0, x1, y1, c)
  local n = math.max(math.abs(x1 - x0), math.abs(y1 - y0), 1)
  for i = 0, n do px(math.floor(x0 + (x1 - x0) * i / n + 0.5), math.floor(y0 + (y1 - y0) * i / n + 0.5), c) end
end
local function outline(ink)
  local edge = {}
  for y = 0, img.height - 1 do for x = 0, img.width - 1 do
    if app.pixelColor.rgbaA(img:getPixel(x, y)) == 0 then
      for _, d in ipairs({ { 1, 0 }, { -1, 0 }, { 0, 1 }, { 0, -1 } }) do
        local nx, ny = x + d[1], y + d[2]
        if nx >= 0 and ny >= 0 and nx < img.width and ny < img.height
            and app.pixelColor.rgbaA(img:getPixel(nx, ny)) > 0 and img:getPixel(nx, ny) ~= ink then
          edge[#edge + 1] = { x, y } break
        end
      end
    end
  end end
  for _, e in ipairs(edge) do px(e[1], e[2], ink) end
end

local function save(name, width, height, draw)
  local path = DIR .. "/" .. name .. ".aseprite"
  if app.fs.isFile(path) then print("kept existing " .. name) return end
  local s = Sprite(width, height)
  for n = 1, 4 do
    if n > 1 then s:newEmptyFrame(n) end
    img = Image(width, height)
    draw(n)
    s:newCel(s.layers[1], n, img, Point(0, 0))
    s.frames[n].duration = 0.08
  end
  s:saveAs(path)
  print("made " .. name)
end

-- Gallop: stretched, landing, gathered, pushing off.
local LEGS = { { -5, 5 }, { -1, 1 }, { 3, -3 }, { -2, 2 } }

save("chase_cat", 34, 18, function(n)
  local K, O, D, L, C = hex("2a1d22"), hex("e09a4e"), hex("b0663a"), hex("fbf1dd"), hex("c8483c")
  local lift = (n == 1 or n == 4) and 1 or 0
  local back, front = LEGS[n][1], LEGS[n][2]
  line(10, 12, 10 + back, 16, D); line(12, 12, 12 + back, 16, O)
  line(20, 12, 20 + front, 16, D); line(22, 12, 22 + front, 16, O)
  oval(16, 10 - lift, 8, 4, O); oval(17, 12 - lift, 5, 1, L)
  for i = 12, 20, 4 do line(i, 7 - lift, i + 1, 9 - lift, D) end
  line(8, 9 - lift, 2, 5 + n % 2, O); line(8, 10 - lift, 2, 6 + n % 2, D)
  oval(26, 8 - lift, 4, 3, O)
  px(23, 4 - lift, O); px(23, 3 - lift, O); px(24, 4 - lift, O); px(29, 4 - lift, O); px(29, 3 - lift, O); px(28, 4 - lift, O)
  px(28, 7 - lift, hex("9ccf6a")); px(28, 6 - lift, K); px(30, 9 - lift, L); px(29, 10 - lift, L)
  line(23, 11 - lift, 25, 11 - lift, C)
  outline(K)
end)

save("rat", 30, 13, function(n)
  local K, G, D, P = hex("1d1a22"), hex("6b6672"), hex("4b4752"), hex("d9938f")
  local back, front = LEGS[n][1] // 2, LEGS[n][2] // 2
  line(8, 9, 8 + back, 11, D); line(17, 9, 17 + front, 11, D)
  line(8, 7, 4, 8 + n % 2, P); line(4, 8 + n % 2, 0, 6 + n % 2, P)
  oval(13, 7, 6, 3, G); oval(12, 6, 4, 1, hex("827d8a")); oval(20, 7, 3, 2, G); px(24, 8, G); px(24, 7, G); px(25, 8, P)
  oval(18, 4, 1, 1, P)
  px(22, 6, hex("e8503c")); px(26, 7, D); px(27, 6, D); px(26, 9, D)
  outline(K)
end)
