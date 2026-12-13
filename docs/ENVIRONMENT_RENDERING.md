# Cahaya, cuaca, dan shader lingkungan

Satu kerangka untuk semua area. Stasiun Arunika pemakai pertamanya.

## Susunan

```
WorldTime ──┐
Weather ────┼─> Environment (environment_director.gd) ─> warna dunia, shader layar, lampu,
profil area ┘                                            jendela, bayangan, angin, air, debu
```

| Bagian | Tugas |
|---|---|
| `scripts/world/world_time.gd` | jam dunia; HUD hanya menampilkannya |
| `scripts/world/weather.gd` | hujan di depan kamera, suaranya, dan basahnya tanah |
| `scripts/world/area_profile.gd` | Resource: cahaya empat waktu, angin, awan, cuaca, debu |
| `scripts/world/atmosphere.gd` | Resource: satu keadaan cahaya |
| `scripts/world/environment_director.gd` | satu-satunya yang menghitung dan membagikan nilai |
| `scripts/world/local_light.gd`, `pulse.gd` | lampu dan pendarnya |
| `scripts/dev/visual_debug.gd` | panel uji, hanya di build debug |

Ketiga node pertama ada di `game.tscn`, bukan autoload, jadi waktu tetap berjalan saat ganti area.

## Waktu

`minutes`, `speed` (menit dunia per detik, bawaan 0,5), `pause()`, `resume()`,
`set_time(jam, menit)`, `period()`; sinyal `minute_changed` dan `period_changed`.
Game mulai pukul 16:12 dan jam berhenti selama adegan pembuka.

| Waktu | Jam |
|---|---|
| `morning` | 05-10 |
| `afternoon` | 10-15 |
| `golden` | 15-18 |
| `night` | 18-05 |

Cahaya berubah halus di antara keempatnya (tabel `DAY` di `area_profile.gd`). Batas periode hanya
nama untuk logika game; gambarnya tidak pernah melompat.

## Memakai di area baru

1. Buat profil di `resources/areas/` dari `area_profile.gd`. Area luar di kota ini boleh memakai
   `coast_morning`, `coast_afternoon`, `coast_golden`, dan `coast_night`. Ruangan cukup satu
   cahaya, misalnya `home_evening`, dan `weathers` kosong.
2. Isi `profile` pada akar scene (`area.gd`).
3. Daftarkan benda yang ikut berubah:

| Cara | Efek |
|---|---|
| instance `scenes/objects/local_light.tscn` | lampu yang menyala malam (`strength`, `texture_scale`) |
| grup `night_light` + metode `set_level` | benda lain yang mengikuti lampu |
| `cast_shadows.gd` (grup `sun_shadow`) | bayangan mengikuti matahari |
| grup `wet` + material ber-`wetness` dan `rain` | tampak hanya saat basah |
| grup `dust`, `clouds` | debu dan Parallax2D awan |
| grup `sky_light` | lapisan langit, disembunyikan saat tidak ada yang tampil |
| material ber-uniform `wind`, `level`, `ambient`, `horizon` | terisi otomatis, tanpa grup |

Yang tidak dipakai boleh tidak ada. Area tanpa profil tampil apa adanya dan tidak membayar shader
layar.

### Saran profil area berikutnya

Scene-nya belum dibuat. Ini titik awal, belum diuji.

| Area | Cahaya | Cuaca dan angin | Tambahan |
|---|---|---|---|
| Gang Kenanga | `coast_*` | cerah, mendung; angin 0,6 | jendela menyala |
| Pasar Wening | `coast_*` | cerah, gerimis | lampu kios, genangan |
| Sanggar Batik Sekar | satu cahaya ruangan | angin 0,3 | `cloth_sway` untuk kain |
| Perpustakaan Sasmaya | satu cahaya redup | tanpa cuaca | debu tebal |
| Dermaga Senja | `coast_*` | semua; angin 1,4 | air dan pantulan |

## Cuaca

`clear`, `cloudy`, `light_rain`, `heavy_rain`. `change(jenis)` menolak yang tidak ada di `weathers`
area itu, jadi stasiun tetap cerah. `change(jenis, true)` memaksa dan hanya untuk uji visual.
Tanah basah dalam 14 detik dan kering dalam 40 detik.

## Shader

Semua memakai piksel utuh atau warna asli gambar, tanpa blur. Nilai bawaan tiap uniform dijelaskan
di berkasnya. "Diisi sistem" berarti jangan diatur tangan.

### `environment/foliage_wind`
- **Guna**: tajuk pohon dan rumput bergoyang, batang diam. **Pasang di**: Sprite2D.
- **Uniform**: `crown_from`, `tree_height`, `bend`, `flutter`, `speed`, `phase`, `base`, `wraps`,
  `columns`, `silhouette`; `wind` diisi sistem.
- **Nilai**: pohon `crown_from` 45, `tree_height` 140, `bend` 5. Rumput parallax `crown_from` 3,
  `tree_height` 24, `bend` 2, `base` 240, `wraps` nyala.
- **Biaya**: ringan, sebesar gambarnya.

### `environment/cloth_sway`
- **Guna**: spanduk dan umbul-umbul. **Pasang di**: Sprite2D.
- **Uniform**: `size`, `corner`, `cell`, `from_side`, `fixed_pixels`, `sway`, `speed`, `folds`;
  `wind` diisi sistem.
- **Nilai**: `sway` 2, `folds` 0,1. **Biaya**: ringan.

### `environment/background_haze`
- **Guna**: udara di depan latar jauh. **Pasang di**: gambar satu layer parallax.
- **Uniform**: `haze`, `amount`, `from_row`, `to_row`. **Nilai**: `amount` 0,35. **Biaya**: ringan.

### `environment/sky_light`
- **Guna**: semburat di cakrawala dan bintang. **Pasang di**: ColorRect di atas langit, di
  belakang awan, grup `sky_light`.
- **Uniform**: `size`, `glow_from`, `glow_to`, `density`, `star`; `horizon` dan `level` diisi sistem.
- **Nilai**: `density` 0,16. **Biaya**: sebesar layar, disembunyikan di siang hari.

### `environment/water_surface`
- **Guna**: air terbuka dari samping. **Pasang di**: ColorRect.
- **Uniform**: `size`, `shallow`, `deep`, `glint`, `wave`, `speed`, `glints`.
- **Nilai**: `wave` 1,5, `glints` 0,25. **Biaya**: ringan, tidak membaca layar.
- Belum dipakai di area mana pun; contohnya `scenes/dev/water_preview.tscn`.

### `environment/water_reflection`
- **Guna**: pantulan di genangan atau air tenang. **Pasang di**: ColorRect, tepi atasnya garis
  air, `z_index` di atas benda yang dipantulkan.
- **Uniform**: `size`, `squeeze`, `gap`, `tint`, `sky`, `sky_share`, `strength`, `puddle`, `ripple`;
  `ambient`, `wetness`, dan `rain` diisi sistem.
- **Nilai**: genangan `squeeze` 5, `puddle` nyala. Danau `squeeze` 1-1,6, `puddle` mati.
- **Biaya**: menyalin layar, jadi pakai seperlunya.
- **Batas**: hanya memantulkan yang sudah digambar dan masih tampak di layar.

### `lighting/atmospheric_tint`
- **Guna**: warna gelap-terang, pendar, sinar, vignette. **Pasang di**: `Atmosphere/Grade`, satu
  untuk seluruh game. Semua uniform berasal dari `atmosphere.gd`.
- **Biaya**: termahal, sekitar 2,9 ms, hampir semuanya untuk menyalin layar.

### `lighting/window_glow`
- **Guna**: lampu lukisan dan jendela menyala tanpa gambar kedua, dikenali dari warna palet.
  **Pasang di**: Sprite2D.
- **Uniform**: `lights`, `light_count`, `panes`, `pane_count`, `lit`, `houses`, `house_count`,
  `at_home`; `level` dan `ambient` diisi sistem.
- **Batas**: warna kaca tidak boleh dipakai benda lain di gambar yang sama. **Biaya**: ringan,
  pencarian warna dilewati di siang hari.

### `weather/wet_surface`
- **Guna**: batu basah yang gelap dan mengilap. **Pasang di**: ColorRect di atas tanah, grup `wet`.
- **Uniform**: `size`, `damp`, `sheen`; `wetness` dan `rain` diisi sistem. **Biaya**: ringan,
  tersembunyi saat kering.

Contoh pemasangan:

```gdscript
var material := ShaderMaterial.new()
material.shader = load("res://shaders/environment/foliage_wind.gdshader")
material.set_shader_parameter("tree_height", 120.0)
tree.material = material  # kekuatan angin diisi sistem saat area dimasuki
```

Awan tidak memakai shader: `Parallax2D.autoscroll` sudah halus, tanpa sambungan, dan lebih murah.

## Uji visual

Tekan **F9** di build debug: empat waktu, empat cuaca, jeda jam, serta kekuatan angin, shader
layar, lampu, dan debu. Build rilis tidak memuat panel ini.

Memotret ulang semua keadaan, sekaligus memunculkan galat kompilasi shader (tes headless tidak
mengompilasi shader):

```powershell
godot --path . --fixed-fps 60 --script res://tools/capture_visuals.gd -- <folder>
```

Hasil 13 Desember 2026 ada di `docs/screenshots/lingkungan/`.

## Performa

Intel HD 520, 1278 x 720, tanpa batas fps, Raka di x 940, tiga putaran selang-seling:

| Versi | ms per frame | fps |
|---|---|---|
| Commit `4758b4a` | 14,5-15,6 | 64-69 |
| Sore | 15,7-15,9 | 63-64 |
| Malam, 14 lampu | 15,9-16,1 | 62-63 |
| Hujan deras malam (satu kali ukur) | 18,5 | 54 |

- Sesudah angka ini diambil, lapisan langit di siang hari disembunyikan. Dampaknya belum diukur.
- Laptop yang panas turun ke 31-39 fps, pada versi lama maupun baru.
- Untuk komputer lemah: `grade_scale` 0 menghemat paling banyak (malam 16,5 menjadi 13,9 ms).
