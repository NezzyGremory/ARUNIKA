extends Node2D
## What makes the city centre glow: neon and lamp light in the wet air, the same light smeared
## down the asphalt, mist, and the small parallax inside the alley. Presentation only.

const FLOOR := 192.0
const ALLEY_X := 680.0

## [x, y, radius, colour] of every light in the street.
@export var lights: Array = []

var _time := 0.0
var _glow: GradientTexture2D
var _haze: ColorRect


func _ready() -> void:
	var ramp := Gradient.new()
	ramp.offsets = PackedFloat32Array([0.0, 0.35, 1.0])
	ramp.colors = PackedColorArray([Color(1, 1, 1, 0.55), Color(1, 1, 1, 0.16), Color(1, 1, 1, 0)])
	_glow = GradientTexture2D.new()
	_glow.gradient = ramp
	_glow.width = 64
	_glow.height = 64
	_glow.fill = GradientTexture2D.FILL_RADIAL
	_glow.fill_from = Vector2(0.5, 0.5)
	_glow.fill_to = Vector2(1.0, 0.5)
	var add := CanvasItemMaterial.new()
	add.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	add.light_mode = CanvasItemMaterial.LIGHT_MODE_UNSHADED
	material = add
	_haze = ColorRect.new()
	_haze.name = "Kabut"
	_haze.size = Vector2(520, 110)
	_haze.position.y = 135.0
	_haze.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var fog := ShaderMaterial.new()
	fog.shader = load("res://shaders/weather/volumetric_fog.gdshader") as Shader
	for key: Array in [["size", _haze.size], ["density", 0.2], ["speed", 5.0], ["colour", Color(0.5, 0.4, 0.75)]]:
		fog.set_shader_parameter(key[0], key[1])
	_haze.material = fog
	add_child(_haze)


func _process(delta: float) -> void:
	_time += delta
	var camera := get_viewport().get_camera_2d()
	if camera:
		var centre := camera.get_screen_center_position().x
		_haze.position.x = floorf(centre - 260.0)
		(_haze.material as ShaderMaterial).set_shader_parameter(&"scroll", _haze.position.x)
		var alley := get_node_or_null("../Lorong")
		if alley:
			var away := centre - ALLEY_X
			(alley.get_node("Dalam") as Node2D).position.x = ALLEY_X + roundf(clampf(away * 0.13, -22.0, 22.0))
			(alley.get_node("Tengah") as Node2D).position.x = ALLEY_X + roundf(clampf(away * 0.065, -12.0, 12.0))
	queue_redraw()


func _draw() -> void:
	for i in lights.size():
		var light: Array = lights[i]
		var colour: Color = light[3]
		var breath := 0.88 + 0.12 * sin(_time * (1.3 + i % 5 * 0.4) + i)
		# Now and then a tube stutters.
		if i % 7 == 3 and fmod(_time + i, 6.3) < 0.18:
			breath *= 0.35
		var radius: float = light[2]
		draw_texture_rect(_glow, Rect2(Vector2(light[0] - radius, light[1] - radius), Vector2(radius, radius) * 2.0), false, Color(colour, breath * 0.42))
		# The same light lying in the wet road, in broken streaks.
		for row in range(0, 29, 2):
			var y := FLOOR + 18.0 + row
			var sway := roundf(sin(_time * 1.8 + row * 0.7 + i) * 2.0)
			var wide := roundf(radius * (0.36 + 0.2 * sin(row * 1.9 + i)))
			var fade := 0.34 * breath * (1.0 - row / 32.0)
			draw_rect(Rect2(roundf(light[0] - wide / 2.0) + sway, y, wide, 1), Color(colour, fade))
