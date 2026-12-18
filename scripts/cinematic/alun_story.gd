extends Node2D
## The morning at Aloen Aloen Arunika, after the call. It runs once, when Raka arrives with the
## flag "morning_call_done" and not yet "alun_done". Fillya is waiting; they walk the square
## together and Raka is free all the while. When he comes near the stage, a travelling carnival's
## show begins, and the square slowly changes: the light, the music, the way people talk, and
## small ugly things that happen around them. Then a car drives over a freshly poured road.
## The scene only directs: people move by actor.gd, words are written here, the world is the
## area's own. Without the flag nothing happens and the square is only a square.

const START := &"morning_call_done"
const DONE := &"alun_done"
const FILLYA := preload("res://scenes/characters/npcs/fillya/fillya.tscn")
const DIALOGUE_DATA := preload("res://scripts/dialogue/dialogue_data.gd")
const LOOPED := preload("res://scripts/world/area_audio.gd")
const CALM := preload("res://resources/atmosphere/alun_pagi.tres")
const CARNIVAL := preload("res://resources/atmosphere/alun_karnaval.tres")
const FLOOR := 192.0
const VILLAGE := "res://scenes/areas/desa_pendek/desa_pendek.tscn"
const START_X := 74.0
const FILLYA_X := 176.0
const BESIDE := 30.0
const LAG := 46.0
const STAGE_X := 1580.0
const WET_FROM := 1990.0
const WET_TO := 2118.0
## Where he is when the music is first heard, when the show begins, and when he is close.
const HEARD_X := 760.0
const SHOW_X := 1220.0
const CLOSE_X := 1400.0
const ROAD_X := 1790.0
const CLOCK := Vector2i(6, 10)
const REMARK_EVERY := Vector2(13.0, 22.0)
const EVENT_GAP := 18.0

const CALM_REMARKS := [
	"Bunganya lagi mekar semua, ya.",
	"Udara segini paling enak buat lari.",
	"Tuh, ada yang jualan bakso. Pagi-pagi!",
	"Dari kecil aku suka lari-larian di lapangan ini.",
	"Lihat tugunya, Rak. Bersih banget kena cahaya pagi.",
]
const UNEASY_REMARKS := [
	"Rak... kok orang-orangnya diam semua, ya?",
	"Perasaanku aja, atau memang jadi dingin?",
	"Musiknya... kok makin aneh, ya.",
	"Dari tadi aku nggak lihat ada yang senyum beneran.",
]
## Things that happen around him once the show is over: [name, x, who, lines, what].
const EVENTS := [
	["Pertengkaran", 640.0, ["PengunjungA", "PengunjungB"], ["Minggir! Kamu nyenggol saya!", "Cuma kesenggol dikit, Pak!", "Dikit-dikit! Nggak sopan!", "Ya sudah, Bapak yang lebih dulu."], ""],
	["Pembeli", 470.0, ["PembeliBakso", "PenjualBakso"], ["Segini aja isinya? Murah banget.", "Baksonya penuh, Mas. Ini sudah pas.", "Ah, kampungan. Ngasih segini aja bangga.", "..."], ""],
	["Sampah", 780.0, ["PemudaSampah"], ["Ah, nanti juga ada yang bersihin."], "litter"],
	["Bangku", 870.0, ["PemudaMotor2"], ["Bangku jelek begini, mending dirusak sekalian."], "bench"],
	["TidakPeduli", 1130.0, ["IbuBelanja", "BapakLewat"], ["Mas, tolong, belanjaan saya jatuh. Bisa bantu ambil?", "Bukan urusan saya, Bu.", "Cuma sebentar, Mas...", "Ngapain peduli? Urus saja sendiri."], ""],
]
const EVENT_REACTIONS := [
	"Barusan itu... gara-gara apa coba?",
	"Aneh. Orang-orang gampang banget marah.",
	"Itu nggak bener, Rak. Masa dibiarin?",
	"Kok... tega banget, ya?",
	"Dan nggak ada yang menegur sama sekali.",
]

## How strange the square is: 0 as it was, 3 as it ends this morning.
var phase := 0
## 0 nothing yet, 1 the music is heard, 2 the show is on, 3 it is over.
var show_step := 0
var running := false
var car_done := false
var events_done := 0
var told := PackedStringArray()

var _checked := false
var _fillya: Node2D
var _dialogue: Node
var _world: Node
var _area: Node
var _busy := true
var _walking := false
var _remark_in := 12.0
var _last_remark := -1
var _event_in := 8.0
var _next_event := 0
var _strange := 0.0
var _show_time := 0.0
var _festival: AudioStreamPlayer2D
var _eerie: AudioStreamPlayer2D
var _car_node: Node2D
var _marks: Array = []
var _random := RandomNumberGenerator.new()


func _process(delta: float) -> void:
	_world = get_tree().get_first_node_in_group(&"world")
	if _world == null or bool(_world.get("is_transitioning")):
		return
	if not _checked:
		_checked = true
		if _world.call("has_flag", START) and not _world.call("has_flag", DONE):
			_begin()
		return
	if not running:
		return
	var player := get_tree().get_first_node_in_group(&"player") as Node2D
	if player == null:
		return
	if _busy:
		return
	_follow(player, delta)
	_direct(player, delta)


func _begin() -> void:
	_random.randomize()
	_area = get_parent()
	_dialogue = get_node("../Dialogue")
	_fillya = FILLYA.instantiate() as Node2D
	_fillya.name = "Fillya"
	add_child(_fillya)
	_fillya.position = Vector2(FILLYA_X, FLOOR)
	_fillya.call("direct", true)
	_fillya.call("face", START_X)
	_dialogue.set("speakers", {
		"fillya": {"name": "Fillya", "node": _fillya, "bust": true},
		"pekerja": {"name": "Pekerja", "node": get_node("../Pekerja/Pekerja1"), "head": 8},
		"sopir": {"name": "Pengemudi", "node": get_node("../Pekerja/Sopir"), "head": 8},
	})
	var player := get_tree().get_first_node_in_group(&"player") as Node2D
	_fillya.add_to_group(&"litter_movers")
	player.add_to_group(&"litter_movers")
	player.position.x = START_X
	var time := _world.get_node("WorldTime")
	time.call("set_time", CLOCK.x, CLOCK.y)
	time.call("pause")
	_make_sound()
	running = true
	_intro()


func _exit_tree() -> void:
	if running and is_inside_tree():
		var world := get_tree().get_first_node_in_group(&"world")
		if world:
			world.get_node("WorldTime").call("resume")


# --- the beats ------------------------------------------------------------------

func _intro() -> void:
	_busy = true
	_world.call("hold", true)
	await get_tree().create_timer(0.6, false).timeout
	_fillya.call("face", START_X)
	_fillya.call("act", &"idle")
	await _talk([
		"fillya | happy | Raka! Sini, sini! Akhirnya datang juga.",
		"raka | | Maaf, maaf. Semalam ketiduran di depan komputer lagi.",
		"fillya | annoyed | Ketahuan. Tapi ya sudahlah. Lihat deh, alun-alun jam segini cantik banget.",
		"raka | | Iya... Udaranya adem. Bunganya juga lagi mekar semua.",
		"fillya | normal | Di kota kecil kayak gini alun-alun itu pusatnya. Dari dulu orang ketemu, olahraga, jajan, semuanya di sini.",
		"fillya | happy | Yuk, keliling dulu. Kalau ada yang menarik, kita lihat bareng.",
	])
	_world.call("mission", "Aloen Aloen Arunika", "Jalan-jalan dulu bersama Fillya. Lihat tugu, taman, dan kios.")
	_world.call("hold", false)
	told.append("masuk")
	_busy = false


func _direct(player: Node2D, delta: float) -> void:
	var x := player.position.x
	match show_step:
		0:
			if x >= HEARD_X:
				_heard()
		1:
			_swell(x)
			if x >= SHOW_X:
				_show()
		2:
			_swell(x)
			_show_time += delta
			if x >= CLOSE_X and _show_time > 8.0:
				_finale()
		_:
			_swell(x)
			_events(player, delta)
			if phase >= 1 and not car_done and x >= ROAD_X:
				_car()
	_remark(delta)


## Far off, a festival tune.
func _heard() -> void:
	show_step = 1
	_busy = true
	_world.call("hold", true)
	_festival.play()
	create_tween().tween_property(_festival, "volume_db", -16.0, 5.0)
	await _talk([
		"fillya | surprised | Dengar nggak? Kayak ada musik dari ujung lapangan.",
		"raka | | Iya. Meriah, tapi... agak lain nadanya.",
		"fillya | happy | Ayo lihat! Kayaknya ada pertunjukan.",
	])
	_world.call("mission", "Aloen Aloen Arunika", "Ada pertunjukan di ujung lapangan. Dekati panggungnya.")
	told.append("dengar")
	_world.call("hold", false)
	_busy = false


## The troupe is on the stage, and the people have come.
func _show() -> void:
	show_step = 2
	_busy = true
	_world.call("hold", true)
	var crowd := _area.get_node("Kerumunan") as CanvasItem
	crowd.modulate.a = 0.0
	crowd.visible = true
	var cast := _area.get_node("Penampil") as CanvasItem
	cast.modulate.a = 0.0
	cast.visible = true
	for performer in _area.get_node("Penampil").get_children():
		performer.call("act", &"act")
	var lights := create_tween().set_parallel()
	lights.tween_property(crowd, "modulate:a", 1.0, 2.5)
	lights.tween_property(cast, "modulate:a", 1.0, 2.0)
	lights.tween_property(_area.get_node("Karnaval/PanggungHidup"), "modulate:a", 1.0, 2.5)
	lights.tween_property(_area.get_node("Karnaval/Cahaya"), "modulate:a", 1.0, 2.5)
	lights.tween_property(_area.get_node("Karnaval/KabutPanggung"), "modulate:a", 1.0, 4.0)
	lights.tween_property(_festival, "volume_db", -9.0, 3.0)
	_blend(0.35, 4.0)
	await get_tree().create_timer(2.4, false).timeout
	await _talk([
		"raka | | Lho... ini pertunjukan apaan?",
		"fillya | confused | Entahlah. Kok orang-orang pada suka, ya?",
		"raka | | Aneh banget. Kok malah pada takjub?",
		"fillya | normal | Kostumnya... niat banget. Tapi kok ngeliatnya jadi nggak enak ya.",
	])
	_world.call("mission", "Aloen Aloen Arunika", "Lihat pertunjukan dari dekat. Perhatikan reaksi penonton.")
	told.append("pertunjukan")
	_world.call("hold", false)
	_busy = false


func _finale() -> void:
	show_step = 3
	_busy = true
	_world.call("hold", true)
	var applause := AudioStreamPlayer.new()
	applause.stream = load("res://assets/audio/alun/tepuk.wav") as AudioStream
	applause.volume_db = -8.0
	applause.bus = _bus()
	add_child(applause)
	applause.play()
	for person in _area.get_node("Kerumunan").get_children():
		person.call("act", &"act")
	_eerie.play()
	create_tween().tween_property(_eerie, "volume_db", -22.0, 6.0)
	_blend(0.6, 5.0)
	await get_tree().create_timer(2.5, false).timeout
	await _talk([
		"raka | | Dari tadi mereka diam aja liatin panggung. Tepuk tangannya juga barengan banget.",
		"fillya | confused | Hm... iya ya. Kayak nggak ada yang pegang pikirannya sendiri.",
		"fillya | normal | Udahlah. Kita jalan lagi. Siapa tahu cuma perasaanku.",
	])
	phase = 1
	_apply_strange()
	_world.call("mission", "Aloen Aloen Arunika", "Orang-orang mulai bicara aneh. Perhatikan sekitar dan ajak mereka bicara.")
	told.append("selesai")
	_world.call("hold", false)
	applause.queue_free()
	_event_in = 6.0
	_busy = false


## The small things that happen in the square, one after another, each only once.
func _events(player: Node2D, delta: float) -> void:
	if _next_event >= EVENTS.size() or _chatting():
		return
	_event_in -= delta
	if _event_in > 0.0:
		return
	var spec: Array = EVENTS[_next_event]
	if absf(player.position.x - float(spec[1])) > 230.0:
		return
	_next_event += 1
	_event_in = EVENT_GAP
	_play_event(spec)


func _chatting() -> bool:
	var chatter := _area.get_node_or_null("Chatter")
	return chatter != null and bool(chatter.call("is_talking"))


func _play_event(spec: Array) -> void:
	var who: Array = []
	for node_name: String in spec[2]:
		var node := _area.get_node_or_null("Pemeran/" + node_name)
		if node == null:
			node = _area.get_node_or_null("NPCs/" + node_name)
		if node:
			who.append(node)
	if who.is_empty():
		return
	var chatter := _area.get_node("Chatter")
	chatter.call("talk", who, spec[3])
	match String(spec[4]):
		"litter":
			_litter(who[0] as Node2D)
		"bench":
			_bench(who[0] as Node2D)
	events_done += 1
	if events_done >= 1:
		phase = maxi(phase, 2)
		_blend(0.8, 6.0)
		_apply_strange()
	var reaction: String = EVENT_REACTIONS[clampi(events_done - 1, 0, EVENT_REACTIONS.size() - 1)]
	await get_tree().create_timer(3.0 * float(spec[3].size()) + 1.0, false).timeout
	if is_instance_valid(_fillya) and not _busy:
		chatter.call("remark", _fillya, reaction)


func _litter(person: Node2D) -> void:
	var trash := RigidBody2D.new()
	trash.name = "Sampah%d" % events_done
	trash.set_script(load("res://scripts/world/litter_piece.gd"))
	trash.set("slice_texture", load("res://assets/environments/alun_alun/exports/alun.png"))
	trash.set("region", _slice_rect("sampah_botol"))
	trash.position = Vector2(person.position.x + 12.0, FLOOR - 26.0)
	trash.z_index = -1
	_area.add_child(trash)
	trash.linear_velocity = Vector2(18.0, -40.0)
	trash.angular_velocity = 6.0


func _bench(person: Node2D) -> void:
	var seat := _area.get_node_or_null("Bangku/Bangku880") as Node2D
	if seat == null:
		return
	var tween := create_tween()
	tween.tween_interval(3.5)
	tween.tween_property(seat, "rotation", -0.22, 0.25)
	tween.parallel().tween_property(seat, "position:x", seat.position.x - 6.0, 0.25)


## The car's place on the road; the strips of its tyre marks it has passed over appear.
func _car_at(x: float) -> void:
	_car_node.position.x = x
	for strip: Node2D in _marks:
		if strip.position.x + 10.0 >= x - 20.0 and strip.position.x <= x + 40.0:
			strip.visible = true


func _splash_workers(worker1: Node2D, worker2: Node2D) -> void:
	for worker: Node2D in [worker1, worker2]:
		var splash := Sprite2D.new()
		splash.name = "CipratanCor"
		splash.texture = load("res://assets/generated/alun_cor_splash.png") as Texture2D
		splash.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		splash.position = Vector2(worker.position.x, 176.0)
		splash.scale = Vector2(0.18, 0.18)
		splash.z_index = 5
		_area.add_child(splash)
		var spray := create_tween().set_parallel(true)
		spray.tween_property(splash, "scale", Vector2(0.72, 0.72), 0.28).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		spray.tween_property(splash, "position:y", 158.0, 0.32).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		spray.chain().tween_property(splash, "modulate:a", 0.0, 0.45)
		var recoil := create_tween()
		recoil.tween_property(worker, "position:y", worker.position.y - 7.0, 0.12).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		recoil.tween_property(worker, "position:y", 191.0, 0.32).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)
		spray.finished.connect(splash.queue_free)


func _slice_rect(slice: String) -> Rect2:
	var data: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://assets/environments/alun_alun/exports/alun.json"))
	for entry: Dictionary in data["meta"]["slices"]:
		if entry["name"] == slice:
			var box: Dictionary = entry["keys"][0]["bounds"]
			return Rect2(box["x"], box["y"], box["w"], box["h"])
	return Rect2()


# --- the car on the new road ----------------------------------------------------

func _car() -> void:
	car_done = true
	_busy = true
	_world.call("hold", true)
	_area.get_node("Chatter").call("hush")
	var player := get_tree().get_first_node_in_group(&"player") as Node2D
	var camera := player.get_node("Camera2D") as Camera2D
	await _world.call("walk_player", 1860.0, 70.0)
	_fillya.call("go_to", 1812.0)
	while _fillya.call("is_moving"):
		await get_tree().process_frame
	_fillya.call("face", 2050.0)
	_world.call("face_player", 2050.0)
	# The camera looks past him, to the new concrete.
	create_tween().tween_property(camera, "offset:x", 112.0, 1.4).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	var worker1 := _area.get_node("Pekerja/Pekerja1")
	var worker2 := _area.get_node("Pekerja/Pekerja2")
	var chatter := _area.get_node("Chatter")
	await get_tree().create_timer(1.6, false).timeout
	chatter.call("talk", [worker1, worker2], ["Pelan-pelan ratakan, Mas. Jangan sampai ada yang lewat.", "Papannya sudah dipasang, Pak. Aman."])
	await get_tree().create_timer(6.5, false).timeout
	# The car comes from the right with its lamps on. The crew jump clear of it.
	var car := _area.get_node("MobilDinas") as Node2D
	car.position.x = 2340.0
	car.modulate.a = 1.0
	car.visible = true
	var engine := AudioStreamPlayer2D.new()
	engine.stream = LOOPED.looped(load("res://assets/audio/desa_pendek/truck.wav") as AudioStream)
	engine.volume_db = -10.0
	engine.max_distance = 700.0
	engine.bus = _bus()
	car.add_child(engine)
	engine.play()
	var barrier2 := _area.get_node("Pekerjaan/Barikade2") as Node2D
	var barrier1 := _area.get_node("Pekerjaan/Barikade1") as Node2D
	worker1.call("go_to", 2190.0, true)
	worker2.call("go_to", 2215.0, true)
	chatter.call("talk", [worker1], ["Eh! Pak! Awas, jalannya baru dicor!"])
	var approach := create_tween()
	approach.tween_property(car, "position:x", barrier2.position.x + 34.0, 2.6)
	await approach.finished
	# It pushes the barrier aside and goes over the wet concrete, then pushes the other.
	create_tween().tween_property(barrier2, "rotation", 1.1, 0.4)
	create_tween().tween_property(barrier2, "position:x", barrier2.position.x + 22.0, 0.4)
	_car_node = car
	_marks = _area.get_node("BekasBan").get_children()
	var cross := create_tween()
	cross.tween_method(_car_at, barrier2.position.x + 34.0, barrier1.position.x + 40.0, 3.6)
	await cross.finished
	create_tween().tween_property(barrier1, "rotation", -1.1, 0.4)
	create_tween().tween_property(barrier1, "position:x", barrier1.position.x - 22.0, 0.4)
	_splash_workers(worker1 as Node2D, worker2 as Node2D)
	engine.stop()
	await get_tree().create_timer(0.8, false).timeout
	var driver := _area.get_node("Pekerja/Sopir") as Node2D
	driver.position.x = car.position.x - 86.0
	driver.visible = true
	driver.call("face", worker1.position.x)
	worker1.call("go_to", driver.position.x + 46.0)
	worker2.call("go_to", driver.position.x + 74.0)
	while worker1.call("is_moving") or worker2.call("is_moving"):
		await get_tree().process_frame
	worker1.call("face", driver.position.x)
	worker2.call("face", driver.position.x)
	_fillya.call("face", driver.position.x)
	await _talk([
		"pekerja | | Pak! Jalannya belum kering!",
		"sopir | | Saya cuma lewat sebentar. Minggir dulu!",
		"pekerja | | Ini baru selesai dicor, Pak!",
		"sopir | | Sudah, jangan memperpanjang urusan!",
		"fillya | annoyed | Sudah jelas ada papan peringatannya.",
		"raka | | Kayaknya papan itu cuma dianggap pajangan.",
	])
	# He gets back in and cuts left into the middle of the road, away from the workers and camera.
	driver.visible = false
	engine.play()
	var leave := create_tween().set_parallel(true)
	leave.tween_property(car, "position:x", car.position.x - 430.0, 2.4).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	leave.tween_property(car, "position:y", car.position.y - 34.0, 2.4).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	leave.tween_property(car, "scale", Vector2(0.78, 0.78), 2.4).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	leave.tween_property(car, "rotation", -0.12, 0.65).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	worker1.call("go_to", 2030.0)
	worker2.call("go_to", 2085.0)
	await get_tree().create_timer(2.4, false).timeout
	create_tween().tween_property(camera, "offset:x", 0.0, 1.6).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	await _talk([
		"pekerja | | Hhh... diratakan lagi dari awal.",
		"fillya | scared | Rak... kamu ngerasa nggak? Orang-orang di sini agak beda.",
		"raka | | Iya. Dari tadi omongannya aneh-aneh. Dan nggak ada yang merasa salah.",
		"fillya | normal | Aku nggak tahu kenapa. Tapi mulai pagi ini, perasaanku nggak enak.",
	])
	await _talk([
		"raka | | Fil, mampir dulu ke rumahku, yuk. Kita bahas ini lebih dalam.",
		"fillya | normal | Iya. Aku juga nggak mau mikirin ini sendirian.",
	])
	engine.queue_free()
	car.visible = false
	phase = 3
	_apply_strange()
	_blend(1.0, 6.0)
	told.append("mobil")
	_world.call("set_flag", DONE)
	_world.call("mission", "Aloen Aloen Arunika", "Ada yang tidak beres dengan orang-orang. Cari tahu apa yang berubah.")
	_world.get_node("WorldTime").call("resume")
	_world.call("hold", false)
	_world.call_deferred("change_area", VILLAGE, &"FromSquare")


# --- the people and the light ---------------------------------------------------

## People whose phase has come say their strange lines from then on.
func _apply_strange() -> void:
	for person in _area.get_node("NPCs").get_children():
		if not person.has_meta("strange_phase") or int(person.get_meta("strange_phase")) > phase:
			continue
		var talk := person.get_node_or_null("Talk") as Interactable
		if talk == null:
			continue
		var lines := person.get_meta("strange_lines") as PackedStringArray
		talk.message = lines[0]
		talk.extra_lines = lines.slice(1)
		talk.again_lines = PackedStringArray()
	if is_instance_valid(_eerie) and _eerie.playing:
		create_tween().tween_property(_eerie, "volume_db", -22.0 + 5.0 * float(phase), 4.0)


## Moves the whole look of the square toward the carnival's, gradually.
func _blend(amount: float, seconds: float) -> void:
	var tween := create_tween()
	tween.tween_method(_set_strange, _strange, amount, seconds)


func _set_strange(amount: float) -> void:
	_strange = amount
	var profile := (_area.get("profile") as Resource).duplicate()
	var mixed := CALM.mixed(CARNIVAL, amount)
	for part: StringName in [&"morning", &"afternoon", &"golden", &"night"]:
		profile.set(part, mixed)
	_area.set("profile", profile)
	var director := _world.get_node_or_null("Environment")
	if director:
		director.set("_profile", profile)
		director.set("_dirty", true)


## Louder as he nears the stage.
func _swell(x: float) -> void:
	if not is_instance_valid(_festival) or not _festival.playing:
		return
	_festival.max_distance = 900.0


func _make_sound() -> void:
	_festival = AudioStreamPlayer2D.new()
	_festival.name = "Festival"
	_festival.stream = LOOPED.looped(load("res://assets/audio/alun/karnaval.wav") as AudioStream)
	_festival.position = Vector2(STAGE_X, 150.0)
	_festival.volume_db = -40.0
	_festival.max_distance = 900.0
	_festival.attenuation = 1.2
	_festival.bus = _bus()
	_area.add_child(_festival)
	_eerie = AudioStreamPlayer2D.new()
	_eerie.name = "Ganjil"
	_eerie.stream = LOOPED.looped(load("res://assets/audio/alun/karnaval_ganjil.wav") as AudioStream)
	_eerie.position = Vector2(STAGE_X, 150.0)
	_eerie.volume_db = -40.0
	_eerie.max_distance = 1100.0
	_eerie.attenuation = 1.0
	_eerie.bus = _bus()
	_area.add_child(_eerie)


func _bus() -> StringName:
	return &"SFX" if AudioServer.get_bus_index(&"SFX") >= 0 else &"Master"


# --- Fillya -------------------------------------------------------------------

func _follow(player: Node2D, delta: float) -> void:
	var gap := player.position.x - _fillya.position.x
	if absf(gap) > LAG:
		_walking = true
	elif absf(gap) <= BESIDE:
		_walking = false
	_fillya.call("face", player.position.x)
	if not _walking:
		_fillya.call("act", &"idle")
		return
	var pace := clampf(absf(gap) * 2.2, 40.0, 110.0)
	_fillya.call("act", &"walk", pace / 42.0)
	_fillya.position.x = move_toward(_fillya.position.x, player.position.x - signf(gap) * BESIDE, pace * delta)


func _remark(delta: float) -> void:
	_remark_in -= delta
	if _remark_in > 0.0:
		return
	_remark_in = _random.randf_range(REMARK_EVERY.x, REMARK_EVERY.y)
	var chatter := _area.get_node_or_null("Chatter")
	if chatter == null or bool(chatter.call("is_talking")):
		return
	var pool: Array = UNEASY_REMARKS if phase >= 1 else CALM_REMARKS
	var pick := _random.randi_range(0, pool.size() - 1)
	if pick == _last_remark:
		pick = (pick + 1) % pool.size()
	_last_remark = pick
	chatter.call("remark", _fillya, pool[pick])


func _talk(lines: Array) -> void:
	var data := DIALOGUE_DATA.new() as DialogueData
	data.lines = PackedStringArray(lines)
	await _dialogue.call("play", data)
