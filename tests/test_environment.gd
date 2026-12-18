extends SceneTree
## Behaviour tests for time, light, weather and the shaders behind them.
## Run through tests/run_tests.ps1.

const GAME := "res://scenes/world/game.tscn"
const HOUSE := "res://scenes/areas/raka_house/ground_floor.tscn"

var _passed := 0
var _failed := 0
var _game: Node
var _time: Node
var _light: Node
var _weather: Node


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	for test_name: String in [
		"test_time_passes",
		"test_periods",
		"test_clock_and_light_follow_time",
		"test_light_changes_smoothly",
		"test_lamps_at_night",
		"test_shadows_follow_the_sun",
		"test_time_survives_a_change_of_area",
		"test_weather_is_up_to_the_area",
		"test_rain_wets_the_ground",
		"test_wind_reaches_everything",
		"test_effects_can_be_turned_down",
		"test_a_plain_area_needs_nothing",
		"test_shader_library",
		"test_visual_debug_is_hidden",
		"test_no_stale_pictures",
		"test_the_dark_covers_everything",
	]:
		var finished: bool = await call(test_name)
		if not finished:
			_check(false, "%s did not finish" % test_name)
		for action: String in ["move_left", "move_right", "jump", "run", "interact", "cancel", "dialogue_advance"]:
			Input.action_release(action)
		Engine.time_scale = 1.0
		if is_instance_valid(_game):
			_game.queue_free()
			await process_frame
		_game = null
	print("RESULT: %d passed, %d failed" % [_passed, _failed])
	# Real time, not frames: the sound thread lets go of stopped sounds at its own pace.
	for i in 5:
		OS.delay_msec(60)
		await process_frame
	quit(1 if _failed > 0 else 0)


func _check(condition: bool, label: String) -> void:
	if condition:
		_passed += 1
		print("  ok   ", label)
	else:
		_failed += 1
		print("  FAIL ", label)


func _frames(count: int) -> void:
	for i in count:
		await physics_frame
		await _loaded()


## The next area is read from disk behind a black screen. That takes as long as the disk needs,
## while frames without a window fly by, so they do not count as time that has passed.
func _loaded() -> void:
	while is_instance_valid(_game) and bool(_game.get("is_transitioning")) and (_game.get_node("Fade/Black") as ColorRect).color.a >= 1.0:
		await process_frame


func _start() -> Player:
	_game = (load(GAME) as PackedScene).instantiate()
	_game.set("play_intro", false)
	root.add_child(_game)
	await _frames(60)
	_time = _node("WorldTime")
	_light = _node("Environment")
	_weather = _node("Weather")
	return _node("Player") as Player


func _node(path: String) -> Node:
	return _game.get_node_or_null(path)


func _at(hour: int, minute: int = 0) -> void:
	_time.call("set_time", hour, minute)
	await _frames(2)


func _ambient() -> Color:
	return (_light as CanvasModulate).color


func _lamps() -> Array[Node]:
	return _node("Area").find_children("*", "PointLight2D", true, false)


func _param(node: Node, parameter: StringName) -> Variant:
	return ((node as CanvasItem).material as ShaderMaterial).get_shader_parameter(parameter)


func test_time_passes() -> bool:
	await _start()
	_check(_time != null, "the game keeps time")
	_time.set("minutes", 600.0)
	_time.set("speed", 30.0)
	await _frames(60)
	_check(absf(float(_time.get("minutes")) - 630.0) < 1.5, "at the speed it is given (%.1f)" % float(_time.get("minutes")))
	_time.call("pause")
	var held: float = _time.get("minutes")
	await _frames(30)
	_check(_time.get("minutes") == held, "it can be paused")
	_time.call("resume")
	await _frames(10)
	_check(_time.get("minutes") > held, "and go on")
	await _at(23, 59)
	_time.set("speed", 60.0)
	await _frames(10)
	_check(_time.call("hour") == 0, "midnight starts a new day")
	return true


func test_periods() -> bool:
	await _start()
	_time.call("pause")
	var heard: Array[StringName] = []
	_time.connect(&"period_changed", func(period: StringName) -> void: heard.append(period))
	for spec: Array in [[4, 59, &"night"], [5, 0, &"morning"], [9, 59, &"morning"], [10, 0, &"afternoon"],
			[15, 0, &"golden"], [17, 59, &"golden"], [18, 0, &"night"], [0, 0, &"night"]]:
		await _at(spec[0], spec[1])
		_check(_time.call("period") == spec[2], "%02d:%02d is %s" % spec)
	_check(heard == [&"night", &"morning", &"afternoon", &"golden", &"night"], "each change is told once %s" % [heard])
	return true


func test_clock_and_light_follow_time() -> bool:
	await _start()
	_time.call("pause")
	await _at(12, 5)
	_check((_node("HUD/Card/Clock") as Label).text == "12:05", "the HUD shows the same time")
	var noon := _ambient()
	var rays: float = _param(_node("Atmosphere/Grade"), &"rays")
	await _at(17)
	var golden := _ambient()
	_check(golden.r / golden.b > noon.r / noon.b + 0.1, "late light is warmer")
	_check(float(_param(_node("Atmosphere/Grade"), &"rays")) > rays, "with longer rays")
	await _at(22)
	var night := _ambient()
	_check(night.get_luminance() < noon.get_luminance() * 0.65 and night.b > night.r, "night is dark and blue")
	_check(night.get_luminance() > 0.3, "but people can still be seen")
	return true


func test_light_changes_smoothly() -> bool:
	await _start()
	_time.call("pause")
	var last := Color.BLACK
	var worst := 0.0
	for step in 24 * 12 + 1:
		_time.set("minutes", step * 5.0)
		await _frames(1)
		var now := _ambient()
		if step > 0:
			worst = maxf(worst, maxf(absf(now.r - last.r), maxf(absf(now.g - last.g), absf(now.b - last.b))))
		last = now
	_check(worst > 0.0 and worst < 0.05, "never more than a small step in five minutes (%.3f)" % worst)
	return true


func test_lamps_at_night() -> bool:
	await _start()
	_time.call("pause")
	await _at(12)
	_check(_lamps().size() >= 8, "lamps, stalls and windows have lights (%d)" % _lamps().size())
	_check(_lamps().all(func(l: PointLight2D) -> bool: return not l.enabled), "all off by day, so they cost nothing")
	var glow := _node("Area/Effects/LampGlows/Glow1") as CanvasItem
	_check(not glow.visible, "and no halo in broad daylight")
	_check(not (_node("Area/Background/Sky/SkyLight") as CanvasItem).visible, "nor a sky layer with nothing to show")
	await _at(22)
	await _frames(10)
	# Lights the camera cannot see are switched off to save work (the director's budget), so
	# "on" means: every one whose pool reaches the screen is on, and there are some.
	var camera := (_node("Area") as Node).get_viewport().get_camera_2d()
	var seen := _lamps().filter(func(l: PointLight2D) -> bool:
			var offset := (l.global_position - camera.get_screen_center_position()).abs() - Vector2(213, 120)
			return offset.x < float(l.get("radius")) * 0.8 and offset.y < float(l.get("radius")) * 0.8)
	_check(seen.size() >= 1 and seen.all(func(l: PointLight2D) -> bool: return l.enabled and l.energy > 0.2), "every light in view is on at night (%d)" % seen.size())
	_check(_lamps().any(func(l: PointLight2D) -> bool: return not l.enabled), "and the ones far off the screen are not working")
	_check(glow.visible, "with their halos")
	var town := _node("Area/Background/Mid/Art")
	_check(float(_param(town, &"level")) > 0.9, "the town's windows are lit")
	_check(float(_param(_node("Area/Background/Sky/SkyLight"), &"level")) > 0.9, "under the stars")
	# Only one old lamp is allowed to flicker.
	var unsteady := _lamps().filter(func(l: Node) -> bool: return bool(l.get("flickers")))
	_check(unsteady.size() <= 1, "they do not all flicker")
	return true


func test_shadows_follow_the_sun() -> bool:
	await _start()
	_time.call("pause")
	var shadows := _node("Area/Shadows")
	var hall: Node2D = shadows.call("shadow_of", _node("Area/Scenery/waiting_hall"))
	await _at(7, 30)
	var morning := hall.transform.y.x
	await _at(17)
	_check(signf(hall.transform.y.x) != signf(morning), "they fall the other way in the evening")
	var strong := (shadows.get_node("Figures") as CanvasItem).modulate.a
	await _at(22)
	_check((shadows.get_node("Figures") as CanvasItem).modulate.a < strong * 0.7, "and are faint by moonlight")
	return true


func test_time_survives_a_change_of_area() -> bool:
	await _start()
	_time.call("pause")
	await _at(21, 30)
	var outside := _ambient()
	await _game.call("change_area", HOUSE, &"Start")
	_check(_time.call("hour") == 21, "it is still evening indoors")
	_check(not _ambient().is_equal_approx(outside), "but the room has its own light")
	await _game.call("change_area", "res://scenes/areas/station_arunika/station_arunika.tscn", &"FromHouse")
	_check(_ambient().is_equal_approx(outside), "and outside the night is as it was")
	return true


func test_weather_is_up_to_the_area() -> bool:
	await _start()
	_check(_weather.get("state") == &"clear", "the station is sunny")
	_weather.call("change", &"heavy_rain")
	_check(_weather.get("state") == &"clear", "and refuses rain, as its profile says")
	_weather.call("change", &"cloudy", true)
	_check(_weather.get("state") == &"cloudy", "unless it is forced for a test")
	await _game.call("change_area", HOUSE, &"Start")
	_check(_weather.get("state") == &"clear", "the next area starts with weather of its own")
	return true


func test_rain_wets_the_ground() -> bool:
	await _start()
	_time.call("pause")
	await _at(12)
	var puddles := get_nodes_in_group(&"wet")
	_check(puddles.size() >= 3 and puddles.all(func(p: CanvasItem) -> bool: return not p.visible), "dry ground draws no water")
	var bright := _ambient().get_luminance()
	_weather.call("change", &"heavy_rain", true)
	Engine.time_scale = 4.0
	await _frames(1200)
	Engine.time_scale = 1.0
	_check(puddles.all(func(p: CanvasItem) -> bool: return p.visible), "puddles gather")
	_check(float(_param(puddles[0], &"wetness")) > 0.8, "and fill up")
	_check(_weather.find_children("*", "CPUParticles2D", false, false).any(func(p: CPUParticles2D) -> bool: return p.emitting), "drops fall")
	_check((_weather.get_node("Sound") as AudioStreamPlayer).playing, "and can be heard")
	_check(_ambient().get_luminance() < bright * 0.95, "under a grey sky")
	_weather.call("change", &"clear", true)
	await _frames(3600)
	_check(puddles.all(func(p: CanvasItem) -> bool: return not p.visible), "afterwards it dries")
	_check(not (_weather.get_node("Sound") as AudioStreamPlayer).playing, "and is quiet")
	return true


func test_wind_reaches_everything() -> bool:
	await _start()
	var tree := _node("Area/Effects/Trees/Tree2")
	var grass := _node("Area/Foreground/Art")
	var calm: float = _param(tree, &"wind")
	_light.set("wind_scale", 2.0)
	await _frames(2)
	_check(is_equal_approx(_param(tree, &"wind"), calm * 2.0), "trees")
	_check(is_equal_approx(_param(grass, &"wind"), calm * 2.0), "grass")
	var shadow := _node("Area/Shadows").call("shadow_of", tree) as Node
	_check(is_equal_approx(_param(shadow, &"wind"), calm * 2.0), "and the tree's shadow with it")
	return true


func test_effects_can_be_turned_down() -> bool:
	await _start()
	_time.call("pause")
	await _at(22)
	for knob: String in ["grade_scale", "light_scale", "particle_scale", "wind_scale"]:
		_light.set(knob, 0.0)
	await _frames(3)
	_check(not (_node("Atmosphere/Grade") as CanvasItem).visible, "the screen shader")
	_check(_lamps().all(func(l: PointLight2D) -> bool: return not l.enabled), "the lamps")
	_check(not (_node("Area/Effects/Motes") as CanvasItem).visible, "the dust")
	_check(is_zero_approx(_param(_node("Area/Effects/Trees/Tree1"), &"wind")), "the wind")
	return true


func test_a_plain_area_needs_nothing() -> bool:
	await _start()
	_time.call("pause")
	await _at(23)
	var plain := PackedScene.new()
	var area := Node2D.new()
	area.set_script(load("res://scripts/world/area.gd"))
	var spawns := Node2D.new()
	spawns.name = "SpawnPoints"
	area.add_child(spawns)
	spawns.owner = area
	var start := Marker2D.new()
	start.name = "Start"
	spawns.add_child(start)
	start.owner = area
	plain.pack(area)
	area.free()
	ResourceSaver.save(plain, "user://plain_light.tscn")
	await _game.call("change_area", "user://plain_light.tscn", &"Start")
	DirAccess.remove_absolute(ProjectSettings.globalize_path("user://plain_light.tscn"))
	_check(_ambient() == Color.WHITE, "without a profile nothing is tinted")
	_check(not (_node("Atmosphere/Grade") as CanvasItem).visible, "and no shader runs")
	_weather.call("change", &"light_rain", true)
	await _frames(30)
	_check(_weather.get("state") == &"light_rain", "weather does not need puddles to work")
	return true


## Compilation itself only happens with a window; tools/capture_visuals.gd covers that.
func test_shader_library() -> bool:
	var used := ""
	for path: String in ["res://tools/build_station.gd", "res://tools/area_builder.gd", "res://tools/build_raka_house.gd", "res://tools/build_jalan.gd", "res://scenes/world/game.tscn", "res://scenes/dev/water_preview.tscn", "res://scripts/cinematic/morning_call.gd", "res://scripts/world/storm.gd", "res://tools/build_gunung.gd", "res://tools/build_fantasi.gd", "res://scripts/world/gunung_life.gd", "res://tools/build_rumah_mbah.gd", "res://tools/build_kabut.gd", "res://scripts/menu/menu_background.gd", "res://scripts/menu/menu_ambient.gd", "res://scripts/vfx/supernatural_aura.gd"]:
		used += FileAccess.get_file_as_string(path)
	for folder: String in ["environment", "lighting", "weather"]:
		for file in DirAccess.get_files_at("res://shaders/" + folder):
			if not file.ends_with(".gdshader"):
				continue
			var shader := load("res://shaders/%s/%s" % [folder, file]) as Shader
			_check(shader != null and shader.code.begins_with("shader_type canvas_item;"), "%s loads" % file)
			_check(file.get_basename() in used, "%s is really used" % file)
	return true


func test_visual_debug_is_hidden() -> bool:
	await _start()
	var panel := _node("VisualDebug") as CanvasLayer
	_check(panel != null and not panel.visible, "the test panel stays out of sight")
	if panel == null:
		return false
	var event := InputEventAction.new()
	event.action = &"debug_visuals"
	event.pressed = true
	Input.parse_input_event(event)
	await _frames(3)
	_check(panel.visible, "until a developer asks for it")
	(panel.find_child("night", true, false) as Button).pressed.emit()
	await _frames(3)
	_check(_time.call("period") == &"night", "its buttons set the time")
	(panel.find_child("light_rain", true, false) as Button).pressed.emit()
	_check(_weather.get("state") == &"light_rain", "and the weather")
	_check(not FileAccess.get_file_as_string("res://project.godot").contains("debug_visuals"), "its key is not a game control")
	return true


## An area keeps where each picture lies on its sheet. Redrawing a sheet moves them, and an
## area that is not rebuilt then shows pieces of something else.
func test_no_stale_pictures() -> bool:
	var sheets := {}
	for path: String in _area_scenes("res://scenes/areas"):
		var area := (load(path) as PackedScene).instantiate()
		var wrong := PackedStringArray()
		for sprite: Sprite2D in area.find_children("*", "Sprite2D", true, false):
			if not sprite.region_enabled or sprite.texture == null:
				continue
			var listing := sprite.texture.resource_path.get_basename() + ".json"
			if not sheets.has(listing):
				sheets[listing] = _regions(listing)
			if not (sheets[listing] as Array).is_empty() and not (sheets[listing] as Array).any(func(r: Rect2) -> bool: return r.encloses(sprite.region_rect)):
				wrong.append(sprite.name)
		_check(wrong.is_empty(), "%s shows whole pictures %s" % [path.get_file(), ", ".join(wrong)])
		area.free()
	return true


func _area_scenes(folder: String) -> PackedStringArray:
	var found := PackedStringArray()
	for sub in DirAccess.get_directories_at(folder):
		found.append_array(_area_scenes(folder.path_join(sub)))
	for file in DirAccess.get_files_at(folder):
		if file.ends_with(".tscn"):
			found.append(folder.path_join(file))
	return found


func _regions(listing: String) -> Array:
	if not FileAccess.file_exists(listing):
		return []
	var data: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(listing))
	return (data["meta"].get("slices", []) as Array).map(func(slice: Dictionary) -> Rect2:
		var box: Dictionary = slice["keys"][0]["bounds"]
		return Rect2(box["x"], box["y"], box["w"], box["h"]))


func test_the_dark_covers_everything() -> bool:
	await _start()
	var black := _node("Fade/Black") as ColorRect
	var screen := Rect2(Vector2.ZERO, root.get_visible_rect().size)
	_check(black.get_global_rect().encloses(screen), "the dark between two areas covers the whole screen (%s)" % black.get_global_rect())
	var darkest := [0.0]
	var swapped_in_the_dark := [false]
	var first := _node("Area").get_instance_id()
	var watch := func() -> void:
		darkest[0] = maxf(darkest[0], black.color.a)
		if _node("Area") and _node("Area").get_instance_id() != first and black.color.a < 1.0 and darkest[0] < 1.0:
			swapped_in_the_dark[0] = true
	process_frame.connect(watch)
	await _game.call("change_area", HOUSE, &"Start")
	process_frame.disconnect(watch)
	_check(darkest[0] == 1.0 and not swapped_in_the_dark[0], "areas change only behind it")
	_check(is_zero_approx(black.color.a), "and then it is gone")
	return true
