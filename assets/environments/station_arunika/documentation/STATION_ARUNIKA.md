# Stasiun Arunika

Area pertama: stasiun kecil di kota pesisir Jawa, sore hari.

## Membuka dan menjalankan

- Main: buka proyek di Godot, tekan `F5` (`scenes/world/game.tscn`).
- Lihat scene: `scenes/areas/station_arunika/station_arunika.tscn`.
- Ruang uji gerakan lama tetap ada: `scenes/main/main.tscn` (`F6`).

## Layout (lebar 1536 px, peron di y = 192)

| x | Zona | Isi |
|---|---|---|
| 0-480 | Peron | kereta berhenti, spawn di x = 120, papan nama, papan info, peti yang bisa dilompati |
| 480-800 | Ruang tunggu | papan jadwal, jam, bangku, tempat sampah |
| 800-1090 | Kios | Roti Senja, Es Teduh, etalase, meja |
| 1090-1340 | Loket | loket tiket, petugas, gerbang |
| 1340-1536 | Pintu keluar | petunjuk arah, gerbang keluar, trigger di x = 1512 |

`blockout.png` = blockout, `station_overview.png` = art, `screenshots/` = tangkapan dari game.

## Mengubah layout

Posisi, teks periksa, dialog, dan NPC ada di tabel pada `tools/build_station.gd`.

```powershell
& C:\Godot_v4.8-stable_win64.exe\Godot_v4.8-stable_win64_console.exe --headless --path . --script res://tools/build_station.gd -- --force
```

Perintah ini **menimpa** empat scene stasiun, termasuk editan tangan di editor. Tambahkan
`--blockout` untuk versi kotak-kotak.

## Art (Aseprite)

Sumber di `../source/*.aseprite`: satu layer dan satu slice per objek; NPC berupa frame dengan tag
`personN_idle/walk/sit` (canvas 48 x 64 seperti Raka, 4 frame per animasi). NPC digambar oleh
`build_npcs.lua`; versi lama ada di `station_npcs_v1.aseprite`. Lainnya digambar oleh `build_station_art.lua`
(scripting Aseprite, bukan lukisan tangan lewat GUI). Skrip itu tidak menimpa file yang sudah ada.

Setelah mengedit dan menyimpan:

```powershell
powershell -ExecutionPolicy Bypass -File .\assets\environments\station_arunika\source\export.ps1
```

Godot memakai hasil ekspor. Ukuran slice harus tetap sama dengan tabel `PIECES`; kalau posisi atau
ukuran slice berubah, jalankan ulang builder.

## Catatan

- Teks dialog dan teks periksa adalah **draf**, silakan diganti.
- Tujuan pintu keluar (`raka_house_placeholder.tscn`) hanya tempat sementara.
- NPC tidak punya fisika sehingga tidak pernah menghalangi; yang jauh dari kamera dijeda.
- Belum ada suara.

## Suasana

| Efek | Sumber |
|---|---|
| Awan bergerak | layer `clouds` di `station_background.aseprite` |
| Burung, daun gugur, kucing di atas peti, bayangan kaki | `assets/effects/ambience/*.aseprite` (`export.ps1`) |
| Cahaya lampu, sinar sore, debu cahaya | dibuat builder (node `Effects`) |
| Gradasi warna sore dan vignette | `assets/effects/ambience/evening.gdshader` (node `Atmosphere` di `game.tscn`) |

Kekuatan efek diatur di `tools/build_station.gd` (`_effects`) dan parameter shader `glow` / `shade`.
