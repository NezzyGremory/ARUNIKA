extends Node2D
## Seeing Fillya home through the middle of town after the rain: what happened, then nothing
## in particular, and then, under a street lamp, what she has been afraid to say all day.
## Runs once, with "murkala_done" and not yet "antar_done". Afterwards Raka is the player's
## again, to walk home: the end of the street leads on to the next morning.

const START := &"murkala_done"
const DONE := &"antar_done"
const FILLYA := preload("res://scenes/characters/npcs/fillya/fillya.tscn")
const SCORE := preload("res://scripts/cinematic/scene_score.gd")
const NEXT := "res://scenes/areas/gunung/jalur_gunung.tscn"
const WAY_HOME_X := 30.0
const FLOOR := 192.0
const GAP := 30.0
const PACE := 40.0
const TALK_X := 1862.0
const HOME_X := 2400.0

var running := false
## True for as long as the two of them stand under the lamp and have it out.
var confronting := false

var _checked := false
var _world: Node
var _player: Node2D
var _camera: Camera2D
var _fillya: Node2D
var _dialogue: Node
var _score: Node


func _process(_delta: float) -> void:
	if _checked:
		return
	_world = get_tree().get_first_node_in_group(&"world")
	if _world == null or bool(_world.get("is_transitioning")):
		return
	_checked = true
	if _world.call("has_flag", START) and not _world.call("has_flag", DONE):
		_run()
	elif _world.call("has_flag", DONE):
		_open_way_home()


## Somewhere to press E at the far end of the street, once he is walking back alone.
func _open_way_home() -> void:
	var point := (load("res://scenes/objects/interactable.tscn") as PackedScene).instantiate() as Interactable
	point.name = "Pulang"
	point.prompt_text = "Pulang"
	point.message = ""
	point.position = Vector2(WAY_HOME_X, FLOOR)
	point.opened.connect(func(_visitor: Node2D) -> void:
		var world := get_tree().get_first_node_in_group(&"world")
		world.call("notice", "Keesokan paginya...")
		world.call_deferred("change_area", NEXT, &"Start"))
	add_child(point)


func _run() -> void:
	running = true
	var time := _world.get_node("WorldTime")
	time.call("set_time", 21, 40)
	time.call("pause")
	_world.call("hold", true)
	_score = SCORE.new()
	_score.name = "Musik"
	add_child(_score)
	_score.call("play", &"kota", -13.0)
	_player = get_tree().get_first_node_in_group(&"player") as Node2D
	_camera = _player.get_node("Camera2D") as Camera2D
	_fillya = FILLYA.instantiate() as Node2D
	_fillya.name = "Fillya"
	add_child(_fillya)
	_fillya.position = Vector2(_player.position.x - GAP, FLOOR)
	_fillya.call("direct", true)
	_dialogue = get_node("Dialogue")
	_dialogue.set("speakers", {"fillya": {"name": "Fillya", "node": _fillya, "bust": true}})

	# First, the day itself.
	await _walk(330.0)
	await _talk([
		"fillya | normal | Aneh ya, Rak. Kota habis hujan secantik ini. Kayak nggak ada apa-apa.",
		"raka | | Padahal tadi pagi orang sekampung nyembah pipa.",
		"fillya | confused | Itu yang bikin aku takut. Mereka bukan orang jahat. Mereka orang-orang yang kita kenal.",
	])
	await _walk(690.0)
	await _talk([
		"fillya | scared | Kalau dongeng itu benar... gimana kita tahu kalau besok bukan giliran kita?",
		"raka | | Ya kita saling ngingetin. Kalau aku mulai nyembah pipa, jitak aja.",
		"fillya | happy | Pfft. Siap. Yang keras, ya.",
	])
	# Then nothing in particular.
	await _walk(960.0)
	await _talk([
		"fillya | happy | Eh, tahu nggak? Dulu waktu SD aku kira lampu neon itu diisi sirup.",
		"raka | | Sirup?",
		"fillya | happy | Yang merah rasa stroberi, yang hijau melon! Aku sampai nanya Ibu, kapan lampunya habis diminum.",
		"raka | | Terus dijawab apa?",
		"fillya | relieved | Kata Ibu, \"Nanti kalau kamu sudah tinggi.\" Aku rajin minum susu setahun, Rak.",
	])
	await _walk(1230.0)
	await _talk([
		"fillya | relieved | Jalan ini juga. Tiap malam Minggu aku sama Ibu lewat sini. Jalan kaki aja, nggak beli apa-apa.",
		"fillya | normal | Ibu suka nunjuk jendela-jendela yang nyala, terus ngarang cerita siapa yang tinggal di situ.",
		"raka | | Kedengarannya enak.",
		"fillya | relieved | Enak banget.",
	])
	await _walk(1600.0)
	await _talk([
		"fillya | normal | ...",
		"raka | | Dari tadi kamu ngomong terus, terus tiba-tiba diam.",
		"fillya | normal | Aku lagi ngumpulin berani, Rak. Jalan dulu aja.",
	])
	await _walk(TALK_X)
	await _confront()

	await _walk(HOME_X)
	await _talk([
		"fillya | relieved | Sampai sini aja. Rumahku tinggal belok itu.",
		"fillya | grateful | Makasih udah maksa nganterin. Dan makasih... tadi kamu nggak mundur.",
		"raka | | Besok pagi aku jemput. Kita ke Mbah Surya.",
		"fillya | happy | Iya. Hati-hati pulangnya, Rak.",
	])
	_score.call("play", &"", -40.0, 2.5)
	_world.call("set_flag", DONE)
	_world.call("notice", "Raka berjalan pulang sendirian.")
	_fillya.call("go_to", HOME_X + 130.0)
	var leave := create_tween()
	leave.tween_interval(1.6)
	leave.tween_property(_fillya, "modulate:a", 0.0, 1.0)
	await leave.finished
	remove_child(_fillya)
	_fillya.queue_free()
	_dialogue.set("speakers", {})
	time.call("set_time", 23, 5)
	_world.call("hold", false)
	running = false
	_open_way_home()
	_world.call("notice", "Jalan balik ke ujung kiri, lalu tekan E. Spasi untuk melompati orang.")


## Both of them to x, she half a step behind.
func _walk(x: float) -> void:
	_fillya.call("go_to", x - GAP)
	await _world.call("walk_player", x, PACE)
	while _fillya.call("is_moving"):
		await get_tree().process_frame


## She stops him under the lamp. They stand a little apart and the camera closes in.
func _confront() -> void:
	confronting = true
	_score.call("play", &"gelisah", -10.0, 2.5)
	_fillya.call("face", _player.position.x)
	_world.call("face_player", _fillya.position.x)
	var closer := create_tween().set_parallel().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	closer.tween_property(_camera, "zoom", Vector2(1.45, 1.45), 6.0)
	closer.tween_property(_camera, "offset", Vector2(-GAP / 2.0, 0), 6.0)
	await get_tree().create_timer(1.8, false).timeout
	await _talk([
		"fillya | scared | Berhenti, Rak. Kalau nggak aku omongin sekarang, aku nggak akan pernah berani.",
		"fillya | scared | Waktu tadi kamu bilang mau nganterin aku pulang... kamu tahu apa yang pertama lewat di kepalaku?",
		"raka | | Apa?",
		"fillya | scared | \"Dia cuma cari muka.\"",
		"pause | 1.6",
		"fillya | scared | Kamu, Rak. Satu-satunya orang yang seharian ini ada buat aku. Dan kebaikanmu kedengaran kayak tipuan.",
		"fillya | scared | Itu bukan suaraku. Tapi dia ngomong PAKAI suaraku. Kamu ngerti nggak seremnya?",
		"raka | | Fil...",
		"fillya | angry | Jangan \"Fil\" dulu! Dengerin.",
		"fillya | scared | Ibu mulainya juga begini. Satu pikiran kecil, yang kedengaran masuk akal. Seminggu kemudian dia natap aku kayak natap orang asing.",
		"fillya | scared | Jadi janji sama aku. Kalau suatu pagi aku bangun dan peduli itu kelihatan bodoh di mataku... tinggalin aku.",
		"raka | | Nggak.",
		"fillya | angry | Rak, aku bakal nyakitin kamu. Aku bakal cari kalimat yang paling kamu takutin, dan aku bakal tahu persis di mana nusuknya!",
		"raka | | Ya udah. Tusuk.",
		"fillya | surprised | ...",
		"raka | | Dengar ya. Orang itu nggak hilang pas dia berubah, Fil. Dia hilang pas semua yang di rumah berhenti nyariin dia.",
		"raka | | Ibuku hari ini sujud di depan pipa bocor, Fil. Perempuan paling teliti yang aku kenal. Kamu pikir aku nggak takut?",
		"raka | | Aku takut sampai tanganku dingin dari pagi. Tapi kalau takut itu alasan buat ninggalin orang, berarti dia udah menang di aku juga.",
		"pause | 2.0",
	])
	_score.call("play", &"nangis", -9.0, 3.0)
	await _talk([
		"fillya | scared | Kalau aku teriak nyuruh kamu pergi?",
		"raka | | Aku duduk di depan pagarmu.",
		"fillya | scared | Kalau aku bilang aku benci kamu?",
		"raka | | Aku jawab, \"Iya, sudah makan belum?\"",
		"fillya | scared | Kalau aku lupa siapa aku?",
		"raka | | Aku ceritain. Dari awal. Sampai kamu bosan. Mulai dari anak SD yang ngira lampu neon isinya sirup.",
		"pause | 2.4",
		"fillya | relieved | ...Bodoh.",
		"fillya | relieved | Kamu bodoh banget, Rak.",
		"raka | | Bagus. Berarti kamu masih kesal sama aku pakai suaramu sendiri.",
		"pause | 1.4",
		"fillya | grateful | Besok kita ke Mbah Surya. Kita cari makhluk itu. Dan dia harus balikin Ibuku.",
		"raka | | Ibumu. Ibuku. Semuanya.",
	])
	await get_tree().create_timer(1.6, false).timeout
	_score.call("play", &"harapan", -12.0, 3.0)
	var away := create_tween().set_parallel().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	away.tween_property(_camera, "zoom", Vector2.ONE, 3.0)
	away.tween_property(_camera, "offset", Vector2.ZERO, 3.0)
	await away.finished
	confronting = false


func _exit_tree() -> void:
	if running and is_instance_valid(_player):
		_player.visible = true
		_player.z_index = 0
		_player.modulate = Color.WHITE
		_camera.zoom = Vector2.ONE
		_camera.offset = Vector2.ZERO


func _talk(lines: Array) -> void:
	var data := DialogueData.new()
	data.lines = PackedStringArray(lines)
	await _dialogue.call("play", data)
