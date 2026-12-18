extends "res://tools/area_builder.gd"
## Builds the street of SDN 1 Arunika, east of Raka's village.
##   godot --headless --path . --script res://tools/build_sekolah.gd -- [--force]

const DIR := "res://scenes/areas/sekolah/"
const EXPORTS := "res://assets/environments/desa_pendek/exports/"
const STATION_EXPORTS := "res://assets/environments/station_arunika/exports/"
const SOUND := "res://assets/audio/desa_pendek/"
const NPC := "res://scripts/characters/npc.gd"
const WALKER := "res://scripts/characters/walker.gd"
const VILLAGE := "res://scenes/areas/desa_pendek/desa_pendek.tscn"
const LANE := "res://scenes/areas/gang/gang.tscn"
const LANE_EXPORTS := "res://assets/environments/gang/exports/"
const WIDTH := 1280
## Where Raka and his sister leave the bicycle and walk on.
const BIKE := 412.0
const GATE := 760.0

## [art slice, centre x, node name]
const BUILDINGS := [["toko_tulis", 96, "toko_tulis"], ["kafe", 292, "kafe"], ["sdn", 760, "sdn"],
	["toko_roti", 1108, "toko_roti"], ["toko_tulis", 1238, "toko_tulis2"]]
## The wall of the school yard, either side of the gate.
const FENCES := [460, 524, 588, 680, 840, 904, 968, 1018]
const CARTS := [["gerobak_mainan", 530], ["gerobak_teci", 648]]
## Big shade trees: centre x. Each drops its own leaves.
const TREES := [34, 482, 1000, 1214]
## Grown-ups: [node name, sheet row, x, faces left, activity, what they call out]
const PEOPLE := [
	["PedagangMainan", 28, 528, false, "act", "Mainane, Le! Balon limang ewu!"],
	["IbuNgobrol1", 3, 1122, false, "", "Pie kabare, Ka? Suwi ora ketemu!"], ["IbuNgobrol2", 5, 1150, true, "", ""],
	["BapakAntar", 1, 108, false, "", ""], ["BapakNgobrol", 7, 136, true, "", "Lho, Raka! Nyong kira wis ora neng kene."],
	["PenjualTeci", 9, 684, true, "act", "Teci, cilok, anget-anget!"],
	["BuGuru", 37, 812, true, "act", "Ayo, masuk yang rapi, ya. Salim dulu!"],
	["Barista", 20, 330, false, "act", ""], ["Ngopi1", 11, 256, false, "act", ""], ["Ngopi2", 10, 286, true, "", "Es kopi susune enak, lho."],
]
## What the children do, in words pupil.gd understands.
const IDLE := 0
const WAITING := 1
const SOCIAL := 2
const PLAYING := 3
const WALKING := 4
const GREETING := 5
const KERB := 204.0
## Children with a place of their own: [name, look, x, y, what they call out, steps in turn].
## A step: [state, seconds, animation, faces left]
const CHILDREN := [
	["MuridMainan1", "joko", 584, 192, "", [[WAITING, 3.1, "idle", true], [WAITING, 2.0, "talk", true], [WAITING, 2.6, "idle", true], [WAITING, 1.3, "laugh", false]]],
	["MuridMainan2", "mega", 608, 192, "Nyong sing abang!", [[WAITING, 2.3, "talk", true], [WAITING, 3.4, "idle", true], [WAITING, 1.6, "laugh", true]]],
	["Murid1", "bima", 838, 192, "PR-mu wis rampung durung?", [[SOCIAL, 2.8, "talk", false], [SOCIAL, 2.4, "idle", false], [SOCIAL, 1.5, "laugh", false], [SOCIAL, 1.9, "bag", false]]],
	["Murid2", "laras", 862, 193, "", [[SOCIAL, 2.2, "idle", true], [SOCIAL, 2.5, "talk", true], [SOCIAL, 2.0, "idle", false], [SOCIAL, 1.7, "laugh", true]]],
	["Murid3", "udin", 886, 192, "", [[SOCIAL, 3.2, "idle", true], [SOCIAL, 1.8, "laugh", true], [SOCIAL, 2.7, "talk", true]]],
	["MuridTunggu", "sari", 720, 193, "Suwe temen, to...", [[WAITING, 3.5, "idle", true], [WAITING, 1.6, "bag", true], [WAITING, 2.8, "idle", false], [WAITING, 2.2, "idle", true]]],
	["MuridPamit", "dika", 84, 192, "", [[SOCIAL, 2.6, "talk", false], [SOCIAL, 3.0, "idle", false], [GREETING, 1.4, "greet", false], [SOCIAL, 3.6, "idle", false]]],
	["MuridDuduk1", "wulan", 1036, 190, "", [[SOCIAL, 4.1, "sit", false]]], ["MuridDuduk2", "dika", 1060, 190, "", [[SOCIAL, 3.3, "sit", true]]],
	["MuridKelereng1", "udin", 944, 193, "", []], ["MuridKelereng2", "joko", 966, 190, "Ayo, giliranmu!", []], ["MuridKelereng3", "bima", 1004, 193, "", []],
]
const MARBLES := 975.0
## Children on their way in: [look, sets out after, from the east, pace, steps before going in]
## A step: [state, x, seconds, animation, runs there]
const ARRIVALS := [
	["mega", 0.1, false, 27.0, [[GREETING, 700, 1.3, "greet"]]],
	["wulan", 1.0, false, 27.0, []],
	["dika", 12.0, false, 24.0, [[WAITING, 540, 1.8, "bag"]]],
	["bima", 21.0, false, 25.0, [[WALKING, 480, 0.0, "run", true], [GREETING, 660, 1.2, "laugh"]]],
	["laras", 32.0, false, 26.0, [[GREETING, 690, 1.4, "greet"]]],
	["udin", 0.1, true, 26.0, [[GREETING, 880, 1.3, "greet"]]],
	["sari", 9.0, true, 24.0, []],
	["joko", 10.2, true, 24.0, [[WAITING, 900, 1.6, "bag"]]],
	["laras", 24.0, true, 27.0, [[WALKING, 1010, 0.0, "run", true]]],
]
## Those who live across the road: [look, sets out after]
const CROSSING := [["sari", 4.0], ["dika", 19.0], ["mega", 34.0]]
## [node name, sheet row, pace, seconds before the first, lanes: from x, to x, y]
const CYCLISTS := [["Pesepeda", 21, 62.0, 5.0, [[-70.0, 1350.0, 226.0], [1350.0, -70.0, 234.0]]],
	["PakSepeda", 22, 48.0, 22.0, [[1350.0, -70.0, 234.0], [-70.0, 1350.0, 226.0]]]]
const EXAMINE := [
	["Kafe", 366, "Lihat kafe", "Janji Jawa. Kopi bukan sekadar minum, katanya. Nanti mampir, ah."],
	["Gerbang", 760, "Lihat sekolah", "SDN 1 Arunika. Dulu aku juga lari-larian di halaman ini."],
	["Mainan", 566, "Lihat mainan", "Balon, gasing, peluit. Dagangannya nggak berubah dari zaman aku SD."],
	["TokoRoti", 1100, "Lihat toko roti", "Roti baru keluar oven. Antreannya ibu-ibu semua."],
]
const CHATTER_PAIRS := [["Wis sarapan durung?", "Uwis, sego goreng!"], ["Sesuk olahraga, lho.", "Wah, lali nggawa kaos."],
	["Jajan dhisik, yuk.", "Meh bel, cepet!"], ["PR matematika wis?", "Durung. Nyontek... eh."],
	["Kucinge lucu, ya!", "Ojo digendong, mengko telat."], ["Nyong duwe setip anyar.", "Wangi ora?"],
	["Mengko istirahat bal-balan.", "Nyong dadi kiper!"], ["Upacara dina apa?", "Senin, to. Topine ojo lali."]]
## Talks that belong to particular people, keyed by the one standing on the left.
const OWN_TALKS := {
	"IbuNgobrol1": [["Lombok saiki larang, Bu.", "Iyo, sambele irit wae."], ["Anakku angel tangi.", "Podo wae, Bu."]],
	"BapakAntar": [["Ngopi sik, Pak?", "Sedhela wae, meh kerja."], ["Dalane wis rame.", "Alon-alon sing penting."]],
	"Ngopi1": [["Es kopine seger.", "Sinau opo nongkrong?"]],
	"PenjualTeci": [["Teci telu, Pak.", "Siap, Le. Anget-anget."]],
}
## [node name, coat, x, height above the floor, the cat's one spot to be stroked]
const CATS := [["Kucing1", "kucing_putih", 452, 2, true], ["Kucing2", "cat", 1048, 13, false], ["Kucing3", "kucing_abu", 1178, 1, false]]
## [slice, x, y of its foot, node name] laid flat on the road.
const DECALS := [["zebra", 760, 238, "zebra"], ["genangan1", 238, 232, "genangan1"], ["genangan2", 600, 222, "genangan2"],
	["genangan1", 934, 234, "genangan3"], ["genangan3", 640, 236, "genangan4"], ["genangan2", 1160, 228, "genangan5"],
	["genangan3", 120, 216, "genangan6"], ["retak", 370, 224, "retak1"], ["retak", 860, 214, "retak2"], ["retak", 1080, 236, "retak3"],
	["got", 468, 214, "got1"], ["got", 1190, 216, "got2"]]


## What they say on the way to the gate: [how far along, who starts, lines in turn]
const WAY_TALKS := [[0.02, "adik", "Alon-alon to, Mas.", "Kamu yang kecepetan ngomong."],
	[0.3, "adik", "Mas, mengko sore nang pantai, yo?", "Kalau PR-mu beres, ayo."],
	[0.62, "raka", "Dulu Mas juga sekolah di sini, lho.", "Wis tau critane ping satus!"],
	[0.88, "adik", "Wis cedhak gerbange!"]]


func _init() -> void:
	scenes = DIR
	if ResourceLoader.exists(DIR + "sekolah.tscn") and not "--force" in OS.get_cmdline_user_args():
		print("The school street already exists; pass --force to rebuild it.")
		quit(1)
		return
	exports = EXPORTS
	for sheet: String in ["desa_sekolah", "desa_flora", "desa_pagi"]:
		_load_slices(sheet)
	exports = LANE_EXPORTS
	_load_slices("gang_kenanga")
	exports = EXPORTS
	var ok := _save(_street(), "sekolah")
	print("SCHOOL=", "OK" if ok else "FAILED")
	quit(0 if ok else 1)


func _look(row: int) -> SpriteFrames:
	return _person_frames(EXPORTS + "desa_warga.png", row, 3.0)


func _street() -> Node:
	var root := _node(Area.new(), "Sekolah") as Area
	root.bounds = Rect2(0, 0, WIDTH, 240)
	root.profile = load("res://resources/areas/desa_pendek.tres")
	_background(root)
	_scenery(root)
	_ground(root)
	root.move_child(root.get_node("Decals"), root.get_node("Ground").get_index() + 1)
	_decals(root)
	_people(root)
	var shadows := _node(Node2D.new(), "Shadows", root)
	shadows.set_script(load("res://scripts/world/cast_shadows.gd"))
	shadows.set("minimum_strength", 0.8)
	var points := _node(Node2D.new(), "Interactables", root)
	for spec: Array in EXAMINE:
		_interactable(points, spec[0], spec[2], spec[3]).position = Vector2(spec[1], FLOOR)
	_interactable(points, "PetCat", "Elus kucing", "Pus, pus... Kamu nungguin anak-anak bagi jajan, ya?").position = Vector2(452, FLOOR)
	_cats(root)
	var bell := _node(Node2D.new(), "Bell", root) as Node2D
	bell.position = Vector2(GATE, FLOOR)
	bell.set_script(load("res://scripts/world/school_bell.gd"))
	_door(points, "KeDesa", 28.0, "Pulang ke desa", VILLAGE, &"FromSchool")
	_door(points, "KeGang", 1254.0, "Masuk Gang Kenanga", LANE, &"Start")
	_gate(root)
	_children(root)
	_marbles(root)
	_cyclists(root)
	_meal_truck(root)
	_leaves(root)
	var ride := _node(Node2D.new(), "Ride", root) as Node2D
	ride.z_index = 3
	ride.set("lane", 228.0)
	ride.set_script(load("res://scripts/cinematic/school_ride.gd"))
	ride.set("to_x", BIKE - 12.0)
	ride.set("parked", [NodePath("../Scenery/Sepeda"), NodePath("../Scenery/SepedaShade")] as Array[NodePath])
	_escort(root, points)
	_pickup(root)
	var chatter := _node(Node2D.new(), "Chatter", root) as Node2D
	chatter.set_script(load("res://scripts/world/chatter.gd"))
	chatter.z_index = 6
	chatter.set("pairs", CHATTER_PAIRS)
	chatter.set("together", 34.0)
	chatter.set("own_talks", OWN_TALKS)
	chatter.set("every", Vector2(2.0, 5.0))
	_sound(root)
	_spawns(root, {"Start": 56.0, "FromGang": 1226.0})
	return root


## After the campus tour: his sister waiting with a lollipop, then the ride home.
func _pickup(root: Node) -> void:
	var home := _node(Node2D.new(), "RideHome", root) as Node2D
	home.z_index = 3
	home.set_script(load("res://scripts/cinematic/school_ride.gd"))
	home.set("flag", &"riding_home")
	home.set("to_x", 8.0)
	home.set("next", VILLAGE)
	home.set("next_spawn", &"FromSchool")
	var pickup := _node(Node2D.new(), "Pickup", root) as Node2D
	pickup.set_script(load("res://scripts/cinematic/school_pickup.gd"))
	pickup.set("spot", 466.0)
	pickup.set("bike_x", BIKE)
	pickup.set("parked", [NodePath("../Scenery/Sepeda"), NodePath("../Scenery/SepedaShade")] as Array[NodePath])
	pickup.set("ride", NodePath("../RideHome"))
	pickup.set("doors", [NodePath("../Interactables/KeDesa"), NodePath("../Interactables/KeGang")] as Array[NodePath])
	var sister := _person(pickup, "Adik", load("res://resources/characters/anak_adik_frames.tres"), 466.0, "res://scripts/characters/actor.gd")
	sister.z_index = 2
	_steps(sister)


func _escort(root: Node, points: Node) -> void:
	var gate := _interactable(points, "AntarAdik", "Antar Adik masuk", "")
	gate.position = Vector2(GATE, FLOOR)
	gate.enabled = false
	var talk := _node(Node.new(), "Dialogue", root)
	talk.set_script(load("res://scripts/dialogue/dialogue_player.gd"))
	var escort := _node(Node2D.new(), "Escort", root) as Node2D
	escort.set_script(load("res://scripts/cinematic/school_escort.gd"))
	escort.set("talks", WAY_TALKS)
	escort.set("goodbye", load("res://resources/dialogue/scene3/pamit.tres"))
	escort.set("gate", NodePath("../Interactables/AntarAdik"))
	escort.set("closed", [NodePath("../Interactables/KeDesa"), NodePath("../Interactables/KeGang"),
			NodePath("../Interactables/Gerbang")] as Array[NodePath])
	escort.set("next_mission", PackedStringArray(["Adik sudah di sekolah", "Jalan kaki sebentar lewat Gang Kenanga."]))
	_steps(_person(escort, "Adik", load("res://resources/characters/anak_adik_frames.tres"), BIKE, "res://scripts/characters/actor.gd"))


func _background(root: Node) -> void:
	var back := _node(Node2D.new(), "Background", root) as Node2D
	back.z_index = -10
	for spec: Array in [["Sky", 0.0, "station_background_sky", 512, 5], ["Clouds", 0.08, "station_background_clouds", 512, 5],
			["Far", 0.2, "station_city_far", 1024, 3], ["Mid", 0.5, "station_city_mid", 1024, 3]]:
		var layer := _node(Parallax2D.new(), spec[0], back) as Parallax2D
		layer.scroll_scale = Vector2(spec[1], 1.0)
		layer.repeat_size = Vector2(spec[3], 0)
		layer.repeat_times = spec[4]
		var art := _node(Sprite2D.new(), "Art", layer) as Sprite2D
		art.texture = load(STATION_EXPORTS + spec[2] + ".png")
		art.centered = false
		if spec[0] == "Clouds":
			layer.autoscroll = Vector2(-3, 0)
			layer.add_to_group(&"clouds", true)


func _scenery(root: Node) -> void:
	var decals := _node(Node2D.new(), "Decals", root) as Node2D
	var trees := _node(Node2D.new(), "Trees", _node(Node2D.new(), "Effects", root)) as Node2D
	trees.z_index = -4
	for i in TREES.size():
		var tree := _slice(trees, "rindang", TREES[i], FLOOR, "Tree%d" % (i + 1))
		tree.material = _wind(tree, 76.0, 178.0, 5.0)
	var scenery := _node(Node2D.new(), "Scenery", root) as Node2D
	scenery.z_index = -5
	var glow := _window_glow([] as Array[Color], [])
	glow.set_shader_parameter("depth_shade", 0.7)
	for spec: Array in BUILDINGS:
		_slice(scenery, spec[0], spec[1], FLOOR, spec[2]).material = glow
	for i in FENCES.size():
		_slice(scenery, "pagar", FENCES[i], FLOOR, "pagar%d" % (i + 1))
	_slice(scenery, "gerbang", GATE, FLOOR)
	_slice(scenery, "bendera", 872, FLOOR).z_index = 2
	var flag := _node(AnimatedSprite2D.new(), "Bendera", scenery) as AnimatedSprite2D
	flag.sprite_frames = _strip(EXPORTS + "bendera_kibar.png", Vector2i(54, 42), 1000.0 / 85.0)
	flag.autoplay = "default"
	flag.centered = false
	flag.position = Vector2(866, FLOOR - 166.0)
	flag.z_index = 2
	_slice(scenery, "papan_sdn", 150, FLOOR)
	var spots := [20.0, 150.0, 420.0, 612.0, 884.0, 1046.0, 1180.0]
	for i in spots.size():
		_slice(scenery, ["rumput_b", "kembang", "rumput_a"][i % 3], spots[i], FLOOR + 1.0, "tanaman%d" % (i + 1))
	# Leaves already on the ground.
	var leaves: Array[Node] = []
	for i in 90:
		var bit := _slice(decals, ["daun_a", "daun_b", "daun_c"][(i * 7) % 3], fmod(i * 137.0 + (i % 5) * 9.0, WIDTH),
				FLOOR + 2.0 + float((i * 5) % 9), "jatuh%d" % i)
		bit.flip_h = i % 2 == 0
		leaves.append(bit)
	# In front of the tree beside it, so it can be read.
	_slice(scenery, "rambu_hati", 436, FLOOR).z_index = 2
	_slice(scenery, "banner_bully", 920, FLOOR).z_index = 2
	_slice(scenery, "mading", 588, FLOOR - 16.0)
	_slice(scenery, "bangku", 1048, FLOOR)
	_slice(scenery, "tong_sampah", 60, FLOOR)
	_slice(scenery, "tong_sampah", 1166, FLOOR, "tong_sampah2")
	for i in 2:
		_slice(scenery, "lampu_jalan", [708, 1020][i], FLOOR, "lampu%d" % (i + 1))
	_slice(scenery, "lonceng", GATE + 36.0, FLOOR - 62.0)
	_slice(scenery, "plang", 1252, FLOOR).z_index = 2
	_slice(scenery, "ao_bulat", BIKE, FLOOR + 5.0, "SepedaShade").visible = false
	_slice(scenery, "sepeda", BIKE, FLOOR, "Sepeda").visible = false
	for spec: Array in CARTS:
		_slice(scenery, spec[0], spec[1])


func _ground(root: Node) -> void:
	var body := _solid_ground(root, WIDTH)
	var road := load(EXPORTS + "desa_jalan.png") as Texture2D
	for i in ceili(WIDTH / 512.0):
		var stretch := _node(Sprite2D.new(), "Road%d" % (i + 1), body) as Sprite2D
		stretch.texture = road
		stretch.centered = false
		stretch.position = Vector2(i * 512.0, FLOOR)


## Road markings, puddles, cracks, weeds and the shade where things meet the ground. Drawn
## over the road, under everybody's feet.
func _decals(root: Node) -> void:
	var decals := root.get_node("Decals")
	for spec: Array in DECALS:
		_slice(decals, spec[0], spec[1], spec[2], spec[3])
	for i in 46:
		var tuft := _slice(decals, "rumput%d" % (1 + (i * 5) % 3), fmod(i * 61.0 + (i % 4) * 7.0, WIDTH), FLOOR + 3.0 + (i % 3), "rumput%d" % (i + 1))
		tuft.flip_h = i % 2 == 0
	var n := 0
	for spec: Array in BUILDINGS:
		var wide: float = _slices[spec[0]][1].size.x
		n += 1
		var shade := _slice(decals, "ao_rata", spec[1], FLOOR + 8.0, "ao_gedung%d" % n)
		shade.scale.x = (wide - 6.0) / 64.0
	# [x, how wide] under carts, trees and the things by the road.
	for spec: Array in [[530, 84], [648, 84], [34, 60], [482, 60], [1000, 60], [1214, 60], [1048, 66], [60, 46], [1166, 46],
			[920, 96], [436, 24], [708, 26], [1020, 26], [872, 30], [150, 18]]:
		n += 1
		var pool := _slice(decals, "ao_bulat", spec[0], FLOOR + 5.0, "ao%d" % n)
		pool.scale.x = spec[1] / 64.0


func _cats(root: Node) -> void:
	var cats := _node(Node2D.new(), "Cats", root) as Node2D
	cats.z_index = -2
	for spec: Array in CATS:
		var sheet := load((AMBIENCE if spec[1] == "cat" else EXPORTS) + spec[1] + ".png") as Texture2D
		var frames := SpriteFrames.new()
		frames.remove_animation(&"default")
		var column := 0
		for tag: Array in [[&"sleep", 4, 2.0], [&"sit", 4, 3.0], [&"lick", 4, 6.0], [&"stretch", 4, 5.0]]:
			frames.add_animation(tag[0])
			frames.set_animation_speed(tag[0], tag[2])
			for i: int in tag[1]:
				var texture := AtlasTexture.new()
				texture.atlas = sheet
				texture.region = Rect2(column * 26, 0, 26, 19)
				frames.add_frame(tag[0], texture)
				column += 1
		var cat := _node(AnimatedSprite2D.new(), spec[0], cats) as AnimatedSprite2D
		cat.sprite_frames = frames
		cat.animation = &"sit"
		cat.set_script(load("res://scripts/world/station_cat.gd"))
		if not spec[4]:
			cat.set("pet_spot", NodePath(""))
		cat.position = Vector2(spec[2], FLOOR - 9.0 - spec[3])


func _people(root: Node) -> void:
	var people := _node(Node2D.new(), "NPCs", root) as Node2D
	people.z_index = -1
	for spec: Array in PEOPLE:
		var person := _person(people, spec[0], _look(spec[1]), spec[2], NPC)
		person.set("kind", "standing")
		person.set("face_left", spec[3])
		person.set("activity", StringName(spec[4]))
		person.set("greeting", spec[5])


## The open doors, and who may go in at them.
func _gate(root: Node) -> void:
	var gate := _node(Node2D.new(), "Gate", root) as Node2D
	gate.position = Vector2(GATE, FLOOR)
	gate.z_index = -5
	gate.set_script(load("res://scripts/world/school_gate.gd"))
	_slice(gate, "pintu_buka", 0.0, 0.0, "Doors")
	# Over the shut doors, which are part of the building.
	root.move_child(gate, root.get_node("Scenery").get_index() + 1)


func _pupil(parent: Node, node_name: String, look: String, at: Vector2) -> Node2D:
	var child := _person(parent, node_name, load("res://resources/characters/anak_%s_frames.tres" % look), at.x, "res://scripts/characters/pupil.gd")
	child.position = at
	return child


func _children(root: Node) -> void:
	var people := root.get_node("NPCs")
	for spec: Array in CHILDREN:
		var at := Vector2(spec[2], spec[3])
		var child := _pupil(people, spec[0], spec[1], at)
		child.set("greeting", spec[4])
		child.set("again", true)
		var plan := []
		for step: Array in spec[5]:
			plan.append([step[0], at, step[1], StringName(step[2]), step[3]])
		# A squatting child's turn is called by the game, not by a plan.
		if plan.is_empty():
			plan.append([PLAYING, at, 1.0e9, &"jongkok", at.x > MARBLES])
		child.set("plan", plan)
	var walkers := _node(Node2D.new(), "Walkers", root) as Node2D
	var n := 0
	for spec: Array in ARRIVALS:
		n += 1
		var child := _pupil(walkers, "MuridDatang%d" % n, spec[0], Vector2(WIDTH + 40.0 if spec[2] else -40.0, KERB))
		child.set("sets_out", spec[1])
		child.set("pace", spec[3])
		child.set("comes_back", 46.0)
		var plan := []
		for step: Array in spec[4]:
			plan.append([step[0], Vector2(step[1], KERB), step[2], StringName(step[3]), spec[2], step.size() > 4])
		child.set("plan", plan)
	n = 0
	for spec: Array in CROSSING:
		n += 1
		var child := _pupil(walkers, "MuridSeberang%d" % n, spec[0], Vector2(GATE, 296.0))
		child.set("sets_out", spec[1])
		child.set("crosses", true)
		child.set("comes_back", 40.0)
		child.set("plan", [[WALKING, Vector2(GATE, 214.0), 0.0, &"masuk", false]])


func _marbles(root: Node) -> void:
	var game := _node(Node2D.new(), "Marbles", root) as Node2D
	game.position = Vector2(MARBLES + 10.0, FLOOR + 1.0)
	game.set_script(load("res://scripts/world/marbles.gd"))
	game.set("players", [NodePath("../NPCs/MuridKelereng1"), NodePath("../NPCs/MuridKelereng3"), NodePath("../NPCs/MuridKelereng2")] as Array[NodePath])
	_slice(game, "lingkaran", 0.0, 6.0, "Ring").z_index = -2
	var rest := _node(Node2D.new(), "Rest", game)
	for spec: Array in [["kelereng_b", -6, 1], ["kelereng_c", 4, 3], ["kelereng_d", 8, -1]]:
		_slice(rest, spec[0], spec[1], spec[2])
	_slice(game, "kelereng_a", 0.0, 0.0, "Shot")


func _cyclists(root: Node) -> void:
	var riders := _node(Node2D.new(), "Cyclists", root) as Node2D
	riders.z_index = 3
	for spec: Array in CYCLISTS:
		var rider := _person(riders, spec[0], _look(spec[1]), spec[4][0][0], "res://scripts/characters/cyclist.gd")
		rider.visible = false
		rider.set("pace", spec[2])
		rider.set("first", spec[3])
		rider.set("runs", spec[4])
		var bell := _node(AudioStreamPlayer2D.new(), "Bell", rider) as AudioStreamPlayer2D
		bell.stream = load(SOUND + "bicycle_bell.wav")
		bell.bus = &"SFX"
		bell.volume_db = -14.0
		bell.max_distance = 420.0


func _meal_truck(root: Node) -> void:
	var mbg := _node(Node2D.new(), "Mbg", root) as Node2D
	mbg.z_index = 2
	mbg.set_script(load("res://scripts/world/meal_truck.gd"))
	var shade := _slice(mbg, "bayang_truk", -220.0, 219.0, "Shadow")
	# Centred under the truck, a little below its wheels' foot.
	shade.offset = Vector2(-45, -7)
	shade.visible = false
	var trays := _slice(mbg, "ompreng", GATE + 30.0, FLOOR, "Trays")
	trays.z_index = -3
	# Its origin is the ground under the rear wheel, so it can rear up about it.
	var truck := _node(Node2D.new(), "Truck", mbg) as Node2D
	truck.position = Vector2(-220, 219)
	# Carries the shade along at once, without its tilt.
	var carry := _node(RemoteTransform2D.new(), "CarryShade", truck) as RemoteTransform2D
	carry.remote_path = NodePath("../../Shadow")
	carry.update_rotation = false
	carry.update_scale = false
	var body := _slice(truck, "truk", 0.0, 0.0, "Body")
	body.offset = Vector2(-40, -104)
	for spec: Array in [["WheelRear", 0.0], ["WheelFront", 102.0]]:
		var wheel := _slice(truck, "roda_truk", spec[1], -14.0, spec[0])
		wheel.offset = Vector2(-14.5, -14.5)
	var smoke := _puffs(truck, "Exhaust", Color(0.62, 0.62, 0.68, 0.7), 14, 1.4)
	smoke.position = Vector2(-34, -16)
	smoke.direction = Vector2(-1, -0.2)
	smoke.initial_velocity_min = 8.0
	smoke.initial_velocity_max = 20.0
	var lines := _streaks(truck, "SpeedLines", Color(1, 1, 1, 0.75), 22, 0.28)
	lines.position = Vector2(-44, -48)
	lines.emission_rect_extents = Vector2(4, 36)
	lines.direction = Vector2(-1, 0)
	lines.initial_velocity_min = 180.0
	lines.initial_velocity_max = 320.0
	lines.local_coords = false
	for spec: Array in [["Officer", 29, Vector2(780, 174)], ["Angry", 30, Vector2(1088, 174)]]:
		var person := _node(AnimatedSprite2D.new(), spec[0], mbg) as AnimatedSprite2D
		person.sprite_frames = _look(spec[1])
		person.animation = &"idle"
		person.position = spec[2]
		person.z_index = -1
	var skid := _node(Line2D.new(), "Skid", mbg) as Line2D
	skid.width = 3.0
	skid.default_color = Color(0.08, 0.07, 0.1, 0.55)
	skid.z_index = -1
	var dust := _puffs(mbg, "Dust", Color(0.86, 0.76, 0.6, 0.9), 70, 1.1)
	dust.direction = Vector2(-1, -0.45)
	dust.spread = 36.0
	dust.initial_velocity_min = 24.0
	dust.initial_velocity_max = 92.0
	dust.local_coords = false
	var landing := _puffs(mbg, "Landing", Color(0.86, 0.76, 0.6, 0.85), 26, 0.7)
	landing.one_shot = true
	landing.explosiveness = 0.95
	landing.direction = Vector2(0, -1)
	landing.spread = 88.0
	landing.initial_velocity_min = 20.0
	landing.initial_velocity_max = 60.0
	var engine := _node(AudioStreamPlayer.new(), "Engine", mbg) as AudioStreamPlayer
	engine.stream = load(SOUND + "truck.wav")
	engine.bus = &"SFX"
	engine.volume_db = -8.0


## Round puffs in three flat tones, swelling as they thin out.
func _puffs(parent: Node, node_name: String, colour: Color, amount: int, life: float) -> CPUParticles2D:
	var puff := _node(CPUParticles2D.new(), node_name, parent) as CPUParticles2D
	puff.emitting = false
	puff.amount = amount
	puff.lifetime = life
	var disc := Gradient.new()
	disc.interpolation_mode = Gradient.GRADIENT_INTERPOLATE_CONSTANT
	disc.offsets = PackedFloat32Array([0.0, 0.45, 0.72, 0.98])
	disc.colors = PackedColorArray([Color(1, 1, 1, 1), Color(1, 1, 1, 0.75), Color(1, 1, 1, 0.4), Color(1, 1, 1, 0)])
	var texture := GradientTexture2D.new()
	texture.gradient = disc
	texture.width = 10
	texture.height = 10
	texture.fill = GradientTexture2D.FILL_RADIAL
	texture.fill_from = Vector2(0.5, 0.5)
	texture.fill_to = Vector2(1.0, 0.5)
	puff.texture = texture
	puff.gravity = Vector2(0, -16)
	puff.damping_min = 18.0
	puff.damping_max = 30.0
	puff.scale_amount_min = 0.6
	puff.scale_amount_max = 1.4
	var grow := Curve.new()
	grow.add_point(Vector2(0.0, 0.4))
	grow.add_point(Vector2(1.0, 1.0))
	puff.scale_amount_curve = grow
	var fade := Gradient.new()
	fade.offsets = PackedFloat32Array([0.0, 0.6, 1.0])
	fade.colors = PackedColorArray([colour, Color(colour, colour.a * 0.6), Color(colour, 0.0)])
	puff.color_ramp = fade
	return puff


## Thin lines of rushing air.
func _streaks(parent: Node, node_name: String, colour: Color, amount: int, life: float) -> CPUParticles2D:
	var streak := _node(CPUParticles2D.new(), node_name, parent) as CPUParticles2D
	streak.emitting = false
	streak.amount = amount
	streak.lifetime = life
	var line := Gradient.new()
	line.offsets = PackedFloat32Array([0.0, 0.7, 1.0])
	line.colors = PackedColorArray([Color(1, 1, 1, 0), Color(1, 1, 1, 1), Color(1, 1, 1, 0)])
	var texture := GradientTexture2D.new()
	texture.gradient = line
	texture.width = 22
	texture.height = 1
	streak.texture = texture
	streak.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	streak.gravity = Vector2.ZERO
	streak.spread = 0.0
	streak.color = colour
	return streak


## Leaves coming off the trees on the wind, and the gusts themselves.
func _leaves(root: Node) -> void:
	var wind := _node(Node2D.new(), "Wind", root) as Node2D
	wind.z_index = 4
	wind.set_script(load("res://scripts/world/wind_gusts.gd"))
	for i in TREES.size():
		var leaves := _node(CPUParticles2D.new(), "Leaves%d" % (i + 1), wind) as CPUParticles2D
		var atlas := AtlasTexture.new()
		atlas.atlas = _slices["daun_a"][0]
		atlas.region = _slices[["daun_a", "daun_b", "daun_a", "daun_c"][i]][1]
		leaves.texture = atlas
		leaves.position = Vector2(TREES[i], 96)
		leaves.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
		leaves.emission_rect_extents = Vector2(80, 30)
		leaves.amount = 22
		leaves.lifetime = 7.0
		leaves.preprocess = 7.0
		leaves.direction = Vector2(1, 0.4)
		leaves.spread = 50.0
		leaves.initial_velocity_min = 3.0
		leaves.initial_velocity_max = 14.0
		leaves.gravity = Vector2(14, 8)
		leaves.angle_min = -180.0
		leaves.angle_max = 180.0
		leaves.angular_velocity_min = -150.0
		leaves.angular_velocity_max = 150.0
		leaves.tangential_accel_min = -14.0
		leaves.tangential_accel_max = 14.0
		leaves.local_coords = false
	var gusts := _streaks(wind, "Streaks", Color(1, 1, 1, 0.3), 9, 1.6)
	gusts.position = Vector2(0, 120)
	gusts.emission_rect_extents = Vector2(120, 80)
	gusts.direction = Vector2(1, 0.04)
	gusts.initial_velocity_min = 210.0
	gusts.initial_velocity_max = 300.0
	gusts.local_coords = false


func _sound(root: Node) -> void:
	var sound := _node(Node.new(), "Sound", root)
	sound.set_script(load("res://scripts/world/place_audio.gd"))
	sound.set("music", load(SOUND + "music_sekolah.wav"))
	sound.set("music_volume", -20.0)
	sound.set("ambience", load(SOUND + "ambient_sekolah.wav"))
	sound.set("ambience_volume", -13.0)
