extends Node2D
## A game of marbles under the tree. The players take turns: one aims and flicks, the marble
## rolls into the ring and knocks another or misses, and the others take it as children do.
## Scenery only; the player has no part in it. Stops for good when the children go in.

const AIM := 1.5
const ROLL := 0.7
const CHEER := 1.6
const LULL := 1.2

## The children squatting round the ring, in the order they play.
@export var players: Array[NodePath] = []

var turn := 0
var _time := 0.0
var _step := 0
var _hit := false

@onready var _shot: Sprite2D = $Shot
@onready var _rest: Array[Node] = $Rest.get_children()
var _places: Array[Vector2] = []


func _ready() -> void:
	for marble: Node2D in _rest:
		_places.append(marble.position)
	_shot.visible = false


func _process(delta: float) -> void:
	var all := _children()
	if all.any(func(child: Node2D) -> bool: return not child.visible or int(child.get("state")) != 3):
		# Pocketed in a hurry.
		visible = false
		set_process(false)
		return
	_time -= delta
	if _time > 0.0:
		return
	var player := all[turn % all.size()]
	match _step:
		0:
			_set_out()
			for child in all:
				child.call("act", &"kelereng" if child == player else &"jongkok")
			_time = AIM
		1:
			_flick(player)
			_time = ROLL
		2:
			for child in all:
				child.call("act", &"sorak" if (child == player) == _hit else &"jongkok")
			_time = CHEER
		3:
			player.call("act", &"jongkok")
			_time = LULL
			turn += 1
	_step = (_step + 1) % 4


## Every third try goes wide.
func _flick(player: Node2D) -> void:
	_hit = turn % 3 != 2
	var from := player.position - position + Vector2(10.0 if player.position.x < position.x else -10.0, -2.0)
	var target := turn % _rest.size()
	var at: Vector2 = _places[target] if _hit else Vector2(-from.x * 0.7, 3.0)
	_shot.position = from
	_shot.visible = true
	var roll := create_tween()
	roll.tween_property(_shot, "position", at, ROLL * 0.55).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	if _hit:
		var away := (at - from).normalized() * Vector2(15.0, 6.0)
		roll.tween_property(_rest[target], "position", at + away, ROLL * 0.7).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)


func _set_out() -> void:
	_shot.visible = false
	for i in _rest.size():
		if (_rest[i] as Node2D).position != _places[i]:
			create_tween().tween_property(_rest[i], "position", _places[i], 0.5)


func _children() -> Array[Node2D]:
	var found: Array[Node2D] = []
	for path in players:
		found.append(get_node(path) as Node2D)
	return found
