extends Node2D
## Now and then a small flock crosses the evening sky, wings beating out of step.

const INK := Color(0.2, 0.16, 0.31)
const FLOCK := [Vector2(0, 0), Vector2(-11, 5), Vector2(-9, -6), Vector2(-22, 10), Vector2(-20, -11), Vector2(-33, 14)]

@export var speed := 19.0
@export var rest := Vector2(3.0, 8.0)

var _at := Vector2(175, 66)
var _way := 1.0
var _wait := 0.0
var _size := 1.0
var _time := 0.0
var _random := RandomNumberGenerator.new()


## Where the first bird is.
func lead() -> Vector2:
	return _at


func _process(delta: float) -> void:
	_time += delta
	if _wait > 0.0:
		_wait -= delta
		return
	_at.x += speed * _size * _way * delta
	if (_way > 0.0 and _at.x > 520.0) or (_way < 0.0 and _at.x < -90.0):
		_way = 1.0 if _random.randf() < 0.6 else -1.0
		_size = _random.randf_range(0.65, 1.15)
		_at = Vector2(-60.0 if _way > 0.0 else 490.0, _random.randf_range(34.0, 112.0))
		_wait = _random.randf_range(rest.x, rest.y)
	queue_redraw()


func _draw() -> void:
	for i in FLOCK.size():
		var bob := Vector2(0, sin(_time * 1.3 + i * 1.9) * 2.0)
		var spot: Vector2 = _at + (FLOCK[i] as Vector2) * Vector2(_way, 1) * _size + bob
		var beat := sin(_time * (7.0 + 0.5 * i) + i * 1.3)
		# A glide now and then.
		beat *= smoothstep(-0.6, 0.1, sin(_time * 0.7 + i))
		var span := 4.6 * _size
		var tip := -beat * 2.8 * _size
		draw_polyline(PackedVector2Array([spot + Vector2(-span, tip), spot + Vector2(-span * 0.45, tip * 0.25 - 1.0), spot,
				spot + Vector2(span * 0.45, tip * 0.25 - 1.0), spot + Vector2(span, tip)]), INK, 0.9)
