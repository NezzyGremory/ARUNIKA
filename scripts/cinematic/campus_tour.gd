extends Node2D
## The morning Fillya shows Raka round Universitas Arunika. It runs once, when he arrives
## with the flag "touring_uniru". It is not a cutscene: Raka walks himself and she is a person
## who walks ahead, waits for him at each place and tells him about it once he is beside her.
## If he lags she calls out, in different words, now and then. The only moment that takes
## the controls is the talking itself, and his phone ringing at ten, for his sister.
## Without the flag nothing happens and the campus is only a street.
##
## The scene only directs: she moves by actor.gd, words are in resources/dialogue/uniru.

const DOING := &"touring_uniru"
const DONE := &"toured_uniru"
const SCHOOL := "res://scenes/areas/sekolah/sekolah.tscn"
const FILLYA := preload("res://scenes/characters/npcs/fillya/fillya.tscn")
const DIALOGUE := preload("res://scripts/dialogue/dialogue_player.gd")
const TALKS := "res://resources/dialogue/uniru/"
const ALARM := preload("res://assets/audio/uniru/alarm.wav")
const FLOOR := 192.0
const RUN := 96.0
## How far ahead of him she stands at a place, and how far ahead of him she ever gets.
const AHEAD := 34.0
const LEASH := 100.0
## Close enough to talk, and far enough to be called back.
const NEAR := 64.0
const FAR := 90.0
## How long he must lag before she calls, and the pause between two calls.
const FIRST_CALL := 5.0
const CALL_EVERY := Vector2(7.0, 10.0)
const BEGINS := 250.0
## Where she waits for him, and what is said there.
const STOPS := [[300.0, "datang"], [530.0, "gedung"], [612.0, "gerbang"], [1096.0, "peta"], [1340.0, "garka"]]
## What she says when he stays behind.
const CALLS := [
	"Raka, lama banget sih!",
	"Ayo dong, jalannya jangan lelet gitu.",
	"Hei, ketinggalan terus. Sini!",
	"Raka? Masih di situ?",
	"Nanti kesiangan, lho. Ayo!",
	"Sini, sedikit lagi sampai.",
	"Kamu jalannya pelan banget, ya.",
	"Aku tungguin, tapi jangan kelamaan.",
]
## The hour she brings him, and the hour his sister comes out. The clock goes from one to the
## other as they walk.
const ARRIVE := 8 * 60 + 40
const SCHOOL_OUT := 10 * 60
## Minutes of the world a second, while it catches up.
const CLOCK_SPEED := 5.0

## For the tests and anyone curious how far it has got.
var running := false
var ringing := false
var card_up := false
## The places she has told him of, how far apart they stood when she began, and how often she called.
var told := PackedStringArray()
var told_from: Array[float] = []
var calls := 0

var _checked := false
var _fillya: Node2D
var _dialogue: Node
var _layer: CanvasLayer
var _random := RandomNumberGenerator.new()
var _last_call := -1
var _lag := 0.0
var _until := FIRST_CALL
var _bubble: Node2D
var _bubble_left := 0.0
var _clock_goal := float(ARRIVE)


func _process(_delta: float) -> void:
	var world := get_tree().get_first_node_in_group(&"world")
	if world == null:
		return
	if not _checked:
		_checked = true
		if world.call("has_flag", DOING):
			_set_up(world)
	if _fillya and not running and not bool(world.get("is_transitioning")):
		running = true
		_play(world)


## Both are where they start before the screen opens.
func _set_up(world: Node) -> void:
	_random.randomize()
	_fillya = FILLYA.instantiate() as Node2D
	_fillya.name = "Fillya"
	add_child(_fillya)
	_fillya.position = Vector2(BEGINS + AHEAD, FLOOR)
	_fillya.call("direct", true)
	_fillya.call("face", BEGINS)
	_dialogue = DIALOGUE.new()
	add_child(_dialogue)
	_dialogue.set("speakers", {"fillya": {"name": "Fillya", "node": _fillya, "bust": true}})
	_raka().position.x = BEGINS
	# Passers-by would stand in front of the two while they talk.
	var passing := get_node_or_null("../Walkers") as CanvasItem
	if passing:
		passing.visible = false
		passing.process_mode = Node.PROCESS_MODE_DISABLED
	var time := world.get_node("WorldTime")
	if float(time.get("minutes")) < ARRIVE:
		time.set("minutes", float(ARRIVE))


func _play(world: Node) -> void:
	var time := world.get_node("WorldTime")
	# The clock is kept by the tour: it reaches ten when the last place has been shown.
	time.call("pause")
	for i in STOPS.size():
		await _lead_to(world, i)
		await _tell(world, i)
	while float(time.get("minutes")) < SCHOOL_OUT:
		_keep_time(time, get_physics_process_delta_time())
		await get_tree().physics_frame
	world.call("hold", true)
	await _wait(0.3)
	await _alarm(world, time)
	await _say("pamit")
	await _leave(world, time)


## She goes to the place and waits for him there, never more than LEASH ahead of him. Returns
## once she is at the place and he is beside her.
func _lead_to(world: Node, index: int) -> void:
	var goal: float = STOPS[index][0] + AHEAD
	_lag = 0.0
	_until = FIRST_CALL
	_fillya.set("mood", &"normal")
	while true:
		var delta := get_physics_process_delta_time()
		var raka := _raka().position.x
		var target := minf(goal, raka + LEASH)
		var at := _fillya.position.x
		if absf(target - at) > 1.0:
			if not _fillya.call("is_moving") or absf(float(_fillya.get("_goal")) - target) > 1.0:
				_fillya.call("go_to", target)
		elif _fillya.call("is_moving"):
			pass
		else:
			_fillya.call("face", raka)
		_keep_time(world.get_node("WorldTime"), delta)
		var gap := absf(raka - _fillya.position.x)
		if absf(_fillya.position.x - goal) <= 1.0 and gap <= NEAR:
			return
		_watch_for_lag(gap, delta)
		await get_tree().physics_frame


## The clock follows how many places have been shown.
func _keep_time(time: Node, delta: float) -> void:
	_clock_goal = ARRIVE + float(SCHOOL_OUT - ARRIVE) * float(told.size()) / float(STOPS.size())
	var now := float(time.get("minutes"))
	if now < _clock_goal:
		time.set("minutes", minf(now + CLOCK_SPEED * delta, _clock_goal))


## She is cross for a moment now and then while he stays behind, and never twice the same.
func _watch_for_lag(gap: float, delta: float) -> void:
	if _bubble:
		_bubble_left -= delta
		if _bubble_left <= 0.0:
			_drop_bubble()
			_fillya.set("mood", &"normal")
			if not _fillya.call("is_moving"):
				_fillya.call("act", &"idle")
	if gap <= FAR:
		_lag = 0.0
		_until = FIRST_CALL
		return
	_lag += delta
	if _lag < _until:
		return
	_lag = 0.0
	_until = _random.randf_range(CALL_EVERY.x, CALL_EVERY.y)
	_call_out()


func _call_out() -> void:
	var pick := _random.randi_range(0, CALLS.size() - 1)
	if pick == _last_call:
		pick = (pick + 1) % CALLS.size()
	_last_call = pick
	calls += 1
	_fillya.call("face", _raka().position.x)
	_fillya.set("mood", &"annoyed")
	if not _fillya.call("is_moving"):
		_fillya.call("speak", true)
	_say_aloud(CALLS[pick])


## A speech bubble over her, like the ones people have on the street.
func _say_aloud(line: String) -> void:
	_drop_bubble()
	_bubble = Node2D.new()
	_bubble.add_to_group(&"call_out")
	var box := PanelContainer.new()
	box.add_theme_stylebox_override("panel", PixelStyle.box("bubble", 4, Vector4(5, 2, 5, 3)))
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var text := PixelStyle.text(Label.new(), PixelStyle.INK, false)
	text.text = line
	text.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var width := text.get_theme_font("font").get_string_size(line, HORIZONTAL_ALIGNMENT_LEFT, -1, 10).x
	if width > 96.0:
		text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	text.custom_minimum_size.x = minf(width, 96.0)
	box.add_child(text)
	_bubble.add_child(box)
	_bubble.position = Vector2(roundf(_fillya.position.x), FLOOR - 56.0)
	_bubble.z_index = 20
	add_child(_bubble)
	var place := func() -> void: box.position = Vector2(-roundf(box.size.x / 2.0), -box.size.y)
	box.resized.connect(place)
	place.call()
	_bubble_left = 2.6


func _drop_bubble() -> void:
	if _bubble:
		_bubble.queue_free()
		_bubble = null


## She tells him of the place, with the controls his for the length of it only.
func _tell(world: Node, index: int) -> void:
	_drop_bubble()
	told_from.append(absf(_raka().position.x - _fillya.position.x))
	world.call("hold", true)
	world.call("face_player", _fillya.position.x)
	_fillya.call("face", _raka().position.x)
	await _say(STOPS[index][1])
	told.append(STOPS[index][1])
	world.call("hold", false)


func _say(talk: String) -> void:
	await _dialogue.call("play", load(TALKS + talk + ".tres"))


## His phone, over everything, until he stops it.
func _alarm(world: Node, time: Node) -> void:
	if float(time.get("minutes")) < SCHOOL_OUT:
		time.set("minutes", float(SCHOOL_OUT))
	world.get_node("HUD").call("show_time", time.call("hour"), time.call("minute"))
	var sound := AudioStreamPlayer.new()
	sound.name = "Alarm"
	sound.stream = preload("res://scripts/world/area_audio.gd").looped(ALARM)
	sound.volume_db = -10.0
	sound.bus = &"SFX" if AudioServer.get_bus_index(&"SFX") >= 0 else &"Master"
	add_child(sound)
	sound.play()
	var card := _card()
	var shake := create_tween().set_loops()
	for x: float in [129.0, 133.0, 131.0]:
		shake.tween_property(card, "position:x", x, 0.05)
	shake.tween_interval(0.3)
	_drop_bubble()
	_fillya.set("mood", &"surprised")
	_fillya.call("act", &"react")
	ringing = true
	await _press()
	ringing = false
	shake.kill()
	card.queue_free()
	sound.stop()


func _card() -> Control:
	var card := Panel.new()
	card.name = "Phone"
	card.add_theme_stylebox_override("panel", PixelStyle.box("panel", 5))
	card.position = Vector2(131, 44)
	card.size = Vector2(164, 78)
	_top().add_child(card)
	for spec: Array in [["ALARM", 7.0, PixelStyle.CREAM, 1], ["10.00", 19.0, PixelStyle.GOLD, 2],
			["Jemput Adik di sekolah", 45.0, PixelStyle.CREAM, 1], ["E - Matikan", 61.0, Color("a8e0e0"), 1]]:
		var line := PixelStyle.text(Label.new(), spec[2])
		line.text = spec[0]
		line.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		line.scale = Vector2.ONE * spec[3]
		line.size = Vector2(164.0 / spec[3], 12)
		line.position = Vector2(0, spec[1])
		card.add_child(line)
	return card


## He runs back the way the school lies; then the story stops here for now.
func _leave(world: Node, time: Node) -> void:
	_fillya.set("mood", &"happy")
	await world.call("walk_player", _raka().position.x - 230.0, RUN)
	world.call("face_player", _fillya.position.x)
	await _wait(0.4)
	var black := ColorRect.new()
	black.color = Color(0, 0, 0, 0)
	black.size = Vector2(426, 240)
	_top().add_child(black)
	var fade := create_tween()
	fade.tween_property(black, "color:a", 1.0, 0.8)
	await fade.finished
	for spec: Array in [["Sementara itu...", 104.0, PixelStyle.GOLD], ["Di depan sekolah", 120.0, PixelStyle.CREAM], ["E - Lanjut", 200.0, Color("a8e0e0")]]:
		var line := PixelStyle.text(Label.new(), spec[2])
		line.text = spec[0]
		line.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		line.size = Vector2(426, 12)
		line.position = Vector2(0, spec[1])
		black.add_child(line)
	card_up = true
	# Long enough to read, however fast the key is hit.
	await _wait(1.5)
	await _press()
	card_up = false
	# The card stays over the change of area, and outlives the campus it belongs to.
	var over := _layer
	_layer = null
	over.reparent(world)
	world.call("set_flag", DONE)
	world.call("clear_flag", DOING)
	world.get_node("HUD").set("visible", true)
	world.call("hold", false)
	time.call("resume")
	# The card stays black through the change of area; the pickup scene lifts it itself, on
	# the sister, so there is one dark moment and not two. If nothing lifts it, it goes.
	over.name = "PickupCover"
	var lift := over.create_tween()
	lift.tween_interval(8.0)
	lift.tween_property(black, "modulate:a", 0.0, 0.5)
	lift.tween_callback(over.queue_free)
	world.call("change_area", SCHOOL, &"FromGang")


## A layer above the game's own screens.
func _top() -> CanvasLayer:
	if _layer == null:
		_layer = CanvasLayer.new()
		_layer.layer = 30
		add_child(_layer)
	return _layer


## A press of its own: a key still down from the last line does not count.
func _press() -> void:
	var held := true
	while held or not Input.is_action_pressed("interact"):
		held = held and Input.is_action_pressed("interact")
		await get_tree().process_frame


func _raka() -> Node2D:
	return get_tree().get_first_node_in_group(&"player") as Node2D


func _wait(seconds: float) -> void:
	await get_tree().create_timer(seconds, false).timeout
