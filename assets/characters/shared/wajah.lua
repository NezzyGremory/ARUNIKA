-- Who has which head: turns a person of the people kit into the traits kepala.lua draws.
-- By the number each face has had from the start: what is particular to it.
local GREY, DARK = "d8d4cc", "3a3444"
local WAJAH = {
  { jenggot = "6a5048" }, { lashes = true }, { mouth = "tawa" }, { lashes = true, kacamata = "7a4a3c" }, { lashes = true, eyes = "senang", mouth = "tawa" },
  { }, { kacamata = "5a5560", kumis = GREY, alis = GREY, keriput = true }, {}, { kumis = DARK, keriput = true }, { mouth = "buka" },
  { lashes = true, mouth = "tawa" }, { eyes = "kedip", keriput = true }, { mouth = "tawa" }, { kacamata = "3a3444" }, { jenggot = "5a4440" },
  { lashes = true, eyes = "senang", mouth = "tawa" }, { kumis = DARK, jenggot = "5a4440" }, {}, { kumis = GREY, alis = GREY, jenggot = GREY, keriput = true },
}
local RAMBUT = { short = { "pendek", "belah", "keriting" }, cap = "topi", officer = "topi", pony = "ekor", bob = "bob", hijab = "kerudung", bun = "sanggul", bald = "botak", peci = "peci", caping = "caping", kuncir = "kuncir" }
local KULIT = { { "f4c69e", "c49278", "ea9484", "f4dfc6" }, { "e2ab7c", "b07a58", "d47e68", "f0c59a" }, { "c98d62", "9c6646", "b86a54", "dfa87a" }, { "f7d2b0", "d09c80", "ee9c90", "fbe8d6" } }

return function(p, i, tone)
  local look = { dewasa = not p.small and p.head ~= "bob", skin = KULIT[tone], cloth = { p.A, p.a, p.D2 }, hat = { p.A, p.a, p.D2 }, pita = { p.A, p.D2 } }
  for k, v in pairs(WAJAH[p.face]) do look[k] = v end
  local hair = RAMBUT[p.head]
  look.hair = type(hair) == "table" and hair[i % 3 + 1] or hair
  if look.hair == "ekor" or look.hair == "bob" or look.hair == "sanggul" or look.hair == "kerudung" then
    look.lashes, look.kumis, look.jenggot = true, nil, nil
  end
  if look.alis == GREY then look.rambut = { "8c8880", "b8b4ac", "e4e0d8" } end
  return look
end
