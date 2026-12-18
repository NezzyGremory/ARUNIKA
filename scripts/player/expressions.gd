extends Node
## What shows on Raka without a word, in every area: a breath after a long run, a puff at a
## hard landing, a question over something he looks at for the first time. Listens to the
## player and the interactor and draws with the marks of emote.gd; changes nothing about how
## he moves. Directed scenes add their own on top.

const Emote := preload("res://scripts/characters/emote.gd")
## How long he must have run for it to leave him out of breath.
const BREATHLESS_AFTER := 2.0
## How long in the air before the landing is felt.
const HARD_FALL := 0.55
## Nothing shows twice within this many seconds.
const QUIET := 1.2

var _player: Player
var _running_for := 0.0
var _in_air := 0.0
var _looked_at: Dictionary = {}
var _cooldown := 0.0


func setup(player: Player, interactor: Interactor) -> void:
	_player = player
	player.state_changed.connect(_on_state_changed)
	interactor.message_opened.connect(_on_message_opened.bind(interactor))


func _process(delta: float) -> void:
	_cooldown = maxf(0.0, _cooldown - delta)
	match _player.state:
		Player.State.RUN:
			_running_for += delta
		Player.State.JUMP, Player.State.FALL:
			_in_air += delta


func _on_state_changed(state: Player.State) -> void:
	var tired := _running_for >= BREATHLESS_AFTER
	var fell := _in_air >= HARD_FALL
	if state in [Player.State.IDLE, Player.State.WALK]:
		if tired:
			_show(&"hembus", 1.4)
		elif fell:
			_show(&"hembus", 0.7)
	if state != Player.State.RUN:
		_running_for = 0.0
	if state not in [Player.State.JUMP, Player.State.FALL]:
		_in_air = 0.0


## A thing he has not looked at before makes him wonder; people do not.
func _on_message_opened(_text: String, interactor: Interactor) -> void:
	var point := interactor.reading()
	if point == null or point.is_conversation() or _looked_at.has(point.get_instance_id()):
		return
	_looked_at[point.get_instance_id()] = true
	_show(&"tanya", 1.0)


func _show(kind: StringName, seconds: float) -> void:
	if _cooldown > 0.0:
		return
	_cooldown = QUIET
	Emote.pop(_player, kind, seconds)
