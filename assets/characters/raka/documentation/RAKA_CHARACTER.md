# Raka Aditya: Spesifikasi Karakter

19 tahun, protagonis. Mahasiswa yang sedang libur dan pulang ke kampung halaman.

Referensi visual: `../reference/raka_concept.png`. Jika ada perbedaan, referensi yang menang.

## Desain wajib

| Bagian | Ketentuan |
|---|---|
| Rambut | Hitam, sedikit berantakan, natural |
| Kacamata | **Tidak ada.** Dihapus atas permintaan pemilik proyek (12 Desember 2026); concept masih menampilkannya |
| Jaket | Jas almamater kuning, detail navy atau gelap. Bukan hoodie |
| Kaos | Putih polos |
| Celana | Jeans biru gelap |
| Sepatu | Sneakers kasual |
| Tas | Ransel mahasiswa |
| Proporsi | Tidak chibi berlebihan |
| Baju rumah | Atas permintaan pemilik proyek (13 Desember 2026): kaos putih, celana pendek hitam, sandal, tanpa tas. `source/raka_santai.aseprite`, dibuat dari `raka.aseprite` oleh `build_santai.lua`; wajah dan rambut sama. Pose adegan dengan baju yang sama: `source/raka_adegan_santai.aseprite` (`build_adegan_santai.lua`, `santai_dress.lua`) |

## Ukuran di game

| Item | Nilai |
|---|---|
| Canvas per frame | 48 x 64, latar transparan |
| Tinggi berdiri | sekitar 52 px |
| Jangkar | tengah bawah canvas (kaki) = origin `Player` |
| Collision badan | 16 x 46 (rambut tidak dihitung) |
| Area interaksi | 24 x 44 |
| Filter | Nearest, tanpa anti-aliasing |

Canvas 48 x 64 cukup, proporsi tidak perlu diubah.

## Animasi

| Tag | Frame | ms per frame | Loop | Isi | Dipakai di game |
|---|---|---|---|---|---|
| `idle` | 8 | 140 | ya | tertiup angin: ekor jas berkibar, rambut terurai, napas 1 px | diam |
| `walk` | 8 | 100 | ya | siklus langkah | berjalan, 45 px/detik |
| `run` | 6 | 90 | ya | badan condong ke depan | lari (tahan Shift), 100 px/detik |
| `jump` | 3 | 120 | tidak | tumpuan, melayang, persiapan mendarat | naik |
| `fall` | 2 | 150 | ya | posisi jatuh | turun |
| `interact` | 2 | 250 | tidak | melihat, lalu kepala condong 1 px | saat membaca objek dalam keadaan diam |

Frame menghadap kanan; arah kiri dibuat dengan `flip_h`. Akibatnya detail asimetris
(lencana, tas) ikut terbalik saat menghadap kiri.

Jas dan rambut tertiup pada `walk` (pelan), `run` (kencang), `jump` (turun ke belakang), dan
`fall` (terangkat). Versi sebelum efek ini: `../source/raka_before_motion.aseprite`.

Debu kaki adalah efek terpisah: gambarnya di `assets/effects/dust/dust.aseprite`, logikanya di
`scripts/player/dust_effects.gd` (node `Dust` pada `Player`). Muncul saat melompat, mendarat, dan
tiap pijakan lari.

## Asal-usul dan proses

- Sumber: concept sheet milik pemilik proyek. Alat pembuat concept tersebut tidak tercatat.
  Jika dibuat dengan AI, catat untuk pernyataan konten AI saat rilis (mis. Steam).
- Frame diekstrak dari sheet, diperkecil ke grid asli dengan satu palet bersama
  (`../source/build_from_concept.py`). Ini bukan gambar tangan dari nol.
- Kepala dan wajah diseragamkan per kelompok pose supaya tidak berkedip. Wajah dilukis ulang
  pixel demi pixel.
- Penghapusan kacamata, detail tambahan (manset dan tepi jas navy, cahaya tepi, kilau rambut),
  dan angin pada `idle` dibuat dengan skrip langsung di `raka.aseprite`. Versi sebelumnya ada di
  `../source/raka_before_wind.aseprite`.
- `raka.aseprite` sekarang adalah sumber utama.

## Yang masih perlu dirapikan dengan tangan

- Kaki dan tangan `walk`/`run`: periksa gugus pixel dan outline yang putus.
- `interact`: gerakannya sangat halus (1 px). Tambah pose tangan jika ingin lebih terbaca.
- Lencana jaket hampir tidak terbaca.
- `jump` frame 1 dan `fall` condong melewati collision sedikit saat di udara.

Pratinjau semua frame (4x): `preview.png` (urut: idle 8, walk 8, run 6, jump 3, fall 2, interact 2). Gerak idle: `idle_wind.gif`.
