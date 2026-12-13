extends CanvasLayer
## The menu behind Esc: carry on, volumes, full screen, quit. The game is paused while it is
## open and the choices are kept in user://settings.cfg.

const SAVE_PATH := "user://settings.cfg"
const BUSES: Array[StringName] = [&"Music", &"SFX"]
const STEP := 0.1
## Row name, caption.
const ROWS := [[&"resume", "Lanjut"], [&"music", "Musik"], [&"sfx", "Efek suara"],
	[&"screen", "Layar penuh"], [&"quit", "Keluar game"]]
const BUS_OF := {&"music": &"Music", &"sfx": &"SFX"}

var _world: Node
var _interactor: Interactor
var _inventory: Node
var _panel: Panel
var _labels: Array[Label] = []
var _values := {}
var _volumes := {&"Music": 1.0, &"SFX": 1.0}
var _fullscreen := false
var _picked: int = 0
var _closing := false


func setup(world: Node, interactor: Interactor, inventory: Node) -> void:
	_world = world
	_interactor = interactor
	_inventory = inventory
	layer = 10
	process_mode = Node.PROCESS_MODE_ALWAYS
	for bus in BUSES:
		if AudioServer.get_bus_index(bus) < 0:
			AudioServer.add_bus()
			AudioServer.set_bus_name(AudioServer.bus_count - 1, bus)
	_load()
	# Every sound made from now on goes to the bus its name asks for.
	get_tree().node_added.connect(_route)
	_build()
	_apply()


func is_open() -> bool:
	return _panel.visible and not _closing


func volume(bus: StringName) -> float:
	return _volumes[bus]


func set_volume(bus: StringName, value: float) -> void:
	_volumes[bus] = snappedf(clampf(value, 0.0, 1.0), STEP)
	_apply()
	_save()


## Moves the cursor to a row by its name.
func select(row: StringName) -> void:
	for i in ROWS.size():
		if ROWS[i][0] == row:
			_picked = i
	_refresh()


func _route(node: Node) -> void:
	if node is AudioStreamPlayer or node is AudioStreamPlayer2D:
		node.set("bus", &"Music" if node.name == &"Music" else &"SFX")


func _unhandled_input(event: InputEvent) -> void:
	if not _panel.visible:
		if event.is_action_pressed("cancel") and _may_open():
			_open()
			get_viewport().set_input_as_handled()
		return
	if _closing:
		return
	if event.is_action_pressed("cancel"):
		_close()
	elif event.is_action_pressed("menu_up"):
		_picked = posmod(_picked - 1, ROWS.size())
		_refresh()
	elif event.is_action_pressed("menu_down"):
		_picked = posmod(_picked + 1, ROWS.size())
		_refresh()
	elif event.is_action_pressed("move_left"):
		_adjust(-STEP)
	elif event.is_action_pressed("move_right"):
		_adjust(STEP)
	elif event.is_action_pressed("interact") or event.is_action_pressed("dialogue_advance"):
		_choose()
	get_viewport().set_input_as_handled()


## Esc belongs first to whatever is already open: a message, the bag, the opening.
func _may_open() -> bool:
	return not _interactor.is_reading() and not bool(_inventory.call("is_open")) \
			and not _world.has_node("Intro") and not bool(_world.get("is_transitioning"))


func _open() -> void:
	_picked = 0
	_panel.visible = true
	_refresh()
	get_tree().paused = true


## The world starts again a moment later, so the key that closed the menu does nothing there.
func _close() -> void:
	_closing = true
	for i in 2:
		await get_tree().physics_frame
	_panel.visible = false
	_closing = false
	get_tree().paused = false


func _adjust(amount: float) -> void:
	var row: StringName = ROWS[_picked][0]
	if BUS_OF.has(row):
		set_volume(BUS_OF[row], _volumes[BUS_OF[row]] + amount)
	elif row == &"screen":
		_toggle_screen()


func _choose() -> void:
	match ROWS[_picked][0]:
		&"resume":
			_close()
		&"screen":
			_toggle_screen()
		&"quit":
			get_tree().quit()


func _toggle_screen() -> void:
	_fullscreen = not _fullscreen
	_apply_screen()
	_refresh()
	_save()


func _apply() -> void:
	for bus in BUSES:
		var index := AudioServer.get_bus_index(bus)
		var value: float = _volumes[bus]
		AudioServer.set_bus_mute(index, value <= 0.0)
		AudioServer.set_bus_volume_db(index, linear_to_db(maxf(value, 0.01)))
	_refresh()


func _apply_screen() -> void:
	if DisplayServer.get_name() == "headless":
		return
	DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN if _fullscreen
			else DisplayServer.WINDOW_MODE_WINDOWED)


func _load() -> void:
	var file := ConfigFile.new()
	if file.load(SAVE_PATH) != OK:
		return
	for bus in BUSES:
		_volumes[bus] = clampf(file.get_value("audio", bus, 1.0), 0.0, 1.0)
	_fullscreen = file.get_value("video", "fullscreen", false)
	if _fullscreen:
		_apply_screen()


func _save() -> void:
	var file := ConfigFile.new()
	for bus in BUSES:
		file.set_value("audio", bus, _volumes[bus])
	file.set_value("video", "fullscreen", _fullscreen)
	file.save(SAVE_PATH)


func _build() -> void:
	_panel = Panel.new()
	_panel.name = "Panel"
	_panel.add_theme_stylebox_override("panel", PixelStyle.box("panel", 5))
	_panel.position = Vector2(123, 56)
	_panel.size = Vector2(180, 118)
	_panel.visible = false
	_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_panel)
	var heading := PixelStyle.text(Label.new(), PixelStyle.GOLD)
	heading.text = "PENGATURAN"
	heading.position = Vector2(9, 5)
	_panel.add_child(heading)
	for i in ROWS.size():
		var label := PixelStyle.text(Label.new())
		label.position = Vector2(9, 22 + i * 14)
		_panel.add_child(label)
		_labels.append(label)
		var value := PixelStyle.text(Label.new(), Color("a8e0e0"))
		value.position = Vector2(104, 22 + i * 14)
		_panel.add_child(value)
		_values[ROWS[i][0]] = value
	var hint := PixelStyle.text(Label.new(), Color("9a93a8"))
	hint.text = "W/S pilih  A/D atur  E ok"
	hint.position = Vector2(9, 100)
	_panel.add_child(hint)


func _refresh() -> void:
	if _panel == null:
		return
	for i in ROWS.size():
		var row: StringName = ROWS[i][0]
		_labels[i].text = ("> " if i == _picked else "  ") + ROWS[i][1]
		_labels[i].add_theme_color_override("font_color", PixelStyle.GOLD if i == _picked else PixelStyle.CREAM)
		if BUS_OF.has(row):
			(_values[row] as Label).text = "< %d%% >" % roundi(_volumes[BUS_OF[row]] * 100.0)
		elif row == &"screen":
			(_values[row] as Label).text = "< %s >" % ("Ya" if _fullscreen else "Tidak")
