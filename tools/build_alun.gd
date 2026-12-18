extends "res://tools/area_builder.gd"
## Builds Aloen Aloen Arunika: the square of a small Central Javanese town on a Sunday morning, a
## wide green lawn with the open-book monument and its lettered base, paving, benches and lamps,
## a pavilion, kiosks, a car park, a carnival stage at one side and, past the end of the paving,
## a road that has just been poured. The stage, its crowd and the road-works event stay dormant
## until scripts/cinematic/alun_story.gd wakes them. Written for the story in docs/ALUN_ALUN.md.
##   godot --headless --path . --script res://tools/build_alun.gd -- [--force]
## Art: assets/environments/alun_alun (Aseprite), the road's sky and hills, the shared trees.

const DIR := "res://scenes/areas/alun_alun/"
const ART := "res://assets/environments/alun_alun/exports/"
const PASAR := "res://assets/environments/pasar/exports/"
const JALAN := "res://assets/environments/jalan/exports/"
const SHARED := "res://assets/environments/shared/exports/"
const SOUND := "res://assets/audio/desa_pendek/"
const VILLAGE := "res://scenes/areas/desa_pendek/desa_pendek.tscn"
const WIDTH := 2400
const SUN := Vector2(120, 92)
const PAVING_TOP := 172.0
const LAWN_FOOT := 184.0
## Where the stage stands, and where the road works begin.
const STAGE_X := 1580.0
const ROAD_X := 1860.0
const WET_FROM := 1990.0
const WET_TO := 2118.0
## The lane the car drives in: the far side of the road, behind everyone on the pavement.
const CAR_LANE := 199.0
## What the dialogue box holds: three lines of about forty characters.
const BOX_CHARS := 112

## Buildings drawn outside the Lua-painted sheet, kept under assets/generated/: the mosque,
## the pavilion and the shophouses that ring a Central Javanese square.
const TOWN := "res://assets/generated/"
## [art, centre x, foot y]. The foot sits a little below the lawn's back edge so the grass
## hides the foundations and only the walls and roofs rise into the skyline.
const BUILDINGS := [
	["alun_ruko", 130.0, 176.0],
	["alun_pasar", 400.0, 176.0],
	["alun_masjid", 700.0, 176.0],
	["alun_ruko_b", 990.0, 176.0],
	["alun_pendopo", 1260.0, 176.0],
	["alun_kantor", 1560.0, 176.0],
	["alun_ruko", 1990.0, 172.0],
	["alun_ruko_b", 2260.0, 172.0],
]

## Look-at points: [node name, x, prompt, lines]
const EXAMINE := [
	["Parkir", 150.0, "Lihat area parkir", ["Area parkir di sisi alun-alun. Sepeda dan motor berjajar rapi, dan di hari Minggu begini lebih banyak sepeda daripada motor."]],
	["KiosBakso", 440.0, "Lihat kios bakso", ["Kios bakso. Uap tipis naik dari panci, dan bau kaldunya sampai ke jalan. Masih terlalu pagi, tapi sudah ada yang antre."]],
	["KiosEsTeh", 540.0, "Lihat kios es teh", ["Kios es teh. Gelas-gelas plastik ditumpuk rapi di samping termos besar. Es batunya belum dipecah."]],
	["Gazebo", 700.0, "Lihat gazebo", ["Gazebo kayu beratap genteng bertingkat. Lantainya agak tinggi, bangkunya sudah dipakai orang untuk selonjor selepas lari."]],
	["BangkuTaman", 820.0, "Lihat bangku", ["Bangku taman dari besi dan kayu. Di sandarannya ada bekas goresan nama-nama yang sudah samar."]],
	["Tugu", 1010.0, "Lihat tugu", [
		"Tugu kitab terbuka. Batu putih, dua sayap melengkung menopang kitab di puncaknya.",
		"Orang-orang berhenti sebentar di bawahnya sebelum lanjut jalan. Tidak ada yang berisik di dekat sini.",
		"Raka: Jadi penanda kota, ya. Dari jauh juga kelihatan."]],
	["Tulisan", 1010.0, "Baca tulisan", ["ALOEN ALOEN ARUNIKA. Huruf emas di dinding batu, ejaan lama yang sengaja dipertahankan."]],
	["Papan", 1180.0, "Baca papan", ["TAMAN ALOEN ALOEN ARUNIKA. Papan informasi taman: jam buka, larangan menginjak rumput, dan imbauan membuang sampah pada tempatnya."]],
	["Bendera", 1280.0, "Lihat tiang bendera", ["Tiang bendera di tepi lapangan. Merah putihnya berkibar pelan, ujungnya sudah agak lusuh kena matahari."]],
	["Panggung", 1580.0, "Lihat panggung", ["Panggung besar dengan rangka besi dan tirai merah. Spanduk hitam berjajar di sisinya. Katanya hari ini ada pertunjukan pagi."]],
	["Speaker", 1450.0, "Lihat pengeras suara", ["Tumpukan pengeras suara setinggi orang dewasa. Kabelnya melintang rapi di tanah."]],
	["PapanDicor", 2085.0, "Baca papan", ["JALAN BARU DICOR. HATI-HATI. Papan kuning dengan garis hitam. Ujung jalannya sedang dicor, beton di bawahnya masih basah."]],
	["Beton", 2054.0, "Lihat beton", ["Betonnya masih basah, licin dan mengilap. Siapa pun yang menginjaknya sekarang akan meninggalkan bekas selamanya."]],
	["AlatCor", 2290.0, "Lihat peralatan", ["Alat perata beton dan gerobak sisa adukan. Barang kerja yang baru dipakai, masih basah semua."]],
]

## Those who are only there: [name, sheet, row, x, y, kind, face left, activity].
const AMBIENT := [
	["Warga1", "pasar", 4, 110.0, 191.0, "standing", false, &""],
	["Warga2", "alun", 13, 164.0, 191.0, "standing", true, &"act"],
	["Warga3", "pasar", 7, 300.0, 191.0, "standing", false, &""],
	["Warga4", "pasar", 8, 392.0, 191.0, "standing", false, &""],
	["Warga5", "alun", 10, 500.0, 191.0, "standing", true, &"act"],
	["Warga6", "pasar", 9, 586.0, 191.0, "standing", false, &""],
	["Warga7", "alun", 17, 962.0, 191.0, "standing", true, &"act"],
	["Warga8", "pasar", 17, 1048.0, 191.0, "standing", false, &""],
	["Warga9", "alun", 9, 1086.0, 191.0, "standing", true, &"act"],
	["Warga10", "pasar", 0, 1330.0, 191.0, "standing", false, &""],
	["Warga11", "pasar", 1, 1372.0, 191.0, "standing", false, &""],
	["Warga12", "pasar", 2, 1770.0, 191.0, "standing", false, &""],
	["Warga13", "alun", 9, 1730.0, 191.0, "standing", false, &"act"],
]

## Rubbish lying about: [slice, x].
const LITTER := [["sampah_botol", 205.0], ["sampah_plastik", 360.0], ["sampah_botol", 470.0], ["sampah_plastik", 545.0], ["sampah_botol", 676.0],
	["sampah_plastik", 790.0], ["sampah_botol", 935.0], ["sampah_plastik", 1075.0], ["sampah_botol", 1210.0], ["sampah_plastik", 1300.0],
	["sampah_botol", 1460.0], ["sampah_plastik", 1650.0], ["sampah_botol", 1745.0], ["sampah_plastik", 1930.0]]

## NPC talk: [node, row sheet, row, x, y, kind, face left, activity, [name, lines, again lines], strange phase, [strange lines]]
## A person whose strange lines begin at a phase says them from then on, in place of the others.
const PEOPLE := [
	["PenjualBakso", "alun", 16, 424.0, 187.0, "vendor", true, &"act",
		["Penjual Bakso", ["Bakso, Mas? Kuahnya baru mendidih.", "Raka: Sepagi ini sudah buka, Pak?", "Hari Minggu orang banyak keluar rumah. Rezeki datang pagi-pagi, Mas."], ["Silakan, Mas. Mau pakai mi atau bihun?"]],
		2, ["Orang sekarang terlalu banyak mikir, Mas.", "Raka: Maksud Bapak?", "Ya itu. Capek sendiri. Beli saja, makan, selesai."]],
	["PenjualEs", "pasar", 3, 530.0, 187.0, "vendor", true, &"act",
		["Penjual Es Teh", ["Es teh, Dik? Manisnya bisa diatur.", "Raka: Kurang manis, Bu.", "Siap. Es batunya masih keras, jadi dingin sekali."], ["Es tehnya segar, lho, Dik."]],
		3, ["Mau manis atau tidak, sama saja. Hidup begini-begini juga.", "Raka: Lho, Bu...", "Sudah, Dik. Mau beli atau tidak?"]],
	["MahasiswaGazebo", "alun", 8, 690.0, 191.0, "standing", false, &"act",
		["Mahasiswa", ["Lagi nunggu temen buat lari pagi. Kamu juga CFD?", "Raka: Iya, nemenin temen. Kuliah di mana?", "Universitas Arunika, semester lima. Hari ini bebas tugas, jadi santai."], ["Santai dulu sebelum balik ke tugas."]],
		1, ["Buat apa kuliah tinggi-tinggi? Ujung-ujungnya juga begitu.", "Raka: Lho, tadi katanya semester lima?", "Iya, tapi buat apa? Mungkin cuma buang-buang waktu."]],
	["PengunjungBangku", "alun", 17, 826.0, 193.0, "sitting", false, &"act",
		["Pengunjung", ["Alun-alun pagi hari paling enak, ya, Dik. Belum banyak orang.", "Raka: Betul, Bu. Udaranya adem.", "Dari dulu saya suka duduk di sini. Pohonnya rindang, anginnya enak."], ["Duduk dulu kalau capek."]],
		1, ["Ambisi itu cuma bikin capek.", "Raka: Maksud Ibu?", "Dulu saya kejar ini itu. Sekarang duduk saja, lebih tenang."]],
	["PemudaMotor", "alun", 14, 900.0, 191.0, "standing", true, &"act",
		["Pemuda", ["CFD tiap Minggu, Mas. Tapi baru kali ini ada panggung segala.", "Raka: Katanya ada pertunjukan.", "Iya, rombongan dari luar kota. Mudah-mudahan bagus."], ["Mudah-mudahan nggak telat mulainya."]],
		2, ["Ngapain peduli sama orang lain? Urus diri sendiri saja.", "Raka: Tadi kan Mas yang ngajak ngobrol...", "Ya sudah, itu tadi. Sekarang beda."]],
	["PembeliBakso", "alun", 15, 462.0, 191.0, "standing", true, &"act", [], 0, []],
	["PengunjungTugu1", "pasar", 12, 1205.0, 191.0, "standing", true, &"act", [], 0, []],
	["PengunjungTugu2", "pasar", 11, 1234.0, 191.0, "standing", true, &"", [], 0, []],
	["FotograferTugu", "alun", 10, 1165.0, 191.0, "standing", false, &"act",
		["Pemuda Berfoto", ["Sebentar, Mas, jangan lewat dulu. Lagi cari sudut yang bagus.", "Raka: Maaf, silakan.", "Tugunya kena cahaya pas. Bagus buat feed."], ["Hasilnya lumayan, nih."]],
		1, ["Foto buat apa, sih? Nanti juga hilang.", "Raka: Tadi semangat banget.", "Ya... sekarang males aja, Mas."]],
	["IbuAnak", "pasar", 11, 1262.0, 191.0, "standing", true, &"act", [], 0, []],
]

func _init() -> void:
	scenes = DIR
	exports = ART
	if ResourceLoader.exists(DIR + "aloen_aloen_arunika.tscn") and not "--force" in OS.get_cmdline_user_args():
		print("The square already exists; pass --force to rebuild it.")
		quit(1)
		return
	DirAccess.make_dir_recursive_absolute(DIR)
	_load_slices("alun")
	exports = PASAR
	_load_slices("pasar")
	exports = SHARED
	_load_slices("tanaman")
	_load_slices("properti")
	_load_slices("pohon")
	exports = JALAN
	_load_slices("jalan_latar")
	_load_slices("jalan")
	exports = ART
	var ok := _save(_square(), "aloen_aloen_arunika")
	print("ALUN=", "OK" if ok else "FAILED")
	quit(0 if ok else 1)


func _fit(lines: Array) -> Array:
	var out: Array = []
	for line: String in lines:
		var prefix := "Raka: " if line.begins_with("Raka: ") else ""
		var text := line.trim_prefix(prefix)
		if text.length() <= BOX_CHARS:
			out.append(line)
			continue
		var current := ""
		for word in text.split(" "):
			var next: String = word if current == "" else current + " " + word
			if next.length() > BOX_CHARS:
				out.append(prefix + current)
				current = word
			else:
				current = next
		out.append(prefix + current)
	return out


func _square() -> Node:
	var root := _node(Area.new(), "AloenAloenArunika") as Area
	root.bounds = Rect2(0, 0, WIDTH, 240)
	root.profile = load("res://resources/areas/alun_alun.tres")
	root.mission = PackedStringArray(["Aloen Aloen Arunika", "Fillya menunggu di alun-alun."])
	_background(root)
	_buildings(root)
	_lawn(root)
	_trees(root)
	_ground(root)
	_monument(root)
	_furniture(root)
	_stage(root)
	_roadworks(root)
	_people(root)
	var points := _node(Node2D.new(), "Interactables", root)
	for spec: Array in EXAMINE:
		var shown := _fit(spec[3])
		var point := _interactable(points, spec[0], spec[2], shown[0])
		point.position = Vector2(spec[1], FLOOR)
		point.extra_lines = PackedStringArray(shown.slice(1))
	_door(points, "KeDesa", 24.0, "Pulang ke desa", VILLAGE, &"FromSquare")
	_foreground(root)
	_lights(root)
	_litter(root)
	_pigeons(root)
	_effects(root)
	_story(root)
	var shadows := _node(Node2D.new(), "Shadows", root)
	shadows.set_script(load("res://scripts/world/cast_shadows.gd"))
	shadows.set("minimum_strength", 0.7)
	shadows.set("stand_slack", 10.0)
	shadows.set("parts", PackedStringArray(["Pohon", "Monumen", "Bendera", "Perabot", "Bangku", "Pagar", "Tiang", "Pemeran", "Kerumunan", "Pekerja", "Pekerjaan", "Pengunjung", "Merpati"]))
	_sound(root)
	_spawns(root, {"Start": 74.0, "FromVillage": 74.0})
	return root


func _background(root: Node) -> void:
	var back := _node(Node2D.new(), "Background", root) as Node2D
	back.z_index = -12
	var sky := _parallax(back, "Sky", Vector2(0, 0))
	_corner(sky, "langit", 0, 0, "Art")
	var glow := _glow(sky, "SunGlow", SUN, 120, Color(1.0, 0.8, 0.5, 0.16))
	glow.z_index = 1
	var range_far := _parallax(back, "GunungJauh", Vector2(0.06, 0.0))
	_corner(range_far, "gunung_jauh", -30, 54, "Art")
	range_far.modulate = Color(1.0, 0.92, 0.95)
	var mountain := _parallax(back, "Gunung", Vector2(0.12, 0.0))
	_corner(mountain, "gunung", -60, 24, "Art")
	var far := _parallax(back, "BukitJauh", Vector2(0.22, 0.0))
	_corner(far, "bukit_jauh", 0, 80, "Art")
	var wheel := _parallax(back, "Bianglala", Vector2(0.5, 0.0))
	var wheel_art := _slice(wheel, "bianglala", 1100.0 * 0.5 + 40.0, 168.0, "Bianglala")
	wheel_art.modulate = Color(0.78, 0.7, 0.86, 0.9)
	var mist_far := _parallax(back, "KabutJauh", Vector2(0.3, 0.0))
	_fog(mist_far, "Mist", Rect2(-20, 92, 1100, 60), 0.62, 0.34, 0.8, 3.0, Color(1.0, 0.76, 0.72, 0.8))
	var near := _parallax(back, "BukitDekat", Vector2(0.42, 0.0))
	_corner(near, "bukit_dekat", 0, 108, "Art")
	var grove := _parallax(back, "Hutan", Vector2(0.8, 0.0))
	var kinds := ["ketapang", "tabebuya", "tanjung", "mahoni", "ketapang", "tabebuya", "trembesi", "tanjung", "pucuk_merah", "tabebuya"]
	var gx := 10.0
	var m := 0
	while gx < WIDTH * 0.8 + 420.0:
		var tk: String = kinds[m % kinds.size()]
		var tw: float = _slices[tk][1].size.x
		var crown := _slice(grove, tk, gx + tw / 2.0, 168.0 + float((m * 5) % 9), "Pohon%d" % (m + 1))
		crown.modulate = Color(0.9, 0.84, 0.9)
		crown.material = _wind(crown, 40.0, _slices[tk][1].size.y, 3.0)
		gx += tw * 0.7 + 10.0 + float((m * 17) % 24)
		m += 1


## The town that rings the square: the mosque, the pavilion and rows of shophouses, standing
## behind the lawn and across the road at the far end.
func _buildings(root: Node) -> void:
	var town := _node(Node2D.new(), "Bangunan", root) as Node2D
	town.z_index = -11
	for spec: Array in BUILDINGS:
		_art(town, "%s_%d" % [spec[0], int(spec[1])], spec[0], spec[1], spec[2])


## A building drawn outside the sheet, standing with the middle of its foot at (x, bottom).
func _art(parent: Node, node_name: String, file: String, x: float, bottom: float) -> Sprite2D:
	var art := _node(Sprite2D.new(), node_name, parent) as Sprite2D
	art.texture = load(TOWN + file + ".png") as Texture2D
	art.centered = false
	art.offset = Vector2(-art.texture.get_width() / 2.0, -art.texture.get_height())
	art.position = Vector2(x, bottom)
	return art


## The lawn across the middle of the square, with a low fence in front of it.
func _lawn(root: Node) -> void:
	var lawn := _node(Node2D.new(), "Lapangan", root) as Node2D
	lawn.z_index = -10
	for i in ceili(ROAD_X / 128.0):
		_corner(lawn, "rumput_lapangan", i * 128.0, LAWN_FOOT - 44.0, "Rumput%d" % (i + 1))
	var fence := _node(Node2D.new(), "Pagar", root) as Node2D
	fence.z_index = -8
	var x := 0.0
	var i := 0
	while x < ROAD_X:
		if not (x > 930.0 and x < 1090.0):
			_corner(fence, "pagar_besi", x, LAWN_FOOT - 4.0, "Pagar%d" % i)
		x += 64.0
		i += 1
	var posts := _node(Node2D.new(), "Tiang", root) as Node2D
	posts.z_index = -8
	for px in [930.0, 1090.0]:
		_slice(posts, "tiang_pembatas", px, LAWN_FOOT + 6.0, "Tiang%d" % int(px))


func _trees(root: Node) -> void:
	var trees := _node(Node2D.new(), "Pohon", root) as Node2D
	trees.z_index = -7
	var sway := {"trembesi": [70.0, 188.0, 6.0], "mahoni": [60.0, 190.0, 5.0]}
	for spec: Array in [["trembesi", 250.0], ["mahoni", 610.0], ["trembesi", 860.0], ["mahoni", 1180.0], ["trembesi", 1350.0], ["mahoni", 1790.0]]:
		var tree := _slice(trees, spec[0], spec[1], LAWN_FOOT + 2.0, "%s_%d" % [spec[0], int(spec[1])])
		var swaying: Array = sway[spec[0]]
		tree.material = _wind(tree, swaying[0], swaying[1], swaying[2])
	var flowers := _node(Node2D.new(), "Bunga", root) as Node2D
	flowers.z_index = -6
	var kinds := ["hamparan_bunga", "pagar_bunga", "semak_a", "pot_kotak", "hamparan_bunga", "rumput_hias", "semak_b", "pagar_bunga"]
	var n := 0
	var x := 90.0
	while x < ROAD_X:
		var kind: String = kinds[n % kinds.size()]
		var item := _slice(flowers, kind, x, 187.0 + float(n % 2), "%s_%d" % [kind, n])
		if kind.begins_with("semak") or kind.begins_with("rumput"):
			item.material = _wind(item, 6.0, float(_slices[kind][1].size.y), 1.6)
		item.flip_h = n % 3 == 0
		x += 70.0 + float((n * 23) % 40)
		n += 1


func _ground(root: Node) -> void:
	var body := _solid_ground(root, WIDTH)
	body.name = "Ground"
	var floor_node := _node(Node2D.new(), "Lantai", root) as Node2D
	floor_node.z_index = -9
	for i in ceili(ROAD_X / 256.0):
		_slice(floor_node, "paving", 128.0 + i * 256.0, PAVING_TOP + 34.0, "Paving%d" % (i + 1))
	var road := _node(Node2D.new(), "Jalan", root) as Node2D
	road.z_index = -9
	var x := ROAD_X
	var i := 0
	while x < WIDTH:
		_slice(road, "aspal", x + 128.0, PAVING_TOP + 34.0, "Aspal%d" % i)
		x += 256.0
		i += 1
	var wet := _node(Node2D.new(), "BetonBasah", root) as Node2D
	wet.z_index = -9
	_slice(wet, "beton_basah", (WET_FROM + WET_TO) / 2.0, PAVING_TOP + 34.0, "Beton")
	# The marks of the car's tyres, one narrow strip each, switched on as it passes.
	var marks := _node(Node2D.new(), "BekasBan", root) as Node2D
	marks.z_index = -8
	var m := 0
	var mx := WET_FROM
	while mx < WET_TO:
		var strip := _corner(marks, "bekas_ban", mx, PAVING_TOP, "Bekas%d" % m)
		strip.region_rect = Rect2(_slices["bekas_ban"][1].position + Vector2(float(m % 10) * 10.0, 0), Vector2(10, 34))
		strip.visible = false
		mx += 10.0
		m += 1


func _monument(root: Node) -> void:
	var tugu := _node(Node2D.new(), "Monumen", root) as Node2D
	tugu.z_index = -6
	_slice(tugu, "tugu_kitab", 1010.0, LAWN_FOOT + 2.0, "Tugu")
	_slice(tugu, "tulisan_alun", 1010.0, LAWN_FOOT + 10.0, "Tulisan").z_index = 1
	for x in [940.0, 1080.0]:
		_slice(tugu, "tugu_hias", x, LAWN_FOOT + 8.0, "TuguHias%d" % int(x))
	var flag := _node(Node2D.new(), "Bendera", root) as Node2D
	flag.z_index = -5
	_slice(flag, "tiang_bendera_alun", 1280.0, LAWN_FOOT + 4.0, "Tiang")
	_slice(flag, "tiang_bendera_alun", 1380.0, LAWN_FOOT + 4.0, "Tiang2")


## The pavilion, kiosks, benches, lamps, the car park and the stop.
func _furniture(root: Node) -> void:
	var props := _node(Node2D.new(), "Perabot", root) as Node2D
	props.z_index = -4
	_art(props, "Gazebo", "alun_gazebo", 700.0, LAWN_FOOT + 6.0)
	_art(props, "KiosBakso", "alun_kios_bakso", 440.0, FLOOR - 2.0)
	_art(props, "KiosEsTeh", "alun_kios_es", 540.0, FLOOR - 2.0)
	_slice(props, "papan_taman", 1180.0, FLOOR - 2.0, "PapanTaman")
	_slice(props, "pot_tinggi", 905.0, FLOOR - 1.0, "PotTinggi1")
	_slice(props, "pot_tinggi", 1115.0, FLOOR - 1.0, "PotTinggi2")
	_slice(props, "papan_taman", 340.0, FLOOR - 2.0, "PapanParkir")
	_slice(props, "tenda_festival", 1440.0, LAWN_FOOT + 8.0, "Tenda")
	_slice(props, "parkir_sepeda", 120.0, FLOOR - 1.0, "ParkirSepeda")
	_slice(props, "rambu_parkir", 70.0, FLOOR - 1.0, "RambuParkir")
	for spec: Array in [["motor_merah", 190.0], ["motor_putih", 216.0], ["motor_hijau", 242.0]]:
		_slice(props, spec[0], spec[1], FLOOR + 2.0, spec[0])
	for x in [250.0, 590.0, 780.0, 1140.0, 1310.0, 1700.0]:
		_slice(props, "lampu", x, FLOOR - 1.0, "Lampu%d" % int(x))
	# Beside the new road: cones along the pavement, a motorbike and a sack of cement.
	for x in [1796.0, 1822.0, 1846.0]:
		_slice(props, "kerucut", x, FLOOR + 3.0, "KerucutJalur%d" % int(x))
	_slice(props, "motor_hijau", 1700.0, FLOOR + 2.0, "MotorTepi")
	_slice(props, "tong_pilah", 1895.0, FLOOR - 1.0, "TongJalan")
	var seats := _node(Node2D.new(), "Bangku", root) as Node2D
	seats.z_index = -3
	for x in [820.0, 880.0, 1140.0, 1230.0]:
		_slice(seats, "bangku_taman", x, FLOOR - 1.0, "Bangku%d" % int(x))
	for x in [610.0, 770.0, 1250.0, 1660.0]:
		_slice(seats, "tong_pilah", x, FLOOR - 1.0, "Tong%d" % int(x))


## The carnival stage: dark until the story lights it, with speakers, banners, spotlights and the fog.
func _stage(root: Node) -> void:
	var stage := _node(Node2D.new(), "Karnaval", root) as Node2D
	stage.z_index = -5
	_slice(stage, "panggung", STAGE_X, LAWN_FOOT + 2.0, "Panggung")
	var lit := _slice(stage, "panggung_lampu", STAGE_X, LAWN_FOOT + 2.0, "PanggungHidup")
	lit.material = _additive()
	lit.modulate.a = 0.0
	lit.z_index = 1
	for spec: Array in [["speaker", STAGE_X - 138.0], ["speaker", STAGE_X + 138.0]]:
		_slice(stage, spec[0], spec[1], LAWN_FOOT + 6.0, "%s_%d" % [spec[0], int(spec[1])]).z_index = 1
	for x in [STAGE_X - 172.0, STAGE_X + 172.0, STAGE_X - 220.0, STAGE_X + 220.0, 1300.0, 1790.0]:
		_slice(stage, "banner_gelap", x, LAWN_FOOT + 6.0, "Banner%d" % int(x))
	# Lights on the stage: a few additive glows and beams, hidden until the show.
	var beams := _node(Node2D.new(), "Cahaya", stage) as Node2D
	beams.z_index = 2
	beams.modulate.a = 0.0
	var colours := [Color(1.0, 0.2, 0.36, 0.5), Color(0.62, 0.32, 1.0, 0.5), Color(1.0, 0.2, 0.36, 0.5), Color(0.62, 0.32, 1.0, 0.5)]
	for i in 4:
		var at := Vector2(STAGE_X - 90.0 + i * 60.0, 120.0)
		_glow(beams, "Lampu%d" % i, at, 46, colours[i]).set_script(null)
		var beam := _node(Polygon2D.new(), "Berkas%d" % i, beams) as Polygon2D
		beam.polygon = PackedVector2Array([at + Vector2(-3, 0), at + Vector2(3, 0), at + Vector2(-30 + i * 20, 62), at + Vector2(-54 + i * 20, 62)])
		beam.color = Color(colours[i], 0.18)
		beam.material = _additive()
	var fog := _node(Node2D.new(), "KabutPanggung", stage) as Node2D
	fog.z_index = 3
	fog.modulate.a = 0.0
	_fog(fog, "Kabut", Rect2(STAGE_X - 150.0, 150.0, 300, 48), 0.6, 0.45, 0.9, 5.0, Color(0.9, 0.5, 0.72, 0.8))


## The road past the end of the paving: signs, cones, barriers, the crew and their tools.
func _roadworks(root: Node) -> void:
	var works := _node(Node2D.new(), "Pekerjaan", root) as Node2D
	works.z_index = -3
	_slice(works, "papan_dicor", 2085.0, FLOOR - 1.0, "PapanDicor")
	_slice(works, "barikade", 1960.0, FLOOR - 1.0, "Barikade1")
	var gate := _slice(works, "barikade", 2136.0, FLOOR - 1.0, "Barikade2")
	gate.flip_h = true
	for x in [1944.0, 2152.0, 2170.0]:
		_slice(works, "kerucut", x, FLOOR + 1.0, "Kerucut%d" % int(x))
	_slice(works, "gerobak_cor", 2220.0, FLOOR - 1.0, "GerobakCor")
	_slice(works, "alat_perata", 2300.0, FLOOR - 1.0, "AlatPerata")
	# The car waits out of sight to the right; the story drives it in.
	var car := _node(Node2D.new(), "MobilDinas", root) as Node2D
	car.z_index = -3
	car.position = Vector2(2340.0, CAR_LANE)
	car.visible = false
	var body := _slice(car, "mobil_dinas", 0.0, 0.0, "Badan")
	body.scale = Vector2(-1.25, 1.25)
	_lamp(car, "Lampu", Vector2(-76, -18), 52.0, 0.5)
	_shadow(car)


func _look(row: int, sheet: String = "alun", speed: float = 3.0) -> SpriteFrames:
	return _person_frames((ART if sheet == "alun" else PASAR) + ("alun_warga.png" if sheet == "alun" else "pasar_warga.png"), row, speed)


func _people(root: Node) -> void:
	var people := _node(Node2D.new(), "NPCs", root) as Node2D
	people.z_index = -2
	for spec: Array in PEOPLE:
		var talk: Array = spec[8]
		if not talk.is_empty():
			talk = [talk[0], _fit(talk[1]), talk[2]]
		var person := _person(people, spec[0], _look(spec[2], spec[1]), spec[3], "res://scripts/characters/npc.gd", talk)
		person.position.y = spec[4]
		person.set("kind", spec[5])
		person.set("face_left", spec[6])
		person.set("activity", spec[7])
		if int(spec[9]) > 0:
			person.set_meta("strange_phase", spec[9])
			person.set_meta("strange_lines", PackedStringArray(_fit(spec[10])))
	# The ones the micro-events use: dormant in the crowd of the plaza until needed.
	var actors := _node(Node2D.new(), "Pemeran", root) as Node2D
	actors.z_index = -2
	for spec: Array in [["PengunjungA", "alun", 12, 630.0, false], ["PengunjungB", "alun", 14, 652.0, true], ["PemudaSampah", "alun", 8, 740.0, false],
			["PemudaMotor2", "alun", 14, 860.0, true], ["IbuBelanja", "alun", 17, 1106.0, false], ["BapakLewat", "alun", 12, 1134.0, true]]:
		var person := _person(actors, spec[0], _look(spec[2], spec[1]), spec[3], "res://scripts/characters/actor.gd")
		person.position.y = 191.0
		person.set("face_left", spec[4])
		_steps(person)
	# Those who watch the show: nobody, until it begins.
	var crowd := _node(Node2D.new(), "Kerumunan", root) as Node2D
	crowd.z_index = -1
	crowd.visible = false
	var rows := [[8, "alun"], [9, "alun"], [10, "alun"], [11, "alun"], [12, "alun"], [13, "alun"], [14, "alun"], [15, "alun"], [17, "alun"],
			[5, "pasar"], [6, "pasar"], [10, "pasar"], [11, "pasar"], [12, "pasar"], [17, "pasar"], [13, "pasar"]]
	var acts := [&"clap", &"act", &"clap", &"clap", &"act", &"clap", &"act", &"clap"]
	for i in rows.size():
		# Two staggered ranks, each person a full body-width from the next: nobody stands inside another.
		var x := STAGE_X - 170.0 + float(i / 2) * 44.0 + float(i % 2) * 22.0
		var y := 191.0 + float(i % 2) * 6.0
		var kind: String = rows[i][1]
		var row: int = rows[i][0]
		var person := _person(crowd, "Penonton%d" % (i + 1), _look(row, kind, 2.6), x, "res://scripts/characters/actor.gd")
		person.position.y = y
		person.set("kind", "standing")
		person.set("face_left", x > STAGE_X)
		person.set("activity", &"act" if (kind == "alun" and row in [8, 9, 10, 11, 12, 13]) else &"")
	# The performers on the stage.
	var cast := _node(Node2D.new(), "Penampil", root) as Node2D
	cast.z_index = -4
	cast.visible = false
	for i in 4:
		var performer := _person(cast, "Penampil%d" % (i + 1), _look(i, "alun", 3.2), STAGE_X - 66.0 + float(i) * 44.0, "res://scripts/characters/actor.gd")
		performer.position.y = 176.0 + float(i % 2) * 4.0
		performer.set("face_left", false)
	# The road crew and the driver.
	var crew := _node(Node2D.new(), "Pekerja", root) as Node2D
	crew.z_index = -2
	for spec: Array in [["Pekerja1", 4, 2030.0, true], ["Pekerja2", 5, 2085.0, false]]:
		var worker := _person(crew, spec[0], _look(spec[1], "alun", 3.0), spec[2], "res://scripts/characters/actor.gd")
		worker.position.y = 191.0
		worker.set("face_left", spec[3])
		worker.set("activity", &"act")
		_steps(worker)
	var driver := _person(crew, "Sopir", _look(6, "alun", 3.0), 1915.0, "res://scripts/characters/actor.gd")
	driver.position.y = 191.0
	driver.visible = false
	_steps(driver)
	# Everyone else in the square, each with a place of their own.
	var strollers := _node(Node2D.new(), "Pengunjung", root) as Node2D
	strollers.z_index = -2
	for spec: Array in AMBIENT:
		var person := _person(strollers, spec[0], _look(spec[2], spec[1]), spec[3], "res://scripts/characters/npc.gd")
		person.position.y = spec[4]
		person.set("kind", spec[5])
		person.set("face_left", spec[6])
		person.set("activity", spec[7])
	# Passers-by on the way to and from the stage.
	var walkers := _node(Node2D.new(), "Walkers", root) as Node2D
	walkers.z_index = -1
	var jogger := _person(walkers, "Pelari", _look(14, "alun"), 260.0, "res://scripts/characters/walker.gd")
	jogger.position.y = 192.0
	jogger.set("pace", 46.0)
	jogger.set("stops", [[260.0, 2.0, "idle", false], [1500.0, 2.0, "idle", false], [260.0, 3.0, "idle", true]])
	jogger.add_to_group(&"litter_movers", true)
	# They keep to the front of the pavement, so they pass in front of those who stand and never through them.
	for spec: Array in [["Pejalan1", "pasar", 7, 235.0, 199.0, 21.0, [[235.0, 2.0, "idle", false], [1330.0, 4.0, "idle", false], [235.0, 3.0, "idle", true]]],
			["Pejalan2", "pasar", 2, 1700.0, 203.0, 25.0, [[1700.0, 3.0, "idle", true], [380.0, 3.0, "idle", false], [1700.0, 2.0, "idle", true]]],
			["Pejalan3", "alun", 13, 900.0, 201.0, 17.0, [[900.0, 3.0, "idle", false], [1360.0, 3.0, "idle", true]]]]:
		var stroll := _person(walkers, spec[0], _look(spec[2], spec[1]), spec[3], "res://scripts/characters/walker.gd")
		stroll.position.y = spec[4]
		stroll.set("pace", spec[5])
		stroll.set("stops", spec[6])
		stroll.add_to_group(&"litter_movers", true)


func _foreground(root: Node) -> void:
	var front := _parallax(root, "Depan", Vector2(1.25, 1.0))
	front.z_index = 6
	for i in 14:
		var kind: String = ["pakis", "bunga", "pakis", "alang"][i % 4]
		var x := 30.0 + i * 195.0 + float((i * 53) % 61)
		var plant := _slice(front, kind, x, 246.0 + float((i * 7) % 5), "%s%d" % [kind, i])
		plant.flip_h = i % 2 == 0
		plant.modulate = Color(0.5, 0.54, 0.62)
		plant.material = _wind(plant, 8.0, float(_slices[kind][1].size.y), 3.5)


func _lights(root: Node) -> void:
	var lights := _node(Node2D.new(), "CahayaTaman", root) as Node2D
	lights.z_index = 4
	for x in [250.0, 590.0, 780.0, 1140.0, 1310.0, 1700.0]:
		_local_light(lights, "Lampu%d" % int(x), Vector2(x - 2.0, 74.0), 70.0, 0.9, Color(1.0, 0.8, 0.52), 0, false, 0.3, 0.4)
	var rays := _node(CanvasLayer.new(), "Sinar", root) as CanvasLayer
	rays.layer = 2
	var beams := _rect(rays, "Berkas", Rect2(0, 0, 426, 240), "lighting/sun_rays")
	var material := beams.material as ShaderMaterial
	material.set_shader_parameter("origin", SUN)
	material.set_shader_parameter("strength", 0.3)
	material.set_shader_parameter("tint", Color(1.0, 0.82, 0.52))
	material.set_shader_parameter("reach", 380.0)
	material.set_shader_parameter("shafts", 0.5)


## Rubbish that really falls and tumbles, and flicks away from a passing foot.
func _litter(root: Node) -> void:
	var litter := _node(Node2D.new(), "Sampah", root) as Node2D
	litter.z_index = -1
	var n := 0
	for spec: Array in LITTER:
		n += 1
		var piece := _node(RigidBody2D.new(), "Sampah%d" % n, litter) as RigidBody2D
		piece.set_script(load("res://scripts/world/litter_piece.gd"))
		piece.position = Vector2(spec[1], 186.0 + float(n % 3))
		piece.set("slice_texture", _slices[spec[0]][0])
		piece.set("region", _slices[spec[0]][1])
		piece.set("radius", 3.0)


func _pigeons(root: Node) -> void:
	var pigeons := _node(Node2D.new(), "Merpati", root) as Node2D
	pigeons.z_index = -1
	var frames := _tagged("pigeon", Vector2i(11, 9), {"peck": [0, 2, 2.5], "walk": [2, 1, 6.0], "fly": [3, 2, 10.0]})
	frames.add_frame(&"walk", frames.get_frame_texture(&"peck", 0))
	var n := 0
	for x: float in [330.0, 740.0, 990.0, 1260.0, 1480.0]:
		n += 1
		var pigeon := _node(AnimatedSprite2D.new(), "Merpati%d" % n, pigeons) as AnimatedSprite2D
		pigeon.sprite_frames = frames
		pigeon.position = Vector2(x, FLOOR - 4.0)
		pigeon.set_script(load("res://scripts/world/pigeon.gd"))


func _effects(root: Node) -> void:
	var effects := _node(Node2D.new(), "Effects", root) as Node2D
	_dust(effects)
	var wind := _node(Node2D.new(), "Wind", root) as Node2D
	wind.z_index = 4
	wind.set_script(load("res://scripts/world/wind_gusts.gd"))
	var events := _node(Node2D.new(), "Events", root) as Node2D
	events.set_script(load("res://scripts/world/area_events.gd"))
	events.set("events", [&"birds", &"gust"] as Array[StringName])
	events.set("first_wait", 5.0)
	events.set("wait", Vector2(14.0, 26.0))
	var chatter := _node(Node2D.new(), "Chatter", root) as Node2D
	chatter.set_script(load("res://scripts/world/chatter.gd"))
	chatter.z_index = 6
	chatter.set("pairs", [["Pagi yang cerah, ya.", "Iya, enak buat lari."], ["Sepedanya baru, Mas?", "Pinjam punya adik."], ["Sudah sarapan?", "Belum, mau bakso dulu."]])
	chatter.set("alone", ["Udara pagi enak banget.", "Wah, ada panggung besar.", "Baksonya wangi dari sini..."])
	chatter.set("together", 40.0)


func _story(root: Node) -> void:
	var talk := _node(Node.new(), "Dialogue", root)
	talk.set_script(load("res://scripts/dialogue/dialogue_player.gd"))
	var story := _node(Node2D.new(), "Story", root) as Node2D
	story.set_script(load("res://scripts/cinematic/alun_story.gd"))


func _sound(root: Node) -> void:
	var sound := _node(Node.new(), "Sound", root)
	sound.set_script(load("res://scripts/world/place_audio.gd"))
	sound.set("music", load("res://assets/audio/alun/taman.wav"))
	sound.set("music_volume", -22.0)
	sound.set("day_music", load("res://assets/audio/alun/taman.wav"))
	sound.set("ambience", load(SOUND + "morning.wav"))
	sound.set("ambience_volume", -20.0)
	sound.set("day_ambience", load(SOUND + "morning.wav"))
	sound.set("places", [
		["Warga1", load(SOUND + "neighbours.wav"), Vector2(700, 150), -15.0, 300.0],
		["Warga2", load(SOUND + "neighbours.wav"), Vector2(1100, 150), -16.0, 300.0],
	])
