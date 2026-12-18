extends "res://tools/area_builder.gd"
## Builds the two floors of Raka's house from the layout below.
##   godot --headless --path . --script res://tools/build_raka_house.gd -- [--force]
## It overwrites ground_floor.tscn and upper_floor.tscn, so it asks for --force once they
## exist.

const DIR := "res://scenes/areas/raka_house/"
const EXPORTS := "res://assets/environments/raka_house/exports/"
const PEOPLE_SHEET := "res://assets/environments/desa_pendek/exports/desa_warga.png"
const SOUND := "res://assets/audio/desa_pendek/"
const VILLAGE := "res://scenes/areas/desa_pendek/desa_pendek.tscn"
const WIDTH := 576
const STAIRS := 268.0
const TIDUR := "res://assets/environments/desa_pendek/exports/tidur.png"
## Sheet rows of the family.
const MOTHER := 5
const SISTER := preload("res://resources/characters/anak_adikrumah_frames.tres")
const UNIFORM := preload("res://resources/characters/anak_adikpagi_frames.tres")

## [node name, x, prompt, text]
const DOWNSTAIRS := [
	["Sandals", 78, "Lihat rak sandal", "Sandal jepit gua masih ada. Kirain udah dipake orang."],
	["Sofa", 129, "Lihat sofa", "Sofa ijo. Yang robek ditutup bantal, kayak dulu."],
	["FamilyPhotos", 204, "Lihat foto keluarga", "Foto-foto lama. Yang kecil itu gua sama Adik. Rambut gua emang udah gitu dari dulu."],
	["Television", 416, "Lihat TV", "Bola lagi. Nggak ada yang nonton, tapi nggak boleh dimatiin."],
	["Dinner", 466, "Buka tudung saji", "Sayur asem, tempe, sambel. Disisain banyak banget."],
	["Rice", 546, "Lihat penanak nasi", "Nasinya masih anget. Pasti sengaja nunggu."],
]
const UPSTAIRS := [
	["MathPosters", 84, "Lihat poster rumus", "Pythagoras sama turunan. Ditempel waktu mau ujian, terus lupa dicopot."],
	["Bag", 122, "Lihat tas", "Buku semester lalu, masih numpuk di situ. Nanti aja beresinnya."],
	["Books", 166, "Lihat rak buku", "Kalkulus, aljabar linear, algoritma. Yang tipis paling bawah malah komik."],
	["Trophy", 128, "Lihat piala", "Juara tiga olimpiade matematika kabupaten. Yang perunggu paling bangga, gara-gara Bapak nangis."],
	["Headphones", 200, "Lihat headset", "Busanya udah ngelupas. Masih nyala sebelah."],
	["Guitar", 76, "Lihat gitar", "Senarnya putus satu dari zaman kapan. Janjinya mau diganti."],
	["Balcony", 311, "Lihat ke luar", "Dari sini lampu kampung keliatan semua. Asap satenya juga."],
	["SisterDrawings", 380, "Lihat gambar Adik", "Kereta, laut, sama dua orang main layangan. Yang tinggi kayaknya gua."],
	["SisterBooks", 420, "Lihat rak Adik", "Buku gambar semua. Buku PR-nya diselipin paling bawah."],
	["SisterBed", 520, "Lihat kasur Adik", "Rapi. Berarti baru dimarahin."],
]


func _init() -> void:
	scenes = DIR
	exports = EXPORTS
	if ResourceLoader.exists(DIR + "ground_floor.tscn") and not "--force" in OS.get_cmdline_user_args():
		print("The house already exists; pass --force to rebuild it.")
		quit(1)
		return
	var ok := _save(_ground_floor(), "ground_floor")
	ok = _save(_upper_floor(), "upper_floor") and ok
	print("HOUSE=", "OK" if ok else "FAILED")
	quit(0 if ok else 1)


func _ground_floor() -> Node:
	var root := _floor("RakaGroundFloor", "rumah_bawah", DOWNSTAIRS)
	root.mission = PackedStringArray(["Udah di rumah", "Kamar Raka di lantai atas."])
	var people := _node(Node2D.new(), "NPCs", root) as Node2D
	people.z_index = -1
	var mother := _person(people, "Ibu", _person_frames(PEOPLE_SHEET, MOTHER, 3.0), 500, "res://scripts/characters/npc.gd", ["Ibu", [
		"Raka? Wis tekan, Le?",
		"Raka: Nggih, Bu. Wis.",
		"Capek, ya? Tasnya taruh dulu. Kalau lapar, makanan masih ada.",
		"Raka: Nggih, Bu. Matur nuwun."],
		["Wis mangan durung, Le? Ojo turu nek durung mangan.", "Raka: Nggih, Bu. Sebentar lagi."]])
	mother.set("activity", &"cook")
	mother.set("greeting", "Sapa iku? Raka?")
	var front := _node(Node2D.new(), "Counters", root) as Node2D
	front.z_index = -1
	_plain(front, "Table", "meja_makan", 468)

	var walkers := _node(Node2D.new(), "Walkers", root) as Node2D
	walkers.z_index = -1
	var sister := _person(walkers, "Adik", SISTER, 360, "res://scripts/characters/walker.gd", ["Adik", [
		"Mas Raka! Oleh-olehku endi?",
		"Raka: Baru juga masuk, udah ditodong.",
		"Roti A, lho. Kan wis janji!",
		"Raka: Iyo, ada. Bongkar tas dulu.",
		"Hehe. Kamarmu wis tak sapu, Mas. Bayare roti."],
		["Mas, iki gambarku apik, ora?", "Raka: Apik. Itu... kucing?", "Iki Mas Raka!"]])
	sister.set("pace", 26.0)
	sister.set("greeting", "Mas Raka teko!")
	# Drawing on her stool, off to see what is on, then to the kitchen to ask.
	sister.set("stops", [[360.0, 16.0, "act", false], [408.0, 7.0, "idle", false, "Wah, meh gol!"],
		[444.0, 6.0, "idle", false, "Bu, masak opo?"]])
	_lights(root, [["Sitting", 130, 96], ["Hall", 230, 92], ["Family", 388, 92], ["Kitchen", 494, 92]])
	_television(root)
	_shadows(root)
	_sun_beams(root, [[110, 108, 34], [516, 98, 26]])
	var points := root.get_node("Interactables")
	_door(points, "FrontDoor", 44.0, "Keluar rumah", VILLAGE, &"FromHouse")
	_door(points, "StairsUp", STAIRS, "Naik ke atas", DIR + "upper_floor.tscn", &"Start")
	_sound(root, [["Television", load(SOUND + "television.wav"), Vector2(416, 156), -20.0, 200.0],
		["Clock", load(SOUND + "clock.wav"), Vector2(160, 112), -22.0, 130.0],
		["Wajan", load(SOUND + "frying.wav"), Vector2(518, 160), -24.0, 150.0]])
	_late_night(root, [["NPCs/Ibu", STAIRS], ["Walkers/Adik", STAIRS]], [], ["Sound/Wajan"])
	_morning(root)
	_lunch(root)
	_spawns(root, {"Start": 60.0, "FromUpstairs": STAIRS})
	return root


func _upper_floor() -> Node:
	var root := _floor("RakaUpperFloor", "rumah_atas", UPSTAIRS)
	_lights(root, [["Raka", 86, 96], ["Landing", 290, 84], ["Sister", 446, 100]])
	_lamp(root.get_node("Lights"), "Desk", Vector2(224, 158), 40, 0.7)
	_lamp(root.get_node("Lights"), "Monitor", Vector2(212, 154), 30, 0.45).set("color", Color(0.55, 0.85, 1.0))
	_door(root.get_node("Interactables"), "StairsDown", STAIRS, "Turun ke bawah", DIR + "ground_floor.tscn", &"FromUpstairs")
	_sound(root, [])
	_shadows(root)
	_sun_beams(root, [[114, 104, 30], [301, 131, 20], [436, 104, 30]])
	_sleeper(root, "Adik", 1, Vector2(516, 180), "Lihat Adik",
			"Adik udah pules, ketutup selimut sampai kepala. Besok aja bongkar oleh-olehnya.")
	_late_night(root, [], [["Sleepers/Adik", "", "Interactables/SisterBed"]], [])
	_sleeper(root, "Raka", 0, Vector2(52, 180))
	var points := root.get_node("Interactables")
	_action(points, "Bed", 46.0, "Tidur", "sleep_point").set("lump", NodePath("../../Sleepers/Raka"))
	_action(points, "Wardrobe", 101.0, "Ganti baju", "wardrobe_point")
	var desk := _action(points, "Desk", 212.0, "Pakai komputer", "pc_point")
	desk.set("message", "Programnya masih kebuka. 'Hello, world.' Dulu segini aja udah bangga.")
	_afternoon(root)
	var morning := _node(Node.new(), "Morning", root)
	morning.set_script(load("res://scripts/world/morning.gd"))
	_day_windows(root, "pagi_atas")
	morning.set("laid", PackedStringArray())
	morning.set("day_windows", PackedStringArray(["DayWindows"]))
	_murkala(root)
	_spawns(root, {"Start": STAIRS})
	return root


## The picture, the light it throws into the room, and the light on the things round it.
func _television(root: Node) -> void:
	var tv := _node(Node2D.new(), "Tv", root) as Node2D
	tv.z_index = -3
	_rect(tv, "Screen", Rect2(402, 146, 28, 19), "lighting/tv_screen")
	var spill := _rect(tv, "Spill", Rect2(341, 122, 150, 80), "lighting/tv_spill")
	spill.z_index = 6
	var light := _lamp(tv, "Light", Vector2(416, 158), 46, 0.3)
	# Its own flicker takes the place of a lamp's, day and night.
	light.set_script(load("res://scripts/world/tv_light.gd"))
	(light as PointLight2D).color = Color(0.55, 0.78, 1.0)


func _shadows(root: Node) -> void:
	var shadows := _node(Node2D.new(), "Shadows", root) as Node2D
	shadows.z_index = -2
	shadows.set_script(load("res://scripts/world/cast_shadows.gd"))
	shadows.set("minimum_strength", 0.7)


## Each window is [left, top, width] of its glass.
func _sun_beams(root: Node, windows: Array) -> void:
	var beams := _node(Node2D.new(), "SunBeams", root) as Node2D
	beams.z_index = 3
	beams.set_script(load("res://scripts/world/sun_beams.gd"))
	beams.visible = false
	for i in windows.size():
		var glass: Array = windows[i]
		var beam := _rect(beams, "Beam%d" % (i + 1), Rect2(glass[0] + 3, glass[1] + 4, 170, 196 - glass[1] - 4),
				"lighting/sunbeam")
		(beam.material as ShaderMaterial).set_shader_parameter("mouth", float(glass[2] - 4))


## Something that does a thing rather than says one.
func _action(points: Node, node_name: String, x: float, prompt: String, script: String) -> Area2D:
	var point := (load("res://scenes/objects/interactable.tscn") as PackedScene).instantiate() as Area2D
	point.set_script(load("res://scripts/interaction/%s.gd" % script))
	_node(point, node_name, points)
	point.position = Vector2(x, FLOOR)
	point.set("prompt_text", prompt)
	return point


func _day_windows(root: Node, art: String) -> void:
	var windows := _node(Sprite2D.new(), "DayWindows", root) as Sprite2D
	windows.z_index = -4
	windows.texture = load(EXPORTS + art + ".png")
	windows.centered = false
	windows.visible = false


func _morning(root: Node) -> void:
	_day_windows(root, "pagi_bawah")
	_plain(root.get_node("Counters"), "Breakfast", "sarapan", 468).visible = false
	var breakfast := root.get_node("Counters/Breakfast")
	breakfast.get_parent().remove_child(breakfast)
	root.add_child(breakfast)
	(breakfast as Node2D).z_index = -1
	var morning := _node(Node.new(), "Morning", root)
	morning.set_script(load("res://scripts/world/morning.gd"))
	morning.set("laid", PackedStringArray(["Breakfast"]))
	morning.set("day_windows", PackedStringArray(["DayWindows"]))
	morning.set("cleared", PackedStringArray(["Counters/Table"]))
	morning.set("people", [
		{"path": "NPCs/Ibu", "greeting": "Raka, ayo sarapan!", "lines": [
			"Wis tangi, Le? Sarapan sik, Ibu gawe sego goreng.",
			"Raka: Nggih, Bu. Wangine tekan ndhuwur.",
			"Adimu kae kandhani, ojo ngalamun wae. Selak telat.",
			"Raka: Siap, Bu."]},
		{"path": "Walkers/Adik", "gone": &"took_sister", "greeting": "Mas, tangi tenan?", "frames": UNIFORM,
			"stops": [[440.0, 16.0, "act", false], [392.0, 4.0, "idle", false, "Sepatuku endi, yo?"], [440.0, 14.0, "act", false]],
			"lines": [
				"Mas, cepet! Nyong arep mangkat sekolah.",
				"Raka: Yo sarapane dientekke sik.",
				"Mengko Mas sing ngeterke sekolah, yo? Numpak sepeda!",
				"Raka: Iyo, iyo."]},
	])


## The sister coming up to ask for the market, once he is done at the computer.
func _afternoon(root: Node) -> void:
	var talk := _node(Node.new(), "Dialogue", root)
	talk.set_script(load("res://scripts/dialogue/dialogue_player.gd"))
	var visit := _node(Node2D.new(), "Visit", root) as Node2D
	visit.set_script(load("res://scripts/cinematic/market_invite.gd"))
	visit.set("market", "res://scenes/areas/jalan_sawah/jalan_sawah.tscn")
	var sister := _person(visit, "Adik", SISTER, 330.0, "res://scripts/characters/actor.gd")
	sister.z_index = -1
	_steps(sister)


## The talk in his room and the book of tales, after the blessed water.
func _murkala(root: Node) -> void:
	exports = "res://assets/environments/murkala/exports/"
	_load_slices("murkala")
	exports = EXPORTS
	var scene := _node(Node2D.new(), "Murkala", root) as Node2D
	scene.set_script(load("res://scripts/cinematic/murkala_story.gd"))
	var seated := _node(AnimatedSprite2D.new(), "Duduk", scene) as AnimatedSprite2D
	var frames := SpriteFrames.new()
	frames.set_animation_speed(&"default", 1.4)
	for i in 2:
		frames.add_frame(&"default", _texture("raka_duduk_%d" % i))
	seated.sprite_frames = frames
	seated.position = Vector2(210, FLOOR - 32.0)
	seated.visible = false
	var talk := _node(Node.new(), "Dialogue", scene)
	talk.set_script(load("res://scripts/dialogue/dialogue_player.gd"))


## Lunch after school: a laid table over the plain one, and the scene that sits them down at it.
func _lunch(root: Node) -> void:
	var laid := _plain(root.get_node("Counters"), "Lunch", "makan_siang", 468)
	laid.visible = false
	laid.get_parent().remove_child(laid)
	root.add_child(laid)
	(laid as Node2D).z_index = -1
	var talk := _node(Node.new(), "Dialogue", root)
	talk.set_script(load("res://scripts/dialogue/dialogue_player.gd"))
	var lunch := _node(Node.new(), "LunchScene", root)
	lunch.set_script(load("res://scripts/cinematic/lunch_scene.gd"))
	lunch.set("mother", NodePath("NPCs/Ibu"))
	lunch.set("sister", NodePath("Walkers/Adik"))
	lunch.set("plain_table", NodePath("Counters/Table"))
	lunch.set("laid_table", NodePath("Lunch"))


## Someone under a blanket; no face shows. `at` is the middle of the blanket's foot.
func _sleeper(root: Node, who: String, row: int, at: Vector2, prompt: String = "", text: String = "") -> void:
	var sleepers := root.get_node_or_null("Sleepers")
	if sleepers == null:
		sleepers = _node(Node2D.new(), "Sleepers", root)
		(sleepers as Node2D).z_index = -2
	var body := _node(Node2D.new(), who, sleepers) as Node2D
	body.position = Vector2(at.x, FLOOR)
	body.visible = false
	var frames := SpriteFrames.new()
	frames.set_animation_speed(&"default", 0.6)
	for i in 2:
		var texture := AtlasTexture.new()
		texture.atlas = load(TIDUR) as Texture2D
		texture.region = Rect2(i * 64, row * 32, 64, 32)
		frames.add_frame(&"default", texture)
	var sprite := _node(AnimatedSprite2D.new(), "Sprite", body) as AnimatedSprite2D
	sprite.sprite_frames = frames
	sprite.autoplay = "default"
	sprite.position = Vector2(0, at.y - FLOOR - 16.0)
	if prompt:
		_interactable(body, "Talk", prompt, text).enabled = false


func _late_night(root: Node, leavers: Array, sleepers: Array, sounds: PackedStringArray) -> void:
	var night := _node(Node.new(), "LateNight", root)
	night.set_script(load("res://scripts/world/late_night.gd"))
	night.set("leavers", leavers)
	night.set("sleepers", sleepers)
	night.set("sounds", sounds)


## What both floors have: the drawn room, something to stand on and things to look at.
func _floor(node_name: String, art: String, examine: Array) -> Area:
	var root := _node(Area.new(), node_name) as Area
	root.bounds = Rect2(0, 0, WIDTH, 240)
	root.profile = load("res://resources/areas/raka_house.tres")
	var room := _node(Sprite2D.new(), "Room", root) as Sprite2D
	room.z_index = -5
	room.texture = load(EXPORTS + art + ".png")
	room.centered = false
	room.material = _window_glow([] as Array[Color], [])
	var body := _solid_ground(root, WIDTH)
	# The drawn walls are 16 px thick.
	(body.get_node("LeftWall") as Node2D).position.x += 16.0
	(body.get_node("RightWall") as Node2D).position.x -= 16.0
	var points := _node(Node2D.new(), "Interactables", root)
	for spec: Array in examine:
		_interactable(points, spec[0], spec[2], spec[3]).position = Vector2(spec[1], FLOOR)
	var chatter := _node(Node2D.new(), "Chatter", root) as Node2D
	chatter.set_script(load("res://scripts/world/chatter.gd"))
	chatter.z_index = 4
	_node(Node2D.new(), "Lights", root)
	return root


func _lights(root: Node, lamps: Array) -> void:
	for spec: Array in lamps:
		_lamp(root.get_node("Lights"), spec[0], Vector2(spec[1], 104), spec[2] + 12.0, 0.75)


## The night outside, heard through the walls, and whatever makes a sound in here.
func _sound(root: Node, places: Array) -> void:
	var sound := _node(Node.new(), "Sound", root)
	sound.set_script(load("res://scripts/world/place_audio.gd"))
	sound.set("ambience", load(SOUND + "night.wav"))
	sound.set("ambience_volume", -25.0)
	sound.set("day_ambience", load(SOUND + "morning.wav"))
	sound.set("day_music", load(SOUND + "music_pagi.wav"))
	sound.set("places", places)
