extends AnimatedSprite2D
## Turns the player's state, facing and interactions into sprite animation.

const ANIMATIONS: Dictionary = {
	Player.State.IDLE: &"idle",
	Player.State.WALK: &"walk",
	Player.State.RUN: &"run",
	Player.State.JUMP: &"jump",
	Player.State.FALL: &"fall",
}

var _state: Player.State = Player.State.IDLE


func _ready() -> void:
	play(ANIMATIONS[_state])


func _on_player_state_changed(state: Player.State) -> void:
	_state = state
	play(ANIMATIONS[state])


func _on_player_facing_changed(direction: int) -> void:
	flip_h = direction < 0


func _on_message_opened(_text: String) -> void:
	if _state == Player.State.IDLE:
		play(&"interact")


func _on_message_closed() -> void:
	play(ANIMATIONS[_state])
