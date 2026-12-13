class_name Interactor
extends Area2D
## Picks the nearest Interactable in range and opens or closes its message. During a
## conversation the player is held in place; beside a sign they may simply walk off.

## `target` is null when nothing is in range.
signal target_changed(target: Interactable)
signal message_opened(text: String)
signal message_closed

## A neighbour must be this much nearer to take over the prompt, so it never flickers.
const STICKY := 4.0
## Seconds after a conversation during which a stray press does not start the same one again.
const PAUSE_AFTER_TALK := 0.3
## A person counts as this much nearer than they are, so the thing behind them does not
## answer in their place.
const PEOPLE_FIRST := 10.0

var target: Interactable
var _target_id: int = 0
var _reading_id: int = 0
var _lines: PackedStringArray = []
var _line: int = 0
var _speaker: String = ""
var _pause: float = 0.0
var _last_talk_id: int = 0
var _holding := false
var _settling: float = 0.0

@onready var _player: Player = get_parent() as Player


func _physics_process(delta: float) -> void:
	_pause = maxf(0.0, _pause - delta)
	_settling = maxf(0.0, _settling - delta)
	var in_range := get_overlapping_areas()
	_update_target(_nearest(in_range))

	if _reading_id != 0:
		var still_near := in_range.any(
			func(area: Area2D) -> bool: return area.get_instance_id() == _reading_id
		)
		if not still_near or Input.is_action_just_pressed("cancel"):
			_close()
		elif Input.is_action_just_pressed("interact") \
				or (_holding and Input.is_action_just_pressed("dialogue_advance")):
			_line += 1
			if _line < _lines.size():
				_say()
			else:
				reading().remember()
				_close()
	elif target != null and not _just_arrived_at(target) and (_pause <= 0.0 or _target_id != _last_talk_id) \
			and Input.is_action_just_pressed("interact"):
		_open(target)


func _open(point: Interactable) -> void:
	if point.is_conversation() and _player:
		# Nobody starts a chat in mid-air.
		if not _player.is_on_floor():
			return
		_hold()
	_lines = point.get_lines()
	if not _lines.is_empty():
		_reading_id = point.get_instance_id()
		_line = 0
	point.opened.emit(_player)
	if is_reading():
		_say()


## Shows the current line under the name of whoever says it.
func _say() -> void:
	var line := _lines[_line]
	_speaker = reading().speaker_name
	if line.begins_with(Interactable.RAKA):
		_speaker = ""
		line = line.trim_prefix(Interactable.RAKA)
	message_opened.emit(line)


## Keeps doors shut for a moment, so presses left over from one do not open the next.
func settle(seconds: float) -> void:
	_settling = seconds


func _just_arrived_at(point: Interactable) -> bool:
	return _settling > 0.0 and point.has_signal(&"exit_reached")


func is_reading() -> bool:
	return _reading_id != 0


## Which line of the open message is showing, counted from 0.
func line_index() -> int:
	return _line


## Replaces whatever was still to be said after the current line.
func continue_with(lines: PackedStringArray) -> void:
	_lines = _lines.slice(0, _line + 1)
	_lines.append_array(lines)


## Who says the line now showing; empty for Raka himself and for objects.
func speaker() -> String:
	return _speaker


## The interactable whose message is open, or null.
func reading() -> Interactable:
	return instance_from_id(_reading_id) as Interactable if _reading_id != 0 else null


func _close() -> void:
	var point := reading()
	if _holding:
		_holding = false
		_last_talk_id = _reading_id
		_pause = PAUSE_AFTER_TALK
		_player.set_physics_process(true)
	_reading_id = 0
	if point:
		point.closed.emit()
	message_closed.emit()


func _hold() -> void:
	_holding = true
	_player.velocity = Vector2.ZERO
	_player.set_physics_process(false)
	if _player.state != Player.State.IDLE:
		_player.state = Player.State.IDLE
		_player.state_changed.emit(_player.state)


func _nearest(areas: Array[Area2D]) -> Interactable:
	var best: Interactable = null
	var best_distance := INF
	for area in areas:
		var candidate := area as Interactable
		if candidate == null or not candidate.enabled or candidate.is_queued_for_deletion():
			continue
		var distance := global_position.distance_to(candidate.global_position)
		if candidate.get_instance_id() == _target_id:
			distance -= STICKY
		if candidate.is_conversation():
			distance -= PEOPLE_FIRST
		if distance < best_distance:
			best = candidate
			best_distance = distance
	return best


# Compared by id because the previous target may already be freed.
func _update_target(next: Interactable) -> void:
	var next_id: int = next.get_instance_id() if next != null else 0
	target = next
	if next_id == _target_id:
		return
	_target_id = next_id
	target_changed.emit(next)
