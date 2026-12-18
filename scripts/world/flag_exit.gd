class_name FlagExit
extends ExitPoint
## A walk-in exit that stays shut until a story flag has been set, so a path can be there from
## the start and only lead on once the story has got that far.

@export var needs_flag: StringName


func _ready() -> void:
	super()
	monitoring = is_open()


func is_open() -> bool:
	if needs_flag == &"":
		return true
	var world := get_tree().get_first_node_in_group(&"world")
	return world != null and bool(world.call("has_flag", needs_flag))


func _physics_process(_delta: float) -> void:
	var open := is_open()
	if open != monitoring:
		monitoring = open
