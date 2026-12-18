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
## How far the sprite and the camera have been moved so that both sit on whole pixels.
var _snapped := Vector2.ZERO
## Where his body was after each of the last two physics steps.
var _before := Vector2.INF
var _after := Vector2.INF


func _ready() -> void:
	play(ANIMATIONS[_state])
	animation_finished.connect(_on_animation_finished)
	animation_looped.connect(_on_animation_looped)


## Runs after the body's own step, being its child.
func _physics_process(_delta: float) -> void:
	var at := (get_parent() as Node2D).global_position
	_before = _after if _after.is_finite() else at
	_after = at


func _process(delta: float) -> void:
	_snap_to_pixels()
	# Only while he is free to move: not during the opening or with his bag open.
	if animation != &"idle" or not (get_parent() as Node).is_physics_processing():
		_waited = 0.0
		_restless = false
		return
	_waited += delta
	_restless = _waited >= FIDGET_AFTER


## The body moves in physics steps, and a frame holds sometimes one of them and sometimes two, so
## he is drawn part of the way between the last two. A body that something else has placed (a
## scene, a door) or that has jumped a long way is drawn exactly where it is.
## He also moves in fractions of a pixel, but a pixel drawing cannot: halfway between two pixels
## its shape shifts from frame to frame and he seems to stutter. The picture and the camera are
## moved together onto the pixel nearest to him, so he and the world keep the same grid while the
## body itself, and with it the controller, stays exactly as it was.
func _snap_to_pixels() -> void:
	var body := get_parent() as Node2D
	var camera := body.get_node_or_null("Camera2D") as Camera2D
	var shown := body.global_position
	if body.is_physics_processing() and shown == _after and _before.distance_squared_to(_after) < 64.0:
		shown = _before.lerp(_after, Engine.get_physics_interpolation_fraction())
	var now := shown.round() - body.global_position
	position += now - _snapped
	if camera:
		camera.position += now - _snapped
	_snapped = now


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
	var before := animation
	var progress := frame_progress
	var at := float(frame) / float(maxi(1, sprite_frames.get_frame_count(before)))
	_state = state
	play(ANIMATIONS[_state])
	# Walking into a run, or back, carries on from the same point of the stride instead of
	# starting over with the same foot.
	if before in [&"walk", &"run"] and animation in [&"walk", &"run"]:
		set_frame_and_progress(int(at * sprite_frames.get_frame_count(animation)) % sprite_frames.get_frame_count(animation), progress)


func _on_player_facing_changed(direction: int) -> void:
	flip_h = direction < 0


func _on_message_opened(_text: String) -> void:
	if _state == Player.State.IDLE:
		play(&"interact")


func _on_message_closed() -> void:
	play(ANIMATIONS[_state])
