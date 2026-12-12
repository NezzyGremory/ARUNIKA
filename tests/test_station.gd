extends SceneTree
## Behaviour tests for Station Arunika. Run through tests/run_tests.ps1.

const GAME := "res://scenes/world/game.tscn"
const STATION := "res://scenes/areas/station_arunika/station_arunika.tscn"
const HOUSE := "res://scenes/areas/raka_house/raka_house_placeholder.tscn"
const WIDTH := 1536.0
const FLOOR_Y := 192.0

var _passed := 0
var _failed := 0
var _game: Node


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	var tests: Array[String] = [
		"test_project_starts_in_the_game_scene",
		"test_station_loads",
		"test_player_spawns_on_the_platform",
		"test_walk_and_run_in_station",
		"test_whole_station_is_walkable",
		"test_crate_can_be_jumped_on",
		"test_camera_stays_inside",
		"test_examine_objects",
		"test_talk_to_npc",
		"test_station_population",
		"test_tutorial_steps",
		"test_npcs_match_rakas_detail",
		"test_atmosphere",
		"test_faces_and_activities",
		"test_city_cat_and_details",
		"test_exit_changes_area",
	]
	for test_name in tests:
		var finished: bool = await call(test_name)
		if not finished:
			_check(false, "%s did not finish" % test_name)
		for action in ["move_left", "move_right", "jump", "run", "interact", "cancel"]:
			Input.action_release(action)
		if is_instance_valid(_game):
			_game.queue_free()
			await process_frame
		_game = null
	print("RESULT: %d passed, %d failed" % [_passed, _failed])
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


func _tap(action: String) -> void:
	Input.action_press(action)
	await _frames(2)
	Input.action_release(action)
	await _frames(2)


## Starts the game and waits for the opening fade. Null if it cannot load.
func _start() -> CharacterBody2D:
	if not ResourceLoader.exists(GAME):
		_check(false, "game scene exists")
		return null
	_game = (load(GAME) as PackedScene).instantiate()
	root.add_child(_game)
	await _frames(60)
	return _game.get_node_or_null("Player") as CharacterBody2D


func _move(player: CharacterBody2D, x: float) -> void:
	player.position = Vector2(x, FLOOR_Y)
	await _frames(6)


func _node(path: String) -> Node:
	return _game.get_node_or_null(path)


func _panel() -> Control:
	return _node("InteractionUI/MessagePanel") as Control


func _message() -> String:
	return (_node("InteractionUI/MessagePanel/Text") as Label).text


func _step() -> StringName:
	return _node("TutorialUI").call("current_step")


func test_project_starts_in_the_game_scene() -> bool:
	_check(ProjectSettings.get_setting("application/run/main_scene", "") == GAME, "project starts in game.tscn")
	return true


func test_station_loads() -> bool:
	var player := await _start()
	if player == null:
		return false
	var area := _node("Area")
	_check(area != null and area.scene_file_path == STATION, "station is the first area")
	for part in ["Background", "Ground", "Scenery", "Interactables", "NPCs", "Exit", "SpawnPoints"]:
		_check(area != null and area.has_node(part), "station has %s" % part)
	_check(area != null and area.get("bounds") == Rect2(0, 0, WIDTH, 240), "station bounds are 1536 x 240")
	return true


func test_player_spawns_on_the_platform() -> bool:
	var player := await _start()
	if player == null:
		return false
	_check(player.is_on_floor(), "player stands on the platform")
	_check(absf(player.position.y - FLOOR_Y) < 1.0, "platform height is 192 (got %.1f)" % player.position.y)
	_check(absf(player.position.x - 120.0) < 1.0, "player spawns by the train door")
	return true


func test_walk_and_run_in_station() -> bool:
	var player := await _start()
	if player == null:
		return false
	Input.action_press("move_right")
	await _frames(5)
	var x := player.position.x
	await _frames(60)
	_check(absf(player.position.x - x - 45.0) < 3.0, "walks at 45 px/s")
	Input.action_press("run")
	await _frames(5)
	x = player.position.x
	await _frames(60)
	_check(absf(player.position.x - x - 100.0) < 4.0, "Shift runs at 100 px/s")
	return true


func test_whole_station_is_walkable() -> bool:
	var player := await _start()
	if player == null:
		return false
	_node("Area/Exit").set("monitoring", false)
	await _move(player, 12.0)
	Input.action_press("move_right")
	Input.action_press("run")
	var stuck := 0
	var last := player.position.x
	for i in 1100:
		await _frames(1)
		if player.position.x >= WIDTH - 24.0:
			break
		stuck = stuck + 1 if player.position.x - last < 0.5 else 0
		last = player.position.x
		if stuck > 10:
			break
	_check(player.position.x >= WIDTH - 24.0, "runs from one end to the other (reached %.0f)" % player.position.x)
	Input.action_release("move_right")
	Input.action_press("move_left")
	await _frames(1000)
	_check(player.position.x < 16.0, "runs back again (reached %.0f)" % player.position.x)
	_check(player.position.x > 0.0, "the left end is closed")
	return true


func test_crate_can_be_jumped_on() -> bool:
	var player := await _start()
	if player == null:
		return false
	var crate := _node("Area/Ground/Crate") as Node2D
	if crate == null:
		_check(false, "crate exists")
		return false
	await _move(player, crate.position.x)
	Input.action_press("jump")
	await _frames(2)
	Input.action_release("jump")
	await _frames(60)
	_check(player.is_on_floor() and player.position.y < FLOOR_Y - 16.0, "can stand on the crate (y %.0f)" % player.position.y)
	Input.action_press("move_right")
	await _frames(90)
	_check(absf(player.position.y - FLOOR_Y) < 1.0, "walks off the crate again")
	return true


func test_camera_stays_inside() -> bool:
	var player := await _start()
	if player == null:
		return false
	var camera := player.get_node("Camera2D") as Camera2D
	for x: float in [12.0, WIDTH - 40.0]:
		_node("Area/Exit").set("monitoring", false)
		await _move(player, x)
		camera.reset_smoothing()
		await _frames(5)
		var centre := camera.get_screen_center_position()
		_check(centre.x >= 212.5 and centre.x <= WIDTH - 212.5, "camera inside the area at x=%.0f" % x)
		_check(absf(centre.y - 120.0) < 1.0, "camera height fixed at x=%.0f" % x)
	return true


func test_examine_objects() -> bool:
	var player := await _start()
	if player == null:
		return false
	var points := _node("Area/Interactables")
	_check(points != null and points.get_child_count() >= 6, "at least six things to examine")
	if points == null:
		return false
	for point: Node2D in points.get_children():
		await _move(player, point.position.x)
		await _tap("interact")
		var shown: bool = _panel().visible and _message() == point.get("message")
		_check(shown, "%s can be examined" % point.name)
		await _tap("cancel")
	return true


func test_talk_to_npc() -> bool:
	var player := await _start()
	if player == null:
		return false
	for npc_name in ["Vendor", "Officer"]:
		var talk := _node("Area/NPCs/%s/Talk" % npc_name) as Node2D
		if talk == null:
			_check(false, "%s can be talked to" % npc_name)
			continue
		await _move(player, talk.global_position.x)
		var lines: PackedStringArray = talk.call("get_lines")
		_check(lines.size() >= 2, "%s has a short conversation" % npc_name)
		var all_shown := true
		for line in lines:
			await _tap("interact")
			all_shown = all_shown and _panel().visible and _message().ends_with(line)
		_check(all_shown, "%s: each press shows the next line" % npc_name)
		_check(_message().begins_with(talk.get("speaker_name")), "%s is named" % npc_name)
		await _tap("interact")
		_check(not _panel().visible, "%s: conversation closes after the last line" % npc_name)
	return true


func test_station_population() -> bool:
	var player := await _start()
	if player == null:
		return false
	var npcs := _node("Area/NPCs")
	if npcs == null:
		_check(false, "NPCs exist")
		return false
	var kinds := {}
	for npc in npcs.get_children():
		kinds[npc.get("kind")] = true
		_check(npc.find_children("*", "PhysicsBody2D", true, false).is_empty(), "%s cannot block Raka" % npc.name)
	_check(kinds.size() >= 5, "standing, sitting, walking, vendor and officer (got %d kinds)" % kinds.size())
	var walker: Node2D
	for npc: Node2D in npcs.get_children():
		if npc.get("walk_range") > 0.0:
			walker = npc
			break
	if walker == null:
		_check(false, "someone walks")
		return false
	await _move(player, walker.position.x)
	var before := walker.position.x
	await _frames(60)
	_check(absf(walker.position.x - before) > 5.0, "a passenger walks while on screen")
	await _move(player, 12.0 if walker.position.x > 700.0 else WIDTH - 60.0)
	player.get_node("Camera2D").call("reset_smoothing")
	await _frames(20)
	before = walker.position.x
	await _frames(60)
	_check(is_equal_approx(walker.position.x, before), "off-screen passengers are paused")
	return true


func test_tutorial_steps() -> bool:
	var player := await _start()
	if player == null or _node("TutorialUI") == null:
		return false
	_check(_step() == &"walk", "tutorial starts with walking")
	Input.action_press("move_right")
	await _frames(100)
	_check(_step() == &"run", "then running")
	Input.action_press("run")
	await _frames(20)
	Input.action_release("run")
	Input.action_release("move_right")
	_check(_step() == &"interact", "then interaction")
	var points := _node("Area/Interactables")
	var bench := points.get_node("InfoBoard") as Node2D
	await _move(player, bench.position.x)
	await _tap("interact")
	await _tap("cancel")
	_check(_step() == &"talk", "then talking")
	var vendor := _node("Area/NPCs/Vendor/Talk") as Node2D
	await _move(player, vendor.global_position.x)
	await _tap("interact")
	await _tap("cancel")
	_check(_step() == &"schedule", "then the schedule board")
	await _move(player, (points.get_node("ScheduleBoard") as Node2D).position.x)
	await _tap("interact")
	await _tap("cancel")
	_check(_step() == &"exit", "then the exit")
	await _move(player, 120.0)
	Input.action_press("move_right")
	await _frames(60)
	_check(_step() == &"exit", "finished hints do not come back")
	_check((_node("TutorialUI/Panel") as Control).get_global_rect().end.x <= 426.0, "hint fits the screen")
	return true


func test_exit_changes_area() -> bool:
	var player := await _start()
	if player == null:
		return false
	var station := _node("Area")
	var player_id := player.get_instance_id()
	await _move(player, 1450.0)
	Input.action_press("move_right")
	Input.action_press("run")
	await _frames(90)
	Input.action_release("move_right")
	Input.action_release("run")
	await _frames(60)
	var area := _node("Area")
	_check(area != null and area.scene_file_path == HOUSE, "exit leads to the house placeholder")
	_check(not is_instance_valid(station), "the station is unloaded")
	_check(root.find_children("*", "CharacterBody2D", true, false).size() == 1, "there is only one player")
	_check(player.get_instance_id() == player_id and player.get_parent() == _game, "the same player carries over")
	_check(player.is_on_floor(), "player arrives standing")
	_check(bool(_game.call("has_flag", &"station_arunika_done")), "session remembers the station")
	_check(not (_node("TutorialUI/Panel") as Control).visible, "station hints stay behind")
	_check(not bool(_game.get("is_transitioning")), "the fade finishes")
	return true


## Same canvas as Raka, shaded with many tones, and alive while standing.
func test_npcs_match_rakas_detail() -> bool:
	var player := await _start()
	if player == null:
		return false
	var looks := {}
	for npc in _node("Area/NPCs").get_children():
		var sprite := npc.get_node_or_null("Sprite") as AnimatedSprite2D
		if sprite == null:
			_check(false, "%s has a sprite" % npc.name)
			continue
		var frames := sprite.sprite_frames
		var first := frames.get_frame_texture(&"idle", 0) as AtlasTexture
		if looks.has(first.region.position.y):
			continue
		looks[first.region.position.y] = true
		var image := first.get_image()
		var colours := {}
		var soft := 0
		for y in image.get_height():
			for x in image.get_width():
				var pixel := image.get_pixel(x, y)
				if pixel.a > 0.0:
					colours[pixel.to_html()] = true
					if pixel.a < 1.0:
						soft += 1
		_check(image.get_size() == Vector2i(48, 64), "%s: 48 x 64 like Raka" % npc.name)
		_check(colours.size() >= 12, "%s: shaded with 12+ colours (got %d)" % [npc.name, colours.size()])
		_check(soft == 0, "%s: no blurry pixels" % npc.name)
		for animation: StringName in [&"idle", &"walk"]:
			var shapes := {}
			for i in frames.get_frame_count(animation):
				shapes[frames.get_frame_texture(animation, i).get_image().get_data()] = true
			_check(shapes.size() >= 3, "%s: %s has 3+ different frames (got %d)" % [npc.name, animation, shapes.size()])
	_check(looks.size() >= 8, "eight different people (got %d)" % looks.size())
	return true


func test_atmosphere() -> bool:
	var player := await _start()
	if player == null:
		return false
	var effects := _node("Area/Effects")
	if effects == null:
		_check(false, "station has effects")
		return false
	for part in ["LampGlows", "SunBeams", "Motes", "Leaves", "Birds", "Cat"]:
		_check(effects.has_node(part), "effects include %s" % part)
	_check(effects.get_node("LampGlows").get_child_count() == 6, "every lamp glows")
	_check(effects.find_children("*", "CollisionObject2D", true, false).is_empty(), "effects never collide")
	_check(player.has_node("Shadow"), "Raka casts a shadow")
	for npc in _node("Area/NPCs").get_children():
		_check(npc.has_node("Shadow"), "%s casts a shadow" % npc.name)
	var clouds := _node("Area/Background/Clouds") as Parallax2D
	_check(clouds != null and clouds.autoscroll.x != 0.0, "clouds drift")
	var bird := effects.get_node("Birds").get_child(0) as Node2D
	var before := bird.position.x
	await _frames(60)
	_check(absf(bird.position.x - before) > 5.0, "birds fly")
	var grade := _node("Atmosphere") as CanvasLayer
	_check(grade != null and grade.layer < (_node("InteractionUI") as CanvasLayer).layer, "evening light stays under the UI")
	return true


## Every design has its own face, and people do different things.
func test_faces_and_activities() -> bool:
	var player := await _start()
	if player == null:
		return false
	var faces := {}
	var activities := {}
	for npc in _node("Area/NPCs").get_children():
		var sprite := npc.get_node("Sprite") as AnimatedSprite2D
		var idle := sprite.sprite_frames.get_frame_texture(&"idle", 0) as AtlasTexture
		faces[idle.region.position.y] = idle.get_image().get_region(Rect2i(20, 21, 12, 12))
		var activity: StringName = npc.get("activity")
		if activity == &"":
			continue
		activities[activity] = true
		_check(sprite.animation == &"act", "%s is busy: %s" % [npc.name, activity])
		var shapes := {}
		for i in sprite.sprite_frames.get_frame_count(&"act"):
			shapes[sprite.sprite_frames.get_frame_texture(&"act", i).get_image().get_data()] = true
		_check(shapes.size() >= 3, "%s: %s is animated (got %d)" % [npc.name, activity, shapes.size()])
		_check(npc.has_node("Smoke") == (activity == &"smoke"), "%s: smoke only from the smoker" % npc.name)
	_check(activities.size() >= 8, "eight different activities (got %d)" % activities.size())
	var rows := faces.keys()
	var closest := 999
	for a in rows.size():
		for b in range(a + 1, rows.size()):
			var differing := 0
			for y in 12:
				for x in 12:
					if not (faces[rows[a]] as Image).get_pixel(x, y).is_equal_approx((faces[rows[b]] as Image).get_pixel(x, y)):
						differing += 1
			closest = mini(closest, differing)
	_check(rows.size() >= 9 and closest >= 30, "nine faces, each clearly different (closest pair %d px)" % closest)
	return true


func test_city_cat_and_details() -> bool:
	var player := await _start()
	if player == null:
		return false
	for layer_name in ["Far", "Mid"]:
		var art := _node("Area/Background/%s/Art" % layer_name) as Sprite2D
		_check(art != null and art.texture.resource_path.contains("station_city") and art.texture.get_width() == 1024,
			"%s background is the 1024 px town" % layer_name)
	var cat := _node("Area/Effects/Cat") as AnimatedSprite2D
	var shapes := {}
	for animation in cat.sprite_frames.get_animation_names():
		for i in cat.sprite_frames.get_frame_count(animation):
			shapes[cat.sprite_frames.get_frame_texture(animation, i).get_image().get_data()] = true
	_check(cat.sprite_frames.get_animation_names().size() >= 4, "the cat does at least four things")
	_check(shapes.size() >= 12, "the cat has 12+ different frames (got %d)" % shapes.size())
	var first: StringName = cat.animation
	var seen := {first: true}
	Engine.time_scale = 8.0
	for i in 240:
		await _frames(1)
		seen[cat.animation] = true
	Engine.time_scale = 1.0
	_check(seen.size() >= 3, "the cat moves on to other things (saw %d)" % seen.size())
	for piece in ["becak", "bicycle", "luggage", "newsstand", "batik_banner"]:
		_check(_node("Area/Scenery/%s" % piece) != null, "scenery has a %s" % piece)
	for part in ["LightPools", "StringLights", "WindowGlows", "Pigeons"]:
		_check(_node("Area/Effects/%s" % part) != null, "effects include %s" % part)
	return true
