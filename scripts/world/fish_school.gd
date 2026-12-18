extends Node2D
## Small fish in a river, and the foam that rides the current. Put it over the water and under
## its reflection. The fish swim up against the flow in loose schools, each with its own
## pace and wobble, now and then darting ahead; the foam only drifts with the water. Nothing
## is random after the first frame except when a fish darts, and all of it stays inside `band`.

const FLOW := 9.0

## The water they live in, in area pixels: x range and the top and bottom of the water.
@export var span: Vector2 = Vector2(0.0, 2400.0)
@export var band: Vector2 = Vector2(226.0, 238.0)
@export var schools: int = 9
@export var foam: int = 40
@export var fish_a: Texture2D
@export var fish_b: Texture2D
@export var foam_texture: Texture2D
@export var tint: Color = Color(1.0, 1.0, 1.0, 0.95)

var _fish: Array[Dictionary] = []
var _flecks: Array[Dictionary] = []
var _random := RandomNumberGenerator.new()
var _clock := 0.0


func _ready() -> void:
	_random.seed = 7
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	for s in schools:
		var home := _random.randf_range(span.x + 60.0, span.y - 60.0)
		var depth := _random.randf_range(band.x + 2.0, band.y - 2.0)
		var pace := _random.randf_range(4.0, 9.0)
		for k in _random.randi_range(3, 6):
			var sprite := Sprite2D.new()
			sprite.texture = fish_a
			sprite.modulate = tint
			add_child(sprite)
			sprite.position = Vector2(home + _random.randf_range(-22.0, 22.0), depth + _random.randf_range(-3.0, 3.0))
			_fish.append({"sprite": sprite, "pace": pace * _random.randf_range(0.8, 1.2), "phase": _random.randf() * TAU,
					"base": sprite.position.y, "dart": 0.0, "wait": _random.randf_range(3.0, 12.0)})
	for i in foam:
		var fleck := Sprite2D.new()
		fleck.texture = foam_texture
		fleck.modulate = Color(1.0, 0.95, 0.86, 0.55)
		add_child(fleck)
		fleck.position = Vector2(_random.randf_range(span.x, span.y), _random.randf_range(band.x - 2.0, band.y + 2.0))
		_flecks.append({"sprite": fleck, "pace": FLOW * _random.randf_range(0.6, 1.4)})


func _process(delta: float) -> void:
	_clock += delta
	var camera := get_viewport().get_camera_2d()
	var seen := camera.get_screen_center_position().x if camera else 0.0
	for f in _fish:
		var sprite := f["sprite"] as Sprite2D
		if absf(sprite.position.x - seen) > 340.0:
			# Out of sight: carry on without drawing the tail.
			sprite.position.x = _wrap(sprite.position.x - f["pace"] * delta)
			continue
		f["wait"] -= delta
		if f["wait"] <= 0.0:
			f["dart"] = 0.7
			f["wait"] = _random.randf_range(5.0, 14.0)
		var speed: float = f["pace"] + (36.0 * f["dart"] if f["dart"] > 0.0 else 0.0)
		f["dart"] = maxf(0.0, f["dart"] - delta)
		sprite.position.x = _wrap(sprite.position.x - speed * delta)
		sprite.position.y = f["base"] + sin(_clock * 1.3 + f["phase"]) * 1.2
		sprite.flip_h = false
		sprite.texture = fish_a if int((_clock * (3.0 + speed * 0.2) + f["phase"]) ) % 2 == 0 else fish_b
	for fleck in _flecks:
		var sprite := fleck["sprite"] as Sprite2D
		sprite.position.x = _wrap(sprite.position.x - fleck["pace"] * delta)
		sprite.modulate.a = 0.35 + 0.25 * sin(_clock * 1.7 + sprite.position.x * 0.3)


func _wrap(x: float) -> float:
	return span.y if x < span.x else x
