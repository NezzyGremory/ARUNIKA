extends Node2D
## Leaves coming down over the menu. Each one has weight: it is pushed by the wind and by its
## own swing, but only catches up with them gradually, so it drifts instead of jerking. It
## fades in at the top, turns over in the air and tilts along where it is going. Now and then
## a gust leans on all of them.

const SHEET := preload("res://assets/ui/menu/exports/daun.png")
const CELL := Vector2(13, 7)

@export var count := 16
@export var gust_every := Vector2(7.0, 14.0)

var _leaves: Array[Dictionary] = []
var _random := RandomNumberGenerator.new()
var _time := 0.0
var _gust_at := 4.0
var _gust_from := -100.0
var _wind := 0.0


func _ready() -> void:
	_random.randomize()
	for i in count:
		var sprite := Sprite2D.new()
		sprite.name = "Daun%d" % i
		sprite.texture = SHEET
		sprite.region_enabled = true
		add_child(sprite)
		var leaf := {"node": sprite}
		_renew(leaf, _random.randf_range(-20.0, 230.0))
		_leaves.append(leaf)


func _process(delta: float) -> void:
	_time += delta
	if _time >= _gust_at:
		_gust_from = _time
		_gust_at = _time + _random.randf_range(gust_every.x, gust_every.y)
	var gust := 30.0 * sin(clampf((_time - _gust_from) / 4.5, 0.0, 1.0) * PI) ** 2
	_wind = lerpf(_wind, 5.0 + gust + 3.0 * sin(_time * 0.31), 1.0 - exp(-1.6 * delta))
	for leaf in _leaves:
		var age: float = _time * leaf["pace"] + leaf["phase"]
		var near: float = leaf["near"]
		# Where it would like to be going: down, wind-ward, swinging side to side.
		var sway := cos(age) * float(leaf["sway"]) * float(leaf["pace"])
		var want := Vector2(_wind * near + sway, float(leaf["fall"]) * (0.8 + 0.3 * sin(age * 0.5 + 1.0)))
		var vel: Vector2 = leaf["vel"]
		vel = vel.lerp(want, 1.0 - exp(-2.2 * delta))
		leaf["vel"] = vel
		leaf["at"] += vel * delta
		var sprite: Sprite2D = leaf["node"]
		sprite.position = leaf["at"]
		var turn := lerp_angle(sprite.rotation, clampf(vel.x * 0.03, -0.9, 0.9) + sin(age * 0.9) * 0.4 + float(leaf["tilt"]), 1.0 - exp(-4.0 * delta))
		sprite.rotation = turn
		var face := cos(age * 1.1 + float(leaf["phase"]))
		sprite.scale = Vector2(near, near * (0.3 + 0.7 * absf(face)))
		var fade := smoothstep(-10.0, 14.0, sprite.position.y) * smoothstep(250.0, 225.0, sprite.position.y)
		sprite.modulate = Color(Color.WHITE.darkened(0.2 * (1.0 - absf(face))), fade)
		if sprite.position.y > 250.0 or sprite.position.x > 456.0:
			_renew(leaf, _random.randf_range(-40.0, -10.0))


func _renew(leaf: Dictionary, y: float) -> void:
	leaf["at"] = Vector2(_random.randf_range(-70.0, 430.0), y)
	leaf["vel"] = Vector2(_random.randf_range(2.0, 8.0), _random.randf_range(8.0, 14.0))
	leaf["fall"] = _random.randf_range(10.0, 20.0)
	leaf["sway"] = _random.randf_range(6.0, 15.0)
	leaf["pace"] = _random.randf_range(0.7, 1.3)
	leaf["near"] = _random.randf_range(0.65, 1.1)
	leaf["tilt"] = _random.randf_range(-0.7, 0.3)
	leaf["phase"] = _random.randf() * TAU
	var sprite: Sprite2D = leaf["node"]
	sprite.region_rect = Rect2(Vector2(_random.randi_range(0, 3) * CELL.x, 0), CELL)
	sprite.position = leaf["at"]
