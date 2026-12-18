# Universitas Arunika (UNIRU)

Identitas asli: lengkung runcing sebagai gerbang, matahari terbit di dalamnya, buku terbuka di bawah.
Hijau tua, krem, emas. Logo dilukis satu fungsi (`source/lambang.lua`) dan dipakai di gerbang, gedung,
pos, umbul-umbul, panji, spanduk, dan papan peta.

## Konvensi

- Sumber: `source/*.aseprite`, satu layer dan satu slice per benda, latar transparan, 1 piksel = 1 piksel dunia.
- Gambar awal dibuat skrip Lua di `source/` yang dijalankan Aseprite lewat baris perintah. Belum ada
  sentuhan tangan di GUI Aseprite. Skrip tidak menimpa `.aseprite` yang sudah ada: setelah ini, edit
  file `.aseprite`-nya.
- Setelah mengedit: `source/export.ps1` (PNG + JSON slice), impor Godot, lalu
  `tools/build_uniru.gd -- --force`. Jangan lewatkan langkah terakhir: scene menyimpan letak tiap slice,
  dan `test_no_stale_pictures` gagal bila letaknya sudah berubah.
- Titik kaki benda ada di tengah bawah slice.

### `gerbang.png` (460 x 292)

| Slice | Ukuran |
|---|---|
| `daun_gerbang` | 40 x 78 |
| `gapura` | 224 x 188 |
| `lentera` | 12 x 16 |
| `pagar_besi` | 64 x 64 |
| `palang_lengan` | 88 x 8 |
| `palang_tiang` | 14 x 36 |
| `panji` | 46 x 30 |
| `papan_arah` | 60 x 76 |
| `papan_info` | 56 x 74 |
| `pilar` | 24 x 90 |
| `pos` | 92 x 98 |
| `pos_dalam` | 92 x 98 |
| `spanduk` | 124 x 24 |
| `tembok` | 64 x 64 |
| `tiang_panji` | 12 x 150 |
| `umbul` | 28 x 56 |

### `gedung.png` (460 x 322)

| Slice | Ukuran |
|---|---|
| `gedung` | 448 x 150 |
| `gedung_b` | 190 x 124 |
| `halaman` | 256 x 46 |
| `jalan_masuk` | 150 x 46 |

## Catatan

- `pos` berkaca tembus; `pos_dalam` dan satpam digambar di belakangnya.
- `halaman` menyambung ke samping. `pagar_besi` dan `tembok` selebar 64 dan menyambung satu sama lain.
- Warna kaca `3f6296`, `5a88bc`, `2f4874` menyala malam hari lewat `window_glow.gdshader`. Jangan diganti
  tanpa mengubah `PANES` di `tools/build_uniru.gd`.
- Bendera Merah Putih memakai `desa_pendek/exports/bendera_kibar.png`.
