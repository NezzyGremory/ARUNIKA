extends Node2D
## Each child is a patch of leaf shade. Raka and the people dim while standing in one,
## and the patches stir a little as the branches move. Presentation only.

const HALF_WIDTH := 46.0
const SHADED := Color(0.7, 0.76, 0.9)

var _time: float = 0.0
var _rest: Array[float] = []
var _walkers: Array[Node2D] = []


func _ready() -> void:
	for patch: Node2D in get_children():
		_rest.append(patch.position.x)
	var player := get_tree().root.find_child("Player", true, false) as Node2D
	if player:
		_walkers.append(player)
	var people := get_node_or_null("../../NPCs")
	if people:
		for person: Node2D in people.get_children():
			_walkers.append(person)


func _process(delta: float) -> void:
	_time += delta
	for i in get_child_count():
		(get_child(i) as Node2D).position.x = _rest[i] + roundf(sin(_time * 0.9 + i * 1.7) * 1.5)
	for walker in _walkers:
		if not is_instance_valid(walker):
			continue
		var target := Color.WHITE
		for rest in _rest:
			if absf(walker.global_position.x - rest) < HALF_WIDTH:
				target = SHADED
		walker.modulate = walker.modulate.lerp(target, minf(1.0, delta * 10.0))


## The player outlives the area, so give the colour back on the way out.
func _exit_tree() -> void:
	for walker in _walkers:
		if is_instance_valid(walker):
			walker.modulate = Color.WHITE
