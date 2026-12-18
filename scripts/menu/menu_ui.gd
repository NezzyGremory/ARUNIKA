extends CanvasLayer
## The title and the four choices. Says what was chosen; decides nothing itself.

signal chosen(id: StringName)

const ITEMS: Array[StringName] = [&"play", &"settings", &"credits", &"quit"]
const ROWS: Array[float] = [121.5, 136.5, 151.5, 166.5]
const LEFT := 201.0
const FADE := 0.45
const PLAIN := Color(0.91, 0.88, 0.9, 0.82)
const LIT := Color(1.0, 0.95, 0.84)

var _picked := 0
var _shown := true
var _time := 0.0
var _arrow_y := ROWS[0]
var _glow: Array[float] = [1.0, 0.0, 0.0, 0.0]
var _labels: Array[Label] = []
var _root: Control
var _marks: Control
var _fade: Tween
var _font: SystemFont


func _ready() -> void:
	layer = 5
	_font = SystemFont.new()
	_font.font_names = PackedStringArray(["Courier New", "Courier", "Liberation Mono", "monospace"])
	_font.antialiasing = TextServer.FONT_ANTIALIASING_GRAY
	_font.hinting = TextServer.HINTING_NONE
	_font.subpixel_positioning = TextServer.SUBPIXEL_POSITIONING_AUTO
	_root = Control.new()
	_root.name = "Root"
	_root.size = Vector2(426, 240)
	_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_root)
	_marks = Control.new()
	_marks.name = "Marks"
	_marks.size = _root.size
	_marks.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_marks.draw.connect(_draw_marks)
	_root.add_child(_marks)
	var title := _text("Arunika", 27, Rect2(0, 72, 426, 32))
	title.name = "Title"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	for i in ITEMS.size():
		var label := _text(String(ITEMS[i]).capitalize(), 10, Rect2(LEFT, ROWS[i] - 7, 70, 14))
		_labels.append(label)
		var hit := Control.new()
		hit.name = String(ITEMS[i]).capitalize()
		hit.position = Vector2(182, ROWS[i] - 7.5)
		hit.size = Vector2(72, 15)
		hit.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		hit.mouse_entered.connect(hover.bind(ITEMS[i]))
		hit.gui_input.connect(func(event: InputEvent) -> void:
			var click := event as InputEventMouseButton
			if click and click.pressed and click.button_index == MOUSE_BUTTON_LEFT:
				choose(ITEMS[i]))
		_root.add_child(hit)
	var hint := _text("Esc : Hide UI", 7, Rect2(316, 8, 100, 10))
	hint.name = "Hint"
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT


func selected() -> StringName:
	return ITEMS[_picked]


func is_shown() -> bool:
	return _shown


func hover(id: StringName) -> void:
	if _shown:
		_picked = ITEMS.find(id)


func choose(id: StringName) -> void:
	_picked = ITEMS.find(id)
	chosen.emit(id)


## Fades everything here in or out. Hidden, none of it is drawn or takes input.
func set_shown(value: bool) -> void:
	_shown = value
	if _fade:
		_fade.kill()
	_fade = create_tween()
	if value:
		_root.visible = true
		_fade.tween_property(_root, "modulate:a", 1.0, FADE).set_trans(Tween.TRANS_SINE)
	else:
		_fade.tween_property(_root, "modulate:a", 0.0, FADE).set_trans(Tween.TRANS_SINE)
		_fade.tween_callback(func() -> void: _root.visible = false)


func _unhandled_input(event: InputEvent) -> void:
	if not _shown:
		return
	var key := event as InputEventKey
	var code: Key = key.physical_keycode if key and key.pressed and not key.echo else KEY_NONE
	if event.is_action_pressed("ui_up") or code == KEY_W:
		_picked = posmod(_picked - 1, ITEMS.size())
	elif event.is_action_pressed("ui_down") or code == KEY_S:
		_picked = posmod(_picked + 1, ITEMS.size())
	elif event.is_action_pressed("ui_accept") or code == KEY_E:
		choose(selected())
	else:
		return
	get_viewport().set_input_as_handled()


func _process(delta: float) -> void:
	_time += delta
	var ease_by := 1.0 - exp(-12.0 * delta)
	_arrow_y = lerpf(_arrow_y, ROWS[_picked], ease_by)
	for i in ITEMS.size():
		_glow[i] = lerpf(_glow[i], 1.0 if i == _picked else 0.0, ease_by)
		_labels[i].modulate = PLAIN.lerp(LIT, _glow[i])
		_labels[i].position.x = LEFT + 2.5 * _glow[i]
	_marks.queue_redraw()


func _draw_marks() -> void:
	# A soft shade behind the choices, so they read against the sky.
	for i in 14:
		var t := i / 13.0
		var half := Vector2(lerpf(74.0, 26.0, t), lerpf(58.0, 24.0, t))
		_marks.draw_set_transform(Vector2(215, 142), 0.0, half / 32.0)
		_marks.draw_circle(Vector2.ZERO, 32.0, Color(0.2, 0.13, 0.32, 0.02))
	_marks.draw_set_transform(Vector2.ZERO)
	_marks.draw_rect(Rect2(163, 101.2, 100, 0.6), Color(0.96, 0.92, 0.88, 0.7))
	var x := 187.0 + sin(_time * 2.6) * 1.1
	_marks.draw_colored_polygon(PackedVector2Array([Vector2(x, _arrow_y - 4), Vector2(x + 6, _arrow_y), Vector2(x, _arrow_y + 4)]), LIT)


func _text(words: String, size: int, rect: Rect2) -> Label:
	var label := Label.new()
	label.text = words
	label.position = rect.position
	label.size = rect.size
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	label.add_theme_font_override("font", _font)
	label.add_theme_font_size_override("font_size", size)
	label.add_theme_color_override("font_color", Color("f3ece2"))
	label.add_theme_color_override("font_shadow_color", Color(0.14, 0.08, 0.22, 0.6))
	label.add_theme_constant_override("shadow_offset_x", 1)
	label.add_theme_constant_override("shadow_offset_y", 1)
	_root.add_child(label)
	return label
