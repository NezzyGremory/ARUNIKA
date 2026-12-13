extends Resource
## The light of one moment. An area_profile.gd holds one for each part of the day and the
## environment director applies the mix. Defaults are neutral.

## What can be mixed, in two kinds: passed to the screen shader, and used elsewhere.
const SCREEN: Array[StringName] = [&"intensity", &"shade_tint", &"light_tint", &"saturation", &"bloom",
		&"vignette", &"sunlight", &"sun", &"rays", &"glow"]
const WORLD: Array[StringName] = [&"ambient", &"horizon", &"lamps", &"shadow_slant", &"shadow_strength"]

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
@export_range(0.0, 1.0) var vignette: float = 0.0
@export_group("Sun")
@export var sunlight: Color = Color.WHITE
## Where the sun or moon is, in screen widths and heights from the top left.
@export var sun: Vector2 = Vector2(0.86, -0.12)
@export_range(0.0, 0.5) var rays: float = 0.0
## Brightness around the sun itself.
@export_range(0.0, 0.5) var glow: float = 0.0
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
