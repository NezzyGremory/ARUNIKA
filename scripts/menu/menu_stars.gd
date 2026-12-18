extends Node2D
## The first stars of the evening, twinkling in whole pixels, and sometimes one that falls.

var _stars: Array[Dictionary] = []
var _time := 0.0
var _fall_from := 6.0
var _random := RandomNumberGenerator.new()


func _ready() -> void:
	_random.seed = 8
	for i in 70:
		var y := _random.randf() ** 1.7 * 100.0
		_stars.append({"at": Vector2(_random.randi_range(0, 426), int(y)), "far": y / 100.0,
				"beat": _random.randf_range(0.6, 2.4), "phase": _random.randf() * TAU, "big": _random.randf() < 0.16})


func _process(delta: float) -> void:
	_time += delta
	if _time > _fall_from + 1.0:
		_fall_from = _time + _random.randf_range(9.0, 20.0)
	queue_redraw()


func _draw() -> void:
	for star in _stars:
		var light: float = (0.55 + 0.45 * sin(_time * float(star["beat"]) + float(star["phase"]))) * (1.0 - float(star["far"]))
		var at: Vector2 = star["at"]
		draw_rect(Rect2(at, Vector2.ONE), Color(1.0, 0.95, 0.88, light))
		if star["big"]:
			for arm: Vector2 in [Vector2.LEFT, Vector2.RIGHT, Vector2.UP, Vector2.DOWN]:
				draw_rect(Rect2(at + arm, Vector2.ONE), Color(0.93, 0.84, 1.0, light * 0.45))
	var t := _time - _fall_from
	if t >= 0.0 and t <= 1.0:
		for i in 16:
			var at := (Vector2(372, 6) + Vector2(-120, 48) * (t - i * 0.012)).floor()
			draw_rect(Rect2(at, Vector2.ONE), Color(1.0, 0.95, 0.85, (1.0 - i / 16.0) * sin(t * PI)))
