extends "res://scripts/menu/menu_page.gd"
## Who made this. Only names that are really known.

const LINES := ["ARUNIKA", "LANGIT YANG TERLUPAKAN", "", "Development Credits", "", "A Muis Production"]


func text() -> String:
	return "\n".join(LINES)


func _build() -> void:
	_label("CREDITS", Rect2(98, 53, 230, 12), GOLD, true)
	for i in LINES.size():
		_label(LINES[i], Rect2(98, 84 + i * 13, 230, 12), GOLD if i == 5 else CREAM, true)
	var back := _label("Back", Rect2(183, 178, 60, 12), GOLD, true)
	back.mouse_filter = Control.MOUSE_FILTER_STOP
	back.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	back.gui_input.connect(func(event: InputEvent) -> void:
		var click := event as InputEventMouseButton
		if click and click.pressed and click.button_index == MOUSE_BUTTON_LEFT:
			close())


func _unhandled_input(event: InputEvent) -> void:
	if _open and (event.is_action_pressed("ui_accept")):
		close()
		get_viewport().set_input_as_handled()
