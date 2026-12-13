extends Interactable
## A door used with the interact key. The world manager listens for exit_reached, the same
## signal a walk-in ExitPoint sends. With no target it is locked and just shows its message.

signal exit_reached(exit: Area2D)

@export_file("*.tscn") var target_scene: String
@export var target_spawn: StringName = &"Start"
## Remembered in the session when the player leaves this way.
@export var done_flag: StringName


func _ready() -> void:
	opened.connect(func(_visitor: Node2D) -> void:
		if target_scene:
			exit_reached.emit(self))


func get_lines() -> PackedStringArray:
	return PackedStringArray() if target_scene else super()
