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
const QUIET := -40.0
const LOUD := -8.0

var state: StringName = &"clear"
var cover: float = 0.0
var rain: float = 0.0
var wind: float = 1.0
var wetness: float = 0.0

var _allowed: Array[StringName] = [&"clear"]
var _drops: Array[CPUParticles2D] = []
var _sound: AudioStreamPlayer


func _ready() -> void:
	z_index = 4
	add_to_group(&"weather")
	_drops = [_rain("Light", 90), _rain("Heavy", 190)]
	_sound = AudioStreamPlayer.new()
	_sound.name = "Sound"
	_sound.stream = preload("res://scripts/world/area_audio.gd").looped(load("res://assets/audio/station/rain.wav"))
	_sound.volume_db = QUIET
	add_child(_sound)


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
	_drops[0].emitting = rain > 0.05
	_drops[1].emitting = rain > 0.6
	if rain > 0.0:
		var camera := get_viewport().get_camera_2d()
		if camera:
			position.x = camera.get_screen_center_position().x
		_sound.volume_db = lerpf(QUIET, LOUD, sqrt(rain))
		if not _sound.playing:
			_sound.play()
	elif _sound.playing:
		_sound.stop()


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
