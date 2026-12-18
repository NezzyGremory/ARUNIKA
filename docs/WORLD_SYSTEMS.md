# Sistem dunia yang dipakai ulang

Bagian yang sama untuk semua area. Yang khas satu area (posisi, teks, warna) disimpan di scene
area itu, bukan di skrip bersama.

## Membuat area baru

1. Akar scene memakai `scripts/world/area.gd`. Isi `bounds` dan `profile`.
2. Tambahkan `SpawnPoints/Start` (Marker2D), lantai di layer fisika 1.
3. Letakkan titik interaksi, orang, dan pintu keluar.
4. Arahkan `target_scene` dari area lain ke scene ini.

Pemain, UI, HUD, tas, langkah kaki, waktu, cuaca, dan cahaya sudah dibawa `world_manager.gd`.
Grup yang tersedia: `world`, `player`, `interactor`.

## Interaksi

Mulai dari `scenes/objects/interactable.tscn`, titik asalnya di lantai.

| Jenis | Cara |
|---|---|
| Periksa benda, papan, jadwal, bangku | isi `prompt_text`, `message`, `extra_lines` |
| Orang | sama, ditambah `speaker_name`; taruh sebagai anak bernama `Talk` pada NPC |
| Warung | ganti skrip ke `shop_point.gd`; isi `item`, `price`, `refusal` |
| Pintu (tekan E) | ganti skrip ke `door_point.gd`; tanpa `target_scene` pintu terkunci dan hanya menampilkan pesan |
| Keluar (berjalan) | `scripts/world/exit_point.gd` |
| Reaksi khusus | sambungkan ke sinyal `opened` / `closed` (contoh: `station_cat.gd`) |

Aturan di `interactor.gd`:

- Yang terdekat dipilih; tetangga harus 4 px lebih dekat untuk merebut, jadi ajakan tidak berkedip.
  Orang dihitung 10 px lebih dekat daripada benda.
- Baris berawalan `Raka: ` diucapkan Raka; `again_lines` dipakai setelah percakapan pertama.
- Pintu tidak bisa dipakai 0,75 detik setelah tiba.
- Saat mengobrol Raka diam di tempat. E, Spasi, atau Enter melanjutkan, Escape menutup.
- Saat membaca papan Raka tetap bisa berjalan, dan pesannya menutup sendiri.
- Orang yang sama baru bisa diajak bicara lagi setelah 0,3 detik.

## Orang (`scripts/characters/npc.gd`)

Tanpa fisika dan tanpa AI. `kind`, `face_left`, dan `activity` menentukan gayanya. Sesekali mereka
berhenti sebentar; yang sendirian juga menoleh. Waktunya acak tetapi tetap per nama. Yang jauh dari
kamera dijeda. Orang dengan anak `Talk` menoleh ke Raka saat diajak bicara.

`walker.gd` memperluasnya dengan rute (`stops`), `greeting` memberi satu sapaan lewat, dan
`area.gd` punya `arrive_at` serta `mission`.

`travellers.gd` (`roster`) dan `chatter.gd` (`pairs`, `alone`, `haggling`) menerima datanya dari area.

## Cahaya, cuaca, dan shader

Lihat [ENVIRONMENT_RENDERING.md](ENVIRONMENT_RENDERING.md).

## Suara (`scripts/world/area_audio.gd`)

Pasang pada Node di area, isi `music` dan/atau `ambience` beserta volumenya. Keduanya berulang,
naik pelan saat masuk, dan meredup saat area ditinggalkan. Untuk bunyi khas area, buat skrip yang
mewarisinya (contoh: `station_audio.gd`).

## Kejadian kecil (`scripts/world/area_events.gd`)

Pasang pada Node2D bernama `Events`, isi `events`. Yang siap pakai: `announcement` (teks di
`announcements`), `birds`, `gust`, `balloon`, `rain` (hanya bila profil area mengizinkan). `first_wait` dan `wait` mengatur jedanya.
Kejadian khas ditambah dengan mewarisi skrip ini dan menulis metode `_event_<nama>`
(contoh: `station_events.gd`).

## Performa

Diukur di Intel HD 520, 1278 x 720: gambar dibatasi kartu grafis, semua skrip hanya sekitar 0,6 ms.
Shader cahaya layar memakan sekitar 2,9 ms, hampir semuanya untuk menyalin layar. Area tanpa
`profile` (atau `intensity` 0) melewatinya sama sekali.

## Perpindahan area

`change_area` memuat scene tujuan di latar selagi layar menggelap (0,35 detik), menukar area saat layar hitam
penuh, menunggu 4 frame supaya kamera dan gambar pertama siap, lalu membuka layar. Hitamnya selalu menutup
seluruh layar (`test_the_dark_covers_everything`). Tes tidak menghitung frame selama layar hitam, karena
lamanya bergantung pada disk.

Material dan resource dari file scene bisa dipakai lagi saat area dibuka kembali. Skrip yang mengubahnya
harus mengembalikannya di `_exit_tree` (contoh: `late_night.gd`).

## Ekspresi Raka dan HUD

- `scripts/player/expressions.gd` (anak `Player`, dipasang `world_manager`) menampilkan tanda di atas kepala Raka di
  semua area: napas panjang setelah berlari 2 detik atau mendarat dari ketinggian, dan tanda tanya sekali pada
  benda yang baru ia lihat (orang tidak). Tanda memakai `emote.gd`; adegan terarah menambahkan miliknya.
- HUD: tugas baru meluncur masuk, tampil penuh 8 detik lalu tinggal judulnya; plat tombol meredup (40%) bila
  tidak ada tombol ditekan 6 detik dan terang lagi saat ditekan.

## Cahaya rumah Raka

`resources/areas/raka_house.tres` memakai satu atmosfer untuk tiap bagian hari: `home_morning`, `home_day`
(siang, terang), `home_evening` (senja), `home_night` (gelap kebiruan, lampu menyala). Malam hari ruangan gelap dan
kontras datang dari lampu (`local_light.gd`, hangat) dan cahaya TV (`tv_light.gd`, biru). Jendela menampilkan langit
siang dari pukul 06.00 sampai 18.00 (`morning.gd`, `day_windows`). Tes: `test_house_follows_the_hour`.

## Gerak Raka yang halus

`player_visuals.gd` menaruh gambar Raka dan kamera di piksel bulat (`_snap_to_pixels`), sementara badannya
(`Player`, pengendali gerak) tetap di posisi pecahan yang sama. Tanpa itu gambar bergeser setengah piksel dan
tampak tersendat. Berpindah jalan ke lari (dan sebaliknya) melanjutkan langkah dari titik yang sama, tidak mulai
dari awal. Tes: `test_raka_moves_on_whole_pixels`. Frame di antara pose (lebih banyak gambar per langkah)
belum ada; itu butuh gambar baru di `raka.aseprite`.

