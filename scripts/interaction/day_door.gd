extends "res://scripts/interaction/door_point.gd"
## A way that is only walked by daylight; after dark it just says why not.


func _ready() -> void:
	opened.connect(func(_visitor: Node2D) -> void:
		if _day():
			exit_reached.emit(self))


func get_lines() -> PackedStringArray:
	return PackedStringArray() if _day() else PackedStringArray([message])


func _day() -> bool:
	var world := get_tree().get_first_node_in_group(&"world")
	if world == null:
		return false
	# With nothing left to do, no way is shut for the night.
	if world.call("has_flag", &"jelajah"):
		return true
	var hour := int(world.get_node("WorldTime").call("hour"))
	return hour >= 6 and hour < 18
