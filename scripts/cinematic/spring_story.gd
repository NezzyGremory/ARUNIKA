extends Node2D
## Back from the square, in the rain: half the village has gathered round a hill to fill
## buckets with "blessed water" that is plainly coming out of a burst water main, Ibu among
## them. Runs once, when Raka arrives with "alun_done" and not yet "spring_done", and ends by
## taking him and Fillya up to his room. Its parent holds the hill, the water and the crowd.

const START := &"alun_done"
const DONE := &"spring_done"
const FILLYA := preload("res://scenes/characters/npcs/fillya/fillya.tscn")
const SCORE := preload("res://scripts/cinematic/scene_score.gd")
const ROOM := "res://scenes/areas/raka_house/upper_floor.tscn"
const FLOOR := 192.0
const START_X := 70.0
const LOOK_X := 318.0
const TALK_X := 420.0
const PIPE_PAN := 190.0

var running := false
var told := PackedStringArray()

var _checked := false
var _world: Node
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


func _run() -> void:
	running = true
	_score = SCORE.new()
	_score.name = "Musik"
	add_child(_score)
	_score.call("play", &"badai", -11.0, 1.5)
	var area := get_parent().get_parent()
	var scene := get_parent() as CanvasItem
	scene.visible = true
	for group: String in ["NPCs", "Walkers", "Dogs"]:
		var node := area.get_node_or_null(group)
		if node:
			(node as CanvasItem).visible = false
			node.process_mode = Node.PROCESS_MODE_DISABLED
	var chatter := area.get_node_or_null("Chatter")
	if chatter:
		chatter.call("hush")
		(chatter as CanvasItem).visible = false
		chatter.process_mode = Node.PROCESS_MODE_DISABLED
	# A low, heavy sky: the blue and the white of the clouds go to slate.
	for layer: Array in [["Sky", Color(0.3, 0.33, 0.42)], ["Clouds", Color(0.33, 0.35, 0.43)], ["Far", Color(0.55, 0.58, 0.66)]]:
		(area.get_node("Background/" + layer[0]) as CanvasItem).modulate = layer[1]
	var weather := get_tree().get_first_node_in_group(&"weather")
	weather.call("change", &"heavy_rain", true)
	weather.set("cover", 1.0)
	weather.set("rain", 1.0)
	weather.set("wetness", 1.0)
	var time := _world.get_node("WorldTime")
	time.call("set_time", 9, 5)
	time.call("pause")
	_world.call("hold", true)
	var player := get_tree().get_first_node_in_group(&"player") as Node2D
	var camera := player.get_node("Camera2D") as Camera2D
	player.position.x = START_X
	camera.reset_smoothing()
	_fillya = FILLYA.instantiate() as Node2D
	_fillya.name = "Fillya"
	add_child(_fillya)
	_fillya.position = Vector2(START_X - 34.0, FLOOR)
	_fillya.call("direct", true)
	_dialogue = get_node("../Dialogue")
	var mother := get_node("../Warga/Ibu")
	_dialogue.set("speakers", {
		"fillya": {"name": "Fillya", "node": _fillya, "bust": true},
		"ibu": {"name": "Ibu", "node": mother, "head": 11},
		"warga1": {"name": "Bapak-bapak", "node": get_node("../Warga/Warga1"), "head": 11},
		"warga2": {"name": "Ibu-ibu", "node": get_node("../Warga/Warga2"), "head": 11},
	})

	_fillya.call("go_to", LOOK_X - 34.0, true)
	await _world.call("walk_player", LOOK_X, 58.0)
	while _fillya.call("is_moving"):
		await get_tree().process_frame
	await _talk([
		"fillya | surprised | Rak, itu rame banget. Hujan-hujan begini?",
		"raka | | Hampir sekampung kumpul. Itu... Ibuku juga ada di situ.",
		"raka | | Ayo, kita tanya.",
	])
	told.append("lihat")
	_fillya.call("go_to", TALK_X - 34.0, true)
	await _world.call("walk_player", TALK_X, 58.0)
	while _fillya.call("is_moving"):
		await get_tree().process_frame
	mother.call("face", TALK_X)
	await _talk([
		"raka | | Bu, ini ada apa? Kok pada kumpul semua?",
		"ibu | | Rak... ini ajaib, Le. Ada air berkah yang keluar dari bukit ini!",
		"warga1 | | Tadi subuh tiba-tiba nyembur sendiri, Rak. Ini pertanda.",
		"warga2 | | Saya sudah isi tiga ember. Katanya bisa nyembuhin pegal-pegal.",
	])
	create_tween().tween_property(camera, "offset:x", PIPE_PAN, 2.2).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	await get_tree().create_timer(3.6, false).timeout
	told.append("pipa")
	await _talk([
		"raka_batin | | Itu pipa. Besar, biru, retak. Tulisannya P-D-A-M.",
		"fillya | confused | Rak... itu air PDAM yang bocor, kan?",
		"raka | | Bu, itu pipa PDAM. Ada tulisannya. Pipanya pecah.",
		"ibu | | Hush. Jangan ngomong sembarangan. Nanti berkahnya hilang.",
		"warga1 | | Anak sekarang, sekolah tinggi malah nggak percaya keajaiban.",
		"raka | | Tapi tulisannya kelihatan dari sini, Pak...",
		"warga2 | | Tulisan itu kan bisa saja kebetulan.",
	])
	create_tween().tween_property(camera, "offset:x", 0.0, 1.6).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	await _world.call("blink", func() -> void:
		time.call("set_time", 9, 40)
		_world.call("notice", "Setengah jam kemudian..."), 0.4)
	await _talk([
		"raka_batin | | Setengah jam aku jelaskan. Tidak satu orang pun mau menoleh ke pipanya.",
		"fillya | scared | Ini sama kayak di alun-alun tadi. Malah lebih parah.",
		"raka | | Udah, Fil. Percuma di sini. Ayo ke rumahku aja, kita bahas di sana.",
	])
	told.append("pergi")
	_world.call("set_flag", DONE)
	_world.call("hold", false)
	running = false
	_world.call_deferred("change_area", ROOM, &"Start")


func _talk(lines: Array) -> void:
	var data := DialogueData.new()
	data.lines = PackedStringArray(lines)
	await _dialogue.call("play", data)
