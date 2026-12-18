extends SceneTree
## The main menu: its world moves, its four buttons work, Esc clears the screen and brings the
## menu back, and settings survive. Run through tests/run_tests.ps1.

const MENU := "res://scenes/menu/main_menu.tscn"
const GAME := "res://scenes/world/game.tscn"
const SAVE := "user://test_menu_settings.cfg"

var _passed := 0
var _failed := 0


func _initialize() -> void:
	_run.call_deferred()


func _check(condition: bool, label: String) -> void:
	if condition:
		_passed += 1
		print("  ok   ", label)
	else:
		_failed += 1
		print("  FAIL ", label)


func _wait(frames: int) -> void:
	for i in frames:
		await process_frame


func _press(action: StringName) -> void:
	var event := InputEventAction.new()
	event.action = action
	event.pressed = true
	Input.parse_input_event(event)
	Input.flush_buffered_events()
	await _wait(2)
	event = InputEventAction.new()
	event.action = action
	Input.parse_input_event(event)
	Input.flush_buffered_events()
	await _wait(70)


func _run() -> void:
	if not ResourceLoader.exists(MENU):
		_check(false, "the main menu scene exists")
		print("RESULT: 0 passed, 1 failed")
		quit(1)
		return
	DirAccess.remove_absolute(SAVE)
	var settings: GDScript = load("res://scripts/systems/game_settings.gd")
	settings.set("path", SAVE)
	var menu := (load(MENU) as PackedScene).instantiate()
	root.add_child(menu)
	current_scene = menu
	await _wait(100)

	for part in ["Background", "FallingLeaves", "SleepingCat", "Ambient", "UI", "SettingsPanel", "CreditsPanel"]:
		_check(menu.has_node(part), "it has its %s" % part)
	var ui := menu.get_node("UI")
	var leaves := menu.get_node("FallingLeaves")
	var cat := menu.get_node("SleepingCat")
	var first: Vector2 = leaves.get_child(0).position
	var frames_seen := {}
	for i in 240:
		await process_frame
		frames_seen[cat.call("frame_id")] = true
	_check(leaves.get_child(0).position != first, "leaves fall")
	_check(frames_seen.size() > 2, "the cat breathes")
	_check(menu.get_node("Background").find_children("Kabut*", "", true, false).size() >= 2, "there is mist in layers")

	var scenery := menu.get_node("Background")
	_check(scenery.find_children("SinarDewa", "ColorRect", true, false).size() == 1, "there are god rays")
	_check(scenery.find_children("Awan*", "", true, false).size() >= 1, "there are clouds")
	var birds := scenery.find_child("Burung", true, false) as Node2D
	_check(birds != null, "there are birds")
	if birds:
		var was: Vector2 = birds.call("lead")
		await _wait(40)
		_check(birds.call("lead") != was, "the birds fly")
	for part: Array in [["KilauAir", "the paddies shimmer"], ["Bintang", "there are stars"], ["Asap", "the house smokes"], ["Grade", "there is a colour grade"], ["Bayangan", "leaf shadows fall on the foreground"], ["CahayaBenda", "the lantern lights what is around it"], ["KunangRumput", "fireflies live in the grass"]]:
		_check(scenery.find_child(part[0], true, false) != null, part[1])
	_check(menu.get_node("Ambient").find_child("Ngengat", true, false) != null, "a moth circles the lantern")
	var flies := scenery.find_child("KunangRumput", true, false)
	if flies:
		var seen: Vector2 = flies.call("lead")
		await _wait(60)
		_check(flies.call("lead") != seen, "the fireflies drift")
	_check(ui.call("selected") == &"play", "Play is selected to begin with")
	await _press(&"ui_down")
	_check(ui.call("selected") == &"settings", "the keyboard moves the selection")
	ui.call("hover", &"credits")
	_check(ui.call("selected") == &"credits", "the mouse moves the selection")

	await _press(&"cancel")
	_check(not ui.call("is_shown"), "Esc hides the menu")
	_check(not (ui.get_node("Root") as Control).visible, "nothing of it is left on screen")
	first = leaves.get_child(0).position
	await _wait(30)
	_check(leaves.get_child(0).position != first, "the world keeps moving while it is hidden")
	await _press(&"cancel")
	_check(ui.call("is_shown") and (ui.get_node("Root") as Control).visible, "Esc brings it back")

	var panel := menu.get_node("SettingsPanel")
	ui.call("choose", &"settings")
	await _wait(70)
	_check(panel.call("is_open"), "Settings opens")
	for key: StringName in [&"master", &"music", &"sfx", &"fullscreen", &"vsync", &"resolution", &"hide_ui", &"back"]:
		_check(key in panel.call("rows"), "Settings has %s" % key)
	panel.call("set_value", &"master", 0.6)
	panel.call("set_value", &"music", 0.3)
	panel.call("set_value", &"sfx", 0.7)
	panel.call("set_value", &"vsync", false)
	panel.call("set_value", &"hide_ui", true)
	var file := ConfigFile.new()
	_check(file.load(SAVE) == OK, "settings are written to disk")
	_check(is_equal_approx(file.get_value("audio", "Master", -1.0), 0.6), "master volume is kept")
	_check(is_equal_approx(file.get_value("audio", "Music", -1.0), 0.3), "music volume is kept")
	_check(is_equal_approx(file.get_value("audio", "SFX", -1.0), 0.7), "sfx volume is kept")
	_check(file.get_value("video", "vsync", true) == false, "vsync is kept")
	_check(file.get_value("ui", "hide", false) == true, "Hide UI is kept")
	await _press(&"cancel")
	_check(not panel.call("is_open") and ui.call("is_shown"), "Esc in Settings goes back, and does not hide the menu")
	settings.set("values", {})
	settings.call("load_settings")
	_check(is_equal_approx(settings.call("get_value", &"music"), 0.3), "settings are read back on the next start")

	var credits := menu.get_node("CreditsPanel")
	ui.call("choose", &"credits")
	await _wait(70)
	_check(credits.call("is_open"), "Credits opens")
	_check("A Muis Production" in str(credits.call("text")), "Credits names A Muis Production")
	credits.call("close")
	await _wait(70)
	_check(not credits.call("is_open"), "Back leaves Credits")

	var quits := [0]
	menu.set("quitter", func() -> void: quits[0] += 1)
	ui.call("choose", &"quit")
	await _wait(10)
	_check(quits[0] == 1, "Quit quits")

	ui.call("choose", &"play")
	for i in 400:
		await process_frame
		if current_scene and current_scene.scene_file_path == GAME:
			break
	_check(current_scene != null and current_scene.scene_file_path == GAME, "Play starts the game")
	await _wait(10)
	var in_game := current_scene.get_node_or_null("Settings") if current_scene else null
	_check(in_game != null, "the game has its settings menu")
	if in_game and in_game.has_method("set_hide_ui"):
		var hud := current_scene.get_node("HUD").get_child(0) as CanvasItem
		_check(root.canvas_cull_mask & hud.visibility_layer == 0, "the game starts with the HUD hidden, as chosen")
		in_game.call("set_hide_ui", false)
		_check(root.canvas_cull_mask & hud.visibility_layer != 0, "the HUD comes back")
		in_game.call("set_hide_ui", true)
		_check(root.canvas_cull_mask & hud.visibility_layer == 0, "and hides again")
		var kept := ConfigFile.new()
		kept.load(SAVE)
		_check(kept.get_value("ui", "hide", false) == true, "the in-game choice is kept")
		_check(is_equal_approx(kept.get_value("audio", "Master", -1.0), 0.6), "and leaves the other settings alone")
	else:
		_check(false, "the in-game settings have Hide UI")
	DirAccess.remove_absolute(SAVE)
	print("RESULT: %d passed, %d failed" % [_passed, _failed])
	for i in 5:
		OS.delay_msec(60)
		await process_frame
	quit(1 if _failed > 0 else 0)
