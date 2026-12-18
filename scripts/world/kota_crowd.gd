extends Node
## Whether the city's people are solid. Switched off, Raka walks past them like everywhere
## else. Switched on, he bumps into them and can hop over them with a jump, and somebody who
## walks into him turns round and goes the other way.

## How close the middles of two people can come.
const GAP := 19.0
## With his feet this far off the ground he is going over, not into.
const HOP := 14.0
const FLOOR := 192.0

@export var solid := false

## person -> the side of them Raka is on, -1 or 1
var _side: Dictionary = {}


func _ready() -> void:
	# After Raka has taken his own step.
	process_physics_priority = 100


func _physics_process(_delta: float) -> void:
	if not solid:
		return
	var player := get_tree().get_first_node_in_group(&"player") as Player
	if player == null:
		return
	var free := player.is_physics_processing() and player.can_process()
	var leads: Array[Node2D] = [player]
	var fillya := get_node_or_null("../Cerita/Fillya") as Node2D
	if fillya:
		leads.append(fillya)
	var walkers: Array = get_node("../Walkers").get_children()
	for walker: Node2D in walkers:
		if walker.visible and walker.call("is_walking"):
			_turn_back(walker, leads)
	if not free:
		_side.clear()
		return
	var people: Array = walkers + get_node("../Warga").get_children()
	var events := get_node("../Kejadian") as Node2D
	if events.visible:
		people.append(events.get_node("PemberiMakan"))
		people.append(events.get_node("Penolong"))
	var high := player.position.y < FLOOR - HOP
	for person: Node2D in people:
		if not person.visible or person.position.y < FLOOR - HOP:
			continue
		var gap := player.position.x - person.position.x
		if high or not player.is_on_floor():
			if absf(gap) < GAP + 16.0:
				_side[person] = float(player.facing)
			continue
		if absf(gap) >= GAP:
			if gap != 0.0:
				_side[person] = signf(gap)
			continue
		var side: float = _side.get(person, -float(player.facing))
		player.position.x = person.position.x + side * GAP


func _turn_back(walker: Node2D, leads: Array[Node2D]) -> void:
	var stops: Array = walker.get("stops")
	if stops.size() != 2:
		return
	var next: int = walker.get("_next")
	var way := signf(float(stops[next][0]) - walker.position.x)
	for lead in leads:
		var ahead := (lead.global_position.x - walker.global_position.x) * way
		if ahead > 0.0 and ahead < GAP + 6.0:
			walker.set("_next", 1 - next)
			(walker.get_node("Sprite") as AnimatedSprite2D).flip_h = way > 0.0
			return
