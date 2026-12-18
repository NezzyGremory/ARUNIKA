extends Node2D
## Bends every grass sprite with the grass_interact shader when Raka walks through it: the
## blades go over the way he is walking, and spring back on their own when he has passed or
## stopped, overshooting a little. Each sprite keeps its own bend. Attach to the area; it
## finds the player itself. Only grass near him is worked out each frame.

const SHADER := "res://shaders/environment/grass_interact.gdshader"
const WATERFALL_SHADER := "res://shaders/environment/waterfall_interact.gdshader"
## Beyond this, grass is left to the wind (and settles first).
const NEAR := 260.0
## Spring: pull back toward the bend it should have, and how quickly the swing dies.
const PULL := 70.0
const DAMP := 7.5
## Faster than this, in pixels a second, counts as walking through.
const MOVING := 8.0

var _player: Node2D
var _grass: Array[Dictionary] = []
var _last_x := 0.0


func _ready() -> void:
	_player = get_tree().get_first_node_in_group(&"player") as Node2D
	if _player:
		_last_x = _player.global_position.x
	for item: CanvasItem in get_parent().find_children("*", "CanvasItem", true, false):
		var material := item.material as ShaderMaterial
		if material == null or material.shader == null or not item is Node2D:
			continue
		var shader_path := material.shader.resource_path
		if shader_path == SHADER:
			_grass.append({"kind": &"grass", "node": item, "material": material, "bend": 0.0, "speed": 0.0,
				"range": _parameter(material, &"push_range", 24.0),
				"most": _parameter(material, &"max_bend", 6.0),
				"vertical": _parameter(material, &"vertical_range", 20.0)})
		elif shader_path == WATERFALL_SHADER and item is AnimatedSprite2D:
			var sprite := item as AnimatedSprite2D
			var frame := sprite.sprite_frames.get_frame_texture(sprite.animation, 0)
			var scale_x := sprite.global_transform.x.length()
			var scale_y := sprite.global_transform.y.length()
			_grass.append({"kind": &"waterfall", "node": sprite, "material": material, "bend": 0.0, "speed": 0.0,
				"range": _parameter(material, &"push_range", 72.0),
				"most": _parameter(material, &"max_bend", 5.0),
				"vertical": _parameter(material, &"vertical_range", 26.0),
				"half_width": frame.get_width() * scale_x * 0.5,
				"height": frame.get_height() * scale_y})


func _or(value: Variant, fallback: float) -> float:
	return fallback if value == null else float(value)


func _parameter(material: ShaderMaterial, parameter: StringName, fallback: float) -> float:
	return _or(material.get_shader_parameter(parameter), fallback)


func _process(delta: float) -> void:
	if _player == null or delta <= 0.0:
		return
	var px := _player.global_position.x
	var py := _player.global_position.y
	var walk := (px - _last_x) / delta
	_last_x = px
	var moving := absf(walk) > MOVING
	for blade in _grass:
		var node := blade["node"] as Node2D
		var at := node.global_position
		var dx := at.x - px
		var horizontal_distance := absf(dx)
		var vertical_distance := absf(at.y - py)
		if blade["kind"] == &"waterfall":
			var center_x := at.x + float(blade["half_width"])
			dx = center_x - px
			horizontal_distance = maxf(absf(dx) - float(blade["half_width"]), 0.0)
			vertical_distance = absf(at.y + float(blade["height"]) - py)
		var bend: float = blade["bend"]
		var speed: float = blade["speed"]
		if horizontal_distance > NEAR and absf(bend) < 0.05 and absf(speed) < 0.05:
			continue
		var want := 0.0
		var reach: float = blade["range"]
		if horizontal_distance < reach and vertical_distance < float(blade["vertical"]):
			var near := 1.0 - horizontal_distance / reach
			# Walking: over the way he goes. Standing in it: pressed aside a pixel at most.
			var way := signf(walk) if moving else signf(dx + 0.001)
			var still_factor := 0.15 if blade["kind"] == &"grass" else 0.08
			want = way * near * near * float(blade["most"]) * (1.0 if moving else still_factor)
		speed += (PULL * (want - bend) - DAMP * speed) * delta
		bend += speed * delta
		blade["bend"] = bend
		blade["speed"] = speed
		(blade["material"] as ShaderMaterial).set_shader_parameter(&"push", bend)
