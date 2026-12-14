-- Small things of a school morning: the doors standing open, and a game of marbles.
-- Never overwrites an existing file.
--   Aseprite.exe -b --script-param dir=<this folder> --script build_pagi.lua

local DIR = app.params["dir"]
assert(DIR, "pass --script-param dir=<source folder>")

KIT = function(k)
  local hex, px, rect, box, line, disc = k.hex, k.px, k.rect, k.box, k.line, k.disc
  local INK = k.INK
  -- Laid over the shut doors of the school: both leaves folded back, the corridor behind.
  local function doors()
    rect(0, 0, 56, 44, hex("241c2c")); rect(8, 2, 40, 42, hex("3a3044"))
    for i = 0, 9 do line(8 + i, 2 + i // 2, 8 + i, 43, hex(i % 5 == 0 and "2c2436" or "463a50")); line(47 - i, 2 + i // 2, 47 - i, 43, hex(i % 5 == 0 and "2c2436" or "463a50")) end
    rect(18, 7, 20, 25, hex("c8b48c")); rect(18, 7, 20, 3, hex("e8d8ac")); rect(23, 13, 10, 8, hex("3c5c4c")); line(23, 21, 32, 21, hex("e8d8ac"))
    line(25, 16, 29, 16, hex("d0dcd0")); line(25, 18, 27, 18, hex("d0dcd0"))
    for j = 0, 11 do rect(18 - j * 10 // 12, 32 + j, 20 + 2 * (j * 10 // 12), 1, hex(j % 4 == 3 and "6c5a58" or (j % 2 == 0 and "94806c" or "8a7664"))) end
    rect(24, 3, 8, 2, hex("fff3c4"))
    for _, x in ipairs({ 0, 49 }) do
      rect(x, 0, 7, 44, hex("6a4632")); line(x, 0, x, 43, INK); line(x + 6, 0, x + 6, 43, INK)
      rect(x + 2, 5, 3, 13, hex("5f7a9c")); line(x + 2, 16, x + 4, 8, hex("a8c4d8")); rect(x + 2, 25, 3, 13, hex("7c563e")); px(x == 0 and 5 or 50, 23, hex("f0d890"))
    end
    line(0, 0, 55, 0, INK)
  end
  -- Scratched in the dust with a stick.
  local function ring()
    for a = 0, 95 do
      local t = a * math.pi / 48
      local x, y = math.floor(24 + math.cos(t) * 22 + 0.5), math.floor(7 + math.sin(t) * 5 + 0.5)
      if a % 9 ~= 0 then px(x, y, hex("d8c8a4")); px(x, y + 1, hex("5c5450")) end
    end
    for _, p in ipairs({ { 14, 8 }, { 31, 5 }, { 36, 9 } }) do px(p[1], p[2], hex("b8a888")) end
  end
  local function marble(c, d) return function() rect(1, 0, 2, 4, hex(c)); rect(0, 1, 4, 2, hex(c)); px(1, 1, hex("ffffff")); px(2, 3, hex(d)); px(3, 2, hex(d)); px(2, 2, hex(d)) end end
  local list, slices, x = { { "pintu_buka", 56, 44, doors }, { "lingkaran", 48, 14, ring }, { "kelereng_a", 4, 4, marble("58c0e8", "2c78a8") },
    { "kelereng_b", 4, 4, marble("f08048", "b04c24") }, { "kelereng_c", 4, 4, marble("70d080", "388c50") }, { "kelereng_d", 4, 4, marble("e070b8", "983c78") } }, {}, 0
  for _, e in ipairs(list) do slices[#slices + 1] = { e[1], x, e[2], e[3] }; x = x + e[2] + 2 end
  k.save("desa_pagi", x, 44, { { "pagi", function() for i, e in ipairs(list) do k.at(slices[i][2], 0); e[4]() end; k.at(0, 0) end } }, slices)
end

dofile(app.fs.joinPath(DIR, "../../station_arunika/source/build_city.lua"))
