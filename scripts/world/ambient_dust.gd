extends CPUParticles2D
## Motes of dust drifting in the air, visible where the light catches them. Follows the
## camera so they are always on screen. The environment director sets visibility and colour
## through the "dust" group. Keep the amount low: 12–20 particles for the whole screen.

const NEAR := 300.0

@export var follow_camera := true


func _ready() -> void:
	add_to_group(&"dust")
	emitting = true
	one_shot = false
	explosiveness = 0.0
	amount = 16
	lifetime = 8.0
	emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	emission_rect_extents = Vector2(240, 130)
	direction = Vector2(-0.3, -0.1)
	spread = 180.0
	gravity = Vector2(0, 1.5)
	initial_velocity_min = 2.0
	initial_velocity_max = 5.0
	angular_velocity_min = -15.0
	angular_velocity_max = 15.0
	scale_amount_min = 0.8
	scale_amount_max = 1.5
	color = Color(1, 0.96, 0.88, 0.45)
	var img := Image.create(2, 2, false, Image.FORMAT_RGBA8)
	img.fill(Color.WHITE)
	texture = ImageTexture.create_from_image(img)


func _process(_delta: float) -> void:
	if not follow_camera:
		return
	var camera := get_viewport().get_camera_2d()
	if camera:
		global_position = camera.get_screen_center_position()
