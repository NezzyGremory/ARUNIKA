"""Exports the .aseprite sources: PNG (or sheet + JSON) into the category folders,
emission sheets, and Godot SpriteFrames into exports/.

The .aseprite files are the source of truth: edit them, then run this.
"""
import json, os, subprocess
from pathlib import Path
from PIL import Image

ROOT = Path(__file__).resolve().parent.parent
ASE = os.environ.get("ASEPRITE_BIN", r"C:\Aseprite\Aseprite.exe")
RES = "res://assets/environments/dark_castle_ruins"
MAX_COLUMNS = 8


def run(*args):
    subprocess.run([ASE, "-b", *map(str, args)], check=True, stdout=subprocess.DEVNULL)


def tres(name, png_rel, w, h, frames, columns, ms):
    lines = [f'[gd_resource type="SpriteFrames" load_steps={frames + 2} format=3]', "",
             f'[ext_resource type="Texture2D" path="{RES}/{png_rel}" id="1"]', ""]
    for i in range(frames):
        lines += [f'[sub_resource type="AtlasTexture" id="f{i}"]', 'atlas = ExtResource("1")',
                  f"region = Rect2({i % columns * w}, {i // columns * h}, {w}, {h})", ""]
    body = ", ".join(f'{{"duration": 1.0, "texture": SubResource("f{i}")}}' for i in range(frames))
    loop = "false" if name == "sparks_burst" else "true"
    lines += ["[resource]", f'animations = [{{"frames": [{body}], "loop": {loop}, '
              f'"name": &"default", "speed": {1000 / ms:.3f}}}]', ""]
    (ROOT / "exports" / f"{name}.tres").write_text("\n".join(lines), newline="\n")


for a in json.loads((ROOT / "exports" / "manifest.json").read_text()):
    name, cat, frames = a["name"], a["category"], a["frames"]
    src = ROOT / "aseprite_sources" / f"{name}.aseprite"
    out = ROOT / cat
    out.mkdir(parents=True, exist_ok=True)
    emission = [l for l in a["layers"] if l.startswith("emission")]
    jobs = [(out / f"{name}.png", [])]
    if emission and len(a["layers"]) > 1:
        jobs.append((out / f"{name}_emission.png", ["--layer", emission[0]]))
    for png, layer_args in jobs:
        if frames == 1:
            run(*layer_args, src, "--save-as", png)
        else:
            run(*layer_args, src, "--sheet", png, "--sheet-type", "rows", "--sheet-columns",
                min(frames, MAX_COLUMNS), "--data", png.with_suffix(".json"), "--format", "json-array")
    if frames > 1:
        tres(name, f"{cat}/{name}.png", a["w"], a["h"], frames, min(frames, MAX_COLUMNS), a["ms"])

floor = Image.open(ROOT / "courtyard" / "floor_tiles_16.png")
assert floor.size == (128, 32)
print("exported")
