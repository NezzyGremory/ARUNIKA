class_name ExitPoint
extends Area2D
## Walking into this leaves for another area.

signal exit_reached(exit: ExitPoint)

@export_file("*.tscn") var target_scene: String
@export var target_spawn: StringName = &"Start"
## Remembered in the session when the player leaves this way.
@export var done_flag: StringName


func _ready() -> void:
	body_entered.connect(func(body: Node2D) -> void:
		if body is Player:
			exit_reached.emit(self))
