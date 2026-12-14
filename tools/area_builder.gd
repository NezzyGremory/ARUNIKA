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


func _load_slices(sheet: String) -> void:
	var data: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(exports + sheet + ".json"))
	var texture := load(exports + sheet + ".png") as Texture2D
	for slice: Dictionary in data["meta"]["slices"]:
		var box: Dictionary = slice["keys"][0]["bounds"]
		_slices[slice["name"]] = [texture, Rect2(box["x"], box["y"], box["w"], box["h"])]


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
	var sheet := load(AMBIENCE + file + ".png") as Texture2D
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


func _lamp(parent: Node, node_name: String, at: Vector2, radius: float, strength: float) -> Node:
	var light := (load("res://scenes/objects/local_light.tscn") as PackedScene).instantiate() as PointLight2D
	_node(light, node_name, parent)
	light.position = at
	light.texture_scale = radius / 64.0
	light.set("strength", strength)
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
