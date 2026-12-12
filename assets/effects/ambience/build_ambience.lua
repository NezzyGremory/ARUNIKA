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

-- A cat dozing on the crate; the tail and one ear move.
local cat = { K = hex("0e0e15"), o = hex("d08a45"), d = hex("9c5a3a"), w = hex("f3ead7"), p = hex("e09a80") }
animation("cat", 18, 12, cat, {
  {
    "..................", "..........K...K...", ".........KoK.KoK..", ".........KoooooK..",
    "....KKKKKKoKoKoK..", "...KooddoooowpwK..", "..KooddooddowwwK..", "..KoooooooooooK...",
    ".KooooooooooooK...", "KoKooooooooowwK...", "KoKKwwKKKKKwwK....", ".KK...............",
  },
  {
    "..................", "..........K...K...", ".........KoK.KoK..", ".........KoooooK..",
    "....KKKKKKoKoKoK..", "...KooddoooowpwK..", "..KooddooddowwwK..", "K.KoooooooooooK...",
    "oKooooooooooooK...", "oKKooooooooowwK...", ".K.KwwKKKKKwwK....", "..................",
  },
  {
    "..................", "..............K...", "..........KK.KoK..", ".........KoooooK..",
    "....KKKKKKoKKKoK..", "...KooddoooowpwK..", "..KooddooddowwwK..", "..KoooooooooooK...",
    ".KooooooooooooK...", "KoKooooooooowwK...", "KoKKwwKKKKKwwK....", ".KK...............",
  },
}, 700)

-- The soft contact shadow under a person.
animation("shadow", 22, 5, { a = hex("1a1626", 70), b = hex("1a1626", 120) }, { {
  ".....aaaaaaaaaaaa.....", "..aaabbbbbbbbbbbbaaa..", "aaabbbbbbbbbbbbbbbbaaa",
  "..aaabbbbbbbbbbbbaaa..", ".....aaaaaaaaaaaa.....",
} }, 100)
