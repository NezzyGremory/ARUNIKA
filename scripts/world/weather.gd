extends Node2D
## Weather for any area: rain in front of the camera, its sound, and how wet the ground is.
## It draws nothing while the sky is clear. The environment director passes `cover`, `rain`
## and `wetness` on to the light and to everything in the group "wet".

signal changed(state: StringName)

## State -> how covered the sky is, how hard it rains, how strong the wind.
const STATES := {
	&"clear": {"cover": 0.0, "rain": 0.0, "wind": 1.0},
	&"cloudy": {"cover": 0.75, "rain": 0.0, "wind": 1.25},
	&"light_rain": {"cover": 0.85, "rain": 0.4, "wind": 1.35},
	&"heavy_rain": {"cover": 1.0, "rain": 1.0, "wind": 2.0},
}
## Seconds for the sky to change, for the ground to get wet and to dry again.
const TURN := 4.0
const SOAK := 14.0
const DRY := 40.0
## Seconds of downpour to fill the puddles.
const FILL := 45.0
const QUIET := -40.0
## Names of area children the wet ground has to stay beneath.
const OVER_WATER: Array[String] = ["NPCs", "Walkers", "Shadows", "Interactables", "Counters", "Bayangan", "Hidup", "Depan"]
const LOUD := -8.0

var state: StringName = &"clear"
var cover: float = 0.0
var rain: float = 0.0
var wind: float = 1.0
var wetness: float = 0.0
## How much water has gathered in puddles, up to how hard it rains.
var water: float = 0.0

var _allowed: Array[StringName] = [&"clear"]
var _drops: Array[CPUParticles2D] = []
var _sound: AudioStreamPlayer
## The shine on the ground of the area we are in, and the drops bouncing off it.
var _ground: ColorRect
## Takes the screen afresh for it: places with their own reflections have already used it.
var _copy: BackBufferCopy
var _splash: CPUParticles2D


func _ready() -> void:
	z_index = 4
	add_to_group(&"weather")
	_drops = [_rain("Light", 90), _rain("Heavy", 190)]
	_sound = AudioStreamPlayer.new()
	_sound.name = "Sound"
	_sound.stream = preload("res://scripts/world/area_audio.gd").looped(load("res://assets/audio/station/rain.wav"))
	_sound.volume_db = QUIET
	add_child(_sound)
	_splash = _splashes()


## Called on entering an area: what its profile allows, starting with the usual kind.
func enter(allowed: Array[StringName]) -> void:
	_allowed = allowed
	var first: StringName = allowed[0] if not allowed.is_empty() else &"clear"
	if not state in allowed:
		change(first, true)
		# Nobody saw the sky turn: it has always been like this here.
		var target: Dictionary = STATES[state]
		cover = target.cover
		rain = target.rain
		wind = target.wind
		wetness = 1.0 if rain > 0.0 else 0.0
		water = rain


## Lays the wet ground of an area: `floor_y` is where feet stand. No floor for indoors.
func lay(area: Node, floor_y: float, width: float) -> void:
	if is_instance_valid(_copy):
		_copy.queue_free()
	_copy = null
	_ground = null
	_splash.position.y = floor_y
	_splash.visible = width > 0.0
	# Places with their own puddles keep them; this would mirror over the top.
	var own := area.find_children("*", "CanvasItem", true, false).any(func(n: Node) -> bool: return n.is_in_group(&"wet"))
	if width <= 0.0 or own or not area.is_inside_tree():
		return
	_ground = ColorRect.new()
	_ground.name = "WetGround"
	_ground.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_ground.position = Vector2(0, floor_y + 1.0)
	_ground.size = Vector2(width, 240.0 - floor_y)
	var material := ShaderMaterial.new()
	material.shader = preload("res://shaders/weather/wet_ground.gdshader")
	material.set_shader_parameter(&"size", _ground.size)
	_ground.material = material
	_copy = BackBufferCopy.new()
	_copy.copy_mode = BackBufferCopy.COPY_MODE_VIEWPORT
	_copy.visible = false
	_copy.add_child(_ground)
	area.add_child(_copy)
	# Under the people: after the ground art, before the first of what walks or falls on it.
	for i in area.get_child_count():
		if String(area.get_child(i).name) in OVER_WATER:
			area.move_child(_copy, i)
			break


## The sky as asked, at once: rain falling and the ground already soaked. For dev tools.
func set_now(to: StringName) -> void:
	# It never rains indoors, whoever asks.
	if _allowed.is_empty():
		return
	change(to, true)
	var target: Dictionary = STATES[state]
	cover = target.cover
	rain = target.rain
	wind = target.wind
	wetness = 1.0 if rain > 0.0 else 0.0
	# A start, so the puddles are seen to grow.
	water = rain * 0.3


## False if this area does not have such weather. `force` is for visual tests.
func change(to: StringName, force: bool = false) -> bool:
	if not STATES.has(to) or (not force and not to in _allowed):
		return false
	if to != state:
		state = to
		changed.emit(state)
	return true


func _process(delta: float) -> void:
	var target: Dictionary = STATES[state]
	cover = move_toward(cover, target.cover, delta / TURN)
	rain = move_toward(rain, target.rain, delta / TURN)
	wind = move_toward(wind, target.wind, delta / TURN)
	wetness = move_toward(wetness, 1.0 if rain > 0.0 else 0.0, delta / (SOAK if rain > 0.0 else DRY))
	water = move_toward(water, rain, delta / (FILL if rain > water else DRY))
	_drops[0].emitting = rain > 0.05
	_drops[1].emitting = rain > 0.6
	_splash.emitting = rain > 0.05 and _splash.visible
	_splash.modulate.a = clampf(rain * 1.4, 0.0, 1.0)
	if is_instance_valid(_ground):
		_copy.visible = wetness > 0.01
		var shine := _ground.material as ShaderMaterial
		shine.set_shader_parameter(&"wetness", wetness)
		shine.set_shader_parameter(&"water", water)
		shine.set_shader_parameter(&"rain", rain)
	if rain > 0.0:
		var camera := get_viewport().get_camera_2d()
		if camera:
			position.x = camera.get_screen_center_position().x
		_sound.volume_db = lerpf(QUIET, LOUD, sqrt(rain))
		if not _sound.playing:
			_sound.play()
	elif _sound.playing:
		_sound.stop()


## Little crowns thrown up where drops hit, along the floor and just below it.
func _splashes() -> CPUParticles2D:
	var splash := CPUParticles2D.new()
	splash.name = "Splash"
	splash.emitting = false
	splash.amount = 90
	splash.lifetime = 0.28
	splash.local_coords = false
	splash.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	splash.emission_rect_extents = Vector2(230, 0.5)
	splash.direction = Vector2.UP
	splash.spread = 65.0
	splash.gravity = Vector2(0, 340)
	splash.initial_velocity_min = 28.0
	splash.initial_velocity_max = 65.0
	splash.color = Color("dceaff", 0.85)
	add_child(splash)
	return splash


func _rain(node_name: String, amount: int) -> CPUParticles2D:
	var drops := CPUParticles2D.new()
	drops.name = node_name
	drops.emitting = false
	drops.amount = amount
	drops.lifetime = 0.65
	drops.position = Vector2(40, -16)
	drops.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	drops.emission_rect_extents = Vector2(290, 8)
	drops.direction = Vector2(-0.25, 1)
	drops.spread = 2.0
	drops.gravity = Vector2.ZERO
	drops.initial_velocity_min = 330.0
	drops.initial_velocity_max = 390.0
	drops.color = Color("cfe4ff", 0.6)
	var streak := Image.create(2, 6, false, Image.FORMAT_RGBA8)
	for y in 6:
		streak.set_pixel(1 - floori(y / 3.0), y, Color.WHITE)
	drops.texture = ImageTexture.create_from_image(streak)
	add_child(drops)
	return drops
