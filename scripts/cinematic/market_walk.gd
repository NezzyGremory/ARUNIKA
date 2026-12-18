extends Node2D
## The afternoon walk to the market. Raka and his sister set out on foot from the campus, along
## the road between the paddies and the river, while the sun goes down. It only runs while the
## world has the flag "to_market". The clock stays at sunset for the length of the road.
##
## It does not take Raka's controls except while somebody speaks: his sister keeps beside him,
## stops with him and says her piece at fixed places on the road; words are in
## resources/dialogue/jalan. At the far end the walk stops, for the market is not built yet.

const FLAG := &"to_market"
const DONE := &"market_reached"
const TALKS := "res://resources/dialogue/jalan/"
const MARKET := "res://scenes/areas/pasar/pasar_arunika.tscn"
const SUNSET_HOUR := 16
const SUNSET_MINUTE := 50
## She keeps this far from him, and sets off once he is further than LAG.
const BESIDE := 26.0
const LAG := 38.0
const END_X := 2300.0
## [x Raka reaches, talk]: each said once, in this order.
const BEATS := [[120.0, "mulai"], [520.0, "lubang"], [1230.0, "sungai"], [1530.0, "orang_orangan"]]
## What she says to nobody in particular, now and then, so a long road is not a silent one.
const REMARKS := [
	"Mas, anginnya sejuk, ya.",
	"Hihi, kakiku nggak capek, lho.",
	"Mas, itu kupu-kupu! Bagus!",
	"Pasarnya masih jauh nggak, Mas?",
	"Wangi padi, Mas. Kayak nasi baru matang.",
	"Mas, jangan cepat-cepat!",
	"Burungnya pada pulang, ya.",
	"Lihat, bayanganku panjang banget!",
]
const REMARK_EVERY := Vector2(14.0, 24.0)

## For the tests and anyone curious how far it has got.
var running := false
var told := PackedStringArray()
var arrived := false

## What the walk waits for, where its words are and where it ends. market_stroll.gd sets its own
## in _configure() and keeps the rest of this script: the following, the beats, the remarks.
var flag: StringName = FLAG
var done_flag: StringName = DONE
var talks_dir := TALKS
var beats: Array = BEATS
var end_x := END_X
var remarks: Array = REMARKS

var _checked := false
var _dialogue: Node
var _walking := false
var _talking := false
var _next := 0
var _clock_held := false
var _remark_in := 10.0
var _last_remark := -1
var _random := RandomNumberGenerator.new()

@onready var _sister: Node2D = $Adik


func _ready() -> void:
	_sister.visible = false
	_random.randomize()
	_configure()


## For a walk that differs only in its settings.
func _configure() -> void:
	pass


func _process(delta: float) -> void:
	var world := get_tree().get_first_node_in_group(&"world")
	if world == null or bool(world.get("is_transitioning")):
		return
	if not _checked:
		_checked = true
		if world.call("has_flag", flag) and not world.call("has_flag", done_flag):
			_begin(world)
	if not running:
		return
	var player := get_tree().get_first_node_in_group(&"player") as Node2D
	if player == null or _talking and not arrived:
		return
	_follow(player, delta)
	if arrived:
		return
	if _next < beats.size() and player.position.x >= float(beats[_next][0]):
		_talk(world, beats[_next][1])
		_next += 1
		return
	if _next >= beats.size() and player.position.x >= end_x:
		_arrive(world)
		return
	_remark(delta)


func _begin(world: Node) -> void:
	var player := get_tree().get_first_node_in_group(&"player") as Node2D
	var time := world.get_node("WorldTime")
	time.call("set_time", SUNSET_HOUR, SUNSET_MINUTE)
	time.call("pause")
	_clock_held = true
	_dialogue = get_node("../Dialogue")
	_sister.position = Vector2(player.position.x - BESIDE, 192.0)
	_sister.visible = true
	_sister.call("direct", true)
	running = true
	world.call("mission", "Antar Adik ke pasar", "Jalan kaki lewat jalan sawah.")


func _exit_tree() -> void:
	if _clock_held and is_inside_tree():
		var world := get_tree().get_first_node_in_group(&"world")
		if world:
			world.get_node("WorldTime").call("resume")


## Never jumps: the further behind, the faster she trots.
func _follow(player: Node2D, delta: float) -> void:
	var gap := player.position.x - _sister.position.x
	if absf(gap) > LAG:
		_walking = true
	elif absf(gap) <= BESIDE:
		_walking = false
	_sister.call("face", player.position.x)
	if not _walking:
		_sister.call("act", &"idle")
		return
	var pace := clampf(absf(gap) * 2.4, 40.0, 120.0)
	_sister.call("act", &"walk", pace / 42.0)
	_sister.position.x = move_toward(_sister.position.x, player.position.x - signf(gap) * BESIDE, pace * delta)


func _remark(delta: float) -> void:
	_remark_in -= delta
	if _remark_in > 0.0:
		return
	_remark_in = _random.randf_range(REMARK_EVERY.x, REMARK_EVERY.y)
	var chatter := get_node_or_null("../Chatter")
	if chatter == null:
		return
	var pick := _random.randi_range(0, remarks.size() - 1)
	if pick == _last_remark:
		pick = (pick + 1) % remarks.size()
	_last_remark = pick
	chatter.call("remark", _sister, remarks[pick])


func _talk(world: Node, talk: String) -> void:
	_talking = true
	await _say(world, talk)
	told.append(talk)
	_talking = false


func _say(world: Node, talk: String) -> void:
	var player := get_tree().get_first_node_in_group(&"player") as Node2D
	get_node_or_null("../Chatter").call("hush")
	world.call("hold", true)
	# She catches up before she speaks.
	while absf(player.position.x - _sister.position.x) > LAG:
		_follow(player, get_process_delta_time())
		await get_tree().process_frame
	_sister.call("act", &"idle")
	_sister.call("face", player.position.x)
	world.call("face_player", _sister.position.x)
	_dialogue.set("speakers", {"adik": {"name": "Adik", "node": _sister, "head": 19}})
	await _dialogue.call("play", load(talks_dir + talk + ".tres"))
	world.call("hold", false)


## The last stretch: the market's lamps are in sight, and the road gives way to its gate.
func _arrive(world: Node) -> void:
	_talking = true
	await _say(world, "tiba")
	told.append("tiba")
	arrived = true
	world.call("set_flag", DONE)
	world.call("clear_flag", FLAG)
	world.call("change_area", MARKET, &"FromRoad")
