-- Two more coats for the cat: grey and white-patched, recoloured from the station's ginger
-- one, which is only read. Never overwrites an existing file.
--   Aseprite.exe -b --script-param dir=<this folder> --script build_kucing.lua

local DIR = app.params["dir"]
assert(DIR, "pass --script-param dir=<source folder>")
local rgba, pc = app.pixelColor.rgba, app.pixelColor
local COATS = {
  kucing_abu = { { 80, 52, 54, 66 }, { 130, 92, 96, 110 }, { 175, 132, 138, 152 }, { 256, 208, 212, 222 } },
  kucing_putih = { { 80, 74, 58, 60 }, { 130, 120, 100, 100 }, { 175, 236, 232, 222 }, { 256, 252, 250, 244 } },
}
for name, ramp in pairs(COATS) do
  local out = app.fs.joinPath(DIR, name .. ".aseprite")
  if app.fs.isFile(out) then print("kept existing " .. name) else
    local s = app.open(app.fs.joinPath(DIR, "../../../effects/ambience/cat.aseprite"))
    assert(s, "cannot open cat.aseprite")
    for _, cel in ipairs(s.cels) do
      local img = cel.image:clone()
      for it in img:pixels() do
        local c = it()
        local lum = (pc.rgbaR(c) * 3 + pc.rgbaG(c) * 6 + pc.rgbaB(c)) // 10
        if pc.rgbaA(c) > 0 and lum >= 45 then
          for _, step in ipairs(ramp) do
            if lum < step[1] then it(rgba(step[2], step[3], step[4], pc.rgbaA(c))) break end
          end
        end
      end
      cel.image = img
    end
    s:saveCopyAs(out)
    s:close()
    print("made " .. name)
  end
end
