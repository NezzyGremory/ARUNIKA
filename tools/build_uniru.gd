extends "res://tools/area_builder.gd"
## Builds the street of Universitas Arunika and GARKA: four reusable parts (gate, buildings,
## coffee house, planting) and the area that puts them together.
##   godot --headless --path . --script res://tools/build_uniru.gd -- [--force]

const DIR := "res://scenes/areas/uniru/"
const ART := "res://assets/environments/"
const STATION_EXPORTS := ART + "station_arunika/exports/"
const STUDENTS := "res://assets/characters/mahasiswa/exports/mahasiswa.png"
const STATION_PEOPLE := STATION_EXPORTS + "station_npcs.png"
const SOUND := "res://assets/audio/desa_pendek/"
const NPC := "res://scripts/characters/npc.gd"
const WALKER := "res://scripts/characters/walker.gd"
const WIDTH := 2112

## Where the parts stand: the middle of each.
const GATE := 690.0
const CAFE := 1250.0
## Glass that lights up when evening comes.
const PANES: Array[Color] = [Color("3f6296"), Color("5a88bc"), Color("2f4874")]

## The boundary: [slice, centre x]. Pieces are 64 wide and meet without a gap.
const BOUNDARY := [["tembok", 32], ["tembok", 96], ["pagar_besi", 160], ["pagar_besi", 224], ["pagar_besi", 288],
	["pagar_besi", 924], ["pagar_besi", 988], ["pagar_besi", 1052], ["pagar_besi", 1116],
	["tembok", 1434], ["tembok", 1498], ["tembok", 1562], ["tembok", 1626],
	["pagar_besi", 1710], ["pagar_besi", 1774], ["pagar_besi", 1838], ["pagar_besi", 1902], ["pagar_besi", 2086]]
const PILLARS := [128.0, 1668.0, 1944.0, 2044.0]
## Shade trees on the pavement: [slice, x]. Those behind the boundary: [slice, x, height above it]
const STREET_TREES := [["trembesi", 126], ["mahoni", 306], ["trembesi", 1006]]
const GARDEN_TREES := [["tanjung", 30, 12], ["ketapang", 196, 14], ["tabebuya", 252, 10], ["pucuk_merah", 416, 20], ["pucuk_merah", 560, 20],
	["ketapang", 792, 18], ["pucuk_merah", 900, 14], ["tabebuya", 956, 12], ["mahoni", 1108, 8], ["mahoni", 1390, 6], ["trembesi", 1520, 6],
	["ketapang", 1664, 12], ["tabebuya", 1742, 12], ["trembesi", 1852, 6], ["pucuk_merah", 1962, 16], ["pucuk_merah", 2026, 16], ["tanjung", 2078, 10]]
## Low planting along the boundary: [slice, x, sways]
const BEDS := [["semak_b", 330], ["pagar_bunga", 160], ["pagar_bunga", 288],
	["pakis", 908], ["hamparan_bunga", 950], ["pagar_bunga", 1052],
	["pagar_hidup", 1434], ["pagar_hidup", 1498], ["pagar_hidup", 1562], ["pagar_hidup", 1626],
	["pagar_bunga", 1710], ["hamparan_bunga", 1774], ["pagar_bunga", 1902], ["pakis", 1926]]
const LAMPS := [445.0, 911.0, 1411.0, 1759.0]
## Things on the pavement: [slice, x]
const PROPS := [["parkir_sepeda", 57], ["halte", 214], ["kerucut", 474], ["kerucut", 528], ["bangku_taman", 962], ["papan_info", 1054],
	["rambu_jalan", 1652], ["papan_arah", 1702], ["rambu_parkir", 1796], ["motor_merah", 1838], ["motor_putih", 1898], ["tong_pilah", 2080]]
## Standing and sitting people: [name, sheet row, x, height above the pavement, kind, faces left, busy]
const PEOPLE := [
	["Halte1", 3, 190, 0, "sitting", false, ""], ["Halte2", 2, 258, 0, "standing", true, "phone"],
	["Pagi1", 0, 506, 10, "standing", false, "phone"], ["Pagi2", 1, 531, 10, "standing", true, "act"],
	["Dosen", 10, 832, 6, "standing", false, "act"], ["Mahasiswa1", 4, 856, 6, "standing", true, "act"],
	["Bangku1", 5, 950, 0, "sitting", false, ""], ["Bangku2", 11, 976, 0, "sitting", true, "act"],
]
## People who walk by for as long as the place exists: [name, row, x, y, pace, stops, company]
const WALKERS := [
	["Jalan1", 0, 620, 201, 22.0, [[2110, 6.0, "idle", true], [-60, 9.0, "idle", false]], "Jalan2"],
	["Jalan2", 3, 594, 203, 22.0, [[2084, 6.0, "idle", true], [-86, 9.0, "idle", false]], "Jalan1"],
	["Jalan3", 6, 1380, 202, 19.0, [[1160, 5.0, "act", false], [-60, 14.0, "idle", false], [2110, 7.0, "idle", true]], ""],
	["Jalan4", 4, 1900, 200, 25.0, [[-60, 12.0, "idle", false], [2110, 4.0, "idle", true]], ""],
]
## The tiles of the street: what to lay, by the hundred, in each of the three rows.
const PAVING := [0, 1, 0, 1, 2, 0, 1, 3, 1, 0, 2, 1, 0, 4, 1, 0]
const ROAD := [0, 1, 2, 0, 3, 1, 0, 2, 1, 4, 0, 1, 2, 0, 7, 1]


func _init() -> void:
	scenes = DIR
	if ResourceLoader.exists(DIR + "university_arunika.tscn") and not "--force" in OS.get_cmdline_user_args():
		print("UNIRU already exists; pass --force to rebuild it.")
		quit(1)
		return
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(DIR))
	for sheet: String in ["shared/exports/pohon", "shared/exports/tanaman", "shared/exports/properti", "uniru/exports/gerbang", "uniru/exports/gedung", "garka/exports/garka"]:
		exports = ART
		_load_slices(sheet)
	var ok := _save(_gate(), "campus_gate") and _save(_buildings(), "campus_building") \
			and _save(_cafe(), "garka_cafe") and _save(_planting(), "campus_vegetation") and _tiles()
	ok = ok and _save(_street(), "university_arunika")
	print("UNIRU=", "OK" if ok else "FAILED")
	quit(0 if ok else 1)


func _student(row: int) -> SpriteFrames:
	return _person_frames(STUDENTS, row, 2.4)


## A part of the place, read back as the scene it was saved as.
func _part(parent: Node, file: String, part_name: String, at := Vector2.ZERO, z := 0) -> Node2D:
	var part := (load(DIR + file + ".tscn") as PackedScene).instantiate() as Node2D
	_node(part, part_name, parent)
	part.position = at
	part.z_index = z
	return part


func _shine() -> ShaderMaterial:
	return _window_glow([] as Array[Color], [])


## Origin: the middle of the name wall, on the pavement.
func _gate() -> Node:
	var root := _node(Node2D.new(), "CampusGate")
	var glow := _shine()
	_slice(root, "daun_gerbang", -134, -1, "DaunKiri").z_index = -1
	_slice(root, "pos_dalam", -304, 0, "PosDalam")
	var guard := _person(root, "Satpam", _person_frames(STATION_PEOPLE, 5, 2.4), -288, NPC)
	guard.position.y = -4
	guard.set("kind", "officer")
	guard.set("activity", &"act")
	guard.get_node("Shadow").free()
	_slice(root, "pos", -304, 0, "Pos").material = glow
	_slice(root, "gapura", 0, 0, "Gapura").material = glow
	# The boom turns about the top of its post.
	_slice(root, "palang_tiang", -226, 0, "PalangTiang")
	var arm := _slice(root, "palang_lengan", -222, -22, "PalangLengan")
	arm.offset = Vector2(0, -4)
	for x: float in [-362.0, 190.0]:
		_slice(root, "pilar", x, 0, "Pilar%d" % int(x))
		_slice(root, "lentera", x, -88, "Lentera%d" % int(x)).material = glow
	var lights := _node(Node2D.new(), "Lights", root)
	for spec: Array in [["PosLamp", Vector2(-304, -66), 54, 0.9], ["NameLeft", Vector2(-40, -40), 60, 0.8], ["NameRight", Vector2(40, -40), 60, 0.8], ["Arch", Vector2(0, -120), 62, 0.7]]:
		_lamp(lights, spec[0], spec[1], spec[2], spec[3])
	return root


## Origin: the foot of the main building's middle. It lies behind the street, so the area
## hangs it in a layer that moves a little slower.
func _buildings() -> Node:
	var root := _node(Node2D.new(), "CampusBuilding")
	var glow := _window_glow(PANES, [])
	_slice(root, "gedung_b", 457, 0, "GedungKuliah").material = glow
	_slice(root, "gedung", 0, 0, "GedungUtama").material = glow
	var second := _slice(root, "gedung_b", 1160, 0, "GedungKuliah2")
	second.flip_h = true
	second.material = glow
	return root


## Origin: the middle of the front, on the pavement.
func _cafe() -> Node:
	var root := _node(Node2D.new(), "GarkaCafe")
	var glow := _shine()
	_slice(root, "garka_dalam", 0, 0, "RuangDalam").material = glow
	var inside := _node(Node2D.new(), "Pengunjung", root)
	var left := -152.0
	# Name, row, place in the room, height, kind, faces left, busy.
	var barista := _guest(inside, ["Barista", 9, left + 100, -22, "vendor", false, "act"])
	barista.get_node("Shadow").free()
	_slice(inside, "garka_bar", left + 62, -12, "Bar")
	_guest(inside, ["Pembeli", 5, left + 138, -8, "standing", true, "act"])
	for x: float in [left + 190, left + 238]:
		_slice(inside, "kursi", x, -9, "Kursi%d" % int(x)).flip_h = x > left + 200
	_guest(inside, ["Laptop", 7, left + 192, -9, "sitting", false, "act"])
	_guest(inside, ["Rumpi", 11, left + 236, -9, "sitting", true, "act"])
	_slice(inside, "garka_meja", left + 214, -8, "Meja")
	_slice(root, "garka_muka", 0, 0, "Muka").material = glow
	# Outside the door.
	_slice(root, "papan_menu", -66, 1, "PapanMenu")
	_slice(root, "pot_tinggi", -132, 0, "PotKiri")
	_slice(root, "pot_kotak", 128, 0, "PotKanan")
	_slice(root, "papan_gantung", 196, 0, "PapanGantung")
	# The terrace: a table and two chairs under each umbrella.
	var terrace := _node(Node2D.new(), "Teras", root)
	for spec: Array in [[258.0, 8, 3], [348.0, 1, 4]]:
		var x: float = spec[0]
		var near := _slice(terrace, "kursi", x - 27, 0, "KursiKiri%d" % int(x))
		near.z_index = -1
		var far := _slice(terrace, "kursi", x + 27, 0, "KursiKanan%d" % int(x))
		far.flip_h = true
		far.z_index = -1
		_guest(terrace, ["Tamu%dA" % int(x), spec[1], x - 25, 0, "sitting", false, "act" if spec[1] == 8 else ""])
		_guest(terrace, ["Tamu%dB" % int(x), spec[2], x + 25, 0, "sitting", true, ""])
		_slice(terrace, "payung", x, 0, "Payung%d" % int(x))
	var lights := _node(Node2D.new(), "Lights", root)
	for spec: Array in [["Bar", Vector2(left + 60, -74), 62, 1.0], ["Room", Vector2(left + 150, -74), 70, 1.0], ["Tables", Vector2(left + 220, -74), 62, 1.0],
			["Sign", Vector2(-14, -130), 80, 0.8], ["Terrace", Vector2(300, -70), 84, 0.9]]:
		_lamp(lights, spec[0], spec[1], spec[2], spec[3])
	# Warmth that can be seen through the glass even at noon.
	var warm := _glow(root, "Hangat", Vector2(left + 136, -62), 96, Color(1.0, 0.72, 0.36, 0.16))
	warm.scale = Vector2(1.25, 0.5)
	return root


func _guest(parent: Node, spec: Array) -> Node2D:
	var guest := _person(parent, spec[0], _student(spec[1]), spec[2], NPC)
	guest.position.y = spec[3]
	guest.set("kind", spec[4])
	guest.set("face_left", spec[5])
	guest.set("activity", StringName(spec[6]))
	return guest


## Origin: the left end of the street, on the pavement.
func _planting() -> Node:
	var root := _node(Node2D.new(), "CampusVegetation")
	var garden := _node(Node2D.new(), "Taman", root) as Node2D
	garden.z_index = -3
	for i in GARDEN_TREES.size():
		_tree(garden, GARDEN_TREES[i][0], GARDEN_TREES[i][1], -GARDEN_TREES[i][2], "%s%d" % [GARDEN_TREES[i][0], i + 1], i)
	var beds := _node(Node2D.new(), "Petak", root) as Node2D
	for i in BEDS.size():
		var bed := _slice(beds, BEDS[i][0], BEDS[i][1], 1, "%s%d" % [BEDS[i][0], i + 1])
		if BEDS[i][0] in ["rumput_hias", "pakis", "hamparan_bunga"]:
			bed.material = _wind(bed, 4.0, 30.0, 1.6)
	for x: float in [1434.0, 1562.0]:
		var vine := _slice(beds, "sulur", x, -28, "Sulur%d" % int(x))
		vine.z_index = -1
	var street := _node(Node2D.new(), "Jalan", root) as Node2D
	street.z_index = 1
	for i in STREET_TREES.size():
		_tree(street, STREET_TREES[i][0], STREET_TREES[i][1], 0, "Pohon%d" % (i + 1), i + 20)
	for i in STREET_TREES.size():
		for side: float in [-14.0, 15.0]:
			_slice(street, "rumpun", STREET_TREES[i][1] + side, 2, "Rumpun%d_%d" % [i + 1, int(side)])
	return root


func _tree(parent: Node, slice: String, x: float, y: float, node_name: String, turn: int) -> void:
	var tree := _slice(parent, slice, x, y, node_name)
	tree.flip_h = turn % 2 == 1
	var high: float = _slices[slice][1].size.y
	tree.material = _wind(tree, high * (0.1 if slice == "pucuk_merah" else 0.42), high, 2.0 if slice == "pucuk_merah" else high / 42.0)
	(tree.material as ShaderMaterial).set_shader_parameter("phase", fmod(turn * 1.7, 5.0))


func _tiles() -> bool:
	var tiles := TileSet.new()
	tiles.tile_size = Vector2i(16, 16)
	var source := TileSetAtlasSource.new()
	source.texture = load(ART + "shared/exports/ubin.png")
	source.texture_region_size = Vector2i(16, 16)
	for row in 3:
		for column in 8:
			source.create_tile(Vector2i(column, row))
	tiles.add_source(source, 0)
	return ResourceSaver.save(tiles, DIR + "street_tiles.tres") == OK


func _street() -> Node:
	var root := _node(Area.new(), "UniversityArunika") as Area
	root.bounds = Rect2(0, 0, WIDTH, 240)
	root.profile = load("res://resources/areas/uniru.tres")
	_background(root)
	_courtyard(root)
	var boundary := _node(Node2D.new(), "Boundary", root) as Node2D
	boundary.z_index = -6
	for i in BOUNDARY.size():
		_slice(boundary, BOUNDARY[i][0], BOUNDARY[i][1], FLOOR, "%s%d" % [BOUNDARY[i][0], i + 1])
	for x: float in PILLARS:
		_slice(boundary, "pilar", x, FLOOR, "Pilar%d" % int(x))
	for spec: Array in [["GerbangSampingKiri", 1974.0, false], ["GerbangSampingKanan", 2014.0, true]]:
		_slice(boundary, "daun_gerbang", spec[1], FLOOR, spec[0]).flip_h = spec[2]
	_slice(boundary, "spanduk", 59, FLOOR - 37.0, "Spanduk")
	_part(root, "campus_vegetation", "Vegetation", Vector2(0, FLOOR), -5)
	_part(root, "campus_gate", "Gate", Vector2(GATE, FLOOR), -5)
	_part(root, "garka_cafe", "Cafe", Vector2(CAFE, FLOOR), -5)
	_props(root)
	_ground(root)
	_people(root)
	var shadows := _node(Node2D.new(), "Shadows", root)
	shadows.set_script(load("res://scripts/world/cast_shadows.gd"))
	shadows.set("minimum_strength", 0.7)
	shadows.set("parts", PackedStringArray(["Boundary", "Gate", "Cafe", "Cafe/Teras", "Vegetation/Jalan", "Vegetation/Petak", "Props"]))
	root.move_child(shadows, root.get_node("Ground").get_index() + 1)
	_air(root)
	_add_dust(root)
	_sound(root)
	# Fillya's morning tour; it does nothing unless she has brought him.
	var tour := _node(Node2D.new(), "Tour", root)
	tour.set_script(load("res://scripts/cinematic/campus_tour.gd"))
	# The east end of the street runs on into the paddies and the road to the market.
	var doors := _node(Node2D.new(), "Doors", root)
	_door(doors, "KeJalanSawah", 2072.0, "Jalan sawah ke pasar", "res://scenes/areas/jalan_sawah/jalan_sawah.tscn", &"FromCampus")
	_spawns(root, {"Start": 330.0, "Gate": 620.0, "Garka": 1226.0, "FromEast": 1990.0})
	return root


func _background(root: Node) -> void:
	var back := _node(Node2D.new(), "Background", root) as Node2D
	back.z_index = -10
	for spec: Array in [["Sky", 0.0, "station_background_sky"], ["Clouds", 0.08, "station_background_clouds"]]:
		var layer := _layer(back, spec[0], spec[1], 512)
		var art := _node(Sprite2D.new(), "Art", layer) as Sprite2D
		art.texture = load(STATION_EXPORTS + spec[2] + ".png")
		art.centered = false
	var clouds := back.get_node("Clouds") as Parallax2D
	clouds.autoscroll = Vector2(-3, 0)
	clouds.add_to_group(&"clouds", true)
	_slice(_layer(back, "FarTrees", 0.3, 512), "siluet_jauh", 256, 152, "Art")
	_slice(_layer(back, "NearTrees", 0.55, 512), "siluet_dekat", 256, 160, "Art")
	var campus := _node(Parallax2D.new(), "Campus", back) as Parallax2D
	campus.scroll_scale = Vector2(0.85, 1.0)
	# 436 here stands at 490, between the post and the name wall, when Raka is in front of it.
	_part(campus, "campus_building", "Building", Vector2(436, 150))


func _layer(parent: Node, layer_name: String, speed: float, wide: float) -> Parallax2D:
	var layer := _node(Parallax2D.new(), layer_name, parent) as Parallax2D
	layer.scroll_scale = Vector2(speed, 1.0)
	layer.repeat_size = Vector2(wide, 0)
	layer.repeat_times = 5
	return layer


## Lawn and paths inside the campus, seen through the fence and the open gate.
func _courtyard(root: Node) -> void:
	var yard := _node(Node2D.new(), "Courtyard", root) as Node2D
	yard.z_index = -9
	for i in ceili(WIDTH / 256.0):
		_slice(yard, "halaman", 128.0 + i * 256.0, FLOOR, "Halaman%d" % (i + 1))
	_slice(yard, "jalan_masuk", 492, FLOOR, "JalanMasuk")
	_slice(yard, "jalan_masuk", 840, FLOOR, "JalanKaki").scale.x = 0.6
	_slice(yard, "jalan_masuk", 1994, FLOOR, "JalanSamping").scale.x = 0.7
	for x: float in [816.0, 866.0]:
		_slice(yard, "tiang_panji", x, FLOOR - 18.0, "Tiang%d" % int(x)).z_index = 3
	var flag := _node(AnimatedSprite2D.new(), "MerahPutih", yard) as AnimatedSprite2D
	flag.sprite_frames = _strip(ART + "desa_pendek/exports/bendera_kibar.png", Vector2i(54, 42), 1000.0 / 85.0)
	flag.autoplay = "default"
	flag.centered = false
	flag.position = Vector2(866, FLOOR - 170.0)
	flag.z_index = 3
	var cloth := _slice(yard, "panji", 840, FLOOR - 130.0, "PanjiUniru")
	cloth.z_index = 3
	cloth.material = _cloth(cloth, true)


func _props(root: Node) -> void:
	var props := _node(Node2D.new(), "Props", root) as Node2D
	props.z_index = -3
	var glow := _shine()
	for i in PROPS.size():
		var prop := _slice(props, PROPS[i][0], PROPS[i][1], FLOOR, "%s%d" % [PROPS[i][0], i + 1])
		if PROPS[i][0] == "halte":
			prop.material = glow
	for i in LAMPS.size():
		var lamp := _slice(props, "lampu", LAMPS[i], FLOOR, "Lampu%d" % (i + 1))
		lamp.material = glow
		lamp.z_index = 1
		# One of them stands beside the sign of GARKA and needs no second cloth.
		if i != 2:
			var cloth := _slice(props, "umbul", LAMPS[i] + 10.0, FLOOR - 40.0, "Umbul%d" % (i + 1))
			cloth.material = _cloth(cloth, false)
			cloth.z_index = 1


func _ground(root: Node) -> void:
	var body := _solid_ground(root, WIDTH)
	var tiles := _node(TileMapLayer.new(), "Tiles", body) as TileMapLayer
	tiles.tile_set = load(DIR + "street_tiles.tres")
	tiles.position = Vector2(0, FLOOR)
	for x in ceili(WIDTH / 16.0):
		var paving: int = PAVING[(x * 7 + floori(x / 5.0)) % PAVING.size()]
		var kerb: int = [0, 1, 2, 4, 0, 1, 3, 2][(x * 5) % 8]
		var road: int = ROAD[(x * 11 + floori(x / 3.0)) % ROAD.size()]
		# The green band lies in front of the gate and the zebra leads up to it.
		if x >= 28 and x <= 33 or x >= 50 and x <= 53:
			paving = 6
			kerb = 6
		elif x % 23 == 11:
			kerb = 7
		if x >= 29 and x <= 33:
			road = 6
		elif x % 4 == 0:
			road = 5
		tiles.set_cell(Vector2i(x, 0), 0, Vector2i(paving, 0))
		tiles.set_cell(Vector2i(x, 1), 0, Vector2i(kerb, 1))
		tiles.set_cell(Vector2i(x, 2), 0, Vector2i(road, 2))
	var decals := _node(Node2D.new(), "Decals", root) as Node2D
	for spec: Array in [["got", 372, 206], ["got", 1136, 206], ["got", 1690, 206], ["genangan", 250, 232], ["genangan", 1000, 234], ["genangan", 1600, 230]]:
		_slice(decals, spec[0], spec[1], spec[2], "%s%d" % [spec[0], spec[1]])
	# Dark joints where things meet the ground: [x, how wide]
	for spec: Array in [[GATE, 220], [386, 92], [CAFE, 306], [214, 130], [57, 112], [962, 58], [2080, 52], [1508, 90], [1598, 90], [1838, 54], [1898, 54], [1054, 50],
			[126, 46], [306, 34], [1006, 46]]:
		_slice(decals, "kaki", spec[0], FLOOR + 5.0, "Kaki%d" % int(spec[0])).scale.x = spec[1] / 64.0


func _people(root: Node) -> void:
	var people := _node(Node2D.new(), "NPCs", root) as Node2D
	people.z_index = -2
	for spec: Array in PEOPLE:
		var person := _guest(people, [spec[0], spec[1], spec[2], FLOOR - spec[3], spec[4], spec[5], spec[6]])
		# Those inside the campus are behind its gate.
		if spec[3] > 0:
			person.z_index = -5
	var walkers := _node(Node2D.new(), "Walkers", root) as Node2D
	walkers.y_sort_enabled = true
	walkers.z_index = 1
	for spec: Array in WALKERS:
		var walker := _person(walkers, spec[0], _student(spec[1]), spec[2], WALKER)
		walker.position.y = spec[3]
		walker.set("pace", spec[4])
		walker.set("stops", spec[5])
		walker.set("company", spec[6])


## Leaves coming down, dust in the light, leaf shade, lamps, and a few fronds close by.
func _air(root: Node) -> void:
	var effects := _node(Node2D.new(), "Effects", root) as Node2D
	var shade := _node(Node2D.new(), "TreeShade", effects) as Node2D
	shade.set_script(load("res://scripts/world/tree_shade.gd"))
	var wind := _node(Node2D.new(), "Wind", root) as Node2D
	wind.z_index = 4
	wind.set_script(load("res://scripts/world/wind_gusts.gd"))
	exports = ART
	_load_slices("desa_pendek/exports/desa_sekolah")
	var decals := root.get_node("Decals")
	for i in STREET_TREES.size():
		var x: float = STREET_TREES[i][1]
		var broad: float = _slices[STREET_TREES[i][0]][1].size.x
		var patch := _slice(shade, "teduh", x, FLOOR + 17.0, "Teduh%d" % (i + 1))
		patch.scale.x = broad / 160.0
		patch.z_index = 0
		_falling(wind, "Leaves%d" % (i + 1), x, broad * 0.4, ["daun_a", "daun_b", "daun_c"][i % 3])
		for n in 14:
			var leaf := _slice(decals, ["daun_a", "daun_b", "daun_c"][(i + n) % 3], x + fmod(n * 37.0, broad) - broad / 2.0, FLOOR + 3.0 + float(n * 5 % 14), "Jatuh%d_%d" % [i + 1, n])
			leaf.flip_h = n % 2 == 0
	var motes := _node(CPUParticles2D.new(), "Dust", effects) as CPUParticles2D
	motes.add_to_group(&"dust", true)
	motes.z_index = 3
	motes.position = Vector2(WIDTH / 2.0, 120)
	motes.amount = 70
	motes.lifetime = 9.0
	motes.preprocess = 9.0
	motes.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	motes.emission_rect_extents = Vector2(WIDTH / 2.0, 70)
	motes.gravity = Vector2.ZERO
	motes.spread = 180.0
	motes.initial_velocity_min = 1.0
	motes.initial_velocity_max = 4.0
	motes.color = Color(1.0, 0.95, 0.75, 0.35)
	var halos := _node(Node2D.new(), "LampGlows", effects) as Node2D
	halos.z_index = -2
	var lights := _node(Node2D.new(), "Lights", root)
	for i in LAMPS.size():
		_glow(halos, "Glow%d" % (i + 1), Vector2(LAMPS[i] + 9.0, FLOOR - 103.0), 24, Color(1.0, 0.82, 0.5, 0.2))
		_lamp(lights, "Lamp%d" % (i + 1), Vector2(LAMPS[i] + 9.0, FLOOR - 98.0), 110, 1.4, 0.5)
	_lamp(lights, "Shelter", Vector2(214, FLOOR - 70.0), 70, 0.9)
	var front := _node(Parallax2D.new(), "Foreground", root) as Parallax2D
	front.z_index = 5
	front.scroll_scale = Vector2(1.25, 1.0)
	front.repeat_size = Vector2(1100, 0)
	front.repeat_times = 4
	for spec: Array in [["semak_a", 90, 256], ["semak_a", 124, 260], ["semak_b", 470, 250], ["semak_a", 860, 257]]:
		var frond := _slice(front, spec[0], spec[1], spec[2], "Depan%d" % int(spec[1]))
		frond.modulate = Color(0.42, 0.5, 0.66)
		frond.material = _wind(frond, 4.0, 40.0, 2.0)


func _falling(parent: Node, node_name: String, x: float, reach: float, leaf: String) -> void:
	var leaves := _node(CPUParticles2D.new(), node_name, parent) as CPUParticles2D
	var atlas := AtlasTexture.new()
	atlas.atlas = _slices[leaf][0]
	atlas.region = _slices[leaf][1]
	leaves.texture = atlas
	leaves.position = Vector2(x, 90)
	leaves.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	leaves.emission_rect_extents = Vector2(reach, 22)
	leaves.amount = 9
	leaves.lifetime = 8.0
	leaves.preprocess = 8.0
	leaves.direction = Vector2(1, 0.4)
	leaves.spread = 50.0
	leaves.initial_velocity_min = 2.0
	leaves.initial_velocity_max = 10.0
	leaves.gravity = Vector2(14, 8)
	leaves.angle_min = -180.0
	leaves.angle_max = 180.0
	leaves.angular_velocity_min = -120.0
	leaves.angular_velocity_max = 120.0
	leaves.local_coords = false


func _add_dust(root: Node) -> void:
	_dust(root.get_node("Effects"))


func _sound(root: Node) -> void:
	var sound := _node(Node.new(), "Sound", root)
	sound.set_script(load("res://scripts/world/place_audio.gd"))
	sound.set("music", load(SOUND + "music.wav"))
	sound.set("music_volume", -21.0)
	sound.set("day_music", load(SOUND + "music_pagi.wav"))
	sound.set("ambience", load(SOUND + "night.wav"))
	sound.set("ambience_volume", -14.0)
	sound.set("day_ambience", load(SOUND + "morning.wav"))
