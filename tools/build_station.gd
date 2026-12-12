extends SceneTree
## Builds the Station Arunika scenes from the layout below.
##   godot --headless --path . --script res://tools/build_station.gd -- [--blockout] [--force]
## It overwrites the four station scenes, so it asks for --force once they exist:
## run it again after changing the layout, not after hand edits in the editor.

const DIR := "res://scenes/areas/station_arunika/"
const EXPORTS := "res://assets/environments/station_arunika/exports/"
const WIDTH := 1536
const FLOOR := 192.0
const AMBIENCE := "res://assets/effects/ambience/"
const SHEETS: Array[String] = ["station_buildings", "station_props", "station_signage"]

## name -> [size, blockout colour]. Art slices in Aseprite use the same names and sizes.
const PIECES := {
	"train": [Vector2(320, 80), Color("3f6f78")],
	"waiting_hall": [Vector2(320, 112), Color("8a7f72")],
	"bread_stall": [Vector2(88, 80), Color("a86f45")],
	"drink_stall": [Vector2(72, 72), Color("4f8a86")],
	"ticket_booth": [Vector2(128, 104), Color("6d7f91")],
	"exit_arch": [Vector2(96, 112), Color("7b6a5a")],
	"lamp": [Vector2(16, 80), Color("3c424d")],
	"bench": [Vector2(48, 24), Color("7a5636")],
	"trash_bin": [Vector2(16, 20), Color("4d6b52")],
	"plant": [Vector2(20, 32), Color("5f8055")],
	"display_case": [Vector2(32, 32), Color("9db4bd")],
	"table": [Vector2(24, 18), Color("7a5636")],
	"gate": [Vector2(48, 32), Color("555d68")],
	"crate": [Vector2(32, 24), Color("8b6a43")],
	"bread_counter": [Vector2(88, 24), Color("8b6440")],
	"drink_counter": [Vector2(72, 24), Color("36626a")],
	"clock": [Vector2(16, 16), Color("e8dcc0")],
	"schedule_board": [Vector2(48, 40), Color("2f4a52")],
	"info_board": [Vector2(32, 40), Color("2f4a52")],
	"station_sign": [Vector2(88, 40), Color("d9b25a")],
	"direction_sign": [Vector2(56, 48), Color("d9b25a")],
}

## [piece, centre x, bottom y], drawn in this order (back to front).
const SCENERY := [
	["train", 176, 192], ["waiting_hall", 640, 192], ["ticket_booth", 1184, 192],
	["bread_stall", 888, 192], ["drink_stall", 1000, 192], ["exit_arch", 1488, 192],
	["lamp", 24, 192], ["lamp", 348, 192], ["lamp", 468, 192], ["lamp", 816, 192],
	["lamp", 1064, 192], ["lamp", 1352, 192],
	["station_sign", 300, 160], ["info_board", 392, 192],
	["plant", 496, 192], ["schedule_board", 560, 176], ["bench", 604, 192],
	["clock", 640, 120], ["bench", 700, 192], ["trash_bin", 752, 192], ["plant", 788, 192],
	["display_case", 944, 192], ["table", 1048, 192], ["bench", 256, 192],
	["gate", 1288, 192], ["direction_sign", 1400, 192],
]

## [node name, x, prompt, text]
const EXAMINE := [
	["Train", 164, "Lihat kereta", "Kereta yang membawaku pulang. Sebentar lagi ia berangkat lagi."],
	["InfoBoard", 392, "Baca papan", "Papan informasi: Selamat datang di Stasiun Arunika."],
	["ScheduleBoard", 560, "Periksa jadwal", "Jadwal kereta. Hanya beberapa perjalanan sehari; yang terakhir berangkat sebelum malam."],
	["Clock", 640, "Lihat jam", "Jam stasiun menunjukkan pukul empat lebih sedikit. Sore yang hangat."],
	["TrashBin", 752, "Periksa", "Tempat sampah. Ada bungkus Roti Senja di dalamnya."],
	["DisplayCase", 944, "Lihat etalase", "Etalase Roti Senja. Rotinya masih mengepul."],
	["TicketInfo", 1112, "Baca informasi", "Informasi tiket: antre di loket dan siapkan uang pas."],
	["DirectionSign", 1400, "Baca petunjuk", "Pintu keluar ke arah timur: angkutan kota dan jalan menuju kampung."],
]

## [node name, kind, sheet row, x, walk range, speaker, lines]
const PEOPLE := [
	["PassengerA", "standing", 0, 224, 0, "", []],
	["PassengerB", "sitting", 1, 256, 0, "", []],
	["PassengerC", "walking", 2, 330, 96, "", []],
	["WaiterA", "sitting", 3, 604, 0, "", []],
	["WaiterB", "standing", 6, 676, 0, "", []],
	["WaiterC", "walking", 7, 724, 80, "", []],
	["Vendor", "vendor", 4, 874, 0, "Penjual Roti", [
		"Roti Senja masih hangat, Mas. Baru keluar dari oven.",
		"Baru turun dari kereta, ya? Selamat datang di Arunika."]],
	["Buyer", "standing", 3, 830, 0, "", []],
	["DrinkVendor", "vendor", 1, 1004, 0, "", []],
	["Officer", "officer", 5, 1184, 0, "Petugas", [
		"Selamat sore. Tiketnya sudah diperiksa di kereta, jadi silakan langsung.",
		"Pintu keluar ada di ujung timur. Ikuti saja papan petunjuknya."]],
	["GateOfficer", "officer", 5, 1320, 0, "", []],
	["Leaving", "walking", 6, 1428, 64, "", []],
]

var _blockout := false
var _slices := {}


func _init() -> void:
	var args := OS.get_cmdline_user_args()
	_blockout = "--blockout" in args
	if ResourceLoader.exists(DIR + "station_arunika.tscn") and not "--force" in args:
		print("Station scenes already exist; pass --force to rebuild them.")
		quit(1)
		return
	if not _blockout:
		for sheet in SHEETS:
			_load_slices(sheet)
	var ok := _save(_background(), "station_background")
	ok = _save(_interactables(), "station_interactables") and ok
	ok = _save(_npcs(), "station_npcs") and ok
	ok = _save(_station(), "station_arunika") and ok
	print("STATION=", "OK" if ok else "FAILED")
	quit(0 if ok else 1)


func _save(node: Node, file: String) -> bool:
	for child in node.find_children("*", "", true, false):
		# Children of instanced scenes already belong to their own scene.
		if child.owner == null:
			child.owner = node
	var packed := PackedScene.new()
	var error := packed.pack(node)
	if error == OK:
		error = ResourceSaver.save(packed, DIR + file + ".tscn")
	node.free()
	return error == OK


func _load_slices(sheet: String) -> void:
	var data: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(EXPORTS + sheet + ".json"))
	var texture := load(EXPORTS + sheet + ".png") as Texture2D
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


## A scenery piece standing on (x, bottom): art if built, else a placeholder block.
func _piece(parent: Node, piece: String, x: float, bottom: float, node_name: String) -> Node2D:
	var size: Vector2 = PIECES[piece][0]
	var at := Vector2(x, bottom)
	if _blockout:
		var block := _box(parent, node_name, Rect2(-size.x / 2.0, -size.y, size.x, size.y), PIECES[piece][1])
		block.position = at
		return block
	var sprite := _node(Sprite2D.new(), node_name, parent) as Sprite2D
	sprite.texture = _slices[piece][0]
	sprite.region_enabled = true
	sprite.region_rect = _slices[piece][1]
	sprite.centered = false
	sprite.offset = Vector2(-size.x / 2.0, -size.y)
	sprite.position = at
	return sprite


func _background() -> Node:
	var root := _node(Node2D.new(), "Background") as Node2D
	root.z_index = -10
	# name, scroll factor, blockout colour, top, height
	var layers := [["sky", 0.0, Color("c9a27a"), 0, 240], ["far", 0.2, Color("6c8c93"), 80, 112],
		["mid", 0.5, Color("5b6b58"), 96, 96]]
	for spec: Array in layers:
		var layer := _node(Parallax2D.new(), (spec[0] as String).capitalize(), root) as Parallax2D
		layer.scroll_scale = Vector2(spec[1], 1.0)
		layer.repeat_size = Vector2(512, 0)
		layer.repeat_times = 5
		if _blockout:
			_box(layer, "Block", Rect2(0, spec[3], 512 if spec[0] != "mid" else 300, spec[4]), spec[2])
		else:
			var sprite := _node(Sprite2D.new(), "Art", layer) as Sprite2D
			sprite.texture = load(EXPORTS + "station_background_%s.png" % spec[0])
			sprite.centered = false
	if not _blockout:
		var clouds := _node(Parallax2D.new(), "Clouds", root) as Parallax2D
		clouds.scroll_scale = Vector2(0.08, 1.0)
		clouds.repeat_size = Vector2(512, 0)
		clouds.repeat_times = 5
		clouds.autoscroll = Vector2(-3, 0)
		var art := _node(Sprite2D.new(), "Art", clouds) as Sprite2D
		art.texture = load(EXPORTS + "station_background_clouds.png")
		art.centered = false
		root.move_child(clouds, 1)
	return root


func _interactables() -> Node:
	var root := _node(Node2D.new(), "Interactables") as Node2D
	for spec: Array in EXAMINE:
		var point := _interactable(root, spec[0], spec[2], spec[3])
		point.position = Vector2(spec[1], FLOOR)
	return root


func _interactable(parent: Node, node_name: String, prompt: String, message: String) -> Interactable:
	var point := _node(Interactable.new(), node_name, parent) as Interactable
	point.collision_layer = 4
	point.collision_mask = 0
	point.monitoring = false
	point.prompt_text = prompt
	point.message = message
	var shape := _node(CollisionShape2D.new(), "Range", point) as CollisionShape2D
	var rectangle := RectangleShape2D.new()
	rectangle.size = Vector2(24, 28)
	shape.shape = rectangle
	shape.position = Vector2(0, -14)
	return point


## idle, walk and sit, four frames of 48x64 each, one row per person.
func _person_frames(row: int) -> SpriteFrames:
	var sheet := load(EXPORTS + "station_npcs.png") as Texture2D
	var frames := SpriteFrames.new()
	frames.remove_animation(&"default")
	var column := 0
	for spec: Array in [[&"idle", 4, 2.6], [&"walk", 4, 6.0], [&"sit", 4, 1.6]]:
		frames.add_animation(spec[0])
		frames.set_animation_speed(spec[0], spec[2])
		for i: int in spec[1]:
			var texture := AtlasTexture.new()
			texture.atlas = sheet
			texture.region = Rect2(column * 48, row * 64, 48, 64)
			frames.add_frame(spec[0], texture)
			column += 1
	return frames


func _npcs() -> Node:
	var root := _node(Node2D.new(), "NPCs") as Node2D
	root.z_index = -1
	var cache := {}
	for spec: Array in PEOPLE:
		var person := _node(Node2D.new(), spec[0], root) as Node2D
		person.set_script(load("res://scripts/characters/npc.gd"))
		person.set("kind", spec[1])
		person.set("walk_range", float(spec[4]))
		# Vendors and officers stand behind their counters, sitters on the bench seat.
		person.position = Vector2(spec[3], FLOOR)
		_shadow(person)
		if _blockout:
			_box(person, "Body", Rect2(-8, -46, 16, 46), Color("b0617a"))
		else:
			if not cache.has(spec[2]):
				cache[spec[2]] = _person_frames(spec[2])
			var sprite := _node(AnimatedSprite2D.new(), "Sprite", person) as AnimatedSprite2D
			sprite.sprite_frames = cache[spec[2]]
			sprite.position = Vector2(0, -32)
		if spec[5] != "":
			var talk := _interactable(person, "Talk", "Bicara", spec[6][0])
			talk.speaker_name = spec[5]
			talk.extra_lines = PackedStringArray((spec[6] as Array).slice(1))
	return root


func _ground(parent: Node) -> void:
	var body := _node(StaticBody2D.new(), "Ground", parent) as StaticBody2D
	var shapes := [["Floor", Vector2(WIDTH / 2.0, 216), Vector2(WIDTH, 48)],
		["LeftWall", Vector2(-8, 120), Vector2(16, 240)],
		["RightWall", Vector2(WIDTH + 8, 120), Vector2(16, 240)]]
	for spec: Array in shapes:
		var shape := _node(CollisionShape2D.new(), spec[0], body) as CollisionShape2D
		var rectangle := RectangleShape2D.new()
		rectangle.size = spec[2]
		shape.shape = rectangle
		shape.position = spec[1]
	# A luggage crate that can be jumped on but never blocks the way.
	var crate := _node(StaticBody2D.new(), "Crate", body) as StaticBody2D
	crate.position = Vector2(444, FLOOR)
	_piece(crate, "crate", 0, 0, "Art")
	var top := _node(CollisionShape2D.new(), "Top", crate) as CollisionShape2D
	var lid := RectangleShape2D.new()
	lid.size = Vector2(32, 8)
	top.shape = lid
	top.position = Vector2(0, -20)
	top.one_way_collision = true

	if _blockout:
		_box(body, "PlatformTop", Rect2(0, FLOOR, WIDTH, 16), Color("9b948a"))
		_box(body, "SafetyLine", Rect2(0, FLOOR + 2, WIDTH, 2), Color("e0b84a"))
		_box(body, "PlatformFace", Rect2(0, 208, WIDTH, 16), Color("5d574f"))
		_box(body, "Track", Rect2(0, 224, WIDTH, 16), Color("3a3532"))
		_box(body, "Rail", Rect2(0, 230, WIDTH, 2), Color("b5b9bd"))
		return
	var source := TileSetAtlasSource.new()
	source.texture = load(EXPORTS + "station_tileset.png")
	source.texture_region_size = Vector2i(16, 16)
	var tile_set := TileSet.new()
	tile_set.tile_size = Vector2i(16, 16)
	tile_set.add_source(source, 0)
	for i in 8:
		source.create_tile(Vector2i(i, 0))
	var tiles := _node(TileMapLayer.new(), "Tiles", body) as TileMapLayer
	tiles.tile_set = tile_set
	tiles.collision_enabled = false
	# Tiles 0-2 platform surface, 3-4 platform face, 5-7 track.
	for x in WIDTH / 16:
		tiles.set_cell(Vector2i(x, 12), 0, Vector2i(2 if x % 11 == 7 else x % 2, 0))
		tiles.set_cell(Vector2i(x, 13), 0, Vector2i(4 if x % 7 == 3 else 3, 0))
		tiles.set_cell(Vector2i(x, 14), 0, Vector2i(5 + x % 3, 0))


func _station() -> Node:
	var root := _node(Area.new(), "StationArunika") as Area
	root.bounds = Rect2(0, 0, WIDTH, 240)
	var background := (load(DIR + "station_background.tscn") as PackedScene).instantiate()
	_node(background, "Background", root)
	var scenery := _node(Node2D.new(), "Scenery", root) as Node2D
	scenery.z_index = -5
	for spec: Array in SCENERY:
		_piece(scenery, spec[0], spec[1], spec[2], spec[0])
	_ground(root)
	_node((load(DIR + "station_npcs.tscn") as PackedScene).instantiate(), "NPCs", root)
	# Counters are drawn after the people, so sellers stand behind them.
	var counters := _node(Node2D.new(), "Counters", root) as Node2D
	counters.z_index = -1
	_piece(counters, "bread_counter", 888, FLOOR, "BreadCounter")
	_piece(counters, "drink_counter", 1000, FLOOR, "DrinkCounter")
	_node((load(DIR + "station_interactables.tscn") as PackedScene).instantiate(), "Interactables", root)
	var exit := _node(ExitPoint.new(), "Exit", root) as ExitPoint
	exit.collision_layer = 0
	exit.collision_mask = 2
	exit.target_scene = "res://scenes/areas/raka_house/raka_house_placeholder.tscn"
	exit.done_flag = &"station_arunika_done"
	exit.position = Vector2(1512, FLOOR - 24)
	var shape := _node(CollisionShape2D.new(), "Shape", exit) as CollisionShape2D
	var rectangle := RectangleShape2D.new()
	rectangle.size = Vector2(16, 48)
	shape.shape = rectangle
	if not _blockout:
		_node(_effects(), "Effects", root)
	var spawns := _node(Node2D.new(), "SpawnPoints", root) as Node2D
	var start := _node(Marker2D.new(), "Start", spawns) as Marker2D
	start.position = Vector2(120, FLOOR)
	return root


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


func _flyer(parent: Node, node_name: String, frames: SpriteFrames, at: Vector2, velocity: Vector2) -> AnimatedSprite2D:
	var flyer := _node(AnimatedSprite2D.new(), node_name, parent) as AnimatedSprite2D
	flyer.sprite_frames = frames
	flyer.position = at
	flyer.set_script(load("res://scripts/world/flyer.gd"))
	flyer.set("velocity", velocity)
	flyer.set("to_x", float(WIDTH))
	return flyer


func _effects() -> Node:
	var root := _node(Node2D.new(), "Effects") as Node2D

	var glows := _node(Node2D.new(), "LampGlows", root) as Node2D
	glows.z_index = -4
	var number := 0
	for spec: Array in SCENERY:
		if spec[0] == "lamp":
			number += 1
			_glow(glows, "Glow%d" % number, Vector2(spec[1], spec[2] - 73.0), 22, Color(1.0, 0.78, 0.4, 0.5))

	# Slanting late sun between the roofs.
	var beams := _node(Node2D.new(), "SunBeams", root) as Node2D
	beams.z_index = 2
	number = 0
	for x: float in [220.0, 470.0, 760.0, 1060.0, 1250.0, 1460.0]:
		number += 1
		var beam := _node(Polygon2D.new(), "Beam%d" % number, beams) as Polygon2D
		var width := 34.0 + (number % 3) * 14.0
		# Bright along the middle, fading to nothing at both sides and toward the floor.
		beam.polygon = PackedVector2Array([Vector2(x, 0), Vector2(x + width / 2.0, 0), Vector2(x + width, 0),
			Vector2(x + width - 110.0, FLOOR), Vector2(x + width / 2.0 - 110.0, FLOOR), Vector2(x - 110.0, FLOOR)])
		beam.polygons = [PackedInt32Array([0, 1, 4, 5]), PackedInt32Array([1, 2, 3, 4])]
		var warm := Color(1.0, 0.82, 0.5, 0.085)
		var clear := Color(warm, 0.0)
		beam.vertex_colors = PackedColorArray([clear, warm, clear, clear, clear, clear])
		beam.material = _additive()
		beam.set_script(load("res://scripts/world/pulse.gd"))
		beam.set("amount", 0.35)
		beam.set("speed", 0.5)

	# Dust turning in the light.
	var motes := _node(CPUParticles2D.new(), "Motes", root) as CPUParticles2D
	motes.z_index = 2
	motes.position = Vector2(WIDTH / 2.0, 120)
	motes.amount = 140
	motes.lifetime = 9.0
	motes.preprocess = 9.0
	motes.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	motes.emission_rect_extents = Vector2(WIDTH / 2.0, 80)
	motes.direction = Vector2(-1, -0.2)
	motes.spread = 40.0
	motes.gravity = Vector2.ZERO
	motes.initial_velocity_min = 2.0
	motes.initial_velocity_max = 7.0
	motes.material = _additive()
	var fade := Gradient.new()
	fade.offsets = PackedFloat32Array([0.0, 0.3, 0.7, 1.0])
	fade.colors = PackedColorArray([Color(1, 0.9, 0.65, 0), Color(1, 0.9, 0.65, 0.75),
		Color(1, 0.9, 0.65, 0.6), Color(1, 0.9, 0.65, 0)])
	motes.color_ramp = fade

	var leaves := _node(Node2D.new(), "Leaves", root) as Node2D
	leaves.z_index = 2
	var leaf := _strip("leaf", Vector2i(5, 4), 6.0)
	for i in 12:
		var drifting := _flyer(leaves, "Leaf%d" % (i + 1), leaf,
			Vector2(60 + i * 127, 50 + (i * 47) % 120), Vector2(-(9 + i % 4 * 3), 5 + i % 3 * 2))
		drifting.set_script(load("res://scripts/world/falling_leaf.gd"))
		drifting.set("velocity", Vector2(-(9 + i % 4 * 3), 7 + i % 3 * 3))
		drifting.set("area_width", float(WIDTH))

	var birds := _node(Node2D.new(), "Birds", root) as Node2D
	birds.z_index = -8
	var bird := _strip("bird", Vector2i(9, 5), 7.0)
	for spec: Array in [[90, 38], [106, 46], [119, 35], [700, 52], [716, 60], [1210, 30]]:
		_flyer(birds, "Bird%d" % (birds.get_child_count() + 1), bird, Vector2(spec[0], spec[1]), Vector2(24, 0))

	var cat := _node(AnimatedSprite2D.new(), "Cat", root) as AnimatedSprite2D
	cat.z_index = -4
	cat.sprite_frames = _strip("cat", Vector2i(18, 12), 1.4)
	cat.autoplay = "default"
	# Asleep on the luggage crate.
	cat.position = Vector2(444, FLOOR - 30)
	return root
