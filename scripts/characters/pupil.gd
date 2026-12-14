extends "res://scripts/characters/actor.gd"
## A child with something to do. Follows a written plan, one step after another, and never
## picks a place by chance: those who come to school walk in from outside the picture, wait
## their turn at the door and go in through it.

enum State { IDLE, WAITING, SOCIALIZING, PLAYING, WALKING_TO_DESTINATION, GREETING, ENTERING_SCHOOL, INSIDE }

const GROUP := &"street"
## A child keeps this far from whoever is ahead in the same lane.
const ROOM := 20.0
const LANE := 6.0
const CLIMB := 20.0
const HURRY_PACE := 70.0
## At the bell nobody waits longer than this for somebody ahead.
const PATIENCE := 5.0

## Each step: [State, Vector2 where, seconds there, animation there, faces left, runs there]
@export var plan: Array = []
## Starts the plan again at the end. Otherwise the child goes in to class.
@export var again: bool = false
@export var pace: float = 26.0
## Seconds before setting out, for those who come from outside.
@export var sets_out: float = 0.0
## Seconds after going in before the next child like this one comes along. 0 for never.
@export var comes_back: float = 0.0
## Crosses the road at the zebra: waits until it is clear.
@export var crosses: bool = false
@export var gate: NodePath = ^"../../Gate"

var state: State = State.IDLE
var _index := -1
var _home := Vector2.ZERO
var _waited := 0.0
var _tempo := 1.0
var _blocked := 0.0
var _hurrying := false
var _climbing := false

@onready var _gate: Node = get_node_or_null(gate)


func _ready() -> void:
	super()
	add_to_group(GROUP)
	_home = position
	_waited = sets_out
	# No two children move in step.
	_tempo = _random.randf_range(0.86, 1.16)
	_layer()
	if sets_out <= 0.0:
		_next()
	else:
		act(&"walk")


## Off to class at the bell, running, from wherever the child is.
func hurry_in() -> void:
	if state == State.INSIDE or not _out():
		stay_inside()
		return
	_hurrying = true
	again = false
	if state != State.ENTERING_SCHOOL:
		_enter()


func stay_inside() -> void:
	_release()
	comes_back = 0.0
	plan = []
	state = State.INSIDE
	visible = false


func is_going() -> bool:
	return state == State.WALKING_TO_DESTINATION or state == State.ENTERING_SCHOOL


## Where the child is bound for, or where it stands.
func destination() -> Vector2:
	if state == State.ENTERING_SCHOOL and _gate:
		return _gate.call("doorway", self)
	if _index >= 0 and _index < plan.size():
		return plan[_index][1]
	return position


func _physics_process(delta: float) -> void:
	if state == State.INSIDE:
		_come_again(delta)
		return
	var camera := get_viewport().get_camera_2d()
	var seen := camera == null or absf(global_position.x - camera.get_screen_center_position().x) < ACTIVE_DISTANCE
	_sprite.speed_scale = _tempo * (1.6 if _hurrying else 1.0) if seen else 0.0
	if _index < 0 and not _hurrying:
		_waited -= delta
		if _waited <= 0.0 and _way_out_is_free() and (not crosses or _gate == null or _gate.call("road_is_clear")):
			_next()
		return
	if is_going():
		_go(delta)
		_layer()
		return
	if plan.is_empty():
		return
	if seen:
		_greet()
	_left -= delta
	if _left <= 0.0:
		_next()


func _next() -> void:
	_index += 1
	if _index >= plan.size():
		if not again:
			_enter()
			return
		_index = 0
	if plan.is_empty():
		return
	if position.distance_to(plan[_index][1]) > 0.5:
		state = State.WALKING_TO_DESTINATION
	else:
		_arrive()


func _arrive() -> void:
	var step: Array = plan[_index]
	state = step[0]
	_left = step[2]
	if _left <= 0.0:
		# Only a place on the way.
		_next()
		return
	_sprite.flip_h = step[4]
	act(step[3])


func _enter() -> void:
	state = State.ENTERING_SCHOOL
	_climbing = false


func _go(delta: float) -> void:
	var goal := destination()
	if state == State.ENTERING_SCHOOL:
		if _gate == null:
			stay_inside()
			return
		if not _climbing:
			# Up to the gate first, and through it one at a time.
			goal.y = _gate.call("lane", self, _hurrying)
			if absf(position.x - goal.x) <= float(_gate.call("wait_at", _hurrying)) and not _gate.call("claim", self):
				act(&"idle")
				return
			if position.distance_to(goal) < 1.0:
				_climbing = true
		if _climbing:
			_climb(goal.x, delta)
			return
	var way := goal - position
	if _in_the_way(way):
		_blocked += delta
		if not _hurrying or _blocked < PATIENCE:
			act(&"idle")
			return
	else:
		_blocked = 0.0
	var runs: bool = _hurrying or (state == State.WALKING_TO_DESTINATION and plan[_index].size() > 5 and plan[_index][5])
	var speed := HURRY_PACE if runs else pace
	if absf(way.x) > absf(way.y) * 0.5:
		_sprite.flip_h = way.x < 0.0
		act(&"run" if runs else &"walk")
	else:
		act(&"masuk" if way.y < 0.0 else &"walk")
	if _sprite.speed_scale > 0.0 and not runs:
		_sprite.speed_scale = pace / 26.0
	position = position.move_toward(goal, speed * delta)
	if state == State.WALKING_TO_DESTINATION and position == goal:
		_arrive()


## Up the step and into the corridor, growing dim as it takes the child in.
func _climb(x: float, delta: float) -> void:
	var inside: float = _gate.call("threshold")
	act(&"masuk")
	position = position.move_toward(Vector2(x, inside), CLIMB * (2.0 if _hurrying else 1.0) * delta)
	var dark := clampf((inside + 7.0 - position.y) / 7.0, 0.0, 1.0)
	modulate = Color(1.0 - dark * 0.5, 1.0 - dark * 0.55, 1.0 - dark * 0.45, 1.0 - clampf((dark - 0.6) / 0.4, 0.0, 1.0))
	if position.y == inside:
		_release()
		state = State.INSIDE
		visible = false
		_waited = comes_back


func _come_again(delta: float) -> void:
	if comes_back <= 0.0:
		return
	_waited -= delta
	if _waited > 0.0:
		return
	position = _home
	modulate = Color.WHITE
	visible = true
	state = State.IDLE
	_index = -1
	_waited = 0.0


func _release() -> void:
	if _gate:
		_gate.call("release", self)


func _out() -> bool:
	return visible and (_index >= 0 or _hurrying)


## Somebody just ahead in the same lane: another child, or a bicycle.
func _in_the_way(way: Vector2) -> bool:
	var ahead := way.normalized()
	var side := ahead.orthogonal()
	for other: Node2D in get_tree().get_nodes_in_group(GROUP):
		if other == self or not other.visible:
			continue
		var gap := other.global_position - global_position
		var room: float = ROOM + (float(other.get("half_length")) if &"half_length" in other else 0.0)
		var along := gap.dot(ahead)
		if absf(gap.dot(side)) < LANE and along > 0.0 and along < room:
			return true
	return false


## Children come from the same corner one after another, never two at once.
func _way_out_is_free() -> bool:
	return not get_parent().get_children().any(func(other: Node) -> bool:
		return other != self and other is Node2D and (other as Node2D).visible and other.has_method("is_going") \
				and other.call("is_going") and (other as Node2D).position.distance_to(position) < ROOM * 1.5)


func _layer() -> void:
	z_as_relative = false
	z_index = -1 if position.y < 197.0 else (1 if position.y < 215.0 else 3)
