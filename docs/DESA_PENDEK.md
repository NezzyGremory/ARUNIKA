# Desa Pendek, Arunika Utara, dan rumah Raka

Area kedua. Raka berjalan ke timur keluar stasiun, tiba sekitar pukul 20.00, menyusuri kampung,
lalu masuk rumah dua lantai keluarganya.

![Rumah Raka](screenshots/desa_pendek/desa6.png)

| Gapura | Pos ronda | Ibu Balqis |
|---|---|---|
| ![](screenshots/desa_pendek/desa1.png) | ![](screenshots/desa_pendek/desa2.png) | ![](screenshots/desa_pendek/balqis.png) |

| Jajanan | Ibu di dapur | Kamar Raka |
|---|---|---|
| ![](screenshots/desa_pendek/desa4.png) | ![](screenshots/desa_pendek/ibu_bicara.png) | ![](screenshots/desa_pendek/kamar.png) |

## Berkas

| Bagian | Scene | Pembuat | Sumber gambar |
|---|---|---|---|
| Kampung | `scenes/areas/desa_pendek/desa_pendek.tscn` | `tools/build_desa.gd` | `assets/environments/desa_pendek/source/` |
| Lantai bawah | `scenes/areas/raka_house/ground_floor.tscn` | `tools/build_raka_house.gd` | `assets/environments/raka_house/source/` |
| Lantai atas | `scenes/areas/raka_house/upper_floor.tscn` | sama | sama |

Posisi, rute, dan semua teks ada di bagian atas kedua skrip pembuat. Fungsi bersama ada di
`tools/area_builder.gd`, yang juga dipakai stasiun.

```powershell
godot --headless --path . --script res://tools/build_desa.gd -- --force
```

Pembuat menimpa scene. Kalau scene sudah diubah tangan di editor, perubahan itu hilang.

Gambar dibuat dengan skrip Lua yang dijalankan Aseprite (`build_desa.lua`, `build_warga.lua`,
`build_rumah.lua`), memakai kuas yang sama dengan kota di stasiun. Skrip tidak pernah menimpa
`.aseprite` yang sudah ada. Setelah mengedit sumber, jalankan `export.ps1` di folder yang sama.

## Peta kampung (x dalam piksel, lebar 1600)

| x | Isi |
|---|---|
| 75 | gapura, titik tiba |
| 225 | rumah dengan kakek di teras |
| 384 | pos ronda: catur, kopi, penjaga |
| 556 | rumah Ibu Balqis |
| 700 - 960 | gorengan, sate ayam, cilok dan pembelinya |
| 1031 | warung kelontong |
| 1208 | rumah Raka (pintu: E) |
| 1394 | rumah limasan kayu |
| 1537 | kebun, ujung jalan |

## Warga

21 orang, semuanya sudah ada sejak area dimuat dan tidak pernah dibuat atau dihapus saat
dimainkan: 14 punya tempat tetap (`npc.gd`), 7 berkeliling (`walker.gd`), dua di antaranya naik
sepeda.

- Rute adalah daftar perhentian: posisi, lama berhenti, animasi, arah hadap, dan sapaan.
- Berbalik arah hanya di luar ujung kampung atau setelah berhenti.
- Tiap rute punya lajur `y` sendiri. Tidak ada tabrakan fisik; yang lewat tampak berlapis.
- Tidak acak, jadi urutannya sama di setiap permainan.
- Yang jauh dari kamera tetap berjalan, hanya animasinya yang berhenti.

Sepeda adalah gambar utuh orang di atas sepeda (48 x 64, empat frame kayuhan). Belum ada animasi
naik, turun, atau berbelok.

## Dialog

- `extra_lines` yang diawali `Raka: ` tampil dengan nama dan wajah Raka.
- `again_lines` dipakai setelah percakapan pertama selesai (diingat selama sesi).
- `greeting` pada NPC adalah satu sapaan lewat gelembung saat Raka mendekat.
- Ibu Balqis, Ibu, Adik, pemain catur, dan penjaga ronda punya percakapan sendiri; tiga penjual
  menjual gorengan (Rp5.000), sate ayam (Rp18.000), dan cilok (Rp5.000).

## Setelah pukul 23.00

`scripts/world/late_night.gd` berlaku dari 23.00 sampai 06.00.

- Warga berjalan pulang ke ujung kampung dan baru disembunyikan di luar layar. Penjaga ronda tetap jaga.
- Wajan dan arang padam, suaranya berhenti, sebagian besar jendela gelap.
- Tiga anjing liar (`stray_dog.gd`, gambar dari `build_anjing.lua`) berjalan 8 frame, duduk,
  menggonggong, dan tidur.
- Kejadian acak (`village_events.gd`): kentongan, lolongan, anjing menyahut, kucing berantem,
  lampu dimatikan.
- Di rumah, Ibu dan Adik naik tangga lalu tidak diperlihatkan. Di kamar Adik hanya terlihat
  selimutnya.
- Pukul 06.00 mereka kembali, juga hanya di luar layar.

Jam berjalan 0,5 menit per detik. Di build debug, F9 lalu "Larut" langsung melompat ke 23.00.

## Tidur dan lemari

- Kasur Raka (`sleep_point.gd`): dari 18.00 sampai 06.00, E untuk tidur, bangun pukul 06.00.
- Lemari (`wardrobe_point.gd`): ganti antara jas almamater dan baju santai (kaos putih, celana
  pendek hitam, sandal). Pilihannya terbawa antar area, tetapi belum disimpan setelah game ditutup.

## Pagi

`scripts/world/morning.gd`, 06.00 sampai 10.00, di rumah: meja sarapan, langit siang di jendela,
Ibu di dapur, dan Adik berseragam SD di meja, dengan dialog pagi.

## Tanaman

Pohon mangga, rambutan, kelapa, bambu, rumput, dan bunga digambar di `build_flora.lua` dan diatur di
`TREES` dan `GREENERY` pada `tools/build_desa.gd`. Pohon stasiun tidak diubah.

## Sampah, genangan, pisang

Posisinya ada di `BANANAS`, `LITTER`, dan `PUDDLES` di `tools/build_desa.gd`. Genangan memakai
`water_reflection.gdshader`. Gambarnya dari `build_malam.lua`.

## Menu Esc

`scripts/ui/settings_menu.gd`: lanjut, volume musik, volume efek, layar penuh, keluar. Permainan
berhenti selama menu terbuka. Pilihan disimpan di `user://settings.cfg`. Kalau ada pesan atau tas
terbuka, Esc menutup itu dulu.

## Cahaya, asap, suara

- Profil `resources/areas/desa_pendek.tres` memakai cahaya pantai yang sama dengan stasiun, tanpa
  hujan. `arrive_at = 20` pada area memajukan jam saat pertama tiba; jam tidak pernah dimundurkan.
- Asap: `scenes/objects/food_smoke.tscn`, `rate` 0 sampai 1.
- Suara sintetis: `python tools/build_village_audio.py` menulis ke `assets/audio/desa_pendek/`.
  Gonggongan, lolongan, kentongan, jangkrik, gorengan, sate, obrolan samar (tanpa kata), TV, jam, bel sepeda, motor, dan musik
  pelan. Semuanya masih pengganti sementara yang layak diganti rekaman.

## Belum ada

- Jalan kembali dari kampung ke stasiun.
- Kursi, kasur, dan benda lain hanya bisa dilihat, belum bisa dipakai.
- Raka bisa berdiri menutupi orang yang diajak bicara.
- Gerakan naik tangga: pindah lantai lewat E dan fade.

| Menu Esc | Setelah jam 23 | Sampah dan genangan |
|---|---|---|
| ![](screenshots/desa_pendek/menu.png) | ![](screenshots/desa_pendek/malam1.png) | ![](screenshots/desa_pendek/sore_sampah.png) |

| Pagi | Baju santai | Anjing liar |
|---|---|---|
| ![](screenshots/desa_pendek/pagi_desa.png) | ![](screenshots/desa_pendek/santai.png) | ![](screenshots/desa_pendek/anjing1.png) |

## Efek cahaya

| Efek | Berkas |
|---|---|
| Gradasi bangunan dan bayangan awan | `depth_shade` pada `window_glow.gdshader` |
| Bayangan lebih pekat | `cast_shadows.gd`; kampung dan rumah punya `minimum_strength` |
| TV: gambar, pendar, cahaya | `tv_screen.gdshader`, `tv_spill.gdshader`, `tv_light.gd` |
| Sinar matahari pagi (06.00 sampai 11.00) | `sunbeam.gdshader`, `sun_beams.gd` |
| Suasana hangat rumah | `home_evening.tres`, `home_morning.tres` |

| Sinar pagi | TV malam |
|---|---|
| ![](screenshots/desa_pendek/p_bawah.png) | ![](screenshots/desa_pendek/r_tv.png) |

## Pagi: antar sekolah, SDN 1 Arunika, dan truk MBG

- Pukul 05.00 sampai 18.00 suara jangkrik diganti burung (`morning.wav`); suara orang di pos ronda diam.
- Setelah bangun, sepeda di depan rumah (06.00 sampai 10.00): E untuk mengantar Adik, berangkat pukul 07.00
  (`bike_point.gd`, `school_ride.gd`). Sepeda berhenti dekat kedai dan mereka jalan
  kaki ke gerbang (`SCENE_3.md`). Adik lalu tidak ada di rumah sampai 13.00.
- Raka bersepeda dipotong dari sprite Raka sendiri (`build_bonceng.lua`), Adik dari lembar warga.
- Jalan buntu di ujung timur menuju sekolah pada siang hari (`day_door.gd`).
- `tools/build_sekolah.gd`: sekolah, gerbang, kedai "Janji Jawa", pedagang, kegiatan pagi murid
  (`pupil.gd`, lihat `SCENE_3.md`), sepeda di lajurnya, pohon rindang, daun gugur dan angin (`wind_gusts.gd`).
- `meal_truck.gd`: sekali per sesi truk "Makan Bareng Guys" datang, membagikan makanan, jengat, lalu kabur.
- Suara jalan sekolah: `music_sekolah.wav` dan `ambient_sekolah.wav`, tanpa suara kerumunan.
- Setelah truk pergi, bel masuk berbunyi (`school_bell.gd`) dan semua murid lari masuk gerbang. Di luar
  pukul 06.00 sampai 10.00, atau setelah bel, jalan sudah tanpa murid. Tidur mengulang pagi sekolah.
- Sepeda (dipanggang di `build_bonceng.lua`) dan truk membawa bayangan kontak sendiri.
- Ornamen: rambu, banner Stop Bullying (`banner_bully.lua`), bendera berkibar 12 frame (`build_bendera.lua`), zebra cross, genangan, rumput, retakan, got, bangku, tong sampah, mading,
  lampu jalan, tiga kucing (`build_kucing.lua`), dan obrolan singkat warga.
- Kafe dilukis di `assets/environments/desa_pendek/source/kafe.lua` (atas kanvas `kanvas.lua`) mengikuti gambar
  konsep dari pemilik proyek.
- "Janji Jawa" adalah merek dagang nyata, dipakai atas permintaan pemilik proyek. Sebelum game
  disebarkan, minta izin atau ganti namanya di `build_sekolah.lua` dan `tools/build_sekolah.gd`.

| Berangkat | Sekolah | Truk |
|---|---|---|
| ![](screenshots/desa_pendek/naik.png) | ![](screenshots/desa_pendek/turun.png) | ![](screenshots/desa_pendek/jengat.png) |

## Celah bangunan yang sudah ditambal

- Atap rumah kayu (`rumah_c`): bayangan atap atas bersifat transparan dan jatuh di atas atap bawah sehingga langit
  terlihat sebagai garis di tengah rumah. Genteng digambar ulang di atasnya (`build_desa.lua`, `rumah_c`).
- Antara warung kelontong dan rumah Raka dulu ada lorong setinggi jalan yang menembus ke deretan rumah belakang.
  Sayap warung `samping` (26 px, slice terakhir `desa_rumah`) menutupnya; `HOUSES` dan `HOUSE_EDGES` di
  `tools/build_desa.gd` ikut ditambah.

