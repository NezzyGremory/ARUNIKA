extends Node2D
## Connects the current room and the interaction UI to the player.

@onready var _room: Room = $Room
@onready var _player: Player = $Player


func _ready() -> void:
	_player.set_camera_limits(_room.bounds)
	var interactor := _player.get_node("InteractionArea") as Interactor
	var ui := $InteractionUI
	interactor.target_changed.connect(ui.set_target)
	interactor.message_opened.connect(func(text: String) -> void:
		ui.show_message(interactor.speaker(), text))
	interactor.message_closed.connect(ui.hide_message)
