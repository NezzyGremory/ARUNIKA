extends CanvasLayer
## For developers: F9 (or F1) opens a panel to jump to any place, switch the story off, and
## set the hour, the sky and the effect strengths. The world manager only adds it to debug
## builds, so players never have it.

const ACTION := &"debug_visuals"
const FreeRoam := preload("res://scripts/world/free_roam.gd")
const TIMES := {&"morning": ["Pagi", 7], &"afternoon": ["Siang", 12], &"golden": ["Sore", 17], &"night": ["Malam", 21], &"late": ["Larut", 23]}
const WEATHERS := {&"clear": "Cerah", &"cloudy": "Awan", &"light_rain": "Gerimis", &"heavy_rain": "Deras"}
const DIALS := {"wind_scale": "Angin", "grade_scale": "Layar", "light_scale": "Lampu", "particle_scale": "Debu"}
## Places beyond the free-roam map: [name, scene].
const EXTRA := [
	["Kamar Raka", "res://scenes/areas/raka_house/upper_floor.tscn"],
	["Hutan Fantasi", "res://scenes/areas/fantasi/hutan_fantasi.tscn"],
	["Kastil", "res://scenes/areas/kastil/reruntuhan_kastil.tscn"],
]

## The sky asked for here, held from place to place. Empty leaves each place its own.
var sky: StringName = &""

var _time: Node
var _weather: Node
var _environment: Node
var _world: Node
var _story: Button
var _hour: HSlider
var _clock: Label


func setup(time: Node, weather: Node, environment: Node) -> void:
	_time = time
	_weather = weather
	_environment = environment
	_world = get_parent()
	layer = 20
	visible = false
	if not InputMap.has_action(ACTION):
		InputMap.add_action(ACTION)
		for code: Key in [KEY_F9, KEY_F1]:
			var key := InputEventKey.new()
			key.physical_keycode = code
			InputMap.action_add_event(ACTION, key)
	_build()
	if _world.has_signal(&"area_changed"):
		_world.connect(&"area_changed", _on_area)


func _input(event: InputEvent) -> void:
	if event.is_action_pressed(ACTION):
		visible = not visible
	elif visible and event.is_action_pressed(&"cancel"):
		# Esc shuts this panel before it opens the menu.
		visible = false
		get_viewport().set_input_as_handled()


func _process(_delta: float) -> void:
	if not visible:
		return
	_clock.text = "%02d:%02d" % [_time.call("hour"), _time.call("minute")]
	_hour.set_value_no_signal(float(_time.get("minutes")) / 60.0)
	var off: bool = _world.call("has_flag", FreeRoam.FLAG)
	_story.text = "Misi: MATI" if off else "Misi: HIDUP"


func travel(scene_path: String) -> void:
	_world.call("change_area", scene_path, &"Start")


## Story and missions off (or back on), and the place loaded again to match.
func toggle_story() -> void:
	if bool(_world.get("is_transitioning")):
		return
	if bool(_world.call("has_flag", FreeRoam.FLAG)):
		_world.call("clear_flag", FreeRoam.FLAG)
	else:
		_world.call("set_flag", FreeRoam.FLAG)
		for flag: StringName in [&"station_arunika_done", &"took_sister", &"mbah_done"]:
			_world.call("set_flag", flag)
		_world.get_node("HUD").call("clear_mission")
	_world.call("hold", false)
	travel((_world.get("area") as Node).scene_file_path)


func set_sky(to: StringName) -> void:
	sky = to
	_weather.call("set_now", to)
	var roam := _world.get_node_or_null("Jelajah")
	if roam:
		# It would turn the sky again by itself.
		roam.set("sky", to)
		roam.set("_turn", INF)


## The sky goes back to turning, or to whatever each place has.
func free_sky() -> void:
	sky = &""
	var roam := _world.get_node_or_null("Jelajah")
	if roam:
		roam.set("_turn", 5.0)


func _on_area(_entered: Node) -> void:
	if sky != &"":
		set_sky.call_deferred(sky)


func _build() -> void:
	var panel := PanelContainer.new()
	panel.add_theme_stylebox_override("panel", PixelStyle.box("panel", 5, Vector4(5, 3, 5, 4)))
	panel.position = Vector2(3, 30)
	add_child(panel)
	var rows := VBoxContainer.new()
	rows.add_theme_constant_override("separation", 1)
	panel.add_child(rows)

	var places := GridContainer.new()
	places.columns = 4
	places.add_theme_constant_override("h_separation", 2)
	places.add_theme_constant_override("v_separation", 1)
	rows.add_child(places)
	for place: Array in FreeRoam.PLACES + EXTRA:
		_button(places, "go_" + String(place[0]), place[0], travel.bind(place[1]))

	var story := _row(rows)
	_story = _button(story, "story", "Misi: HIDUP", toggle_story)
	_button(story, "close", "Tutup (Esc)", func() -> void: visible = false)

	var times := _row(rows)
	for period: StringName in TIMES:
		_button(times, period, TIMES[period][0], func() -> void: _time.call("set_time", TIMES[period][1]))
	_button(times, "hold", "Henti", func() -> void: _time.set("running", not _time.get("running")))
	var clock := _row(rows)
	_clock = _label(clock, "00:00")
	_hour = _slider(clock, "hour", 23.75, 0.25, 150)
	_hour.value_changed.connect(func(value: float) -> void: _time.set("minutes", value * 60.0))
	_button(clock, "faster", "Cepat", func() -> void: _time.set("speed", 0.5 if float(_time.get("speed")) > 5.0 else 30.0))

	var skies := _row(rows)
	for state: StringName in WEATHERS:
		_button(skies, state, WEATHERS[state], set_sky.bind(state))
	_button(skies, "auto", "Otomatis", free_sky)
	for dial: String in DIALS:
		var row := _row(rows)
		_label(row, DIALS[dial]).custom_minimum_size.x = 34
		var slider := _slider(row, dial, 2.0 if dial == "wind_scale" else 1.0, 0.05, 96)
		slider.value = 1.0
		slider.value_changed.connect(func(value: float) -> void: _environment.set(dial, value))


func _row(parent: Node) -> HBoxContainer:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 2)
	parent.add_child(row)
	return row


func _label(parent: Node, caption: String) -> Label:
	var label := PixelStyle.text(Label.new())
	label.text = caption
	parent.add_child(label)
	return label


func _slider(parent: Node, slider_name: String, most: float, step: float, width: int) -> HSlider:
	var slider := HSlider.new()
	slider.name = slider_name
	slider.max_value = most
	slider.step = step
	slider.focus_mode = Control.FOCUS_NONE
	slider.custom_minimum_size = Vector2(width, 10)
	parent.add_child(slider)
	return slider


func _button(parent: Node, button_name: String, caption: String, pressed: Callable) -> Button:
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
	return button
