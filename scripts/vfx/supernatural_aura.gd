class_name SupernaturalAura
extends Node2D
## Reusable, opt-in character aura. Palette is a visual role, not story state.

signal active_changed(active: bool)

enum Palette { GOLDEN_ORANGE, CRIMSON }

@export var palette: Palette = Palette.GOLDEN_ORANGE
@export_range(0.0, 1.0) var intensity: float = 0.7
@export var start_active: bool = false

const PIXEL_SIZE := Vector2(96.0, 96.0)
const PARTICLE_COUNT := 18

var _field: ColorRect
var _particles: GPUParticles2D
var _sprite: AnimatedSprite2D
var _fade: Tween
var _active: bool = false


func _ready() -> void:
	_sprite = get_parent().get_node_or_null("AnimatedSprite2D") as AnimatedSprite2D
	_build_field()
	_build_particles()
	set_active(start_active, 0.0)


func set_active(active: bool, fade_seconds: float = 0.35) -> void:
	_active = active
	if _fade and _fade.is_running():
		_fade.kill()
	if active:
		_particles.emitting = true
	_fade = create_tween()
	_fade.tween_property(self, "modulate:a", 1.0 if active else 0.0, maxf(fade_seconds, 0.001))
	if not active:
		_fade.finished.connect(func() -> void: _particles.emitting = false)
	active_changed.emit(active)


func is_active() -> bool:
	return _active


func _process(_delta: float) -> void:
	if not _active or _sprite == null:
		return
	var motion_boost: float = 1.0
	if _sprite.animation == &"run":
		motion_boost = 1.18
	elif _sprite.animation in [&"jump", &"fall"]:
		motion_boost = 1.28
	var shader_material := _field.material as ShaderMaterial
	shader_material.set_shader_parameter("strength", intensity * motion_boost)
	_particles.speed_scale = motion_boost


func _build_field() -> void:
	_field = ColorRect.new()
	_field.name = "EnergyField"
	_field.position = -PIXEL_SIZE * 0.5 + Vector2(0.0, -32.0)
	_field.size = PIXEL_SIZE
	_field.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_field.z_index = -1
	var shader_material := ShaderMaterial.new()
	shader_material.shader = load("res://shaders/lighting/supernatural_aura.gdshader") as Shader
	var core: Color = Color("#ff9d22") if palette == Palette.GOLDEN_ORANGE else Color("#8d102c")
	var edge: Color = Color("#fff0a0") if palette == Palette.GOLDEN_ORANGE else Color("#dc2348")
	shader_material.set_shader_parameter("core_tint", core)
	shader_material.set_shader_parameter("edge_tint", edge)
	shader_material.set_shader_parameter("strength", intensity)
	shader_material.set_shader_parameter("phase", randf_range(0.0, TAU))
	shader_material.set_shader_parameter("pixel_grid", 48.0)
	_field.material = shader_material
	add_child(_field)


func _build_particles() -> void:
	_particles = GPUParticles2D.new()
	_particles.name = "EnergyParticles"
	_particles.position = Vector2(0.0, -32.0)
	_particles.z_index = 1
	_particles.amount = PARTICLE_COUNT
	_particles.lifetime = 1.7
	_particles.preprocess = 0.6
	_particles.explosiveness = 0.0
	_particles.randomness = 0.82
	_particles.emitting = false
	_particles.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_particles.texture = _particle_texture()
	var process_material := ParticleProcessMaterial.new()
	process_material.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_SPHERE
	process_material.emission_sphere_radius = 15.0
	process_material.direction = Vector3(0.0, -1.0, 0.0)
	process_material.spread = 180.0
	process_material.initial_velocity_min = 5.0
	process_material.initial_velocity_max = 15.0
	process_material.gravity = Vector3(0.0, -5.0, 0.0)
	process_material.scale_min = 0.45
	process_material.scale_max = 1.1
	process_material.orbit_velocity_min = -0.35
	process_material.orbit_velocity_max = 0.35
	process_material.radial_accel_min = 1.0
	process_material.radial_accel_max = 5.0
	process_material.color_ramp = _particle_ramp()
	_particles.process_material = process_material
	add_child(_particles)


func _particle_texture() -> GradientTexture2D:
	var gradient := Gradient.new()
	gradient.offsets = PackedFloat32Array([0.0, 0.35, 1.0])
	var hot: Color = Color("#fff1a0") if palette == Palette.GOLDEN_ORANGE else Color("#ffd0dc")
	var mid: Color = Color("#ff9d22") if palette == Palette.GOLDEN_ORANGE else Color("#bd1839")
	gradient.colors = PackedColorArray([hot, mid, Color(mid, 0.0)])
	var texture := GradientTexture2D.new()
	texture.gradient = gradient
	texture.width = 8
	texture.height = 8
	texture.fill = GradientTexture2D.FILL_RADIAL
	texture.fill_from = Vector2(0.5, 0.5)
	texture.fill_to = Vector2(1.0, 0.5)
	return texture


func _particle_ramp() -> GradientTexture1D:
	var gradient := Gradient.new()
	var start: Color = Color("#fff2ad") if palette == Palette.GOLDEN_ORANGE else Color("#ffd3df")
	var mid: Color = Color("#ff9d22") if palette == Palette.GOLDEN_ORANGE else Color("#d51f43")
	gradient.offsets = PackedFloat32Array([0.0, 0.3, 0.72, 1.0])
	gradient.colors = PackedColorArray([start, mid, mid, Color(mid, 0.0)])
	var texture := GradientTexture1D.new()
	texture.gradient = gradient
	return texture
