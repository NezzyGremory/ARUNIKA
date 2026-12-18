extends "res://scripts/world/world_manager.gd"
## Opens one area by itself to look at and walk in, without the opening or the tutorial.
## Set first_area on an inherited copy of game.tscn and run that scene. Not part of the game.

@export_range(0, 23) var hour: int = 10
## Session flags to set before the area opens, e.g. to_market.
@export var flags: PackedStringArray = []


func _ready() -> void:
	play_intro = false
	set_flag(&"station_arunika_done")
	for flag in flags:
		set_flag(StringName(flag))
	super()
	_time.call("set_time", hour, 0)
