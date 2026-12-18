extends RigidBody2D
## A scrap of rubbish with real physics: it falls, bounces and tumbles on the ground, and
## hops away when someone walks through it. It is on a layer of its own that only the
## ground answers, so nothing about Raka's walking changes.

const DEBRIS_LAYER := 16
const WORLD_LAYER := 1
const NUDGE_DISTANCE := 9.0
## Pixels per second a walker must have, so that standing still does not set it off.
const NUDGE_SPEED := 24.0

@export var slice_texture: Texture2D
@export var region: Rect2
@export var radius: float = 3.0

var _sprite: Sprite2D
var _last := {}


func _ready() -> void:
	collision_layer = DEBRIS_LAYER
	collision_mask = WORLD_LAYER
	mass = 0.1
	linear_damp = 1.2
	angular_damp = 2.0
	var physics := PhysicsMaterial.new()
	physics.bounce = 0.45
	physics.friction = 0.8
	physics_material_override = physics
	var shape := CollisionShape2D.new()
	var circle := CircleShape2D.new()
	circle.radius = radius
	shape.shape = circle
	add_child(shape)
	_sprite = Sprite2D.new()
	_sprite.texture = slice_texture
	_sprite.region_enabled = true
	_sprite.region_rect = region
	add_child(_sprite)


func _physics_process(delta: float) -> void:
	for walker in get_tree().get_nodes_in_group(&"litter_movers"):
		var mover := walker as Node2D
		var before: float = _last.get(mover, mover.global_position.x)
		_last[mover] = mover.global_position.x
		var speed := (mover.global_position.x - before) / maxf(delta, 0.0001)
		if absf(speed) > NUDGE_SPEED and absf(mover.global_position.x - global_position.x) < NUDGE_DISTANCE \
				and absf(mover.global_position.y - global_position.y) < 14.0:
			apply_central_impulse(Vector2(signf(speed) * 14.0, -22.0))
			apply_torque_impulse(signf(speed) * 40.0)
