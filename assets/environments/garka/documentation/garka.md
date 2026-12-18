# GARKA

Kedai kopi fiktif di sebelah kampus.

## Konvensi

- Sumber: `source/*.aseprite`, satu layer dan satu slice per benda, latar transparan, 1 piksel = 1 piksel dunia.
- Gambar awal dibuat skrip Lua di `source/` yang dijalankan Aseprite lewat baris perintah. Belum ada
  sentuhan tangan di GUI Aseprite. Skrip tidak menimpa `.aseprite` yang sudah ada: setelah ini, edit
  file `.aseprite`-nya.
- Setelah mengedit: `source/export.ps1` (PNG + JSON slice), impor Godot, lalu
  `tools/build_uniru.gd -- --force`. Jangan lewatkan langkah terakhir: scene menyimpan letak tiap slice,
  dan `test_no_stale_pictures` gagal bila letaknya sudah berubah.
- Titik kaki benda ada di tengah bawah slice.

### `garka.png` (320 x 451)

| Slice | Ukuran |
|---|---|
| `garka_bar` | 100 x 56 |
| `garka_dalam` | 304 x 156 |
| `garka_meja` | 34 x 24 |
| `garka_muka` | 304 x 156 |
| `kursi` | 16 x 28 |
| `papan_gantung` | 42 x 112 |
| `papan_menu` | 42 x 52 |
| `payung` | 84 x 88 |

## Catatan

- Urutan lapis: `garka_dalam`, barista, `garka_bar`, pengunjung dan meja, lalu `garka_muka` (kacanya tembus).
- Warna lampu `f4d492`, `f2d58a`, `fff3c4`, `f4e8b0` menyala malam hari.
- Interiornya hiasan. Tidak ada pintu masuk atau interaksi.
