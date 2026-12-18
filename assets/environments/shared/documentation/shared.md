# Aset bersama: pohon, tanaman, perabot jalan, ubin

Untuk area mana pun, bukan hanya kampus.

## Konvensi

- Sumber: `source/*.aseprite`, satu layer dan satu slice per benda, latar transparan, 1 piksel = 1 piksel dunia.
- Gambar awal dibuat skrip Lua di `source/` yang dijalankan Aseprite lewat baris perintah. Belum ada
  sentuhan tangan di GUI Aseprite. Skrip tidak menimpa `.aseprite` yang sudah ada: setelah ini, edit
  file `.aseprite`-nya.
- Setelah mengedit: `source/export.ps1` (PNG + JSON slice), impor Godot, lalu
  `tools/build_uniru.gd -- --force`. Jangan lewatkan langkah terakhir: scene menyimpan letak tiap slice,
  dan `test_no_stale_pictures` gagal bila letaknya sudah berubah.
- Titik kaki benda ada di tengah bawah slice.

### `pohon.png` (512 x 323)

| Slice | Ukuran |
|---|---|
| `ketapang` | 96 x 138 |
| `mahoni` | 124 x 190 |
| `pucuk_merah` | 34 x 76 |
| `tabebuya` | 104 x 130 |
| `tanjung` | 108 x 132 |
| `trembesi` | 236 x 188 |

### `tanaman.png` (512 x 293)

| Slice | Ukuran |
|---|---|
| `bak_batu` | 96 x 34 |
| `hamparan_bunga` | 64 x 20 |
| `pagar_bunga` | 64 x 16 |
| `pagar_hidup` | 64 x 24 |
| `pakis` | 48 x 36 |
| `pisang_hias` | 40 x 48 |
| `pot_kotak` | 44 x 46 |
| `pot_panjang` | 76 x 38 |
| `pot_tinggi` | 32 x 60 |
| `rumpun` | 24 x 10 |
| `rumput_hias` | 40 x 32 |
| `semak_a` | 46 x 32 |
| `semak_b` | 34 x 24 |
| `siluet_dekat` | 512 x 110 |
| `siluet_jauh` | 512 x 96 |
| `sulur` | 64 x 34 |

### `properti.png` (512 x 157)

| Slice | Ukuran |
|---|---|
| `bangku_taman` | 58 x 28 |
| `genangan` | 60 x 10 |
| `got` | 30 x 6 |
| `halte` | 140 x 92 |
| `kaki` | 64 x 5 |
| `kerucut` | 14 x 20 |
| `lampu` | 34 x 124 |
| `motor_hijau` | 56 x 36 |
| `motor_merah` | 56 x 36 |
| `motor_putih` | 56 x 36 |
| `parkir_sepeda` | 112 x 38 |
| `rambu_jalan` | 26 x 66 |
| `rambu_parkir` | 24 x 66 |
| `teduh` | 160 x 16 |
| `tong_pilah` | 52 x 32 |

### `ubin.png` (128 x 48)

Petak 16 x 16, delapan per baris, dipakai `scenes/areas/uniru/street_tiles.tres` (TileMapLayer).

| Baris | Isi, kiri ke kanan |
|---|---|
| 0 trotoar (y 192) | polos, nat, aus, berlumut, retak, pemandu kuning, hijau kampus, selokan |
| 1 kanstin (y 208) | urutan sama, terakhir mulut selokan |
| 2 aspal (y 224) | polos x3, tambalan, retak, garis jalan, zebra, noda oli |

## Catatan

- `siluet_jauh` dan `siluet_dekat` berulang tiap 512 piksel. `sulur` digantung dari atas.
- `teduh` dan `kaki` adalah bayangan, bukan benda.
- Pustaka lukis: `lembar.lua` (menata lembar), `huruf.lua` (huruf), `daun.lua` (kuas daun dan kulit kayu);
  dasarnya `desa_pendek/source/kanvas.lua`.
- `motor_hijau`, `pot_panjang`, `bak_batu`, dan `pisang_hias` sudah jadi, tetapi belum dipakai di area kampus.
