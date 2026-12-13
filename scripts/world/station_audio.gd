extends "res://scripts/world/area_audio.gd"
## The station's own sounds: chime, cat and train. It only listens to the other parts.

const DIR := "res://assets/audio/station/"

var _chime: AudioStreamPlayer
var _meow: AudioStreamPlayer
var _engine: AudioStreamPlayer2D
var _doors: AudioStreamPlayer2D


func _ready() -> void:
	super()
	_chime = _player("Chime", _stream("announcement"), -6.0)
	_meow = _player("Meow", _stream("meow"), -8.0)
	var squeak := _player("Squeak", _stream("squeak"), -6.0)
	var events := get_node("../Events")
	events.connect(&"announcement_made", func() -> void: _chime.play())
	events.connect(&"cat_visited", func() -> void: _meow.play())
	events.connect(&"chase_started", func() -> void:
		squeak.play()
		_meow.play())
	var train := get_node_or_null("../Scenery/train") as Node2D
	if train:
		_engine = _on_train(train, "Engine")
		_doors = _on_train(train, "Doors")
		train.connect(&"phase_changed", _on_train_phase)
		_on_train_phase(train.get("phase"))


static func _stream(file: String) -> AudioStreamWAV:
	return load(DIR + file + ".wav") as AudioStreamWAV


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
			_engine.stream = _stream("train_arrive")
			_engine.play()
		&"departing":
			_engine.stream = _stream("train_depart")
			_engine.play()
		&"open", &"closing":
			_doors.stream = _stream("train_doors")
			_doors.play()
