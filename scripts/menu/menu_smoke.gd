extends Node2D
## A thread of cooking smoke from the house by the paddies.

const PUFFS := 14

var _time := 0.0


func _process(delta: float) -> void:
	_time += delta
	queue_redraw()


func _draw() -> void:
	for i in PUFFS:
		var t := fposmod(_time * 0.09 + float(i) / PUFFS, 1.0)
		var at := Vector2(t * t * 26.0 + sin(t * 7.0 + _time * 0.6) * 3.0 * t, -t * 46.0).floor()
		var size := 1.0 + floorf(t * 5.0)
		var alpha := 0.42 * smoothstep(0.0, 0.12, t) * (1.0 - t)
		var colour := Color(0.93, 0.83, 0.88, alpha)
		draw_rect(Rect2(at - Vector2(size, 0), Vector2(size * 2 + 1, 1 + floorf(t * 3.0))), colour)
		draw_rect(Rect2(at - Vector2(size - 1, 1), Vector2(size * 2 - 1, 3 + floorf(t * 3.0))), Color(colour, alpha * 0.6))
