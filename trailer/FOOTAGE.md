# Daftar footage

Semua gambar berasal dari project Godot ini, direkam dengan Movie Maker 1920×1080 60 fps.
`footage/<shot>.avi` = take mentah, `footage/<shot>.log` = log rekaman (baris `START n` = frame awal yang dipakai).
Posisi Raka, jam, cuaca dan gerak kamera tiap shot ada di tabel `SHOTS` dalam `capture.gd`.

| Shot | Isi take | Cara diambil |
|---|---|---|
| godot, studio, judul | kartu teks dan logo | dibuat di `capture.gd`, bukan gameplay |
| sawah … hutan_dekat | lokasi asli, cerita dimatikan, HUD disembunyikan | Raka digerakkan lewat input, kamera sendiri |
| kastil, raka_dekat | reruntuhan tanpa dialog | sama |
| murkala | kemunculan Murkala | memanggil fungsi encounter yang sudah ada, tanpa dialog |
| duel, jurus | pertarungan asli | memanggil jurus, guling, tebasan yang sudah ada; bar boss disembunyikan |

Audio: `audio/soundtrack.wav`. Musik disintesis dari nol oleh `score.py`; efek dan ambience dari
`assets/audio/` (dibuat oleh skrip `tools/build_*_audio.py` project ini). Tidak ada musik pihak lain.

## Membuat ulang

```
bash trailer/record.sh            # atau: bash trailer/record.sh sawah senja
python trailer/score.py
python trailer/edit.py
python trailer/docs.py
```

`record.sh` memasang `override.cfg` sementara untuk ukuran layar; jangan jalankan game lain selagi merekam.
