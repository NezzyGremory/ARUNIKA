extends "res://scripts/characters/npc.gd"
## Somebody who talks to themselves while Raka is near enough to overhear, in the area's
## Chatter bubble, and then keeps quiet for a while.

const HEARING := 130.0
const QUIET := 9.0

## Said one after the other.
@export var mutters: PackedStringArray = []

var _until := 0.0


func _process(delta: float) -> void:
	_until -= delta
	var chatter := get_node_or_null("../../Chatter")
	var raka := get_tree().get_first_node_in_group(&"player") as Node2D
	if chatter == null or raka == null or _until > 0.0 or chatter.call("is_talking"):
		return
	if absf(raka.global_position.x - global_position.x) > HEARING:
		return
	chatter.call("talk", [self], Array(mutters))
	_until = mutters.size() * 3.0 + QUIET
