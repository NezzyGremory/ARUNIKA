extends "res://scripts/world/world_manager.gd"
## Starts in the village with the developer panel open. Not part of the game.


func _ready() -> void:
	play_intro = false
	set_flag(&"station_arunika_done")
	super()
	(get_node("VisualDebug") as CanvasLayer).visible = true
	_time.call("set_time", 10, 0)
