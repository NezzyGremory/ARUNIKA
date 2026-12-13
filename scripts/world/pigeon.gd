extends AnimatedSprite2D
## Pecks about on the platform, takes off when Raka comes close and flies back down, by the
## way it left, once he has gone.

const SCARE_DISTANCE := 34.0
## Seconds before it thinks of coming back.
const RETURN_AFTER := 6.0
const CLIMB := Vector2(55.0, -38.0)
const ABOVE_SCREEN := -20.0

enum State { PECKING, LEAVING, RETURNING }

var _state := State.PECKING
var _home: Vector2
var _time: float = 0.0
var _away: float = 0.0
var _direction: float = 1.0
var _player: Node2D


func _ready() -> void:
	_home = position
	_time = position.x * 0.37
	_player = get_tree().get_first_node_in_group(&"player") as Node2D
	play(&"peck")


func _physics_process(delta: float) -> void:
	_time += delta
	match _state:
		State.PECKING:
			_peck(delta)
		State.LEAVING:
			_away += delta
			if position.y > ABOVE_SCREEN:
				position += Vector2(CLIMB.x * _direction, CLIMB.y) * delta
			elif _away > RETURN_AFTER and not _raka_near(_home.x, SCARE_DISTANCE * 2.0):
				_state = State.RETURNING
				flip_h = _direction > 0.0
		State.RETURNING:
			position = position.move_toward(_home, CLIMB.length() * delta)
			if _raka_near(position.x, SCARE_DISTANCE) and position.y > _home.y - 60.0:
				_take_off()
			elif position == _home:
				_state = State.PECKING
				play(&"peck")
	visible = position.y > ABOVE_SCREEN


func _peck(delta: float) -> void:
	if _raka_near(global_position.x, SCARE_DISTANCE):
		_take_off()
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


func _take_off() -> void:
	_state = State.LEAVING
	_away = 0.0
	_direction = 1.0 if global_position.x >= _player.global_position.x else -1.0
	flip_h = _direction < 0.0
	play(&"fly")


func _raka_near(x: float, distance: float) -> bool:
	return _player != null and absf(_player.global_position.x - x) < distance
