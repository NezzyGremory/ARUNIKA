extends Node
## Everything the station sounds like. It only listens to the other parts.

const DIR := "res://assets/audio/station/"

var _rain: AudioStreamPlayer
var _chime: AudioStreamPlayer
var _meow: AudioStreamPlayer
var _engine: AudioStreamPlayer2D
var _doors: AudioStreamPlayer2D


func _ready() -> void:
	_player("Music", "music", -14.0, true).play()
	_player("Ambience", "ambience", -12.0, true).play()
	_rain = _player("Rain", "rain", -8.0, true)
	_chime = _player("Chime", "announcement", -6.0, false)
	_meow = _player("Meow", "meow", -8.0, false)
	var squeak := _player("Squeak", "squeak", -6.0, false)
	var events := get_node("../Events")
	events.connect(&"announcement_made", func() -> void: _chime.play())
	events.connect(&"rain_started", _on_rain)
	events.connect(&"cat_visited", func() -> void: _meow.play())
	events.connect(&"chase_started", func() -> void:
		squeak.play()
		_meow.play())
	var train := get_node_or_null("../Scenery/train") as Node2D
	if train:
		_engine = _on_train(train, "Engine")
		_doors = _on_train(train, "Doors")
		train.connect(&"phase_changed", _on_train_phase)
		_on_train_phase(&"arriving")


static func _stream(file: String, loop: bool) -> AudioStreamWAV:
	var wav := (load(DIR + file + ".wav") as AudioStreamWAV).duplicate() as AudioStreamWAV
	if loop:
		wav.loop_mode = AudioStreamWAV.LOOP_FORWARD
		wav.loop_end = int(wav.get_length() * wav.mix_rate)
	return wav


func _player(node_name: String, file: String, volume: float, loop: bool) -> AudioStreamPlayer:
	var player := AudioStreamPlayer.new()
	player.name = node_name
	player.stream = _stream(file, loop)
	player.volume_db = volume
	add_child(player)
	return player


## A sound that comes from the train and fades with distance.
func _on_train(train: Node2D, node_name: String) -> AudioStreamPlayer2D:
	var player := AudioStreamPlayer2D.new()
	player.name = node_name
	player.max_distance = 900.0
	player.volume_db = -3.0
	train.add_child(player)
	return player


func _on_train_phase(phase: StringName) -> void:
	if phase == &"open":
		_engine.stop()
	match phase:
		&"arriving":
			_engine.stream = _stream("train_arrive", false)
			_engine.play()
		&"departing":
			_engine.stream = _stream("train_depart", false)
			_engine.play()
		&"open", &"closing":
			_doors.stream = _stream("train_doors", false)
			_doors.play()


func _on_rain(seconds: float) -> void:
	_rain.volume_db = -8.0
	_rain.play()
	var tween := create_tween()
	tween.tween_interval(seconds - 1.5)
	tween.tween_property(_rain, "volume_db", -40.0, 1.5)
	tween.tween_callback(_rain.stop)
