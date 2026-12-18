extends "res://scripts/menu/menu_page.gd"
## Sound and display choices. Reads and writes through game_settings.gd.

const SETTINGS := preload("res://scripts/systems/game_settings.gd")
const ROWS := [[&"master", "Master Volume"], [&"music", "Music Volume"], [&"sfx", "SFX Volume"],
	[&"fullscreen", "Fullscreen"], [&"vsync", "VSync"], [&"resolution", "Resolution"], [&"hide_ui", "Hide In-game UI"], [&"back", "Back"]]
const TOP := 76.0
const GAP := 14.5

var _picked := 0
var _names: Array[Label] = []
var _values: Array[Label] = []


func rows() -> Array:
	return ROWS.map(func(row: Array) -> StringName: return row[0])


func set_value(key: StringName, value: Variant) -> void:
	SETTINGS.set_value(key, value)
	_refresh()


func open() -> void:
	_picked = 0
	_refresh()
	super()


func _build() -> void:
	_label("SETTINGS", Rect2(98, 53, 230, 12), GOLD, true)
	for i in ROWS.size():
		_names.append(_label(ROWS[i][1], Rect2(120, TOP + i * GAP, 100, 12)))
		var value := _label("", Rect2(218, TOP + i * GAP, 90, 12), CREAM, true)
		_values.append(value)
		var hit := Control.new()
		hit.position = Vector2(110, TOP + i * GAP - 2)
		hit.size = Vector2(206, GAP)
		hit.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		hit.mouse_entered.connect(func() -> void:
			_picked = i
			_refresh())
		hit.gui_input.connect(func(event: InputEvent) -> void:
			var click := event as InputEventMouseButton
			if _open and click and click.pressed and click.button_index == MOUSE_BUTTON_LEFT:
				_picked = i
				if ROWS[i][0] == &"back":
					close()
				else:
					_adjust(-1 if hit.position.x + click.position.x < 263.0 else 1))
		_root.add_child(hit)


func _unhandled_input(event: InputEvent) -> void:
	if not _open:
		return
	var key := event as InputEventKey
	var code: Key = key.physical_keycode if key and key.pressed and not key.echo else KEY_NONE
	if event.is_action_pressed("ui_up") or code == KEY_W:
		_picked = posmod(_picked - 1, ROWS.size())
	elif event.is_action_pressed("ui_down") or code == KEY_S:
		_picked = posmod(_picked + 1, ROWS.size())
	elif event.is_action_pressed("ui_left") or code == KEY_A:
		_adjust(-1)
	elif event.is_action_pressed("ui_right") or code == KEY_D:
		_adjust(1)
	elif event.is_action_pressed("ui_accept") or code == KEY_E:
		if ROWS[_picked][0] == &"back":
			close()
		else:
			_adjust(1)
	else:
		return
	_refresh()
	get_viewport().set_input_as_handled()


func _adjust(way: int) -> void:
	var row: StringName = ROWS[_picked][0]
	match row:
		&"master", &"music", &"sfx":
			set_value(row, float(SETTINGS.get_value(row)) + 0.1 * way)
		&"fullscreen", &"vsync", &"hide_ui":
			set_value(row, not bool(SETTINGS.get_value(row)))
		&"resolution":
			var list: Array[String] = SETTINGS.RESOLUTIONS
			set_value(row, list[posmod(list.find(SETTINGS.get_value(row)) + way, list.size())])


func _refresh() -> void:
	for i in ROWS.size():
		var row: StringName = ROWS[i][0]
		_names[i].add_theme_color_override("font_color", GOLD if i == _picked else CREAM)
		var text := ""
		match row:
			&"master", &"music", &"sfx":
				text = "<  %d%%  >" % roundi(float(SETTINGS.get_value(row)) * 100.0)
			&"fullscreen", &"vsync", &"hide_ui":
				text = "<  %s  >" % ("On" if SETTINGS.get_value(row) else "Off")
			&"resolution":
				text = "Fullscreen" if SETTINGS.get_value(&"fullscreen") else "< %s >" % SETTINGS.get_value(row)
		_values[i].text = text
		_values[i].add_theme_color_override("font_color", GOLD if i == _picked else Color("a8e0e0"))
