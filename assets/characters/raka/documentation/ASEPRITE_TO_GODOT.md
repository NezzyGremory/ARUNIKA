# Alur Aseprite ke Godot

Aseprite adalah tempat membuat dan mengedit. Godot hanya menerima hasil ekspor.
Sumber utama: `assets/characters/raka/source/raka.aseprite`. Jangan mengedit PNG di `exports/`,
karena akan tertimpa saat ekspor berikutnya.

Diuji dengan Aseprite 1.3.14-beta1 (`C:\Aseprite\Aseprite.exe`) dan Godot 4.8.

Sinkronisasi bersifat **semiotomatis**: Anda menyimpan di Aseprite, lalu menjalankan satu
perintah ekspor. Tidak ada live sync.

## 1. Membuka

Dari folder proyek:

```powershell
powershell -ExecutionPolicy Bypass -File .\assets\characters\raka\source\open.ps1
```

Atau dari Aseprite: `File > Open` (`Ctrl+O`), pilih `raka.aseprite`.

## 2. Mengedit

| Keperluan | Cara |
|---|---|
| Menggambar | `B` pensil, `E` penghapus, `I` ambil warna |
| Timeline | `Tab` untuk tampil atau sembunyi |
| Layer baru | `Shift+N` |
| Frame baru (salinan) | `Alt+N`, lalu ubah. Jangan biarkan sebagai duplikat |
| Durasi frame | pilih frame, tekan `P` |
| Tag animasi | klik ganda nama tag di timeline |
| Onion skin | `F3` |

File saat ini punya satu layer, `raka`. Ekspor menggabungkan semua layer yang **terlihat**;
layer tersembunyi tidak ikut. Untuk menjiplak concept, pakai
`Layer > New > New Reference Layer from File`; reference layer tidak ikut diekspor.

Aturan yang dijaga tes: canvas 48 x 64, kaki di baris paling bawah, tanpa pixel semi-transparan,
paling banyak 40 warna. Jangan ganti nama tag
(`idle`, `walk`, `run`, `jump`, `fall`, `interact`).

## 3. Preview animasi

Klik sebuah frame di dalam tag, lalu tekan `Enter` untuk memutar. `F7` membuka jendela preview
kecil yang tetap terlihat selagi Anda mengedit.

## 4. Simpan dan ekspor

Simpan dulu (`Ctrl+S`): ekspor membaca file yang tersimpan. Lalu:

```powershell
powershell -ExecutionPolicy Bypass -File .\assets\characters\raka\source\export.ps1
```

| Hasil | Isi |
|---|---|
| `exports/raka_idle.png` dan seterusnya | satu strip per animasi, untuk dilihat atau dipakai di luar Godot |
| `exports/raka_sheet.png` + `.json` | semua frame, durasi, dan tag; **ini yang dibaca Godot** |
| `resources/characters/raka_frames.tres` | `SpriteFrames` yang dipakai `Player`. Jangan diedit tangan |

Lokasi program lain bisa diberikan lewat `-Aseprite`, `-Godot`, `ASEPRITE_BIN`, atau `GODOT_BIN`.

## 5. Jalankan

Tekan `F5` di Godot. Jika tampilan editor masih memakai gambar lama, pilih
`Project > Reload Current Project`. Lalu jalankan `.\tests\run_tests.ps1`. Jika jumlah frame sengaja diubah,
sesuaikan angka di `test_raka_sprite_frames` (`tests/test_runner.gd`).

## File sekali pakai

`build_from_concept.py` dan `build_aseprite.lua` membuat versi awal `raka.aseprite` dari concept.
Skrip Lua menolak menimpa file yang sudah ada, supaya hasil edit tangan aman.
