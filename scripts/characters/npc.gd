extends Node2D
## A background person. Stands or sits in one place; has no physics, so it never blocks
## Raka. Talking is done by an optional Interactable child named Talk.

## Anything further than this from the camera centre is paused.
const ACTIVE_DISTANCE := 280.0

@export_enum("standing", "sitting", "vendor", "officer") var kind: String = "standing"
## Turned to the left, towards whoever they are talking to.
@export var face_left: bool = false
## What a person is busy with, shown by their "act" animation. Empty means nothing.
@export var activity: StringName = &""

@onready var _sprite: AnimatedSprite2D = get_node_or_null("Sprite")


func _ready() -> void:
	if _sprite:
		var animation := &"act" if activity != &"" else &"sit" if kind == "sitting" else &"idle"
		_sprite.flip_h = face_left
		_sprite.play(animation)
		# So a crowd does not breathe in unison.
		_sprite.frame = int(position.x) % _sprite.sprite_frames.get_frame_count(animation)


func _physics_process(_delta: float) -> void:
	var camera := get_viewport().get_camera_2d()
	if _sprite:
		var active := camera == null \
				or absf(global_position.x - camera.get_screen_center_position().x) < ACTIVE_DISTANCE
		_sprite.speed_scale = 1.0 if active else 0.0
