extends "res://scripts/characters/npc.gd"
## Someone a scene can direct: sent somewhere, turned, given something to do. Left alone
## they are an ordinary npc.gd person. Holds no story of its own.

signal arrived

const WALK := 42.0
const RUN := 96.0
## As fast as someone goes who only has a walk.
const HURRY := 72.0

var _goal := NAN
var _pace := WALK
var _steps: AudioStreamPlayer2D


func _ready() -> void:
	super()
	_steps = get_node_or_null("Steps")
	if _steps and _sprite:
		_sprite.frame_changed.connect(_on_frame_changed)


## While directed they do nothing by themselves.
func direct(on: bool) -> void:
	set_physics_process(not on)


func is_moving() -> bool:
	return not is_nan(_goal)


## Walks or runs to x, then stands. Await `arrived`, or ask is_moving().
func go_to(x: float, running: bool = false) -> void:
	direct(true)
	_goal = x
	face(x)
	if running and _sprite.sprite_frames.has_animation(&"run"):
		_pace = RUN
		act(&"run")
	else:
		_pace = HURRY if running else WALK
		act(&"walk", _pace / WALK)


func face(x: float) -> void:
	if x != position.x:
		_sprite.flip_h = x < position.x


func act(animation: StringName, speed: float = 1.0) -> void:
	_sprite.speed_scale = speed
	if _sprite.animation != animation or not _sprite.is_playing():
		_sprite.play(animation)


## Moves the mouth while a line of theirs is being spelt out, for those who were drawn one.
func speak(on: bool) -> void:
	if not is_moving() and _sprite.sprite_frames.has_animation(&"talk"):
		act(&"talk" if on else &"idle")


func _process(delta: float) -> void:
	if not is_moving():
		return
	position.x = move_toward(position.x, _goal, _pace * delta)
	if position.x == _goal:
		_goal = NAN
		act(&"idle")
		arrived.emit()


func _on_frame_changed() -> void:
	# A foot lands at the start and in the middle of every stride.
	var half := int(_sprite.sprite_frames.get_frame_count(_sprite.animation) / 2.0)
	if visible and _sprite.animation in [&"walk", &"run", &"gandeng"] and _sprite.frame % half == 0:
		_steps.pitch_scale = _random.randf_range(0.95, 1.12)
		_steps.play()
