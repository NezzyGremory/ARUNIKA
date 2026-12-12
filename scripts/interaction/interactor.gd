class_name Interactor
extends Area2D
## Picks the nearest Interactable in range and opens or closes its message.

## `target` is null when nothing is in range.
signal target_changed(target: Interactable)
signal message_opened(text: String)
signal message_closed

var target: Interactable
var _target_id: int = 0
var _reading_id: int = 0
var _lines: PackedStringArray = []
var _line: int = 0
var _speaker: String = ""


func _physics_process(_delta: float) -> void:
	var in_range := get_overlapping_areas()
	_update_target(_nearest(in_range))

	if _reading_id != 0:
		var still_near := in_range.any(
			func(area: Area2D) -> bool: return area.get_instance_id() == _reading_id
		)
		if not still_near or Input.is_action_just_pressed("cancel"):
			_close()
		elif Input.is_action_just_pressed("interact"):
			_line += 1
			if _line < _lines.size():
				message_opened.emit(_lines[_line])
			else:
				_close()
	elif target != null and Input.is_action_just_pressed("interact"):
		_reading_id = _target_id
		_lines = target.get_lines()
		_line = 0
		_speaker = target.speaker_name
		message_opened.emit(_lines[0])


func is_reading() -> bool:
	return _reading_id != 0


## Who is talking in the open message; empty for objects.
func speaker() -> String:
	return _speaker


## The interactable whose message is open, or null.
func reading() -> Interactable:
	return instance_from_id(_reading_id) as Interactable if _reading_id != 0 else null


func _close() -> void:
	_reading_id = 0
	message_closed.emit()


func _nearest(areas: Array[Area2D]) -> Interactable:
	var best: Interactable = null
	var best_distance := INF
	for area in areas:
		var candidate := area as Interactable
		if candidate == null or candidate.is_queued_for_deletion():
			continue
		var distance := global_position.distance_squared_to(candidate.global_position)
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
