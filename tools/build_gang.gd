extends "res://tools/area_builder.gd"
## Builds Gang Kenanga, the lane beside the school where Raka meets Fillya again.
##   godot --headless --path . --script res://tools/build_gang.gd -- [--force]

const DIR := "res://scenes/areas/gang/"
const EXPORTS := "res://assets/environments/gang/exports/"
const VILLAGE_EXPORTS := "res://assets/environments/desa_pendek/exports/"
const STATION_EXPORTS := "res://assets/environments/station_arunika/exports/"
const SOUND := "res://assets/audio/gang/"
const VILLAGE_SOUND := "res://assets/audio/desa_pendek/"
const TALKS := "res://resources/dialogue/scene3/"
const SCHOOL := "res://scenes/areas/sekolah/sekolah.tscn"
const NPC := "res://scripts/characters/npc.gd"
const ACTOR := "res://scripts/characters/actor.gd"
const WIDTH := 1240
const CANS := 600.0

## [art slice, centre x]
const WALLS := [["warung", 240], ["rumah_krem", 426], ["tembok", 616], ["mural", 807], ["gerbang_besi", 954], ["rumah_biru", 1098]]
const TREES := [["mangga", 545], ["rambutan", 905], ["kelapa", 1012]]
## Things along the foot of the walls. Nothing stands where the five do.
const THINGS := [["kursi", 208], ["kursi", 226], ["krat", 340], ["pot_a", 372], ["pot_b", 404], ["ember", 552], ["sapu", 430],
	["pot_c", 1040], ["pot_b", 1072], ["karung", 448], ["tumpukan", 496], ["kardus", 908], ["karung", 1000], ["krat", 1018], ["tumpukan", 1150]]
## Loose rubbish and weeds: [slice, x, pixels below the foot of the wall]. Each lies where
## wind and feet leave it: along the walls, in holes and against what stands there.
const LITTER := [["koran", 356, 12], ["kertas_a", 392, 26], ["bungkus_a", 428, 9], ["kresek", 462, 12], ["bungkus_b", 530, 8], ["gelas", 520, 11], ["kertas_b", 556, 30],
	["kardus_pipih", 648, 33], ["botol", 676, 8], ["bungkus_c", 726, 27], ["kertas_a", 796, 9], ["pecahan", 828, 6], ["kresek", 866, 36], ["kardus_pipih", 930, 10], ["bungkus_a", 946, 13],
	["botol", 972, 30], ["koran", 1046, 24], ["kertas_b", 1088, 8], ["bungkus_b", 1112, 12], ["gelas", 1184, 9], ["pecahan", 604, 6], ["daun_kering", 380, 8], ["daun_kering", 574, 9],
	["daun_kering", 712, 7], ["daun_kering", 892, 8], ["daun_kering", 1030, 9], ["daun_kering", 1206, 10]]
## The road: [slice, x, lower edge below the wall].
const DAMAGE := [["tambalan_a", 180, 34], ["tambalan_c", 560, 43], ["tambalan_b", 868, 22], ["tambalan_a", 1000, 44], ["retak_c", 300, 24], ["retak_a", 390, 38], ["retak_d", 520, 20], ["retak_b", 690, 22],
	["retak_c", 820, 42], ["retak_a", 950, 26], ["retak_d", 1130, 30], ["retak_b", 1200, 42], ["lubang_b", 268, 40], ["lubang_a", 432, 27], ["lubang_d", 610, 27], ["lubang_c", 746, 40],
	["lubang_b", 800, 21], ["lubang_a", 914, 43], ["lubang_c", 1084, 42], ["lubang_b", 1170, 22], ["tanah", 350, 14], ["tanah", 486, 16], ["tanah", 660, 14], ["tanah", 900, 15], ["tanah", 1146, 16]]
const GREEN := [["lumut_a", 350], ["lumut_b", 418], ["lumut_a", 540], ["lumut_b", 636], ["lumut_a", 700], ["lumut_b", 786], ["lumut_a", 852], ["lumut_b", 1006], ["lumut_a", 1066], ["lumut_b", 1196],
	["gulma_a", 336], ["gulma_b", 526], ["gulma_a", 642], ["gulma_b", 704], ["gulma_a", 762], ["gulma_b", 904], ["gulma_a", 1004], ["gulma_b", 1098], ["gulma_b", 1218]]
## Nooks darker than the shade round them: [x, y, width, height, strength]
const GLOOM := [[500, 176, 120, 50, 0.3], [548, 120, 60, 130, 0.16], [954, 150, 120, 110, 0.2], [1030, 176, 80, 50, 0.22], [1150, 176, 110, 50, 0.26]]
## Where the sun comes in between the houses opposite, at the height of their roofs: [from,
## to]. The same gaps as in build_gang_bayang.lua.
const GAPS := [[196, 318], [664, 738], [1072, 1126]]
## Flies: [x, y, how many]
const FLIES := [[500, 170, 3], [512, 200, 2], [1150, 168, 3]]
const DOG_X := 474.0
const LANTERNS := [324.0, 528.0, 1010.0]
## Fillya first, then the five, the leader nearest to her: [node, frames, x]
const CAST := [["Ketua", "gang_ketua_frames", 744.0], ["Tudung", "gang_tudung_frames", 778.0], ["Selempang", "gang_selempang_frames", 812.0],
	["Kalung", "gang_kalung_frames", 846.0], ["Abu", "gang_abu_frames", 880.0]]
const FILLYA_X := 700.0

## Walls first, then everything else the shade falls on.
var _shaded: Array[ShaderMaterial] = []


func _init() -> void:
	scenes = DIR
	if ResourceLoader.exists(DIR + "gang.tscn") and not "--force" in OS.get_cmdline_user_args():
		print("The lane already exists; pass --force to rebuild it.")
		quit(1)
		return
	for spec: Array in [[VILLAGE_EXPORTS, "desa_sekolah"], [VILLAGE_EXPORTS, "desa_flora"], [EXPORTS, "gang_kenanga"]]:
		exports = spec[0]
		_load_slices(spec[1])
	var ok := _save(_lane(), "gang")
	print("LANE=", "OK" if ok else "FAILED")
	quit(0 if ok else 1)


func _lane() -> Node:
	var root := _node(Area.new(), "Gang") as Area
	root.bounds = Rect2(0, 0, WIDTH, 240)
	root.profile = load("res://resources/areas/gang.tres")
	_background(root)
	_scenery(root)
	_ground(root)
	_people(root)
	_dog(root)
	var shadows := _node(Node2D.new(), "Shadows", root)
	shadows.set_script(load("res://scripts/world/cast_shadows.gd"))
	shadows.set("minimum_strength", 0.8)
	var points := _node(Node2D.new(), "Interactables", root)
	_door(points, "KeSekolah", 26.0, "Kembali ke jalan sekolah", SCHOOL, &"FromGang")
	for spec: Array in [["Mural", 640, "Baca tembok", "Poster lomba layang-layang, udah lewat dua minggu. Sisanya coretan orang."],
			["Gerbang", 962, "Lihat gerbang", "Digembok. Kayaknya udah lama nggak dibuka."],
			["Ujung", 1190, "Lihat ujung gang", "Buntu buat mobil. Jalan setapaknya tembus ke sawah."]]:
		_interactable(points, spec[0], spec[2], spec[3]).position = Vector2(spec[1], FLOOR)
	_encounter(root)
	_wind_and_light(root)
	var chatter := _node(Node2D.new(), "Chatter", root) as Node2D
	chatter.set_script(load("res://scripts/world/chatter.gd"))
	chatter.z_index = 6
	var sound := _node(Node.new(), "Sound", root)
	sound.set_script(load("res://scripts/world/place_audio.gd"))
	sound.set("music", load(VILLAGE_SOUND + "music_pagi.wav"))
	sound.set("music_volume", -22.0)
	sound.set("ambience", load(VILLAGE_SOUND + "ambient_sekolah.wav"))
	sound.set("ambience_volume", -14.0)
	_spawns(root, {"Start": 56.0})
	return root


func _background(root: Node) -> void:
	var back := _node(Node2D.new(), "Background", root) as Node2D
	back.z_index = -10
	for spec: Array in [["Sky", 0.0, STATION_EXPORTS + "station_background_sky", 512, 5], ["Clouds", 0.08, STATION_EXPORTS + "station_background_clouds", 512, 5],
			["Far", 0.2, STATION_EXPORTS + "station_city_far", 1024, 3], ["Mid", 0.5, VILLAGE_EXPORTS + "desa_mid", 0, 4]]:
		var layer := _node(Parallax2D.new(), spec[0], back) as Parallax2D
		var picture := load(spec[2] + ".png") as Texture2D
		layer.scroll_scale = Vector2(spec[1], 1.0)
		layer.repeat_size = Vector2(spec[3] if spec[3] else picture.get_width(), 0)
		layer.repeat_times = spec[4]
		var art := _node(Sprite2D.new(), "Art", layer) as Sprite2D
		art.texture = picture
		art.centered = false
		if spec[0] == "Clouds":
			layer.autoscroll = Vector2(-3, 0)
			layer.add_to_group(&"clouds", true)


func _scenery(root: Node) -> void:
	# Crowns showing over the walls.
	var trees := _node(Node2D.new(), "Trees", _node(Node2D.new(), "Effects", root)) as Node2D
	trees.z_index = -6
	for spec: Array in TREES:
		var tree := _slice(trees, spec[0], spec[1], FLOOR - 18.0)
		tree.material = _wind(tree, 70.0, 160.0, 4.0)
	var scenery := _node(Node2D.new(), "Scenery", root) as Node2D
	scenery.z_index = -5
	var glow := _window_glow([] as Array[Color], [])
	glow.set_shader_parameter("depth_shade", 0.35)
	_shaded = [_under_roofs(glow), _under_roofs(_window_glow([] as Array[Color], []))] as Array[ShaderMaterial]
	for spec: Array in WALLS:
		_slice(scenery, spec[0], spec[1]).material = glow
	_slice(scenery, "gapura", 75.0)
	var n := 0
	for spec: Array in THINGS:
		n += 1
		var thing := _slice(scenery, spec[0], spec[1], FLOOR, "%s%d" % [spec[0], n])
		thing.material = _shaded[1]
		if String(spec[0]).begins_with("pot"):
			thing.material = _wind(thing, 34.0, 48.0, 1.5)
	var washing := _slice(scenery, "jemuran", 1102.0, FLOOR - 92.0)
	washing.material = _cloth(washing, false)
	for i in LANTERNS.size():
		_slice(scenery, "lampu_gang", LANTERNS[i], FLOOR - 92.0, "lampu%d" % (i + 1)).material = glow


func _ground(root: Node) -> void:
	var body := _solid_ground(root, WIDTH)
	var paving := load(EXPORTS + "gang_jalan.png") as Texture2D
	for i in ceili(WIDTH / 512.0):
		var stretch := _node(Sprite2D.new(), "Aspal%d" % (i + 1), body) as Sprite2D
		stretch.texture = paving
		stretch.centered = false
		stretch.position = Vector2(i * 512.0, FLOOR)
		stretch.material = _shaded[1]
	var decals := _node(Node2D.new(), "Decals", root)
	var n := 0
	for spec: Array in WALLS:
		n += 1
		_slice(decals, "ao_rata", spec[1], FLOOR + 8.0, "ao_tembok%d" % n).scale.x = (_slices[spec[0]][1].size.x - 4.0) / 64.0
	for spec: Array in THINGS + [["gapura", 13], ["gapura", 137]]:
		n += 1
		_slice(decals, "ao_bulat", spec[1], FLOOR + 5.0, "ao%d" % n).scale.x = 0.62
	for spec: Array in DAMAGE:
		n += 1
		_slice(decals, spec[0], spec[1], FLOOR + spec[2], "%s_%d" % [spec[0], n]).flip_h = n % 2 == 0
	for spec: Array in GREEN:
		n += 1
		_slice(decals, spec[0], spec[1], FLOOR + 4.0, "%s_%d" % [spec[0], n]).flip_h = n % 2 == 0
	var litter := _node(Node2D.new(), "Litter", root)
	for spec: Array in LITTER:
		n += 1
		_slice(litter, spec[0], spec[1], FLOOR + spec[2], "%s_%d" % [spec[0], n]).flip_h = n % 2 == 0
	_flies(root)
	for i in 18:
		var grass := _slice(decals, "rumput%d" % (1 + (i * 5) % 3), fmod(i * 139.0 + (i % 4) * 9.0, WIDTH), FLOOR + 3.0 + (i % 3), "rumput%d" % (i + 1))
		grass.flip_h = i % 2 == 0
		grass.material = _grass_interact(grass)
	for i in 34:
		_slice(decals, ["daun_a", "daun_b", "daun_c"][(i * 7) % 3], fmod(i * 131.0, WIDTH), FLOOR + 4.0 + float((i * 5) % 34), "jatuh%d" % i).flip_h = i % 2 == 0
	for group: Node in [decals, litter]:
		for piece: Sprite2D in group.get_children():
			if not String(piece.name).begins_with("ao") and not String(piece.name).begins_with("rumput"):
				piece.material = _shaded[1]


func _people(root: Node) -> void:
	var people := _node(Node2D.new(), "NPCs", root) as Node2D
	people.z_index = -1
	var owner_ := _person(people, "BuSri", _person_frames(VILLAGE_EXPORTS + "desa_warga.png", 17, 3.0), 176.0, ACTOR,
			["Bu Sri", ["Ngeteh sik, Le? Isih anget."], ["Mampir meneh yo, Le."]])
	owner_.set("greeting", "Monggo, pinarak...")
	owner_.set("kind", "vendor")
	var fillya := (load("res://scenes/characters/npcs/fillya/fillya.tscn") as PackedScene).instantiate() as Node2D
	_node(fillya, "Fillya", people)
	fillya.position = Vector2(FILLYA_X, FLOOR)
	fillya.visible = false
	for spec: Array in CAST:
		var man := _person(people, spec[0], load("res://resources/characters/%s.tres" % spec[1]), spec[2], ACTOR)
		man.visible = false
		_steps(man)


func _flies(root: Node) -> void:
	var swarm := _node(Node2D.new(), "Flies", root)
	for spec: Array in FLIES:
		var few := _node(Node2D.new(), "Lalat%d" % (swarm.get_child_count() + 1), swarm) as Node2D
		few.position = Vector2(spec[0], spec[1])
		few.set_script(load("res://scripts/world/flies.gd"))
		few.set("sheet", _slices["lalat_a"][0])
		few.set("frames", [_slices["lalat_a"][1], _slices["lalat_b"][1]] as Array[Rect2])
		few.set("count", spec[2])


## A soft patch of dark or of light.
func _pool(parent: Node, node_name: String, spec: Array, colour: Color) -> Sprite2D:
	var gradient := Gradient.new()
	gradient.offsets = PackedFloat32Array([0.0, 0.5, 1.0])
	gradient.colors = PackedColorArray([Color(colour, spec[4]), Color(colour, spec[4] * 0.55), Color(colour, 0.0)])
	var texture := GradientTexture2D.new()
	texture.gradient = gradient
	texture.width = 64
	texture.height = 64
	texture.fill = GradientTexture2D.FILL_RADIAL
	texture.fill_from = Vector2(0.5, 0.5)
	texture.fill_to = Vector2(1.0, 0.5)
	var pool := _node(Sprite2D.new(), node_name, parent) as Sprite2D
	pool.texture = texture
	pool.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	pool.position = Vector2(spec[0], spec[1])
	pool.scale = Vector2(spec[2], spec[3]) / 64.0
	return pool


## The stray, at somebody's leftovers. It belongs to nobody.
func _dog(root: Node) -> void:
	var dog := _node(Node2D.new(), "Anjing", _node(Node2D.new(), "Dogs", root)) as Node2D
	dog.position = Vector2(DOG_X, FLOOR + 14.0)
	dog.set_script(load("res://scripts/characters/dog_breakfast.gd"))
	_shadow(dog)
	var frames := SpriteFrames.new()
	frames.remove_animation(&"default")
	for spec: Array in [["idle", 0, 4, 3.0], ["makan", 4, 6, 5.0], ["kaget", 10, 5, 9.0], ["menoleh", 15, 4, 2.5]]:
		frames.add_animation(spec[0])
		frames.set_animation_speed(spec[0], spec[3])
		for f: int in spec[2]:
			var texture := AtlasTexture.new()
			texture.atlas = load(VILLAGE_EXPORTS + "anjing_gang.png")
			texture.region = Rect2((spec[1] + f) * 48, 0, 48, 32)
			frames.add_frame(spec[0], texture)
	var sprite := _node(AnimatedSprite2D.new(), "Sprite", dog) as AnimatedSprite2D
	sprite.sprite_frames = frames
	frames.set_animation_loop(&"kaget", false)
	sprite.animation = &"makan"
	sprite.autoplay = "makan"
	sprite.position = Vector2(0, -16)
	_slice(root.get_node("Decals"), "makanan", DOG_X + 26.0, FLOOR + 15.0)


func _encounter(root: Node) -> void:
	var talk := _node(Node.new(), "Dialogue", root)
	talk.set_script(load("res://scripts/dialogue/dialogue_player.gd"))
	var scene := _node(Node2D.new(), "Encounter", root) as Node2D
	scene.set_script(load("res://scripts/cinematic/alley_encounter.gd"))
	scene.set("cans_x", CANS)
	scene.set("gang", PackedStringArray(CAST.map(func(spec: Array) -> String: return spec[0])))
	for spec: Array in [["incident", "kejadian"], ["doubt", "ragu"], ["noise", "berisik"], ["rescue", "sini"], ["search", "bingung"], ["shout", "warung"], ["reunion", "reuni"], ["invitation", "ajakan"]]:
		scene.set(spec[0], load(TALKS + spec[1] + ".tres"))
	scene.set("tense", load(SOUND + "tegang.wav"))
	scene.set("warm", load(SOUND + "reuni.wav"))
	scene.set("ping", load(SOUND + "wa.wav"))
	_slice(scene, "kaleng_tumpuk", CANS, FLOOR, "Stack")
	var loose := _node(Node2D.new(), "Loose", scene)
	for spec: Array in [["kaleng_a", -15, -8], ["kaleng_b", 0, -8], ["kaleng_c", -8, -24], ["kaleng_a", 8, -24]]:
		_middle(loose, spec[0], Vector2(CANS + spec[1], FLOOR + spec[2]), "Can").visible = false
	_middle(scene, "kaleng_c", Vector2(CANS + 14.0, FLOOR + 12.0), "Roller").visible = false
	var point := _interactable(scene, "TinPoint", "Senggol kaleng kosong", "")
	point.position = Vector2(CANS, FLOOR)
	point.enabled = false
	var crash := _node(AudioStreamPlayer2D.new(), "Crash", scene) as AudioStreamPlayer2D
	crash.stream = load(SOUND + "klontang.wav")
	crash.bus = &"SFX"
	crash.volume_db = -5.0
	crash.max_distance = 900.0
	crash.position = Vector2(CANS, FLOOR)
	var puff := _node(CPUParticles2D.new(), "Puff", scene) as CPUParticles2D
	puff.position = Vector2(CANS, FLOOR - 4.0)
	puff.emitting = false
	puff.one_shot = true
	puff.explosiveness = 0.95
	puff.amount = 18
	puff.lifetime = 0.8
	puff.direction = Vector2(0, -1)
	puff.spread = 75.0
	puff.gravity = Vector2(0, 30)
	puff.initial_velocity_min = 14.0
	puff.initial_velocity_max = 42.0
	puff.scale_amount_min = 1.0
	puff.scale_amount_max = 3.0
	var fade := Gradient.new()
	fade.colors = PackedColorArray([Color(0.86, 0.8, 0.72, 0.8), Color(0.86, 0.8, 0.72, 0.0)])
	puff.color_ramp = fade


## A piece that turns about its own middle.
func _middle(parent: Node, slice: String, at: Vector2, node_name: String) -> Sprite2D:
	var piece := _slice(parent, slice, at.x, at.y, node_name)
	piece.centered = true
	piece.offset = Vector2.ZERO
	return piece


func _under_roofs(material: ShaderMaterial) -> ShaderMaterial:
	material.set_shader_parameter("roof_mask", load(EXPORTS + "gang_bayang.png"))
	material.set_shader_parameter("roof_strength", 0.85)
	return material


## The shade of the houses opposite, and the light in the air where there is none.
func _shade(root: Node) -> void:
	var air := _node(Node2D.new(), "Shafts", root.get_node("Effects")) as Node2D
	air.z_index = -2
	for gap: Array in GAPS:
		var shaft := _node(Polygon2D.new(), "Cahaya%d" % (air.get_child_count() + 1), air) as Polygon2D
		_soft_shaft(shaft, gap[0], gap[1])
		shaft.material = _additive()
		var dust := _node(CPUParticles2D.new(), "Debu%d" % air.get_child_count(), air) as CPUParticles2D
		dust.position = Vector2((gap[0] + gap[1]) / 2.0 + 8.0, 120)
		dust.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
		dust.emission_rect_extents = Vector2((gap[1] - gap[0]) / 2.0 - 8.0, 60)
		dust.amount = 12
		dust.lifetime = 7.0
		dust.preprocess = 7.0
		dust.gravity = Vector2(1.0, 0.6)
		dust.spread = 180.0
		dust.initial_velocity_min = 1.0
		dust.initial_velocity_max = 4.0
		var fade := Gradient.new()
		fade.offsets = PackedFloat32Array([0.0, 0.5, 1.0])
		fade.colors = PackedColorArray([Color(1, 0.94, 0.76, 0.0), Color(1, 0.94, 0.76, 0.7), Color(1, 0.94, 0.76, 0.0)])
		dust.color_ramp = fade
	var shade := _node(Node.new(), "RoofShade", root)
	shade.set_script(load("res://scripts/world/roof_shade.gd"))
	shade.set("mask", load(EXPORTS + "gang_bayang.png"))
	shade.set("materials", _shaded)
	shade.set("people", [NodePath("../NPCs"), NodePath("../Dogs")] as Array[NodePath])
	shade.set("shafts", NodePath("../Effects/Shafts"))


## Light that is only there where dust hangs in it: nothing against the sky, most at the
## eaves, gone at the ground, and no hard sides.
func _soft_shaft(shaft: Polygon2D, from: float, to: float) -> void:
	var corners := PackedVector2Array()
	var colours := PackedColorArray()
	var faces: Array = []
	var rows := [[34.0, 0.0], [92.0, 0.13], [150.0, 0.07], [FLOOR + 6.0, 0.0]]
	for row in rows.size():
		var y: float = rows[row][0]
		var lean := (y - 90.0) * 0.3
		for column in 4:
			corners.append(Vector2([from - 4.0, from + 22.0, to - 22.0, to + 4.0][column] + lean, y))
			colours.append(Color(1.0, 0.88, 0.6, rows[row][1] if column in [1, 2] else 0.0))
			if row > 0 and column > 0:
				var i := row * 4 + column
				faces.append(PackedInt32Array([i - 5, i - 4, i, i - 1]))
	shaft.polygon = corners
	shaft.vertex_colors = colours
	shaft.polygons = faces


func _wind_and_light(root: Node) -> void:
	var wind := _node(Node2D.new(), "Wind", root) as Node2D
	wind.z_index = 4
	wind.set_script(load("res://scripts/world/wind_gusts.gd"))
	for i in TREES.size():
		var leaves := _node(CPUParticles2D.new(), "Leaves%d" % (i + 1), wind) as CPUParticles2D
		var atlas := AtlasTexture.new()
		atlas.atlas = _slices["daun_a"][0]
		atlas.region = _slices[["daun_a", "daun_b", "daun_c"][i]][1]
		leaves.texture = atlas
		leaves.position = Vector2(TREES[i][1], 60)
		leaves.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
		leaves.emission_rect_extents = Vector2(60, 16)
		leaves.amount = 8
		leaves.lifetime = 8.0
		leaves.preprocess = 8.0
		leaves.direction = Vector2(1, 0.4)
		leaves.spread = 50.0
		leaves.initial_velocity_min = 3.0
		leaves.initial_velocity_max = 12.0
		leaves.gravity = Vector2(10, 8)
		leaves.angle_max = 360.0
		leaves.angular_velocity_min = -120.0
		leaves.angular_velocity_max = 120.0
		leaves.local_coords = false
	var gloom := _node(Node2D.new(), "Gloom", root.get_node("Effects")) as Node2D
	gloom.z_index = -3
	for spec: Array in GLOOM:
		_pool(gloom, "Gelap%d" % (gloom.get_child_count() + 1), spec, Color(0.05, 0.05, 0.12))
	_shade(root)
	var halos := _node(Node2D.new(), "LampGlows", root.get_node("Effects")) as Node2D
	halos.z_index = -4
	var lights := _node(Node2D.new(), "Lights", root)
	for i in LANTERNS.size():
		_glow(halos, "Glow%d" % (i + 1), Vector2(LANTERNS[i] + 2.0, FLOOR - 98.0), 18, Color(1.0, 0.82, 0.5, 0.2))
		_lamp(lights, "Lamp%d" % (i + 1), Vector2(LANTERNS[i] + 2.0, FLOOR - 96.0), 80, 1.3, 0.4)
	_lamp(lights, "Stall", Vector2(240.0, FLOOR - 86.0), 84, 0.9)
	# Leaves close to the eye pass faster than the lane does.
	var near := _node(Parallax2D.new(), "Near", root) as Parallax2D
	near.scroll_scale = Vector2(1.35, 1.0)
	near.z_index = 8
	for i in 3:
		_slice(near, "daun_dekat", [150.0, 800.0, 1330.0][i], 52.0, "daun%d" % (i + 1)).flip_h = i == 1
	_dust(root.get_node("Effects"))
	var pusher := preload("res://scripts/world/grass_pusher.gd").new()
	pusher.name = "GrassPusher"
	root.add_child(pusher)
	pusher.owner = root
