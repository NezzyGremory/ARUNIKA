# Dark Castle Ruins ("The Forgotten Prison")

Original environment art for the 426 x 240 game. Assets only: no scene, no gameplay.

| Folder | Contents |
|---|---|
| `architecture/` | keep, tower, arcade, collapsed bridge, wall, gate, stairs, columns, lancet window |
| `courtyard/` | `floor_tiles_16.png`, rubble, blocks, dead grass, soil, ash |
| `birdcage/` | cage, gantry with chains, stepped plinth |
| `fire_props/` | unlit brazier pillar, fire bowl, torch, stand, firewood |
| `decorations/` | three banners with the project's own emblem, two dead trees |
| `background/` | blood-moon sky, far skyline, mid walls, far trees (the strips repeat sideways) |
| `vfx/` | fire, smoke, embers, atmosphere: sprite sheets + JSON |
| `exports/` | Godot `SpriteFrames` (`.tres`) per effect, manifest, previews |
| `aseprite_sources/` | layered `.aseprite` files and the build scripts |
| `generated_originals/` | untouched downloads (ignored by Godot) |

## Editing

The `.aseprite` files are the source of truth. After editing one:

```powershell
python assets\environments\dark_castle_ruins\aseprite_sources\export.py
```

`build_castle.py` + `build_ase.lua` only regenerate the sources from the originals and
**overwrite hand edits**.

## Putting it together

- Cage layers: `back_bars`, `base`, `front_bars`, `door`, `dome`. Put Fillya between
  `back_bars` and `front_bars`. The layers are cuts of one drawing: nothing is painted
  behind the door, and the back bars are partial.
- Lit brazier: `fire_props/brazier_pillar` with `vfx/fire/fire_flame_open` on top.
- `*_emission.png` is the glow-only sheet for an additive sprite or light.
- Floor tiles (16 px, 8 columns x 2 rows): row 0 is the walkable surface (plain, plain,
  cracked, broken, mossy, burnt, ash, fill), row 1 is underground variants.

## Provenance

| Source | What |
|---|---|
| PixelLab `create_image_pixen`, trial account | architecture, props, cage, gantry, sky. Then palette-remapped, sliced and patched |
| VfxSmith free MIT library (`fire/torch`, `brazier`, `campfire`, `candle`) | `vfx/fire/`, halved to 15 fps and split into glow, body and emission |
| Hand-drawn in `build_castle.py` | smoke, haze, embers, sparks, ash, motes, glows, light rays, floor tiles, far skyline, mid walls, plinth, banner emblem |
| Composed from the PixelLab pieces | far trees |

## Known limits

- Little variation: the PixelLab trial ran out after 14 images.
- Columns, ground props and brazier pillar are drawn from a slight 3/4 angle; the rest is side view.
- The cage lost 20 rows of bars so it fits the screen; the gantry is widened by repeating timber.
- `preview/castle_preview.tscn` lays everything out for a walk-through. It is not a level.
- The preview has its own night light (dark red-violet, fire lights in red-orange), banners
  on `preview/banner_cloth.gdshader` + `banner.gd` (wind, and a swing when Raka runs past),
  dead trees and grass on the project's wind shaders, ground fog, and nothing drawn in front of Raka.
- For walls use `decorations/banner_*_hung`; `banner_*` still has the standing pole.
