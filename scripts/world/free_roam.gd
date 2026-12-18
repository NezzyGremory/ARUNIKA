extends CanvasLayer
## After the ending: the same world with nothing left to do. The clock runs on, the sky turns
## by itself and M opens a list of places. The world manager leaves the story out of every area
## it loads while the flag is set.

const FLAG := &"jelajah"
## World minutes a real second: a whole day in eight minutes.
const CLOCK := 3.0
## Real seconds a sky stays before it turns.
const HOLDS := Vector2(25.0, 60.0)
## Clear skies come round most often.
const SKIES: Array[StringName] = [&"clear", &"clear", &"cloudy", &"light_rain", &"heavy_rain"]
const ALL: Array[StringName] = [&"clear", &"cloudy", &"light_rain", &"heavy_rain"]
const NAMES := {&"clear": "Langit cerah.", &"cloudy": "Mendung.", &"light_rain": "Gerimis turun.", &"heavy_rain": "Hujan deras."}
const THUNDER := preload("res://assets/audio/murkala/petir_2.wav")
const PLACES := [
	["Desa Pendek", "res://scenes/areas/desa_pendek/desa_pendek.tscn"],
	["Rumah Raka", "res://scenes/areas/raka_house/ground_floor.tscn"],
	["Alun-Alun", "res://scenes/areas/alun_alun/aloen_aloen_arunika.tscn"],
	["Pusat Kota", "res://scenes/areas/kota/pusat_kota.tscn"],
	["Stasiun Arunika", "res://scenes/areas/station_arunika/station_arunika.tscn"],
	["Sekolah", "res://scenes/areas/sekolah/sekolah.tscn"],
	["Gang Kenanga", "res://scenes/areas/gang/gang.tscn"],
	["Universitas Arunika", "res://scenes/areas/uniru/university_arunika.tscn"],
	["Jalan Sawah", "res://scenes/areas/jalan_sawah/jalan_sawah.tscn"],
	["Pasar Arunika", "res://scenes/areas/pasar/pasar_arunika.tscn"],
	["Jalur Gunung", "res://scenes/areas/gunung/jalur_gunung.tscn"],
	["Lereng Kabut", "res://scenes/areas/gunung/lereng_kabut.tscn"],
	["Rumah Mbah Surya", "res://scenes/areas/gunung/rumah_mbah.tscn"],
]

var sky: StringName = &"clear"
var map: PanelContainer
var _world: Node
var _weather: Node2D
var _turn := 0.0
var _strike := 4.0
var _flash: ColorRect


func setup(world: Node) -> void:
	_world = world
	_weather = world.get_node("Weather")
	layer = 8
	if not InputMap.has_action(&"peta"):
		# Added here, not in project.godot, which the open editor owns.
		InputMap.add_action(&"peta")
		var key := InputEventKey.new()
		key.physical_keycode = KEY_M
		InputMap.action_add_event(&"peta", key)
	_flash = ColorRect.new()
	_flash.size = Vector2(426, 240)
	_flash.color = Color(0.85, 0.88, 1.0, 0.0)
	_flash.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_flash)
	_turn = randf_range(HOLDS.x, HOLDS.y)
	world.connect(&"area_changed", _on_area)


## Strips the story and Fillya out of an area before it wakes.
static func clear_story(node: Node) -> void:
	for child: Node in node.get_children():
		var script := child.get_script() as Script
		if (script and script.resource_path.begins_with("res://scripts/cinematic/")) or child.name == &"Fillya":
			node.remove_child(child)
			child.free()
		else:
			clear_story(child)


## Under open sky every kind of weather may come, and the one there was carries over.
func _on_area(entered: Area) -> void:
	var profile: Resource = entered.profile
	if profile and not (profile.get("weathers") as Array).is_empty():
		_weather.call("enter", ALL)
		_weather.call("change", sky)


func turn_sky(to: StringName) -> void:
	sky = to
	if _weather.call("change", to):
		_world.call("notice", NAMES[to])


func _process(delta: float) -> void:
	_turn -= delta
	if _turn <= 0.0:
		_turn = randf_range(HOLDS.x, HOLDS.y)
		var next := sky
		while next == sky:
			next = SKIES.pick_random()
		turn_sky(next)
	if float(_weather.get("rain")) < 0.7:
		return
	_strike -= delta
	if _strike <= 0.0:
		_strike = randf_range(6.0, 16.0)
		lightning()


func lightning() -> void:
	var blink := create_tween()
	blink.tween_property(_flash, "color:a", 0.6, 0.04)
	blink.tween_property(_flash, "color:a", 0.0, 0.12)
	blink.tween_property(_flash, "color:a", 0.35, 0.05)
	blink.tween_property(_flash, "color:a", 0.0, 0.5)
	var thunder := AudioStreamPlayer.new()
	thunder.stream = THUNDER
	thunder.bus = &"SFX"
	thunder.volume_db = -9.0
	add_child(thunder)
	thunder.play()
	thunder.finished.connect(thunder.queue_free)


func _input(event: InputEvent) -> void:
	if map == null:
		if event.is_action_pressed(&"peta") and not bool(_world.get("is_transitioning")):
			open_map()
			get_viewport().set_input_as_handled()
		return
	if event.is_action_pressed(&"peta") or event.is_action_pressed(&"cancel"):
		close_map()
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed(&"interact"):
		var focused := get_viewport().gui_get_focus_owner() as Button
		if focused:
			focused.pressed.emit()
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed(&"move_left") or event.is_action_pressed(&"move_right"):
		get_viewport().set_input_as_handled()
	elif event is InputEventKey and event.pressed and (event.physical_keycode == KEY_W or event.physical_keycode == KEY_S):
		var from := get_viewport().gui_get_focus_owner()
		if from:
			var to := from.find_next_valid_focus() if event.physical_keycode == KEY_S else from.find_prev_valid_focus()
			to.grab_focus()
		get_viewport().set_input_as_handled()


func open_map() -> void:
	_world.call("hold", true)
	map = PanelContainer.new()
	map.add_theme_stylebox_override("panel", PixelStyle.box("panel", 5, Vector4(8, 4, 8, 5)))
	var list := VBoxContainer.new()
	list.add_theme_constant_override("separation", -3)
	map.add_child(list)
	var title := PixelStyle.text(Label.new(), PixelStyle.GOLD)
	title.text = "PETA   (W/S pilih, E pergi, M tutup)"
	list.add_child(title)
	for place: Array in PLACES:
		var button := Button.new()
		button.text = place[0]
		button.flat = true
		button.alignment = HORIZONTAL_ALIGNMENT_LEFT
		button.add_theme_font_override("font", title.get_theme_font("font"))
		button.add_theme_font_size_override("font_size", title.get_theme_font_size("font_size"))
		button.add_theme_color_override("font_color", PixelStyle.CREAM)
		button.add_theme_color_override("font_focus_color", PixelStyle.GOLD)
		button.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
		button.pressed.connect(travel.bind(place[1]))
		button.focus_entered.connect(func() -> void: button.text = "> " + place[0])
		button.focus_exited.connect(func() -> void: button.text = place[0])
		list.add_child(button)
	add_child(map)
	map.reset_size()
	map.position = ((Vector2(426, 240) - map.size) / 2.0).round()
	(list.get_child(1) as Button).grab_focus()


func close_map() -> void:
	if map == null:
		return
	map.queue_free()
	map = null
	_world.call("hold", false)


func travel(scene_path: String) -> void:
	close_map()
	_world.call("change_area", scene_path, &"Start")
