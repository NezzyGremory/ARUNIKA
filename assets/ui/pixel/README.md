# UI pixel

- `build_ui.lua` membuat font, bingkai, ikon, roda dan pintu kereta, serta balon.
  Bentuk huruf mengikuti pola titik 5 x 7 klasik; huruf berekor (g j p q y) digambar ulang.
- `export.ps1` mengekspor PNG. File `.aseprite` yang sudah ada tidak ditimpa.
- Gaya bersama: `scripts/ui/pixel_style.gd`. Kartu Raka dan pengumuman: `scripts/ui/hud.gd`.
- Potret diambil dari sprite karakter, jadi ikut berubah jika sprite diubah.
- Kereta: `scripts/world/train.gd`; keramaian: `crowd.gd`; kejadian acak: `station_events.gd`.
