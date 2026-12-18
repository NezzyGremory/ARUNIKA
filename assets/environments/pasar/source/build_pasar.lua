-- Paints the market's sheet from its .lua painting into a .aseprite file, the source of
-- everything in ../exports. An existing file is never overwritten: move it away first.
--   Aseprite.exe -b --script-param dir=<this folder> --script build_pasar.lua
local DIR = app.params["dir"]
assert(DIR, "pass --script-param dir=<source folder>")
ENV = DIR .. "/../.."
local lembar = dofile(ENV .. "/shared/source/lembar.lua")
for _, spec in ipairs({ { "pasar", 560 } }) do
  local name = spec[1]
  local path = DIR .. "/" .. name .. ".aseprite"
  if app.fs.isFile(path) then
    print("kept " .. name .. ".aseprite")
  else
    local seed = 40
    for i = 1, #name do seed = seed * 31 + name:byte(i) end
    seed = seed % 2147483648
    local function rnd(n) seed = (seed * 1103515245 + 12345) % 2147483648 return (seed // 65536) % n end
    lembar(path, dofile(DIR .. "/" .. name .. ".lua")(rnd), spec[2])
  end
end
