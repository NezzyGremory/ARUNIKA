extends "res://tools/area_builder.gd"
## Builds Jalan Sawah, the road from Universitas Arunika toward the market: worn asphalt between
## paddies and a river, a volcano behind, and a low sun.
##   godot --headless --path . --script res://tools/build_jalan.gd -- [--force]
## Art: assets/environments/jalan (Aseprite), plus the village's flora and the shared trees.

const DIR := "res://scenes/areas/jalan_sawah/"
const ART := "res://assets/environments/jalan/exports/"
const DESA := "res://assets/environments/desa_pendek/exports/"
const SHARED := "res://assets/environments/shared/exports/"
const SOUND := "res://assets/audio/desa_pendek/"
const CAMPUS := "res://scenes/areas/uniru/university_arunika.tscn"
const WIDTH := 2400
## Where the sun stands in the picture, in game pixels from the top left of the screen. The
## painted sun, the rays and the glitter on the river are all laid out from it.
const SUN := Vector2(150, 86)
const ROAD_TOP := 172.0
const BANK_TOP := 197.0
const WATER_TOP := 214.0
const POLES := [150.0, 560.0, 980.0, 1390.0, 1800.0, 2210.0]
## [art slice, centre x, foot]. Foot is where the hole's bottom edge lies on the road.
const HOLES := [["lubang_a", 470.0, 196.0], ["lubang_c", 552.0, 197.0], ["lubang_b", 612.0, 193.0], ["tambalan", 700.0, 195.0],
	["lubang_a", 1010.0, 195.0], ["lubang_c", 1096.0, 197.0], ["lubang_b", 1150.0, 194.0], ["lubang_a", 1420.0, 196.0],
	["lubang_c", 1700.0, 197.0], ["tambalan", 1770.0, 194.0], ["lubang_b", 1950.0, 195.0], ["lubang_a", 2056.0, 197.0]]
## Which holes hold water, by their x.
const PUDDLES := [552.0, 1096.0, 1700.0]
## Trees standing behind the road: [slice, x, sheet].
const TREES := [["trembesi", -8.0, "pohon"], ["kelapa", 330.0, "flora"], ["mangga", 760.0, "flora"], ["kelapa", 1150.0, "flora"],
	["bambu", 1330.0, "flora"], ["mangga", 1640.0, "flora"], ["kelapa", 2000.0, "flora"], ["trembesi", 2300.0, "pohon"]]
## Slice -> [where the leaves start to sway, height, how far].
const SWAY := {"trembesi": [70.0, 188.0, 6.0], "mangga": [50.0, 120.0, 4.0], "kelapa": [90.0, 150.0, 7.0], "bambu": [30.0, 110.0, 6.0]}
## [slice, x, foot]: what stands in the paddies.
const FARM := [["orang_sawah", 880.0, 171.0], ["orang_sawah", 1480.0, 171.0], ["jerami", 1280.0, 174.0], ["jerami", 1310.0, 175.0],
	["jerami", 2120.0, 174.0]]
## Look-at points: [node name, x, prompt, text]
const EXAMINE := [
	["Lubang1", 552.0, "Lihat lubang", "Lubang segede ini, motor bisa patah as-nya. Pantes pada jalan pelan-pelan."],
	["TanggulSungai", 700.0, "Lihat sungai", "Airnya jernih, ngalir pelan di antara batu. Kalau lagi nggak buru-buru, enak duduk di sini."],
	["Awas", 1010.0, "Baca papan", "AWAS LUBANG. Ditulis tangan. Dan lubangnya tepat di belakang papannya."],
	["OrangSawah", 1480.0, "Lihat orang-orangan", "Orang-orangan sawah, pakai baju bekas dan caping. Burungnya malah hinggap di topinya."],
	["Pasar", 2120.0, "Baca papan", "PASAR ARUNIKA 1 KM. Kalau jalan kaki, kira-kira dua puluh menit. Kalau Adik yang jalan, satu jam."],
]


func _init() -> void:
	scenes = DIR
	exports = ART
	if ResourceLoader.exists(DIR + "jalan_sawah.tscn") and not "--force" in OS.get_cmdline_user_args():
		print("The road already exists; pass --force to rebuild it.")
		quit(1)
		return
	DirAccess.make_dir_recursive_absolute(DIR)
	_load_slices("jalan_latar")
	_load_slices("jalan")
	_load_slices("benda")
	exports = SHARED
	_load_slices("pohon")
	exports = DESA
	_load_slices("desa_flora")
	exports = ART
	var ok := _save(_road(), "jalan_sawah")
	print("JALAN=", "OK" if ok else "FAILED")
	quit(0 if ok else 1)


func _road() -> Node:
	var root := _node(Area.new(), "JalanSawah") as Area
	root.bounds = Rect2(0, 0, WIDTH, 240)
	root.profile = load("res://resources/areas/jalan_sawah.tres")
	root.mission = PackedStringArray()
	_background(root)
	_paddies(root)
	_trees_and_farms(root)
	_road_surface(root)
	_river(root)
	_wires(root)
	_people(root)
	var points := _node(Node2D.new(), "Interactables", root)
	for spec: Array in EXAMINE:
		_interactable(points, spec[0], spec[2], spec[3]).position = Vector2(spec[1], FLOOR)
	_door(points, "KeKampus", 24.0, "Kembali ke kampus", CAMPUS, &"FromEast")
	_foreground(root)
	_light(root)
	_effects(root)
	_walk(root)
	var shadows := _node(Node2D.new(), "Shadows", root)
	shadows.set_script(load("res://scripts/world/cast_shadows.gd"))
	shadows.set("minimum_strength", 0.7)
	_sound(root)
	_spawns(root, {"Start": 60.0, "FromCampus": 60.0, "FromMarket": WIDTH - 60.0})
	return root


func _background(root: Node) -> void:
	var back := _node(Node2D.new(), "Background", root) as Node2D
	back.z_index = -10
	var sky := _parallax(back, "Sky", Vector2(0, 0))
	_corner(sky, "langit", 0, 0, "Art")
	var glow := _glow(sky, "SunGlow", SUN, 110, Color(1.0, 0.82, 0.46, 0.14))
	glow.z_index = 1
	var range_far := _parallax(back, "GunungJauh", Vector2(0.06, 0.0))
	_corner(range_far, "gunung_jauh", -30, 48, "Art")
	range_far.modulate = Color(1.0, 0.92, 0.95)
	var valley := _parallax(back, "KabutLembah", Vector2(0.09, 0.0))
	_fog(valley, "Mist", Rect2(-30, 92, 700, 50), 0.55, 0.4, 0.95, 2.0, Color(1.0, 0.78, 0.74, 0.8))
	var mountain := _parallax(back, "Gunung", Vector2(0.12, 0.0))
	_corner(mountain, "gunung", -80, 10, "Art")
	var far := _parallax(back, "BukitJauh", Vector2(0.22, 0.0))
	_corner(far, "bukit_jauh", 0, 70, "Art")
	var mist_far := _parallax(back, "KabutJauh", Vector2(0.3, 0.0))
	_fog(mist_far, "Mist", Rect2(-20, 84, 1100, 60), 0.62, 0.34, 0.8, 3.0, Color(1.0, 0.74, 0.7, 0.8))
	var near := _parallax(back, "BukitDekat", Vector2(0.42, 0.0))
	_corner(near, "bukit_dekat", 0, 100, "Art")
	var mist_near := _parallax(back, "KabutDekat", Vector2(0.55, 0.0))
	_fog(mist_near, "Mist", Rect2(-20, 116, 1540, 62), 0.6, 0.36, 0.85, 5.0, Color(1.0, 0.76, 0.7, 0.8))
	var field := _parallax(back, "SawahJauh", Vector2(0.8, 0.0), 1280.0, 3)
	_corner(field, "padi_jauh", 0, 134, "Art")


func _paddies(root: Node) -> void:
	var field := _node(Node2D.new(), "Sawah", root) as Node2D
	field.z_index = -8
	for i in ceili(WIDTH / 256.0):
		_slice(field, "sawah_dasar", 128.0 + i * 256.0, 178.0, "Dasar%d" % (i + 1))
	var wind := {}
	for row: Array in [[158.0, 0.82], [167.0, 0.92], [176.0, 1.0]]:
		var n := 0
		var x := -10.0 + float(int(row[0]) % 7) * 3.0
		while x < WIDTH + 40.0:
			var kind: String = ["padi_a", "padi_b", "padi_c"][(n * 5 + int(row[0])) % 3]
			var clump := _slice(field, kind, x, row[0] + float((n * 3) % 3), "Padi%d_%d" % [int(row[0]), n])
			clump.scale = Vector2(row[1], row[1])
			clump.flip_h = (n * 7) % 3 == 0
			# Four phases of the same wind, so a gust rolls through the field instead of every
			# clump nodding together; and a little gold or green on each.
			var phase := (n * 7 + int(row[0])) % 4
			var key := "%s%d" % [kind, phase]
			if not wind.has(key):
				var material := _wind(clump, 12.0, float(_slices[kind][1].size.y), 3.5 + float(phase) * 0.5)
				material.set_shader_parameter("phase", float(phase) * 1.3)
				wind[key] = material
			clump.material = wind[key]
			var gold := float((n * 13 + int(row[0])) % 5) / 4.0
			clump.modulate = Color(0.94 + gold * 0.1, 0.96 + gold * 0.04, 0.86 + (1.0 - gold) * 0.1)
			x += 30.0 + float((n * 11) % 14)
			n += 1


func _trees_and_farms(root: Node) -> void:
	var things := _node(Node2D.new(), "Pemandangan", root) as Node2D
	things.z_index = -7
	for spec: Array in FARM:
		var thing := _slice(things, spec[0], spec[1], spec[2], "%s_%d" % [spec[0], int(spec[1])])
		thing.flip_h = int(spec[1]) % 3 == 0
	var trees := _node(Node2D.new(), "Pohon", root) as Node2D
	trees.z_index = -6
	for i in TREES.size():
		var tree := _slice(trees, TREES[i][0], TREES[i][1], 178.0, "Pohon%d" % (i + 1))
		var sway: Array = SWAY[TREES[i][0]]
		tree.material = _wind(tree, sway[0], sway[1], sway[2])


func _road_surface(root: Node) -> void:
	var body := _solid_ground(root, WIDTH)
	var road := _node(Node2D.new(), "Jalan", root) as Node2D
	road.z_index = -3
	for i in ceili(WIDTH / 256.0):
		_slice(road, "aspal", 128.0 + i * 256.0, ROAD_TOP + 34.0, "Aspal%d" % (i + 1))
	var holes := _node(Node2D.new(), "Lubang", root) as Node2D
	holes.z_index = -2
	for spec: Array in HOLES:
		_slice(holes, spec[0], spec[1], spec[2], "%s_%d" % [spec[0], int(spec[1])])
		if float(spec[1]) in PUDDLES:
			var width: float = _slices[spec[0]][1].size.x - 8.0
			var puddle := _rect(holes, "Genangan%d" % int(spec[1]), Rect2(spec[1] - width / 2.0, spec[2] - 6.0, width, 4.0), "environment/water_reflection")
			puddle.z_index = 1
			var material := puddle.material as ShaderMaterial
			material.set_shader_parameter("sky", Color(0.98, 0.7, 0.52))
			material.set_shader_parameter("sky_share", 0.6)
			material.set_shader_parameter("squeeze", 4.0)
			material.set_shader_parameter("gap", 3.0)
			material.set_shader_parameter("ripple", 0.3)
	var signs := _node(Node2D.new(), "Papan", root) as Node2D
	signs.z_index = -2
	_slice(signs, "papan_awas", 1010.0, 182.0, "Awas")
	_slice(signs, "papan_pasar", 2120.0, 182.0, "Pasar")
	var bank := _node(Node2D.new(), "Tanggul", root) as Node2D
	bank.z_index = -1
	for i in ceili(WIDTH / 128.0):
		var piece := _corner(bank, "tanggul", i * 128.0, BANK_TOP, "Tanggul%d" % (i + 1))
		piece.region_rect = Rect2(_slices["tanggul"][1].position, Vector2(128, 17))
	# Weeds and wild flowers along the lip, bending away from whoever walks by.
	var weeds := _node(Node2D.new(), "Rumput", root) as Node2D
	weeds.z_index = 1
	for i in 72:
		var kind: String = ["alang", "bunga", "alang"][i % 3]
		var weed := _slice(weeds, kind, 20.0 + i * 33.0 + float((i * 37) % 23), BANK_TOP + 6.0 + float(i % 3), "%s%d" % [kind, i])
		weed.flip_h = i % 2 == 0
		weed.material = _grass_interact(weed)
	var pusher := preload("res://scripts/world/grass_pusher.gd").new()
	pusher.name = "GrassPusher"
	root.add_child(pusher)
	body.name = "Ground"


func _river(root: Node) -> void:
	var river := _node(Node2D.new(), "Sungai", root) as Node2D
	river.z_index = -2
	var water := _rect(river, "Air", Rect2(0, WATER_TOP, WIDTH, 240.0 - WATER_TOP), "environment/water_surface")
	var material := water.material as ShaderMaterial
	material.set_shader_parameter("shallow", Color(0.98, 0.62, 0.5))
	material.set_shader_parameter("deep", Color(0.2, 0.22, 0.46))
	material.set_shader_parameter("glint", Color(1.0, 0.93, 0.7))
	material.set_shader_parameter("wave", 1.0)
	material.set_shader_parameter("speed", 0.8)
	material.set_shader_parameter("flow", 1.0)
	material.set_shader_parameter("glints", 0.4)
	var school := _node(Node2D.new(), "Ikan", river) as Node2D
	school.set_script(load("res://scripts/world/fish_school.gd"))
	school.z_index = 6
	school.set("span", Vector2(0.0, WIDTH))
	school.set("band", Vector2(WATER_TOP + 5.0, 234.0))
	school.set("fish_a", _texture("ikan_a"))
	school.set("fish_b", _texture("ikan_b"))
	school.set("foam_texture", _texture("serbuk_c"))
	var mirror := _rect(river, "Pantulan", Rect2(0, WATER_TOP, WIDTH, 240.0 - WATER_TOP), "environment/water_reflection")
	mirror.z_index = 2
	var mirror_material := mirror.material as ShaderMaterial
	mirror_material.set_shader_parameter("puddle", false)
	mirror_material.set_shader_parameter("squeeze", 1.4)
	mirror_material.set_shader_parameter("gap", 2.0)
	mirror_material.set_shader_parameter("strength", 0.5)
	mirror_material.set_shader_parameter("sky", Color(0.98, 0.7, 0.52))
	mirror_material.set_shader_parameter("sky_share", 0.5)
	mirror_material.set_shader_parameter("ripple", 1.4)
	# Boulders the water breaks round.
	var rocks := _node(Node2D.new(), "Batu", root) as Node2D
	rocks.z_index = 3
	for spec: Array in [["batu_l", 250.0, 232.0], ["batu_s", 340.0, 228.0], ["batu_m", 520.0, 232.0], ["batu_s", 610.0, 230.0],
			["batu_l", 860.0, 233.0], ["batu_m", 1010.0, 230.0], ["batu_s", 1240.0, 229.0], ["batu_l", 1500.0, 232.0],
			["batu_m", 1650.0, 231.0], ["batu_s", 1790.0, 228.0], ["batu_m", 1990.0, 232.0], ["batu_l", 2250.0, 233.0]]:
		var rock := _slice(rocks, spec[0], spec[1], spec[2], "%s_%d" % [spec[0], int(spec[1])])
		rock.flip_h = int(spec[1]) % 3 == 0
	# The sun laid on the water, in the sun's own column of the screen.
	var glitter_layer := _parallax(root, "KilauMatahari", Vector2(0, 1))
	glitter_layer.z_index = 2
	var glitter := _rect(glitter_layer, "Kilau", Rect2(SUN.x - 50.0, WATER_TOP, 100, 240.0 - WATER_TOP), "environment/sun_glitter")
	glitter.name = "Kilau"


## Three wires on each span, sagging a little, between the poles.
func _wires(root: Node) -> void:
	var wires := _node(Node2D.new(), "Kabel", root) as Node2D
	wires.z_index = -6
	for i in POLES.size():
		_slice(wires, "tiang_listrik", POLES[i], 178.0, "Tiang%d" % (i + 1))
	for i in POLES.size() - 1:
		for k in 3:
			var line := _node(Line2D.new(), "Span%d_%d" % [i + 1, k], wires) as Line2D
			line.width = 1.0
			line.default_color = Color(0.17, 0.13, 0.2, 0.9)
			var from := Vector2(POLES[i] - 10.0 + k * 8.0, 58.0 + k * 0.0)
			var to := Vector2(POLES[i + 1] - 10.0 + k * 8.0, 58.0)
			var points := PackedVector2Array()
			for s in 21:
				var t := float(s) / 20.0
				points.append(Vector2(lerpf(from.x, to.x, t), from.y + 9.0 * (1.0 - pow(2.0 * t - 1.0, 2.0)) + float(k) * 0.4))
			line.points = points


func _look(row: int) -> SpriteFrames:
	return _person_frames(DESA + "desa_warga.png", row, 3.0)


func _people(root: Node) -> void:
	var people := _node(Node2D.new(), "NPCs", root) as Node2D
	people.z_index = -2
	# Out in the paddy, bent over it; the rice hides their legs.
	for spec: Array in [["PetaniSawah1", 28, 810.0, 172.0, false], ["PetaniSawah2", 22, 1560.0, 173.0, true], ["PetaniSawah3", 28, 2090.0, 172.0, false]]:
		var farmer := _person(people, spec[0], _look(spec[1]), spec[2], "res://scripts/characters/npc.gd")
		farmer.position.y = spec[3]
		farmer.set("kind", "standing")
		farmer.set("face_left", spec[4])
		farmer.set("activity", &"act")
		var clump := _slice(people, "padi_b", spec[2] - 8.0, spec[3] + 6.0, spec[0] + "_depan")
		clump.z_index = 1
		var clump2 := _slice(people, "padi_a", spec[2] + 12.0, spec[3] + 7.0, spec[0] + "_depan2")
		clump2.z_index = 1
	# Someone fishing off the bank.
	var fisher := _person(people, "Pemancing", _look(1), 1190.0, "res://scripts/characters/npc.gd")
	fisher.position.y = BANK_TOP + 9.0
	fisher.z_index = 2
	fisher.set("kind", "sitting")
	fisher.set("face_left", true)
	var walkers := _node(Node2D.new(), "Walkers", root) as Node2D
	walkers.z_index = 1
	var farmer := _person(walkers, "PetaniPulang", _look(22), 900.0, "res://scripts/characters/walker.gd", ["Pak Tani", [
		"Sore, Mas. Arep neng pasar, yo?",
		"Raka: Iya, Pak. Nganter adik.",
		"Alon-alon, Mas. Dalane akeh brodol. Wingi wae motorku meh keblasuk.",
		"Raka: Iya, Pak. Hati-hati juga."],
		["Mangkat sik, Mas. Sepurane kebecekan."]])
	farmer.position.y = 187.0
	farmer.set("pace", 17.0)
	farmer.set("stops", [[900.0, 6.0, "idle", false, "Sore, Mas!"], [1380.0, 9.0, "idle", false, "Wis meh surup..."],
		[1900.0, 7.0, "idle", false], [1380.0, 8.0, "idle", true, "Alon-alon, ya."], [900.0, 10.0, "idle", true]])
	var mother := _person(walkers, "IbuPadi", _look(14), 1700.0, "res://scripts/characters/walker.gd", ["Ibu Tani", [
		"Mas, ojo dolanan neng pinggir kali. Banyune deres, lho.",
		"Raka: Nggih, Bu. Kami cuma lewat."]])
	mother.position.y = 186.0
	mother.set("pace", 14.0)
	mother.set("stops", [[1700.0, 8.0, "idle", false], [1560.0, 6.0, "idle", true, "Sore, Mas."], [1700.0, 12.0, "idle", false]])


func _foreground(root: Node) -> void:
	var front := _parallax(root, "Depan", Vector2(1.25, 1.0))
	front.z_index = 6
	for i in 15:
		var kind: String = ["pakis", "bunga", "pakis", "alang"][i % 4]
		var x := 30.0 + i * 190.0 + float((i * 53) % 61)
		var plant := _slice(front, kind, x, 246.0 + float((i * 7) % 5), "%s%d" % [kind, i])
		plant.flip_h = i % 2 == 0
		plant.scale = Vector2(1.2, 1.2) if kind == "pakis" else Vector2.ONE
		plant.modulate = Color(0.5, 0.54, 0.62)
		plant.material = _wind(plant, 8.0, float(_slices[kind][1].size.y), 3.5)


## The sun's rays over the whole picture, and what the low sun does to the air.
func _light(root: Node) -> void:
	var rays := _node(CanvasLayer.new(), "Sinar", root) as CanvasLayer
	rays.layer = 2
	var beams := _rect(rays, "Berkas", Rect2(0, 0, 426, 240), "lighting/sun_rays")
	var material := beams.material as ShaderMaterial
	material.set_shader_parameter("origin", SUN)
	material.set_shader_parameter("strength", 0.42)
	material.set_shader_parameter("tint", Color(1.0, 0.8, 0.48))
	material.set_shader_parameter("reach", 380.0)
	material.set_shader_parameter("shafts", 0.5)
	# Light coming down through the crowns of the trees at either end, with dust turning in it.
	var canopy := _node(Node2D.new(), "SinarPohon", root) as Node2D
	canopy.z_index = 3
	for spec: Array in [[14.0, 46.0, 24.0], [58.0, 52.0, 18.0], [2250.0, 50.0, 22.0], [2306.0, 56.0, 18.0]]:
		var beam := _rect(canopy, "Berkas%d" % int(spec[0]), Rect2(spec[0], spec[1], 150, 150), "lighting/sunbeam")
		var beam_material := beam.material as ShaderMaterial
		beam_material.set_shader_parameter("mouth", float(spec[2]))
		beam_material.set_shader_parameter("slant", 0.5)
		beam_material.set_shader_parameter("strength", 0.8)
	# Mist that hangs in the light itself, over the whole screen and below the rays: it glows
	# where the sun stands behind it.
	var haze := _node(CanvasLayer.new(), "KabutSinar", root) as CanvasLayer
	haze.layer = 1
	var veil := _fog(haze, "Kabut", Rect2(0, 70, 426, 130), 0.55, 0.5, 0.55, 3.0, Color(1.0, 0.72, 0.62, 0.5))
	var veil_material := veil.material as ShaderMaterial
	veil_material.set_shader_parameter("billow", 70.0)
	veil_material.set_shader_parameter("sun_uv", Vector2(SUN.x / 426.0, (SUN.y - 70.0) / 130.0))
	veil_material.set_shader_parameter("sun_reach", 0.36)
	veil_material.set_shader_parameter("sun_glow", 0.5)
	veil_material.set_shader_parameter("warmth", 0.35)
	# A low drift of mist over the paddies and another over the water, in front of everyone.
	var mist := _node(Node2D.new(), "KabutDepan", root) as Node2D
	mist.z_index = 4
	_fog(mist, "Sawah", Rect2(0, 128, WIDTH, 64), 0.7, 0.32, 0.55, 6.0, Color(1.0, 0.8, 0.7, 0.5))
	_fog(mist, "Sungai", Rect2(0, 204, WIDTH, 36), 0.65, 0.42, 0.6, -4.0, Color(1.0, 0.78, 0.72, 0.5))


func _effects(root: Node) -> void:
	var effects := _node(Node2D.new(), "Effects", root) as Node2D
	_dust(effects)
	# Petals and pollen off the ripe rice, in two sizes.
	for spec: Array in [["Serbuk1", "serbuk_a", 0.0, 1.0], ["Serbuk2", "serbuk_b", 40.0, 1.2], ["Serbuk3", "serbuk_b", -20.0, 0.8]]:
		var petals := _node(CPUParticles2D.new(), spec[0], effects) as CPUParticles2D
		petals.set_script(load("res://scripts/world/petal_drift.gd"))
		petals.texture = _texture(spec[1])
		petals.set("wind", spec[3])
		petals.set("centre", Vector2(0.0, 30.0 + spec[2] * 0.5))
		petals.z_index = 5
	var wind := _node(Node2D.new(), "Wind", root) as Node2D
	wind.z_index = 4
	wind.set_script(load("res://scripts/world/wind_gusts.gd"))
	var events := _node(Node2D.new(), "Events", root) as Node2D
	events.set_script(load("res://scripts/world/area_events.gd"))
	events.set("events", [&"birds", &"gust"] as Array[StringName])
	events.set("first_wait", 6.0)
	events.set("wait", Vector2(14.0, 26.0))


func _walk(root: Node) -> void:
	var chatter := _node(Node2D.new(), "Chatter", root) as Node2D
	chatter.set_script(load("res://scripts/world/chatter.gd"))
	chatter.z_index = 6
	var talk := _node(Node.new(), "Dialogue", root)
	talk.set_script(load("res://scripts/dialogue/dialogue_player.gd"))
	var walk := _node(Node2D.new(), "Walk", root) as Node2D
	walk.set_script(load("res://scripts/cinematic/market_walk.gd"))
	var sister := _person(walk, "Adik", load("res://resources/characters/anak_adikrumah_frames.tres"), 60.0, "res://scripts/characters/actor.gd")
	sister.z_index = 1
	_steps(sister)


func _sound(root: Node) -> void:
	var sound := _node(Node.new(), "Sound", root)
	sound.set_script(load("res://scripts/world/place_audio.gd"))
	sound.set("music", load(SOUND + "music.wav"))
	sound.set("music_volume", -23.0)
	sound.set("day_music", load(SOUND + "music_pagi.wav"))
	sound.set("ambience", load(SOUND + "night.wav"))
	sound.set("ambience_volume", -16.0)
	sound.set("day_ambience", load(SOUND + "morning.wav"))
