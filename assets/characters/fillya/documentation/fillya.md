# Fillya

Sumber: `source/fillya.aseprite` (48 x 64, 75 frame) dan `source/fillya_potret.aseprite` (72 x 72,
9 frame). Keduanya dibuat lewat skrip Lua Aseprite (`build_fillya.lua`, `build_potret.lua`) yang
memperkecil dan mewarnai ulang gambar di `reference/`, lalu bisa diedit langsung di Aseprite.

- Animasi: idle 6, walk 12, run 12, talk 4, react 2, scared 4, glasses 2, raih 3, gandeng 12, ketik 6, lega 4, heran 4, cemberut 4.
- Mahasiswi Matematika di Universitas Arunika (UNIRU), teman sekelas Raka waktu SMA.
- Potret: normal, grateful, angry, relieved, scared, annoyed, confused, surprised, happy. Urutannya
  harus sama dengan `MOODS` di `scripts/characters/fillya.gd`.
- Tetap: sanggul ungu berantakan, kacamata, kaus, jaket, celana panjang, sneakers.
- Skrip Lua tidak menimpa file yang sudah ada. Setelah mengedit: `source/export.ps1`, lalu
  `tools/build_scene3_cast.gd`.
