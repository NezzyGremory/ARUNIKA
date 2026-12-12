extends Node
## A soft footfall each time a foot lands, read from the player's animation.

const SOUND := "res://assets/audio/station/step%d.wav"
## Animation -> the frames on which a foot touches down.
const CONTACTS := {&"walk": [0, 4], &"run": [0, 3]}
const VOLUME := -15.0

## Footfalls so far.
var count: int = 0

var _player: Player
var _falling := false
var _sprite: AnimatedSprite2D
var _voices: Array[AudioStreamPlayer] = []
var _random := RandomNumberGenerator.new()


func setup(player: Player) -> void:
	_player = player
	_sprite = player.get_node("AnimatedSprite2D") as AnimatedSprite2D
	for i in 4:
		var voice := AudioStreamPlayer.new()
		voice.stream = load(SOUND % (i + 1)) as AudioStream
		voice.volume_db = VOLUME
		add_child(voice)
		_voices.append(voice)
	_sprite.frame_changed.connect(_on_frame_changed)
	player.state_changed.connect(_on_state_changed)


func _on_frame_changed() -> void:
	var frames: Array = CONTACTS.get(_sprite.animation, [])
	if _sprite.frame in frames:
		_step()


## Landing from a jump thuds too.
func _on_state_changed(state: Player.State) -> void:
	if _falling and state != Player.State.FALL and state != Player.State.JUMP:
		_step()
	_falling = state == Player.State.FALL


func _step() -> void:
	var voice := _voices[_random.randi() % _voices.size()]
	voice.pitch_scale = _random.randf_range(0.92, 1.08)
	voice.play()
	count += 1
