class_name Player
extends CharacterBody2D
## Side-scrolling movement. Presentation listens to the signals below.

signal state_changed(state: State)
signal facing_changed(direction: int)

enum State { IDLE, WALK, RUN, JUMP, FALL }

# Speeds match the stride of the walk and run animations.
@export var walk_speed: float = 45.0
@export var run_speed: float = 100.0
@export var jump_velocity: float = -240.0
@export var gravity: float = 700.0
## How fast he reaches his speed and loses it, in pixels per second each second. 0 is at once.
@export var acceleration: float = 0.0

var state: State = State.IDLE
var facing: int = 1

@onready var _camera: Camera2D = $Camera2D


func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity.y += gravity * delta
	elif Input.is_action_just_pressed("jump"):
		velocity.y = jump_velocity

	var direction := Input.get_axis("move_left", "move_right")
	var speed := run_speed if Input.is_action_pressed("run") else walk_speed
	if acceleration > 0.0:
		velocity.x = move_toward(velocity.x, direction * speed, acceleration * delta)
	else:
		velocity.x = direction * speed

	move_and_slide()
	_update_facing(direction)
	_update_state()


func set_camera_limits(bounds: Rect2) -> void:
	_camera.limit_left = int(bounds.position.x)
	_camera.limit_top = int(bounds.position.y)
	_camera.limit_right = int(bounds.end.x)
	_camera.limit_bottom = int(bounds.end.y)


func _update_facing(direction: float) -> void:
	if is_zero_approx(direction) or signi(int(signf(direction))) == facing:
		return
	facing = int(signf(direction))
	facing_changed.emit(facing)


func _update_state() -> void:
	var next: State
	if not is_on_floor():
		next = State.JUMP if velocity.y < 0.0 else State.FALL
	elif is_zero_approx(velocity.x):
		next = State.IDLE
	else:
		next = State.RUN if Input.is_action_pressed("run") else State.WALK
	if next != state:
		state = next
		state_changed.emit(state)
