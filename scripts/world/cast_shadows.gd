extends Node2D
## Lays every standing thing's own outline down on the platform. Two layers: buildings lie
## pale underneath, people, trees and stalls darker on top, so their shapes still read
## inside a building's shade. Plain nodes on purpose: CanvasGroup keeps too little alpha in
## the Compatibility renderer and washed the platform out. Presentation only.

const FLOOR := 192.0
## How far a shadow leans for each pixel of height, and how long it may lie.
const SLANT := 0.45
const REACH := 15.0
## Buildings lie shorter, or one of them would swallow the whole platform and every shape on it.
const BUILDING_REACH := 8.0
const BUILDING_WIDTH := 64.0
const SQUASH := 0.3
const WIND := "res://assets/effects/ambience/wind.gdshader"

## Caster -> [the sprite it is drawn from, its shadow].
var _cast := {}
var _flat: ShaderMaterial
var _buildings: Node2D
var _figures: Node2D


func _ready() -> void:
	# After every sprite has picked its frame and moved.
	process_priority = 100
	_buildings = _layer("Buildings", 0.22)
	_figures = _layer("Figures", 0.36)
	_flat = ShaderMaterial.new()
	_flat.shader = load(WIND) as Shader
	_flat.set_shader_parameter("bend", 0.0)
	_flat.set_shader_parameter("flutter", 0.0)
	_flat.set_shader_parameter("silhouette", true)
	var area := get_parent()
	for path: String in ["Scenery", "Counters", "Effects/Trees", "NPCs"]:
		var group := area.get_node_or_null(path)
		if group:
			for caster: Node2D in group.get_children():
				# Signs, clocks and banners hang on something else.
				if caster.position.y >= FLOOR - 1.0:
					_add(caster)
	var player := get_tree().root.find_child("Player", true, false) as Node2D
	if player:
		_add(player)
	var travellers := area.get_node_or_null("Travellers")
	if travellers:
		travellers.child_entered_tree.connect(_add)


func shadow_of(caster: Node2D) -> Sprite2D:
	return _cast[caster][1] if _cast.has(caster) else null


func _layer(layer_name: String, strength: float) -> Node2D:
	var layer := Node2D.new()
	layer.name = layer_name
	layer.modulate = Color(1, 1, 1, strength)
	add_child(layer)
	return layer


func _process(_delta: float) -> void:
	for caster: Variant in _cast.keys():
		if not is_instance_valid(caster):
			(_cast[caster][1] as Node).queue_free()
			_cast.erase(caster)
		else:
			_follow(caster, _cast[caster][0], _cast[caster][1])


func _add(caster: Node2D) -> void:
	var source: Node2D = caster if caster is Sprite2D else null
	if source == null:
		var sprites := caster.find_children("*", "AnimatedSprite2D", false, false)
		if sprites.is_empty():
			return
		source = sprites[0]
	var shadow := Sprite2D.new()
	shadow.centered = false
	var own := source.material as ShaderMaterial
	if own and own.shader.resource_path == WIND:
		var moving := own.duplicate() as ShaderMaterial
		moving.set_shader_parameter("silhouette", true)
		shadow.material = moving
	else:
		shadow.material = _flat
	var building := source is Sprite2D and shadow.material == _flat and _width(source as Sprite2D) > BUILDING_WIDTH
	(_buildings if building else _figures).add_child(shadow)
	_cast[caster] = [source, shadow]
	_follow(caster, source, shadow)


func _width(sprite: Sprite2D) -> float:
	return sprite.region_rect.size.x if sprite.region_enabled else float(sprite.texture.get_width())


func _follow(caster: Node2D, source: Node2D, shadow: Sprite2D) -> void:
	var at := Vector2.ZERO
	var centred: bool
	if source is Sprite2D:
		var still := source as Sprite2D
		shadow.texture = still.texture
		shadow.region_enabled = still.region_enabled
		shadow.region_rect = still.region_rect
		shadow.flip_h = still.flip_h
		at = still.offset
		centred = still.centered
	else:
		var moving := source as AnimatedSprite2D
		shadow.texture = moving.sprite_frames.get_frame_texture(moving.animation, moving.frame)
		shadow.flip_h = moving.flip_h
		at = moving.position + moving.offset
		centred = moving.centered
	var size := shadow.region_rect.size if shadow.region_enabled else shadow.texture.get_size()
	if centred:
		at -= size / 2.0
	shadow.offset = at
	shadow.visible = source.is_visible_in_tree()
	var building := shadow.get_parent() == _buildings
	var squash := minf(SQUASH, (BUILDING_REACH if building else REACH) / maxf(-at.y, 1.0))
	shadow.transform = Transform2D(Vector2(1, 0), Vector2(SLANT, -squash), Vector2(caster.global_position.x, FLOOR))
