extends Node
## Music and background sound of one area. Both fade up on arrival and, when the world
## manager leaves the area, fade out with the picture. An area with sounds of its own
## extends this, as station_audio.gd does.

const SILENT := -40.0
const FADE_IN := 0.6

@export var music: AudioStream
@export_range(-40.0, 6.0) var music_volume: float = -14.0
@export var ambience: AudioStream
@export_range(-40.0, 6.0) var ambience_volume: float = -12.0

var _loops: Array[AudioStreamPlayer] = []


func _ready() -> void:
	add_to_group(&"area_audio")
	_background("Music", music, music_volume)
	_background("Ambience", ambience, ambience_volume)


func fade_out(seconds: float) -> void:
	for player in _loops:
		create_tween().tween_property(player, "volume_db", SILENT, seconds)


func _background(node_name: String, stream: AudioStream, volume: float) -> void:
	if stream == null:
		return
	var player := _player(node_name, looped(stream), SILENT)
	player.play()
	_loops.append(player)
	create_tween().tween_property(player, "volume_db", volume, FADE_IN)


func _player(node_name: String, stream: AudioStream, volume: float) -> AudioStreamPlayer:
	var player := AudioStreamPlayer.new()
	player.name = node_name
	player.stream = stream
	player.volume_db = volume
	add_child(player)
	return player


## A copy that repeats without end; other formats loop by their import settings.
static func looped(stream: AudioStream) -> AudioStream:
	var wav := stream as AudioStreamWAV
	if wav == null:
		return stream
	wav = wav.duplicate() as AudioStreamWAV
	wav.loop_mode = AudioStreamWAV.LOOP_FORWARD
	wav.loop_end = int(wav.get_length() * wav.mix_rate)
	return wav
