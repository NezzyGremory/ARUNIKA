extends Sprite2D
## Contact shadow. Hidden in the air, where there is no ground under the feet.

@onready var _player: Player = get_parent()


func _physics_process(_delta: float) -> void:
	visible = _player.is_on_floor()
