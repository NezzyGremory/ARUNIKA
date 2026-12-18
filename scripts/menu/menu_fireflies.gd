extends Node2D
## Fireflies drifting low over the meadow: each wanders on its own slow loop and breathes its
## light in and out, so the grass seems to be glittering. Set `moths` for ones that circle the
## lantern instead.

@export var count := 22
## Top and bottom of the band they live in, in screen pixels.
@export var band := Vector2(150.0, 236.0)
@export var moths := 0
@export var lantern := Vector2(88.0, 116.0)

var _flies: Array[Dictionary] = []
var _time := 0.0
var _random := RandomNumberGenerator.new()


func _ready() -> void:
	_random.randomize()
	var add := CanvasItemMaterial.new()
	add.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	material = add
	for i in count + moths:
		_flies.append({"home": Vector2(_random.randf_range(8.0, 420.0), _random.randf_range(band.x, band.y)),
				"reach": Vector2(_random.randf_range(8.0, 26.0), _random.randf_range(4.0, 12.0)),
				"pace": Vector2(_random.randf_range(0.12, 0.34), _random.randf_range(0.17, 0.4)),
				"phase": _random.randf() * TAU, "beat": _random.randf_range(0.45, 1.1),
				"hue": _random.randf(), "moth": i >= count, "at": Vector2.ZERO})


## Where the first one is.
func lead() -> Vector2:
	return _flies[0]["at"] if not _flies.is_empty() else Vector2.ZERO


func _process(delta: float) -> void:
	_time += delta
	for fly in _flies:
		var phase: float = fly["phase"]
		if fly["moth"]:
			var turn := _time * 1.3 + phase
			fly["at"] = lantern + Vector2(cos(turn) * (15.0 + 5.0 * sin(turn * 0.37)), sin(turn * 1.9) * 9.0 + sin(turn * 0.5) * 4.0)
		else:
			var pace: Vector2 = fly["pace"]
			var reach: Vector2 = fly["reach"]
			fly["at"] = (fly["home"] as Vector2) + Vector2(sin(_time * pace.x + phase) * reach.x + sin(_time * pace.x * 2.7 + phase * 1.7) * reach.x * 0.3,
					sin(_time * pace.y + phase * 0.6) * reach.y)
	queue_redraw()


func _draw() -> void:
	for fly in _flies:
		var at: Vector2 = (fly["at"] as Vector2).floor()
		if fly["moth"]:
			var flap := 1.0 + floorf(absf(sin(_time * 21.0 + float(fly["phase"]))) * 2.0)
			var dust := Color(0.95, 0.9, 0.78, 0.9)
			draw_rect(Rect2(at + Vector2(-flap - 1, -1), Vector2(flap, 2)), dust)
			draw_rect(Rect2(at + Vector2(1, -1), Vector2(flap, 2)), dust)
			draw_rect(Rect2(at, Vector2(1, 2)), Color(0.4, 0.3, 0.22))
			continue
		# Lit for a moment, then dark for a longer one.
		var light := smoothstep(0.35, 0.95, 0.5 + 0.5 * sin(_time * float(fly["beat"]) + float(fly["phase"]) * 3.0))
		if light <= 0.02:
			continue
		var tone := Color(0.72, 1.0, 0.38).lerp(Color(1.0, 0.92, 0.42), float(fly["hue"]))
		draw_rect(Rect2(at - Vector2(3, 3), Vector2(7, 7)), Color(tone, 0.035 * light))
		draw_rect(Rect2(at - Vector2(2, 2), Vector2(5, 5)), Color(tone, 0.07 * light))
		draw_rect(Rect2(at - Vector2(1, 0), Vector2(3, 1)), Color(tone, 0.32 * light))
		draw_rect(Rect2(at - Vector2(0, 1), Vector2(1, 3)), Color(tone, 0.32 * light))
		draw_rect(Rect2(at, Vector2.ONE), Color(1.0, 1.0, 0.85, light))
