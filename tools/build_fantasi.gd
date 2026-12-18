extends "res://tools/area_builder.gd"
## Builds the forest of the other world, where the tear above Lereng Kabut drops Raka: dusk under
## an aurora, a grass ledge over a stone bank and river, a big tree with a lantern, a campfire,
## and a waterfall. Raka arrives, remembers Fillya, and begins exploring.
##   godot --headless --path . --script res://tools/build_fantasi.gd -- [--force]
## Art: assets/environments/hutan_fantasi (see the scripts in its source folder).

## The default build uses the hand-drawn pixel restoration at native gameplay density.
## Pass --legacy to build a separate scene from the previous sheets.
const DIR := "res://scenes/areas/fantasi/"
const ART := "res://assets/environments/hutan_fantasi/exports/"
const WIDTH := 1500
const WATER_TOP := 224.0
const FALLS_X := 1120.0
const FIRE_X := 330.0
const BIG_TREE_X := 150.0
## Slice, x. Broad trees in full leaf, as in the picture; few pines.
const TREES := [["pohon_lebat_a", 470.0], ["pohon_rindang", 640.0], ["pohon_sedang", 800.0], ["pohon_lebat_b", 900.0],
	["pohon_rindang", 1330.0], ["pohon_muda", 1450.0]]
const ROCKS := [["batu_d", 40.0], ["batu_c", 255.0], ["batu_a", 420.0], ["batu_f", 735.0], ["batu_b", 960.0], ["batu_e", 1250.0], ["batu_a", 1400.0]]
## The undergrowth behind the path (fantasi_tumbuhan): bushes, ferns, broad leaves, tall grass.
var SMALL := ["semak_liar_a", "pakis_hutan_b", "daun_lebar_a", "rumput_tinggi_b", "semak_liar_b", "pakis_hutan_a",
	"rumput_bunga_a", "daun_lebar_b", "rumput_tinggi_d", "pakis_kecil"]
## Grass Raka walks through: tall behind him, short in front so it hides only his feet.
var TALL := ["rumput_tinggi_a", "rumput_tinggi_b", "rumput_tinggi_c", "rumput_tinggi_d", "rumput_sedang_a",
	"rumput_bunga_a", "rumput_sedang_b", "rumput_tinggi_a"]
var LOW := ["rumput_pendek_a", "rumput_pendek_b", "rumput_pendek_a", "rumput_bunga_b", "rumput_sedang_b"]
var FRONT := ["depan_a", "depan_b", "depan_c", "pakis_besar"]

var _redraw := "--legacy" not in OS.get_cmdline_user_args()
var _random := RandomNumberGenerator.new()
var _fog_count := 0


func _init() -> void:
	scenes = DIR
	var file := "hutan_fantasi_legacy" if not _redraw else "hutan_fantasi"
	if ResourceLoader.exists(DIR + file + ".tscn") and not "--force" in OS.get_cmdline_user_args():
		print("The forest already exists; pass --force to rebuild it.")
		quit(1)
		return
	exports = ART
	print("FANTASI: loading native-grid vegetation, rocks and trees")
	_load_slices("fantasi_benda")
	_load_slices("fantasi_tumbuhan")
	if _redraw:
		# The redraw stays on the same 1 px grid as Raka and the original environment.
		_load_slices("fantasi_pixel_tumbuhan")
		_load_slices("fantasi_pixel_batu")
		for tree: String in ["pohon_lebat_a", "pohon_lebat_b", "pohon_rindang", "pohon_sedang", "pohon_muda", "pohon_besar"]:
			_load_single(tree, ART + "fantasi_pixel_%s.png" % tree, 1.0)
		SMALL = ["semak_liar_a", "pakis_hutan_b", "daun_lebar_a", "rumput_tinggi_b", "pakis_hutan_a", "rumput_bunga_a"]
		# Keep the hand-drawn native-grid variants from the original sheet in the mix too;
		# the restored sheet intentionally has fewer slices, and the path should stay varied.
		TALL = ["rumput_tinggi_a", "rumput_tinggi_b", "rumput_tinggi_c", "rumput_sedang_a",
			"rumput_tinggi_d", "rumput_sedang_b", "rumput_bunga_a", "rumput_bunga_b"]
		LOW = ["rumput_pendek_a", "rumput_pendek_b", "rumput_pendek_a", "rumput_bunga_b", "rumput_sedang_b"]
		FRONT = ["pakis_hutan_b"]
	print("FANTASI: building the forest area")
	var forest := _forest()
	print("FANTASI: packing scene")
	var ok := _save(forest, file)
	print("FANTASI=", "OK" if ok else "FAILED")
	quit(0 if ok else 1)


func _layer(parent: Node, node_name: String, file: String, scroll: float, width: float) -> Parallax2D:
	var layer := _parallax(parent, node_name, Vector2(scroll, 1.0), width, 5)
	var picture := _node(Sprite2D.new(), "Gambar", layer) as Sprite2D
	picture.texture = load(ART + file + ".png") as Texture2D
	picture.centered = false
	return layer


## Mist at one depth, blue-grey going violet, as kabut_volume lays it.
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
	material.set_shader_parameter("colour", Color(0.6, 0.6, 0.78))
	material.set_shader_parameter("shade", Color(0.36, 0.34, 0.55))
	material.set_shader_parameter("density", density)
	material.set_shader_parameter("speed", speed)
	material.set_shader_parameter("billow", billow)
	material.set_shader_parameter("seed", float(_fog_count) + 7.0)
	material.set_shader_parameter("centre", 0.62)
	bank.material = material
	_fog_count += 1


## Layer the existing volumetric shader behind the walkable ground. Each bank has its own drift.
func _volumetric(parent: Node, node_name: String, top: float, height: float, density: float, speed: float, z: int, offset: float) -> void:
	var bank := _node(ColorRect.new(), node_name, parent) as ColorRect
	bank.position = Vector2(-20, top)
	bank.size = Vector2(WIDTH + 40, height)
	bank.color = Color.WHITE
	bank.z_index = z
	bank.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var material := ShaderMaterial.new()
	material.shader = load("res://shaders/weather/volumetric_fog.gdshader") as Shader
	material.set_shader_parameter("size", bank.size)
	material.set_shader_parameter("scroll", offset)
	material.set_shader_parameter("colour", Color(0.32, 0.39, 0.56))
	material.set_shader_parameter("lit", Color(0.58, 0.69, 0.82))
	material.set_shader_parameter("density", density)
	material.set_shader_parameter("speed", speed)
	material.set_shader_parameter("beam_structure", 0.7)
	bank.material = material


func _swaying(sprite: Sprite2D, from: float, bend: float) -> void:
	# The wind shader counts texels, so painted art, which has more of them, is given more.
	var texels: float = sprite.get_meta(&"texels", 1.0)
	var material := _wind(sprite, from * texels, sprite.region_rect.size.y, bend * texels)
	material.set_shader_parameter("flutter", texels)
	sprite.material = material


## Lets a stone or a log throw a shadow from lights that cast them: an oval the size of its
## lower body, so the shadow starts at its foot.
func _caster(sprite: Sprite2D) -> void:
	var size := sprite.region_rect.size
	var occluder := _node(LightOccluder2D.new(), "Bayangan", sprite) as LightOccluder2D
	var shape := OccluderPolygon2D.new()
	var points := PackedVector2Array()
	for i in 12:
		var a := TAU * i / 12.0
		points.append(Vector2(cos(a) * size.x * 0.4, -size.y * 0.4 + sin(a) * size.y * 0.38))
	shape.polygon = points
	occluder.occluder = shape


## A clump of grass that sways and bends away from whoever walks through it.
func _tuft(parent: Node, kind: String, x: float, bottom: float, bend: float) -> Sprite2D:
	var tuft := _slice(parent, kind, x, bottom, "Rumput")
	tuft.flip_h = _random.randf() < 0.5
	var material := _grass_interact(tuft)
	material.set_shader_parameter("max_bend", bend)
	material.set_shader_parameter("push_range", 20.0)
	material.set_shader_parameter("vertical_range", 24.0)
	material.set_shader_parameter("wind_sway", 1.6)
	material.set_shader_parameter("wind_speed", 1.2 + _random.randf() * 0.5)
	tuft.material = material
	return tuft


## An animation strip from exports, one row of frames.
func _animated(parent: Node, node_name: String, file: String, cell: Vector2i, fps: float, at: Vector2) -> AnimatedSprite2D:
	var sprite := _node(AnimatedSprite2D.new(), node_name, parent) as AnimatedSprite2D
	sprite.sprite_frames = _strip(ART + file + ".png", cell, fps)
	sprite.centered = false
	sprite.position = at
	sprite.autoplay = "default"
	sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	return sprite


func _forest() -> Node:
	_random.seed = 777
	var root := _node(Area.new(), "HutanFantasi") as Area
	root.bounds = Rect2(0, 0, WIDTH, 240)
	root.profile = load("res://resources/areas/hutan_fantasi.tres")

	var back := _node(Node2D.new(), "Background", root) as Node2D
	back.z_index = -10
	_layer(back, "Langit", "fantasi_langit", 0.02, 512.0)
	# The aurora: three curtains strung across the sky, each a little behind the others in time.
	var lights := _parallax(back, "Aurora", Vector2(0.05, 1.0), 640.0, 3)
	for spec: Array in [[20.0, 6.0, 0], [250.0, 18.0, 15], [450.0, 0.0, 30]]:
		var curtain := _animated(lights, "Tirai", "fantasi_aurora", Vector2i(226, 85), 7.5, Vector2(spec[0], spec[1]))
		curtain.frame = int(spec[2])
		# The curtains give off their own light: bright through the dusk, added onto the sky.
		var glow := ShaderMaterial.new()
		glow.shader = load("res://shaders/lighting/emissive_add.gdshader") as Shader
		glow.set_shader_parameter("gain", 0.7)
		curtain.material = glow
		curtain.modulate = Color(1, 1, 1, 0.6)
	_layer(back, "BukitJauh", "fantasi_bukit2", 0.12, 512.0)
	_layer(back, "BukitDekat", "fantasi_bukit3", 0.25, 512.0)
	_volumetric(root, "KabutJauh", 84.0, 120.0, 0.38, 2.2, -9, 0.0)

	var woods_far := _layer(root, "HutanDalam", "fantasi_hutan1", 0.6, 512.0)
	woods_far.z_index = -8
	var woods := _layer(root, "HutanTengah", "fantasi_hutan2", 0.82, 512.0)
	woods.z_index = -7
	_volumetric(root, "KabutHutan", 110.0, 110.0, 0.3, 3.1, -7, 140.0)

	# The cliff and the falls coming over it, behind the ledge.
	var falls := _node(Node2D.new(), "AirTerjun", root) as Node2D
	falls.z_index = -6
	var cliff := _node(Sprite2D.new(), "Tebing", falls) as Sprite2D
	cliff.texture = _lit(ART + "fantasi_tebing.png")
	cliff.centered = false
	cliff.position = Vector2(FALLS_X - 95.0, FLOOR - 118.0)
	var water := _animated(falls, "Air", "fantasi_air_terjun", Vector2i(132, 118), 10.0, Vector2(FALLS_X - 66.0, FLOOR - 112.0))
	water.modulate = Color(0.92, 0.95, 1.0)
	# The existing pusher also drives a small, springy sideways response at the foot of the falls.
	# This shader handles that motion and the selective foam glow in one material.
	var fall_material := ShaderMaterial.new()
	fall_material.shader = load("res://shaders/environment/waterfall_interact.gdshader") as Shader
	fall_material.set_shader_parameter("texels", 1.0)
	fall_material.set_shader_parameter("push_range", 72.0)
	fall_material.set_shader_parameter("max_bend", 5.0)
	fall_material.set_shader_parameter("vertical_range", 26.0)
	fall_material.set_shader_parameter("gain", 0.55)
	fall_material.set_shader_parameter("from_luma", 0.62)
	water.material = fall_material
	# The falls light the rocks; the shader above keeps bloom selective to bright foam.
	_local_light(falls, "CahayaAir", Vector2(FALLS_X, FLOOR - 40.0), 96.0, 1.6, Color(0.45, 0.85, 0.95), 2, false, 0.15)
	var lip := _node(Sprite2D.new(), "Bibir", falls) as Sprite2D
	lip.texture = load(ART + "fantasi_tebing_bibir.png") as Texture2D
	lip.centered = false
	lip.position = Vector2(FALLS_X - 29.0, FLOOR - 113.0)
	var spray := _node(CPUParticles2D.new(), "Percikan", falls) as CPUParticles2D
	spray.position = Vector2(FALLS_X, FLOOR - 8.0)
	spray.amount = 30
	spray.lifetime = 1.2
	spray.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	spray.emission_rect_extents = Vector2(24, 2)
	spray.direction = Vector2(0, -1)
	spray.spread = 60.0
	spray.gravity = Vector2(0, 40)
	spray.initial_velocity_min = 10.0
	spray.initial_velocity_max = 26.0
	spray.color = Color(0.75, 0.9, 0.95, 0.7)

	var trees := _node(Node2D.new(), "Pohon", root) as Node2D
	trees.z_index = -5
	var row := ["pohon_lebat_a", "pohon_lebat_b", "pohon_sedang", "pohon_rindang", "pohon_muda", "pohon_sedang"]
	var at := 380.0
	while at < WIDTH:
		if absf(at - FALLS_X) > 110.0:
			var kind: String = row[_random.randi() % row.size()]
			var back_tree := _slice(trees, kind, at, FLOOR - 10.0 + _random.randf_range(-3.0, 3.0), "Pohon_belakang")
			back_tree.flip_h = _random.randf() < 0.5
			back_tree.modulate = Color(0.72, 0.74, 0.9)
			_swaying(back_tree, 60.0, 2.2)
		at += _random.randf_range(70.0, 120.0)
	# Smaller silhouettes fill the gaps behind the near trees without changing the path.
	var distant := _node(Node2D.new(), "PohonJauh", root) as Node2D
	distant.z_index = -6
	var spacing := RandomNumberGenerator.new()
	spacing.seed = 1837
	var distant_x := 35.0
	while distant_x < WIDTH:
		if absf(distant_x - FALLS_X) > 120.0:
			var kind: String = row[spacing.randi() % row.size()]
			var tree := _slice(distant, kind, distant_x, FLOOR - 15.0 + spacing.randf_range(-3.0, 3.0), "PohonJauh")
			tree.scale *= spacing.randf_range(0.56, 0.76)
			tree.flip_h = spacing.randf() < 0.5
			tree.modulate = Color(0.48, 0.55, 0.7)
			_swaying(tree, 55.0, 1.5)
		distant_x += spacing.randf_range(55.0, 88.0)
	for spec: Array in TREES:
		if absf(float(spec[1]) - FALLS_X) < 120.0:
			continue
		var tree := _slice(trees, spec[0], spec[1], FLOOR - 6.0, "Pohon_" + String(spec[0]))
		tree.flip_h = _random.randf() < 0.4
		_swaying(tree, 60.0, 2.4)

	# The big tree on the left, with the lantern hung off its branch.
	var big := _slice(trees, "pohon_besar", BIG_TREE_X, FLOOR - 4.0, "PohonBesar")
	big.flip_h = true
	_swaying(big, 70.0, 2.0)
	var lantern := _node(Sprite2D.new(), "Lentera", root) as Sprite2D
	lantern.texture = load(ART + "fantasi_lentera.png") as Texture2D
	lantern.centered = false
	lantern.position = Vector2(BIG_TREE_X + 52.0, 84.0)
	lantern.z_index = -4
	lantern.material = _cloth(lantern, false)
	# A candle in it: the glass glows, and it lights the trunk and the ground below.
	_emissive(lantern, 1.0, 0.55)
	var candle := _local_light(root, "CahayaLentera", lantern.position + Vector2(6.5, 16.0), 64.0, 3.2, Color(1.0, 0.66, 0.34), 1, false, 0.35, 0.5)
	candle.set("variation", 0.07)

	# The aurora lights the tops of the trees from above, cold and faint.
	var sky_glow := _node(Node2D.new(), "CahayaAurora", root) as Node2D
	for x: float in [260.0, 760.0, 1260.0]:
		_local_light(sky_glow, "Aurora", Vector2(x, 10.0), 230.0, 0.8, Color(0.42, 0.95, 0.85), 2)

	var stones := _node(Node2D.new(), "Batu", root) as Node2D
	stones.z_index = -4
	for spec: Array in ROCKS:
		if absf(float(spec[1]) - FIRE_X) > 40.0:
			var stone := _slice(stones, spec[0], spec[1], FLOOR - 4.0, "Batu_" + String(spec[0]))
			if absf(float(spec[1]) - FIRE_X) < 160.0:
				_caster(stone)
	_caster(_slice(stones, "batang_tumbang", 560.0, FLOOR - 3.0, "Batang"))
	_slice(stones, "tunggul", 1010.0, FLOOR - 3.0, "Tunggul")

	_volumetric(root, "KabutTengah", 140.0, 90.0, 0.23, 4.3, -3, 300.0)

	var verge := _node(Node2D.new(), "Tumbuhan", root) as Node2D
	verge.z_index = -2
	at = 30.0
	while at < WIDTH:
		if absf(at - FIRE_X) > 30.0:
			var kind: String = SMALL[_random.randi() % SMALL.size()]
			var plant := _slice(verge, kind, at, FLOOR - 2.0 + _random.randf_range(-2, 1), "Tumbuhan")
			plant.flip_h = _random.randf() < 0.5
			_swaying(plant, 2.0, 1.6)
		at += _random.randf_range(26.0, 52.0)
	# Small things on the ground: mushrooms in the damp by stones and stumps, little plants
	# between the stones.
	for spec: Array in [["jamur_a", 262.0], ["jamur_b", 568.0], ["jamur_a", 744.0], ["jamur_b", 1016.0], ["jamur_a", 1258.0]]:
		_slice(verge, spec[0], spec[1], FLOOR - 1.0, "Jamur")
	for x: float in [48.0, 428.0, 968.0, 1408.0]:
		var sprig := _slice(verge, "tanaman_batu", x + 10.0, FLOOR - 1.0, "TanamanBatu")
		_swaying(sprig, 1.0, 1.0)

	# The campfire on the ledge, warm on everything near it.
	var fire := _node(Node2D.new(), "ApiUnggun", root) as Node2D
	fire.z_index = -1
	var flame := _animated(fire, "Api", "fantasi_unggun", Vector2i(48, 90), 12.0, Vector2(FIRE_X - 24.0, FLOOR - 84.0))
	_emissive(flame, 1.1, 0.3)
	# The one light here that throws shadows: stones and the stump turn their backs to it.
	_local_light(fire, "Cahaya", Vector2(FIRE_X, FLOOR - 14.0), 130.0, 1.9, Color(1.0, 0.46, 0.16), 1, true, 0.5, 0.0)
	_smoke(fire, "Asap", Vector2(FIRE_X + 1.0, FLOOR - 30.0))
	var embers := _node(CPUParticles2D.new(), "Bara", fire) as CPUParticles2D
	embers.position = Vector2(FIRE_X, FLOOR - 18.0)
	embers.amount = 10
	embers.lifetime = 1.6
	embers.direction = Vector2(0, -1)
	embers.spread = 20.0
	embers.gravity = Vector2(3, -8)
	embers.initial_velocity_min = 10.0
	embers.initial_velocity_max = 22.0
	embers.color = Color(1.0, 0.7, 0.3, 1.0)
	embers.material = _additive()

	# Grass Raka walks through, which bends away from him (grass_interact + GrassPusher):
	# a dense row of tall clumps behind him and short grass in front, at his feet.
	var grass := _node(Node2D.new(), "Rumput", root) as Node2D
	grass.z_index = -1
	at = 6.0
	while at < WIDTH:
		# In stands with thinner stretches between, so it never reads as a fence.
		var stand := sin(at * 0.011) + sin(at * 0.027 + 1.3) * 0.6
		if absf(at - FIRE_X) > 22.0 and (stand > -0.5 or _random.randf() < 0.35):
			var kind: String = TALL[_random.randi() % TALL.size()] if stand > 0.0 else LOW[_random.randi() % LOW.size()]
			_tuft(grass, kind, at, FLOOR - 1.0 + _random.randf_range(-1, 1), 5.0)
		at += (_random.randf_range(8.0, 16.0) if stand > 0.0 else _random.randf_range(14.0, 26.0)) * (0.5 if _redraw else 1.0)
	var near_grass := _node(Node2D.new(), "RumputDepan", root) as Node2D
	near_grass.z_index = 1
	at = 12.0
	while at < WIDTH:
		if absf(at - FIRE_X) > 26.0:
			_tuft(near_grass, LOW[_random.randi() % LOW.size()], at, FLOOR + 3.0 + _random.randf_range(0, 2), 3.0)
		at += _random.randf_range(14.0, 30.0) * (0.55 if _redraw else 1.0)
	var pusher := preload("res://scripts/world/grass_pusher.gd").new()
	pusher.name = "GrassPusher"
	root.add_child(pusher)
	pusher.owner = root

	# The ledge: turf to walk on, the old wall under it, the river along its foot.
	var body := _solid_ground(root, WIDTH)
	_box(body, "Tanah", Rect2(0, FLOOR + 43.0, WIDTH, 18), Color("211722"))
	var strip := _lit(ART + ("fantasi_pixel_tanah.png" if _redraw else "fantasi_tanah.png"))
	var strip_width := strip.get_width()
	for i in ceili(float(WIDTH) / float(strip_width)):
		var ledge := _node(Sprite2D.new(), "Tepi%d" % i, body) as Sprite2D
		ledge.texture = strip
		ledge.centered = false
		ledge.position = Vector2(i * strip_width, FLOOR - 21.0)
	var river := _node(Node2D.new(), "Sungai", root) as Node2D
	river.z_index = 1
	var surface := _rect(river, "Air", Rect2(0, WATER_TOP, WIDTH, 240.0 - WATER_TOP), "environment/water_surface")
	var water_material := surface.material as ShaderMaterial
	water_material.set_shader_parameter("size", surface.size)
	water_material.set_shader_parameter("shallow", Color("3a7c8a"))
	water_material.set_shader_parameter("deep", Color("1e2c52"))
	water_material.set_shader_parameter("glint", Color("9fe8e0"))
	water_material.set_shader_parameter("glints", 0.18)
	water_material.set_shader_parameter("flow", 1.0)
	var mirror := _rect(river, "Pantulan", Rect2(0, WATER_TOP, WIDTH, 240.0 - WATER_TOP), "environment/water_reflection")
	mirror.modulate = Color(1, 1, 1, 0.35)
	for spec: Array in [["batu_e", 120.0], ["batu_c", 520.0], ["batu_e", 880.0], ["batu_b", 1280.0]]:
		var stone := _slice(river, spec[0], spec[1], 244.0, "BatuSungai")
		stone.modulate = Color(0.62, 0.6, 0.78)

	# Reuse the mountain's four crow frames; the forest has its own call.
	var gunung_exports := "res://assets/environments/gunung/exports/"
	var gunung_json: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(gunung_exports + "gunung.json"))
	var gunung_sheet := load(gunung_exports + "gunung.png") as Texture2D
	var crow_frames: Array[Texture2D] = []
	for i in 4:
		var bounds: Dictionary = {}
		for slice: Dictionary in gunung_json["meta"]["slices"]:
			if slice["name"] == "burung_%d" % i:
				bounds = slice["keys"][0]["bounds"]
				break
		assert(not bounds.is_empty(), "Mountain crow frame is missing")
		var cut := AtlasTexture.new()
		cut.atlas = gunung_sheet
		cut.region = Rect2(bounds["x"], bounds["y"], bounds["w"], bounds["h"])
		crow_frames.append(cut)
	var crows := _node(Node2D.new(), "Gagak", root) as Node2D
	crows.z_index = -4
	crows.set_script(load("res://scripts/world/fantasi_crows.gd"))
	crows.set("bird_frames", crow_frames)

	# In front: ferns, dark, close to the camera.
	var front := _node(Node2D.new(), "Depan", root) as Node2D
	front.z_index = 3
	at = 20.0
	while at < WIDTH:
		var kind: String = FRONT[_random.randi() % FRONT.size()]
		var fern := _slice(front, kind, at, 252.0, "PakisDepan")
		if kind == "pakis_besar":
			fern.scale = Vector2.ONE * _random.randf_range(1.1, 1.3)
		fern.flip_h = _random.randf() < 0.5
		fern.modulate = Color(0.32, 0.36, 0.46)
		_swaying(fern, 2.0, 2.0)
		at += _random.randf_range(140.0, 260.0)
	_volume(root, "KabutDepan", 176.0, 70.0, 0.35, 9.0, 2, 90.0)

	# Fireflies, a pixel each, coming and going; leaves drifting down.
	var flies := _node(CPUParticles2D.new(), "KunangKunang", root) as CPUParticles2D
	flies.z_index = 4
	flies.position = Vector2(WIDTH / 2.0, 150)
	flies.amount = 72
	flies.lifetime = 7.5
	flies.preprocess = 7.5
	flies.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	flies.emission_rect_extents = Vector2(WIDTH / 2.0, 50)
	flies.direction = Vector2(0.08, -1)
	flies.spread = 180.0
	flies.gravity = Vector2(0, -0.35)
	flies.initial_velocity_min = 1.5
	flies.initial_velocity_max = 6.0
	flies.tangential_accel_min = -1.8
	flies.tangential_accel_max = 1.8
	flies.damping_min = 0.3
	flies.damping_max = 1.4
	flies.scale_amount_min = 0.55
	flies.scale_amount_max = 1.15
	flies.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	var blink := Gradient.new()
	blink.offsets = PackedFloat32Array([0.0, 0.12, 0.22, 0.34, 0.48, 0.62, 0.76, 0.9, 1.0])
	blink.colors = PackedColorArray([
		Color(0.78, 0.95, 0.4, 0.0), Color(0.78, 0.95, 0.4, 0.35), Color(0.8, 1.0, 0.5, 1.0),
		Color(0.38, 0.8, 0.54, 0.16), Color(0.95, 1.0, 0.62, 0.88), Color(0.42, 0.82, 0.7, 0.22),
		Color(0.58, 0.95, 0.72, 0.95), Color(0.65, 0.92, 0.55, 0.28), Color(0.78, 0.95, 0.4, 0.0)])
	flies.color_ramp = blink
	flies.material = _additive()
	var wind := _node(Node2D.new(), "Angin", root) as Node2D
	wind.set_script(load("res://scripts/world/wind_gusts.gd"))
	wind.z_index = 4
	var leaves := _node(CPUParticles2D.new(), "Daun", wind) as CPUParticles2D
	leaves.position = Vector2(WIDTH / 2.0, -10)
	leaves.amount = 24
	leaves.lifetime = 9.0
	leaves.preprocess = 9.0
	leaves.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	leaves.emission_rect_extents = Vector2(WIDTH / 2.0, 4)
	leaves.direction = Vector2(-0.4, 1)
	leaves.spread = 20.0
	leaves.gravity = Vector2(-2, 6)
	leaves.initial_velocity_min = 8.0
	leaves.initial_velocity_max = 16.0
	leaves.angular_velocity_min = -110.0
	leaves.angular_velocity_max = 110.0
	leaves.scale_amount_min = 0.8
	leaves.scale_amount_max = 1.15
	leaves.color = Color(1.0, 0.9, 0.74)
	leaves.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	var leaf_frame := AtlasTexture.new()
	leaf_frame.atlas = load("res://assets/effects/ambience/leaf.png") as Texture2D
	leaf_frame.region = Rect2(0, 0, 5, 4)
	leaves.texture = leaf_frame

	var story := _node(Node2D.new(), "Kedatangan", root)
	story.set_script(load("res://scripts/cinematic/fantasi_arrival.gd"))
	var sound := _node(Node.new(), "Sound", root)
	sound.set_script(load("res://scripts/world/area_audio.gd"))
	sound.set("ambience", load("res://assets/audio/fantasi/hutan.wav"))
	sound.set("ambience_volume", -8.0)

	_spawns(root, {"Datang": 110.0})
	return root
