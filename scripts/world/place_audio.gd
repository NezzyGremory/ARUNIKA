extends "res://scripts/world/area_audio.gd"
## Area sound that also has things to hear from where they stand: a pan, a grill, people
## talking. Cyclists ring when they come up to Raka, and now and then a motorbike goes by
## in the next street.

const SILENT_PLACE := -60.0

## [node name, sound, position, volume in decibels, how far it carries in pixels]
@export var places: Array = []
## Where set, from five until six in the evening these take over from the night's.
@export var day_ambience: AudioStream
@export var day_music: AudioStream
## Voices heard by night that fall silent in the day.
@export var night_only: PackedStringArray = []
@export var bell: AudioStream
@export var vehicle: AudioStream
## Shortest and longest wait between two vehicles, in seconds.
@export var vehicle_wait: Vector2 = Vector2(35.0, 70.0)

var _spots: Array[AudioStreamPlayer2D] = []
var _until_vehicle: float = 12.0
var _passing: AudioStreamPlayer
var _random := RandomNumberGenerator.new()
var _day := false


func _ready() -> void:
	super()
	for place: Array in places:
		var spot := _placed(place[0], looped(place[1]), place[2], place[3], place[4])
		_spots.append(spot)
		spot.play()
	_tag("Ambience", ambience)
	_tag("Music", music)
	if vehicle:
		_passing = _player("Vehicle", vehicle, -20.0)
	if bell:
		var ring := _placed("Bell", bell, Vector2.ZERO, -12.0, 320.0)
		for walker in get_node("../Walkers").get_children():
			if walker.get("rides"):
				walker.connect(&"nearing", func() -> void:
					ring.position = (walker as Node2D).position
					ring.play())


## Says which sound a loop is playing, as the copy that loops no longer knows its file.
func _tag(node_name: String, stream: AudioStream) -> void:
	var player := get_node_or_null(node_name) as AudioStreamPlayer
	if player and stream:
		player.set_meta(&"tune", stream.resource_path.get_file().get_basename())


# The clock is only right once the world has set it, so this is not decided in _ready.
func _keep_time() -> void:
	var world := get_tree().get_first_node_in_group(&"world")
	if world == null:
		return
	var hour := int(world.get_node("WorldTime").call("hour"))
	var day := hour >= 5 and hour < 18
	if day != _day:
		_day = day
		_swap("Ambience", day_ambience if day else ambience)
		_swap("Music", day_music if day else music)
		for spot_name in night_only:
			var spot := get_node_or_null(spot_name) as AudioStreamPlayer2D
			if spot:
				spot.stream_paused = day


func _swap(node_name: String, stream: AudioStream) -> void:
	var player := get_node_or_null(node_name) as AudioStreamPlayer
	var other: AudioStream = day_ambience if node_name == "Ambience" else day_music
	# Nothing to swap to: the area sounds the same all day.
	if player == null or stream == null or other == null:
		return
	player.stream = looped(stream)
	_tag(node_name, stream)
	player.play()


func _process(delta: float) -> void:
	_keep_time()
	if _passing == null:
		return
	_until_vehicle -= delta
	if _until_vehicle <= 0.0:
		_until_vehicle = _random.randf_range(vehicle_wait.x, vehicle_wait.y)
		_passing.play()


func fade_out(seconds: float) -> void:
	super(seconds)
	for spot in _spots:
		create_tween().tween_property(spot, "volume_db", SILENT_PLACE, seconds)


func _placed(node_name: String, stream: AudioStream, at: Vector2, volume: float, carries: float) -> AudioStreamPlayer2D:
	var player := AudioStreamPlayer2D.new()
	player.name = node_name
	player.stream = stream
	player.position = at
	player.volume_db = volume
	player.max_distance = carries
	player.attenuation = 1.6
	add_child(player)
	return player
