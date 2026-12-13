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
| 800-1090 | Kios | Roti A, Es Teh Jumbo, etalase, meja |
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
`personN_idle/walk/sit` (canvas 48 x 64 seperti Raka, 4 frame per animasi: `idle`, `walk`, `sit`, `act`; 9 desain dengan wajah sendiri). NPC digambar oleh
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
- Pintu keluar menuju Desa Pendek (`docs/DESA_PENDEK.md`); belum ada jalan kembali.
- NPC tidak punya fisika sehingga tidak pernah menghalangi; yang jauh dari kamera dijeda.
- Belum ada suara.

## Suasana

| Efek | Sumber |
|---|---|
| Awan bergerak | layer `clouds` di `station_background.aseprite` |
| Burung, daun gugur, kucing di atas peti, bayangan kaki | `assets/effects/ambience/*.aseprite` (`export.ps1`) |
| Cahaya lampu, sinar sore, debu cahaya | dibuat builder (node `Effects`) |
| Cahaya, cuaca, angin | `docs/ENVIRONMENT_RENDERING.md` |

Kekuatan efek diatur di `tools/build_station.gd` (`_effects`) dan `resources/areas/station_arunika.tres`.

## Latar kota dan kegiatan warga

- Latar: `station_city.aseprite` (1024 px, layer `far` dan `mid`), kota pesisir rendah bergaya
  Pekalongan: ruko, toko batik, rumah peranakan, gedung lawas, masjid. Nama toko fiktif.
  Dibuat oleh `build_city.lua`, yang juga membuat `station_extras.aseprite` (becak, sepeda,
  koper, lapak koran, kain batik) dan layer `detail` pada `station_buildings.aseprite`.
  Layer `far`/`mid` di `station_background.aseprite` tidak dipakai lagi.
- Kegiatan (kolom `activity` pada `PEOPLE`): smoke, phone, drink, read, fan, watch,
  newspaper, sweep. Satu desain punya satu kegiatan (lihat `TRAITS` di `build_npcs.lua`).
- Kucing: `cat.aseprite` (sleep, sit, lick, stretch), urutannya di `scripts/world/station_cat.gd`.
- Burung dara (`pigeon.gd`) terbang saat Raka mendekat.

## Gaya jalanan (versi sekarang)

- Langit dan awan: `build_sky.lua` (versi lama: `station_background_v1.aseprite`).
- Rumah beratap genteng, pagar, toko, tiang dan kabel: layer `mid` di `station_city.aseprite`.
- Pohon (`station_trees.aseprite`), bayangan daun (`tree_shade.aseprite`), semak latar depan
  (`station_front.aseprite`). Posisi pohon: `TREES` di `tools/build_station.gd`;
  penggelapan karakter di bawah pohon: `scripts/world/tree_shade.gd`.
- Sinar sore datar (`SunBeams`) dihapus.

## Keramaian, adegan, dan obrolan

- Warga peron diam di tempat (berdiri atau duduk), satu desain per orang (baris 0-13, 15-17).
  Tidak ada yang mondar-mandir atau lewat menembus warung dan orang.
- Yang berjalan hanya pengelus kucing (`crowd.gd`, baris 14), di ruas yang kosong.
- Pasangan yang mengobrol berdiri sekitar 26 px dan saling berhadapan. `chatter.gd`
  menampilkan satu balon pada satu waktu; teksnya ada di `CHATTER_*` pada `tools/build_station.gd`.
- Kejadian: pengumuman, burung, angin, balon, kucing, tawar-menawar. Cuaca cerah: gerimis
  tidak ada di `EVENTS` maupun di `weathers` profil stasiun.

## Kereta dan UI

- Kereta datang satu kali saat game mulai, lalu pergi dan tidak kembali.
- HUD: kartu Raka kiri atas; petunjuk dan pengumuman di sisi kanan; tombol pintas di kanan
  bawah (menyala saat ditekan); ajakan "E - ..." di tengah, tepat di atas tombol.

## Pembuka, misi, dan kejar-kejaran

- Game mulai dengan `scenes/cinematic/intro.tscn`: tidur di kereta, mimpi, pengumuman, turun.
- Kartu misi "Pulang ke rumah" tampil di bawah kartu Raka.
- Kejadian `chase`: kucing mengejar wirog melewati Raka, yang kaget dan berkomentar.

## Tas, warung, dan warga mudik

- Tas: tombol `I` atau `Tab` (aksi `inventory`, didaftarkan oleh `scripts/ui/inventory_ui.gd`, bukan di `project.godot`).
  Barang ada di `resources/items/*.tres`; uang awal Rp500.000.
- Warung nasi megono di x 1350: tekan E dua kali untuk membeli (Rp8.000).
- Kucing bisa dielus dari bawah peti (`Interactables/PetCat`).
- `scripts/world/travellers.gd`: tiga warga mudik, masing-masing lewat satu kali.
- Langkah kaki: `scripts/player/footsteps.gd` + `step1-4.wav` (`tools/build_audio.py`).
- Animasi `fidget` (main HP) setelah 6 detik diam: `assets/characters/raka/source/add_fidget.lua`.
- Beringin dan warung: `source/build_warung.lua`.

## HP, angin, dan bayangan

- Di tas, tombol E memakai barang. HP membuka `scripts/ui/phone_ui.gd`; isi chat ada di
  `resources/dialogue/chats/*.tres` (teks sementara). W/S atau A/D memilih chat.
- Pohon bergoyang lewat `shaders/environment/foliage_wind.gdshader`.
- `scripts/world/cast_shadows.gd` (node `Shadows`) menggambar bayangan dari bentuk asli tiap benda.
  Bercak `GroundShadows` tidak digambar lagi, hanya dipakai untuk meredupkan orang di bawah pohon.
- Bayangan: dua lapisan `Node2D` (`Buildings` pucat, `Figures` lebih gelap). Jangan pakai
  `CanvasGroup`: di renderer Compatibility peron jadi keputihan.
- Plang roti diubah lewat `source/rename_bread_sign.lua`. Wallpaper HP: `assets/ui/phone/build_wallpaper.lua`.

## Sistem bersama

- Interaksi, orang, dan suasana dijelaskan di `docs/WORLD_SYSTEMS.md`.
- Umbul-umbul (`PENNANTS`) dibuat `source/build_umbul.lua`; spanduk batik dan umbul bergerak lewat
  `cloth_sway.gdshader`, kota di kejauhan memakai `background_haze.gdshader`.
- Warga mudik (`TRAVELLERS`) berhenti sebentar di tempat kosong, lalu jalan lagi.
- Dari rumah Raka orang bisa kembali ke stasiun (`SpawnPoints/FromHouse`); kereta tidak datang lagi.
- Lampu malam (`LIGHTS`), genangan (`PUDDLES`), dan warna jendela (`TOWN_PANES`, `BOOTH_PANES`)
  diatur di `tools/build_station.gd`. Hanya lampu `OLD_LAMP` yang berkedip.
- Pengelus kucing, warga mudik, dan merpati masuk dan keluar lewat tepi layar, tidak pernah muncul
  di tengah pandangan. Kucing berlari pulang ke petinya sesudah mengejar wirog.
