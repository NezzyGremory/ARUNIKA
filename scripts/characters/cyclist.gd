extends Node2D
## Rides through on a lane nobody walks in, out past one end of the street and later back
## from there. Slows for whatever is in the lane, waits, and goes on when it is clear. Only
## one is in the street at a time, so two never meet.

const GROUP := &"bicycle"
## Wheel to wheel, half of it: the space the bicycle takes up.
@export var half_length: float = 22.0
@export var pace: float = 62.0
## [from x, to x, y] in turn.
@export var runs: Array = []
## Seconds outside before the next one.
@export var rests: float = 16.0
@export var first: float = 6.0

## How near something may get before the brakes are on, and where the bicycle stops.
const SEES := 84.0
const STOPS := 14.0
const LANE := 15.0
const GATHER := 46.0

var speed := 0.0
var _run := 0
var _wait := 0.0
var _rang := false

@onready var _sprite: AnimatedSprite2D = $Sprite
@onready var _bell: AudioStreamPlayer2D = get_node_or_null("Bell")


func _ready() -> void:
	add_to_group(GROUP)
	add_to_group(&"street")
	visible = false
	_wait = first


func _physics_process(delta: float) -> void:
	if not visible:
		_wait -= delta
		if _wait <= 0.0 and _may_start():
			_start()
		return
	var run: Array = runs[_run]
	var ahead := signf(float(run[1]) - position.x)
	var gap := _gap(ahead)
	var goal := pace * clampf((gap - STOPS) / (SEES - STOPS), 0.0, 1.0)
	speed = move_toward(speed, goal, GATHER * (3.0 if goal < speed else 1.0) * delta)
	if gap < SEES and not _rang:
		_rang = true
		if _bell:
			_bell.play()
	elif gap >= SEES:
		_rang = false
	position.x = move_toward(position.x, run[1], speed * delta)
	if speed < 3.0:
		_sprite.play(&"idle")
	else:
		_sprite.play(&"walk")
		_sprite.speed_scale = speed / 44.0
	if position.x == run[1]:
		visible = false
		_run = (_run + 1) % runs.size()
		_wait = rests


func _start() -> void:
	var run: Array = runs[_run]
	position = Vector2(run[0], run[2])
	_sprite.flip_h = run[1] < run[0]
	speed = pace
	visible = true


func _may_start() -> bool:
	var world := get_tree().get_first_node_in_group(&"world")
	if world and (world.call("has_flag", &"riding") or world.call("has_flag", &"escorting")):
		return false
	var mbg := get_node_or_null("../../Mbg")
	if mbg and bool(mbg.get("is_about")):
		return false
	return not get_tree().get_nodes_in_group(GROUP).any(func(other: Node2D) -> bool: return other != self and other.visible)


## How much road is free in front of the front wheel.
func _gap(ahead: float) -> float:
	var free := INF
	for other: Node2D in get_tree().get_nodes_in_group(&"street"):
		if other == self or not other.visible or absf(other.global_position.y - global_position.y) > LANE:
			continue
		var along := (other.global_position.x - global_position.x) * ahead
		if along > 0.0:
			free = minf(free, along - half_length - 8.0)
	return free
