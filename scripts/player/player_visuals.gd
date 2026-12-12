extends AnimatedSprite2D
## Turns the player's state, facing and interactions into sprite animation.

const ANIMATIONS: Dictionary = {
	Player.State.IDLE: &"idle",
	Player.State.WALK: &"walk",
	Player.State.RUN: &"run",
	Player.State.JUMP: &"jump",
	Player.State.FALL: &"fall",
}

## Seconds of standing about before he gets his phone out.
const FIDGET_AFTER := 6.0

var _state: Player.State = Player.State.IDLE
var _waited: float = 0.0
var _restless := false


func _ready() -> void:
	play(ANIMATIONS[_state])
	animation_finished.connect(_on_animation_finished)
	animation_looped.connect(_on_animation_looped)


func _process(delta: float) -> void:
	# Only while he is free to move: not during the opening or with his bag open.
	if animation != &"idle" or not (get_parent() as Node).is_physics_processing():
		_waited = 0.0
		_restless = false
		return
	_waited += delta
	_restless = _waited >= FIDGET_AFTER


## Takes over only where idle wraps round, so no frame is ever cut off half way.
func _on_animation_looped() -> void:
	if _restless and animation == &"idle" and sprite_frames.has_animation(&"fidget"):
		_restless = false
		_waited = 0.0
		play(&"fidget")


func _on_animation_finished() -> void:
	if animation == &"fidget":
		play(&"idle")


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
