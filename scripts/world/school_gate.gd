extends Node2D
## The way into the school: lets the children through the open doors one at a time, and tells
## those across the road when they may cross. Stands at the middle of the gate.

## Children wait this far from the doors when somebody is in them.
const QUEUE := 46.0
const QUEUE_AT_BELL := 18.0
const KERB := 204.0

## Nobody goes in while this is set: the gate is taken by a scene.
var held := false
var _inside: Node2D

@onready var _doors: CanvasItem = get_node_or_null("Doors")


func doorway(child: Node2D) -> Vector2:
	# In at the side they came from.
	return position + Vector2(-9.0 if child.get("_home").x < position.x else 9.0, 0.0)


func threshold() -> float:
	return position.y - 6.0


## The lane a child keeps to on the way to the doors. At the bell they spread over three.
func lane(child: Node2D, hurrying: bool) -> float:
	return KERB + (float(hash(child.name) % 3) * 7.0 - 5.0 if hurrying else 0.0)


func wait_at(hurrying: bool) -> float:
	return QUEUE_AT_BELL if hurrying else QUEUE


func claim(child: Node2D) -> bool:
	if _inside == child:
		return true
	if held or _meals_are_carried() or (_inside != null and is_instance_valid(_inside)):
		return false
	_inside = child
	return true


func release(child: Node2D) -> void:
	if _inside == child:
		_inside = null


## No bicycle near the zebra and no truck about.
func road_is_clear() -> bool:
	var truck := get_node_or_null("../Mbg/Truck") as CanvasItem
	if truck and truck.visible:
		return false
	for bicycle: Node2D in get_tree().get_nodes_in_group(&"bicycle"):
		if bicycle.visible and absf(bicycle.global_position.x - position.x) < 190.0:
			return false
	return true


func open(yes: bool) -> void:
	if _doors:
		_doors.visible = yes


func _meals_are_carried() -> bool:
	var officer := get_node_or_null("../Mbg/Officer") as CanvasItem
	return officer != null and officer.visible
