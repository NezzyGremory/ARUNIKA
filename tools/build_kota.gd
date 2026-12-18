extends "res://tools/area_builder.gd"
## Builds the centre of Arunika at night after rain: the walk on which Raka sees Fillya home.
## Its story is scripts/cinematic/kota_story.gd.
##   godot --headless --path . --script res://tools/build_kota.gd -- [--force]
## Art: assets/environments/kota (Aseprite), Janji Jawa from the school street, puddles from murkala.

const DIR := "res://scenes/areas/kota/"
const ART := "res://assets/environments/kota/exports/"
const DESA := "res://assets/environments/desa_pendek/exports/"
const MURKALA := "res://assets/environments/murkala/exports/"
const PASAR := "res://assets/environments/pasar/exports/"
const ALUN := "res://assets/environments/alun_alun/exports/"
const POHON := "res://assets/environments/shared/exports/"
const SHARED := "res://assets/environments/shared/exports/"
const WIDTH := 2480

## Flower pots and planters against the walls: [slice, x]. From the shared planting sheet.
const POTS := [["pot_kotak", 8.0], ["pot_panjang", 268.0], ["hamparan_bunga", 362.0], ["pot_tinggi", 558.0], ["bak_batu", 806.0], ["pagar_bunga", 992.0],
	["pot_kotak", 1046.0], ["pot_panjang", 1315.0], ["semak_a", 1410.0], ["hamparan_bunga", 1832.0], ["pot_tinggi", 1918.0], ["pagar_bunga", 2096.0],
	["pakis", 2464.0]]
## Grass and weeds where the walls meet the pavement: [slice, x]. From the village's flora.
const GRASS := [["rumput_a", 48.0], ["rumput_b", 232.0], ["rumput_c", 306.0], ["kembang", 530.0], ["rumput_a", 596.0], ["rumput_b", 770.0], ["rumput_c", 838.0],
	["rumput_a", 950.0], ["lidah_mertua", 1035.0], ["rumput_b", 1082.0], ["rumput_c", 1340.0], ["rumput_a", 1380.0], ["rumput_b", 1428.0],
	["kembang", 1800.0], ["rumput_a", 1846.0], ["rumput_c", 1888.0], ["rumput_b", 1936.0], ["rumput_a", 2130.0], ["rumput_c", 2470.0]]
## What the town has left lying about: [slice, x]. From the village's litter.
const LITTER := [["kardus", 254.0], ["sampah_a", 583.0], ["ember", 781.0], ["tong_rebah", 1022.0], ["sampah_b", 1084.0],
	["kardus", 1360.0], ["sampah_a", 1798.0], ["tong_penuh", 1938.0]]

## [slice, centre x]
const BUILDINGS := [["ruko_a", 160.0], ["kafe_senja", 420.0], ["lorong_muka", 680.0], ["grafiti", 920.0],
	["kafe", 1205.0], ["indomaret", 1605.0], ["ruko_b", 2040.0], ["minimarket", 2304.0]]
const LAMPS := [290.0, 790.0, 1356.0, 1914.0, 2440.0]

const LIGHTS := [
	[37.0, 118.0, 40.0, Color("58dcf8")], [116.0, 118.0, 42.0, Color("ff8648")], [195.0, 118.0, 40.0, Color("9be870")],
	[420.0, 100.0, 80.0, Color("ffa06a")], [359.0, 150.0, 48.0, Color("ffc078")], [481.0, 150.0, 48.0, Color("ffc078")],
	[680.0, 140.0, 56.0, Color("f09a80")], [680.0, 27.0, 34.0, Color("58dcf8")],
	[860.0, 118.0, 50.0, Color("b884ff")], [985.0, 118.0, 50.0, Color("58dcf8")],
	[1140.0, 140.0, 60.0, Color("ffb86b")], [1265.0, 140.0, 60.0, Color("ffb86b")],
	[1427.0, 80.0, 50.0, Color("6f9dff")], [1540.0, 178.0, 44.0, Color("ffd08a")], [1628.0, 178.0, 44.0, Color("ffd08a")], [1700.0, 178.0, 44.0, Color("ffd08a")],
	[1962.0, 118.0, 40.0, Color("ffce54")], [2037.0, 118.0, 40.0, Color("ff5fa2")], [2115.0, 118.0, 42.0, Color("ffce54")],
	[2304.0, 72.0, 76.0, Color("ff7ac0")], [2238.0, 160.0, 58.0, Color("ff9ad8")], [2372.0, 160.0, 58.0, Color("7ff0d8")],
	[290.0, 52.0, 38.0, Color("ffe6a0")], [790.0, 52.0, 38.0, Color("ffe6a0")], [1356.0, 52.0, 38.0, Color("ffe6a0")], [1914.0, 52.0, 38.0, Color("ffe6a0")], [2440.0, 52.0, 38.0, Color("ffe6a0")],
	# Janji Jawa: its name, and the round sign.
	[1251.0, 84.0, 66.0, Color("ff4a5e")], [1086.0, 118.0, 26.0, Color("ff4a5e")],
]

## Passers-by: [name, sheet, row, y, pace, from, to]
const WALKERS := [
	["Mas1", ALUN, "alun_warga.png", 13, 192.0, 19.0, 120.0, 900.0], ["Mbak1", PASAR, "pasar_warga.png", 7, 192.0, 23.0, 1100.0, 260.0],
	["Bapak1", DESA, "desa_warga.png", 8, 192.0, 16.0, 700.0, 1480.0], ["Mbak2", PASAR, "pasar_warga.png", 2, 192.0, 27.0, 1900.0, 900.0],
	["Mas2", ALUN, "alun_warga.png", 14, 192.0, 21.0, 1350.0, 2240.0], ["Ibu1", DESA, "desa_warga.png", 4, 192.0, 15.0, 2200.0, 1500.0],
]


func _init() -> void:
	scenes = DIR
	if ResourceLoader.exists(DIR + "pusat_kota.tscn") and not "--force" in OS.get_cmdline_user_args():
		print("The city already exists; pass --force to rebuild it.")
		quit(1)
		return
	DirAccess.make_dir_recursive_absolute(DIR)
	exports = DESA
	_load_slices("desa_sekolah")
	exports = MURKALA
	_load_slices("murkala")
	exports = POHON
	_load_slices("pohon")
	_load_slices("tanaman")
	exports = DESA
	_load_slices("desa_sampah")
	_load_slices("desa_flora")
	exports = ART
	_load_slices("kota")
	_load_slices("indomaret")
	var ok := _save(_city(), "pusat_kota")
	print("KOTA=", "OK" if ok else "FAILED")
	quit(0 if ok else 1)


func _city() -> Node:
	var root := _node(Area.new(), "PusatKota") as Area
	root.bounds = Rect2(0, 0, WIDTH, 240)
	root.profile = load("res://resources/areas/desa_pendek.tres")

	var back := _node(Node2D.new(), "Background", root) as Node2D
	back.z_index = -10
	for spec: Array in [["Langit", "langit", 0.0, 0.0], ["Jauh", "jauh", 0.15, -34.0], ["Tengah", "tengah", 0.4, -6.0]]:
		var layer := _parallax(back, spec[0], Vector2(spec[2], 1.0), 512.0, 8)
		var art := _node(Sprite2D.new(), "Art", layer) as Sprite2D
		art.texture = _texture(spec[1])
		art.centered = false
		art.position.y = spec[3]
		if spec[0] == "Langit":
			var bright := CanvasItemMaterial.new()
			bright.light_mode = CanvasItemMaterial.LIGHT_MODE_UNSHADED
			art.material = bright
		else:
			_shine(art, spec[1])

	var alley := _node(Node2D.new(), "Lorong", root) as Node2D
	alley.z_index = -7
	_shine(_slice(alley, "lorong_dalam", 680.0, FLOOR, "Dalam"), "lorong_dalam")
	_shine(_slice(alley, "lorong_tengah", 680.0, FLOOR, "Tengah"), "lorong_tengah")

	var trees := _node(Node2D.new(), "Pohon", root) as Node2D
	trees.z_index = -6
	for spec: Array in [["trembesi", 1330.0], ["mahoni", 1395.0], ["mahoni", 1816.0], ["trembesi", 1902.0], ["tanjung", 2450.0]]:
		_slice(trees, spec[0], spec[1], FLOOR, "%s%d" % [spec[0], int(spec[1])])

	var street := _node(Node2D.new(), "Gedung", root) as Node2D
	street.z_index = -5
	for i in BUILDINGS.size():
		_shine(_slice(street, BUILDINGS[i][0], BUILDINGS[i][1], FLOOR, "%s%d" % [BUILDINGS[i][0], i]), BUILDINGS[i][0])

	var body := _solid_ground(root, WIDTH)
	for i in ceili(WIDTH / 512.0):
		var road := _node(Sprite2D.new(), "Jalan%d" % (i + 1), body) as Sprite2D
		road.texture = _texture("jalan")
		road.centered = false
		road.position = Vector2(i * 512.0, FLOOR)

	_slice(body, "parkiran", 1605.0, FLOOR + 12.0, "Parkiran")

	var things := _node(Node2D.new(), "Perabot", root) as Node2D
	things.z_index = -3
	_slice(things, "tiang_listrik", 1374.0, FLOOR + 2.0, "TiangListrik")
	for x: float in LAMPS:
		_shine(_slice(things, "lampu_jalan", x, FLOOR + 3.0, "Lampu%d" % int(x)), "lampu_jalan")
		_lamp(things, "Cahaya%d" % int(x), Vector2(x, 100), 130.0, 1.3, 0.5)
	# What the shop fronts throw on those who pass.
	for x: float in [100.0, 420.0, 870.0, 985.0, 1150.0, 1260.0, 1560.0, 1690.0, 2040.0, 2304.0]:
		_lamp(things, "Etalase%d" % int(x), Vector2(x, 160), 110.0, 0.8)
	# And the lamp under which she stops.
	_lamp(things, "CahayaBicara", Vector2(1856, 158), 100.0, 0.6)
	for x: float in [545.0, 1062.0]:
		_slice(things, "tong", x, FLOOR + 3.0, "Tong%d" % int(x))
	for x: float in [330.0, 1100.0]:
		_slice(things, "bangku", x, FLOOR + 3.0, "Bangku%d" % int(x))
	var plants := _node(Node2D.new(), "Rimbun", root) as Node2D
	plants.z_index = -3
	var n_green := 0
	for group: Array in [[POTS, FLOOR + 1.0], [LITTER, FLOOR + 4.0], [GRASS, FLOOR + 5.0]]:
		for spec: Array in group[0]:
			n_green += 1
			var thing := _slice(plants, spec[0], spec[1], group[1], "%s%d" % [spec[0], n_green])
			thing.flip_h = n_green % 3 == 0 and not String(spec[0]).begins_with("tong")
	var strings := _node(Node2D.new(), "Untaian", root) as Node2D
	strings.z_index = -4
	for x: float in [162.0, 918.0, 1228.0, 2034.0]:
		_shine(_slice(strings, "untai", x, 46.0 if x < 1200.0 else 62.0, "Untai%d" % int(x)), "untai")

	var water := _node(Node2D.new(), "Genangan", root) as Node2D
	var n := 0
	for spec: Array in [["genangan_besar", 240.0, 217.0], ["genangan_sedang", 560.0, 226.0], ["genangan_besar", 900.0, 222.0],
			["genangan_kecil", 1190.0, 214.0], ["genangan_besar", 1470.0, 225.0], ["genangan_sedang", 1780.0, 216.0], ["genangan_besar", 2080.0, 224.0]]:
		n += 1
		var pool := _node(AnimatedSprite2D.new(), "Genangan%d" % n, water) as AnimatedSprite2D
		var frames := SpriteFrames.new()
		frames.set_animation_speed(&"default", 3.0)
		for f in 4:
			frames.add_frame(&"default", _texture("%s_%d" % [spec[0], f]))
		pool.sprite_frames = frames
		pool.autoplay = "default"
		pool.position = Vector2(spec[1], spec[2])
		pool.modulate = Color(1.3, 1.3, 1.7, 0.9)

	var shine := _rect(root, "AspalBasah", Rect2(0, FLOOR + 17.0, WIDTH, 31), "environment/water_reflection")
	shine.z_index = -1
	var mirror := shine.material as ShaderMaterial
	for key: Array in [["puddle", false], ["gap", 18.0], ["squeeze", 3.2], ["strength", 0.5], ["ripple", 1.2], ["sky_share", 0.25], ["sky", Color(0.28, 0.22, 0.5)]]:
		mirror.set_shader_parameter(key[0], key[1])

	# Behind Raka where they overlap for a moment in a hop.
	var walkers := _node(Node2D.new(), "Walkers", root) as Node2D
	walkers.z_index = -1
	for spec: Array in WALKERS:
		var person := _person(walkers, spec[0], _person_frames(spec[1] + spec[2], spec[3], 3.0), spec[6], "res://scripts/characters/walker.gd")
		person.position.y = spec[4]
		person.set("pace", spec[5])
		person.set("stops", [[spec[6], 2.0, "idle", spec[7] < spec[6]], [spec[7], 3.0, "idle", spec[6] < spec[7]]])

	var fx := _node(Node2D.new(), "Cahaya", root) as Node2D
	fx.set_script(load("res://scripts/world/kota_fx.gd"))
	fx.z_index = 1
	fx.set("lights", LIGHTS)

	_events(root)
	_distro(root)
	_motes(root)
	_node(Node.new(), "Keramaian", root).set_script(load("res://scripts/world/kota_crowd.gd"))

	var scene := _node(Node2D.new(), "Cerita", root) as Node2D
	scene.set_script(load("res://scripts/cinematic/kota_story.gd"))
	var talk := _node(Node.new(), "Dialogue", scene)
	talk.set_script(load("res://scripts/dialogue/dialogue_player.gd"))

	var sound := _node(Node.new(), "Sound", root)
	sound.set_script(load("res://scripts/world/place_audio.gd"))
	sound.set("ambience", load(DESA.replace("environments/desa_pendek/exports/", "audio/desa_pendek/") + "night.wav"))
	sound.set("ambience_volume", -19.0)

	_spawns(root, {"Start": 70.0})
	return root


## The dog that is fed and the cat that is rescued (scripts/world/kota_events.gd), and three
## cats with nothing to do at all.
func _events(root: Node) -> void:
	var events := _node(Node2D.new(), "Kejadian", root) as Node2D
	events.z_index = -2
	events.set_script(load("res://scripts/world/kota_events.gd"))

	_slice(events, "tangga", 1811.0, FLOOR + 4.0, "Tangga")
	_slice(events, "mangkuk", 586.0, FLOOR + 6.0, "Mangkuk")
	var actor := "res://scripts/characters/actor.gd"
	var feeder := _person(events, "PemberiMakan", _person_frames(PASAR + "pasar_warga.png", 5, 3.0), 560.0, actor)
	feeder.position.y = FLOOR
	var helper := _person(events, "Penolong", _person_frames(ALUN + "alun_warga.png", 3, 3.0), 1772.0, actor)
	helper.position.y = FLOOR

	var frames := SpriteFrames.new()
	frames.remove_animation(&"default")
	# name, sheet, x of the first frame, y, count, speed
	for spec: Array in [["idle", "anjing", 0, 32, 4, 3.0], ["sit", "anjing", 4, 32, 4, 3.5], ["walk", "anjing", 8, 32, 8, 12.0],
			["sleep", "anjing", 20, 32, 4, 1.4], ["makan", "anjing_gang", 4, 0, 6, 5.0]]:
		frames.add_animation(spec[0])
		frames.set_animation_speed(spec[0], spec[5])
		for f: int in spec[4]:
			var texture := AtlasTexture.new()
			texture.atlas = load(DESA + spec[1] + ".png") as Texture2D
			texture.region = Rect2((spec[2] + f) * 48, spec[3], 48, 32)
			frames.add_frame(spec[0], texture)
	var dog := _node(AnimatedSprite2D.new(), "Anjing", events) as AnimatedSprite2D
	dog.sprite_frames = frames
	dog.animation = &"sleep"
	dog.autoplay = "sleep"
	dog.position = Vector2(676, FLOOR + 6.0 - 16.0)

	_cat(events, "Terjebak", "kucing_putih", Vector2(1822, 106), false)
	_cat(events, "Kucing1", "kucing_abu", Vector2(343, FLOOR - 21.0), true)
	_cat(events, "Kucing2", "kucing_putih", Vector2(1114, FLOOR - 21.0), true)
	_cat(events, "Kucing3", "kucing_abu", Vector2(2158, FLOOR - 4.0), true)

	var meow := _node(AudioStreamPlayer2D.new(), "Meong", events) as AudioStreamPlayer2D
	meow.stream = load("res://assets/audio/station/meow.wav") as AudioStream
	meow.bus = &"SFX"
	meow.volume_db = -10.0
	meow.max_distance = 320.0
	meow.position = Vector2(1810, 130)


func _cat(parent: Node, node_name: String, coat: String, at: Vector2, idles: bool) -> void:
	var frames := SpriteFrames.new()
	frames.remove_animation(&"default")
	var column := 0
	for tag: Array in [[&"sleep", 2.0], [&"sit", 3.0], [&"lick", 6.0], [&"stretch", 5.0]]:
		frames.add_animation(tag[0])
		frames.set_animation_speed(tag[0], tag[1])
		for i in 4:
			var texture := AtlasTexture.new()
			texture.atlas = load(DESA + coat + ".png") as Texture2D
			texture.region = Rect2(column * 26, 0, 26, 19)
			frames.add_frame(tag[0], texture)
			column += 1
	var cat := _node(AnimatedSprite2D.new(), node_name, parent) as AnimatedSprite2D
	cat.sprite_frames = frames
	cat.animation = &"sit"
	if idles:
		cat.set_script(load("res://scripts/world/station_cat.gd"))
		cat.set("pet_spot", NodePath(""))
	cat.position = at


## The man outside the distro, weighing a shirt against bird feed.
func _distro(root: Node) -> void:
	var people := _node(Node2D.new(), "Warga", root) as Node2D
	people.z_index = -1
	var man := _person(people, "BapakBurung", _person_frames(DESA + "desa_warga.png", 12, 3.0), 244.0, "res://scripts/characters/mutterer.gd")
	man.position.y = FLOOR
	man.set("mutters", PackedStringArray(["Pengen beli baju itu...", "Tapi istri di Taiwan belum TF.", "Hhh... mending beli pakan burung aja."]))
	var chatter := _node(Node2D.new(), "Chatter", root) as Node2D
	chatter.set_script(load("res://scripts/world/chatter.gd"))
	chatter.z_index = 5


## Dust turning in the lamplight, and fireflies over the planted places. Both give their own
## light, so the night does not darken them.
func _motes(root: Node) -> void:
	var motes := _node(Node2D.new(), "Partikel", root) as Node2D
	motes.z_index = 2
	var glow := CanvasItemMaterial.new()
	glow.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	glow.light_mode = CanvasItemMaterial.LIGHT_MODE_UNSHADED
	var dot := GradientTexture2D.new()
	var soft := Gradient.new()
	soft.offsets = PackedFloat32Array([0.0, 0.3, 1.0])
	soft.colors = PackedColorArray([Color(1, 1, 1, 1), Color(1, 1, 1, 0.3), Color(1, 1, 1, 0)])
	dot.gradient = soft
	dot.width = 7
	dot.height = 7
	dot.fill = GradientTexture2D.FILL_RADIAL
	dot.fill_from = Vector2(0.5, 0.5)
	dot.fill_to = Vector2(1.0, 0.5)
	for x: float in LAMPS:
		var dust := _node(CPUParticles2D.new(), "Debu%d" % int(x), motes) as CPUParticles2D
		dust.position = Vector2(x, 118)
		dust.material = glow
		dust.amount = 26
		dust.lifetime = 7.0
		dust.preprocess = 7.0
		dust.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
		dust.emission_rect_extents = Vector2(64, 66)
		dust.direction = Vector2(-0.4, -0.2)
		dust.spread = 180.0
		dust.gravity = Vector2(0, 1.2)
		dust.initial_velocity_min = 1.5
		dust.initial_velocity_max = 5.0
		var fade := Gradient.new()
		fade.offsets = PackedFloat32Array([0.0, 0.3, 0.7, 1.0])
		var warm := Color(1.0, 0.88, 0.6, 0.75)
		fade.colors = PackedColorArray([Color(warm, 0.0), warm, warm, Color(warm, 0.0)])
		dust.color_ramp = fade
	for x: float in [330.0, 800.0, 1040.0, 1370.0, 1860.0, 2150.0, 2430.0]:
		var flies := _node(CPUParticles2D.new(), "KunangKunang%d" % int(x), motes) as CPUParticles2D
		flies.position = Vector2(x, 152)
		flies.material = glow
		flies.texture = dot
		flies.amount = 10
		flies.lifetime = 6.0
		flies.preprocess = 6.0
		flies.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
		flies.emission_rect_extents = Vector2(110, 38)
		flies.gravity = Vector2.ZERO
		flies.spread = 180.0
		flies.initial_velocity_min = 3.0
		flies.initial_velocity_max = 9.0
		var blink := Gradient.new()
		blink.offsets = PackedFloat32Array([0.0, 0.2, 0.4, 0.6, 0.8, 1.0])
		var on := Color(0.82, 1.0, 0.42, 1.0)
		var off := Color(on, 0.08)
		blink.colors = PackedColorArray([off, on, off, on, off, Color(on, 0.0)])
		flies.color_ramp = blink


## The same slice's own lights, drawn over it untouched by the night.
func _shine(sprite: Sprite2D, slice: String) -> void:
	if not _slices.has(slice + "_nyala"):
		return
	var lit := _node(Sprite2D.new(), "Nyala", sprite) as Sprite2D
	lit.texture = _texture(slice + "_nyala")
	lit.centered = false
	lit.offset = sprite.offset
	var plain := CanvasItemMaterial.new()
	plain.light_mode = CanvasItemMaterial.LIGHT_MODE_UNSHADED
	lit.material = plain
	lit.modulate = Color(0.94, 0.92, 0.92)
