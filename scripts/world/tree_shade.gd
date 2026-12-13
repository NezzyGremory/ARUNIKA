extends Node2D
## Each child marks a patch of leaf shade. Raka and the people dim while standing in one.
## Presentation only.

const HALF_WIDTH := 46.0
const SHADED := Color(0.7, 0.76, 0.9)

var _rest: Array[float] = []
var _walkers: Array[Node2D] = []
## Leaf shade is only as deep as the sunlight is strong.
var _shaded := SHADED


func _ready() -> void:
	add_to_group(&"sun_shadow")
	for patch: Node2D in get_children():
		_rest.append(patch.position.x)
	var player := get_tree().get_first_node_in_group(&"player") as Node2D
	if player:
		_walkers.append(player)
	var people := get_node_or_null("../../NPCs")
	if people:
		for person: Node2D in people.get_children():
			_walkers.append(person)


func _process(delta: float) -> void:
	for walker in _walkers:
		if not is_instance_valid(walker):
			continue
		var target := Color.WHITE
		for rest in _rest:
			if absf(walker.global_position.x - rest) < HALF_WIDTH:
				target = _shaded
		walker.modulate = walker.modulate.lerp(target, minf(1.0, delta * 10.0))


func set_sun(_slant: float, strength: float) -> void:
	_shaded = Color.WHITE.lerp(SHADED, strength)


## The player outlives the area, so give the colour back on the way out.
func _exit_tree() -> void:
	for walker in _walkers:
		if is_instance_valid(walker):
			walker.modulate = Color.WHITE
