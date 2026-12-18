extends Resource
## The light of one moment. An area_profile.gd holds one for each part of the day and the
## environment director applies the mix. Defaults are neutral.

## What can be mixed, in two kinds: passed to the screen shader, and used elsewhere.
const SCREEN: Array[StringName] = [&"intensity", &"shade_tint", &"light_tint", &"saturation", &"bloom",
		&"bloom_threshold", &"contrast", &"filmic", &"light_clamp", &"dither", &"vignette", &"sunlight", &"sun", &"rays", &"glow"]
const WORLD: Array[StringName] = [&"ambient", &"horizon", &"lamps", &"shadow_slant", &"shadow_strength",
		&"key_energy", &"key_height", &"far_tint", &"emissive"]

## Multiplied into the whole world, but not the UI.
@export var ambient: Color = Color.WHITE
## Glow along the horizon; its alpha is the strength.
@export var horizon: Color = Color(1, 0.62, 0.35, 0)
## How far lamps and windows are lit: 0 off, 0.4 a faint halo at dusk, 1 night.
@export_range(0.0, 1.0) var lamps: float = 0.0
@export_group("Screen shader")
## Fades the whole shader: 0 leaves the picture untouched, 1 is as authored.
@export_range(0.0, 1.0) var intensity: float = 1.0
## Multiplied into the dark and the light parts of the picture.
@export var shade_tint: Color = Color.WHITE
@export var light_tint: Color = Color.WHITE
@export_range(0.0, 2.0) var saturation: float = 1.0
@export_range(0.0, 1.0) var bloom: float = 0.0
## Only pixels brighter than this bloom: flames, lamps, glowing windows, not pale walls.
@export_range(0.3, 1.0) var bloom_threshold: float = 0.66
## S-curve over the mid-tones: deeper darks, cleaner lights.
@export_range(0.0, 1.0) var contrast: float = 0.0
## Filmic tone curve: soft highlights, rich shadows. Keep it light (0.2 to 0.4).
@export_range(0.0, 1.0) var filmic: float = 0.0
## Where light stops adding up: brighter than this is eased back, so pools of light never
## burn out to white. 1 leaves the picture alone.
@export_range(0.5, 1.0) var light_clamp: float = 1.0
## A one-pixel ordered dither over soft gradients (light pools, haze), at the art's own pixel
## size, so they step like pixel art instead of banding or blurring. 0 off.
@export_range(0.0, 1.0) var dither: float = 0.0
@export_range(0.0, 1.0) var vignette: float = 0.0
@export_group("Sun")
@export var sunlight: Color = Color.WHITE
## Where the sun or moon is, in screen widths and heights from the top left.
@export var sun: Vector2 = Vector2(0.86, -0.12)
@export_range(0.0, 0.5) var rays: float = 0.0
## Brightness around the sun itself.
@export_range(0.0, 0.5) var glow: float = 0.0
@export_group("Key light")
## A light from the sun, the moon or the sky, falling across the whole area from the
## direction of `sun`. Flat sprites only get brighter; sprites with a normal map get modelled
## by it, lit on the side that faces it. 0 off (the ambient alone lights the place).
@export_range(0.0, 1.5) var key_energy: float = 0.0
## How high the key light stands: 0 grazing, 1 straight on.
@export_range(0.0, 1.0) var key_height: float = 0.55
@export_group("Depth")
## Far layers fade toward this colour by their depth (a Parallax2D that hardly scrolls is
## far); alpha is the strength. Atmospheric perspective for backgrounds only.
@export var far_tint: Color = Color(1, 1, 1, 0)
@export_group("Emissive")
## How strongly emissive things (flames, lamp glass, lit windows, spirit light) shine
## through the dark: 0 they darken like everything else, 1 they keep their full colour.
@export_range(0.0, 1.5) var emissive: float = 1.0
@export_group("Shadows")
## Pixels a shadow leans to the right for each pixel of height; negative leans left.
@export_range(-1.0, 1.0) var shadow_slant: float = 0.45
@export_range(0.0, 1.0) var shadow_strength: float = 1.0


func apply(material: ShaderMaterial) -> void:
	for setting in SCREEN:
		material.set_shader_parameter(setting, get(setting))


## A new atmosphere, part of the way from this one to another.
func mixed(other: Resource, amount: float) -> Resource:
	var result := duplicate()
	for setting: StringName in SCREEN + WORLD:
		result.set(setting, lerp(get(setting), other.get(setting), amount))
	return result
