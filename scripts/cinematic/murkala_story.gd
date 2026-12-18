extends Node2D
## In Raka's room after the blessed water: he sits at his desk, Fillya paces while they try to
## make sense of the day, until he remembers an old tale and takes the book down. Then he looks
## it up at his computer, and by noon they know who to go and see. Runs once,
## when the room is entered with "spring_done" and not yet "murkala_done".

const START := &"spring_done"
const DONE := &"murkala_done"
const FILLYA := preload("res://scenes/characters/npcs/fillya/fillya.tscn")
const SCORE := preload("res://scripts/cinematic/scene_score.gd")
const BOOK := preload("res://scripts/ui/book_ui.gd")
const MONITOR := preload("res://scripts/ui/osint_ui.gd")
## Where his monitor is painted in the room.
const MONITOR_AT := Vector2(212, 150)
const CITY := "res://scenes/areas/kota/pusat_kota.tscn"
const FLOOR := 192.0
const CHAIR_X := 210.0
const SHELF_X := 166.0
const PACE_FROM := 84.0
const PACE_TO := 174.0

var running := false
var told := PackedStringArray()
var book: CanvasLayer
var monitor: CanvasLayer

var _checked := false
var _pacing := false
var _world: Node
var _fillya: Node2D
var _dialogue: Node
var _score: Node


func _process(_delta: float) -> void:
	if _pacing and not _fillya.call("is_moving"):
		_fillya.call("go_to", PACE_FROM if _fillya.position.x > (PACE_FROM + PACE_TO) / 2.0 else PACE_TO)
	if _checked:
		return
	_world = get_tree().get_first_node_in_group(&"world")
	if _world == null or bool(_world.get("is_transitioning")):
		return
	_checked = true
	if _world.call("has_flag", START) and not _world.call("has_flag", DONE):
		_run()


func _run() -> void:
	running = true
	_score = SCORE.new()
	_score.name = "Musik"
	add_child(_score)
	_score.call("play", &"gelisah", -13.0)
	var time := _world.get_node("WorldTime")
	time.call("set_time", 10, 0)
	time.call("pause")
	_world.call("hold", true)
	var player := get_tree().get_first_node_in_group(&"player") as Node2D
	player.position.x = CHAIR_X
	player.visible = false
	(player.get_node("Camera2D") as Camera2D).reset_smoothing()
	var seated := get_node("Duduk") as AnimatedSprite2D
	seated.visible = true
	seated.play()
	_fillya = FILLYA.instantiate() as Node2D
	_fillya.name = "Fillya"
	add_child(_fillya)
	_fillya.position = Vector2(PACE_TO, FLOOR)
	_fillya.call("direct", true)
	_dialogue = get_node("Dialogue")
	_dialogue.set("speakers", {"fillya": {"name": "Fillya", "node": _fillya, "bust": true}})
	_pacing = true
	await get_tree().create_timer(2.5, false).timeout
	told.append("duduk")
	await _talk([
		"fillya | confused | Aku nggak habis pikir, Rak. Dalam satu pagi. Cuma satu pagi.",
		"fillya | annoyed | Orang-orang di alun-alun jadi kasar. Mobil nerobos jalan basah, dan merasa nggak salah.",
		"raka | | Terus di sini, pipa bocor dibilang air berkah. Ibuku sendiri ikut percaya.",
		"fillya | scared | Padahal tulisannya segede itu! Mereka lihat, tapi kayak... nggak bisa mikir.",
		"raka | | Bukan nggak pintar. Ibu itu orangnya paling teliti. Kembalian kurang lima ratus aja ketahuan.",
		"fillya | normal | Berarti ada yang berubah di cara mereka menilai. Yang salah kelihatan benar.",
		"fillya | annoyed | Peduli dianggap lemah. Sombong dianggap harga diri. Ngeles dianggap kebenaran.",
		"raka | | Dan semuanya mulai sejak rombongan karnaval itu datang.",
		"fillya | confused | Aduh. Aku pusing, Rak.",
	])
	_pacing = false
	while _fillya.call("is_moving"):
		await get_tree().process_frame
	_fillya.call("face", CHAIR_X)
	await _talk([
		"raka_batin | | Peduli dianggap lemah. Sombong dianggap harga diri...",
		"raka_batin | | Aku pernah dengar kalimat itu. Dulu sekali, sebelum tidur.",
		"raka | | Fil. Tunggu. Aku ingat sesuatu. Ada dongeng... tentang makhluk namanya Murkala.",
		"fillya | surprised | Murkala?",
		"raka | | Bukunya masih ada. Sebentar.",
	])
	seated.visible = false
	player.position.x = CHAIR_X - 16.0
	player.visible = true
	await _world.call("walk_player", SHELF_X, 42.0)
	await get_tree().create_timer(0.8, false).timeout
	_world.call("notice", "Raka mengambil buku dongeng tua.")
	_fillya.call("go_to", SHELF_X + 40.0)
	while _fillya.call("is_moving"):
		await get_tree().process_frame
	_fillya.call("face", SHELF_X)
	_world.call("face_player", SHELF_X + 40.0)
	await get_tree().create_timer(0.9, false).timeout
	_score.call("play", &"dongeng", -10.0)
	book = BOOK.new() as CanvasLayer
	book.name = "Buku"
	add_child(book)
	told.append("buku")
	await book.finished
	book.queue_free()
	book = null
	_score.call("play", &"gelisah", -13.0)
	await _talk([
		"fillya | scared | Rak... ini bukan mirip lagi. Ini persis.",
		"raka | | Yang jelas di depan mata, disebut keajaiban.",
		"fillya | normal | Kalau dongeng ini ada benarnya, pasti ada orang lain yang pernah mengalaminya.",
		"raka | | Kita cari. Kalau pernah terjadi, pasti ada jejaknya. Aku buka PC.",
	])
	_fillya.call("go_to", PACE_TO)
	await _world.call("walk_player", CHAIR_X - 16.0, 42.0)
	while _fillya.call("is_moving"):
		await get_tree().process_frame
	_fillya.call("face", CHAIR_X)
	player.visible = false
	seated.visible = true
	await get_tree().create_timer(0.9, false).timeout
	told.append("pc")
	_score.call("play", &"cari", -13.0)
	monitor = MONITOR.new() as CanvasLayer
	monitor.name = "Monitor"
	monitor.set("from", get_viewport().get_canvas_transform() * MONITOR_AT)
	monitor.connect(&"skipped_ahead", func() -> void:
		time.call("set_time", 12, 14)
		_score.call("play", &"harapan", -11.0))
	add_child(monitor)
	await monitor.finished
	monitor.queue_free()
	monitor = null
	await _talk([
		"fillya | relieved | Akhirnya ada satu nama. Jadi... kita temui Mbah Surya?",
		"raka | | Iya. Besok pagi kita naik ke gunung, temui beliau langsung.",
		"fillya | happy | Sepakat. Besok aku ke sini pagi-pagi. Jangan kesiangan, ya.",
		"raka | | Hehe. Siap.",
	])
	seated.visible = false
	player.position.x = CHAIR_X - 16.0
	player.visible = true
	told.append("selesai")
	_world.call("set_flag", DONE)
	_world.call("mission", "Mbah Surya", "Besok pagi, temui Mbah Surya di gunung bersama Fillya.")
	await _world.call("blink", func() -> void:
		time.call("set_time", 21, 25)
		_world.call("notice", "Tak terasa, hari sudah larut..."), 0.6)
	_fillya.call("face", CHAIR_X)
	await get_tree().create_timer(1.2, false).timeout
	await _talk([
		"fillya | surprised | Ya ampun, Rak. Udah jam sembilan lebih. Aku pamit pulang, ya.",
		"raka | | Aku antar. Udah larut, habis hujan deras juga.",
		"fillya | annoyed | Nggak usah, ah. Aku bisa sendiri, kok.",
		"raka | | Fil, seharian ini orang-orang aja udah pada aneh. Aku nggak tenang kalau kamu jalan sendirian.",
		"fillya | annoyed | Nanti ngerepotin...",
		"raka | | Nggak. Aku juga pengen jalan. Ayo.",
		"pause | 0.9",
		"fillya | happy | ...Ya udah. Iya. Makasih, Rak.",
	])
	told.append("antar")
	_world.call("hold", false)
	running = false
	_world.call_deferred("change_area", CITY, &"Start")


func _exit_tree() -> void:
	if running:
		var player := get_tree().get_first_node_in_group(&"player") as Node2D
		if player:
			player.visible = true


func _talk(lines: Array) -> void:
	var data := DialogueData.new()
	data.lines = PackedStringArray(lines)
	await _dialogue.call("play", data)
