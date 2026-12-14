extends Node2D
## The school bell: once the morning's meals have gone by, it rings and every child runs in at
## the gate (pupil.gd). They stay in class until Raka has slept, and the doors are shut.

const FROM := 6
const UNTIL := 10
## Seconds of quiet after the truck has gone before the bell.
const AFTER := 4.0
const BELL := preload("res://assets/audio/desa_pendek/bell.wav")

var _waited := 0.0
var _checked := false

@onready var _gate: Node = get_node("../Gate")


func _process(delta: float) -> void:
	var world := get_tree().get_first_node_in_group(&"world")
	if world == null:
		return
	var hour := int(world.get_node("WorldTime").call("hour"))
	if not _checked:
		_checked = true
		if hour < FROM or hour >= UNTIL or world.call("has_flag", &"bell_rung"):
			for pupil: Node2D in _pupils():
				pupil.call("stay_inside")
			_gate.call("open", false)
			return
	if world.call("has_flag", &"bell_rung"):
		if _gate and hour < UNTIL and _pupils().all(func(pupil: Node2D) -> bool: return not pupil.visible):
			_gate.call("open", false)
		return
	if world.call("has_flag", &"riding") or not world.call("has_flag", &"mbg_done"):
		return
	var truck := get_node_or_null("../Mbg/Truck") as CanvasItem
	if truck and truck.visible:
		return
	_waited += delta
	if _waited >= AFTER:
		_ring(world)


func _pupils() -> Array[Node2D]:
	var found: Array[Node2D] = []
	for group: String in ["../NPCs", "../Walkers"]:
		for who: Node2D in get_node(group).get_children():
			if who.name.begins_with("Murid"):
				found.append(who)
	return found


func _ring(world: Node) -> void:
	world.call("set_flag", &"bell_rung")
	var bell := AudioStreamPlayer.new()
	bell.stream = BELL
	bell.bus = &"SFX"
	bell.volume_db = -8.0
	add_child(bell)
	bell.play()
	world.call("notice", "Bel masuk berbunyi.")
	var chatter := get_node_or_null("../Chatter")
	if chatter:
		chatter.call("remark", self, "KRIIING!! Masuk, masuk!")
	for pupil in _pupils():
		pupil.call("hurry_in")
