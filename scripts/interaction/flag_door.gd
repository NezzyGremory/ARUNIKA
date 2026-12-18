extends "res://scripts/interaction/door_point.gd"
## A door that opens only once the world has a flag; until then it just says why not.

@export var required_flag: StringName = &""


func _ready() -> void:
	opened.connect(func(_visitor: Node2D) -> void:
		if _open():
			exit_reached.emit(self))


func get_lines() -> PackedStringArray:
	return PackedStringArray() if _open() else PackedStringArray([message])


func _open() -> bool:
	var world := get_tree().get_first_node_in_group(&"world")
	return world != null and (required_flag == &"" or bool(world.call("has_flag", required_flag)))
