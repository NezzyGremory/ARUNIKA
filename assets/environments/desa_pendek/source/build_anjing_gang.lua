-- The stray of Gang Kenanga at its breakfast, startled by a noise, and back to breakfast.
-- The same dog as build_anjing.lua draws. Columns: idle 4, makan 6, kaget 5, menoleh 4.
-- Never overwrites an existing file.
--   Aseprite.exe -b --script-param dir=<this folder> --script build_anjing_gang.lua

DOG = {
  file = "anjing_gang",
  coats = function(all) return { all[2] } end,
  poses = function(t)
    local function bent(legs) local l = {}; for i = 1, 4 do l[i] = { legs[i], 0 } end; return l end
    -- Head down, chewing; now and then the tail goes.
    local function eat(f)
      local dip, mouth = ({ 12, 13, 12, 13, 12, 10 })[f + 1], ({ 1, 0, 1, 0, 1, 0 })[f + 1]
      t.stand(0, t.rest, ({ 1, 2, 1, 2, 1, 1 })[f + 1], 0, dip, mouth, 0, f ~= 5)
    end
    -- Up in the air and down again on braced legs, ears flying. Nothing has touched it.
    local function start(f)
      local up = ({ 0, -3, -4, 0, 0 })[f + 1]
      local legs = ({ bent({ 0, 0, 0, 0 }), bent({ -3, 3, -3, 3 }), bent({ -4, 4, -4, 4 }), bent({ -3, 3, -3, 3 }), bent({ -1, 1, -1, 1 }) })[f + 1]
      if up < 0 then for i = 1, 4 do legs[i][2] = -up end end
      t.stand(up, legs, ({ 2, 1, 1, 3, 3 })[f + 1], ({ 0, -2, -2, -1, 0 })[f + 1], ({ 4, -1, -1, 0, 0 })[f + 1], 0, ({ 0, -3, -3, 1, 0 })[f + 1], true)
    end
    -- What was that? Head up, then tilted.
    local function wonder(f) t.stand(0, t.rest, ({ 3, 3, 2, 2 })[f + 1], 0, ({ -1, -1, 0, 0 })[f + 1], 0, ({ 0, 0, 1, 1 })[f + 1], f ~= 3) end
    return { { t.idle, 4 }, { eat, 6 }, { start, 5 }, { wonder, 4 } }
  end,
}
dofile(app.fs.joinPath(app.params["dir"], "build_anjing.lua"))
