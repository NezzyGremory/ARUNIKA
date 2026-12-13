class_name Interactable
extends Area2D
## Something the player can stand beside and examine or talk to. This is the whole of a
## sign or a conversation; kinds that do more (shop_point.gd, door_point.gd) extend it,
## and neighbours react to the signals. Start from scenes/objects/interactable.tscn.

## The player has begun using this. Sent even when there is nothing to read.
signal opened(visitor: Node2D)
signal closed

## A line starting with this is Raka's own, in the middle of somebody else's conversation.
const RAKA := "Raka: "

## Switched off, it gives no prompt and cannot be used.
@export var enabled: bool = true
@export var prompt_text: String = "Examine"
@export_multiline var message: String = ""
## Further lines, shown one press at a time after `message`.
@export var extra_lines: PackedStringArray = []
## Said instead once the whole of it has been heard, for the rest of the session.
@export var again_lines: PackedStringArray = []
## Shown before each line. Empty for objects. Talking to someone keeps the player in place.
@export var speaker_name: String = ""


## What is said, in order. Empty means using it opens no message.
func get_lines() -> PackedStringArray:
	if not again_lines.is_empty() and is_known():
		return again_lines
	var lines := PackedStringArray()
	if message:
		lines.append(message)
	lines.append_array(extra_lines)
	return lines


func is_conversation() -> bool:
	return speaker_name != ""


## Whether Raka has already had this conversation.
func is_known() -> bool:
	var world := get_tree().get_first_node_in_group(&"world")
	return world != null and world.call("has_flag", _flag())


func remember() -> void:
	var world := get_tree().get_first_node_in_group(&"world")
	if world and not again_lines.is_empty():
		world.call("set_flag", _flag())


func _flag() -> StringName:
	return StringName("heard_" + speaker_name + message.left(12))
