"""The boss effects: VfxSmith free MIT library sheets (originals/), taken down to 15 fps and
recoloured to the game's crimson and gold. Writes <name>.png and boss_vfx.json.

    python build_boss_vfx.py
"""
import json
import os

from PIL import Image

HERE = os.path.dirname(os.path.abspath(__file__))
CRIMSON = ["2a0410", "55081c", "8a0f2a", "bd1839", "e0455a", "ffd0dc"]
WHITE = ["b8b4c8", "d4d0e0", "e6e4ee", "f4f2f8", "ffffff", "ffffff"]
GOLD = ["5a2a08", "a85a0c", "e08a14", "ffb82e", "ffe27a", "fffbe0"]
# name: (source, ramp, loops)
EFFECTS = {
    "portal_merah": ("portal", CRIMSON, True),
    "api_arwah": ("spirit-flame", CRIMSON, True),
    "ledakan_merah": ("mana-burst", CRIMSON, False),
    "sinar_surya": ("sunburst", GOLD, True),
    "pilar_emas": ("holy-pillar", GOLD, False),
    "cahaya_putih": ("sunburst", WHITE, True),
}


def recolour(image, ramp):
    """Each pixel takes the ramp colour that matches how bright it was; alpha is kept."""
    stops = [tuple(int(c[i:i + 2], 16) for i in (0, 2, 4)) for c in ramp]
    grey = image.convert("L")
    step = len(stops)
    channels = [grey.point([stops[min(v * step // 256, step - 1)][band] for v in range(256)])
                for band in range(3)]
    return Image.merge("RGBA", (*channels, image.getchannel("A")))


def main():
    meta = {}
    for name, (source, ramp, loops) in EFFECTS.items():
        sheet = Image.open(os.path.join(HERE, "originals", source + ".png")).convert("RGBA")
        with open(os.path.join(HERE, "originals", source + ".json")) as f:
            frames = list(json.load(f)["frames"])[::2]
        w, h = frames[0]["frame"]["w"], frames[0]["frame"]["h"]
        columns = min(len(frames), 4096 // w, 10)
        rows = -(-len(frames) // columns)
        packed = Image.new("RGBA", (columns * w, rows * h))
        for i, frame in enumerate(frames):
            box = frame["frame"]
            cut = sheet.crop((box["x"], box["y"], box["x"] + w, box["y"] + h))
            packed.paste(cut, (i % columns * w, i // columns * h))
        recolour(packed, ramp).save(os.path.join(HERE, name + ".png"))
        meta[name] = {"cell": [w, h], "columns": columns, "frames": len(frames), "fps": 15,
                      "loop": loops, "source": "vfxsmith.com free library (MIT): " + source}
        print(name, packed.size, len(frames))
    with open(os.path.join(HERE, "boss_vfx.json"), "w") as f:
        json.dump(meta, f, indent=1)


if __name__ == "__main__":
    main()
