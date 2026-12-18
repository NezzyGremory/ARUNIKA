# Adegan 3: pertemuan tak terduga

Raka mengantar Adik ke gerbang sekolah, lewat Gang Kenanga, membantu seorang mahasiswi yang
jalannya dihalangi lima pemuda, lalu sadar itu Fillya, teman sekelasnya waktu SMA.

## Alur dan flag

| Tahap | Skrip | Flag di world manager |
|---|---|---|
| Sepeda berhenti dekat kedai, lanjut jalan kaki | `scripts/cinematic/school_ride.gd` | `bike_at_school` (dihapus saat tidur) |
| Adik ikut di samping Raka, ngobrol, pamit di gerbang | `scripts/cinematic/school_escort.gd` | `escorting`, lalu `took_sister` |
| Kejadian di gang dan reuni | `scripts/cinematic/alley_encounter.gd` | `met_fillya` |
| Tukar nomor WA, HP terbuka, ajakan ke UNIRU | `_swap_numbers()` di skrip yang sama | `fillya_number` |

- Selama `escorting`, pintu ke desa dan ke gang ditutup, truk MBG dan bel menunggu.
- Fillya dan lima pemuda hanya ada bila `took_sister` sudah, `met_fillya` belum, dan pukul 05.00
  sampai 17.00. Posisi mereka tetap; tidak ada yang muncul acak.
- Adegan menunggu pemain di "E - Senggol kaleng kosong" selama apa pun. Satu kaleng menggelinding
  melewati kelima pemuda; selagi mereka menengok, Raka lari, mengulurkan tangan, dan menggandeng
  Fillya ke warung (`holding`). Anjing (`dog_breakfast.gd`) kaget, menengok, lalu makan lagi. Tidak
  ada yang menyentuhnya dan ia tidak mengejar siapa pun.
- Fillya kuliah di **Universitas Arunika (UNIRU)**, jurusan Matematika. Raka di **Institut
  Teknologi Bramastya**, Sains Data.
- Sesudah reuni Fillya minta nomor WA. `Inventory.show_phone()` membuka HP di tengah adegan; chat Fillya
  (`resources/dialogue/chats/fillya.tres`) hanya ada bila `fillya_number` sudah, selalu paling atas. Pesan
  `Siapa: #hi` ditampilkan sebagai stiker `assets/ui/phone/stiker_hi.png`.
- Cerita lanjut di ajakan (`ajakan.tres`): Fillya menghabiskan es tehnya di warung. Menghampirinya dan
  menekan E ("Berangkat ke kampus") memulai tur UNIRU, lihat `docs/UNIRU.md`.

## Baju Raka dan tangan

- Adegan dimainkan dengan baju yang sedang dipakai Raka. `raka_adegan_frames.tres` untuk jaket dan
  `raka_adegan_santai_frames.tres` untuk baju rumah; `alley_encounter._act_out` memilih dari
  `resource_path` frame Raka saat itu. Baju lain yang tidak dikenal memakai frame miliknya sendiri.
  Sumber: `raka_adegan_santai.aseprite`, dibuat dari `raka_adegan.aseprite` oleh `build_adegan_santai.lua` lewat
  `santai_dress.lua` (pengganti pakaian yang sama dengan `build_santai.lua`). Tes: `test_he_keeps_his_clothes`.
- Tangan digambar di `figure.lua` (`F.hand`, `HANDS`): tangan terulur (jempol dan empat jari) dan tangan
  menggenggam (buku jari). Dipakai Raka dan Fillya saat meraih dan bergandengan; keduanya bertemu di piksel yang
  sama.

## Bergandengan dan cahaya gang

- `_hand_in_hand()` memilih frame Raka dan Fillya dari jarak yang sudah ditempuh, jadi kaki tidak meluncur.
  Panjang langkah ada di `assets/characters/shared/figure.lua` (`RUN_STRIDE`, `HOLD`) dan `STRIDE` di skrip.
- Bayangan rumah seberang dilukis di `gang_bayang.aseprite` (`build_gang_bayang.lua`). `window_glow.gdshader`
  menggelapkan dinding dan jalan dengannya; `scripts/world/roof_shade.gd` meredupkan orang yang lewat di
  bawahnya. Celah matahari: `GAPS` di `tools/build_gang.gd`, harus sama dengan celah di skrip Lua.

## Pagi di sekolah

- Murid (`scripts/characters/pupil.gd`) menjalankan rencana tertulis: daftar langkah
  `[keadaan, tempat, detik, animasi, hadap kiri, lari]`. Keadaan: IDLE, WAITING, SOCIALIZING,
  PLAYING, WALKING_TO_DESTINATION, GREETING, ENTERING_SCHOOL. Tidak ada tujuan acak. Daftarnya di
  `tools/build_sekolah.gd` (`CHILDREN`, `ARRIVALS`, `CROSSING`).
- Pintu (`scripts/world/school_gate.gd`) memasukkan satu anak setiap kali; yang lain antre.
- Sepeda (`scripts/characters/cyclist.gd`) punya lajur sendiri (y 226 dan 234). Mengerem, menunggu,
  lalu jalan lagi bila ada yang di depan (grup `street`). Hanya satu sepeda di jalan pada satu waktu.
- Kelereng: `scripts/world/marbles.gd`, pemandangan saja, bukan minigame.

## Bahasa

Warga memakai campuran Indonesia dan Jawa Pekalongan ("nyong" untuk aku). Raka, Fillya, dan para
pemuda lebih banyak berbahasa Indonesia. Kalimat Jawa dibuat pendek agar terbaca dari situasinya;
belum ada baris terjemahan terpisah.

## Bagian yang bisa dipakai lagi

- `scripts/characters/actor.gd`: orang yang bisa diarahkan (`go_to`, `face`, `act`, `speak`).
- `scenes/characters/npcs/fillya/fillya.tscn`: Fillya dengan `mood` dan `portrait()`. Tidak tahu
  apa-apa soal adegan gang.
- `scripts/characters/emote.gd`: `pop(orang, &"seru" | &"tanya" | &"keringat" | &"hembus", detik)`.
- `scripts/world/flies.gd`: beberapa lalat di atas sampah, berhenti bila jauh dari kamera.
- `resources/characters/raka_adegan_frames.tres`: semua animasi Raka ditambah pose adegan. Dipinjamkan
  selama adegan, lalu dikembalikan.
- `scripts/dialogue/dialogue_data.gd` dan `dialogue_player.gd`: percakapan sebagai Resource di
  `resources/dialogue/scene3/`. Satu baris = `siapa | mood | teks`; ada juga `pause | detik` dan `cue | nama`.
- `world_manager.gd`: `hold(bool)`, `face_player(x)`, `walk_player(x, pace)` untuk adegan lain.

## Membangun ulang

| Yang diubah | Jalankan |
|---|---|
| Sprite Fillya / pemuda | `assets/characters/{fillya,gang}/source/export.ps1`, lalu `tools/build_scene3_cast.gd` |
| Murid SD | `assets/characters/anak_sd/source/export.ps1`, lalu `tools/build_scene3_cast.gd` |
| Pose adegan Raka (dua baju), tangan | `assets/characters/raka/source/export.ps1`, `assets/characters/fillya/source/export.ps1`, lalu `tools/build_scene3_cast.gd` |
| Tanda reaksi | `assets/effects/source/export.ps1` |
| Seni gang | `assets/environments/gang/source/export.ps1`, lalu `tools/build_gang.gd -- --force` |
| Suara | `python tools/build_alley_audio.py` |
| Jalan sekolah | `tools/build_sekolah.gd -- --force` |

Tes: `tests/test_scene3.gd` (ikut dalam `tests/run_tests.ps1`).

| Dihadang | Digandeng | Reuni |
|---|---|---|
| ![](screenshots/scene3/10_dihadang.png) | ![](screenshots/scene3/21b_gandeng.png) | ![](screenshots/scene3/29_hmph.png) |

| Stiker WA | Ajakan | Kafe | Bendera dan banner |
|---|---|---|---|
| ![](screenshots/scene3/35d_stiker.png) | ![](screenshots/scene3/37_ajak.png) | ![](screenshots/scene3/kafe_janji_jawa.png) | ![](screenshots/scene3/bendera_banner.png) |
