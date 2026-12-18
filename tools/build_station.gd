extends "res://tools/area_builder.gd"
## Builds the Station Arunika scenes from the layout below.
##   godot --headless --path . --script res://tools/build_station.gd -- [--blockout] [--force]
## It overwrites the four station scenes, so it asks for --force once they exist:
## run it again after changing the layout, not after hand edits in the editor.

const DIR := "res://scenes/areas/station_arunika/"
const EXPORTS := "res://assets/environments/station_arunika/exports/"
const WIDTH := 1536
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
	["Bench", 700, "Lihat bangku", "Penuh bangkunya. Ya udah, berdiri aja."],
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

## Seller -> [prompt, item file, price].
const OFFERS := {
	"Vendor": ["Beli roti", "roti", 5000],
	"MegonoSeller": ["Beli nasi megono", "nasi_megono", 8000],
}

## Small talk. Each is lines said in turn by two people.
const CHATTER_PAIRS := [
	["Panas pol yo dino iki.", "Iyo, enake ngombe es."],
	["Wis mangan durung?", "Durung, pengin tauto."],
	["Sepure telat maneh?", "Ora, pas kok. Tumben."],
	["Balik kapan, Mas?", "Nunggu gajian sik, hehe."],
	["Anakmu wis kelas piro?", "Wis SMA. Cepet banget, yo."],
	["Lombok mundhak maneh.", "Walah, sambele dikurangi wae."],
	["Mengko mampir omah, yo.", "Siap. Teh angete ojo lali!"],
]
const CHATTER_ALONE := [
	"Aduh, sandalku mana tadi...",
	"Hmm, bau rotinya enak.",
	"Oleh-olehe ojo nganti lali.",
	"Sinyale ilang maneh, ik.",
]
const CHATTER_HAGGLING := [
	"Larang men, Bu? Kurangi sithik.",
	"Waduh, wis pas iki, Jeng.",
	"Tuku telu, telulas ewu yo?",
	"Yo wis, nggo langganan.",
]

const ANNOUNCEMENTS: PackedStringArray = [
	"Perhatian: barang bawaan mohon dijaga masing-masing.",
	"Loket melayani sampai sore. Siapkan uang pas.",
	"Harap berdiri di belakang garis kuning.",
]

## Who passes through once: see travellers.gd.
const TRAVELLERS := [
	[0, -30.0, 1566.0, 27.0, "Akhire tekan omah juga, Mas...", [372.0, 1040.0]],
	[1, 1566.0, -30.0, 24.0, "Ibu mesti seneng tak gawakke oleh-oleh.", [1150.0, 730.0, 280.0]],
	[2, -30.0, 1566.0, 20.0, "Alon-alon, sing penting tekan.", [230.0, 730.0, 1150.0]],
]
## [picture, pole x] of the festival pennants: they frame the bread stall and the way out.
const PENNANTS := [["umbul_a", 836], ["umbul_b", 954], ["umbul_b", 1120], ["umbul_a", 1432]]

## Palette colours of dark glass that lights up at night.
const TOWN_PANES: Array[Color] = [Color("3b4a66"), Color("5d6a80"), Color("4c576c"), Color("5f7394")]
const BOOTH_PANES: Array[Color] = [Color("8fb6bd"), Color("c4dcd6")]
## Left edge of each house in the town picture.
const TOWN_HOUSES := [0, 148, 255, 352, 480, 575, 726, 855, 964]
const SHINING := ["waiting_hall", "ticket_booth", "bread_stall", "drink_stall", "lamp"]
## [name, place, radius, strength] of every light that shines on people and walls at night.
const LIGHTS := [
	["Lamp1", Vector2(24, 121), 84, 1.35], ["Lamp2", Vector2(348, 121), 84, 0.95], ["Lamp3", Vector2(468, 121), 84, 1.35],
	["Lamp4", Vector2(816, 121), 84, 1.35], ["Lamp5", Vector2(1064, 121), 84, 1.35], ["Lamp6", Vector2(1352, 121), 84, 0.90],
	["Newsstand", Vector2(184, 150), 60, 0.90], ["Hall1", Vector2(584, 146), 76, 1.20], ["Hall2", Vector2(700, 146), 76, 1.20],
	["Bread", Vector2(888, 150), 66, 1.27], ["Drinks", Vector2(1000, 154), 60, 1.20], ["Tickets", Vector2(1184, 150), 76, 1.27],
	["Megono", Vector2(1350, 152), 66, 1.05], ["WayOut", Vector2(1480, 146), 76, 1.20],
]
const OLD_LAMP := "Lamp5"
## [left edge, width] of the puddles, where nobody stands.
const PUDDLES: Array[Vector2] = [Vector2(92, 46), Vector2(300, 38), Vector2(462, 54), Vector2(730, 40), Vector2(1036, 50), Vector2(1218, 44), Vector2(1420, 40)]

## Trunk x of the wide banyans.
const BANYANS := [236, 1244]
## [piece, trunk x]. Each one shades the platform beneath it.
const TREES := [["tree_a", 52], ["tree_b", 428], ["tree_a", 806], ["tree_b", 1086], ["tree_a", 1384]]

var _blockout := false


func _init() -> void:
	scenes = DIR
	exports = EXPORTS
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
			if spec[0] == "far":
				var air := ShaderMaterial.new()
				air.shader = load("res://shaders/environment/background_haze.gdshader") as Shader
				sprite.material = air
			elif spec[0] == "mid":
				sprite.material = _window_glow(TOWN_PANES, TOWN_HOUSES)
			else:
				_rect(layer, "SkyLight", Rect2(0, 0, 512, 240), "environment/sky_light").add_to_group(&"sky_light", true)
	if not _blockout:
		var clouds := _node(Parallax2D.new(), "Clouds", root) as Parallax2D
		clouds.scroll_scale = Vector2(0.08, 1.0)
		clouds.repeat_size = Vector2(512, 0)
		clouds.repeat_times = 5
		clouds.autoscroll = Vector2(-3, 0)
		clouds.add_to_group(&"clouds", true)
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
	# so the spot to stroke it lives here; the cat listens for it.
	var pet := _interactable(root, "PetCat", "Elus kucing", "Pus, pus... sini. Ih, alus banget bulumu.")
	pet.position = Vector2(444, FLOOR)
	return root


## Frames per second of each design's activity, in sheet row order.
const ACT_SPEEDS: Array[float] = [1.2, 2.5, 1.4, 1.0, 6.0, 1.2, 1.0, 2.5, 4.0,
		1.0, 3.0, 1.0, 1.2, 1.0, 3.5, 1.0, 1.0, 1.0, 1.4, 1.0, 1.0, 1.0]
## Sheet row only the cat visitor wears.
const VISITOR_ROW := 14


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
				cache[spec[2]] = _look(spec[2])
			var sprite := _node(AnimatedSprite2D.new(), "Sprite", person) as AnimatedSprite2D
			sprite.sprite_frames = cache[spec[2]]
			sprite.position = Vector2(0, -32)
		if spec[7] == "smoke":
			_smoke(person, "Smoke", Vector2(10, -33))
		if spec[5] != "":
			var offer: Array = OFFERS.get(spec[0], ["Bicara", "", 0])
			var talk := _interactable(person, "Talk", offer[0], spec[6][0], offer[1], offer[2])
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
	root.profile = load("res://resources/areas/station_arunika.tres")
	var background := (load(DIR + "station_background.tscn") as PackedScene).instantiate()
	_node(background, "Background", root)
	var scenery := _node(Node2D.new(), "Scenery", root) as Node2D
	scenery.z_index = -5
	for spec: Array in SCENERY:
		var piece := _piece(scenery, spec[0], spec[1], spec[2], spec[0])
		if spec[0] == "train" and not _blockout:
			piece.set_script(load("res://scripts/world/train.gd"))
		if spec[0] in SHINING and not _blockout:
			piece.material = _window_glow(BOOTH_PANES if spec[0] == "ticket_booth" else ([] as Array[Color]), [])
		if spec[0] == "batik_banner" and not _blockout:
			piece.material = _cloth(piece as Sprite2D, false)
	if not _blockout:
		for spec: Array in PENNANTS:
			var pennant := _plain(scenery, "umbul", spec[0], spec[1])
			# The pole, at the picture's left edge, stands on the given x.
			pennant.offset.x = -3.0
			pennant.material = _cloth(pennant, true)
		_plain(scenery, "MegonoStall", "megono_stall", 1350)
	_ground(root)
	if not _blockout:
		_wet_ground(root)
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
		var breeze := _wind(planting, 3.0, 24.0, 2.0)
		breeze.set_shader_parameter("base", 240.0)
		breeze.set_shader_parameter("wraps", true)
		planting.material = breeze
	var exit := _node(ExitPoint.new(), "Exit", root) as ExitPoint
	exit.collision_layer = 0
	exit.collision_mask = 2
	exit.target_scene = "res://scenes/areas/desa_pendek/desa_pendek.tscn"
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
		crowd.set("look", _look(VISITOR_ROW))
		var chatter := _node(Node2D.new(), "Chatter", root) as Node2D
		chatter.set_script(load("res://scripts/world/chatter.gd"))
		chatter.z_index = 4
		chatter.set("pairs", CHATTER_PAIRS)
		chatter.set("alone", CHATTER_ALONE)
		chatter.set("haggling", CHATTER_HAGGLING)
		var travellers := _node(Node2D.new(), "Travellers", root)
		travellers.set_script(load("res://scripts/world/travellers.gd"))
		var looks: Array[SpriteFrames] = []
		for row: int in [19, 20, 21]:
			looks.append(_look(row))
		travellers.set("looks", looks)
		travellers.set("roster", TRAVELLERS)
		var events := _node(Node2D.new(), "Events", root)
		events.set_script(load("res://scripts/world/station_events.gd"))
		events.set("announcements", ANNOUNCEMENTS)
		var sound := _node(Node.new(), "Sound", root)
		sound.set_script(load("res://scripts/world/station_audio.gd"))
		sound.set("music", load("res://assets/audio/station/music.wav"))
		sound.set("ambience", load("res://assets/audio/station/ambience.wav"))
	var spawns := _node(Node2D.new(), "SpawnPoints", root) as Node2D
	var start := _node(Marker2D.new(), "Start", spawns) as Marker2D
	start.position = Vector2(120, FLOOR)
	var back := _node(Marker2D.new(), "FromHouse", spawns) as Marker2D
	back.position = Vector2(1440, FLOOR)
	return root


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
	motes.add_to_group(&"dust", true)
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


## Damp stone and puddles, hidden until it rains.
func _wet_ground(root: Node) -> void:
	var wet := _node(Node2D.new(), "Wet", root) as Node2D
	var stone := _rect(wet, "Stone", Rect2(0, FLOOR, WIDTH, 16), "weather/wet_surface")
	stone.add_to_group(&"wet", true)
	stone.visible = false
	for i in PUDDLES.size():
		var puddle := _rect(wet, "Puddle%d" % (i + 1), Rect2(PUDDLES[i].x, FLOOR + 3.0, PUDDLES[i].y, 9), "environment/water_reflection")
		# Above the people, who are mirrored in it.
		puddle.z_index = 2
		puddle.add_to_group(&"wet", true)
		puddle.visible = false


## Bulbs on a wire, lit windows, steam and pigeons. The pools of light under the lamps are
## the lamps' own light now (local_light.gd), not painted discs.
func _details(root: Node) -> void:
	var number := 0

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

	var lights := _node(Node2D.new(), "Lights", root) as Node2D
	for spec: Array in LIGHTS:
		var light := (load("res://scenes/objects/local_light.tscn") as PackedScene).instantiate() as PointLight2D
		_node(light, spec[0], lights)
		light.position = spec[1]
		light.texture_scale = spec[2] / 64.0
		light.set("strength", spec[3])
		light.set("flickers", spec[0] == OLD_LAMP)
		if String(spec[0]).begins_with("Lamp"):
			light.set("shaft", 0.5)
			light.set("glow", 0.3)
			light.set("shaft_length", FLOOR + 2.0 - float(spec[1].y))
			light.set("shaft_width", float(spec[2]) * 0.8)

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
	_dust(root)


func _look(row: int) -> SpriteFrames:
	return _person_frames(EXPORTS + "station_npcs.png", row, ACT_SPEEDS[row])
