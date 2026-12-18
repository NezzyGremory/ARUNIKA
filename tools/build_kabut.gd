extends "res://tools/area_builder.gd"
## Builds Lereng Kabut, the slope above Mbah Surya's: daytime under thick cloud, mist at every
## depth, mud and puddles. Only the place so far; nobody and nothing happens here yet.
##   godot --headless --path . --script res://tools/build_kabut.gd -- [--force]
## Art: assets/environments/lereng_kabut (drawn by build_lereng.lua in its source folder).

const DIR := "res://scenes/areas/gunung/"
const ART := "res://assets/environments/lereng_kabut/exports/"
const WIDTH := 3000
const PATH_SCENE := "res://scenes/areas/gunung/jalur_gunung.tscn"
const MIST := Color(0.8, 0.86, 0.92, 1.0)
## Slice, x. Trees stand a little behind the path.
const TREES := [["pohon_rindang", 170.0], ["pohon_gundul", 380.0], ["pohon_pinus_a", 470.0], ["pohon_pinus_b", 508.0], ["pohon_sedang", 690.0],
	["pohon_pinus_c", 790.0], ["pohon_gundul", 985.0], ["pohon_rindang", 1290.0], ["pohon_pinus_a", 1425.0], ["pohon_pinus_b", 1465.0],
	["pohon_pinus_c", 1505.0], ["pohon_sedang", 1710.0], ["pohon_muda", 1865.0], ["pohon_gundul", 2060.0], ["pohon_rindang", 2430.0],
	["pohon_pinus_a", 2610.0], ["pohon_pinus_b", 2650.0], ["pohon_mati", 2840.0]]
const ROCKS := [["batu_d", 215.0], ["batu_a", 560.0], ["batu_f", 935.0], ["batu_b", 1185.0], ["batu_besar", 1565.0], ["batu_c", 1885.0],
	["batu_d", 2235.0], ["batu_a", 2525.0], ["batu_f", 2905.0], ["batu_e", 780.0], ["batu_e", 2150.0]]
## Near the camera, low in the picture.
const FRONT_ROCKS := [["batu_f", 390.0], ["batu_b", 1105.0], ["batu_e", 1780.0], ["batu_a", 2720.0]]
## Slice, x, how far below the feet the puddle lies.
const PUDDLES := [["genangan_a", 270.0, 22.0], ["genangan_b", 530.0, 12.0], ["genangan_c", 820.0, 28.0], ["genangan_d", 1130.0, 10.0],
	["genangan_e", 1390.0, 24.0], ["genangan_a", 1660.0, 14.0], ["genangan_c", 1960.0, 24.0], ["genangan_b", 2250.0, 10.0],
	["genangan_e", 2550.0, 26.0], ["genangan_d", 2810.0, 14.0]]
const SMALL := ["semak_a", "belukar", "pakis_besar", "pakis_a", "bunga_ungu", "belukar", "pakis_besar", "bunga_putih", "bunga_kuning", "jamur", "semak_b", "pakis_b", "belukar", "pakis_besar"]
const TUFTS := ["rumput_a", "rumput_b", "rumput_c", "rumput_d", "rumput_e"]

var _random := RandomNumberGenerator.new()
var _fog_count := 0


func _init() -> void:
	scenes = DIR
	if ResourceLoader.exists(DIR + "lereng_kabut.tscn") and not "--force" in OS.get_cmdline_user_args():
		print("The slope already exists; pass --force to rebuild it.")
		quit(1)
		return
	exports = ART
	_load_slices("lereng_benda")
	var ok := _save(_slope(), "lereng_kabut")
	print("KABUT=", "OK" if ok else "FAILED")
	quit(0 if ok else 1)


func _layer(parent: Node, node_name: String, file: String, scroll: float, width: float) -> Parallax2D:
	var layer := _parallax(parent, node_name, Vector2(scroll, 1.0), width, 5)
	var picture := _node(Sprite2D.new(), "Gambar", layer) as Sprite2D
	picture.texture = load(ART + file + ".png") as Texture2D
	picture.centered = false
	return layer


## Fog standing in the world: one bank, one depth. Put it behind or in front of things by z.
func _volume(parent: Node, node_name: String, top: float, height: float, density: float, speed: float, z: int, billow: float = 80.0) -> void:
	var bank := _node(ColorRect.new(), node_name, parent) as ColorRect
	bank.position = Vector2(-20, top)
	bank.size = Vector2(WIDTH + 40, height)
	bank.color = Color.WHITE
	bank.z_index = z
	bank.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var material := ShaderMaterial.new()
	material.shader = load("res://shaders/environment/kabut_volume.gdshader") as Shader
	material.set_shader_parameter("size", bank.size)
	material.set_shader_parameter("density", density)
	material.set_shader_parameter("speed", speed)
	material.set_shader_parameter("billow", billow)
	material.set_shader_parameter("seed", float(_fog_count))
	material.set_shader_parameter("centre", 0.62)
	bank.material = material
	_fog_count += 1


func _swaying(sprite: Sprite2D, from: float, bend: float) -> void:
	sprite.material = _wind(sprite, from, sprite.region_rect.size.y, bend)


func _slope() -> Node:
	_random.seed = 4242
	var root := _node(Area.new(), "LerengKabut") as Area
	root.bounds = Rect2(0, 0, WIDTH, 240)
	root.profile = load("res://resources/areas/lereng_kabut.tres")

	var back := _node(Node2D.new(), "Background", root) as Node2D
	back.z_index = -10
	_layer(back, "Langit", "lereng_langit", 0.02, 512.0)
	_layer(back, "Gunung", "lereng_gunung", 0.05, 640.0)
	_layer(back, "BukitJauh", "lereng_bukit1", 0.12, 512.0)
	_layer(back, "BukitTengah", "lereng_bukit2", 0.25, 512.0)
	_layer(back, "BukitDekat", "lereng_bukit3", 0.45, 512.0)

	# Mist at depth: it hangs over the hills, thickens in the woods and lies in the path.
	_volume(root, "KabutJauh", 70.0, 130.0, 0.9, 3.0, -9, 110.0)
	_volume(root, "KabutHutan", 92.0, 120.0, 0.9, 4.0, -7, 95.0)

	# Forest behind forest: two whole layers of crowded trees, paler the further they lie.
	var woods_far := _layer(root, "HutanDalam", "lereng_hutan1", 0.6, 512.0)
	woods_far.z_index = -8
	var woods := _layer(root, "HutanTengah", "lereng_hutan2", 0.82, 512.0)
	woods.z_index = -6
	var at := 20.0

	var trees := _node(Node2D.new(), "Pohon", root) as Node2D
	trees.z_index = -5
	for spec: Array in TREES:
		var tree := _slice(trees, spec[0], spec[1], FLOOR - 8.0, "Pohon_" + String(spec[0]))
		tree.flip_h = _random.randf() < 0.3 and String(spec[0]) != "pohon_besar"
		if String(spec[0]) in ["pohon_besar", "pohon_sedang", "pohon_muda"]:
			_swaying(tree, 70.0 if spec[0] == "pohon_besar" else 55.0, 2.6)

	# Trees crowded in on either side of the main row, so there is no clear sky between them.
	var packed := _node(Node2D.new(), "PohonRapat", root) as Node2D
	packed.z_index = -6
	var row := ["pohon_lebat_b", "pohon_pinus_a", "pohon_pinus_b", "pohon_sedang", "pohon_pinus_c", "pohon_muda", "pohon_lebat_a", "pohon_pinus_a", "pohon_pinus_b", "pohon_sedang"]
	at = 20.0
	while at < WIDTH:
		var kind: String = row[_random.randi() % row.size()]
		var crowd_tree := _slice(packed, kind, at, FLOOR - 14.0 + _random.randf_range(-3.0, 3.0), "Pohon_rapat")
		crowd_tree.flip_h = _random.randf() < 0.5
		crowd_tree.modulate = Color(0.72, 0.8, 0.86)
		if kind.begins_with("pohon_lebat") or kind == "pohon_sedang":
			_swaying(crowd_tree, 60.0, 2.2)
		at += _random.randf_range(52.0, 96.0)
	var filler := _node(Node2D.new(), "PohonIsi", root) as Node2D
	filler.z_index = -5
	at = 60.0
	while at < WIDTH:
		var kind: String = row[_random.randi() % row.size()]
		var fill_tree := _slice(filler, kind, at, FLOOR - 6.0 + _random.randf_range(-2.0, 2.0), "Pohon_isi")
		fill_tree.flip_h = _random.randf() < 0.5
		fill_tree.modulate = Color(0.9, 0.94, 0.97)
		if kind.begins_with("pohon_lebat") or kind == "pohon_sedang":
			_swaying(fill_tree, 60.0, 2.4)
		at += _random.randf_range(150.0, 250.0)

	var stones := _node(Node2D.new(), "Batu", root) as Node2D
	stones.z_index = -4
	for spec: Array in ROCKS:
		_slice(stones, spec[0], spec[1], FLOOR - 5.0, "Batu_" + String(spec[0]))
	for spec: Array in [["batang_tumbang", 835.0], ["batang_tumbang", 2160.0], ["tunggul", 1330.0], ["pagar_patah", 650.0], ["pagar_patah", 2455.0], ["akar_a", 1040.0], ["akar_a", 2330.0]]:
		_slice(stones, spec[0], spec[1], FLOOR - 3.0, "Benda_" + String(spec[0]))

	_volume(root, "KabutPohon", 108.0, 112.0, 0.9, 5.0, -5, 85.0)
	_volume(root, "KabutTengah", 130.0, 100.0, 0.85, 6.0, -1, 75.0)

	# Small growth along the verge, swaying a little.
	var verge := _node(Node2D.new(), "Tumbuhan", root) as Node2D
	verge.z_index = -2
	at = 30.0
	while at < WIDTH:
		var kind: String = SMALL[_random.randi() % SMALL.size()]
		var plant := _slice(verge, kind, at, FLOOR - 1.0 + _random.randf_range(-2, 2), "Tumbuhan")
		plant.flip_h = _random.randf() < 0.5
		_swaying(plant, 2.0, 1.6)
		at += _random.randf_range(28.0, 64.0)

	var grass := _node(Node2D.new(), "RumputTinggi", root) as Node2D
	grass.z_index = -1
	at = 8.0
	while at < WIDTH:
		var kind: String = TUFTS[_random.randi() % TUFTS.size()]
		var tuft := _slice(grass, kind, at, FLOOR + _random.randf_range(-3, 2), "Rumput")
		tuft.flip_h = _random.randf() < 0.5
		tuft.modulate = Color(0.86, 0.92, 0.9)
		_swaying(tuft, 3.0, 2.2)
		at += _random.randf_range(17.0, 34.0)

	# The path itself, mud over mud, with puddles lying in it and stones pressed in.
	var body := _solid_ground(root, WIDTH)
	_box(body, "Tanah", Rect2(0, FLOOR + 22.0, WIDTH, 40), Color("2a211d"))
	var strip := load(ART + "lereng_tanah.png") as Texture2D
	for i in ceili(WIDTH / float(strip.get_width())):
		var road := _node(Sprite2D.new(), "Jalan%d" % i, body) as Sprite2D
		road.texture = strip
		road.centered = false
		road.position = Vector2(i * strip.get_width(), FLOOR - 25.0)
	var pools := _node(Node2D.new(), "Genangan", root) as Node2D
	pools.z_index = 0
	var number := 0
	for spec: Array in PUDDLES:
		var pool := _slice(pools, spec[0], spec[1], FLOOR + float(spec[2]), "Genangan%d" % number)
		var material := ShaderMaterial.new()
		material.shader = load("res://shaders/environment/puddle_ripple.gdshader") as Shader
		material.set_shader_parameter("seed", float(number) * 0.37)
		pool.material = material
		number += 1
	for spec: Array in [["batu_injak", 1005.0, 12.0], ["batu_injak", 1700.0, 18.0], ["batu_injak", 2310.0, 14.0], ["batu_injak", 410.0, 16.0]]:
		_slice(pools, spec[0], spec[1], FLOOR + float(spec[2]), "Injakan")

	# In front of Raka: mist, then tall wet grass that parts as he walks through it, then rocks.
	_volume(root, "KabutTanah", 146.0, 104.0, 0.9, 7.0, 2, 70.0)
	var front := _node(Node2D.new(), "RumputDepan", root) as Node2D
	front.z_index = 3
	at = 0.0
	while at < WIDTH:
		var kind: String = TUFTS[_random.randi() % TUFTS.size()]
		var tuft := _slice(front, kind, at, _random.randf_range(238.0, 254.0), "Rumput")
		tuft.scale = Vector2.ONE * _random.randf_range(1.15, 1.5)
		tuft.flip_h = _random.randf() < 0.5
		tuft.modulate = Color(0.66, 0.74, 0.74)
		tuft.material = _grass_interact(tuft)
		at += _random.randf_range(30.0, 62.0)
	for spec: Array in FRONT_ROCKS:
		var rock := _slice(front, spec[0], spec[1], 258.0, "BatuDepan")
		rock.modulate = Color(0.6, 0.66, 0.7)
	var pusher := preload("res://scripts/world/grass_pusher.gd").new()
	pusher.name = "GrassPusher"
	root.add_child(pusher)
	pusher.owner = root

	# In front of the camera: huge trunks, one bare tree and one in full leaf, dark and fast.
	var close := _parallax(root, "PohonDepan", Vector2(1.25, 1.0))
	close.z_index = 6
	var nearest := 0
	for spec: Array in [["batang_depan", 520.0, 0.5], ["pohon_gundul", 1180.0, 0.46], ["batang_depan", 1720.0, 0.5], ["pohon_rindang", 2250.0, 0.44], ["batang_depan", 2640.0, 0.5]]:
		var big := _slice(close, spec[0], float(spec[1]) * 1.25, 262.0, "Depan%d_%s" % [nearest, spec[0]])
		var shade := float(spec[2])
		big.modulate = Color(shade + 0.1, shade + 0.16, shade + 0.26)
		big.flip_h = nearest % 2 == 1
		if String(spec[0]) != "batang_depan":
			_swaying(big, 60.0, 2.0)
		nearest += 1
	_volume(root, "KabutDepan", 168.0, 84.0, 0.5, 10.0, 5, 95.0)

	# Wet air: drops falling off leaves, scraps of mist, motes.
	var drops := _node(CPUParticles2D.new(), "Tetes", root) as CPUParticles2D
	drops.z_index = 4
	drops.position = Vector2(WIDTH / 2.0, -10)
	drops.amount = 90
	drops.lifetime = 1.1
	drops.preprocess = 1.1
	drops.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	drops.emission_rect_extents = Vector2(WIDTH / 2.0, 6)
	drops.direction = Vector2(-0.08, 1)
	drops.spread = 4.0
	drops.gravity = Vector2(0, 300)
	drops.initial_velocity_min = 60.0
	drops.initial_velocity_max = 120.0
	drops.color = Color(0.82, 0.9, 0.97, 0.5)
	var streak := Image.create(1, 3, false, Image.FORMAT_RGBA8)
	streak.fill(Color.WHITE)
	drops.texture = ImageTexture.create_from_image(streak)
	var scraps := _node(CPUParticles2D.new(), "Serpihan", root) as CPUParticles2D
	scraps.z_index = 5
	scraps.position = Vector2(WIDTH / 2.0, 150)
	scraps.amount = 110
	scraps.lifetime = 18.0
	scraps.preprocess = 18.0
	scraps.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	scraps.emission_rect_extents = Vector2(WIDTH / 2.0, 70)
	scraps.direction = Vector2(-1, -0.05)
	scraps.spread = 12.0
	scraps.gravity = Vector2.ZERO
	scraps.initial_velocity_min = 4.0
	scraps.initial_velocity_max = 11.0
	scraps.color = Color(0.88, 0.93, 0.97, 0.24)
	var wisp := Image.create(9, 2, false, Image.FORMAT_RGBA8)
	wisp.fill(Color.WHITE)
	scraps.texture = ImageTexture.create_from_image(wisp)
	_dust(root)

	_life(root)
	_exits(root)
	var story := _node(Node2D.new(), "Cerita", root)
	story.set_script(load("res://scripts/cinematic/kabut_story.gd"))
	var fog := _node(Node.new(), "FogPusher", root)
	fog.set_script(load("res://scripts/world/fog_pusher.gd"))
	var sound := _node(Node.new(), "Sound", root)
	sound.set_script(load("res://scripts/world/area_audio.gd"))
	sound.set("ambience", load("res://assets/audio/kabut/angin.wav"))
	sound.set("ambience_volume", -9.0)
	sound.set("music", load("res://assets/audio/murkala/cari.wav"))
	sound.set("music_volume", -22.0)

	_spawns(root, {"Start": 90.0, "FromAbove": WIDTH - 140.0})
	return root


func _exits(root: Node) -> void:
	var down := _node(ExitPoint.new(), "KeBawah", root) as ExitPoint
	down.collision_layer = 0
	down.collision_mask = 2
	down.target_scene = PATH_SCENE
	down.target_spawn = &"FromAtas"
	down.position = Vector2(24, FLOOR - 24)
	var shape := _node(CollisionShape2D.new(), "Shape", down) as CollisionShape2D
	var rectangle := RectangleShape2D.new()
	rectangle.size = Vector2(32, 48)
	shape.shape = rectangle
	# Where the way goes on, for the story to take up.
	var end := _interactable(root, "Ujung", "Periksa", "Jalan setapak menghilang ke dalam kabut.")
	end.position = Vector2(WIDTH - 60.0, FLOOR)


func _life(root: Node) -> void:
	var life := _node(Node2D.new(), "Hidup", root) as Node2D
	life.z_index = -1
	life.set_script(load("res://scripts/world/lereng_life.gd"))
	var crow_fly: Array[Texture2D] = []
	for i in 4:
		crow_fly.append(_cut("gagak_terbang_%d" % i))
	life.set("crow_fly", crow_fly)
	life.set("crow_sit", _cut("gagak_hinggap"))
	# Crows sit on the tops of the rocks.
	var seats := PackedVector2Array()
	for spec: Array in [["batu_besar", 1565.0, 100.0], ["batu_d", 215.0, 72.0], ["batu_d", 2235.0, 72.0], ["batu_a", 560.0, 56.0], ["batu_f", 2905.0, 48.0]]:
		seats.append(Vector2(float(spec[1]) + 6.0, FLOOR - 5.0 - float(spec[2]) + 3.0))
	life.set("rocks", seats)
	var hoots: Array[AudioStream] = []
	for i in 5:
		hoots.append(load("res://assets/audio/kabut/hantu_%d.wav" % i) as AudioStream)
	life.set("hoots", hoots)
	# Eyes in the dark: under the hollow trunks and low in the bushes.
	var eyes := PackedVector2Array()
	for x_ in [300.0, 760.0, 1090.0, 1530.0, 1960.0, 2300.0, 2700.0]:
		eyes.append(Vector2(x_, FLOOR - 15.0 + _random.randf_range(-3.0, 4.0)))
	life.set("eye_spots", eyes)


func _cut(slice_name: String) -> Texture2D:
	var cell := AtlasTexture.new()
	cell.atlas = _slices[slice_name][0]
	cell.region = _slices[slice_name][1]
	return cell
