# Sepulang kampus: jemput, makan siang, komputer, jalan ke pasar

Rantai alur (flag di world manager):

| Tahap | Flag masuk | Skrip | Flag keluar |
|---|---|---|---|
| Kartu "Sementara itu..." lalu hitam, kamera ke Adik (permen lolipop) di dekat sepeda | `toured_uniru` | `scripts/cinematic/school_pickup.gd` (area sekolah, node `Pickup`) | `pickup_done`, `riding_home` |
| Naik sepeda pulang: sekolah -> desa -> pintu rumah | `riding_home` | `school_ride.gd` (`RideHome` di sekolah dan desa) | `home_for_lunch` |
| Makan siang bareng Ibu dan Adik (jam 12) | `home_for_lunch` | `scripts/cinematic/lunch_scene.gd` (lantai bawah) | `lunch_done` |
| Komputer Raka: layar kunci, desktop, editor, ketik skrip, output, grafik | `lunch_done` | `scripts/interaction/pc_point.gd` + `scripts/ui/pc_ui.gd` | `pc_done` (jam 16) |
| Adik naik ke kamar, minta diantar ke pasar | `pc_done` | `scripts/cinematic/market_invite.gd` | `to_market` |
| Jalan sawah ke pasar, jalan kaki, matahari sore | `to_market` | `scripts/cinematic/market_walk.gd` (`jalan_sawah.tscn`) | `market_reached` |

Dialog ada di `resources/dialogue/pulang/` dan `resources/dialogue/jalan/`.

## Jalan Sawah
Dibangun `tools/build_jalan.gd`; seni dari `assets/environments/jalan/source/` (Aseprite Lua:
`jalan_latar.lua`, `jalan.lua`, `benda.lua`). Efek: kabut tanah (`ground_fog`), sinar matahari
(`sun_rays`), kilau di sungai (`sun_glitter`), pantulan sungai (`water_reflection`).
Pintu timur kampus (`KeJalanSawah`) menuju spawn `FromCampus`. Di ujung jalan Adik berkata "tiba" dan
pemain berpindah ke Pasar Arunika (`docs/PASAR_ARUNIKA.md`), spawn `FromRoad`.

## Catatan
- UI komputer sengaja generik (gaya desktop umum, tanpa logo atau nama produk asli). "TulisKode" dan
  file datanya fiktif.
- Meja makan siang: `makan_siang.aseprite` di `assets/environments/raka_house/source/`.
- Preview: `scenes/dev/jalan_preview.tscn`, `sekolah_preview.tscn`, `kamar_preview.tscn`.
