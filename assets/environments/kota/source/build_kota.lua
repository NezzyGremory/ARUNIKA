-- Paints the city centre from its .lua paintings into .aseprite files, the source of everything
-- in ../exports. An existing file is never overwritten: move it away first.
--   Aseprite.exe -b --script-param dir=<this folder> --script build_kota.lua
local DIR = app.params["dir"]
assert(DIR, "pass --script-param dir=<source folder>")
ENV = DIR .. "/../.."
local lembar = dofile(ENV .. "/shared/source/lembar.lua")
for _, spec in ipairs({ { "indomaret", 840 }, { "kota", 1100 } }) do
  local name = spec[1]
  local path = DIR .. "/" .. name .. ".aseprite"
  if app.fs.isFile(path) then
    print("kept " .. name .. ".aseprite")
  else
    local seed = 61
    for i = 1, #name do seed = seed * 31 + name:byte(i) end
    seed = seed % 2147483648
    local function rnd(n) n = math.max(1, math.floor(n)); seed = (seed * 1103515245 + 12345) % 2147483648 return (seed // 65536) % n end
    local T, out = dofile(DIR .. "/kit.lua")(rnd), {}
    local function piece(id, w, h, paint)
      local K = T.kertas(w, h); paint(K)
      out[#out + 1] = { id, K }
      local lit = K.terang()
      if lit then out[#out + 1] = { id .. "_nyala", lit } end
    end
    dofile(DIR .. "/" .. name .. ".lua")(T, piece)
    lembar(path, out, spec[2])
  end
end
