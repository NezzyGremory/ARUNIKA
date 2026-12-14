# LANGIT YANG TERLUPAKAN

**The Forgotten Sky**: game petualangan naratif 2D side-scrolling dengan pixel art, bernuansa
misteri, realisme magis dan psikologis. Dibuat dengan Godot 4.8 untuk Windows.

Raka Aditya pulang kampung naik kereta. Ia tertidur, bermimpi aneh tentang langit dan sebuah
rumah di atas bukit, lalu terbangun di **Stasiun Arunika**, sebuah stasiun di kota pesisir yang
hangat, ramai, dan berbahasa campur Jawa-Indonesia.

> **Status:** prototipe. Yang sudah bisa dimainkan adalah adegan pembuka, Stasiun Arunika, Desa
> Pendek di malam hari, dan rumah dua lantai keluarga Raka. Cerita selanjutnya belum ditulis.

![Stasiun Arunika](docs/screenshots/stasiun.png)

## Cuplikan

| Adegan pembuka | Mimpi di kereta |
|---|---|
| ![Raka tertidur di kereta](docs/screenshots/pembuka.png) | ![Mimpi tentang rumah di bukit](docs/screenshots/mimpi.png) |

| Elus kucing stasiun | Beli Roti A |
|---|---|
| ![Raka mengelus kucing](docs/screenshots/kucing.png) | ![Warung Roti A](docs/screenshots/roti.png) |

| Warung nasi megono | Isi tas |
|---|---|
| ![Warung nasi megono](docs/screenshots/warung-megono.png) | ![Tas Raka](docs/screenshots/tas.png) |

| HP Raka | Chat dari Ibu |
|---|---|
| ![Layar HP](docs/screenshots/hp.png) | ![Chat](docs/screenshots/chat.png) |

| Siang | Malam |
|---|---|
| ![Stasiun di siang hari](docs/screenshots/lingkungan/siang.png) | ![Kios di malam hari](docs/screenshots/lingkungan/malam_kios.png) |

## Yang bisa dilakukan

- **Jalan-jalan di stasiun**: berjalan, berlari, melompat, dengan suara langkah kaki.
- **Ngobrol dan memeriksa benda**: penjual, petugas, papan jadwal, etalase, dan lainnya.
- **Jajan**: Roti A (Rp5.000) dan nasi megono (Rp8.000). Raka membawa Rp500.000.
- **Buka tas**: laptop, HP, bekal, dompet, dan barang lain, masing-masing dengan komentar Raka.
- **Main HP**: daftar chat keluarga, teman, kelompok, dan grup mata kuliah.
- **Elus kucing**, atau lihat dia mengejar tikus.
- **Pagi sampai malam**: cahaya, bayangan, lampu, dan jendela mengikuti jam di kartu Raka.
- **Kota yang hidup**: warga mudik lewat, obrolan di peron, kereta berangkat, pengumuman,
  burung, daun jatuh, pohon tertiup angin, dan bayangan yang mengikuti bentuk benda.

## Desa Pendek

Keluar dari stasiun, Raka tiba di kampungnya sekitar pukul delapan malam: pos ronda, penjual
gorengan, sate, dan cilok, warga yang lewat, Ibu Balqis, lalu Ibu dan Adik di rumah.
Setelah pukul 23.00 kampung sepi: warga pulang, anjing liar berkeliaran, dan Ibu serta Adik
tidur. Raka bisa ganti baju santai, tidur sampai pukul enam, lalu sarapan bersama Ibu dan Adik
yang bersiap sekolah. Rinciannya di [`DESA_PENDEK.md`](docs/DESA_PENDEK.md).

![Desa Pendek](docs/screenshots/desa_pendek/desa6.png)

## Gang Kenanga

Pagi berikutnya Raka mengantar Adik sampai gerbang SDN 1 Arunika, lalu lewat Gang Kenanga dan
bertemu lagi dengan Fillya, teman SMA-nya. Rinciannya di [`SCENE_3.md`](docs/SCENE_3.md).

![Gang Kenanga](docs/screenshots/scene3/16_tendang.png)

## Kontrol

| Aksi | Tombol |
|---|---|
| Jalan | `A` / `D` atau panah kiri / kanan |
| Lari | tahan `Shift` |
| Lompat | `Space` |
| Bicara, periksa, beli, pakai barang | `E` |
| Lanjutkan dialog pembuka | `Space`, `Enter`, `E` |
| Buka / tutup tas | `I` atau `Tab` |
| Pilih chat di HP | `W` / `S` atau panah atas / bawah |
| Kembali, tutup, lewati pembuka | `Esc` |
| Menu pengaturan (saat tidak ada yang terbuka) | `Esc` |

## Menjalankan

1. Pasang [Godot 4.8](https://godotengine.org/).
2. Buka folder proyek ini di Godot.
3. Tekan **F5**.

## Tes

```powershell
.\tests\run_tests.ps1
```

Skrip ini mengimpor proyek lalu menjalankan tes perilaku secara headless. Atur `GODOT_BIN` kalau
Godot tidak ada di `C:\Godot_v4.8-stable_win64.exe\`.

## Isi proyek

| Folder | Isi |
|---|---|
| `scenes/`, `scripts/` | Scene dan kode GDScript |
| `resources/` | Data barang, chat, dan karakter (`.tres`) |
| `assets/` | Gambar dan suara; sumber `.aseprite` disimpan di samping hasil ekspornya |
| `tools/` | Pembuat scene area dan suara sintetis |
| `tests/` | Tes perilaku |
| `docs/` | Catatan proyek dan tangkapan layar |

Konvensi proyek ada di [`CLAUDE.md`](CLAUDE.md). Tata letak stasiun dijelaskan di
[`STATION_ARUNIKA.md`](assets/environments/station_arunika/documentation/STATION_ARUNIKA.md).
Sistem yang dipakai semua area ada di [`WORLD_SYSTEMS.md`](docs/WORLD_SYSTEMS.md).

## Aset dan kredit

Cerita, karakter, lokasi, gambar, dan musik "Sore di Arunika" dibuat khusus untuk proyek ini.
Semua merek di dalam game fiktif. Pixel art dibuat dengan Aseprite.

Dua rekaman kereta berasal dari Wikimedia Commons
([rincian](assets/audio/station/README.md)):

- Suara kereta datang: [PascalHD](https://commons.wikimedia.org/wiki/File:GO_Train_arrives_at_Guildwood_GO_Station_(Freesound).ogg),
  [CC BY 4.0](https://creativecommons.org/licenses/by/4.0), dipotong dan disesuaikan.
- Suara kereta berangkat: [Bert76](https://commons.wikimedia.org/wiki/File:Sound_of_SNCB_NMBS_Class_41_departing.ogg), CC0.

Plugin `addons/godot_ai/` adalah milik pihak ketiga.
