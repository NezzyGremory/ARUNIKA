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
const SHEETS: Array[String] = ["station_buildings", "station_props", "station_signage", "station_extras", "station_trees"]

## name -> [size, blockout colour]. Art slices in Aseprite use the same names and sizes.
const PIECES := {
	"tree_a": [Vector2(96, 140), Color("3f6b46")],
	"tree_b": [Vector2(96, 140), Color("6b6b3f")],
	"becak": [Vector2(56, 40), Color("4f8a86")],
	"bicycle": [Vector2(36, 26), Color("b5544c")],
	"luggage": [Vector2(30, 22), Color("7e4238")],
	"newsstand": [Vector2(48, 56), Color("7a5636")],
	"batik_banner": [Vector2(20, 52), Color("3f4f6e")],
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
	["batik_banner", 505, 160], ["batik_banner", 776, 160],
	["bicycle", 520, 192], ["luggage", 208, 192], ["newsstand", 92, 192], ["becak", 1462, 192],
]

## [node name, x, prompt, text]
const EXAMINE := [
	["Train", 164, "Lihat kereta", "Ini kereta yang bawa gua pulang. Bentar lagi juga jalan lagi."],
	["InfoBoard", 392, "Baca papan", "'Selamat datang di Stasiun Arunika.' Hehe, disambut papan doang."],
	["ScheduleBoard", 560, "Periksa jadwal", "Keretanya cuma dikit sehari. Yang terakhir berangkat sebelum maghrib."],
	["Clock", 640, "Lihat jam", "Baru jam empat lewat dikit. Sorenya masih anget."],
	["TrashBin", 752, "Periksa", "Bungkus Roti A numpuk. Laku banget kayaknya."],
	["DisplayCase", 944, "Lihat etalase", "Rotinya masih ngebul. Wanginya bikin laper."],
	["TicketInfo", 1112, "Baca informasi", "'Antre di loket, siapkan uang pas.' Dari dulu ya gitu."],
	["DirectionSign", 1400, "Baca petunjuk", "Keluar lewat timur. Naik angkot, terus jalan dikit nyampe kampung."],
]

## [node name, kind, sheet row, x, faces left, speaker, lines, activity]
## People who chat stand about 26 px apart and face each other.
const PEOPLE := [
	["PassengerA", "standing", 0, 168, false, "", [], "smoke"],
	["PassengerB", "sitting", 1, 256, false, "", [], "phone"],
	["PassengerC", "standing", 2, 310, false, "", [], ""],
	["Leaving", "standing", 13, 336, true, "", [], ""],
	["Student", "standing", 7, 540, false, "", [], ""],
	["WaiterC", "standing", 9, 566, true, "", [], ""],
	["WaiterA", "sitting", 3, 604, false, "", [], "read"],
	["WaiterB", "sitting", 6, 700, false, "", [], "newspaper"],
	["Sweeper", "standing", 8, 780, false, "", [], "sweep"],
	["Buyer", "standing", 10, 838, false, "", [], "haggle"],
	["Vendor", "vendor", 4, 874, true, "Penjual Roti", [
		"Roti A anget, Mas! Baru mentas dari oven, limang ewu wae. Arep?",
		"Siap, Mas. Iki rotine. Baru turun sepur, to? Ati-ati di jalan, ya."], "fan"],
	["DrinkVendor", "vendor", 11, 1004, false, "", [], ""],
	["Traveller", "standing", 15, 1100, false, "", [], ""],
	["Elder", "standing", 16, 1126, true, "", [], ""],
	["Officer", "officer", 5, 1184, false, "Petugas", [
		"Sore, Mas. Tiketnya udah dicek di kereta tadi, langsung aja.",
		"Pintu keluarnya di ujung timur. Ikutin papannya aja, ya."], ""],
	["GateOfficer", "officer", 12, 1262, false, "", [], "watch"],
	["Greeter", "standing", 17, 1404, true, "", [], ""],
	["MegonoSeller", "vendor", 18, 1350, false, "Bu Warung", [
		"Monggo, Mas. Sego megono anget, wolung ewu wae. Arep po ra?",
		"Siji ya, Mas. Iki, matur nuwun."], "fan"],
]

## Trunk x of the wide banyans.
const BANYANS := [236, 1244]
## [piece, trunk x]. Each one shades the platform beneath it.
const TREES := [["tree_a", 52], ["tree_b", 428], ["tree_a", 806], ["tree_b", 1086], ["tree_a", 1384]]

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
		var town: bool = spec[0] != "sky"
		layer.repeat_size = Vector2(1024 if town else 512, 0)
		layer.repeat_times = 3 if town else 5
		if _blockout:
			_box(layer, "Block", Rect2(0, spec[3], 512 if spec[0] != "mid" else 300, spec[4]), spec[2])
		else:
			var sprite := _node(Sprite2D.new(), "Art", layer) as Sprite2D
			sprite.texture = load(EXPORTS + ("station_city_%s.png" if town else "station_background_%s.png") % spec[0])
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
	# The cat on its crate, within reach from the platform below. Effects never collide,
	# so the spot to stroke it lives here and passes the word on.
	var pet := _interactable(root, "PetCat", "Elus kucing", "Pus, pus... sini. Ih, alus banget bulumu.")
	pet.position = Vector2(444, FLOOR)
	pet.set_meta("tells", NodePath("../../Effects/Cat"))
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


## Frames per second of each design's activity, in sheet row order.
const ACT_SPEEDS: Array[float] = [1.2, 2.5, 1.4, 1.0, 6.0, 1.2, 1.0, 2.5, 4.0,
		1.0, 3.0, 1.0, 1.2, 1.0, 3.5, 1.0, 1.0, 1.0, 1.4, 1.0, 1.0, 1.0]
## Sheet row only the cat visitor wears.
const VISITOR_ROW := 14


## idle, walk, sit and act, four frames of 48x64 each, one row per person.
func _person_frames(row: int) -> SpriteFrames:
	var sheet := load(EXPORTS + "station_npcs.png") as Texture2D
	var frames := SpriteFrames.new()
	frames.remove_animation(&"default")
	var column := 0
	for spec: Array in [[&"idle", 4, 2.6], [&"walk", 4, 6.0], [&"sit", 4, 1.6], [&"act", 4, ACT_SPEEDS[row]]]:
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
		person.set("face_left", spec[4])
		person.set("activity", StringName(spec[7]))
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
		if spec[7] == "smoke":
			_smoke(person, "Smoke", Vector2(10, -33))
		if spec[5] != "":
			var talk := _interactable(person, "Talk", "Bicara", spec[6][0])
			if spec[0] == "MegonoSeller":
				talk.prompt_text = "Beli nasi megono"
				talk.set_meta("sells", "nasi_megono")
				talk.set_meta("price", 8000)
			if spec[0] == "Vendor":
				talk.prompt_text = "Beli roti"
				talk.set_meta("sells", "roti")
				talk.set_meta("price", 5000)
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
		var piece := _piece(scenery, spec[0], spec[1], spec[2], spec[0])
		if spec[0] == "train" and not _blockout:
			piece.set_script(load("res://scripts/world/train.gd"))
	if not _blockout:
		_plain(scenery, "MegonoStall", "megono_stall", 1350)
	_ground(root)
	_node((load(DIR + "station_npcs.tscn") as PackedScene).instantiate(), "NPCs", root)
	# Counters are drawn after the people, so sellers stand behind them.
	var counters := _node(Node2D.new(), "Counters", root) as Node2D
	counters.z_index = -1
	_piece(counters, "bread_counter", 888, FLOOR, "BreadCounter")
	_piece(counters, "drink_counter", 1000, FLOOR, "DrinkCounter")
	if not _blockout:
		_plain(counters, "MegonoCounter", "megono_counter", 1350)
	if not _blockout:
		# Over the floor tiles, under everyone's feet.
		var shadows := _node(Node2D.new(), "Shadows", root)
		shadows.set_script(load("res://scripts/world/cast_shadows.gd"))
	_node((load(DIR + "station_interactables.tscn") as PackedScene).instantiate(), "Interactables", root)
	if not _blockout:
		var front := _node(Parallax2D.new(), "Foreground", root) as Parallax2D
		front.z_index = 5
		front.scroll_scale = Vector2(1.25, 1.0)
		front.repeat_size = Vector2(1024, 0)
		front.repeat_times = 5
		var planting := _node(Sprite2D.new(), "Art", front) as Sprite2D
		planting.texture = load(EXPORTS + "station_front.png")
		planting.centered = false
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
	if not _blockout:
		var crowd := _node(Node2D.new(), "Crowd", root)
		crowd.set_script(load("res://scripts/world/crowd.gd"))
		crowd.set("look", _person_frames(VISITOR_ROW))
		var chatter := _node(Node2D.new(), "Chatter", root) as Node2D
		chatter.set_script(load("res://scripts/world/chatter.gd"))
		chatter.z_index = 4
		var travellers := _node(Node2D.new(), "Travellers", root)
		travellers.set_script(load("res://scripts/world/travellers.gd"))
		var looks: Array[SpriteFrames] = []
		for row: int in [19, 20, 21]:
			looks.append(_person_frames(row))
		travellers.set("looks", looks)
		var events := _node(Node2D.new(), "Events", root)
		events.set_script(load("res://scripts/world/station_events.gd"))
		var sound := _node(Node.new(), "Sound", root)
		sound.set_script(load("res://scripts/world/station_audio.gd"))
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
			_glow(glows, "Glow%d" % number, Vector2(spec[1], spec[2] - 73.0), 22, Color(1.0, 0.82, 0.5, 0.2))

	var trees := _node(Node2D.new(), "Trees", root) as Node2D
	trees.z_index = -6
	number = 0
	for spec: Array in TREES:
		number += 1
		var tree := _piece(trees, spec[0], spec[1], FLOOR, "Tree%d" % number)
		if not _blockout:
			tree.material = _wind(tree as Sprite2D, 40.0, 140.0, 5.0)

	number = 0
	for x: int in BANYANS:
		number += 1
		var banyan := _plain(trees, "Beringin%d" % number, "banyan", x)
		banyan.material = _wind(banyan, 35.0, 152.0, 6.0)

	# Where leaf shade falls. People walking into it darken; the patches themselves are not
	# drawn, since Shadows lays down each tree's real outline.
	var shade := _node(Node2D.new(), "GroundShadows", root) as Node2D
	shade.set_script(load("res://scripts/world/tree_shade.gd"))
	number = 0
	var shaded := BANYANS.duplicate()
	for spec: Array in TREES:
		shaded.append(spec[1])
	for x: int in shaded:
		number += 1
		var patch := _node(Sprite2D.new(), "Shade%d" % number, shade) as Sprite2D
		patch.texture = load(EXPORTS + "tree_shade.png")
		patch.centered = false
		patch.offset = Vector2(-60, 0)
		patch.position = Vector2(x, FLOOR)
		patch.visible = false

	# Dust turning in the light.
	var motes := _node(CPUParticles2D.new(), "Motes", root) as CPUParticles2D
	motes.z_index = 2
	motes.position = Vector2(WIDTH / 2.0, 120)
	motes.amount = 28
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
	cat.sprite_frames = _tagged("cat", Vector2i(26, 19), {"sleep": [0, 4, 2.0], "sit": [4, 4, 3.0],
		"lick": [8, 4, 5.0], "stretch": [12, 4, 3.0]})
	cat.set_script(load("res://scripts/world/station_cat.gd"))
	# On the luggage crate.
	cat.position = Vector2(444, FLOOR - 33)
	_details(root)
	return root


## Leaves above crown_from sway with the wind.
func _wind(tree: Sprite2D, crown_from: float, tree_height: float, bend: float) -> ShaderMaterial:
	var material := ShaderMaterial.new()
	material.shader = load(AMBIENCE + "wind.gdshader") as Shader
	material.set_shader_parameter("crown_from", crown_from)
	material.set_shader_parameter("tree_height", tree_height)
	material.set_shader_parameter("bend", bend)
	if tree.region_enabled:
		var wide := float(tree.texture.get_width())
		material.set_shader_parameter("columns", Vector2(tree.region_rect.position.x, tree.region_rect.end.x) / wide)
	return material


## A whole picture standing on the platform at x.
func _plain(parent: Node, node_name: String, file: String, x: float) -> Sprite2D:
	var sprite := _node(Sprite2D.new(), node_name, parent) as Sprite2D
	sprite.texture = load(EXPORTS + file + ".png") as Texture2D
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


## Lamp pools, bulbs on a wire, lit windows, steam and pigeons.
func _details(root: Node) -> void:
	var pools := _node(Node2D.new(), "LightPools", root) as Node2D
	var number := 0
	for spec: Array in SCENERY:
		if spec[0] == "lamp":
			number += 1
			var pool := _glow(pools, "Pool%d" % number, Vector2(spec[1], FLOOR + 3.0), 36, Color(1.0, 0.8, 0.45, 0.08))
			pool.scale = Vector2(1.0, 0.2)

	var strings := _node(Node2D.new(), "StringLights", root) as Node2D
	strings.z_index = -4
	var bulb := 0
	# Strung from one lamp post to the next, where no shop sign is behind them.
	for span: Array in [[348.0, 468.0, 118.0]]:
		var wire := _node(Line2D.new(), "Wire", strings) as Line2D
		wire.width = 1.0
		wire.default_color = Color("3a3040")
		for i in 13:
			var t := i / 12.0
			var point := Vector2(lerpf(span[0], span[1], t), span[2] + 12.0 * 4.0 * t * (1.0 - t))
			wire.add_point(point)
			if i % 2 == 1:
				bulb += 1
				_box(strings, "Bulb%d" % bulb, Rect2(point.x - 1.0, point.y + 1.0, 2, 3), Color("ffe6a0"))
				_glow(strings, "Halo%d" % bulb, point + Vector2(0, 2), 7, Color(1.0, 0.82, 0.45, 0.18))

	var windows := _node(Node2D.new(), "WindowGlows", root) as Node2D
	windows.z_index = -4
	number = 0
	for at: Vector2 in [Vector2(520, 149), Vector2(576, 149), Vector2(704, 149), Vector2(760, 149),
			Vector2(1184, 154), Vector2(888, 148)]:
		number += 1
		_glow(windows, "Window%d" % number, at, 24, Color(1.0, 0.76, 0.4, 0.1))

	_smoke(root, "Steam", Vector2(944, 162))
	_smoke(root, "Steam2", Vector2(866, 150))

	var pigeons := _node(Node2D.new(), "Pigeons", root) as Node2D
	var frames := _tagged("pigeon", Vector2i(11, 9), {"peck": [0, 2, 2.5], "walk": [2, 1, 6.0], "fly": [3, 2, 10.0]})
	frames.add_frame(&"walk", frames.get_frame_texture(&"peck", 0))
	number = 0
	for x: float in [284.0, 398.0, 660.0, 1040.0, 1150.0, 1376.0]:
		number += 1
		var pigeon := _node(AnimatedSprite2D.new(), "Pigeon%d" % number, pigeons) as AnimatedSprite2D
		pigeon.sprite_frames = frames
		pigeon.position = Vector2(x, FLOOR - 4)
		pigeon.set_script(load("res://scripts/world/pigeon.gd"))
