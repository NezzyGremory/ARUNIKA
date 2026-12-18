extends CPUParticles2D
## Petals and pollen lifted off ripe rice by the evening wind: pale specks that tumble slowly
## across the picture, rising and falling a little as they go, and glitter where the sun catches
## them. Follows the camera so they are always about; give it the small pictures to scatter.

@export var follow_camera := true
## Where, relative to the middle of the screen, the air they rise from lies.
@export var centre: Vector2 = Vector2(0.0, 36.0)
@export var wind: float = 1.0


func _ready() -> void:
	one_shot = false
	explosiveness = 0.0
	emitting = true
	amount = 90
	lifetime = 11.0
	preprocess = 11.0
	emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	emission_rect_extents = Vector2(300.0, 70.0)
	direction = Vector2(-1.0, -0.12)
	spread = 28.0
	gravity = Vector2(0.0, -0.8)
	initial_velocity_min = 7.0 * wind
	initial_velocity_max = 20.0 * wind
	tangential_accel_min = -5.0
	tangential_accel_max = 5.0
	angular_velocity_min = -90.0
	angular_velocity_max = 90.0
	scale_amount_min = 0.8
	scale_amount_max = 1.6
	var ramp := Gradient.new()
	ramp.set_color(0, Color(1.0, 0.96, 0.8, 0.0))
	ramp.add_point(0.15, Color(1.0, 0.96, 0.8, 0.85))
	ramp.add_point(0.8, Color(1.0, 0.92, 0.7, 0.75))
	ramp.set_color(1, Color(1.0, 0.9, 0.65, 0.0))
	color_ramp = ramp
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST


func _process(_delta: float) -> void:
	if not follow_camera:
		return
	var camera := get_viewport().get_camera_2d()
	if camera:
		global_position = camera.get_screen_center_position() + centre
