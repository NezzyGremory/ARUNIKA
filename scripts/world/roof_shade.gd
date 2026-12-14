extends Node
## The shade the houses opposite throw into a lane: how dark it is follows the sun, and whoever
## walks through it is dimmer there than where the sun comes in. Presentation only.

const SHADE := Color(0.84, 0.85, 0.96)
const SUN := Color(1.08, 1.04, 0.95)
## How quickly somebody's light changes, per second.
const SPEED := 7.0

## Opaque where the sun does not reach, as large as the area.
@export var mask: Texture2D
## Everything drawn with the shade on it.
@export var materials: Array[ShaderMaterial] = []
@export var people: Array[NodePath] = []
## Light in the air where the sun comes in.
@export var shafts: NodePath

var _strength := 1.0
var _picture: Image
var _lit: Array[CanvasItem] = []


func _ready() -> void:
	add_to_group(&"sun_shadow")
	_picture = mask.get_image()
	if _picture.is_compressed():
		_picture.decompress()
	for path in people:
		for person in get_node(path).get_children():
			_lit.append_array(person.find_children("*", "AnimatedSprite2D", false, false))
	var player := get_tree().get_first_node_in_group(&"player")
	if player:
		_lit.append(player.get_node("AnimatedSprite2D"))


## Raka walks out of it as he came in.
func _exit_tree() -> void:
	for sprite in _lit:
		if is_instance_valid(sprite):
			sprite.self_modulate = Color.WHITE


func set_sun(_slant: float, strength: float) -> void:
	_strength = strength
	for material in materials:
		material.set_shader_parameter("roof_strength", strength)
	var air := get_node_or_null(shafts) as CanvasItem
	if air:
		air.modulate.a = strength


## 0 in the sun, 1 in the shade, at a person's chest.
func shade_at(x: float, y: float) -> float:
	var at := Vector2i(clampi(int(x), 0, _picture.get_width() - 1), clampi(int(y) - 24, 0, _picture.get_height() - 1))
	return _picture.get_pixelv(at).a


func _process(delta: float) -> void:
	for sprite: Node2D in _lit:
		if is_instance_valid(sprite) and sprite.is_visible_in_tree():
			var feet := sprite.get_parent() as Node2D
			var light := SUN.lerp(SHADE, shade_at(feet.global_position.x, feet.global_position.y))
			sprite.self_modulate = sprite.self_modulate.lerp(Color.WHITE.lerp(light, _strength), minf(1.0, SPEED * delta))
