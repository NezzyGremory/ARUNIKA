extends Node
## Plays a DialogueData through the game's dialogue box: spells a line out, completes it on
## the first press and goes on at the next. Moves mouths, shows moods, and nothing else: who
## stands where is up to the scene that calls it.

signal line_shown(who: String, text: String)
signal cue(name: String)
signal finished

const THOUGHT := "raka_batin"

## Who can speak: id -> {"name": on the plate, "node": actor (optional), "bust": show the big
## portrait, "head": where the face starts in the cell}. Raka needs no entry.
var speakers: Dictionary = {}

var _playing := false
var _speaking: Node
var _pressed := false
var _held := false


func is_playing() -> bool:
	return _playing


func play(data: DialogueData) -> void:
	assert(not _playing, "already playing a conversation")
	_playing = true
	var ui := _ui()
	var hud := ui.get_node("../HUD")
	hud.call("set_reading", true)
	for i in data.lines.size():
		var line := data.parts(i)
		match line[0]:
			"pause":
				ui.call("hide_message")
				await get_tree().create_timer(float(line[1]), false).timeout
			"cue":
				cue.emit(line[1])
			_:
				_show(line)
				# The press that ended the last line must not also end this one.
				await get_tree().process_frame
				_pressed = false
				while ui.call("is_typing") or not _pressed:
					if _pressed and ui.call("is_typing"):
						ui.call("finish_typing")
						_pressed = false
					if not ui.call("is_typing"):
						_hush()
					await get_tree().process_frame
				_pressed = false
				_hush()
	ui.call("hide_message")
	ui.call("hide_bust")
	hud.call("set_reading", false)
	_playing = false
	finished.emit()


func _process(_delta: float) -> void:
	# Also by comparing with the frame before, so no press is lost in a slow one.
	var down := Input.is_action_pressed("dialogue_advance") or Input.is_action_pressed("interact")
	if _playing and ((down and not _held) or Input.is_action_just_pressed("dialogue_advance") or Input.is_action_just_pressed("interact")):
		_pressed = true
	_held = down


func _show(line: PackedStringArray) -> void:
	var who := line[0]
	var mood := line[1] if line.size() > 2 else ""
	var text := line[line.size() - 1]
	var entry: Dictionary = speakers.get(who, {})
	var node := entry.get("node") as Node
	var face: Texture2D = null
	if who == THOUGHT:
		text = "(%s)" % text
	elif node:
		face = _face(node, int(entry.get("head", 10)))
		if mood and &"mood" in node:
			node.set("mood", StringName(mood))
		if node.has_method("speak"):
			_speaking = node
			node.call("speak", true)
	var ui := _ui()
	ui.call("show_message", entry.get("name", ""), text, face)
	if entry.get("bust", false):
		ui.call("show_bust", node.call("portrait"))
	else:
		ui.call("dim_bust")
	line_shown.emit(who, text)


func _hush() -> void:
	if is_instance_valid(_speaking) and _speaking != null:
		_speaking.call("speak", false)
	_speaking = null


func _face(node: Node, head: int) -> Texture2D:
	var sprite := node.get_node("Sprite") as AnimatedSprite2D
	return PixelStyle.portrait(sprite.sprite_frames.get_frame_texture(&"idle", 0) as AtlasTexture, Rect2(12, head, 24, 24))


func _ui() -> Node:
	return get_tree().get_first_node_in_group(&"world").get_node("InteractionUI")
