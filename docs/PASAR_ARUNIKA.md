# Pasar Arunika

Pasar di ujung jalan sawah: kios kayu beratap genteng dan terpal, gerbang, kios batik, jajanan pasar,
makanan berat, kebutuhan harian, dan sanggar batik. Lebar area 2400 px, sore keemasan yang sama dengan jalan.

## Alur

`jalan_sawah` (flag `to_market`) -> `market_walk.gd` -> di `END_X` Adik berkata "tiba", flag `market_reached`
diset, `to_market` dihapus, lalu `change_area(pasar, FromRoad)`. Di pasar, `market_stroll.gd` (turunan
`market_walk.gd`) menjalankan keliling bersama Adik: titik berhenti di gerbang, batik, jajan, kuliner,
harian, sanggar. Setelah dialog "penutup", flag `market_toured` diset. Pintu `KeJalan` (x 24) kembali ke jalan
(spawn `FromMarket`).

## Berkas

| Berkas | Isi |
|---|---|
| `assets/environments/pasar/source/*.lua` | Sumber Aseprite: `huruf` (font 5x7), `batik` (motif), `pasar` (kios, meja, kain), `build_pasar_warga` (21 orang) |
| `assets/environments/pasar/exports/pasar.png/json`, `pasar_warga.png` | Hasil ekspor. Jalankan `source/export.ps1` setelah mengubah sumber |
| `tools/build_pasar.gd` | Membangun `scenes/areas/pasar/pasar_arunika.tscn` (`-- --force` untuk menimpa) |
| `resources/areas/pasar_arunika.tres` | Profil area (atmosfer `sawah_golden`, angin, debu) |
| `resources/dialogue/pasar/*.tres` | Dialog Adik/Raka selama keliling |
| `scenes/dev/pasar_preview.tscn` | Pratinjau: langsung ke pasar |
| `tests/test_pasar.gd` | Tes perilaku |

Urutan kios dari kiri: gerbang (190), batik (470, 648), jajan (868, 990), megono, tauto, garang asem,
nasi uwet (1150-1496), sayur, ikan, toko harian (1652-1900), sanggar (2150), jemuran (2304).

## Batik

Enam motif digambar sebagai karya sendiri proyek ini dengan gaya tiap motif (bukan salinan kain asli,
dan tidak diklaim sebagai kain tradisional asli): jlamprang (bintang dan lingkaran geometris),
buketan (rangkaian bunga), liong (naga), encim (bunga pastel peranakan), semen (flora, fauna, alam),
Jawa Hokokai (bunga halus dan kupu-kupu, masa pendudukan Jepang di Jawa sekitar 1942-1945), serta satu
kain pagi sore (dua motif terbelah serong). Kain digantung dan bergoyang dengan `cloth_sway`.
Papan `PapanBatik` menyebut keenam motif. Teks dalam game tidak boleh menyebut "Pekalongan"
(gunakan "batik Arunika" atau "batik pesisir").

## Lapisan (z_index)

rumah parallax < pohon (-7) < kios (-6) < kabel/tiang (-6) < kain (-5) < pisang (-5) < NPC penjual (-4)
< papan, jemuran (-4) < meja (-3) < pengunjung dan peti (-2) < pejalan (-1) < Raka (z 0). Penjual berdiri
di y 186-187, meja berkaki di y 190, Raka berjalan di y 192, sehingga penjual selalu di belakang meja.

## Interaksi

Titik periksa di `Interactables` (tiap kain, papan, delapan jajanan, empat makanan berat, sayur, ikan, toko,
dua meja canting, kain jemur) dengan `extra_lines`; setiap penjual punya `Talk`. Pejalan (kuli, ibu dan anak)
memakai `walker.gd`. Suara: musik pagi pelan, `morning`, dan kerumunan/wajan di beberapa titik.

## Batasan

Aset digenerate dari skrip Lua ke Aseprite, belum dipoles tangan. Animasi kain, asap dan NPC dinilai dari
tangkapan layar diam. Pisang (`pisang`) masih sederhana.
