extends SceneTree
## What every area builder shares: nodes, art slices, lamps, wind, smoke and people.
## build_station.gd, build_desa.gd and build_raka_house.gd extend this and hold only their
## own layout.

const FLOOR := 192.0
const AMBIENCE := "res://assets/effects/ambience/"
## Palette colours of painted lamps.
const PAINTED_LIGHTS: Array[Color] = [Color("f4d492"), Color("f2d58a"), Color("fff3c4"), Color("f4e8b0")]

## Where the scenes go and where the art comes from; each builder sets them first.
var scenes := ""
var exports := ""
var _slices := {}


func _save(node: Node, file: String) -> bool:
	for child in node.find_children("*", "", true, false):
		# Children of instanced scenes already belong to their own scene.
		if child.owner == null:
			child.owner = node
	var packed := PackedScene.new()
	var error := packed.pack(node)
	if error == OK:
		error = ResourceSaver.save(packed, scenes + file + ".tscn")
	node.free()
	return error == OK


## Texels per world pixel of each slice loaded so far: 1 for pixel art, more for a sheet painted
## at a higher resolution (see assets/environments/hutan_fantasi/source/lukis.lua).
var _texels := {}


## One picture that is a single piece (a tree painted whole), found under the name of the slice
## it stands in for.
func _load_single(slice: String, path: String, texels: float) -> void:
	var texture := _lit(path)
	_slices[slice] = [texture, Rect2(Vector2.ZERO, texture.get_size())]
	_texels[slice] = texels


## texels: how many texels of this sheet make one world pixel (1 for pixel art).
func _load_slices(sheet: String, texels: float = 1.0) -> void:
	var data: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(exports + sheet + ".json"))
	var texture := _lit(exports + sheet + ".png")
	for slice: Dictionary in data["meta"]["slices"]:
		var box: Dictionary = slice["keys"][0]["bounds"]
		_slices[slice["name"]] = [texture, Rect2(box["x"], box["y"], box["w"], box["h"])]
		_texels[slice["name"]] = texels


## A sheet's texture, with its normal map when one was drawn (<sheet>_n.png beside it, see
## assets/environments/shared/normal_forms.lua), so lights model it.
func _lit(path: String) -> Texture2D:
	var texture := load(path) as Texture2D
	var normal_path := path.get_basename() + "_n.png"
	if not ResourceLoader.exists(normal_path):
		return texture
	var both := CanvasTexture.new()
	both.diffuse_texture = texture
	both.normal_texture = load(normal_path) as Texture2D
	return both


## A light: lamp, window, fire or spirit (scripts/world/local_light.gd). radius in pixels.
func _local_light(parent: Node, node_name: String, at: Vector2, radius: float, strength: float, colour: Color,
		kind: int = 0, shadows: bool = false, glow: float = 0.0, shaft: float = 0.0) -> PointLight2D:
	var light := (load("res://scenes/objects/local_light.tscn") as PackedScene).instantiate() as PointLight2D
	_node(light, node_name, parent)
	light.position = at.round()
	light.color = colour
	light.set("radius", radius)
	light.set("strength", strength)
	light.set("kind", kind)
	light.set("casts_shadows", shadows)
	light.set("glow", glow)
	light.set("shaft", shaft)
	return light


## Lets a sprite glow through the dark (shaders/lighting/emissive.gdshader). from_luma: only
## pixels at least this bright glow.
func _emissive(item: CanvasItem, gain: float = 1.0, from_luma: float = 0.0) -> void:
	var material := ShaderMaterial.new()
	material.shader = load("res://shaders/lighting/emissive.gdshader") as Shader
	material.set_shader_parameter("gain", gain)
	material.set_shader_parameter("from_luma", from_luma)
	item.material = material


func _node(type: Node, node_name: String, parent: Node = null) -> Node:
	type.name = node_name
	if parent:
		parent.add_child(type, true)
	return type


func _box(parent: Node, node_name: String, rect: Rect2, colour: Color) -> Polygon2D:
	var polygon := _node(Polygon2D.new(), node_name, parent) as Polygon2D
	polygon.color = colour
	polygon.polygon = PackedVector2Array([rect.position, Vector2(rect.end.x, rect.position.y),
		rect.end, Vector2(rect.position.x, rect.end.y)])
	return polygon


## With something to sell it becomes a shop.
func _interactable(parent: Node, node_name: String, prompt: String, message: String,
		sells: String = "", price: int = 0) -> Interactable:
	var point := (load("res://scenes/objects/interactable.tscn") as PackedScene).instantiate() as Interactable
	if sells:
		point.set_script(load("res://scripts/interaction/shop_point.gd"))
		point.set("item", sells)
		point.set("price", price)
	_node(point, node_name, parent)
	point.prompt_text = prompt
	point.message = message
	return point


func _shadow(parent: Node) -> void:
	var shadow := _node(Sprite2D.new(), "Shadow", parent) as Sprite2D
	shadow.texture = load(AMBIENCE + "shadow.png")
	shadow.position = Vector2(0, -1)
	shadow.show_behind_parent = true


func _strip(file: String, cell: Vector2i, speed: float) -> SpriteFrames:
	var sheet := load(file if file.begins_with("res://") else AMBIENCE + file + ".png") as Texture2D
	var frames := SpriteFrames.new()
	frames.set_animation_speed(&"default", speed)
	for i in floori(sheet.get_width() / float(cell.x)):
		var texture := AtlasTexture.new()
		texture.atlas = sheet
		texture.region = Rect2(i * cell.x, 0, cell.x, cell.y)
		frames.add_frame(&"default", texture)
	return frames


## A round light fading to nothing, added onto whatever is behind it.
func _glow(parent: Node, node_name: String, at: Vector2, radius: int, colour: Color) -> Sprite2D:
	var gradient := Gradient.new()
	gradient.offsets = PackedFloat32Array([0.0, 0.35, 1.0])
	gradient.colors = PackedColorArray([colour, Color(colour, colour.a * 0.4), Color(colour, 0.0)])
	var texture := GradientTexture2D.new()
	texture.gradient = gradient
	texture.width = radius * 2
	texture.height = radius * 2
	texture.fill = GradientTexture2D.FILL_RADIAL
	texture.fill_from = Vector2(0.5, 0.5)
	texture.fill_to = Vector2(1.0, 0.5)
	var light := _node(Sprite2D.new(), node_name, parent) as Sprite2D
	light.texture = texture
	light.position = at
	light.material = _additive()
	light.set_script(load("res://scripts/world/pulse.gd"))
	return light


func _additive() -> CanvasItemMaterial:
	var material := CanvasItemMaterial.new()
	material.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	return material


## A piece of a sheet with its top left corner at (x, y).
func _corner(parent: Node, slice: String, x: float, y: float, node_name: String = "") -> Sprite2D:
	var sprite := _node(Sprite2D.new(), node_name if node_name else slice, parent) as Sprite2D
	sprite.texture = _slices[slice][0]
	sprite.region_enabled = true
	sprite.region_rect = _slices[slice][1]
	sprite.centered = false
	sprite.position = Vector2(x, y)
	return sprite


func _parallax(parent: Node, node_name: String, scroll: Vector2, repeat: float = 0.0, times: int = 1) -> Parallax2D:
	var layer := _node(Parallax2D.new(), node_name, parent) as Parallax2D
	layer.scroll_scale = scroll
	if repeat > 0.0:
		layer.repeat_size = Vector2(repeat, 0)
		layer.repeat_times = times
	return layer


func _fog(parent: Node, node_name: String, rect: Rect2, centre: float, spread: float, density: float,
		speed: float, colour: Color) -> ColorRect:
	var mist := _rect(parent, node_name, rect, "environment/ground_fog")
	var material := mist.material as ShaderMaterial
	material.set_shader_parameter("colour", colour)
	material.set_shader_parameter("centre", centre)
	material.set_shader_parameter("spread", spread)
	material.set_shader_parameter("density", density)
	material.set_shader_parameter("speed", speed)
	return mist


## A piece of a sheet as a texture of its own.
func _texture(slice: String) -> AtlasTexture:
	var texture := AtlasTexture.new()
	texture.atlas = _slices[slice][0]
	texture.region = _slices[slice][1]
	return texture


## Painted lamps that shine at night and dark panes that light up, by palette colour.
func _window_glow(panes: Array[Color], houses: Array) -> ShaderMaterial:
	var material := ShaderMaterial.new()
	material.shader = load("res://shaders/lighting/window_glow.gdshader") as Shader
	material.set_shader_parameter("lights", _colours(PAINTED_LIGHTS, 4))
	material.set_shader_parameter("light_count", PAINTED_LIGHTS.size())
	material.set_shader_parameter("panes", _colours(panes, 6))
	material.set_shader_parameter("pane_count", panes.size())
	var edges := PackedFloat32Array(houses)
	edges.resize(12)
	material.set_shader_parameter("houses", edges)
	material.set_shader_parameter("house_count", houses.size())
	return material


func _colours(list: Array[Color], size: int) -> PackedColorArray:
	var colours := PackedColorArray(list)
	colours.resize(size)
	return colours


## Solid ground at FLOOR with a wall at each end.
func _solid_ground(root: Node, width: float) -> Node:
	var body := _node(StaticBody2D.new(), "Ground", root)
	for spec: Array in [["Floor", Vector2(width / 2.0, 216), Vector2(width, 48)],
			["LeftWall", Vector2(-8, 120), Vector2(16, 240)], ["RightWall", Vector2(width + 8, 120), Vector2(16, 240)]]:
		var shape := _node(CollisionShape2D.new(), spec[0], body) as CollisionShape2D
		var rectangle := RectangleShape2D.new()
		rectangle.size = spec[2]
		shape.shape = rectangle
		shape.position = spec[1]
	return body


## An art slice standing with the middle of its foot at (x, bottom).
func _slice(parent: Node, slice: String, x: float, bottom: float = FLOOR, node_name: String = "") -> Sprite2D:
	var sprite := _node(Sprite2D.new(), node_name if node_name else slice, parent) as Sprite2D
	var part: Rect2 = _slices[slice][1]
	sprite.texture = _slices[slice][0]
	sprite.region_enabled = true
	sprite.region_rect = part
	sprite.centered = false
	sprite.offset = Vector2(-part.size.x / 2.0, -part.size.y)
	sprite.position = Vector2(x, bottom)
	var texels: float = _texels.get(slice, 1.0)
	sprite.set_meta(&"texels", texels)
	if texels > 1.0:
		# Drawn at a finer grid: shown smaller, same footprint, still nearest filtered.
		sprite.scale = Vector2.ONE / texels
	return sprite


## A person at x. talk is [speaker, lines, lines when met again], or empty.
func _person(parent: Node, node_name: String, frames: SpriteFrames, x: float, script: String, talk: Array = []) -> Node2D:
	var person := _node(Node2D.new(), node_name, parent) as Node2D
	person.set_script(load(script))
	person.position = Vector2(x, FLOOR)
	_shadow(person)
	var sprite := _node(AnimatedSprite2D.new(), "Sprite", person) as AnimatedSprite2D
	sprite.sprite_frames = frames
	sprite.position = Vector2(0, -32)
	if not talk.is_empty():
		var point := _interactable(person, "Talk", "Bicara", talk[1][0])
		point.speaker_name = talk[0]
		point.extra_lines = PackedStringArray((talk[1] as Array).slice(1))
		if talk.size() > 2:
			point.again_lines = PackedStringArray(talk[2])
	return person


## A lamp. shaft > 0 adds a cone of light falling from it to the ground (street lamps and
## lanterns; not for lamps indoors).
func _lamp(parent: Node, node_name: String, at: Vector2, radius: float, strength: float, shaft: float = 0.0) -> Node:
	var light := (load("res://scenes/objects/local_light.tscn") as PackedScene).instantiate() as PointLight2D
	_node(light, node_name, parent)
	light.position = at
	light.texture_scale = radius / 64.0
	light.set("strength", strength)
	if shaft > 0.0:
		light.set("shaft", shaft)
		light.set("glow", 0.3)
		light.set("shaft_length", maxf(FLOOR + 2.0 - at.y, 16.0))
		light.set("shaft_width", radius * 0.8)
	return light


func _door(parent: Node, node_name: String, x: float, prompt: String, scene: String, spawn: StringName) -> void:
	var door := (load("res://scenes/objects/interactable.tscn") as PackedScene).instantiate() as Area2D
	door.set_script(load("res://scripts/interaction/door_point.gd"))
	_node(door, node_name, parent)
	door.position = Vector2(x, FLOOR)
	door.set("prompt_text", prompt)
	door.set("target_scene", scene)
	door.set("target_spawn", spawn)


## Name -> x of every place Raka can arrive at, the first being the usual one.
func _spawns(root: Node, places: Dictionary) -> void:
	var spawns := _node(Node2D.new(), "SpawnPoints", root)
	for place: String in places:
		(_node(Marker2D.new(), place, spawns) as Marker2D).position = Vector2(places[place], FLOOR)


## The soft footfall of an actor.gd person.
func _steps(actor: Node) -> void:
	var steps := _node(AudioStreamPlayer2D.new(), "Steps", actor) as AudioStreamPlayer2D
	steps.stream = load("res://assets/audio/station/step2.wav")
	steps.bus = &"SFX"
	steps.volume_db = -20.0
	steps.max_distance = 420.0


## A shader drawn on a plain rectangle that knows its own size.
func _rect(parent: Node, node_name: String, rect: Rect2, shader: String) -> ColorRect:
	var area := _node(ColorRect.new(), node_name, parent) as ColorRect
	area.position = rect.position
	area.size = rect.size
	area.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var material := ShaderMaterial.new()
	material.shader = load("res://shaders/%s.gdshader" % shader) as Shader
	material.set_shader_parameter("size", rect.size)
	area.material = material
	return area


## Leaves above crown_from sway with the wind.
func _wind(tree: Sprite2D, crown_from: float, tree_height: float, bend: float) -> ShaderMaterial:
	var material := ShaderMaterial.new()
	material.shader = load("res://shaders/environment/foliage_wind.gdshader") as Shader
	material.set_shader_parameter("crown_from", crown_from)
	material.set_shader_parameter("tree_height", tree_height)
	material.set_shader_parameter("bend", bend)
	if tree.region_enabled:
		var wide := float(tree.texture.get_width())
		material.set_shader_parameter("columns", Vector2(tree.region_rect.position.x, tree.region_rect.end.x) / wide)
	return material


## Cloth fixed along its top, or along its left side when it flies from a pole.
func _cloth(piece: Sprite2D, from_side: bool) -> ShaderMaterial:
	var sheet := piece.texture.get_size()
	var part := piece.region_rect if piece.region_enabled else Rect2(Vector2.ZERO, sheet)
	var material := ShaderMaterial.new()
	material.shader = load("res://shaders/environment/cloth_sway.gdshader") as Shader
	material.set_shader_parameter("size", part.size)
	material.set_shader_parameter("corner", piece.offset)
	material.set_shader_parameter("from_side", from_side)
	material.set_shader_parameter("fixed_pixels", 5.0 if from_side else 6.0)
	material.set_shader_parameter("speed", 3.2 if from_side else 1.7)
	material.set_shader_parameter("cell", Vector4(part.position.x / sheet.x, part.position.y / sheet.y,
			part.end.x / sheet.x, part.end.y / sheet.y))
	return material


## A whole picture standing on the platform at x.
func _plain(parent: Node, node_name: String, file: String, x: float) -> Sprite2D:
	var sprite := _node(Sprite2D.new(), node_name, parent) as Sprite2D
	sprite.texture = load(exports + file + ".png") as Texture2D
	sprite.centered = false
	sprite.offset = Vector2(-sprite.texture.get_width() / 2.0, -sprite.texture.get_height())
	sprite.position = Vector2(x, FLOOR)
	return sprite


## Several named animations cut from one strip: name -> [first frame, count, speed].
func _tagged(file: String, cell: Vector2i, tags: Dictionary) -> SpriteFrames:
	var sheet := load(AMBIENCE + file + ".png") as Texture2D
	var frames := SpriteFrames.new()
	frames.remove_animation(&"default")
	for tag: String in tags:
		frames.add_animation(tag)
		frames.set_animation_speed(tag, tags[tag][2])
		for i: int in tags[tag][1]:
			var texture := AtlasTexture.new()
			texture.atlas = sheet
			texture.region = Rect2((tags[tag][0] + i) * cell.x, 0, cell.x, cell.y)
			frames.add_frame(tag, texture)
	return frames


## Grass that bends when the player walks through it. Use on small ground-cover sprites.
func _grass_interact(sprite: Sprite2D) -> ShaderMaterial:
	var material := ShaderMaterial.new()
	material.shader = load("res://shaders/environment/grass_interact.gdshader") as Shader
	material.set_shader_parameter("push_range", 22.0)
	material.set_shader_parameter("max_bend", 5.0)
	material.set_shader_parameter("root_line", 0.9)
	# Painted at a higher resolution: the shader works in texels, the scene in world pixels.
	material.set_shader_parameter("texels", float(sprite.get_meta(&"texels", 1.0)))
	# A slice of an atlas: tell the shader which part of the texture is this clump.
	if sprite.region_enabled and sprite.texture:
		var sheet := sprite.texture.get_size()
		var part := sprite.region_rect
		material.set_shader_parameter("cell", Vector4(part.position.x / sheet.x, part.position.y / sheet.y,
				part.end.x / sheet.x, part.end.y / sheet.y))
		material.set_shader_parameter("root_line", 1.0)
		material.set_shader_parameter("margin", 6.0)
	return material


## Ambient dust floating in the air; add one per area.
func _dust(parent: Node) -> Node:
	var dust := preload("res://scripts/world/ambient_dust.gd").new()
	dust.name = "Dust"
	parent.add_child(dust)
	dust.owner = parent
	return dust


## A small oval shadow under the player's feet.
func _ground_shadow(parent: Node) -> Node:
	var shadow := preload("res://scripts/world/ground_shadow.gd").new()
	shadow.name = "GroundShadow"
	parent.add_child(shadow)
	shadow.owner = parent
	return shadow


## God rays falling through a canopy or between buildings.
func _god_rays(parent: Node, node_name: String, rect: Rect2, ray_count: int = 5, strength: float = 0.25) -> ColorRect:
	var cr := _node(ColorRect.new(), node_name, parent) as ColorRect
	cr.position = rect.position
	cr.size = rect.size
	cr.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var material := ShaderMaterial.new()
	material.shader = load("res://shaders/environment/god_rays.gdshader") as Shader
	material.set_shader_parameter("size", rect.size)
	material.set_shader_parameter("ray_count", ray_count)
	material.set_shader_parameter("strength", strength)
	cr.material = material
	return cr


func _smoke(parent: Node, node_name: String, at: Vector2) -> void:
	var smoke := _node(CPUParticles2D.new(), node_name, parent) as CPUParticles2D
	smoke.position = at
	smoke.amount = 14
	smoke.lifetime = 2.4
	smoke.direction = Vector2(0.3, -1)
	smoke.spread = 18.0
	smoke.gravity = Vector2(2, -3)
	smoke.initial_velocity_min = 4.0
	smoke.initial_velocity_max = 8.0
	smoke.scale_amount_min = 1.0
	smoke.scale_amount_max = 2.0
	var fade := Gradient.new()
	fade.offsets = PackedFloat32Array([0.0, 0.25, 1.0])
	fade.colors = PackedColorArray([Color(0.9, 0.9, 0.92, 0.7), Color(0.85, 0.85, 0.9, 0.45), Color(0.85, 0.85, 0.9, 0.0)])
	smoke.color_ramp = fade


## idle, walk, sit and act, four frames of 48x64 each, one row per person.
func _person_frames(sheet_path: String, row: int, act_speed: float) -> SpriteFrames:
	var sheet := load(sheet_path) as Texture2D
	var frames := SpriteFrames.new()
	frames.remove_animation(&"default")
	var column := 0
	for spec: Array in [[&"idle", 4, 2.6], [&"walk", 4, 6.0], [&"sit", 4, 1.6], [&"act", 4, act_speed]]:
		frames.add_animation(spec[0])
		frames.set_animation_speed(spec[0], spec[2])
		for i: int in spec[1]:
			var texture := AtlasTexture.new()
			texture.atlas = sheet
			texture.region = Rect2(column * 48, row * 64, 48, 64)
			frames.add_frame(spec[0], texture)
			column += 1
	return frames
