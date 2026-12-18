# ARUNIKA — Langit Yang Terlupakan

**The Forgotten Sky** · petualangan naratif 2D side-scrolling dengan pixel art, bernuansa misteri,
realisme magis dan psikologis. Dibuat dengan Godot 4.8 untuk Windows.

*Some stories are never truly forgotten.*

Oleh **Metriks Studio × Nezzy Garage**.

![Persawahan pagi](docs/screenshots/readme/sawah.png)

## Cerita

Raka Aditya pulang kampung naik kereta. Ia tertidur, bermimpi aneh tentang langit dan sebuah rumah
di atas bukit, lalu terbangun di Stasiun Arunika, kota pesisir yang hangat, ramai, dan berbahasa
campur Jawa-Indonesia. Dari hari-hari biasa di kampung, jalannya membawa Raka ke gunung, ke hutan
yang tidak seharusnya ada, dan ke bawah langit yang merah.

## Cuplikan

| Desa Pendek | Jalur gunung |
|---|---|
| ![Desa Pendek](docs/screenshots/readme/desa.png) | ![Jalur gunung](docs/screenshots/readme/gunung.png) |

| Universitas Arunika | Pusat kota saat hujan |
|---|---|
| ![Universitas Arunika](docs/screenshots/readme/kampus.png) | ![Kota hujan](docs/screenshots/readme/kota_hujan.png) |

| Alun-alun senja | Hutan fantasi |
|---|---|
| ![Alun-alun senja](docs/screenshots/readme/senja.png) | ![Hutan fantasi](docs/screenshots/readme/hutan.png) |

| Reruntuhan kastil | Murkala |
|---|---|
| ![Reruntuhan kastil](docs/screenshots/readme/kastil.png) | ![Murkala](docs/screenshots/readme/murkala.png) |

![Jurus gerbang emas](docs/screenshots/readme/jurus.png)

## Fitur

- **Jelajah Arunika**: stasiun, desa, sekolah, kampus, pasar, alun-alun, pusat kota, sawah, gunung.
- **Cerita dan percakapan**: warga, keluarga, dan teman dengan dialognya sendiri.
- **Waktu dan cuaca**: pagi sampai malam, mendung, gerimis, hujan deras, genangan yang tumbuh.
- **Pertarungan real-time**: tebas, tangkis, guling, dan jurus, mengandalkan timing.
- **Jelajah bebas**: setelah tamat, dunia tetap bisa dikelilingi tanpa misi, dengan peta.

## Kontrol

| Aksi | Tombol |
|---|---|
| Jalan | `A` / `D` atau panah kiri / kanan |
| Lari | tahan `Shift` |
| Lompat | `Space` |
| Bicara, periksa, pakai | `E` |
| Lanjutkan dialog | `Space`, `Enter`, `E` |
| Tas | `I` atau `Tab` |
| Tebas (saat bertarung) | klik kanan atau `J` |
| Tangkis | klik kiri (tahan) atau `K` |
| Guling | `Alt` + arah |
| Jurus | `Q` atau klik tengah, saat bar penuh |
| Peta (jelajah bebas) | `M` |
| Menu / kembali / lewati | `Esc` |

## Menjalankan

1. Pasang [Godot 4.8](https://godotengine.org/).
2. Buka folder proyek ini di Godot.
3. Tekan **F5**.

Build debug punya menu pengembang (`Esc` → **Dev mode**, atau `F9`) untuk pindah tempat serta
mengatur misi, waktu, dan cuaca. Menu ini tidak ikut pada export rilis.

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
| `resources/` | Data dialog, barang, dan karakter |
| `assets/` | Gambar dan suara; sumber `.aseprite` di samping hasil ekspornya |
| `shaders/` | Lingkungan, cahaya, dan cuaca |
| `tools/` | Pembuat scene area dan suara sintetis |
| `tests/` | Tes perilaku |
| `trailer/` | Skrip untuk merekam dan menyusun trailer |
| `docs/` | Catatan teknis dan tangkapan layar |

Catatan lebih lanjut: [sistem dunia](docs/WORLD_SYSTEMS.md) ·
[rendering lingkungan](docs/ENVIRONMENT_RENDERING.md) ·
[Stasiun Arunika](assets/environments/station_arunika/documentation/STATION_ARUNIKA.md) ·
[Desa Pendek](docs/DESA_PENDEK.md) · [kastil dan pertarungan](docs/KASTIL.md).

## Tim

| Peran | Nama |
|---|---|
| Creator, Game Development, desain, art, audio | **Abdul Muhis** |
| Web Development | Ahmad Turmudi |
| Design & Analysis | Furqon Lanang |

**Studio:** Metriks Studio × Nezzy Garage

## Kredit dan lisensi aset

Cerita, karakter, dan lokasi dibuat untuk proyek ini; semua merek di dalam game fiktif.

- Godot Engine (MIT) · Aseprite · PixelLab · VfxSmith free library (MIT)
- Suara kereta datang: [PascalHD](https://commons.wikimedia.org/wiki/File:GO_Train_arrives_at_Guildwood_GO_Station_(Freesound).ogg),
  [CC BY 4.0](https://creativecommons.org/licenses/by/4.0), dipotong dan disesuaikan.
- Suara kereta berangkat: [Bert76](https://commons.wikimedia.org/wiki/File:Sound_of_SNCB_NMBS_Class_41_departing.ogg), CC0
  ([rincian](assets/audio/station/README.md)).

© Metriks Studio × Nezzy Garage. Belum ada lisensi sumber terbuka untuk kode dan aset game ini.
