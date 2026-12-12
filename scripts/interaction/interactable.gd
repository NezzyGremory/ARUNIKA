class_name Interactable
extends Area2D
## Something the player can stand beside and examine or talk to.

@export var prompt_text: String = "Examine"
@export_multiline var message: String = ""
## Further lines, shown one press at a time after `message`.
@export var extra_lines: PackedStringArray = []
## Shown before each line. Empty for objects.
@export var speaker_name: String = ""


func get_lines() -> PackedStringArray:
	var lines := PackedStringArray([message])
	lines.append_array(extra_lines)
	return lines
