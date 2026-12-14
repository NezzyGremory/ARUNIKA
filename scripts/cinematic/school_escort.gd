extends Node2D
## The last stretch to school on foot: Raka walks, his sister keeps beside him and chats, and
## at the gate they say goodbye. Active while the world has the flag "escorting".

const FLAG := &"escorting"
## She stays this far behind, and sets off once he is further than LAG.
const BESIDE := 24.0
const LAG := 32.0
const HOP_OFF := 40.0

## What they say on the way: [how far along, 0 to 1, who starts, the lines in turn]
@export var talks: Array = []
@export var goodbye: DialogueData
## The spot at the gate, and the points closed until she is inside.
@export var gate: NodePath
@export var closed: Array[NodePath] = []
@export var next_mission: PackedStringArray = []

var _active := false
var _from := 0.0
var _said := 0
var _walking := false
var _leaving := false

@onready var _sister: Node2D = $Adik
@onready var _sprite: AnimatedSprite2D = $Adik/Sprite
@onready var _gate: Interactable = get_node(gate)


func _ready() -> void:
	_sister.visible = false
	_gate.enabled = false
	_gate.opened.connect(func(_visitor: Node2D) -> void: _say_goodbye())


## They are off the bicycle at x.
func begin(x: float) -> void:
	var world := _world()
	world.call("set_flag", FLAG)
	_from = x
	_sister.position = Vector2(x - BESIDE, 192.0)
	_sister.visible = true
	_sister.call("direct", true)
	_active = true
	_gate.enabled = true
	_open(false)
	world.call("mission", "Antar Adik ke sekolah", "Jalan bareng sampai gerbang.")


func _process(delta: float) -> void:
	if not _active or _leaving:
		return
	var player := get_tree().get_first_node_in_group(&"player") as Node2D
	if player == null:
		return
	_follow(player, delta)
	var way := (player.position.x - _from) / (_gate.position.x - _from)
	if _said < talks.size() and way >= float(talks[_said][0]):
		var lines: Array = talks[_said].slice(2)
		var pair: Array = [_sister, player] if talks[_said][1] == "adik" else [player, _sister]
		get_node("../Chatter").call("talk", pair, lines)
		_said += 1


## Never jumps: the further behind, the faster she trots.
func _follow(player: Node2D, delta: float) -> void:
	var gap := player.position.x - _sister.position.x
	if absf(gap) > LAG:
		_walking = true
	elif absf(gap) <= BESIDE:
		_walking = false
	if not _walking:
		_sister.call("act", &"idle")
		_sister.call("face", player.position.x)
		return
	var pace := clampf(absf(gap) * 2.4, 46.0, 132.0)
	_sister.call("face", player.position.x)
	_sister.call("act", &"walk", pace / 42.0)
	_sister.position.x = move_toward(_sister.position.x, player.position.x - signf(gap) * BESIDE, pace * delta)


func _say_goodbye() -> void:
	if not _active or _leaving:
		return
	_leaving = true
	_gate.enabled = false
	while not (get_tree().get_first_node_in_group(&"player") as Player).is_on_floor():
		await get_tree().physics_frame
	var world := _world()
	var player := get_tree().get_first_node_in_group(&"player") as Node2D
	world.call("hold", true)
	get_node("../Gate").set("held", true)
	get_node("../Chatter").call("hush")
	# On to her own side of the gate if she was still catching up.
	while absf(player.position.x - _sister.position.x) > LAG:
		_follow(player, get_process_delta_time())
		await get_tree().process_frame
	_sister.call("act", &"idle")
	_sister.call("face", player.position.x)
	world.call("face_player", _sister.position.x)
	var dialogue := get_node("../Dialogue")
	dialogue.set("speakers", {"adik": {"name": "Adik", "node": _sister, "head": 19}})
	await dialogue.call("play", goodbye)
	# In at the gate: up to it, round to wave, and through.
	# He makes room, and she passes behind him.
	_sister.z_index = -1
	_sister.call("go_to", _gate.position.x + 8.0)
	await world.call("walk_player", _gate.position.x - 30.0, 45.0)
	if _sister.call("is_moving"):
		await _sister.arrived
	world.call("face_player", _sister.position.x)
	_sister.call("face", player.position.x)
	_sister.call("act", &"greet")
	await get_tree().create_timer(1.1, false).timeout
	_sister.call("act", &"masuk")
	var through := create_tween()
	through.tween_property(_sister, "position:y", 186.0, 0.8)
	through.parallel().tween_property(_sister, "modulate:a", 0.0, 0.5).set_delay(0.3)
	await through.finished
	_sister.visible = false
	_active = false
	world.call("clear_flag", FLAG)
	world.call("set_flag", &"took_sister")
	_open(true)
	world.call("notice", "Adik sudah masuk sekolah.")
	world.call("mission", next_mission[0], next_mission[1])
	get_node("../Gate").set("held", false)
	world.call("hold", false)


func _open(on: bool) -> void:
	for path in closed:
		(get_node(path) as Interactable).enabled = on


func _world() -> Node:
	return get_tree().get_first_node_in_group(&"world")
