"""Writes STORYBOARD.md from the cut itself, so the times cannot drift from the film."""
from pathlib import Path

from timeline import CUT, starts

SHOTS = {
    "godot": ("Kartu pembuka", "Ikon Godot dan tulisan GODOT ENGINE di layar hitam", "kartu (icon.svg)"),
    "studio": ("Metriks Studio × Nezzy Garage", "Kedua logo dengan cahaya lembut", "kartu (assets/ui/logos)"),
    "sawah": ("Persawahan pagi", "Pan lambat, padi bergoyang, Raka kecil di jalan sawah", "jalan_sawah"),
    "gunung": ("Pegunungan", "Wide shot gunung berlapis, awan dan daun beterbangan", "jalur_gunung"),
    "kabut": ("Lereng berkabut", "Kamera menjauh, kabut di antara pohon dan batu", "lereng_kabut"),
    "desa": ("Jalan desa", "Kamera mengikuti Raka melewati rumah dan warung", "desa_pendek"),
    "desa_dekat": ("Desa, sudut dekat", "Gerobak sate, warga, sepeda", "desa_pendek"),
    "kampus": ("Universitas Arunika, petang", "Gerbang kampus, bendera, lampu", "university_arunika"),
    "kota_hujan": ("Kota hujan", "Kopi Senja, jalan basah memantulkan lampu", "pusat_kota"),
    "senja": ("Alun-alun senja", "Langit jingga, bianglala, warga sore", "aloen_aloen_arunika"),
    "hutan": ("Hutan fantasi", "Api unggun, aurora, sungai", "hutan_fantasi_hd"),
    "hutan_dekat": ("Raka di hutan", "Kamera dekat mengikuti Raka", "hutan_fantasi_hd"),
    "kastil": ("Reruntuhan kastil", "Langit merah, api, sangkar besi", "reruntuhan_kastil"),
    "raka_dekat": ("Close-up Raka", "Raka melangkah di reruntuhan", "reruntuhan_kastil"),
    "murkala": ("Murkala muncul", "Petir, kemunculan, cincin merah", "castle_encounter"),
    "duel": ("Pertarungan", "Guling, tebasan, tusukan tombak", "boss_duel"),
    "jurus": ("Jurus gerbang emas", "Gerbang terbuka, bilah menghantam", "boss_duel"),
    "judul": ("Judul", "ARUNIKA, Langit yang Terlupakan, studio, kalimat penutup", "kartu"),
}

at, length = starts()
rows = ["# Storyboard aktual", "", "Durasi %.1f detik." % length, "",
        "| Mulai | Panjang | Transisi masuk | Shot | Isi | Sumber |", "|---|---|---|---|---|---|"]
for shot, secs, _skip, kind, blend in CUT:
    name, what, source = SHOTS[shot]
    rows.append("| %.1f | %.1f | %s | %s | %s | %s |" % (
        at[shot], secs, "-" if kind is None else "%s %.2f s" % (kind, blend), name, what, source))
(Path(__file__).parent / "STORYBOARD.md").write_text("\n".join(rows) + "\n", encoding="utf8")
