extends AnimatedSprite2D
## Pecks about on the platform and takes off when Raka comes close.

const SCARE_DISTANCE := 34.0
const RETURN_AFTER := 6.0

var _home: Vector2
var _time: float = 0.0
var _away: float = 0.0
var _direction: float = 1.0
var _player: Node2D


func _ready() -> void:
	_home = position
	_time = position.x * 0.37
	_player = get_tree().root.find_child("Player", true, false) as Node2D
	play(&"peck")


func _physics_process(delta: float) -> void:
	_time += delta
	if _away > 0.0:
		_away -= delta
		position += Vector2(_direction * 55.0, -38.0) * delta
		if _away <= 0.0:
			position = _home
			play(&"peck")
		visible = position.y > -20.0
		return
	if _player and absf(_player.global_position.x - global_position.x) < SCARE_DISTANCE:
		_direction = 1.0 if global_position.x >= _player.global_position.x else -1.0
		flip_h = _direction < 0.0
		_away = RETURN_AFTER
		play(&"fly")
		return
	# Peck for a while, then take a few steps.
	var walking := fmod(_time, 5.0) > 3.6
	if walking:
		var heading := 1.0 if int(_time / 5.0) % 2 == 0 else -1.0
		flip_h = heading < 0.0
		position.x = clampf(position.x + heading * 7.0 * delta, _home.x - 14.0, _home.x + 14.0)
	var wanted: StringName = &"walk" if walking else &"peck"
	if animation != wanted:
		play(wanted)
