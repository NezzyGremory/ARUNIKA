extends Node
## Tells every kabut_volume fog where the player stands, so the mist opens around them.
## Attach to the area; it finds the fog and the player itself.

const SHADER := "res://shaders/environment/kabut_volume.gdshader"

var _player: Node2D
var _materials: Array[ShaderMaterial] = []


func _ready() -> void:
	_player = get_tree().get_first_node_in_group(&"player") as Node2D
	for item: CanvasItem in get_parent().find_children("*", "CanvasItem", true, false):
		var material := item.material as ShaderMaterial
		if material and material.shader and material.shader.resource_path == SHADER:
			_materials.append(material)


func _process(_delta: float) -> void:
	if _player == null:
		return
	for material in _materials:
		material.set_shader_parameter(&"char_x", _player.global_position.x)
		material.set_shader_parameter(&"char_y", _player.global_position.y)
