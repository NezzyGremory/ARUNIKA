# Universitas Arunika dan GARKA

Tanpa bendera cerita, kampus hanya lingkungan: tidak ada misi, dialog, atau interaksi. Satu-satunya cerita di sini
adalah tur pagi Fillya (bagian berikut).

## Tur pagi bersama Fillya

Setelah Scene 3, Fillya menunggu di warung Bu Sri. Menghampirinya dan menekan E (**Berangkat ke kampus**)
memberi bendera `touring_uniru` dan memindahkan Raka ke kampus. `scripts/cinematic/campus_tour.gd` (simpul `Tour`)
mengarahkan semuanya; ia hanya bekerja bila bendera itu ada.

Tur ini **bukan cutscene**. Raka berjalan sendiri; Fillya yang berjalan di depan dan menunggu.

- Fillya menuju tiap tempat (tabel di bawah), tetapi tidak pernah lebih dari 100 px di depan Raka. Kalau Raka
  diam, ia berhenti dan menunggu.
- Begitu Fillya sampai di tempatnya dan Raka berada dalam 64 px darinya, ia bercerita. Hanya selama
  percakapan itu Raka ditahan (`hold`); sesudahnya Raka bebas lagi.
- Bila Raka tertinggal lebih dari 90 px, setelah 5 detik Fillya memanggil lewat gelembung ucapan
  ("Raka, lama banget sih!", "Ayo dong, jalannya jangan lelet gitu." dan seterusnya, daftar `CALLS` di skrip).
  Panggilan berikutnya 7–10 detik kemudian, kalimatnya tidak pernah sama dua kali berturut-turut, dan hilang begitu
  Raka mendekat.
- Jam dunia berjalan dari 08.40 ke 10.00 sesuai jumlah tempat yang sudah diceritakan; alarm berbunyi tepat 10.00
  setelah tempat terakhir. HUD tetap tampil.

| Tempat | Fillya menunggu di | Dialog (`resources/dialogue/uniru/`) |
|---|---|---|
| Datang, pos keamanan | x 334 | `datang` |
| Gedung utama | x 564 | `gedung` |
| Gerbang dan lambang | x 646 | `gerbang` |
| Papan peta | x 1130 | `peta` |
| GARKA | x 1374 | `garka` |
| Alarm HP pukul 10.00, "Jemput Adik di sekolah", E untuk mematikan | GARKA | |
| Raka minta maaf dan pamit; Raka lari, layar menghitam, kartu "Bersambung..." | GARKA | `pamit` |

Sesudahnya bendera `toured_uniru` menggantikan `touring_uniru`, jam berjalan lagi, misi "Jemput Adik" muncul, dan
Raka berada di jalan sekolah. Fillya tidak lagi menunggu di warung. Jemputan Adik belum dibuat; di sana Raka bebas
berjalan.

Bahasanya Indonesia baku santai (aku, kamu, tidak), tanpa campuran Jawa. Alarm: `assets/audio/uniru/alarm.wav`
dari `tools/build_campus_audio.py`. Selama tur pejalan kaki disembunyikan agar tidak lewat di depan Fillya.
Bila Raka datang setelah 10.00, jam tidak diputar mundur dan alarm berbunyi segera setelah tempat terakhir.

## Melihatnya

Buka `scenes/dev/uniru_preview.tscn` lalu tekan F6. Raka bisa berjalan dan berlari dari ujung ke ujung.
Ubah `hour` di simpul akar untuk melihat jam lain. Scene itu turunan `game.tscn` dan bukan bagian permainan.

## Berkas

| Berkas | Isi |
|---|---|
| `scenes/areas/uniru/university_arunika.tscn` | Area, 2112 x 240, berdiri sendiri |
| `.../campus_gate.tscn` | Dinding nama, lengkung, pos keamanan, palang, pilar |
| `.../campus_building.tscn` | Gedung utama empat lantai dan dua gedung kuliah |
| `.../garka_cafe.tscn` | Kedai, isi, tamu, teras |
| `.../campus_vegetation.tscn` | Pohon jalan, pohon taman, petak tanaman |
| `.../street_tiles.tres` | TileSet jalan |
| `resources/areas/uniru.tres` | Cahaya, angin, cuaca (atmosfer pesisir yang sudah ada) |
| `tools/build_uniru.gd` | Membuat semuanya; ubah tata letak di sini, bukan di `.tscn` |

Titik asal tiap komponen ada di trotoar, jadi bisa dipasang di scene lain dengan `position.y = 192`.

## Tata letak (x)

| Zona | x |
|---|---|
| Parkir sepeda, halte, spanduk | 0-330 |
| Pos keamanan, palang, jalan masuk kendaraan | 340-560 |
| Dinding nama dan lengkung (tengah 690) | 578-802 |
| Jalan masuk pejalan kaki, tiang bendera | 802-880 |
| Bangku, pohon besar, peta kampus | 880-1090 |
| GARKA (tengah 1250) dan teras | 1098-1640 |
| Rambu, papan arah, parkir motor, pagar taman | 1650-1940 |
| Gerbang samping, tempat sampah pilah | 1940-2112 |

Lapis: langit, awan, siluet pohon (0,3 dan 0,55), gedung (0,85) di -10; halaman -9; pagar -6; gerbang, GARKA,
dan tanaman -5; perabot -3; orang diam -2; Raka 0; pejalan 1; daun jatuh 4; semak depan 5 (bergerak 1,25).

## Orang

16 orang diam di tempat tetap, satu satpam, dan empat pejalan di trotoar (`walker.gd`, titik henti tetap).
Tidak ada yang bicara dan tidak ada tombol E.

## Cahaya

Siang pukul 10 adalah setelan utama yang dipoles. Sore dan malam memakai sistem waktu yang sama: jendela,
lampu jalan, dan GARKA menyala sendiri.

## Keterbatasan

- Di Intel HD Graphics 520 dengan CPU yang sedang terpakai sekitar 70%: 44-58 fps tanpa vsync (Desa Pendek
  pada saat yang sama sekitar 29 fps). Belum diukur di komputer kosong atau komputer lain.
- Musik dan suara latar meminjam milik Desa Pendek; belum ada suara khas kampus atau kedai.
- Semua gambar dibuat skrip Lua Aseprite dan belum dipoles tangan. Yang paling layak disentuh dulu: logo,
  lengkung gerbang, dan tajuk pohon.
- Kartu alarm dan kartu "Bersambung..." digambar dengan kode (UI kecil), bukan aset Aseprite.
- Interior GARKA dan gedung kampus tidak bisa dimasuki.
- Pejalan bisa berpapasan di depan satu sama lain dan di depan papan selama beberapa detik.

Gambar dari permainan yang berjalan: `docs/screenshots/uniru/`. Tes: `tests/test_uniru.gd`.
