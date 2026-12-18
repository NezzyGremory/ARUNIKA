extends "res://tools/area_builder.gd"
## Builds the path up the mountain to Mbah Surya's hut, by day. Its story is
## scripts/cinematic/gunung_story.gd; what moves is scripts/world/gunung_life.gd.
##   godot --headless --path . --script res://tools/build_gunung.gd -- [--force]
## Art: assets/environments/gunung (cut from the reference pictures in its source folder).

const DIR := "res://scenes/areas/gunung/"
const ART := "res://assets/environments/gunung/exports/"
const WIDTH := 3400
const HUT_X := 3200.0
const SAUNG_X := 1720.0
const TREES := [60.0, 520.0, 930.0, 1290.0, 1540.0, 2000.0, 2330.0, 2660.0, 2950.0]
const MONKEYS := [1, 2, 3, 5, 6, 8]
const RABBITS := [640.0, 1330.0, 2160.0, 2780.0]
## Each herd: where it grazes, and who is in it at what offset (0 stag, 1 doe, 2 young stag,
## 3 young doe, 4 fawn).
const HERDS := [[1110.0, [[0, -52.0], [1, 4.0], [4, 48.0]]], [2470.0, [[2, -30.0], [3, 32.0]]]]
## The chickens in front of the hut (0 white hen, 1 brown hen, 2 rooster, 3 chick): kind, x, how
## far down the path. The chicks follow the white hen.
const CHICKENS := [[0, 3075.0, 1.0], [1, 3240.0, 1.0], [2, 3330.0, 1.0],
	[3, 3052.0, 2.0], [3, 3038.0, 2.0], [3, 3098.0, 2.0], [3, 3112.0, 2.0]]
const TUFTS := ["rumput_a", "rumput_b", "rumput_c", "rumput_d", "rumput_e", "rumput_f"]
const FLOWERS := ["bunga_putih", "bunga_putih2", "bunga_putih3", "bunga_pink", "bunga_kuning", "bunga_lila", "bunga_ungu", "bunga_mawar"]

var _random := RandomNumberGenerator.new()


func _init() -> void:
	scenes = DIR
	if ResourceLoader.exists(DIR + "jalur_gunung.tscn") and not "--force" in OS.get_cmdline_user_args():
		print("The path already exists; pass --force to rebuild it.")
		quit(1)
		return
	DirAccess.make_dir_recursive_absolute(DIR)
	exports = ART
	_load_slices("gunung")
	var ok := _save(_path(), "jalur_gunung")
	print("GUNUNG=", "OK" if ok else "FAILED")
	quit(0 if ok else 1)


func _tree(parent: Node, x: float, base: float, size: float, tint: Color) -> Sprite2D:
	var tree := _slice(parent, "pohon_a" if _random.randf() < 0.55 else "pohon_b", x, base)
	tree.scale = Vector2.ONE * size
	tree.flip_h = _random.randf() < 0.5
	tree.modulate = tint
	tree.add_to_group(&"gunung_pohon", true)
	return tree


func _sway(parent: Node, slice: String, x: float, base: float, size: float, tint: Color) -> void:
	var tuft := _slice(parent, slice, x, base)
	tuft.scale = Vector2.ONE * size
	tuft.flip_h = _random.randf() < 0.5
	tuft.modulate = tint
	tuft.add_to_group(&"gunung_rumput", true)


func _path() -> Node:
	_random.seed = 2024
	var root := _node(Area.new(), "JalurGunung") as Area
	root.bounds = Rect2(0, 0, WIDTH, 240)
	root.profile = load("res://resources/areas/jalan_sawah.tres")
	root.mission = PackedStringArray(["Gubuk Mbah Surya", "Ikuti jalan setapak sampai ke atas."])

	var back := _node(Node2D.new(), "Background", root) as Node2D
	back.z_index = -10
	var sky := _box(back, "Langit", Rect2(-40, -40, 520, 320), Color("3d8fe8"))
	sky.z_index = -1
	var view: Rect2 = _slices["gunung"][1]
	var hills := _parallax(back, "Gunung", Vector2(0.06, 1.0), view.size.x * 2.0, 5)
	for n in 2:
		var art := _node(Sprite2D.new(), "Art%d" % n, hills) as Sprite2D
		art.texture = _texture("gunung")
		art.centered = false
		art.flip_h = n == 1
		art.position = Vector2(n * view.size.x, -12)
	var clouds := _parallax(back, "Awan", Vector2(0.03, 1.0), 620.0, 4)
	clouds.autoscroll = Vector2(-5, 0)
	for spec: Array in [["awan_a", 90.0, 58.0], ["awan_b", 300.0, 34.0], ["awan_a", 470.0, 82.0]]:
		_slice(clouds, spec[0], spec[1], spec[2])

	var sky_air := _parallax(back, "AwanVolume", Vector2(0.0, 1.0))
	_rect(sky_air, "Kabut", Rect2(-8, -8, 450, 118), "environment/cloud_drift")

	# Two depths of forest behind the path, the further one bluer.
	for spec: Array in [["HutanJauh", 0.28, 92.0, 0.32, 178.0, Color(0.56, 0.74, 0.78), -9], ["HutanTengah", 0.58, 215.0, 0.5, 186.0, Color(0.74, 0.88, 0.78), -8]]:
		var wood := _parallax(root, spec[0], Vector2(spec[1], 1.0))
		wood.z_index = spec[6]
		var x := -60.0
		while x < WIDTH * float(spec[1]) + 520.0:
			_tree(wood, x, float(spec[4]) + _random.randf_range(-6, 6), float(spec[3]) * _random.randf_range(0.82, 1.15), spec[5])
			if _random.randf() < 0.28:
				var banana := _slice(wood, "pisang", x + 30.0, spec[4])
				banana.scale = Vector2.ONE * float(spec[3])
				banana.modulate = spec[5]
				banana.add_to_group(&"gunung_pohon", true)
			x += float(spec[2]) * _random.randf_range(0.75, 1.25)

	var trees := _node(Node2D.new(), "Pohon", root) as Node2D
	trees.z_index = -5
	var monkeys := _node(Node2D.new(), "Monyet", root) as Node2D
	monkeys.z_index = -4
	for i in TREES.size():
		var tree := _tree(trees, TREES[i], FLOOR - 8.0, 1.0, Color.WHITE)
		if i in MONKEYS:
			var monkey := _node(Sprite2D.new(), "Monyet%d" % i, monkeys) as Sprite2D
			monkey.texture = _texture("monyet_0")
			monkey.position = Vector2(TREES[i] + (27.0 if i % 4 == 1 else -30.0), FLOOR - 100.0)
	var big := _slice(trees, "pohon_besar", SAUNG_X, FLOOR - 7.0, "PohonBesar")
	big.add_to_group(&"gunung_pohon", true)
	for x: float in [120.0, 720.0, 1340.0, 1900.0, 2470.0, 3030.0, 3360.0]:
		_slice(trees, "pisang", x, FLOOR - 8.0).add_to_group(&"gunung_pohon", true)

	var things := _node(Node2D.new(), "Perabot", root) as Node2D
	things.z_index = -3
	for spec: Array in [["papan", 170.0], ["lampu", 430.0], ["pagar", 690.0], ["pagar", 796.0], ["batu", 1030.0], ["tembok", 1400.0],
			["lampu", SAUNG_X + 110.0], ["batu", 2090.0], ["pagar", 2420.0], ["pagar", 2526.0], ["tembok", 2730.0],
			["papan", 2960.0], ["lampu", 3050.0], ["rumah", HUT_X], ["pagar", HUT_X - 165.0]]:
		_slice(things, spec[0], spec[1], FLOOR - 7.0, "%s%d" % [spec[0], int(spec[1])])
	for n in 46:
		var x := 40.0 + n * 72.0 + _random.randf_range(-22, 22)
		if absf(x - HUT_X) < 100.0 or absf(x - SAUNG_X) < 55.0:
			continue
		_slice(things, ["semak_putih", "semak_kuning", "semak_bulat"][n % 3], x, FLOOR - 6.0, "Semak%d" % n)

	var body := _solid_ground(root, WIDTH)
	_box(body, "Tanah", Rect2(0, FLOOR + 18.0, WIDTH, 60), Color("2f6a22"))
	var strip: Rect2 = _slices["tanah"][1]
	for i in ceili(WIDTH / strip.size.x):
		var road := _node(Sprite2D.new(), "Jalan%d" % i, body) as Sprite2D
		road.texture = _texture("tanah")
		road.centered = false
		road.flip_h = i % 2 == 1
		road.position = Vector2(i * strip.size.x, FLOOR - 25.0)

	# Shade on the ground, thrown away from the morning sun on the left.
	var shade := _node(Node2D.new(), "Bayangan", root) as Node2D
	for thing: Sprite2D in trees.get_children() + things.get_children():
		var size: Vector2 = thing.region_rect.size
		var wide := size.x * (1.15 if size.y > 120.0 else 1.05)
		var tall := 34.0 if size.y > 120.0 else 20.0
		_rect(shade, "Teduh", Rect2(thing.position.x - wide / 2.0 + size.y * 0.14, FLOOR - tall * 0.5, wide, tall), "environment/leaf_shadow")

	var grass := _node(Node2D.new(), "Rumput", root) as Node2D
	grass.z_index = -1
	var at := 10.0
	while at < WIDTH:
		if absf(at - HUT_X) > 84.0:
			if _random.randf() < 0.3:
				_sway(grass, FLOWERS[_random.randi() % FLOWERS.size()], at, FLOOR - 1.0, 1.0, Color.WHITE)
			else:
				_sway(grass, TUFTS[_random.randi() % TUFTS.size()], at, FLOOR - 1.0, _random.randf_range(0.9, 1.25), Color.WHITE)
		at += _random.randf_range(17.0, 33.0)

	# Behind the grass along the path: it hides their legs and stirs as they go through.
	var deer := _node(Node2D.new(), "Rusa", root) as Node2D
	deer.z_index = -2
	for herd: Array in HERDS:
		for member: Array in herd[1]:
			var one := _slice(deer, "rusa_%d" % (int(member[0]) * 20 + 8), float(herd[0]) + float(member[1]), FLOOR - 11.0, "Rusa")
			one.texture = _texture("rusa_%d" % (int(member[0]) * 20 + 8))
			one.region_enabled = false
			one.set_meta(&"jenis", int(member[0]))
			one.modulate = Color(0.88, 0.93, 0.86)

	# Sun on the ground under the god rays, and the shadows that lie in it.
	var lit := _parallax(root, "CahayaTanah", Vector2(0.0, 1.0))
	_rect(lit, "Sorot", Rect2(-8, 168, 450, 72), "lighting/ground_rays")
	var cast := _node(Node2D.new(), "BayanganJatuh", root) as Node2D
	var caster := load("res://shaders/lighting/cast_shadow.gdshader") as Shader
	for thing: Sprite2D in trees.get_children() + things.get_children():
		if String(thing.name).begins_with("Semak"):
			continue
		var fall := _node(Sprite2D.new(), "Jatuh", cast) as Sprite2D
		fall.texture = thing.texture
		fall.region_enabled = true
		fall.region_rect = thing.region_rect
		fall.centered = false
		fall.offset = thing.offset
		fall.flip_h = thing.flip_h
		fall.transform = Transform2D(Vector2(1, 0), Vector2(-0.7, -0.26), thing.position + Vector2(0, 3))
		var material := ShaderMaterial.new()
		material.shader = caster
		material.set_shader_parameter(&"sway", 4.0 if thing.is_in_group(&"gunung_pohon") else 0.0)
		material.set_shader_parameter(&"phase", thing.position.x * 0.07)
		fall.material = material

	var chickens := _node(Node2D.new(), "Ayam", root) as Node2D
	for spec: Array in CHICKENS:
		var hen := _slice(chickens, "ayam_%d" % (int(spec[0]) * 13), spec[1], FLOOR + float(spec[2]), "Ayam")
		hen.texture = _texture("ayam_%d" % (int(spec[0]) * 13))
		hen.region_enabled = false
		hen.set_meta(&"jenis", int(spec[0]))

	var rabbits := _node(Node2D.new(), "Kelinci", root) as Node2D
	for i in RABBITS.size():
		var rabbit := _slice(rabbits, "kelinci_0", RABBITS[i], FLOOR + 1.0, "Kelinci%d" % i)
		var texture := _texture("kelinci_0")
		rabbit.region_enabled = false
		rabbit.texture = texture

	# Between Raka and the camera: tall grass and flowers, as in the reference.
	var front := _node(Node2D.new(), "RumputDepan", root) as Node2D
	front.z_index = 3
	at = 0.0
	while at < WIDTH:
		var flower := _random.randf() < 0.22
		var slice: String = FLOWERS[_random.randi() % FLOWERS.size()] if flower else TUFTS[_random.randi() % TUFTS.size()]
		# Lower in front of the hut, or the chickens are lost in it.
		var yard := 13.0 if at > 2940.0 else 0.0
		_sway(front, slice, at, _random.randf_range(236.0, 252.0) + yard, _random.randf_range(1.2, 1.65), Color(0.72, 0.84, 0.68))
		at += _random.randf_range(19.0, 36.0)
	for x: float in [520.0, 1560.0, 2540.0]:
		var rock := _slice(front, "batu", x, 252.0, "Batu%d" % int(x))
		rock.modulate = Color(0.72, 0.8, 0.72)

	# Great trees close to the camera, passing faster than the path.
	var near := _parallax(root, "PohonDekat", Vector2(1.4, 1.0))
	near.z_index = 6
	for x: float in [-95.0, 2250.0, 4720.0]:
		_tree(near, x, 318.0, 1.3, Color(0.24, 0.4, 0.26)).add_to_group(&"gunung_dekat", true)

	var sun := _parallax(root, "Sinar", Vector2(0.0, 1.0))
	sun.z_index = 5
	_rect(sun, "Cahaya", Rect2(-8, 0, 450, 240), "lighting/forest_rays")

	var life := _node(Node2D.new(), "Hidup", root) as Node2D
	life.z_index = -2
	life.set_script(load("res://scripts/world/gunung_life.gd"))
	for spec: Array in [["bird_frames", "burung"], ["rabbit_frames", "kelinci"], ["monkey_frames", "monyet"], ["deer_frames", "rusa"], ["chicken_frames", "ayam"]]:
		var frames: Array[Texture2D] = []
		for n: int in {"burung": 4, "kelinci": 12, "monyet": 8, "rusa": 100, "ayam": 52}[spec[1]]:
			frames.append(_texture("%s_%d" % [spec[1], n]))
		life.set(spec[0], frames)

	var leaves := _node(CPUParticles2D.new(), "Daun", root) as CPUParticles2D
	leaves.z_index = 4
	leaves.position = Vector2(WIDTH / 2.0, -10)
	leaves.amount = 55
	leaves.lifetime = 11.0
	leaves.preprocess = 11.0
	leaves.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	leaves.emission_rect_extents = Vector2(WIDTH / 2.0, 30)
	leaves.direction = Vector2(-0.8, 0.6)
	leaves.spread = 25.0
	leaves.gravity = Vector2(-4, 7)
	leaves.initial_velocity_min = 12.0
	leaves.initial_velocity_max = 30.0
	leaves.angular_velocity_min = -70.0
	leaves.angular_velocity_max = 70.0
	leaves.anim_speed_min = 2.0
	leaves.anim_speed_max = 4.5
	leaves.anim_offset_max = 1.0
	var sheet: Image = (_slices["daun"][0] as Texture2D).get_image()
	if sheet.is_compressed():
		sheet.decompress()
	leaves.texture = ImageTexture.create_from_image(sheet.get_region(Rect2i(_slices["daun"][1])))
	var turning := CanvasItemMaterial.new()
	turning.particles_animation = true
	turning.particles_anim_h_frames = 4
	turning.particles_anim_v_frames = 1
	turning.particles_anim_loop = true
	leaves.material = turning
	var colours := Gradient.new()
	colours.colors = PackedColorArray([Color.WHITE, Color("f4e27a")])
	leaves.color_initial_ramp = colours

	var scene := _node(Node2D.new(), "Cerita", root) as Node2D
	scene.set_script(load("res://scripts/cinematic/gunung_story.gd"))
	var talk := _node(Node.new(), "Dialogue", scene)
	talk.set_script(load("res://scripts/dialogue/dialogue_player.gd"))
	var door := _interactable(scene, "Pintu", "Ketuk pintu", "")
	door.position = Vector2(HUT_X - 40.0, FLOOR)

	var sound := _node(Node.new(), "Sound", root)
	sound.set_script(load("res://scripts/world/area_audio.gd"))
	sound.set("ambience", load("res://assets/audio/desa_pendek/morning.wav"))
	sound.set("music", load("res://assets/audio/desa_pendek/music_syahdu.wav"))

	# The way on up the mountain, shut until Mbah Surya has been visited.
	var up := _node(FlagExit.new(), "KeAtas", root) as FlagExit
	up.collision_layer = 0
	up.collision_mask = 2
	up.needs_flag = &"mbah_done"
	up.target_scene = "res://scenes/areas/gunung/lereng_kabut.tscn"
	up.target_spawn = &"Start"
	up.position = Vector2(WIDTH - 24.0, FLOOR - 24.0)
	var way := _node(CollisionShape2D.new(), "Shape", up) as CollisionShape2D
	var gap := RectangleShape2D.new()
	gap.size = Vector2(16, 48)
	way.shape = gap

	_spawns(root, {"Start": 90.0, "FromHouse": HUT_X - 40.0, "FromAtas": WIDTH - 90.0})
	return root
