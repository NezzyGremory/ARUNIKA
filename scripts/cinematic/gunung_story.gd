extends Node2D
## The walk up to Mbah Surya's. The player walks Raka; Fillya keeps up behind him. Ends at
## the door of the hut: he answers from inside and they go in (mbah_story.gd).

const FILLYA := preload("res://scenes/characters/npcs/fillya/fillya.tscn")
const DONE := &"gunung_done"
const INSIDE := "res://scenes/areas/gunung/rumah_mbah.tscn"
const FLOOR := 192.0
## How far behind him she likes to walk, how far off before she moves, and before she runs.
const BEHIND := 30.0
const SLACK := 7.0
const HURRY := 70.0

var arrived := false

var _world: Node
var _player: Player
var _fillya: Node2D
var _moving := false

@onready var _dialogue: Node = $Dialogue
@onready var _door: Interactable = $Pintu


func _ready() -> void:
	_door.opened.connect(func(_visitor: Node2D) -> void: _knock())


func _process(delta: float) -> void:
	if _fillya == null:
		_world = get_tree().get_first_node_in_group(&"world")
		_player = get_tree().get_first_node_in_group(&"player") as Player
		if _world == null or _player == null:
			return
		_fillya = FILLYA.instantiate() as Node2D
		_fillya.name = "Fillya"
		add_child(_fillya)
		_fillya.position = Vector2(_player.position.x - BEHIND, FLOOR)
		_fillya.call("direct", true)
		# She is company here; there is nothing to press beside her.
		var talk := _fillya.get_node_or_null("Talk") as Interactable
		if talk:
			talk.enabled = false
		_dialogue.set("speakers", {"fillya": {"name": "Fillya", "node": _fillya, "bust": true}, "mbah": {"name": "Mbah Surya"}})
		# It is the next morning, whatever the clock said on the way home.
		var time := _world.get_node("WorldTime")
		var hour: int = time.call("hour")
		if hour < 6 or hour >= 17:
			time.call("set_time", 8, 30)
		time.call("resume")
		return
	if _dialogue.call("is_playing"):
		return
	var target := _player.position.x - _player.facing * BEHIND
	var gap := target - _fillya.position.x
	# She sets off once he is a little away and stops once she has caught up, not in between.
	if absf(gap) > (SLACK if _moving else SLACK * 2.5):
		_moving = true
	elif absf(gap) < 1.0:
		_moving = false
	if _moving:
		var running := absf(gap) > HURRY
		var pace := 108.0 if running else clampf(absf(gap) * 3.0, 34.0, 62.0)
		_fillya.position.x = move_toward(_fillya.position.x, target, pace * delta)
		_fillya.call("face", _fillya.position.x + signf(gap))
		var sprite := _fillya.get_node("Sprite") as AnimatedSprite2D
		if running and sprite.sprite_frames.has_animation(&"run"):
			_fillya.call("act", &"run")
		else:
			_fillya.call("act", &"walk", pace / 42.0)
	else:
		_fillya.call("face", _player.position.x)
		_fillya.call("act", &"idle")


func _knock() -> void:
	if _dialogue.call("is_playing"):
		return
	_world.call("hold", true)
	_fillya.call("face", _player.position.x)
	_fillya.call("act", &"idle")
	var data := DialogueData.new()
	data.lines = PackedStringArray([
		"fillya | normal | Ini rumahnya, Rak. Rumah Mbah Surya.",
		"raka | | Tok, tok, tok... Assalamualaikum, Mbah?",
		"pause | 1.2",
		"mbah | | ...Waalaikumsalam. Monggo, masuk saja. Pintunya nggak dikunci.",
	])
	await _dialogue.call("play", data)
	arrived = true
	_world.call("set_flag", DONE)
	_world.call("hold", false)
	# Not awaited: this node goes with the area.
	_world.call("change_area", INSIDE, &"Start")
