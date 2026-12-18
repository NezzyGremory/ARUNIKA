# Reruntuhan Kastil dan pertemuan dengan Murkala

Masuk dari Hutan Fantasi: berjalan melewati ujung kanan hutan. Coba langsung lewat
`scenes/dev/kastil_preview.tscn`.

| Berkas | Isi |
|---|---|
| `scenes/areas/kastil/reruntuhan_kastil.tscn` | Area, titik datang, node `Pertemuan` |
| `scripts/world/castle_ruins.gd` | Menyusun pelataran dari aset `assets/environments/dark_castle_ruins/` |
| `scripts/cinematic/castle_encounter.gd` | Dialog, sinematik, Murkala, Fillya, mode waspada, efek |
| `scripts/vfx/crimson_barrier.gd` | Dinding merah penutup pelataran |
| `assets/characters/raka/source/build_waspada.py` | Frame Raka waspada (jaket dan baju santai) |
| `tests/test_kastil.gd` | Masuk dari hutan, pertemuan, kembali normal |

## Mode waspada

Set animasi khusus battle dari `build_waspada.py`: kepala dan jaket piksel Raka, kaki dan
tangan digambar per frame oleh `figure()`. Jalan dan lari memakai
enam frame lari asli utuh ditambah keris. `whole()` menyatukan bagian jadi satu siluet. Durasi
tiap frame dipakai game (`_guard_frames`). Kecepatan 70 / 176 (jelajah 45 / 100) dengan
`Player.acceleration` 720; fps kaki dinaikkan sebanding. Saat lari ada bayangan, garis
kecepatan, dan debu.
`end_encounter()` mengembalikan frame, kecepatan, kamera, api, dan dinding.

## Final boss (`scripts/cinematic/boss_fight.gd`, node `Puncak`)

Tidak ada pukulan. Fase: `INTRODUCTION` (kartu nama) → `ESCALATION` → `CLIMAX` →
`RESOLUTION` → `DONE`. Selesai disimpan dalam flag `murkala_tamat`.

- Eskalasi: duel keris lawan tombak (lihat "Duel") sampai Murkala tinggal 40%.
- Klimaks: Murkala lebih cepat; keris tetap mempan (tidak sampai habis) dan muncul notifikasi
  "Tekan E" kecil.
- Resolusi: sekali tekan E dari mana saja mengeluarkan jurus; Murkala lenyap, lalu penutup.
- Nalar habis: fase diulang, bukan game over.

Dialog di encounter, klimaks, dan ending adalah draf baru, turunan dari pesan Mbah Surya
(`mbah_story.gd`); ubah bebas.

| Aset | Asal |
|---|---|
| `assets/effects/boss/` | 5 efek pustaka gratis VfxSmith (MIT), diwarnai ulang oleh `build_boss_vfx.py` |
| `assets/audio/murkala/boss*.wav` | Disintesis `tools/build_boss_audio.py` |
| `scripts/ui/boss_ui.gd` | Bar Nalar dan Murkala, fase, petunjuk, kartu judul |

## Duel (`scripts/cinematic/boss_duel.gd`)

Pertarungan aksi real-time (tidak ada lagi kumpul kata).

| Tombol | Aksi |
|---|---|
| Klik kanan / J | Tebas; tekan lagi untuk kombo 3 |
| Klik kiri / K (tahan) | Tangkis; diangkat tepat sebelum kena = tepis, Murkala terhuyung |
| Alt + A / D | Guling ke arah itu (mundur/maju tergantung arah hadap); Alt saja = mundur |
| Spasi | Lompati tusukan dan ombak |
| Q / klik tengah | Jurus gerbang bilah, saat bar emas penuh |

Semua aksi memakai napas (stamina). Serangan Murkala: tusuk, sapu, banting, ombak; di klimaks
lebih cepat dan sapu disambung tusuk. Aksi input didaftarkan saat runtime. Frame Raka:
`build_waspada.py`; efek: `assets/effects/boss/build_combat_vfx.py`; UI:
`assets/ui/boss/build_boss_ui.py`; suara: `tools/build_boss_audio.py` (butuh numpy). Efek kena/tepis dan jurus dipotong dari tiga
sheet (termasuk tebasan `sabit_*`) di `assets/effects/boss/originals/` oleh `build_sheet_vfx.py`.

## Penutup (`scripts/cinematic/ending.gd`)

`WHITE` → `NARRATION` → `CREDITS` → `THANKS`. Semua teks (narasi, kredit, layar terima kasih)
ada di `resources/ending/ending.json`. Spasi melewati satu baris narasi atau mempercepat
kredit. Di layar terakhir: E jelajah, Esc menu. Musik: `ending.wav`.
Tombak Murkala: `assets/characters/murkala/source/build_tombak.py`.

## Jelajah bebas (`scripts/world/free_roam.gd`)

Setelah layar terima kasih (E, atau otomatis) Raka kembali ke Desa Pendek. Semua skrip cerita
dan Fillya dibuang dari tiap area, tanpa kartu misi, sehari = 8 menit, cuaca berganti sendiri
(hujan deras berpetir), pintu malam terbuka, `M` membuka peta 13 lokasi. Coba langsung:
`scenes/dev/jelajah_preview.tscn`. Belum disimpan antar sesi.

## Dev mode

Jalankan `scenes/dev/dev_mode.tscn`, atau di game mana pun pilih Esc > Dev mode (atau F9/F1; hanya
build debug). Esc menutupnya: lompat ke tempat
mana saja, misi hidup/mati, jam, cuaca, dan kekuatan efek. Hujan memakai
`shaders/weather/wet_ground.gdshader` (lantai memantul) dan percikan di `weather.gd`; area yang
sudah punya genangan sendiri (stasiun) dan ruangan tidak dipasangi.

## Belum ada

- Animasi lompat dan jatuh khusus waspada; frame ekspresi baru untuk Murkala.
- Suara ambient kastil.
- Distorsi layar.
