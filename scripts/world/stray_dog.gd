extends Node2D
## A stray with its own round of the kampung: it trots, sits, barks and curls up. It only
## moves while it is about (late_night.gd shows and hides it) and has no physics.

const ACTIVE_DISTANCE := 280.0
const BARK_EVERY := 1.7

## In order, then again from the first: [x, seconds there, animation there]
@export var stops: Array = []
@export var pace: float = 34.0

var _next: int = 0
var _left: float = 0.0
var _until_bark: float = 0.0

@onready var _sprite: AnimatedSprite2D = $Sprite
@onready var _bark: AudioStreamPlayer2D = get_node_or_null("Bark")


func bark() -> void:
	if _bark and visible:
		_bark.play()


func _process(delta: float) -> void:
	if visible and is_physics_processing() and not stops.is_empty() and _left <= 0.0:
		position.x = move_toward(position.x, float(stops[_next][0]), pace * delta)


func _physics_process(delta: float) -> void:
	if not visible or stops.is_empty():
		return
	var camera := get_viewport().get_camera_2d()
	_sprite.speed_scale = 1.0 if camera == null \
			or absf(global_position.x - camera.get_screen_center_position().x) < ACTIVE_DISTANCE else 0.0
	var stop: Array = stops[_next]
	if _left > 0.0:
		_left -= delta
		if stop[2] == "bark":
			_until_bark -= delta
			if _until_bark <= 0.0:
				_until_bark = BARK_EVERY
				bark()
		if _left <= 0.0:
			_next = (_next + 1) % stops.size()
		return
	var goal: float = stop[0]
	if position.x != goal:
		_sprite.flip_h = goal < position.x
		_sprite.play(&"walk")
		return
	_left = stop[1]
	_until_bark = 0.0
	_sprite.play(stop[2])
