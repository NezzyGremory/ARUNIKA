extends Node
## The music under a directed scene. Takes over from the area's own music and crossfades
## between tunes as the scene changes its mood.

const AUDIO := "res://assets/audio/murkala/"
const SILENT := -40.0

var tune: StringName = &""

var _player: AudioStreamPlayer


## Fades to the named tune in assets/audio/murkala/. An empty name fades to silence.
func play(to: StringName, volume: float = -14.0, seconds: float = 2.0) -> void:
	if to == tune:
		return
	tune = to
	_quieten_area()
	if _player:
		var old := _player
		var out := old.create_tween()
		out.tween_property(old, "volume_db", SILENT, seconds)
		out.tween_callback(old.queue_free)
		_player = null
	if to == &"":
		return
	_player = AudioStreamPlayer.new()
	_player.name = String(to).capitalize()
	_player.stream = preload("res://scripts/world/area_audio.gd").looped(load(AUDIO + to + ".wav"))
	_player.volume_db = SILENT
	add_child(_player)
	_player.play()
	_player.create_tween().tween_property(_player, "volume_db", volume, seconds)


func _quieten_area() -> void:
	# After the area's own fade-in has run its course, or the two would fight.
	await get_tree().create_timer(0.8, false).timeout
	if tune != &"":
		get_tree().call_group(&"area_audio", &"fade_out", 1.2)
