extends Node2D
## Gang Kenanga, the morning Raka meets Fillya again. Five young men are blocking a student's
## way; Raka, unsure of himself, knocks over a stack of empty tins, and while the five look
## after the one that rolls off he takes her by the hand to Bu Sri's stall. A stray having
## its breakfast jumps at the noise and goes back to eating. Nobody is hurt. Runs once, after his sister is in school.
##
## The scene only directs: people move by actor.gd, words are in resources/dialogue/scene3.

const DONE := &"met_fillya"
## She has his number, and he has hers.
const NUMBER := &"fillya_number"
## She has shown him round her campus, or is about to.
const TOURED := &"toured_uniru"
const TOURING := &"touring_uniru"
const CAMPUS := "res://scenes/areas/uniru/university_arunika.tscn"
const FLOOR := 192.0
const RAKA_WALK := 45.0
const RAKA_RUN := 96.0
## Nobody hangs about here after this hour.
const DUSK := 17
## Past the edge of the area the five leave by.
const AWAY := 1290.0
## An arm's length: how far behind him she runs with her hand in his.
const BEHIND := 36.0
## Pixels of road in one whole stride of theirs, F.RUN_STRIDE in shared/figure.lua.
const STRIDE := 17.0 / 0.36
## How quickly the two get going and slow down again, in pixels a second each second.
const PICK_UP := 170.0
const SLOW_DOWN := 130.0
## From the middle of him to the tins he reaches for.
const REACH := 40.0
## His acting, in each of the two outfits he can be wearing, with the frames of his own beside it.
const ACTING := {
	"raka_frames": preload("res://resources/characters/raka_adegan_frames.tres"),
	"raka_santai_frames": preload("res://resources/characters/raka_adegan_santai_frames.tres"),
}
const Emote := preload("res://scripts/characters/emote.gd")

@export var trigger_x := 520.0
@export var raka_stops := 560.0
@export var camera_at := 770.0
@export var cans_x := 600.0
## Where the tin that gets away stops.
@export var rolls_to := 985.0
## Where Raka ends up, in front of the stall, with her just behind.
@export var raka_safe := 268.0
## Node names under NPCs, leader first.
@export var gang: PackedStringArray = []
@export var incident: DialogueData
@export var doubt: DialogueData
@export var noise: DialogueData
@export var rescue: DialogueData
@export var search: DialogueData
@export var shout: DialogueData
@export var reunion: DialogueData
@export var invitation: DialogueData
@export var tense: AudioStream
@export var warm: AudioStream
@export var ping: AudioStream

## For the tests and anyone curious how far it has got.
var running := false
var waiting := false
var distracted := false
## She has his hand.
var holding := false

var _checked := false
var _bars: Array[ColorRect] = []
var _tune: AudioStreamPlayer
var _own_frames: SpriteFrames

@onready var _fillya: Node2D = $"../NPCs/Fillya"
@onready var _owner: Node2D = $"../NPCs/BuSri"
@onready var _dog: Node2D = $"../Dogs/Anjing"
@onready var _roller: Sprite2D = $Roller
@onready var _stack: Sprite2D = $Stack
@onready var _loose: Array[Node] = $Loose.get_children()
@onready var _crash: AudioStreamPlayer2D = $Crash
@onready var _puff: CPUParticles2D = $Puff
@onready var _dialogue: Node = $"../Dialogue"


func _process(_delta: float) -> void:
	var world := get_tree().get_first_node_in_group(&"world")
	if world == null:
		return
	if not _checked:
		_checked = true
		_set_up(world)
	if running or not _fillya.visible or world.call("has_flag", DONE) or bool(world.get("is_transitioning")):
		return
	var player := _raka()
	if player.position.x >= trigger_x and (player as Player).is_on_floor() and player.is_physics_processing():
		running = true
		_play(world)


## The six of them are there on this one day, once his sister is at school.
func _set_up(world: Node) -> void:
	var now: bool = world.call("has_flag", &"took_sister") and not world.call("has_flag", DONE) \
			and int(world.get_node("WorldTime").call("hour")) in range(5, DUSK)
	for person in _five() + [_fillya]:
		person.visible = now
		person.call("direct", now)
	_roller.visible = false
	for can: Node2D in _loose:
		can.visible = false
	if world.call("has_flag", NUMBER) and not world.call("has_flag", TOURED) and int(world.get_node("WorldTime").call("hour")) in range(5, DUSK):
		# Still at the stall, with her tea, until the two of them set off.
		_fillya.visible = true
		_fillya.position.x = raka_safe + BEHIND
		_fillya.call("face", raka_safe)
		_offer_the_walk()
	if not now:
		return
	_fillya.call("face", AWAY)
	_fillya.call("act", &"scared", 0.6)
	for man in _five():
		man.call("face", _fillya.position.x)
	_five()[0].call("act", &"laugh", 0.8)
	_five()[2].call("act", &"talk", 0.7)
	_dialogue.set("speakers", {
		"ketua": {"name": "Pemuda bertopi", "node": _five()[0]}, "tudung": {"name": "Pemuda bertudung", "node": _five()[1]},
		"selempang": {"name": "Pemuda bertas", "node": _five()[2]}, "kalung": {"name": "Pemuda berkalung", "node": _five()[3]},
		"abu": {"name": "Pemuda berjaket abu", "node": _five()[4]}, "busri": {"name": "Bu Sri", "node": _owner},
		"cewek": {"name": "Mahasiswi", "node": _fillya}, "dia": {"name": "???", "node": _fillya, "bust": true},
		"fillya": {"name": "Fillya", "node": _fillya, "bust": true},
	})


func _play(world: Node) -> void:
	world.call("hold", true)
	_curtain(world, true)
	_music(tense, -15.0)
	await _raka_goes(raka_stops, RAKA_WALK)
	_act_out(true)

	# What is going on down there.
	_look(camera_at, 1.6)
	await _wait(1.5)
	_fillya.call("act", &"scared", 0.6)
	await _dialogue.call("play", incident)
	# She steps back; the one in front comes after her.
	_fillya.position.x = roundf(_fillya.position.x)
	_back_off(_fillya, -14.0)
	await _wait(0.5)
	_five()[0].call("go_to", _five()[0].position.x - 10.0)
	_five()[1].call("act", &"laugh")
	_five()[3].call("act", &"laugh")
	await _wait(1.1)
	_fillya.call("face", AWAY)
	_fillya.call("act", &"scared")

	# Raka, who does not know what to do, until he sees the tins.
	_look(raka_stops + 60.0, 1.1)
	await _wait(0.8)
	_raka_acts(&"kaget")
	Emote.pop(_raka(), &"seru", 0.9)
	await _wait(1.0)
	_raka_acts(&"gugup")
	Emote.pop(_raka(), &"keringat", 1.6)
	await _wait(0.9)
	_dialogue.connect(&"cue", _on_cue)
	await _dialogue.call("play", doubt)
	_dialogue.disconnect(&"cue", _on_cue)
	await _press(world, "Senggol kaleng kosong")
	await _clatter()
	await _get_away()
	await _they_leave()
	await _meet(world)


func _on_cue(what: String) -> void:
	match what:
		"ragu", "gugup", "sadar", "nekat":
			_raka_acts(StringName(what))
			if what == "sadar":
				Emote.pop(_raka(), &"seru", 0.8)
		"ketik":
			_fillya.call("act", &"ketik")
		"anjing":
			_raka().call("_update_facing", -1.0)
			_raka_acts(&"ragu")
			_look(_dog.position.x + 40.0, 1.0)
		"kaleng":
			_raka().call("_update_facing", 1.0)
			_look(raka_stops + 60.0, 1.0)


## The prompt of any other thing in the world, waiting as long as it takes.
func _press(world: Node, prompt: String) -> void:
	var point := $TinPoint as Interactable
	point.prompt_text = prompt
	world.get_node("InteractionUI").call("set_target", point)
	waiting = true
	# A key still down from the last line does not count.
	var held := true
	while held or not Input.is_action_pressed("interact"):
		held = held and Input.is_action_pressed("interact")
		await get_tree().process_frame
	waiting = false
	world.get_node("InteractionUI").call("set_target", null)


## His hand, the tins, and everybody looking. One of them rolls off down the lane.
func _clatter() -> void:
	_raka().call("_update_facing", 1.0)
	_raka_acts(&"senggol")
	await _wait(0.22)
	_crash.position.x = cans_x
	_crash.play()
	_puff.restart()
	_stack.visible = false
	var n := 0
	for can: Node2D in _loose:
		n += 1
		can.visible = true
		var lands: float = can.position.x + [16.0, 24.0, -9.0, 34.0][n % 4]
		var roll := create_tween().set_parallel()
		roll.tween_property(can, "position:x", lands, 0.7).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		roll.tween_property(can, "position:y", FLOOR + 3.0 + n % 3 * 3, 0.5).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)
		roll.tween_property(can, "rotation", PI / 2.0 * (3 if lands > can.position.x else -3), 0.7)
	_roll_away()
	_dog.call("startle")
	Emote.pop(_dog, &"seru", 0.8, 34.0)
	await _wait(0.35)
	_raka_acts(&"kaget")
	_look(camera_at - 40.0, 1.3)
	# One after another they turn to it, and then after it.
	_fillya.set("mood", &"surprised")
	_fillya.call("act", &"react")
	for man in _five():
		man.call("act", &"react")
		await _wait(0.07)
	Emote.pop(_five()[0], &"seru", 0.8)
	Emote.pop(_five()[3], &"tanya", 1.2)
	while _roller.position.x < _five()[4].position.x + 20.0:
		for man in _five():
			man.call("face", _roller.position.x)
		await get_tree().physics_frame
	distracted = true
	_five()[1].call("act", &"bingung")
	_five()[3].call("act", &"bingung")
	await _dialogue.call("play", noise)
	var ahead := _five()
	ahead.reverse()
	for man in ahead:
		man.call("go_to", man.position.x + 62.0)
		await _wait(0.12)


## In front of everybody's feet, past all five, until it meets the rubbish at the end.
func _roll_away() -> void:
	_roller.visible = true
	_roller.position = Vector2(cans_x + 14.0, FLOOR + 12.0)
	var far := rolls_to - _roller.position.x
	var roll := create_tween()
	roll.tween_method(func(t: float) -> void:
		_roller.position.x = roundf(cans_x + 14.0 + far * t)
		# Every quarter turn it knocks on the road.
		_roller.rotation = snappedf(far * t / 8.0, PI / 4.0)
		_roller.position.y = FLOOR + 12.0 - (1.0 if int(far * t / 12.0) % 2 == 0 else 0.0)
		_crash.position.x = _roller.position.x, 0.0, 1.0, 3.2).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)


## He runs to her, holds out his hand, and they go together.
func _get_away() -> void:
	var player := _raka()
	_look(raka_stops + 100.0, 0.9)
	await _raka_goes(_fillya.position.x - BEHIND, RAKA_RUN)
	_fillya.call("face", player.position.x)
	_fillya.call("act", &"react")
	Emote.pop(_fillya, &"seru", 0.9)
	_raka_acts(&"gapai")
	await _wait(0.55)
	await _dialogue.call("play", rescue)
	_fillya.call("direct", true)
	_fillya.call("act", &"raih")
	await _wait(0.4)
	_look(NAN, 1.2)
	await _hand_in_hand(raka_safe)
	player.call("_update_facing", 1.0)
	_raka_acts(&"napas")
	Emote.pop(player, &"hembus", 1.6)
	_fillya.set("mood", &"relieved")
	_fillya.call("act", &"lega")


## The two of them, step for step. Both pictures are chosen by how far they have come, so
## the hands stay together and no foot slides however fast they go.
func _hand_in_hand(goal: float) -> void:
	var player := _raka()
	player.position.x = roundf(player.position.x)
	player.call("_update_facing", -1.0)
	var his := _raka_sprite()
	var hers := _fillya.get_node("Sprite") as AnimatedSprite2D
	_fillya.call("act", &"gandeng")
	_raka_acts(&"gandeng")
	his.pause()
	hers.pause()
	var count := hers.sprite_frames.get_frame_count(&"gandeng")
	var pace := 0.0
	var gone := 0.0
	holding = true
	while player.position.x != goal:
		var tick := get_physics_process_delta_time()
		var left := absf(goal - player.position.x)
		pace = minf(move_toward(pace, RAKA_RUN, PICK_UP * tick), maxf(sqrt(2.0 * SLOW_DOWN * left), 8.0))
		var was := player.position.x
		player.position.x = move_toward(was, goal, pace * tick)
		_fillya.position.x = player.position.x + BEHIND
		gone += absf(player.position.x - was)
		var step := int(gone / STRIDE * count) % count
		if hers.frame != step:
			hers.frame = step
			his.frame = step
		await get_tree().physics_frame
	holding = false


func _they_leave() -> void:
	await _wait(0.9)
	_look(camera_at + 130.0, 2.0)
	for man in _five():
		man.call("face", raka_safe)
	_five()[2].call("act", &"bingung")
	Emote.pop(_five()[2], &"tanya", 1.4)
	await _wait(1.8)
	await _dialogue.call("play", search)
	_owner.call("face", AWAY)
	_owner.call("act", &"act")
	await _dialogue.call("play", shout)
	await _wait(0.4)
	var last := _five()
	last.reverse()
	for man in last:
		_off(man)
		await _wait(0.16)
	await _wait(1.5)
	_owner.call("act", &"idle")
	_look(NAN, 2.0)
	await _wait(1.4)
	_music(null, 0.0)


func _off(man: Node2D) -> void:
	man.call("go_to", AWAY, true)
	await man.arrived
	man.visible = false


func _meet(world: Node) -> void:
	_fillya.call("face", raka_safe)
	_fillya.call("act", &"lega")
	await _wait(1.4)
	_raka_acts(&"idle")
	_music(warm, -14.0)
	_dialogue.connect(&"line_shown", _on_reunion_line)
	_dialogue.connect(&"cue", _on_cue)
	await _dialogue.call("play", reunion)
	await _swap_numbers(world)
	await _dialogue.call("play", invitation)
	_dialogue.disconnect(&"line_shown", _on_reunion_line)
	_dialogue.disconnect(&"cue", _on_cue)
	_fillya.set("mood", &"normal")
	_fillya.call("act", &"idle")
	_fillya.call("direct", false)
	_act_out(false)
	_offer_the_walk()
	_music(null, 0.0)
	_curtain(world, false)
	world.call("set_flag", DONE)
	world.call("mission", "Diajak ke UNIRU", "Fillya masih menghabiskan es tehnya.")
	# A frame or two later, so the key that closed the last line does not also act.
	await get_tree().physics_frame
	await get_tree().physics_frame
	world.call("hold", false)
	running = false


## Talking to her at the stall is setting off for her campus. Walking away with Esc is not.
func _offer_the_walk() -> void:
	var talk := _fillya.get_node("Talk") as Interactable
	talk.prompt_text = "Berangkat ke kampus"
	talk.message = "Es tehku sudah habis. Berangkat sekarang, yuk!"
	talk.extra_lines = PackedStringArray(["Raka: Ayo. Tunjukkan kampusmu."])
	talk.again_lines = PackedStringArray()
	talk.enabled = true
	if not talk.closed.is_connected(_set_off):
		talk.closed.connect(_set_off)


func _set_off() -> void:
	if Input.is_action_just_pressed("cancel") or not _fillya.visible:
		return
	var world := get_tree().get_first_node_in_group(&"world")
	var interactor := get_tree().get_first_node_in_group(&"interactor") as Interactor
	# Only once both lines have been heard.
	if interactor.line_index() < 1:
		return
	(_fillya.get_node("Talk") as Interactable).enabled = false
	world.call("set_flag", TOURING)
	world.call("change_area", CAMPUS, &"Start")


## Her message is there before he has his phone out; the player reads it and puts it away.
func _swap_numbers(world: Node) -> void:
	world.call("set_flag", NUMBER)
	var chime := AudioStreamPlayer.new()
	chime.stream = ping
	chime.volume_db = -12.0
	chime.bus = &"SFX" if AudioServer.get_bus_index(&"SFX") >= 0 else &"Master"
	add_child(chime)
	chime.finished.connect(chime.queue_free)
	chime.play()
	_raka_acts(&"fidget")
	await _wait(1.2)
	await world.get_node("Inventory").call("show_phone")
	_raka_acts(&"idle")
	await _wait(0.3)


## Small movements under the words. Her own come with her moods, in fillya.gd.
func _on_reunion_line(who: String, text: String) -> void:
	if who == "dia" and text.begins_with("Eh"):
		Emote.pop(_fillya, &"seru", 0.9)
	elif who == "dia" and "nggak kenal" in text:
		Emote.pop(_fillya, &"tanya", 1.1)
	elif who == "fillya" and "Matematika" in text:
		_fillya.call("act", &"glasses")
	elif who == "raka" and text.begins_with("FILLYA"):
		_raka_acts(&"kaget")
		Emote.pop(_raka(), &"seru", 0.9)
		return
	elif who == "raka" and "pernah ketemu" in text:
		_raka_acts(&"gugup")
		return
	if who != "raka_batin":
		_raka_acts(&"idle")


## Walks backwards, still facing them.
func _back_off(person: Node2D, by: float) -> void:
	person.call("act", &"walk", -absf(by) / 0.8 / 42.0)
	var step := create_tween()
	step.tween_property(person, "position:x", person.position.x + by, 0.8)
	step.tween_callback(person.call.bind("act", &"scared"))


func _raka() -> Node2D:
	return get_tree().get_first_node_in_group(&"player") as Node2D


func _raka_sprite() -> AnimatedSprite2D:
	return _raka().get_node("AnimatedSprite2D") as AnimatedSprite2D


## Lends him the frames he acts with in the clothes he wears, which hold his ordinary ones as
## well, and takes them back afterwards.
func _act_out(on: bool) -> void:
	var sprite := _raka_sprite()
	if on and _own_frames == null:
		_own_frames = sprite.sprite_frames
		# Whatever he has on goes into the scene with him; an unknown outfit keeps its own frames.
		sprite.sprite_frames = ACTING.get(_own_frames.resource_path.get_file().get_basename(), _own_frames)
	elif not on and _own_frames:
		sprite.sprite_frames = _own_frames
		_own_frames = null
	sprite.play(&"idle")


func _raka_acts(animation: StringName) -> void:
	var sprite := _raka_sprite()
	if sprite.animation != animation or not sprite.is_playing():
		sprite.play(animation)


func _raka_goes(x: float, pace: float) -> void:
	await get_tree().get_first_node_in_group(&"world").call("walk_player", x, pace)


## Slides the view to x, or back to Raka for NAN.
func _look(x: float, seconds: float) -> void:
	var player := _raka()
	var shift := 0.0 if is_nan(x) else x - player.position.x
	create_tween().tween_property(player.get_node("Camera2D"), "offset:x", shift, seconds).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)


func _five() -> Array[Node2D]:
	var found: Array[Node2D] = []
	for who in gang:
		found.append(get_node("../NPCs/" + who) as Node2D)
	return found


func _wait(seconds: float) -> void:
	await get_tree().create_timer(seconds, false).timeout


## Puts the lane's own music away for the scene's, and back for null.
func _music(stream: AudioStream, volume: float) -> void:
	var own := get_node_or_null("../Sound/Music") as AudioStreamPlayer
	if own:
		create_tween().tween_property(own, "volume_db", -50.0 if stream else float(get_node("../Sound").get("music_volume")), 1.2)
	if _tune:
		var old := _tune
		_tune = null
		var fade := create_tween()
		fade.tween_property(old, "volume_db", -50.0, 1.4)
		fade.tween_callback(old.queue_free)
	if stream:
		_tune = AudioStreamPlayer.new()
		_tune.stream = preload("res://scripts/world/area_audio.gd").looped(stream)
		_tune.volume_db = -50.0
		add_child(_tune)
		_tune.play()
		create_tween().tween_property(_tune, "volume_db", volume, 1.2)


## Two dark bars, and nothing else on the screen.
func _curtain(world: Node, down: bool) -> void:
	world.get_node("HUD").set("visible", not down)
	if _bars.is_empty():
		var layer := CanvasLayer.new()
		layer.layer = 1
		add_child(layer)
		for i in 2:
			var bar := ColorRect.new()
			bar.color = Color("0b0912")
			bar.size = Vector2(426, 14)
			bar.position.y = -14.0 if i == 0 else 240.0
			bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
			layer.add_child(bar)
			_bars.append(bar)
	var slide := create_tween().set_parallel()
	slide.tween_property(_bars[0], "position:y", 0.0 if down else -14.0, 0.6).set_trans(Tween.TRANS_SINE)
	slide.tween_property(_bars[1], "position:y", 226.0 if down else 240.0, 0.6).set_trans(Tween.TRANS_SINE)
