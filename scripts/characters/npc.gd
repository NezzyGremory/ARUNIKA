extends Node2D
## A background person. Stands, sits or paces; has no physics, so it never blocks Raka.
## Talking is done by an optional Interactable child named Talk.

## Anything further than this from the camera centre is paused.
const ACTIVE_DISTANCE := 280.0

@export_enum("standing", "sitting", "walking", "vendor", "officer") var kind: String = "standing"
## Total width of the stretch a walking person paces, centred on where they start.
@export var walk_range: float = 0.0
@export var walk_speed: float = 18.0

var _origin_x: float
var _direction: float = 1.0

@onready var _sprite: AnimatedSprite2D = get_node_or_null("Sprite")


func _ready() -> void:
	_origin_x = position.x
	if _sprite:
		var animation := &"sit" if kind == "sitting" else &"walk" if walk_range > 0.0 else &"idle"
		_sprite.play(animation)
		# So a crowd does not breathe in unison.
		_sprite.frame = int(position.x) % _sprite.sprite_frames.get_frame_count(animation)


func _physics_process(delta: float) -> void:
	var camera := get_viewport().get_camera_2d()
	var active := camera == null or absf(global_position.x - camera.get_screen_center_position().x) < ACTIVE_DISTANCE
	if _sprite:
		_sprite.speed_scale = 1.0 if active else 0.0
	if not active or walk_range <= 0.0:
		return
	position.x += _direction * walk_speed * delta
	if absf(position.x - _origin_x) >= walk_range / 2.0:
		_direction = -signf(position.x - _origin_x)
	if _sprite:
		_sprite.flip_h = _direction < 0.0
