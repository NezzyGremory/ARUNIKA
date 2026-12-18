extends "res://tools/area_builder.gd"
## Builds Desa Pendek, Arunika Utara, from the layout below.
##   godot --headless --path . --script res://tools/build_desa.gd -- [--force]
## It overwrites desa_pendek.tscn, so it asks for --force once that exists: run it again
## after changing the layout, not after hand edits in the editor.

const DIR := "res://scenes/areas/desa_pendek/"
const EXPORTS := "res://assets/environments/desa_pendek/exports/"
const STATION_EXPORTS := "res://assets/environments/station_arunika/exports/"
const SOUND := "res://assets/audio/desa_pendek/"
const NPC := "res://scripts/characters/npc.gd"
const WALKER := "res://scripts/characters/walker.gd"
const GROUND_FLOOR := "res://scenes/areas/raka_house/ground_floor.tscn"
const SCHOOL := "res://scenes/areas/sekolah/sekolah.tscn"
const MURKALA := "res://assets/environments/murkala/exports/"
const ALUN_ALUN := "res://scenes/areas/alun_alun/aloen_aloen_arunika.tscn"
const WIDTH := 1600
## Where people who leave turn round, past the ends of what the camera can show.
const EAST := WIDTH + 44.0
const WEST := -44.0

## [art slice, centre x, node name]
const HOUSES := [["gapura", 75, "gapura"], ["rumah_a", 225, "rumah_a"], ["pos_ronda", 384, "pos_ronda"],
	["rumah_balqis", 556, "rumah_balqis"], ["tembok", 726, "tembok"], ["tembok", 886, "tembok2"],
	["kelontong", 1031, "kelontong"], ["rumah_raka", 1207, "rumah_raka"], ["rumah_c", 1394, "rumah_c"],
	["kebun", 1537, "kebun"], ["samping", 1101, "samping"]]
const LAMPS := [138, 306, 466, 650, 866, 1102, 1336, 1506]
## [art slice, centre x]
const PROPS := [["motor", 176], ["bangku", 978], ["jemuran", 1306], ["sangkar", 252], ["kursi", 502],
	["ember", 1352], ["sangkar", 1420]]
## [art slice, centre x, height of the leaves' sway]
const BANANAS := [["pisang_a", 182], ["pisang_b", 322], ["pisang_b", 484], ["pisang_a", 1144], ["pisang_a", 1584]]
## [art slice, centre x, foot]. Most of it under the sign that forbids it.
const LITTER := [["sampah_a", 150, 196], ["rumput", 300, 193], ["sampah_a", 498, 199], ["kardus", 660, 193],
	["rumput", 690, 197], ["sampah_a", 1004, 198], ["rumput", 1150, 193], ["tong_penuh", 1344, 193],
	["sampah_b", 1430, 195], ["papan_sampah", 1474, 192], ["tong_rebah", 1532, 197], ["kardus", 1562, 195],
	["sampah_a", 1500, 200], ["rumput", 1438, 194], ["sampah_b", 1548, 201]]
## Standing water at the roadside.
const PUDDLES := [Rect2(232, 196, 40, 6), Rect2(436, 197, 56, 7), Rect2(642, 198, 48, 7), Rect2(1138, 196, 44, 6),
	Rect2(1446, 199, 70, 9)]
## Where each stray starts, its lane and its round: [x, lane, coat, stops].
const DOGS := [
	[300.0, 204.0, 0, [[300.0, 6.0, "sit"], [470.0, 5.0, "bark"], [620.0, 14.0, "sleep"], [180.0, 4.0, "idle"]]],
	[1490.0, 206.0, 1, [[1490.0, 7.0, "idle"], [1350.0, 4.0, "bark"], [1100.0, 9.0, "sit"], [1540.0, 12.0, "sleep"]]],
	[900.0, 213.0, 2, [[900.0, 3.0, "bark"], [660.0, 6.0, "sit"], [1040.0, 5.0, "idle"], [790.0, 10.0, "sleep"]]],
]
## Who turns in at eleven. The night watch does not.
const UP_LATE := ["Ronda"]
const CARTS := [["gorengan", 700], ["sate", 812], ["cilok", 924]]
## Behind the houses: [art slice, centre x].
const TREES := [["kelapa", 64], ["mangga", 310], ["bambu", 462], ["rambutan", 646], ["mangga", 884],
	["kelapa", 1118], ["rambutan", 1316], ["bambu", 1486], ["kelapa", 1584]]
## Art slice -> [where the leaves start to sway, height, how far].
const SWAY := {"mangga": [50.0, 120.0, 4.0], "rambutan": [45.0, 95.0, 4.0], "kelapa": [90.0, 150.0, 7.0], "bambu": [30.0, 110.0, 6.0]}
## Along the path: [art slice, centre x].
const GREENERY := [["rumput_b", 20], ["rumput_a", 52], ["rumput_c", 118], ["lidah_mertua", 162], ["rumput_b", 206],
	["kembang", 292], ["rumput_a", 322], ["rumput_c", 446], ["rumput_b", 478], ["lidah_mertua", 620], ["rumput_a", 646],
	["rumput_c", 760], ["rumput_b", 890], ["kembang", 994], ["rumput_a", 1096], ["rumput_b", 1124], ["kembang", 1134],
	["rumput_c", 1172], ["lidah_mertua", 1280], ["rumput_a", 1262], ["kembang", 1372], ["rumput_b", 1418],
	["rumput_b", 1520], ["rumput_a", 1556], ["rumput_b", 1588]]
## Left edge of each picture in the sheet of houses, and of each house in the far row.
const HOUSE_EDGES := [0, 116, 268, 402, 576, 738, 858, 1050, 1196, 1328]
const FAR_EDGES := [0, 118, 214, 344, 432, 556, 660, 796, 894]
const PANES: Array[Color] = [Color("3b4a66"), Color("5d6a80"), Color("4c576c"), Color("5f7394")]

## Frames per second of each villager's activity, in sheet row order.
## Drawn with the school children.
const CHILD := preload("res://resources/characters/anak_bocah_frames.tres")
const ACT_SPEEDS: Array[float] = [0.6, 0.45, 1.0, 0.8, 1.6, 3.0, 3.0, 4.0, 6.0, 1.4, 1.0, 1.2,
		1.0, 0.7, 1.2, 1.0, 4.0, 4.0, 4.0, 5.0, 3.0, 7.0, 5.0]

## Who has a place of their own: [node name, kind, sheet row, x, faces left, activity, what
## they call out to Raka, talk]. People who chat stand close and face each other.
const PEOPLE := [
	["Mbah", "sitting", 13, 262, false, "coffee", "Muleh, Le? Sik eling dalan, to?", []],
	["Catur1", "sitting", 0, 352, false, "chess", "", ["Pemain Catur", [
		"Skak! Eh, Raka, to? Sik, yo, iki lagi gawat.",
		"Raka: Nggih, Pak. Monggo diterusake.",
		"Wis telung wengi nyong kalah terus. Bengi iki kudu menang."],
		["Ssst. Lagi mikir."]]],
	["Catur2", "sitting", 1, 398, true, "chess", "", []],
	["Kopi", "sitting", 2, 426, true, "coffee", "Loh, Raka! Muleh jam semene?", []],
	["Ronda", "officer", 3, 454, true, "coffee", "", ["Penjaga Ronda", [
		"Pie kabare, Rak? Suwe ora ketok.",
		"Raka: Alhamdulillah, sehat, Pak. Jenengan jaga malam ini?",
		"Iyo, giliranku. Aman kok, paling kucing rebutan iwak.",
		"Raka: Hehe. Monggo, Pak."],
		["Yo, Rak. Salam nggo Ibumu."]]],
	["IbuBalqis", "standing", 4, 604, true, "proud", "", ["Ibu Balqis", [
		"Lho, Raka? Raka! Baru pulang, Nak?",
		"Raka: Nggih, Bu. Baru sampai.",
		"Oh, pantesan. Kemarin si Fian juga pulang, tapi sebentar langsung berangkat lagi. Maklum, sudah jadi abdi negara.",
		"Raka: Oh, nggih. Begitu ya, Bu.",
		"Iya, sekarang memang sibuk sekali. Jarang bisa di rumah.",
		"Raka: Hehe, nggih, Bu.",
		"Ya sudah, sana istirahat. Pasti capek perjalanan.",
		"Raka: Nggih, Bu. Monggo."],
		["Lho, belum pulang juga? Ibumu pasti sudah nunggu, Nak.", "Raka: Nggih, Bu. Ini mau pulang."]]],
	["Gorengan", "vendor", 7, 700, false, "cook", "", []],
	["BeliGorengan", "standing", 10, 752, true, "", "", []],
	["Sate", "vendor", 8, 808, false, "fan", "", []],
	["BeliSate", "standing", 11, 860, true, "phone", "", []],
	["Cilok", "vendor", 9, 924, false, "serve", "", []],
	["BeliCilok", "standing", 12, 966, true, "", "Lama ora ketemu, Rak!", []],
	["BuKelontong", "standing", 20, 1074, true, "fan", "Eh, Raka. Ibumu mau tuku endhog nang kene.", []],
	["BuTeras", "sitting", 14, 1434, true, "phone", "Alhamdulillah, wis tekan omah yo, Rak.", []],
]
## Seller -> [speaker, prompt, item, price, offer, thanks]
const OFFERS := {
	"Gorengan": ["Penjual Gorengan", "Beli gorengan", "gorengan", 5000,
		"Gorengan anget, Mas! Bakwan, tempe, limang ewu oleh papat.", "Iki, Mas. Lomboke tak tambahi. Matur nuwun!"],
	"Sate": ["Tukang Sate", "Beli sate ayam", "sate", 18000,
		"Sate ayam, Mas? Sepuluh tusuk wolulas ewu, karo lontong.", "Monggo, Mas. Ati-ati, isih panas."],
	"Cilok": ["Penjual Cilok", "Beli cilok", "cilok", 5000,
		"Cilok, Mas! Limang ewu, saose bebas.", "Siap! Iki, Mas. Sesuk rene maneh, yo."],
}

## Who is out and about: [node name, sheet row, start x, lane, pace, rides, company, stops].
## See walker.gd for the stops. One lane a route, so nobody walks through anybody; people
## turn only past the ends of the street or after a pause.
const WALKERS := [
	["BuTetangga", 15, 1352.0, 203.0, 16.0, false, "", [
		[1352.0, 13.0, "idle", false, "Kembange wis gedhe saiki."],
		[1410.0, 11.0, "idle", false, "Wis mangan durung, Bu?"]]],
	["PakSarung", 16, 236.0, 207.0, 22.0, false, "", [
		[306.0, 5.0, "act", false, "Monggo, Pak."], [984.0, 5.0, "idle", false], [EAST, 14.0, "idle", true],
		[650.0, 5.0, "idle", true, "Arep neng ndi, Pak?"], [WEST, 12.0, "idle", false]]],
	["BuJalan", 17, 620.0, 211.0, 19.0, false, "", [
		[866.0, 8.0, "idle", false, "Arep cilok po sate, Le?"], [EAST, 16.0, "idle", true],
		[1104.0, 5.0, "idle", true], [WEST - 24.0, 18.0, "idle", false]]],
	["Bocah", 19, 642.0, 211.0, 19.0, false, "BuJalan", [
		[888.0, 8.0, "act", false], [EAST + 22.0, 16.0, "idle", true],
		[1126.0, 5.0, "idle", true], [WEST - 2.0, 18.0, "idle", false]]],
	["Pemuda", 18, 1240.0, 215.0, 29.0, false, "", [
		[474.0, 4.0, "act", true, "Duluan, Pak. Nggih."], [WEST, 17.0, "idle", false],
		[1108.0, 6.0, "idle", false, "Sinyale apik nang kene."], [EAST, 13.0, "idle", true]]],
	["Pesepeda", 21, 1020.0, 224.0, 62.0, true, "", [[WEST, 19.0, "idle", false], [EAST, 16.0, "idle", true]]],
	["PakSepeda", 22, 130.0, 237.0, 44.0, true, "", [[EAST, 21.0, "idle", true], [WEST, 24.0, "idle", false]]],
]

## [node name, x, prompt, text]
const EXAMINE := [
	["Gapura", 75, "Baca gapura", "'Desa Pendek, Arunika Utara.' Catnya baru. Perasaan dulu ijonya luntur."],
	["Motor", 176, "Lihat motor", "Motor tua, masih kinclong. Dielus tiap sore kayaknya."],
	["FotoFian", 524, "Lihat foto", "Foto Fian pake seragam. Dipajang di luar, biar yang lewat kebagian liat."],
	["Tembok", 780, "Baca tulisan", "'Jaga Bersih.' Pot di bawahnya ikut dijaga."],
	["Kelontong", 1020, "Lihat warung", "Sachet-nya gantung dari dulu di situ. Nggak pernah pindah."],
	["Jemuran", 1300, "Lihat jemuran", "Jam segini jemurannya belum diangkat. Bakal kena marah nih."],
	["LaranganSampah", 1474, "Baca papan", "'Dilarang buang sampah di sini.' Persis di bawahnya, sampahnya paling banyak."],
]

## Small talk between neighbours.
const CHATTER_PAIRS := [
	["Pie kabare, Bu?", "Alhamdulillah, sehat kabeh."],
	["Anakmu mulih kapan?", "Jarene minggu ngarep."],
	["Bengi iki adem, yo.", "Iyo, angine saka segara."],
	["Sesuk kerja bakti, lho.", "Siap. Tak gawa pacul."],
	["Iwak nang pasar larang.", "Mangan tempe wae, hehe."],
	["Arisan neng omahe sapa?", "Omahku. Ojo telat, yo."],
	["Lampune mati maneh mau.", "Iyo, untung mung sedhela."],
	["Wis isya durung, Pak?", "Wis, mau bareng-bareng."],
]
## The left one of a pair -> what those two talk about.
const OWN_TALKS := {
	"Kopi": [["Kudune mentrine sing maju.", "Wong dudu kowe sing main, kok."],
		["Kopine kurang pait.", "Gulane entek separo, kok!"], ["Sapa sing menang?", "Durung ana. Wis jam wolu iki."]],
	"Gorengan": [["Monggo, Bu. Pinten?", "Tempene telu, bakwane loro."], ["Sekedhap, Bu. Sik digoreng.", "Lomboke sing akeh, yo."]],
	"Sate": [["Sedhela yo, Mas. Arenge apik.", "Santai, Kang."], ["Bumbune dicampur?", "Dipisah wae, Kang."]],
	"Cilok": [["Saose akeh, Pak?", "Sithik wae, nggo putuku."], ["Tak tambahi siji, gratis.", "Wah, nuwun, yo!"]],
}
const CHATTER_ALONE := ["Nyamuk kok pada ngumpul nang kene.", "Wangi satene...", "Wah, meh lali nutup lawang.", "Hmm, bengi sing tentrem."]

## [node name, place, radius, strength]
const LIGHTS := [
	["Gapura1", Vector2(44, 116), 52, 0.8], ["Gapura2", Vector2(106, 116), 52, 0.8],
	["TerasA", Vector2(240, 144), 58, 1.0], ["Pos", Vector2(384, 130), 78, 1.25], ["TerasBalqis", Vector2(574, 144), 62, 1.1],
	["Gorengan", Vector2(700, 134), 64, 1.25], ["Sate", Vector2(812, 134), 64, 1.25], ["Cilok", Vector2(916, 132), 52, 1.05],
	["Kelontong", Vector2(1018, 134), 70, 1.2], ["Raka", Vector2(1208, 146), 76, 1.2], ["RakaAtas", Vector2(1207, 100), 70, 0.5],
	["TerasC", Vector2(1417, 138), 60, 1.0],
]


func _init() -> void:
	scenes = DIR
	if ResourceLoader.exists(DIR + "desa_pendek.tscn") and not "--force" in OS.get_cmdline_user_args():
		print("The village already exists; pass --force to rebuild it.")
		quit(1)
		return
	exports = STATION_EXPORTS
	for sheet: String in ["station_props", "station_trees"]:
		_load_slices(sheet)
	exports = EXPORTS
	for sheet: String in ["desa_rumah", "desa_gerobak", "desa_benda", "desa_sampah", "desa_flora", "desa_sekolah"]:
		_load_slices(sheet)
	var ok := _save(_village(), "desa_pendek")
	print("VILLAGE=", "OK" if ok else "FAILED")
	quit(0 if ok else 1)


func _look(row: int) -> SpriteFrames:
	return _person_frames(EXPORTS + "desa_warga.png", row, ACT_SPEEDS[row])


func _village() -> Node:
	var root := _node(Area.new(), "DesaPendek") as Area
	root.bounds = Rect2(0, 0, WIDTH, 240)
	root.profile = load("res://resources/areas/desa_pendek.tres")
	root.arrive_at = 20.0
	root.mission = PackedStringArray(["Pulang ke rumah", "Rumahnya yang dua lantai."])
	_background(root)
	_scenery(root)
	_ground(root)
	_litter(root)
	_people(root)
	_counters(root)
	_smoke_and_fireflies(root)
	var shadows := _node(Node2D.new(), "Shadows", root)
	shadows.set_script(load("res://scripts/world/cast_shadows.gd"))
	shadows.set("minimum_strength", 0.8)
	_interactables(root)
	_walkers(root)
	_dogs(root)
	_lights(root)
	_foreground(root)
	var chatter := _node(Node2D.new(), "Chatter", root) as Node2D
	chatter.set_script(load("res://scripts/world/chatter.gd"))
	chatter.z_index = 4
	chatter.set("pairs", CHATTER_PAIRS)
	chatter.set("alone", CHATTER_ALONE)
	chatter.set("own_talks", OWN_TALKS)
	chatter.set("together", 53.0)
	_sound(root)
	_late_night(root)
	_blessed_water(root)
	_spawns(root, {"Start": 112.0, "FromHouse": 1208.0, "FromSchool": 1556.0, "FromSquare": 70.0})
	return root


## The rainy morning of the burst main: hidden until spring_story.gd shows it.
func _blessed_water(root: Node) -> void:
	var was := exports
	exports = MURKALA
	_load_slices("murkala")
	exports = was
	var scene := _node(Node2D.new(), "MataAir", root) as Node2D
	scene.visible = false
	var back := _node(Node2D.new(), "Bukit", scene) as Node2D
	back.z_index = -2
	_slice(back, "bukit_pipa", 640.0, FLOOR - 19.0, "Pipa")
	var spray := _node(AnimatedSprite2D.new(), "Semburan", back) as AnimatedSprite2D
	spray.sprite_frames = _slice_frames("sembur", 9.0)
	spray.autoplay = "default"
	spray.centered = false
	spray.position = Vector2(535, 91)
	var water := _node(Node2D.new(), "Genangan", scene) as Node2D
	water.z_index = 0
	var n := 0
	for spec: Array in [["genangan_besar", 500.0, 195.0], ["genangan_sedang", 190.0, 197.0], ["genangan_besar", 330.0, 207.0],
			["genangan_kecil", 110.0, 204.0], ["genangan_sedang", 700.0, 206.0], ["genangan_besar", 860.0, 199.0],
			["genangan_kecil", 420.0, 217.0], ["genangan_sedang", 560.0, 218.0], ["genangan_kecil", 990.0, 206.0]]:
		n += 1
		var pool := _node(AnimatedSprite2D.new(), "Genangan%d" % n, water) as AnimatedSprite2D
		pool.sprite_frames = _slice_frames(spec[0], 4.0)
		pool.autoplay = "default"
		pool.position = Vector2(spec[1], spec[2])
		pool.modulate = Color(1.35, 1.45, 1.6, 0.95)
	var things := _node(Node2D.new(), "Wadah", scene) as Node2D
	for spec: Array in [["ember", 530.0], ["jeriken", 551.0], ["ember", 574.0], ["jeriken", 596.0], ["ember", 508.0]]:
		_slice(things, spec[0], spec[1], FLOOR + 1.0, "%s%d" % [spec[0], int(spec[1])])
	var people := _node(Node2D.new(), "Warga", scene) as Node2D
	var mother := _person(people, "Ibu", _person_frames(EXPORTS + "desa_warga.png", 5, 3.0), 462.0, "res://scripts/characters/actor.gd")
	mother.position.y = 196.0
	mother.set("face_left", true)
	_steps(mother)
	var rows := [0, 4, 2, 10, 14, 11, 16, 20, 12, 17, 3, 15, 18, 1]
	for i in rows.size():
		# Two staggered ranks round the hill, nobody inside anybody.
		var x := 492.0 + float(i / 2) * 44.0 + float(i % 2) * 22.0
		var person := _person(people, "Warga%d" % (i + 1), _person_frames(EXPORTS + "desa_warga.png", rows[i], ACT_SPEEDS[rows[i]]), x, "res://scripts/characters/actor.gd")
		person.position.y = 193.0 + float(i % 2) * 9.0
		person.set("face_left", x > 630.0)
		_steps(person)
	var storm := _node(Node2D.new(), "Badai", scene) as Node2D
	storm.set_script(load("res://scripts/world/storm.gd"))
	var talk := _node(Node.new(), "Dialogue", scene)
	talk.set_script(load("res://scripts/dialogue/dialogue_player.gd"))
	var story := _node(Node2D.new(), "Cerita", scene) as Node2D
	story.set_script(load("res://scripts/cinematic/spring_story.gd"))


## Four slices named <base>_0 to _3, played as one animation.
func _slice_frames(base: String, speed: float) -> SpriteFrames:
	var frames := SpriteFrames.new()
	frames.set_animation_speed(&"default", speed)
	for i in 4:
		frames.add_frame(&"default", _texture("%s_%d" % [base, i]))
	return frames


func _background(root: Node) -> void:
	var back := _node(Node2D.new(), "Background", root) as Node2D
	back.z_index = -10
	for spec: Array in [["Sky", 0.0, "station_background_sky", 512, 5], ["Clouds", 0.08, "station_background_clouds", 512, 5],
			["Far", 0.2, "station_city_far", 1024, 3], ["Mid", 0.5, "desa_mid", 1024, 3]]:
		var layer := _node(Parallax2D.new(), spec[0], back) as Parallax2D
		layer.scroll_scale = Vector2(spec[1], 1.0)
		layer.repeat_size = Vector2(spec[3], 0)
		layer.repeat_times = spec[4]
		var art := _node(Sprite2D.new(), "Art", layer) as Sprite2D
		art.texture = load((EXPORTS if spec[0] == "Mid" else STATION_EXPORTS) + spec[2] + ".png")
		art.centered = false
		match spec[0]:
			"Sky":
				_rect(layer, "SkyLight", Rect2(0, 0, 512, 240), "environment/sky_light").add_to_group(&"sky_light", true)
			"Clouds":
				layer.autoscroll = Vector2(-3, 0)
				layer.add_to_group(&"clouds", true)
			"Far":
				var air := ShaderMaterial.new()
				air.shader = load("res://shaders/environment/background_haze.gdshader") as Shader
				art.material = air
			"Mid":
				art.material = _window_glow(PANES, FAR_EDGES)
				# In the streets behind, some have gone to bed.
				(art.material as ShaderMaterial).set_shader_parameter("at_home", 0.6)
				_shade(art.material, 0.7, 192.0)


func _scenery(root: Node) -> void:
	var trees := _node(Node2D.new(), "Trees", _node(Node2D.new(), "Effects", root)) as Node2D
	trees.z_index = -6
	for i in TREES.size():
		var tree := _slice(trees, TREES[i][0], TREES[i][1], FLOOR, "Tree%d" % (i + 1))
		var sway: Array = SWAY[TREES[i][0]]
		tree.material = _wind(tree, sway[0], sway[1], sway[2])
	var scenery := _node(Node2D.new(), "Scenery", root) as Node2D
	scenery.z_index = -5
	var glow := _window_glow(PANES, HOUSE_EDGES)
	glow.set_shader_parameter("at_home", 1.0)
	_shade(glow, 0.9, 0.0)
	for spec: Array in HOUSES:
		_slice(scenery, spec[0], spec[1], FLOOR, spec[2]).material = glow
	var lamp_glow := _window_glow([] as Array[Color], [])
	for i in LAMPS.size():
		_slice(scenery, "lamp", LAMPS[i], FLOOR, "lamp%d" % (i + 1)).material = lamp_glow
	for i in PROPS.size():
		_slice(scenery, PROPS[i][0], PROPS[i][1], FLOOR, "%s%d" % [PROPS[i][0], i])
	for i in BANANAS.size():
		var banana := _slice(scenery, BANANAS[i][0], BANANAS[i][1], FLOOR, "pisang%d" % (i + 1))
		banana.material = _wind(banana, 40.0, 100.0, 3.0)
		# Broad wet leaves would glare under the lamps.
		banana.self_modulate = Color(0.72, 0.78, 0.74)
	var greenery := _node(Node2D.new(), "Greenery", root) as Node2D
	greenery.z_index = -5
	for i in GREENERY.size():
		var plant := _slice(greenery, GREENERY[i][0], GREENERY[i][1], FLOOR + 1.0, "%s%d" % [GREENERY[i][0], i])
		if GREENERY[i][0].begins_with("rumput"):
			plant.material = _grass_interact(plant)
		else:
			plant.material = _wind(plant, 2.0, 16.0, 2.0)
	var pusher := preload("res://scripts/world/grass_pusher.gd").new()
	pusher.name = "GrassPusher"
	root.add_child(pusher)
	pusher.owner = root
	for spec: Array in CARTS:
		_slice(scenery, spec[0] + "_belakang", spec[1]).material = lamp_glow


## Carts and the chess table are drawn after the people behind them.
func _counters(root: Node) -> void:
	var fronts := _node(Node2D.new(), "Counters", root) as Node2D
	fronts.z_index = -1
	for spec: Array in CARTS:
		_slice(fronts, spec[0], spec[1])
	_slice(fronts, "meja_catur", 375)


func _shade(material: Material, amount: float, ground: float) -> void:
	(material as ShaderMaterial).set_shader_parameter("depth_shade", amount)
	(material as ShaderMaterial).set_shader_parameter("ground", ground)


func _ground(root: Node) -> void:
	var body := _solid_ground(root, WIDTH)
	# In lengths, so each stretch is lit only by the lamps near it.
	var road := load(EXPORTS + "desa_jalan.png") as Texture2D
	for i in ceili(WIDTH / 512.0):
		var stretch := _node(Sprite2D.new(), "Road%d" % (i + 1), body) as Sprite2D
		stretch.texture = road
		stretch.centered = false
		stretch.position = Vector2(i * 512.0, FLOOR)


func _litter(root: Node) -> void:
	var puddles := _node(Node2D.new(), "Puddles", root) as Node2D
	for i in PUDDLES.size():
		var water := _rect(puddles, "Puddle%d" % (i + 1), PUDDLES[i], "environment/water_reflection")
		var material := water.material as ShaderMaterial
		material.set_shader_parameter("gap", 6.0)
		material.set_shader_parameter("sky_share", 0.5)
		material.set_shader_parameter("sky", Color(0.72, 0.86, 1.0))
		material.set_shader_parameter("strength", 0.9)
	var litter := _node(Node2D.new(), "Litter", root) as Node2D
	for i in LITTER.size():
		_slice(litter, LITTER[i][0], LITTER[i][1], LITTER[i][2], "%s%d" % [LITTER[i][0], i])


func _dogs(root: Node) -> void:
	var dogs := _node(Node2D.new(), "Dogs", root) as Node2D
	var sheet := load(EXPORTS + "anjing.png") as Texture2D
	for i in DOGS.size():
		var dog := _node(Node2D.new(), "Dog%d" % (i + 1), dogs) as Node2D
		dog.set_script(load("res://scripts/world/stray_dog.gd"))
		dog.position = Vector2(DOGS[i][0], DOGS[i][1])
		dog.z_index = 1
		dog.visible = false
		dog.set("stops", DOGS[i][3])
		_shadow(dog)
		var frames := SpriteFrames.new()
		frames.remove_animation(&"default")
		# name, first column, count, speed
		# A paw on the ground goes back 2 px a frame, so 12 frames a second matches the pace.
		for spec: Array in [["idle", 0, 4, 3.0], ["sit", 4, 4, 3.5], ["walk", 8, 8, 12.0], ["bark", 16, 4, 6.0], ["sleep", 20, 4, 1.4]]:
			frames.add_animation(spec[0])
			frames.set_animation_speed(spec[0], spec[3])
			for f: int in spec[2]:
				var texture := AtlasTexture.new()
				texture.atlas = sheet
				texture.region = Rect2((spec[1] + f) * 48, DOGS[i][2] * 32, 48, 32)
				frames.add_frame(spec[0], texture)
		var sprite := _node(AnimatedSprite2D.new(), "Sprite", dog) as AnimatedSprite2D
		sprite.sprite_frames = frames
		sprite.animation = &"idle"
		sprite.position = Vector2(0, -16)
		dog.set("pace", 24.0)
		var voice := _node(AudioStreamPlayer2D.new(), "Bark", dog) as AudioStreamPlayer2D
		voice.stream = load(SOUND + "bark.wav")
		voice.volume_db = -13.0
		voice.max_distance = 420.0
		voice.pitch_scale = 1.0 + (i - 1) * 0.18


func _late_night(root: Node) -> void:
	var night := _node(Node.new(), "LateNight", root)
	night.set_script(load("res://scripts/world/late_night.gd"))
	var leavers := []
	for spec: Array in PEOPLE:
		if not spec[0] in UP_LATE:
			leavers.append(["NPCs/" + spec[0], NAN])
	for spec: Array in WALKERS:
		leavers.append(["Walkers/" + spec[0], NAN])
	night.set("leavers", leavers)
	night.set("strays", PackedStringArray(["Dogs/Dog1", "Dogs/Dog2", "Dogs/Dog3"]))
	night.set("smoke", PackedStringArray(["Smoke/Wajan", "Smoke/Arang"]))
	night.set("sounds", PackedStringArray(["Sound/Wajan", "Sound/Arang", "Sound/Warga"]))
	var windows := []
	for spec: Array in HOUSES:
		windows.append(["Scenery/" + spec[2], 0.25])
	windows.append(["Background/Mid/Art", 0.15])
	night.set("windows", windows)
	var events := _node(Node2D.new(), "Events", root) as Node2D
	events.set_script(load("res://scripts/world/village_events.gd"))
	events.set("events", [&"kentongan", &"howl", &"dogs", &"cats", &"window"] as Array[StringName])
	events.set("first_wait", 7.0)
	events.set("wait", Vector2(14.0, 26.0))


func _people(root: Node) -> void:
	var people := _node(Node2D.new(), "NPCs", root) as Node2D
	people.z_index = -1
	for spec: Array in PEOPLE:
		var person := _person(people, spec[0], _look(spec[2]), spec[3], NPC, spec[7])
		person.set("kind", spec[1])
		person.set("face_left", spec[4])
		person.set("activity", StringName(spec[5]))
		person.set("greeting", spec[6])
		if OFFERS.has(spec[0]):
			var offer: Array = OFFERS[spec[0]]
			var talk := _interactable(person, "Talk", offer[1], offer[4], offer[2], offer[3])
			talk.speaker_name = offer[0]
			talk.extra_lines = PackedStringArray([offer[5]])


func _walkers(root: Node) -> void:
	var walkers := _node(Node2D.new(), "Walkers", root) as Node2D
	walkers.y_sort_enabled = true
	for spec: Array in WALKERS:
		var walker := _person(walkers, spec[0], CHILD if spec[0] == "Bocah" else _look(spec[1]), spec[2], WALKER)
		walker.position.y = spec[3]
		# On the road they pass in front of Raka, on the porches behind him.
		walker.z_index = 1 if spec[3] > FLOOR else -1
		walker.set("pace", spec[4])
		walker.set("rides", spec[5])
		walker.set("company", spec[6])
		walker.set("stops", spec[7])


func _smoke_and_fireflies(root: Node) -> void:
	var smoke := _node(Node2D.new(), "Smoke", root) as Node2D
	smoke.z_index = -1
	for spec: Array in [["Wajan", Vector2(721, 157), 0.75, Color(0.92, 0.94, 1.0)],
			["Arang", Vector2(826, 157), 1.0, Color(0.86, 0.86, 0.9)]]:
		var puff := (load("res://scenes/objects/food_smoke.tscn") as PackedScene).instantiate() as CPUParticles2D
		_node(puff, spec[0], smoke)
		puff.position = spec[1]
		puff.set("rate", spec[2])
		puff.color = spec[3]
	var flies := _node(CPUParticles2D.new(), "Fireflies", root.get_node("Effects")) as CPUParticles2D
	flies.position = Vector2(1537, 150)
	flies.z_index = -4
	flies.amount = 9
	flies.lifetime = 5.0
	flies.preprocess = 5.0
	flies.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	flies.emission_rect_extents = Vector2(60, 30)
	flies.gravity = Vector2.ZERO
	flies.spread = 180.0
	flies.initial_velocity_min = 3.0
	flies.initial_velocity_max = 8.0
	flies.material = _additive()
	var blink := Gradient.new()
	blink.offsets = PackedFloat32Array([0.0, 0.2, 0.4, 0.6, 0.8, 1.0])
	var on := Color(0.8, 1.0, 0.45, 0.95)
	var off := Color(on, 0.05)
	blink.colors = PackedColorArray([off, on, off, on, off, Color(on, 0.0)])
	flies.color_ramp = blink
	_dust(root.get_node("Effects"))


func _interactables(root: Node) -> void:
	var points := _node(Node2D.new(), "Interactables", root)
	for spec: Array in EXAMINE:
		_interactable(points, spec[0], spec[2], spec[3]).position = Vector2(spec[1], FLOOR)
	_door(points, "RakaDoor", 1208.0, "Masuk rumah", GROUND_FLOOR, &"Start")
	# The dead end at night is the way to school by day.
	_door(points, "Ujung", 1576.0, "Ke SDN 1 Arunika", SCHOOL, &"Start")
	var end := points.get_node("Ujung")
	# The way to the square, open from the morning Fillya calls him there.
	_door(points, "KeAlunAlun", 40.0, "Ke Aloen Aloen Arunika", ALUN_ALUN, &"FromVillage")
	var square := points.get_node("KeAlunAlun")
	square.set_script(load("res://scripts/interaction/flag_door.gd"))
	square.set("prompt_text", "Ke Aloen Aloen Arunika")
	square.set("message", "Alun-alun masih jauh dan belum ada urusan ke sana.")
	square.set("required_flag", &"morning_call_done")
	end.set_script(load("res://scripts/interaction/day_door.gd"))
	end.set("prompt_text", "Ke SDN 1 Arunika")
	end.set("message", "Jalan ke sekolah gelap banget jam segini. Besok pagi aja.")
	end.set("target_scene", SCHOOL)
	end.set("target_spawn", &"Start")
	_slice(root.get_node("Scenery"), "papan_sdn", 1567.0, FLOOR, "PapanSekolah")
	_slice(root.get_node("Scenery"), "sepeda", 1250.0, FLOOR, "Sepeda")
	var under := _slice(root.get_node("Scenery"), "ao_bulat", 1250.0, FLOOR + 5.0, "SepedaShade")
	under.scale.x = 0.85
	under.z_index = 6
	var ride := _node(Node2D.new(), "Ride", root) as Node2D
	ride.z_index = 1
	ride.set_script(load("res://scripts/cinematic/school_ride.gd"))
	ride.set("to_x", WIDTH - 24.0)
	ride.set("next", SCHOOL)
	# Coming home from school: in from the east end and up to the door.
	var home := _node(Node2D.new(), "RideHome", root) as Node2D
	home.z_index = 1
	home.set_script(load("res://scripts/cinematic/school_ride.gd"))
	home.set("flag", &"riding_home")
	home.set("from_x", WIDTH - 24.0)
	home.set("to_x", 1236.0)
	home.set("home_scene", GROUND_FLOOR)
	var bike := _interactable(points, "Sepeda", "Antar Adik ke sekolah", "")
	bike.set_script(load("res://scripts/interaction/bike_point.gd"))
	bike.prompt_text = "Antar Adik ke sekolah"
	bike.position = Vector2(1250.0, FLOOR)
	bike.set("ride", NodePath("../../Ride"))
	bike.set("bicycle", NodePath("../../Scenery/Sepeda"))


func _lights(root: Node) -> void:
	var halos := _node(Node2D.new(), "LampGlows", root.get_node("Effects")) as Node2D
	halos.z_index = -4
	var lights := _node(Node2D.new(), "Lights", root)
	for i in LAMPS.size():
		_glow(halos, "Glow%d" % (i + 1), Vector2(LAMPS[i], FLOOR - 73.0), 22, Color(1.0, 0.82, 0.5, 0.2))
		var lamp := _lamp(lights, "Lamp%d" % (i + 1), Vector2(LAMPS[i], FLOOR - 71.0), 84, 1.1, 0.5)
		# The last one in the street has been about to go for years.
		lamp.set("flickers", i == LAMPS.size() - 1)
	for spec: Array in LIGHTS:
		_lamp(lights, spec[0], spec[1], spec[2], spec[3])


func _foreground(root: Node) -> void:
	var front := _node(Parallax2D.new(), "Foreground", root) as Parallax2D
	front.z_index = 5
	front.scroll_scale = Vector2(1.25, 1.0)
	front.repeat_size = Vector2(1024, 0)
	front.repeat_times = 4
	for spec: Array in [[40, 252], [430, 256], [760, 251]]:
		var bush := _slice(front, "semak", spec[0], spec[1], "Semak%d" % spec[0])
		bush.material = _wind(bush, 40.0, 64.0, 1.5)


func _sound(root: Node) -> void:
	var sound := _node(Node.new(), "Sound", root)
	sound.set_script(load("res://scripts/world/place_audio.gd"))
	sound.set("music", load(SOUND + "music.wav"))
	sound.set("music_volume", -19.0)
	sound.set("ambience", load(SOUND + "night.wav"))
	sound.set("ambience_volume", -13.0)
	sound.set("day_ambience", load(SOUND + "morning.wav"))
	sound.set("day_music", load(SOUND + "music_pagi.wav"))
	sound.set("night_only", PackedStringArray(["Warga"]))
	sound.set("bell", load(SOUND + "bicycle_bell.wav"))
	sound.set("vehicle", load(SOUND + "motorbike.wav"))
	sound.set("places", [
		["Wajan", load(SOUND + "frying.wav"), Vector2(721, 160), -13.0, 230.0],
		["Arang", load(SOUND + "grill.wav"), Vector2(826, 160), -13.0, 230.0],
		["Warga", load(SOUND + "neighbours.wav"), Vector2(390, 150), -16.0, 280.0],
	])
