extends Interactable
## The bicycle by the door. On a school morning it takes Raka and his sister to school.

signal used

const FROM := 6
const UNTIL := 10
const LEAVE := 7

@export var ride: NodePath
## The bicycle leaning there, hidden once it is ridden.
@export var bicycle: NodePath


func _ready() -> void:
	opened.connect(_leave)


func _process(_delta: float) -> void:
	var world := get_tree().get_first_node_in_group(&"world")
	if world == null:
		return
	var hour := int(world.get_node("WorldTime").call("hour"))
	enabled = hour >= FROM and hour < UNTIL and not world.call("has_flag", &"took_sister") \
			and not world.call("has_flag", &"riding")
	(get_node(bicycle) as CanvasItem).visible = not world.call("has_flag", &"riding") and not world.call("has_flag", &"riding_home") and not world.call("has_flag", &"bike_at_school")


func _leave(_visitor: Node2D) -> void:
	var world := get_tree().get_first_node_in_group(&"world")
	if world == null or bool(world.get("is_transitioning")):
		return
	world.call("blink", func() -> void:
		var clock := world.get_node("WorldTime")
		if int(clock.call("hour")) < LEAVE:
			clock.call("set_time", LEAVE, 0)
		world.call("set_flag", &"riding")
		world.call("notice", "Jam tujuh. Berangkat!")
		get_node(ride).call("start")
		used.emit())
