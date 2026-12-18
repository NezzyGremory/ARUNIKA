-- Paints the shared sheets from their .lua paintings into .aseprite files, which are the source
-- of everything in ../exports. Existing files are never overwritten: move one away first.
--   Aseprite.exe -b --script-param dir=<this folder> --script build_shared.lua
local DIR = app.params["dir"]
assert(DIR, "pass --script-param dir=<source folder>")
ENV = DIR .. "/../.."
local lembar = dofile(ENV .. "/shared/source/lembar.lua")
for _, name in ipairs({ "pohon", "tanaman", "properti", "ubin" }) do
  local path = DIR .. "/" .. name .. ".aseprite"
  if app.fs.isFile(path) then
    print("kept " .. name .. ".aseprite")
  else
    -- Each sheet has its own dice, so painting one again never changes another.
    local seed = 20
    for i = 1, #name do seed = seed * 31 + name:byte(i) end
    seed = seed % 2147483648
    local function rnd(n) seed = (seed * 1103515245 + 12345) % 2147483648 return (seed // 65536) % n end
    lembar(path, dofile(DIR .. "/" .. name .. ".lua")(rnd), name == "ubin" and 128 or 512)
  end
end
