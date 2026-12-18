extends Interactable
## Raka's computer. Once lunch is over he sits down to it and does his data analysis, start to
## finish, on a screen of its own; before that it is only a desk.

signal used

const READY := &"lunch_done"
const DONE := &"pc_done"
const AFTER := "res://resources/dialogue/pulang/kamar_selesai.tres"
const BEFORE := "res://resources/dialogue/pulang/kamar.tres"
const SCREEN := preload("res://scripts/ui/pc_ui.gd")
## When he is through, the afternoon has come.
const EVENING_HOUR := 16

var running := false


func _ready() -> void:
	opened.connect(_use)


func _available() -> bool:
	var world := get_tree().get_first_node_in_group(&"world")
	return world != null and world.call("has_flag", READY) and not world.call("has_flag", DONE)


func get_lines() -> PackedStringArray:
	return PackedStringArray() if _available() else super()


func _use(_visitor: Node2D) -> void:
	var world := get_tree().get_first_node_in_group(&"world")
	if world == null or running or not _available() or bool(world.get("is_transitioning")):
		return
	running = true
	world.call("hold", true)
	var dialogue := get_node("../../Dialogue")
	await dialogue.call("play", load(BEFORE))
	var screen := SCREEN.new() as CanvasLayer
	world.add_child(screen)
	await screen.finished
	screen.queue_free()
	await dialogue.call("play", load(AFTER))
	await world.call("blink", func() -> void:
		world.get_node("WorldTime").call("set_time", EVENING_HOUR, 5)
		world.call("set_flag", DONE)
		world.call("notice", "Jam empat sore."), 0.0)
	world.call("hold", false)
	running = false
	used.emit()
