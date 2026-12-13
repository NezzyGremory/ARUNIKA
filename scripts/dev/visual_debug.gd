extends CanvasLayer
## For developers: F9 opens buttons and sliders for time, weather and effect strength. The
## world manager only adds it to debug builds, so players never have it.

const ACTION := &"debug_visuals"
const TIMES := {&"morning": ["Pagi", 7], &"afternoon": ["Siang", 12], &"golden": ["Sore", 17], &"night": ["Malam", 21], &"late": ["Larut", 23]}
const WEATHERS := {&"clear": "Cerah", &"cloudy": "Awan", &"light_rain": "Gerimis", &"heavy_rain": "Deras"}
const DIALS := {"wind_scale": "Angin", "grade_scale": "Layar", "light_scale": "Lampu", "particle_scale": "Debu"}

var _time: Node
var _weather: Node
var _environment: Node


func setup(time: Node, weather: Node, environment: Node) -> void:
	_time = time
	_weather = weather
	_environment = environment
	layer = 20
	visible = false
	if not InputMap.has_action(ACTION):
		InputMap.add_action(ACTION)
		var key := InputEventKey.new()
		key.physical_keycode = KEY_F9
		InputMap.action_add_event(ACTION, key)
	_build()


func _input(event: InputEvent) -> void:
	if event.is_action_pressed(ACTION):
		visible = not visible


func _build() -> void:
	var panel := PanelContainer.new()
	panel.add_theme_stylebox_override("panel", PixelStyle.box("panel", 5, Vector4(5, 3, 5, 4)))
	panel.position = Vector2(3, 60)
	add_child(panel)
	var rows := VBoxContainer.new()
	rows.add_theme_constant_override("separation", 2)
	panel.add_child(rows)

	var times := _row(rows)
	for period: StringName in TIMES:
		_button(times, period, TIMES[period][0], func() -> void: _time.call("set_time", TIMES[period][1]))
	_button(times, "hold", "Henti", func() -> void: _time.set("running", not _time.get("running")))
	var skies := _row(rows)
	for state: StringName in WEATHERS:
		_button(skies, state, WEATHERS[state], func() -> void: _weather.call("change", state, true))
	for dial: String in DIALS:
		var row := _row(rows)
		var label := PixelStyle.text(Label.new())
		label.text = DIALS[dial]
		label.custom_minimum_size.x = 34
		row.add_child(label)
		var slider := HSlider.new()
		slider.name = dial
		slider.max_value = 2.0 if dial == "wind_scale" else 1.0
		slider.step = 0.05
		slider.value = 1.0
		slider.focus_mode = Control.FOCUS_NONE
		slider.custom_minimum_size = Vector2(96, 10)
		slider.value_changed.connect(func(value: float) -> void: _environment.set(dial, value))
		row.add_child(slider)


func _row(parent: Node) -> HBoxContainer:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 2)
	parent.add_child(row)
	return row


func _button(parent: Node, button_name: String, caption: String, pressed: Callable) -> void:
	var button := Button.new()
	button.name = button_name
	button.text = caption
	# The keys must go on steering Raka.
	button.focus_mode = Control.FOCUS_NONE
	button.add_theme_font_override("font", load(PixelStyle.DIR + "pixel_font.fnt") as Font)
	button.add_theme_font_size_override("font_size", 10)
	for look: String in ["normal", "hover", "pressed"]:
		button.add_theme_stylebox_override(look, PixelStyle.box("key", 3, Vector4(3, 0, 3, 1)))
		button.add_theme_color_override("font_%scolor" % ("" if look == "normal" else look + "_"), PixelStyle.INK)
	button.pressed.connect(pressed)
	parent.add_child(button)
