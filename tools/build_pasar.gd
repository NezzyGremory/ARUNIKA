extends "res://tools/area_builder.gd"
## Builds Pasar Arunika: the market at the far end of the road, a coastal Javanese market of
## wooden stalls under tiles and tarpaulin, with its gate, a batik stall and workshop, snack and
## meal stalls, the stalls of daily goods, and the river and bank below, in the light of the same
## evening as the road.
##   godot --headless --path . --script res://tools/build_pasar.gd -- [--force]
## Art: assets/environments/pasar (Aseprite), the road's sky and bank, the shared trees.

const DIR := "res://scenes/areas/pasar/"
const ART := "res://assets/environments/pasar/exports/"
const JALAN := "res://assets/environments/jalan/exports/"
const SHARED := "res://assets/environments/shared/exports/"
const SOUND := "res://assets/audio/desa_pendek/"
const ROAD := "res://scenes/areas/jalan_sawah/jalan_sawah.tscn"
const WIDTH := 2400
## Where the sun stands in the picture, as on the road.
const SUN := Vector2(150, 86)
const PAVING_TOP := 172.0
const BANK_TOP := 197.0
const WATER_TOP := 214.0
## Where the stalls and the counters stand: the stalls a little behind the counters.
const STALL_FOOT := 188.0
const COUNTER_FOOT := 190.0
const POLES := [552.0, 760.0, 1568.0, 2000.0]

## [back, counter, centre x, lantern positions across the stall, lantern height below its top]
const STALLS := [
	["kios_batik_a", "meja_batik_a", 470.0, [14], 28.0],
	["kios_batik_b", "meja_batik_b", 648.0, [16, 140], 45.0],
	["kios_jajan_a", "meja_jajan_a", 868.0, [12, 98], 41.0],
	["kios_jajan_b", "meja_jajan_b", 990.0, [12, 94], 41.0],
	["kios_megono", "meja_megono", 1150.0, [12, 104], 41.0],
	["kios_tauto", "meja_tauto", 1272.0, [12], 41.0],
	["kios_garang", "meja_garang", 1388.0, [14, 90], 41.0],
	["kios_uwet", "meja_uwet", 1496.0, [12], 41.0],
	["kios_sayur", "meja_sayur", 1652.0, [], 41.0],
	["kios_ikan", "meja_ikan", 1778.0, [14], 41.0],
	["kios_harian", "meja_harian", 1900.0, [12], 41.0],
	["sanggar", "", 2150.0, [18, 176], 47.0],
]
## The cloth that hangs in the batik stalls and sways: [slice, x, top y]. Names say which is which.
const CLOTHS := [
	["kain_semen", 428.0, 118.0], ["kain_hokokai", 452.0, 118.0], ["kain_encim", 476.0, 118.0], ["kain_pagisore", 500.0, 118.0],
	["kain_jlamprang", 584.0, 125.0], ["kain_buketan", 608.0, 125.0], ["kain_liong", 632.0, 125.0],
	["kain_pagisore", 656.0, 125.0], ["kain_encim", 680.0, 125.0],
]
## The workshop's own cloth, hanging inside at either end: [slice, x, top y].
const WORKSHOP_CLOTHS := [["kain_semen", 2066.0, 133.0], ["kain_liong", 2090.0, 133.0], ["kain_encim", 2214.0, 133.0], ["kain_jlamprang", 2238.0, 133.0]]
## Cloth drying at the workshop: [slice, x]. They hang from the pole of tiang_jemur.
const DRYING := [["kain_jemur_1", 2278.0], ["kain_jemur_2", 2304.0], ["kain_jemur_3", 2330.0]]
## Smoke from the pots and the stove: [x, y].
const SMOKE := [Vector2(1109.0, 152.0), Vector2(1239.0, 152.0), Vector2(1356.0, 152.0), Vector2(1464.0, 152.0), Vector2(2180.0, 149.0), Vector2(2122.0, 149.0)]

## Look-at points: [node name, x, prompt, lines]
const EXAMINE := [
	["Gerbang", 190.0, "Baca papan", ["PASAR ARUNIKA. Papan kayunya sudah gelap dimakan cuaca, tapi hurufnya masih dicat emas. Lampion merah menggantung di kedua sisinya."]],
	["PapanBatik", 540.0, "Baca papan", [
		"Papan motif batik. Enam kain kecil ditempel berjajar, tiap kainnya diberi nama dengan tulisan tangan.",
		"Jlamprang, buketan, liong, encim, semen, dan Jawa Hokokai. Sebagian besar dikenal sebagai ragam batik pesisir, terutama dari Pekalongan.",
		"Pekalongan, kota di pesisir utara Jawa, dijuluki kota batik. Tiap motif punya ciri dan cerita sendiri."]],
	["KainSemen", 428.0, "Lihat kain", [
		"Motif semen. Tumbuhan merambat, burung kecil, dan gunung digambar saling menyambung di kain yang cokelat hangat.",
		"Isinya flora, fauna, dan unsur alam. Polanya dibuat tersambung supaya tak ada ruang yang kosong."]],
	["KainHokokai", 452.0, "Lihat kain", [
		"Motif Jawa Hokokai. Rangkaian bunga halus miring di kain yang pucat, dengan kupu-kupu terselip di antaranya.",
		"Batik ini berkembang pada masa pendudukan Jepang di Jawa, sekitar 1942 sampai 1945. Namanya dari organisasi bentukan Jepang, Jawa Hokokai. Ciri khasnya: bunga dan kupu-kupu yang halus, rapat, dan banyak warna."]],
	["KainEncim", 476.0, "Lihat kain", [
		"Motif encim. Bunga kecil-kecil berwarna pastel memenuhi kain, rapi seperti ditabur.",
		"Pengaruh budaya peranakan Tionghoa terasa di sini: bunganya mungil, tertata, dan warnanya lembut tapi ramai."]],
	["KainPagiSore1", 500.0, "Lihat kain", [
		"Kain pagi sore. Satu kain dipotong serong, separuhnya jlamprang dan separuhnya buketan.",
		"Dulu dipakai dua kali sehari dengan sisi yang berbeda, pagi satu motif, sore motif lainnya. Karena itu namanya pagi sore."]],
	["KainJlamprang", 584.0, "Lihat atau beli kain jlamprang", [
		"Motif jlamprang: bintang dan lingkaran berulang, merah, biru, kuning, putih. Kainnya Rp175.000. Dibawa, Mas?",
		"Penjual Batik: Sebentar, saya lipat dan bungkus dulu, ya. Terima kasih, Mas.",
		"Jlamprang sering dikaitkan dengan batik Pekalongan, di pesisir utara Jawa. Pola geometrisnya katanya punya hubungan dengan kain patola dari India, yang dulu dibawa pedagang lewat pelabuhan.",
		"Pekalongan dikenal sebagai kota batik. Selain jlamprang, di sana berkembang buketan, encim, liong, dan Jawa Hokokai."], "kain_jlamprang", 175000],
	["KainBuketan", 608.0, "Lihat kain", [
		"Motif buketan. Bunga, daun, dan batang merangkai jadi buket di kain yang gelap, warnanya cerah sekali.",
		"Kalau dilihat dekat, tiap buket sedikit berbeda. Kainnya cocok digantung di depan kios, kelihatan dari jauh."]],
	["KainLiong", 632.0, "Lihat kain", [
		"Motif liong. Seekor naga emas meliuk di kain hitam, dengan sisik dan bunga kecil di sela-selanya.",
		"Naga dan burung hong adalah ragam hias dari pengaruh budaya Tionghoa dalam batik pesisir. Kain ini dikerjakan dengan hormat pada bentuk aslinya."]],
	["KainPagiSore2", 656.0, "Lihat kain", [
		"Kain pagi sore yang lain. Garis serongnya menyambung rapi dari ujung ke ujung.",
		"Menjahit dua motif dalam satu kain butuh ketelitian. Kalau serongnya miring sedikit saja, langsung kelihatan."]],
	["Klepon", 825.0, "Lihat klepon", ["Klepon. Bola tepung ketan berwarna hijau, isinya gula merah cair, dibalur parutan kelapa. Kalau digigit, gulanya meletus di mulut."]],
	["Cenil", 848.0, "Lihat cenil", ["Cenil. Potongan kenyal dari tepung aci berwarna-warni, ditaburi parutan kelapa dan disiram gula."]],
	["Getuk", 871.0, "Lihat getuk", ["Getuk. Singkong kukus yang ditumbuk halus dan dimaniskan, dicetak balok warna cokelat, putih, dan merah muda."]],
	["Wajik", 894.0, "Lihat wajik", ["Wajik. Ketan dimasak dengan gula merah sampai pekat, dipotong belah ketupat. Lengket, manis, dan lama habisnya."]],
	["Apem", 949.0, "Lihat apem", ["Apem. Kue bundar dari tepung beras yang diragi, lembut dan sedikit asam. Dulu sering dibuat untuk syukuran."]],
	["Serabi", 972.0, "Lihat serabi", ["Serabi. Adonan tepung beras dan santan yang dimasak di tungku tanah liat, tepinya garing dan tengahnya lembut."]],
	["OndeOnde", 995.0, "Lihat onde-onde", ["Onde-onde. Bola ketan goreng berbalut wijen, isinya kacang hijau manis. Masih hangat kalau baru diangkat."]],
	["KueLapis", 1018.0, "Lihat kue lapis", ["Kue lapis. Lapisan merah, putih, dan hijau yang dikukus satu demi satu. Konon, orang boleh mengelupas lapisannya satu per satu."]],
	["Megono", 1109.0, "Lihat megono", [
		"Megono. Nangka muda dicincang halus, dibumbui dan dikukus bersama parutan kelapa, lalu disajikan bersama nasi hangat dalam bungkus daun.",
		"Baunya menggoda. Orang sini biasa memakannya untuk sarapan, dengan tempe dan sambal."]],
	["Tauto", 1239.0, "Lihat tauto", [
		"Tauto. Soto dengan kuah gelap yang diberi tauco, kedelai fermentasi. Gurih, hangat, dan sedikit asin.",
		"Pas untuk sore yang mulai dingin. Pilih mau dimakan dengan nasi atau lontong."]],
	["GarangAsem", 1356.0, "Lihat garang asem", [
		"Garang asem. Daging berkuah segar yang dibungkus daun pisang lalu dikukus. Asamnya dari belimbing wuluh, pedasnya sedang.",
		"Daun pisangnya dibuka pelan-pelan, uapnya wangi sekali."]],
	["NasiUwet", 1464.0, "Lihat nasi uwet", ["Nasi uwet. Nasi hangat dalam bungkusan daun. Lauknya macam-macam, tinggal tunjuk saja ke pedagangnya."]],
	["Sayur", 1620.0, "Lihat sayur", ["Sayuran yang masih basah embun: kol, cabai, tomat, wortel. Katanya dipetik dari kebun pagi tadi."]],
	["Ikan", 1778.0, "Lihat ikan", ["Ikan di atas es. Mata jernih dan insangnya merah. Dari sungai dan laut pagi tadi."]],
	["Toko", 1900.0, "Lihat dagangan", ["Karung beras, toples berisi kerupuk, dan ember warna-warni. Toko kelontong yang menjual segalanya sedikit-sedikit."]],
	["MejaCanting1", 2105.0, "Lihat canting", [
		"Meja canting. Kain dibentangkan di atas bingkai, dan di sampingnya kompor kecil memanaskan malam, lilin batik, sampai cair.",
		"Canting itu pena kecil dengan cerat. Malam cair dituang dari cerat dan digoreskan mengikuti pola."]],
	["MejaCanting2", 2176.0, "Lihat kain di bingkai", [
		"Kain di bingkai ini sudah separuh digambari. Garisnya halus dan tipis, nyaris tak terbaca.",
		"Setelah digambar dengan malam, kain dicelup warna. Bagian yang tertutup malam tidak ikut berwarna."]],
	["KainJemur", 2304.0, "Lihat kain dijemur", [
		"Kain yang baru selesai dicelup dan dilorod, malamnya dilepas dengan air panas. Digantung di tiang bambu supaya kering dengan angin.",
		"Warnanya dijemur di tempat teduh. Terlalu terik, warnanya bisa cepat pudar."]],
]


func _init() -> void:
	scenes = DIR
	exports = ART
	if ResourceLoader.exists(DIR + "pasar_arunika.tscn") and not "--force" in OS.get_cmdline_user_args():
		print("The market already exists; pass --force to rebuild it.")
		quit(1)
		return
	DirAccess.make_dir_recursive_absolute(DIR)
	_load_slices("pasar")
	exports = SHARED
	_load_slices("tanaman")
	_load_slices("properti")
	exports = JALAN
	_load_slices("jalan_latar")
	_load_slices("jalan")
	_load_slices("benda")
	exports = SHARED
	_load_slices("pohon")
	exports = ART
	var ok := _save(_market(), "pasar_arunika")
	print("PASAR=", "OK" if ok else "FAILED")
	quit(0 if ok else 1)


## What the dialogue box holds: three lines of about forty characters.
const BOX_CHARS := 112


## Breaks any line that would not fit the box into several, at sentence ends or else at spaces.
## A line of Raka's keeps its "Raka: " in front of every piece.
func _fit(lines: Array) -> Array:
	var out: Array = []
	for line: String in lines:
		var prefix := "Raka: " if line.begins_with("Raka: ") else ""
		var text := line.trim_prefix(prefix)
		if text.length() <= BOX_CHARS:
			out.append(line)
			continue
		var pieces: Array = []
		var current := ""
		for word in text.split(" "):
			var next: String = word if current == "" else current + " " + word
			if next.length() > BOX_CHARS or (current != "" and current.ends_with(".") and next.length() > BOX_CHARS * 0.6):
				pieces.append(current)
				current = word
			else:
				current = next
		pieces.append(current)
		for piece: String in pieces:
			out.append(prefix + piece)
	return out


func _market() -> Node:
	var root := _node(Area.new(), "PasarArunika") as Area
	root.bounds = Rect2(0, 0, WIDTH, 240)
	root.profile = load("res://resources/areas/pasar_arunika.tres")
	root.mission = PackedStringArray(["Pasar Arunika", "Temani Adik berkeliling pasar."])
	_background(root)
	_trees(root)
	_garden(root)
	_ground(root)
	_wires(root)
	_stalls(root)
	_goods(root)
	_river(root)
	_people(root)
	var points := _node(Node2D.new(), "Interactables", root)
	for spec: Array in EXAMINE:
		var sells: String = spec[4] if spec.size() > 4 else ""
		var price: int = spec[5] if spec.size() > 5 else 0
		var shown := ((spec[3] as Array).slice(0, 2) + _fit((spec[3] as Array).slice(2))) if sells != "" else _fit(spec[3])
		var point := _interactable(points, spec[0], spec[2], shown[0], sells, price)
		if sells != "":
			point.set("refusal", "Waduh, uangnya kurang, Mas. Kainnya Rp175.000.")
		point.position = Vector2(spec[1], FLOOR)
		point.extra_lines = PackedStringArray(shown.slice(1))
	_door(points, "KeJalan", 24.0, "Kembali ke jalan sawah", ROAD, &"FromMarket")
	_foreground(root)
	_lanterns(root)
	_light(root)
	_effects(root)
	_walk(root)
	var shadows := _node(Node2D.new(), "Shadows", root)
	shadows.set_script(load("res://scripts/world/cast_shadows.gd"))
	shadows.set("minimum_strength", 0.7)
	_sound(root)
	_spawns(root, {"Start": 60.0, "FromRoad": 60.0})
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
	var mountain := _parallax(back, "Gunung", Vector2(0.12, 0.0))
	_corner(mountain, "gunung", -80, 10, "Art")
	var far := _parallax(back, "BukitJauh", Vector2(0.22, 0.0))
	_corner(far, "bukit_jauh", 0, 70, "Art")
	var mist_far := _parallax(back, "KabutJauh", Vector2(0.3, 0.0))
	_fog(mist_far, "Mist", Rect2(-20, 84, 1100, 60), 0.62, 0.34, 0.8, 3.0, Color(1.0, 0.74, 0.7, 0.8))
	var near := _parallax(back, "BukitDekat", Vector2(0.42, 0.0))
	_corner(near, "bukit_dekat", 0, 100, "Art")
	var mist_near := _parallax(back, "KabutDekat", Vector2(0.5, 0.0))
	_fog(mist_near, "Mist", Rect2(-20, 116, 1540, 62), 0.6, 0.36, 0.85, 5.0, Color(1.0, 0.76, 0.7, 0.8))
	# The houses behind the stalls, their roofs showing over them: a street of tiled houses.
	var houses := _parallax(back, "Rumah", Vector2(0.62, 0.0))
	var kinds := ["rumah_a", "rumah_c", "rumah_b", "rumah_a", "rumah_b", "rumah_c"]
	var x := -30.0
	var n := 0
	while x < WIDTH * 0.62 + 500.0:
		var kind: String = kinds[n % kinds.size()]
		var wide: float = _slices[kind][1].size.x * 0.86
		var house := _slice(houses, kind, x + wide / 2.0, 168.0, "Rumah%d" % (n + 1))
		house.scale = Vector2(0.86, 0.86)
		house.modulate = Color(0.86, 0.78, 0.86)
		x += wide + 8.0 + float((n * 13) % 22)
		n += 1


	# A band of trees between the houses and the stalls: shade trees, a few in flower.
	var grove := _parallax(back, "Hutan", Vector2(0.8, 0.0))
	var kinds_t := ["ketapang", "tabebuya", "tanjung", "mahoni", "ketapang", "tabebuya", "trembesi", "tanjung", "pucuk_merah", "tabebuya"]
	var gx := 20.0
	var m := 0
	while gx < WIDTH * 0.8 + 420.0:
		var tk: String = kinds_t[m % kinds_t.size()]
		var tw: float = _slices[tk][1].size.x
		var crown := _slice(grove, tk, gx + tw / 2.0, 176.0 + float((m * 5) % 9), "Pohon%d" % (m + 1))
		crown.modulate = Color(0.88, 0.8, 0.88)
		crown.material = _wind(crown, 40.0, _slices[tk][1].size.y, 3.0)
		gx += tw * 0.7 + 14.0 + float((m * 17) % 30)
		m += 1
	var shrubs := _parallax(back, "Semak", Vector2(0.9, 0.0))
	var sx := 0.0
	var q := 0
	while sx < WIDTH * 0.9 + 300.0:
		var sk: String = ["semak_a", "pagar_bunga", "semak_b", "hamparan_bunga", "rumput_hias"][q % 5]
		var sp := _slice(shrubs, sk, sx, 182.0, "Semak%d" % q)
		sp.modulate = Color(0.9, 0.84, 0.9)
		sx += _slices[sk][1].size.x * 0.8 + float((q * 23) % 28)
		q += 1


func _trees(root: Node) -> void:
	var trees := _node(Node2D.new(), "Pohon", root) as Node2D
	trees.z_index = -7
	var sway := {"trembesi": [70.0, 188.0, 6.0], "mahoni": [60.0, 190.0, 5.0]}
	for spec: Array in [["trembesi", 10.0], ["mahoni", 770.0], ["mahoni", 1568.0], ["mahoni", 2000.0], ["trembesi", 2330.0]]:
		var tree := _slice(trees, spec[0], spec[1], 182.0, "%s_%d" % [spec[0], int(spec[1])])
		var swaying: Array = sway[spec[0]]
		tree.material = _wind(tree, swaying[0], swaying[1], swaying[2])
	# Banana plants in the gaps between the stalls.
	var plants := _node(Node2D.new(), "Pisang", root) as Node2D
	plants.z_index = -5
	for x in [128.0, 306.0, 548.0, 756.0, 930.0, 1068.0, 1568.0, 1720.0, 1836.0, 2000.0, 2380.0]:
		var plant := _slice(plants, "pisang", x, 186.0, "Pisang%d" % int(x))
		plant.material = _wind(plant, 20.0, 72.0, 4.0)


## Flowers, pots and street furniture in the gaps between the stalls, and pennants over the street.
func _garden(root: Node) -> void:
	var garden := _node(Node2D.new(), "Taman", root) as Node2D
	garden.z_index = -5
	var gaps := [100.0, 150.0, 205.0, 262.0, 320.0, 395.0, 548.0, 756.0, 930.0, 1070.0, 1568.0, 1722.0, 1840.0, 1996.0, 2250.0, 2362.0]
	var i := 0
	for x: float in gaps:
		var kind: String = ["pot_tinggi", "pot_kotak", "hamparan_bunga", "pot_panjang", "semak_a", "pagar_bunga", "pot_kotak", "sulur"][i % 8]
		var item := _slice(garden, kind, x + float((i * 11) % 14), 189.0 + float(i % 2), "%s_%d" % [kind, i])
		if kind.begins_with("pot") or kind.begins_with("semak"):
			item.material = _wind(item, 6.0, float(_slices[kind][1].size.y), 1.5)
		item.flip_h = i % 3 == 0
		i += 1
	var props := _node(Node2D.new(), "Perabot", root) as Node2D
	props.z_index = -2
	for spec: Array in [["lampu", 330.0], ["bangku_taman", 236.0], ["tong_pilah", 120.0], ["lampu", 1120.0], ["bangku_taman", 1225.0], ["lampu", 1700.0], ["tong_pilah", 2040.0], ["lampu", 2370.0], ["bangku_taman", 1620.0]]:
		_slice(props, spec[0], spec[1], 191.0, "%s_%d" % [spec[0], int(spec[1])])
	# Pennants and strings of lanterns across the street.
	var flags := _node(Node2D.new(), "Umbul", root) as Node2D
	flags.z_index = 3
	var colours := [Color(0.86, 0.22, 0.2), Color(0.96, 0.78, 0.22), Color(0.2, 0.5, 0.75), Color(0.95, 0.95, 0.88), Color(0.3, 0.62, 0.35)]
	var spans := [[60.0, 420.0, 62.0], [520.0, 1090.0, 92.0], [1130.0, 1620.0, 94.0], [1660.0, 2010.0, 92.0], [2030.0, 2390.0, 96.0]]
	var span_index := 0
	for sp: Array in spans:
		var from: float = sp[0]
		var to: float = sp[1]
		var top: float = sp[2]
		var rope := _node(Line2D.new(), "Tali%d" % span_index, flags) as Line2D
		rope.width = 1.0
		rope.default_color = Color(0.25, 0.18, 0.16, 0.9)
		var pts := PackedVector2Array()
		for step in 41:
			var t := float(step) / 40.0
			pts.append(Vector2(lerpf(from, to, t), top + 12.0 * (1.0 - pow(2.0 * t - 1.0, 2.0))))
		rope.points = pts
		var n := int((to - from) / 14.0)
		for k in n:
			var t2 := (float(k) + 0.5) / float(n)
			var px := lerpf(from, to, t2)
			var py := top + 12.0 * (1.0 - pow(2.0 * t2 - 1.0, 2.0))
			var flag := _node(Polygon2D.new(), "Bendera%d_%d" % [span_index, k], flags) as Polygon2D
			flag.polygon = PackedVector2Array([Vector2(-3, 0), Vector2(3, 0), Vector2(0, 7)])
			flag.position = Vector2(px, py + 0.5)
			flag.color = colours[(k + span_index) % colours.size()]
		span_index += 1


func _ground(root: Node) -> void:
	var body := _solid_ground(root, WIDTH)
	var floor_node := _node(Node2D.new(), "Lantai", root) as Node2D
	floor_node.z_index = -9
	for i in ceili(WIDTH / 256.0):
		_slice(floor_node, "paving", 128.0 + i * 256.0, PAVING_TOP + 34.0, "Paving%d" % (i + 1))
	body.name = "Ground"
	var gate := _node(Node2D.new(), "Gerbang", root) as Node2D
	gate.z_index = -2
	_slice(gate, "gerbang", 190.0, 190.0, "Gerbang")
	var signs := _node(Node2D.new(), "Papan", root) as Node2D
	signs.z_index = -4
	_slice(signs, "papan_info", 540.0, 188.0, "PapanBatik")
	_slice(signs, "bendera", 262.0, 188.0, "Bendera1")
	_slice(signs, "bendera", 1065.0, 188.0, "Bendera2")
	var bank := _node(Node2D.new(), "Tanggul", root) as Node2D
	bank.z_index = -1
	for i in ceili(WIDTH / 128.0):
		var piece := _corner(bank, "tanggul", i * 128.0, BANK_TOP, "Tanggul%d" % (i + 1))
		piece.region_rect = Rect2(_slices["tanggul"][1].position, Vector2(128, 17))
	# Weeds along the lip of the bank, bending away from whoever walks by.
	var weeds := _node(Node2D.new(), "Rumput", root) as Node2D
	weeds.z_index = 1
	for i in 58:
		var kind: String = ["alang", "bunga", "alang"][i % 3]
		var weed := _slice(weeds, kind, 20.0 + i * 41.0 + float((i * 37) % 23), BANK_TOP + 6.0 + float(i % 3), "%s%d" % [kind, i])
		weed.flip_h = i % 2 == 0
		weed.material = _grass_interact(weed)
	var pusher := preload("res://scripts/world/grass_pusher.gd").new()
	pusher.name = "GrassPusher"
	root.add_child(pusher)


## Three wires on each span, sagging a little, between the poles.
func _wires(root: Node) -> void:
	var wires := _node(Node2D.new(), "Kabel", root) as Node2D
	wires.z_index = -6
	for i in POLES.size():
		_slice(wires, "tiang_listrik", POLES[i], 180.0, "Tiang%d" % (i + 1))
	for i in POLES.size() - 1:
		for k in 3:
			var line := _node(Line2D.new(), "Span%d_%d" % [i + 1, k], wires) as Line2D
			line.width = 1.0
			line.default_color = Color(0.17, 0.13, 0.2, 0.9)
			var from := Vector2(POLES[i] - 10.0 + k * 8.0, 58.0)
			var to := Vector2(POLES[i + 1] - 10.0 + k * 8.0, 58.0)
			var points := PackedVector2Array()
			for s in 21:
				var t := float(s) / 20.0
				points.append(Vector2(lerpf(from.x, to.x, t), from.y + 9.0 * (1.0 - pow(2.0 * t - 1.0, 2.0)) + float(k) * 0.4))
			line.points = points


func _stalls(root: Node) -> void:
	var backs := _node(Node2D.new(), "Kios", root) as Node2D
	backs.z_index = -6
	var fronts := _node(Node2D.new(), "Meja", root) as Node2D
	fronts.z_index = -3
	for spec: Array in STALLS:
		_slice(backs, spec[0], spec[2], STALL_FOOT, spec[0])
		if spec[1] != "":
			_slice(fronts, spec[1], spec[2], COUNTER_FOOT, spec[1])
	# The workshop: two tables behind a bamboo frame, with the drying frame beside it.
	for x in [2105.0, 2176.0]:
		_slice(fronts, "meja_canting", x, 190.0, "MejaCanting%d" % int(x))
	var drying := _node(Node2D.new(), "Jemuran", root) as Node2D
	drying.z_index = -4
	_slice(drying, "tiang_jemur", 2304.0, 188.0, "Tiang")
	_slice(drying, "gerobak", 2036.0, 190.0, "Gerobak")
	var cart := _slice(drying, "gerobak", 1560.0, 190.0, "Gerobak2")
	cart.flip_h = true


## The cloth that hangs and moves in the wind, and the little things set about.
func _goods(root: Node) -> void:
	var cloth := _node(Node2D.new(), "Kain", root) as Node2D
	cloth.z_index = -5
	var phase := 0
	for spec: Array in CLOTHS + WORKSHOP_CLOTHS:
		var piece := _slice(cloth, spec[0], spec[1], spec[2] + 36.0, "%s_%d" % [spec[0], int(spec[1])])
		var material := _cloth(piece, false)
		material.set_shader_parameter("sway", 2.4 + float(phase % 3) * 0.4)
		material.set_shader_parameter("speed", 1.5 + float(phase % 4) * 0.25)
		piece.material = material
		phase += 1
	for spec: Array in DRYING:
		var piece := _slice(cloth, spec[0], spec[1], 112.0 + 46.0 + 2.0, "%s_%d" % [spec[0], int(spec[1])])
		var material := _cloth(piece, false)
		material.set_shader_parameter("sway", 3.2)
		material.set_shader_parameter("speed", 1.4 + float(phase % 3) * 0.3)
		piece.material = material
		phase += 1
	var crates := _node(Node2D.new(), "Peti", root) as Node2D
	crates.z_index = -2
	_slice(crates, "peti", 744.0, 190.0)
	_slice(crates, "keranjang", 1580.0, 190.0)
	_slice(crates, "peti", 1844.0, 190.0, "Peti2")
	_slice(crates, "keranjang", 1968.0, 190.0, "Keranjang2")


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
	var rocks := _node(Node2D.new(), "Batu", root) as Node2D
	rocks.z_index = 3
	for spec: Array in [["batu_l", 150.0, 232.0], ["batu_s", 330.0, 228.0], ["batu_m", 560.0, 232.0], ["batu_s", 780.0, 230.0],
			["batu_l", 1010.0, 233.0], ["batu_m", 1240.0, 230.0], ["batu_s", 1500.0, 229.0], ["batu_l", 1730.0, 232.0],
			["batu_m", 1990.0, 231.0], ["batu_s", 2200.0, 228.0], ["batu_m", 2340.0, 232.0]]:
		var rock := _slice(rocks, spec[0], spec[1], spec[2], "%s_%d" % [spec[0], int(spec[1])])
		rock.flip_h = int(spec[1]) % 3 == 0
	var glitter_layer := _parallax(root, "KilauMatahari", Vector2(0, 1))
	glitter_layer.z_index = 2
	_rect(glitter_layer, "Kilau", Rect2(SUN.x - 50.0, WATER_TOP, 100, 240.0 - WATER_TOP), "environment/sun_glitter")


func _look(row: int, speed: float = 3.0) -> SpriteFrames:
	return _person_frames(ART + "pasar_warga.png", row, speed)


## A person of the market, standing or sitting where they are. Vendors keep to their stall.
func _market_person(parent: Node, node_name: String, row: int, x: float, y: float, kind: String,
		face_left: bool, activity: StringName, talk: Array = [], greeting: String = "") -> Node2D:
	if not talk.is_empty():
		talk = [talk[0], _fit(talk[1])] + (([_fit(talk[2])] if talk.size() > 2 else []))
	var person := _person(parent, node_name, _look(row), x, "res://scripts/characters/npc.gd", talk)
	person.position.y = y
	person.set("kind", kind)
	person.set("face_left", face_left)
	person.set("activity", activity)
	if greeting != "":
		person.set("greeting", greeting)
	return person


func _people(root: Node) -> void:
	var people := _node(Node2D.new(), "NPCs", root) as Node2D
	people.z_index = -4
	# Batik: the sellers, two craftswomen at the wax and the master of the workshop.
	_market_person(people, "PenjualBatik", 0, 706.0, 187.0, "vendor", true, &"act", ["Penjual Batik", [
		"Selamat sore, Mas, Dik. Cari kain, atau lihat-lihat dulu?",
		"Raka: Lihat-lihat dulu, Bu. Adik saya mau batik buat Senin.",
		"Ini batik pesisir, Mas, gaya Pekalongan. Warnanya berani karena dulu dagangnya lewat pelabuhan, jadi pengaruhnya dari mana-mana: India, Tionghoa, Belanda, Jepang.",
		"Raka: Pantas motifnya macam-macam.",
		"Betul. Yang pagi sore ini, satu kain dua motif. Sisi yang satu dipakai pagi, sisi lainnya kalau sore.",
		"Kalau Mas mau bawa pulang, jlamprang itu yang paling laris. Kainnya ada di sebelah sana."],
		["Pegang boleh, Mas. Asal tangannya bersih, ya."]], "Sore, Mas! Silakan, kainnya.")
	_market_person(people, "PenjualBatik2", 15, 518.0, 187.0, "vendor", true, &"act", ["Penjual Kain", [
		"Kain ini baru datang dari sanggar sebelah, Mas. Masih kaku, belum dicuci.",
		"Raka: Bagus warnanya, Bu.",
		"Terima kasih. Itu semen, yang ada burung dan gunungnya. Yang itu Jawa Hokokai, halus sekali kerjanya."],
		["Lihat-lihat saja dulu, Mas."]])
	_market_person(people, "PembatikIbu", 1, 2112.0, 190.0, "sitting", false, &"act", ["Pembatik", [
		"Sebentar, Dik. Garisnya hampir tersambung.",
		"Raka: Silakan, Bu. Maaf mengganggu.",
		"Kalau meleset sedikit, ditutup malam lagi. Tapi bekasnya tetap kelihatan.",
		"Raka: Pelan sekali kerjanya, ya.",
		"Memang begitu. Satu kain bisa berminggu-minggu."],
		["Jangan terlalu dekat dengan kompornya, ya."]])
	_market_person(people, "PembatikBapak", 14, 2182.0, 190.0, "sitting", true, &"act", ["Pembatik Tua", [
		"Malamnya masih panas, Nak. Jangan terlalu dekat.",
		"Raka: Itu pakai canting, ya, Pak?",
		"Iya. Cantingnya cuma pegangan kecil dengan cerat. Dari cerat itu malam cair dituang dan digoreskan mengikuti pola.",
		"Raka: Tangannya nggak gemetar, Pak?",
		"Sudah puluhan tahun. Yang penting sabar. Batik tidak bisa dipaksa."],
		["Pelan-pelan saja, Nak. Batik itu urusan sabar."]])
	# Snacks.
	_market_person(people, "PenjualJajan", 4, 905.0, 187.0, "vendor", true, &"act", ["Penjual Jajan", [
		"Jajan pasar, Dik? Klepon baru keluar dari kukusan.",
		"Raka: Isinya gula merah, ya, Bu?",
		"Iya. Hati-hati, Dik, gulanya cair. Kalau digigit sembarangan, bisa muncrat.",
		"Raka: Tuh, dengar. Pelan-pelan makannya."],
		["Mau dibungkus yang mana, Mas? Ada yang masih hangat."]], "Jajan, Dik! Masih hangat!")
	_market_person(people, "PenjualSerabi", 18, 1010.0, 187.0, "vendor", true, &"act", ["Penjual Serabi", [
		"Serabi, apem, onde-onde, Mas. Semuanya baru matang.",
		"Raka: Serabinya dimasak di tungku itu, ya?",
		"Iya, tungku tanah liat. Kalau pakai kompor tidak sama rasanya. Tepinya jadi garing."],
		["Hangat-hangat lebih enak, Mas."]])
	# Meals.
	_market_person(people, "PenjualMegono", 2, 1172.0, 187.0, "vendor", true, &"act", ["Penjual Megono", [
		"Megono, Mas? Masih hangat. Nangka mudanya dari kebun belakang rumah.",
		"Raka: Satu bungkus berapa, Bu?",
		"Lima ribu, pakai tempe. Anaknya lapar, Mas? Dari tadi kelihatan menengok-nengok."],
		["Sambalnya ada dua, Mas. Pedas dan tidak pedas."]], "Megono, Mas!")
	_market_person(people, "PenjualTauto", 3, 1288.0, 187.0, "vendor", true, &"act", ["Penjual Tauto", [
		"Tauto panas, Mas. Kuahnya dari tauco, gurih. Cocok buat sore.",
		"Raka: Isinya daging, Pak?",
		"Ada daging, ada tauge. Tinggal pilih, mau pakai lontong atau nasi."],
		["Panasnya tahan sampai tandas, Mas."]])
	_market_person(people, "PenjualGarang", 20, 1406.0, 187.0, "vendor", true, &"act", ["Penjual Garang Asem", [
		"Garang asemnya baru diangkat, Mas. Dibungkus daun pisang, dikukus.",
		"Raka: Asamnya dari mana, Pak?",
		"Belimbing wuluh. Pedasnya sedikit, tidak galak. Segar."],
		["Bungkusnya buka pelan-pelan, Mas. Uapnya panas."]])
	_market_person(people, "PenjualUwet", 19, 1514.0, 187.0, "vendor", true, &"act", ["Penjual Nasi Uwet", [
		"Nasi uwet, Mas? Dimakan hangat, dibungkus daun.",
		"Raka: Lauknya apa saja, Bu?",
		"Macam-macam. Tinggal tunjuk saja. Nanti Ibu ambilkan."],
		["Silakan dipilih lauknya, Mas."]])
	# Daily goods.
	_market_person(people, "PenjualSayur", 7, 1664.0, 187.0, "vendor", false, &"act", ["Penjual Sayur", [
		"Sayurnya baru dipetik pagi tadi, Mas. Kangkung, bayam, wortel. Semua segar.",
		"Raka: Kolnya besar-besar, ya, Bu.",
		"Dari kebun sendiri, Mas. Tidak ada yang lewat tengkulak."],
		["Silakan, Mas. Boleh dipilih sendiri."]], "Sayur, Mas! Segar!")
	_market_person(people, "PenjualIkan", 8, 1792.0, 187.0, "vendor", true, &"act", ["Penjual Ikan", [
		"Ikannya baru naik, Mas. Lihat matanya, masih jernih.",
		"Raka: Dari mana, Pak?",
		"Sebagian dari sungai di belakang pasar, sebagian dari pelabuhan. Pagi-pagi saya ke sana."],
		["Kalau mau, saya bersihkan sekalian, Mas."]])
	_market_person(people, "PenjualToko", 16, 1912.0, 187.0, "vendor", true, &"act", ["Penjaga Toko", [
		"Cari apa, Mas? Beras, minyak, kerupuk, ember. Ada semua.",
		"Raka: Cuma lihat-lihat, Pak.",
		"Silakan, Mas. Kalau nggak ada, saya carikan."],
		["Silakan, Mas. Tidak usah sungkan."]])
	# Buyers and people about, each with something to do. They stand in front of the counters.
	var visitors := _node(Node2D.new(), "Pengunjung", root) as Node2D
	visitors.z_index = -2
	_market_person(visitors, "PembeliKain", 5, 600.0, 191.0, "standing", true, &"act", [], "Bagus, ya, kainnya...")
	_market_person(visitors, "PembeliSayur", 6, 1608.0, 191.0, "standing", false, &"act")
	_market_person(visitors, "PembeliJajan", 17, 852.0, 191.0, "standing", true, &"act")
	_market_person(visitors, "Keluarga1", 12, 1052.0, 191.0, "standing", true, &"act")
	_market_person(visitors, "Keluarga2", 11, 1070.0, 191.0, "standing", true, &"")
	_market_person(visitors, "Keluarga3", 10, 1086.0, 191.0, "standing", true, &"act")
	_market_person(visitors, "BapakDuduk", 13, 1215.0, 193.0, "sitting", false, &"act")
	var walkers := _node(Node2D.new(), "Walkers", root) as Node2D
	walkers.z_index = -1
	var porter := _person(walkers, "Kuli", _look(9), 330.0, "res://scripts/characters/walker.gd")
	porter.position.y = 188.0
	porter.set("pace", 22.0)
	porter.set("stops", [[330.0, 4.0, "idle", false], [760.0, 5.0, "idle", false, "Permisi, permisi..."], [1230.0, 4.0, "idle", false],
		[1700.0, 6.0, "idle", false, "Permisi, Mas."], [1230.0, 4.0, "idle", true], [760.0, 5.0, "idle", true], [330.0, 8.0, "idle", true]])
	var mother := _person(walkers, "IbuAnak", _look(11), 380.0, "res://scripts/characters/walker.gd")
	mother.position.y = 188.0
	mother.set("pace", 17.0)
	mother.set("company", "AnakIbu")
	mother.set("stops", [[380.0, 6.0, "idle", false], [900.0, 8.0, "idle", false, "Murah, ya, Mbak?"], [1400.0, 7.0, "idle", false], [900.0, 8.0, "idle", true], [380.0, 10.0, "idle", true]])
	var child := _person(walkers, "AnakIbu", _look(10), 360.0, "res://scripts/characters/walker.gd")
	child.position.y = 188.0
	child.set("pace", 17.0)
	child.set("company", "IbuAnak")
	child.set("stops", [[360.0, 6.0, "idle", false], [880.0, 8.0, "idle", false], [1380.0, 7.0, "idle", false], [880.0, 8.0, "idle", true], [360.0, 10.0, "idle", true]])


func _foreground(root: Node) -> void:
	var front := _parallax(root, "Depan", Vector2(1.25, 1.0))
	front.z_index = 6
	for i in 14:
		var kind: String = ["pakis", "bunga", "pakis", "alang"][i % 4]
		var x := 30.0 + i * 195.0 + float((i * 53) % 61)
		var plant := _slice(front, kind, x, 246.0 + float((i * 7) % 5), "%s%d" % [kind, i])
		plant.flip_h = i % 2 == 0
		plant.scale = Vector2(1.2, 1.2) if kind == "pakis" else Vector2.ONE
		plant.modulate = Color(0.5, 0.54, 0.62)
		plant.material = _wind(plant, 8.0, float(_slices[kind][1].size.y), 3.5)


## Lanterns under the eaves: each a real light (local_light.gd) that lights the stall below
## it at night, with the glow in the air that is part of it.
func _lanterns(root: Node) -> void:
	var lights := _node(Node2D.new(), "Lampion", root) as Node2D
	lights.z_index = 4
	for spec: Array in STALLS:
		var piece: Rect2 = _slices[spec[0]][1]
		for lx: int in spec[3]:
			var at := Vector2(spec[2] - piece.size.x / 2.0 + float(lx), STALL_FOOT - piece.size.y + spec[4])
			_local_light(lights, "Cahaya_%s_%d" % [spec[0], lx], at, 30.0, 0.85, Color(1.0, 0.66, 0.32), 0, false, 0.5)
	for x in [214.0, 298.0]:
		_local_light(lights, "CahayaGerbang%d" % int(x), Vector2(x - 8.0, 130.0), 40.0, 0.9, Color(1.0, 0.6, 0.28), 0, false, 0.5)


func _light(root: Node) -> void:
	var rays := _node(CanvasLayer.new(), "Sinar", root) as CanvasLayer
	rays.layer = 2
	var beams := _rect(rays, "Berkas", Rect2(0, 0, 426, 240), "lighting/sun_rays")
	var material := beams.material as ShaderMaterial
	material.set_shader_parameter("origin", SUN)
	material.set_shader_parameter("strength", 0.34)
	material.set_shader_parameter("tint", Color(1.0, 0.8, 0.48))
	material.set_shader_parameter("reach", 380.0)
	material.set_shader_parameter("shafts", 0.5)
	# Sun between the stalls, down through the gaps in the roofs, with dust turning in it.
	var gaps := _node(Node2D.new(), "SinarCelah", root) as Node2D
	gaps.z_index = 3
	for spec: Array in [[538.0, 12.0], [738.0, 28.0], [926.0, 8.0], [1050.0, 20.0], [1554.0, 24.0], [1718.0, 8.0], [1836.0, 8.0], [1990.0, 36.0], [2252.0, 20.0]]:
		var beam := _rect(gaps, "Berkas%d" % int(spec[0]), Rect2(spec[0], 70, 150, 125), "lighting/sunbeam")
		var beam_material := beam.material as ShaderMaterial
		beam_material.set_shader_parameter("mouth", float(spec[1]))
		beam_material.set_shader_parameter("slant", 0.5)
		beam_material.set_shader_parameter("strength", 0.6)
	var haze := _node(CanvasLayer.new(), "KabutSinar", root) as CanvasLayer
	haze.layer = 1
	var veil := _fog(haze, "Kabut", Rect2(0, 70, 426, 130), 0.55, 0.5, 0.4, 3.0, Color(1.0, 0.72, 0.62, 0.5))
	var veil_material := veil.material as ShaderMaterial
	veil_material.set_shader_parameter("billow", 70.0)
	veil_material.set_shader_parameter("sun_uv", Vector2(SUN.x / 426.0, (SUN.y - 70.0) / 130.0))
	veil_material.set_shader_parameter("sun_reach", 0.36)
	veil_material.set_shader_parameter("sun_glow", 0.4)
	veil_material.set_shader_parameter("warmth", 0.35)
	var mist := _node(Node2D.new(), "KabutDepan", root) as Node2D
	mist.z_index = 4
	_fog(mist, "Sungai", Rect2(0, 204, WIDTH, 36), 0.65, 0.42, 0.6, -4.0, Color(1.0, 0.78, 0.72, 0.5))


func _effects(root: Node) -> void:
	var effects := _node(Node2D.new(), "Effects", root) as Node2D
	_dust(effects)
	var smoke := _node(Node2D.new(), "Asap", root) as Node2D
	smoke.z_index = -2
	var n := 0
	for at: Vector2 in SMOKE:
		n += 1
		var puff := (load("res://scenes/objects/food_smoke.tscn") as PackedScene).instantiate() as Node2D
		_node(puff, "Asap%d" % n, smoke)
		puff.position = at
	for spec: Array in [["Serbuk1", "serbuk_a", 0.0, 1.0], ["Serbuk2", "serbuk_b", 40.0, 1.2]]:
		var petals := _node(CPUParticles2D.new(), spec[0], effects) as CPUParticles2D
		petals.set_script(load("res://scripts/world/petal_drift.gd"))
		petals.texture = _texture(spec[1])
		petals.set("wind", spec[3])
		petals.set("centre", Vector2(0.0, 40.0 + spec[2] * 0.5))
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
	chatter.set("pairs", [["Berapa sekilo, Bu?", "Dua puluh lima, Mbak."], ["Kainnya halus, ya.", "Iya, buatan sendiri."],
		["Besok ke sini lagi?", "Lihat nanti, Bu."], ["Murah sedikit, Pak?", "Waduh, sudah pas, Bu."]])
	chatter.set("alone", ["Sore-sore memang paling ramai.", "Anginnya enak.", "Wangi gorengan...", "Lampionnya sudah nyala, ya."])
	chatter.set("together", 40.0)
	var talk := _node(Node.new(), "Dialogue", root)
	talk.set_script(load("res://scripts/dialogue/dialogue_player.gd"))
	var walk := _node(Node2D.new(), "Walk", root) as Node2D
	walk.set_script(load("res://scripts/cinematic/market_stroll.gd"))
	var sister := _person(walk, "Adik", load("res://resources/characters/anak_adikrumah_frames.tres"), 60.0, "res://scripts/characters/actor.gd")
	sister.z_index = 1
	_steps(sister)


func _sound(root: Node) -> void:
	var sound := _node(Node.new(), "Sound", root)
	sound.set_script(load("res://scripts/world/place_audio.gd"))
	sound.set("music", load(SOUND + "music.wav"))
	sound.set("music_volume", -26.0)
	sound.set("day_music", load(SOUND + "music_pagi.wav"))
	sound.set("ambience", load(SOUND + "morning.wav"))
	sound.set("ambience_volume", -19.0)
	sound.set("day_ambience", load(SOUND + "morning.wav"))
	sound.set("places", [
		["Warga1", load(SOUND + "neighbours.wav"), Vector2(560, 150), -14.0, 300.0],
		["Warga2", load(SOUND + "neighbours.wav"), Vector2(1200, 150), -13.0, 320.0],
		["Warga3", load(SOUND + "neighbours.wav"), Vector2(1800, 150), -14.0, 300.0],
		["Wajan", load(SOUND + "frying.wav"), Vector2(1000, 160), -15.0, 220.0],
		["Arang", load(SOUND + "grill.wav"), Vector2(1356, 160), -15.0, 220.0],
		["Panci", load(SOUND + "frying.wav"), Vector2(1250, 160), -18.0, 200.0],
	])
