extends "res://scripts/world/world_manager.gd"
## Opens straight into the wandering that follows the ending. Not part of the game.


func _ready() -> void:
	play_intro = false
	super()
	start_free_roam.call_deferred()
