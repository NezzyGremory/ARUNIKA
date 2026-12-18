-- Lettering for signs: KECIL 7 x 9 and BESAR 10 x 12, drawn dot by dot.
-- huruf.tulis(K, x, y, text, set, colour) returns the x after the last letter;
-- huruf.lebar(text, set) tells how wide it will be.

local function times(row, n) local t = {} for i = 1, n do t[i] = row end return t end
local function join(...) local t = {} for _, part in ipairs({ ... }) do for _, row in ipairs(type(part) == "table" and part or { part }) do t[#t + 1] = row end end return t end
local S = "##...##"
local KECIL = {
  U = join(times(S, 7), "#######", ".#####."), I = times("##", 9),
  N = join(S, "###..##", "####.##", "#######", "##.####", "##..###", times(S, 3)),
  V = join(times(S, 5), times(".##.##.", 2), "..###..", "...#..."),
  E = join(times("######", 2), "##....", times("#####.", 2), times("##....", 2), times("######", 2)),
  R = join("######.", "#######", S, S, "######.", "#####..", "##.##..", "##..##.", S),
  S = join(".#####.", "#######", S, "###....", ".#####.", "....###", S, "#######", ".#####."),
  T = join(times("######", 2), times("..##..", 7)),
  A = join("..###..", ".#####.", S, S, times("#######", 2), times(S, 3)),
  K = join(S, "##..##.", "##.##..", times("####...", 2), "##.##..", "##..##.", S, S),
  G = join(".#####.", "#######", times("##.....", 2), times("##..###", 2), S, "#######", ".#####."),
  [" "] = times("...", 9),
}
local B = "###....###"
local BESAR = {
  A = join("...####...", "..######..", ".###..###.", times(B, 3), times("##########", 2), times(B, 4)),
  R = join("########..", "#########.", "###...####", B, "###...####", "#########.", "########..", "###.###...", "###..###..", "###...###.", B, B),
  U = join(times(B, 9), "####..####", ".########.", "..######.."), I = times("###", 12),
  N = join(B, "####...###", "#####..###", "######.###", "##########", "###.######", "###..#####", "###...####", times(B, 4)),
  K = join(B, "###...###.", "###..###..", "###.###...", "######....", "#####.....", "######....", "###.###...", "###..###..", "###...###.", B, B),
  G = join("..#######.", ".#########", "####...###", times("###.......", 2), times("###..#####", 2), times(B, 2), "####...###", ".#########", "..#######."),
}
BESAR.jarak = 2
local M = { KECIL = KECIL, BESAR = BESAR }
function M.lebar(text, set) local w = -(set.jarak or 1) for n = 1, #text do w = w + #set[text:sub(n, n)][1] + (set.jarak or 1) end return w end
function M.tulis(K, x, y, text, set, colour)
  for n = 1, #text do
    local glyph = assert(set[text:sub(n, n)], "no letter " .. text:sub(n, n))
    for j, row in ipairs(glyph) do for i = 1, #row do if row:sub(i, i) == "#" then K.px(x + i - 1, y + j - 1, type(colour) == "function" and colour(j, #glyph) or colour) end end end
    x = x + #glyph[1] + (set.jarak or 1)
  end
  return x - (set.jarak or 1)
end
return M
