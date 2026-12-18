extends "res://scripts/characters/npc.gd"
## Someone who goes round a fixed route of stops, for as long as the area exists. They are
## there from the start and are never removed: those who leave walk out past the edge of the
## area, wait, and come back. Nothing is random, so a route plays out the same every time.

## Raka is this near and ahead: a cyclist rings.
signal nearing

const RING_DISTANCE := 110.0
## Time between two rings, so one pass rings once.
const RING_AGAIN := 8.0

## In order, then again from the first:
## [x, seconds there, animation while there, faces left, what they say on arriving]
@export var stops: Array = []
## Pixels per second.
@export var pace: float = 24.0
## On a bicycle: passes straight through and rings at Raka.
@export var rides: bool = false
## Who they walk beside, if anyone.
@export var company: String = ""

var _next: int = 0
var _quiet: float = 0.0


func is_walking() -> bool:
	return _left <= 0.0 and not _talking


func _physics_process(delta: float) -> void:
	if stops.is_empty():
		return
	var camera := get_viewport().get_camera_2d()
	# The route goes on out of sight; only the drawing rests.
	var seen := camera == null \
			or absf(global_position.x - camera.get_screen_center_position().x) < ACTIVE_DISTANCE
	# Their feet keep time with how fast they go.
	var stride := clampf(pace / 24.0, 0.7, 1.5) if is_walking() and not rides else 1.0
	_sprite.speed_scale = stride if seen else 0.0
	if _talking:
		return
	if seen:
		_greet()
	if _left > 0.0:
		_left -= delta
		if _left <= 0.0:
			_next = (_next + 1) % stops.size()
			_carry_on()
		return
	var goal: float = stops[_next][0]
	if rides and seen:
		_mind_raka(delta, goal)
	if position.x == goal:
		_arrive(camera)


## The walking itself is done per drawn frame, which is what keeps it even; there is no
## physics in it. Whoever stops their physics stops this too.
func _process(delta: float) -> void:
	if stops.is_empty() or _talking or _left > 0.0 or not is_physics_processing():
		return
	position.x = move_toward(position.x, float(stops[_next][0]), pace * delta)


func _arrive(camera: Camera2D) -> void:
	var stop: Array = stops[_next]
	_left = maxf(stop[1], 0.01)
	_rest()
	if stop.size() > 4 and camera and absf(global_position.x - camera.get_screen_center_position().x) < 190.0:
		var chatter := get_node_or_null("../../Chatter")
		if chatter and not chatter.call("is_talking"):
			chatter.call("remark", self, stop[4])


func _rest() -> void:
	var stop: Array = stops[_next]
	_sprite.flip_h = stop[3]
	_sprite.play(stop[2])


func _mind_raka(delta: float, goal: float) -> void:
	_quiet -= delta
	var raka := get_tree().get_first_node_in_group(&"player") as Node2D
	if raka == null or _quiet > 0.0:
		return
	var ahead := (raka.global_position.x - global_position.x) * signf(goal - position.x)
	if ahead > 0.0 and ahead < RING_DISTANCE:
		_quiet = RING_AGAIN
		nearing.emit()


## On with it: to the next stop, or back to what they were doing there.
func _carry_on() -> void:
	if stops.is_empty():
		return
	if _left > 0.0:
		_rest()
		return
	_sprite.flip_h = float(stops[_next][0]) < position.x
	_sprite.play(&"walk")


func _on_talk_opened(visitor: Node2D) -> void:
	super(visitor)
	if _left <= 0.0:
		_sprite.play(&"idle")
