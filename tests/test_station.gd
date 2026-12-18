extends SceneTree
## Behaviour tests for Station Arunika. Run through tests/run_tests.ps1.

const GAME := "res://scenes/world/game.tscn"
const STATION := "res://scenes/areas/station_arunika/station_arunika.tscn"
const VILLAGE := "res://scenes/areas/desa_pendek/desa_pendek.tscn"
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
		"test_street_sky_and_shade",
		"test_train_arrives_and_leaves",
		"test_pixel_ui",
		"test_random_events",
		"test_nobody_walks_through",
		"test_sunny_and_tidy",
		"test_cat_petting_and_chatter",
		"test_station_sound",
		"test_side_notices_and_shortcuts",
		"test_opening_cinematic",
		"test_opening_camera_work",
		"test_dream_is_planted_and_alive",
		"test_ui_is_compact",
		"test_new_art",
		"test_petting_the_cat",
		"test_inventory",
		"test_megono_stall",
		"test_footsteps",
		"test_idle_fidget",
		"test_fidget_is_smooth",
		"test_using_items",
		"test_wind_in_the_trees",
		"test_cast_shadows",
		"test_buying_bread",
		"test_phone_wallpaper",
		"test_travellers",
		"test_travellers_wait_for_the_opening",
		"test_opening_can_be_skipped",
		"test_cat_chases_a_rat",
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
	_game.set("play_intro", false)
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
	# The main menu comes first; its Play button opens GAME (test_main_menu.gd).
	_check(ProjectSettings.get_setting("application/run/main_scene", "") == "res://scenes/menu/main_menu.tscn", "project starts in the main menu")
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
		_check((_panel().find_child("Name", true, false) as Label).text == talk.get("speaker_name"), "%s is named" % npc_name)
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
	for npc in _node("Area/NPCs").get_children():
		kinds[npc.get("kind")] = true
	_check(kinds.size() >= 4, "standing, sitting, vendor and officer (got %d kinds)" % kinds.size())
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
	_check(area != null and area.scene_file_path == VILLAGE, "exit leads to Desa Pendek")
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
	for part in ["LampGlows", "Motes", "Leaves", "Birds", "Cat"]:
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
	for part in ["StringLights", "WindowGlows", "Pigeons"]:
		_check(_node("Area/Effects/%s" % part) != null, "effects include %s" % part)
	# The pools under the lamps are the lamps' own light, not painted discs on top of it.
	_check(_node("Area/Effects/LightPools") == null, "no painted light pools doubling the lamps")
	_check(_node("Area/Effects/Lights").get_child_count() >= 6, "the lamps light the platform themselves")
	return true


## A clear sky with shaded clouds, a low foreground, and trees that give shade.
func test_street_sky_and_shade() -> bool:
	var player := await _start()
	if player == null:
		return false
	var sky := (_node("Area/Background/Sky/Art") as Sprite2D).texture.get_image()
	var top := sky.get_pixel(10, 4)
	_check(top.b > top.r + 0.25, "the sky is clearly blue (got %s)" % top.to_html(false))
	var tones := {}
	var clouds := (_node("Area/Background/Clouds/Art") as Sprite2D).texture.get_image()
	for y in clouds.get_height():
		for x in clouds.get_width():
			if clouds.get_pixel(x, y).a > 0.9:
				tones[clouds.get_pixel(x, y).to_html()] = true
	_check(tones.size() >= 4, "clouds are shaded with 4+ tones (got %d)" % tones.size())

	var front := _node("Area/Foreground") as Parallax2D
	_check(front != null and front.scroll_scale.x > 1.0 and front.z_index > 0, "there is a foreground layer")
	if front:
		var used := (front.get_node("Art") as Sprite2D).texture.get_image().get_used_rect()
		_check(used.position.y >= 214, "the foreground never hides Raka (top at %d)" % used.position.y)

	var effects := _node("Area/Effects")
	_check(not effects.has_node("SunBeams"), "no flat light beams")
	var trees := effects.get_node_or_null("Trees")
	_check(trees != null and trees.get_child_count() >= 4, "street trees")
	var shade := effects.get_node_or_null("GroundShadows")
	_check(shade != null and trees != null and shade.get_child_count() >= trees.get_child_count(), "every tree has its patch of shade")
	_check(shade != null and not shade.get_children().any(func(p: CanvasItem) -> bool: return p.visible), "no round blobs over the shaped shadows")
	if shade and trees:
		var sprite := player.get_node("AnimatedSprite2D") if player.has_node("AnimatedSprite2D") else player
		player.global_position.x = (shade.get_child(1) as Node2D).global_position.x
		await _frames(45)
		_check(player.modulate.v < 0.9 or player.modulate.r < 0.9, "Raka darkens in the shade")
		player.global_position.x = 300.0
		await _frames(45)
		_check(player.modulate.r > 0.97, "and brightens again in the open")
	return true


## Runs the game fast until the train reaches a phase. False if it never does.
func _until_phase(train: Node, phase: StringName) -> bool:
	for i in 900:
		if train.get("phase") == phase:
			return true
		await _frames(1)
	return false


func test_train_arrives_and_leaves() -> bool:
	var player := await _start()
	if player == null:
		return false
	var train := _node("Area/Scenery/train") as Node2D
	var point := _node("Area/Interactables/Train") as Area2D
	_check(train.get("phase") == &"arriving" and train.position.x < 100.0, "the train is pulling in when the game starts")
	var door := train.get_node_or_null("DoorLeft/LeafA") as Node2D
	_check(door != null and train.has_node("Wheel1"), "it has doors and turning wheels")
	if door == null:
		return false
	var closed := door.position.x
	Engine.time_scale = 8.0
	_check(await _until_phase(train, &"open"), "it stops")
	_check(absf(train.position.x - 176.0) < 1.0, "at the platform")
	await _frames(30)
	_check(door.position.x != closed, "the doors slide open")
	_check(_node("Area/Crowd").get_child_count() == 0, "nobody is sent walking through the platform")
	_check(await _until_phase(train, &"away"), "it leaves again")
	_check(train.position.x < -150.0 and not point.monitorable, "and cannot be examined while gone")
	await _frames(360)
	_check(train.get("phase") == &"away" and not train.visible, "it calls only once")
	_check(_node("Area/Crowd").find_children("*", "CollisionObject2D", true, false).is_empty(), "the crowd never blocks Raka")
	Engine.time_scale = 1.0
	return true


func test_pixel_ui() -> bool:
	var player := await _start()
	if player == null:
		return false
	var hud := _node("HUD")
	_check(hud != null, "there is a HUD")
	if hud == null:
		return false
	var name_label := hud.get_node("Card/Name") as Label
	_check(name_label.text == "RAKA", "the card names Raka")
	_check((hud.get_node("Card/Portrait") as TextureRect).texture != null, "with Raka's portrait")
	_check((hud.get_node("Card/Clock") as Label).text.length() == 5, "and a clock")
	_check(name_label.get_theme_font("font").resource_path.ends_with("pixel_font.fnt"), "in the pixel font")
	var screen := Rect2(0, 0, 426, 240)
	_check(screen.encloses((hud.get_node("Card") as Control).get_global_rect()), "the card fits the screen")

	await _move(player, 874.0)
	await _tap("interact")
	var box := _panel()
	var portrait := box.get_node_or_null("Portrait") as TextureRect
	_check(portrait != null and portrait.texture != null, "the speaker has a portrait")
	_check((box.find_child("Name", true, false) as Label).text == "Penjual Roti", "and a name plate")
	_check((box.get_node("Text") as Label).get_theme_font("font").resource_path.ends_with("pixel_font.fnt"), "dialogue uses the pixel font")
	_check(screen.encloses(box.get_global_rect()), "the dialogue box fits the screen")
	_check(not (hud.get_node("Card") as Control).visible, "the card steps aside while talking")
	return true


func test_random_events() -> bool:
	var player := await _start()
	if player == null:
		return false
	var events := _node("Area/Events")
	_check(events != null, "the station has events")
	if events == null:
		return false
	var names: Array = events.get("EVENTS")
	_check(names.size() >= 6, "six or more kinds")
	var notice := _node("HUD/Notice") as Control
	for event: StringName in names:
		notice.hide()
		var before := _event_things()
		events.call("trigger", event)
		await _frames(3)
		if event == &"announcement":
			_check(notice.visible and (notice.get_node("Text") as Label).text != "", "%s is announced" % event)
		else:
			_check(not notice.visible, "%s stays off the screen banner" % event)
		if event != &"announcement":
			_check(_event_things() > before, "%s shows something" % event)
	return true


func _event_things() -> int:
	return _node("Area/Events").get_child_count() + _node("Area/Crowd").get_child_count() \
			+ _node("Area/Chatter").get_child_count()


func _look(person: Node) -> float:
	for child in person.get_children():
		if child is AnimatedSprite2D:
			return (child.sprite_frames.get_frame_texture(&"idle", 0) as AtlasTexture).region.position.y
	return -1.0


func test_nobody_walks_through() -> bool:
	var player := await _start()
	if player == null:
		return false
	var people := _node("Area/NPCs").get_children()
	var looks := {}
	var at := {}
	for npc: Node2D in people:
		var look := _look(npc)
		_check(not looks.has(look), "%s looks like nobody else" % npc.name)
		looks[look] = true
		at[npc] = npc.position.x
	for npc: Node2D in people:
		for other: Node2D in people:
			if npc.name < other.name:
				var gap := absf(npc.position.x - other.position.x)
				if gap < 22.0:
					_check(false, "%s and %s stand inside each other (%.0f px)" % [npc.name, other.name, gap])
	# A random event would bring the cat visitor, who has a test of their own, and travellers
	# speak up as they pass Raka.
	_node("Area/Events").process_mode = Node.PROCESS_MODE_DISABLED
	_node("Area/Travellers").process_mode = Node.PROCESS_MODE_DISABLED
	await _move(player, 700.0)
	Engine.time_scale = 8.0
	await _frames(300)
	Engine.time_scale = 1.0
	_check(people.all(func(npc: Node2D) -> bool: return npc.position.x == at[npc]), "everyone stays where they are")
	_check(_node("Area/Crowd").get_child_count() == 0, "no one strolls through stalls or people")

	var chatter := _node("Area/Chatter")
	var talks := 0
	for x: float in [323.0, 553.0, 1113.0]:
		await _move(player, x)
		chatter.call("start_random")
		await _frames(2)
		var speakers: Array = chatter.get("speakers")
		if speakers.size() == 2:
			talks += 1
			var left: Node2D = speakers[0] if speakers[0].position.x < speakers[1].position.x else speakers[1]
			var right: Node2D = speakers[1] if left == speakers[0] else speakers[0]
			_check(right.position.x - left.position.x <= 32.0, "talkers stand close at %.0f" % x)
			_check(not left.get_node("Sprite").flip_h and right.get_node("Sprite").flip_h, "and face each other")
		chatter.call("hush")
	_check(talks == 3, "three pairs chat along the platform (got %d)" % talks)
	return true


func test_sunny_and_tidy() -> bool:
	var player := await _start()
	if player == null:
		return false
	var events: Dictionary = (_node("Area/Events").get_script() as Script).get_script_constant_map()
	_check(not (&"rain" in events["EVENTS"]), "it stays sunny")
	var posts: Array[float] = []
	for piece: Node2D in _node("Area/Scenery").get_children():
		if String(piece.name).begins_with("lamp"):
			posts.append(piece.position.x)
	var wires := 0
	for wire in _node("Area/Effects/StringLights").get_children():
		if wire is Line2D:
			wires += 1
			var first: float = wire.points[0].x
			var last: float = wire.points[wire.points.size() - 1].x
			_check(posts.has(first) and posts.has(last), "bulbs hang from post to post (%.0f to %.0f)" % [first, last])
	_check(wires > 0, "there are still lights")
	var grade := _node("Atmosphere/Grade") as ColorRect
	_check((grade.material as ShaderMaterial).shader.code.contains("screen_texture"), "a shader softens the light")
	return true


func test_cat_petting_and_chatter() -> bool:
	var player := await _start()
	if player == null:
		return false
	var chatter := _node("Area/Chatter")
	_check(chatter != null, "people can chat")
	if chatter == null:
		return false
	await _move(player, 874.0)
	_node("Area/Events").call("trigger", &"haggle")
	await _frames(5)
	_check(chatter.get_child_count() == 1, "one speech bubble at a time")
	var first := (chatter.get_child(0).find_child("Text", true, false) as Label).text
	chatter.call("start_random")
	await _frames(5)
	_check(chatter.get_child_count() == 1, "never two conversations at once")
	await _frames(200)
	_check(chatter.get_child_count() == 1
		and (chatter.get_child(0).find_child("Text", true, false) as Label).text != first, "the seller answers")

	await _move(player, 444.0)
	_node("Area/Events").call("trigger", &"cat")
	Engine.time_scale = 6.0
	var petting := false
	# They walk all the way from beyond the edge of the screen.
	for i in 900:
		await _frames(1)
		for walker: Node2D in _node("Area/Crowd").get_children():
			for child in walker.get_children():
				if child is AnimatedSprite2D and child.animation == &"act" and absf(walker.position.x - 430.0) < 2.0:
					petting = true
		if petting:
			break
	Engine.time_scale = 1.0
	_check(petting, "someone stops to pet the cat")
	return true


func test_station_sound() -> bool:
	var player := await _start()
	if player == null:
		return false
	var sound := _node("Area/Sound")
	_check(sound != null, "the station has sound")
	if sound == null:
		return false
	for part in ["Music", "Ambience"]:
		var loop := sound.get_node(part) as AudioStreamPlayer
		_check(loop.playing and (loop.stream as AudioStreamWAV).loop_mode == AudioStreamWAV.LOOP_FORWARD, "%s loops" % part)
	_check((_node("Area/Scenery/train/Engine") as AudioStreamPlayer2D).playing, "the arriving train is heard")
	_node("Area/Events").call("trigger", &"announcement")
	await _frames(3)
	_check((sound.get_node("Chime") as AudioStreamPlayer).playing, "the announcement chimes")
	return true


func test_side_notices_and_shortcuts() -> bool:
	var player := await _start()
	if player == null:
		return false
	var keys := _node("HUD/Keys") as Control
	_check(keys != null, "the controls are shown as keys")
	if keys == null:
		return false
	_node("Area/Events").call("trigger", &"announcement")
	await _frames(40)
	var corner := keys.get_global_rect()
	_check(corner.end.x >= 415.0 and corner.end.x <= 426.0 and corner.end.y >= 228.0 and corner.end.y <= 240.0,
		"in the bottom right corner (%s)" % corner)
	var caps: Array[String] = []
	for label in keys.find_children("*", "Label", true, false):
		caps.append((label as Label).text)
	for key in ["A", "D", "Shift", "Spasi", "E"]:
		_check(key in caps, "shows the %s key" % key)
	for path in ["HUD/Notice", "TutorialUI/Panel"]:
		var box := (_node(path) as Control).get_global_rect()
		_check(box.position.x >= 270.0 and box.position.y >= 40.0 and box.end.x <= 426.0, "%s sits at the side (%s)" % [path, box])
	_check(not (_node("HUD/Notice") as Control).get_global_rect().intersects((_node("TutorialUI/Panel") as Control).get_global_rect()),
		"the two side boxes do not cover each other")
	var prompt := _node("InteractionUI/Prompt") as Control
	_check(not prompt.get_global_rect().intersects(corner), "the prompt stays clear of the keys")

	var sound := _node("Area/Sound")
	var music := (sound.get_node("Music") as AudioStreamPlayer).stream as AudioStreamWAV
	_check(music.get_length() >= 45.0 and music.stereo, "a longer stereo tune")
	var engine := (_node("Area/Scenery/train/Engine") as AudioStreamPlayer2D).stream
	_check(engine.get_length() >= 10.0, "a recorded train arrives")
	return true


func _open_game() -> CharacterBody2D:
	_game = (load(GAME) as PackedScene).instantiate()
	root.add_child(_game)
	await _frames(20)
	return _game.get_node_or_null("Player") as CharacterBody2D


func test_opening_cinematic() -> bool:
	var player := await _open_game()
	_check(_node("Intro") != null, "the game opens with a cinematic")
	if _node("Intro") == null:
		return false
	_check(not (_node("HUD") as CanvasLayer).visible, "the HUD waits")
	var from := player.position.x
	Input.action_press("move_right")
	await _frames(20)
	Input.action_release("move_right")
	_check(player.position.x == from, "Raka cannot be moved during it")
	for part in ["Area", "Player", "Atmosphere"]:
		_check(not bool(_node(part).get("visible")), "%s is not drawn behind the carriage" % part)

	var seen := ""
	Engine.time_scale = 8.0
	for i in 2000:
		if _node("Intro") == null:
			break
		var line := _node("Intro").find_child("Line", true, false) as Label
		if line and line.visible and not line.text in seen:
			seen += line.text + "|"
		var said := _node("InteractionUI/MessagePanel/Text") as Label
		if (_node("InteractionUI/MessagePanel") as Control).visible and not said.text in seen:
			seen += said.text + "|"
		await _frames(1)
	Engine.time_scale = 1.0
	_check(_node("Intro") == null, "it ends on its own")
	_check("Stasiun Arunika" in seen, "the announcement wakes Raka")
	_check("Nggak berubah" in seen and "Kangen" in seen, "Raka mutters about home")
	_check(_node("Area/Scenery/train").get("phase") != &"arriving", "the train is already at the platform")
	_check_ready_to_play(player)
	return true


func test_opening_can_be_skipped() -> bool:
	var player := await _open_game()
	if _node("Intro") == null:
		return false
	await _tap("cancel")
	await _frames(20)
	_check(_node("Intro") == null, "Esc skips the cinematic")
	_check_ready_to_play(player)
	var from := player.position.x
	Input.action_press("move_right")
	await _frames(30)
	_check(player.position.x > from, "and Raka can walk")
	return true


func _check_ready_to_play(player: CharacterBody2D) -> void:
	_check(absf(player.position.x - 120.0) < 2.0, "Raka stands on the platform (%.0f)" % player.position.x)
	_check((_node("HUD") as CanvasLayer).visible, "the HUD is back")
	for part in ["Area", "Player", "Atmosphere"]:
		_check(bool(_node(part).get("visible")), "%s is drawn again" % part)
	_check(not (_node("InteractionUI/MessagePanel") as Control).visible, "no line is left open")
	var mission := _node("HUD/Mission") as Control
	_check(mission != null and mission.visible, "a mission is shown")
	if mission:
		var words := ""
		for label in mission.find_children("*", "Label", true, false):
			words += (label as Label).text + " "
		_check("Pulang ke rumah" in words, "to go home")


func test_cat_chases_a_rat() -> bool:
	var player := await _start()
	if player == null:
		return false
	var events := _node("Area/Events")
	_check(&"chase" in (events.get_script() as Script).get_script_constant_map()["EVENTS"], "it can happen by chance")
	await _move(player, 700.0)
	events.call("trigger", &"chase")
	await _frames(5)
	var rat := _node("Area/Events/Chase/Rat") as Node2D
	var cat := _node("Area/Events/Chase/Cat") as Node2D
	_check(rat != null and cat != null, "a rat runs with the cat behind it")
	if rat == null or cat == null:
		return false
	_check(not (_node("Area/Effects/Cat") as CanvasItem).visible, "the cat has left its crate")
	var start := rat.position.x
	var passed := false
	var startled := false
	for i in 600:
		await _frames(1)
		if is_instance_valid(rat) and signf(rat.position.x - 700.0) != signf(start - 700.0):
			passed = true
		for bubble in _node("Area/Chatter").get_children():
			var text := bubble.find_child("Text", true, false) as Label
			if text and "busett" in text.text:
				startled = true
		if passed and startled and not is_instance_valid(rat):
			break
	_check(passed, "they run past Raka")
	_check(startled, "and startle Raka")
	await _frames(120)
	_check((_node("Area/Effects/Cat") as CanvasItem).visible, "the cat is back afterwards")
	return true


func test_opening_camera_work() -> bool:
	var player := await _open_game()
	if _node("Intro") == null:
		return false
	var close := _node("Intro").find_child("Close", true, false) as Node2D
	var dream := _node("Intro").find_child("Dream", true, false)
	_check(close != null and close.visible and close.scale.x > 1.3, "it opens close on Raka's face")
	_check(dream != null and dream.get_children().filter(func(c: Node) -> bool: return c is Sprite2D).size() >= 4,
		"the dream has depth: four layers or more")
	if close == null:
		return false
	var from := close.position
	await _frames(240)
	_check(close.scale.x < 1.3 and close.position.x != from.x, "then pulls back and drifts aside")
	await _tap("cancel")
	await _frames(20)
	var camera := player.get_node("Camera2D") as Camera2D
	_check(camera.zoom == Vector2.ONE and camera.offset.x == 0.0, "the game camera is left as it was")
	return true


func test_dream_is_planted_and_alive() -> bool:
	# The house walls and the old tree's trunk must reach the ground: no gap beneath them.
	var hill := (load("res://assets/cinematic/dream_hill.png") as Texture2D).get_image()
	for x: int in [64, 90, 105, 178]:
		var y := 270
		while y < 360 and hill.get_pixel(x, y).a == 0.0:
			y += 1
		while y < 360 and hill.get_pixel(x, y).a > 0.0:
			y += 1
		_check(y == 360, "nothing floats at x %d of the dream hill" % x)
	await _open_game()
	if _node("Intro") == null:
		return false
	var dream := _node("Intro").find_child("Dream", true, false)
	for layer_name in ["dream_hill", "dream_canopy"]:
		var layer := dream.get_node_or_null(layer_name) as Sprite2D
		_check(layer != null and layer.material is ShaderMaterial, "%s casts a shadow" % layer_name)
	var leaves := dream.get_node_or_null("Leaves")
	_check(leaves != null and leaves.get_child_count() >= 20, "leaves are falling")
	if leaves == null:
		return false
	var leaf := leaves.get_child(0) as Node2D
	var from := leaf.position
	await _frames(30)
	_check(leaf.position != from, "and they move")
	await _tap("cancel")
	await _frames(20)
	return true


func test_ui_is_compact() -> bool:
	await _open_game()
	await _tap("cancel")
	await _frames(30)
	var card := _node("HUD/Card") as Control
	var mission := _node("HUD/Mission") as Control
	var keys := _node("HUD/Keys") as Control
	_check(card.size.x <= 80 and card.size.y <= 28, "a small card, got %s" % card.size)
	_check(mission.size.x <= 130 and mission.size.y <= 28, "a small mission note, got %s" % mission.size)
	_check(keys.size.x <= 220 and keys.size.y <= 15, "a slim key bar, got %s" % keys.size)
	_check(not card.get_global_rect().intersects(mission.get_global_rect()), "the two do not overlap")
	var tutorial := _node("TutorialUI/Panel") as Control
	_check(tutorial.size.x <= 116, "a narrow hint, got %s" % tutorial.size)
	var ui := _node("InteractionUI")
	ui.call("show_message", "Petugas", "Selamat sore. Kereta terakhir dari timur sudah lewat, jadi peron ini sekarang sepi sampai besok pagi.")
	await _frames(150)
	var box := _node("InteractionUI/MessagePanel") as Control
	_check(box.size.x <= 330 and box.size.y <= 46, "a smaller dialogue box, got %s" % box.size)
	var said := _node("InteractionUI/MessagePanel/Text") as Label
	_check(said.position.y + said.get_minimum_size().y <= box.size.y, "a long line still fits inside it")
	var portrait := box.get_node("Portrait") as TextureRect
	_check(portrait.size == portrait.texture.get_size(), "the portrait is drawn pixel for pixel")
	ui.call("hide_message")
	return true


## Starts the game past the opening and waits for Raka to be free.
func _open_ready() -> Node2D:
	var player := await _open_game()
	await _tap("cancel")
	await _frames(30)
	return player


func test_new_art() -> bool:
	var hair := (load("res://assets/cinematic/closeup_hair.png") as Texture2D).get_image()
	var loose := 0
	for frame in 4:
		for x in range(185, 276):
			for y in range(80, 122):
				loose += int(hair.get_pixel(frame * 426 + x, y).a > 0.0)
	_check(loose == 0, "no strands hang over Raka's face (%d pixels)" % loose)
	var canopy := (load("res://assets/cinematic/dream_canopy.png") as Texture2D).get_image()
	var leaves := 0
	for x in range(232, 268):
		for y in range(276, 312):
			leaves += int(canopy.get_pixel(x, y).a > 0.0)
	_check(leaves > 200, "a new lush tree stands in the dream")
	await _open_ready()
	var trees := _node("Area/Effects/Trees")
	var banyans := trees.get_children().filter(func(t: Node) -> bool: return str(t.name).begins_with("Beringin"))
	_check(banyans.size() >= 2, "lush banyans grow at the station")
	for tree: Sprite2D in banyans:
		_check(tree.material is ShaderMaterial, "%s sways and casts shade" % tree.name)
	return true


func test_petting_the_cat() -> bool:
	var player := await _open_ready()
	var cat := _node("Area/Effects/Cat") as AnimatedSprite2D
	player.position.x = cat.position.x - 6.0
	await _frames(10)
	var prompt := _node("InteractionUI/Prompt") as Label
	_check(prompt.visible and "Elus" in prompt.text, "offers to pet the cat (%s)" % prompt.text)
	await _tap("interact")
	await _frames(5)
	_check(_node("InteractionUI/MessagePanel").visible, "Raka says something to it")
	_check(cat.animation != &"sleep", "the cat wakes up")
	_check(cat.has_node("Hearts"), "and is happy about it")
	await _tap("cancel")
	return true


func test_inventory() -> bool:
	var player := await _open_ready()
	_check(InputMap.has_action(&"inventory"), "there is a bag key")
	var bag := _node("Inventory")
	var panel := _node("Inventory/Panel") as Control
	_check(bag != null and panel != null and not panel.visible, "the bag starts shut")
	if panel == null:
		return false
	var money := _node("HUD/Money") as Control
	_check(money != null and _text_in(money).contains("Rp500.000"), "Raka carries Rp500.000")
	await _tap("inventory")
	_check(panel.visible, "the bag opens")
	_check(not (_node("InteractionUI") as CanvasLayer).visible, "no prompt shows over the bag")
	var names: Array = bag.call("item_names")
	for wanted: String in ["Laptop", "HP", "Roti", "Dompet"]:
		_check(names.any(func(n: String) -> bool: return wanted in n), "carries a %s" % wanted)
	_check(_text_in(panel).contains("Rp500.000"), "the bag shows the money")
	var shown := _text_in(panel)
	await _tap("move_right")
	_check(_text_in(panel) != shown, "the arrows pick another item")
	var from := player.position.x
	Input.action_press("move_right")
	await _frames(30)
	Input.action_release("move_right")
	_check(player.position.x == from, "Raka stands still while looking in")
	_check(Rect2(0, 0, 426, 240).encloses(panel.get_global_rect()), "the panel fits the screen")
	await _tap("cancel")
	_check(not panel.visible, "Esc shuts it")
	_check((_node("InteractionUI") as CanvasLayer).visible, "prompts come back")
	Input.action_press("move_right")
	await _frames(30)
	Input.action_release("move_right")
	_check(player.position.x > from, "and Raka walks again")
	return true


func test_megono_stall() -> bool:
	var player := await _open_ready()
	_check(_node("Area/Scenery/MegonoStall") != null, "there is a nasi megono stall")
	var seller := _node("Area/NPCs/MegonoSeller") as Node2D
	_check(seller != null, "with someone selling")
	if seller == null:
		return false
	player.position.x = seller.position.x - 4.0
	await _frames(10)
	await _tap("interact")
	await _frames(5)
	var bag := _node("Inventory")
	_check(bag.get("money") == 500000, "asking costs nothing")
	await _tap("interact")
	await _frames(5)
	_check(bag.get("money") == 492000, "a portion costs Rp8.000")
	_check((bag.call("item_names") as Array).any(func(n: String) -> bool: return "Megono" in n), "and goes in the bag")
	_check(_text_in(_node("HUD/Money")).contains("Rp492.000"), "the money on screen follows")
	return true


func test_footsteps() -> bool:
	await _open_ready()
	var steps := _node("Player/Footsteps")
	_check(steps != null, "Raka's feet make a sound")
	if steps == null:
		return false
	var before: int = steps.get("count")
	await _frames(40)
	_check(steps.get("count") == before, "silent while standing")
	Input.action_press("move_right")
	await _frames(150)
	Input.action_release("move_right")
	_check(steps.get("count") - before >= 3, "a step at each footfall (%d)" % (steps.get("count") - before))
	for player: AudioStreamPlayer in steps.get_children():
		_check(player.volume_db <= -10.0, "kept soft")
	return true


func test_idle_fidget() -> bool:
	var player := await _open_ready()
	var sprite := player.get_node("AnimatedSprite2D") as AnimatedSprite2D
	_check(sprite.sprite_frames.has_animation(&"fidget"), "Raka has something to do while waiting")
	if not sprite.sprite_frames.has_animation(&"fidget"):
		return false
	var seen := false
	for i in 600:
		await _frames(1)
		seen = seen or sprite.animation == &"fidget"
	_check(seen, "after a while he checks his phone")
	Input.action_press("move_right")
	await _frames(10)
	_check(sprite.animation == &"walk", "and stops to walk")
	Input.action_release("move_right")
	return true


func test_travellers() -> bool:
	await _open_ready()
	var travellers := _node("Area/Travellers")
	_check(travellers != null, "people pass through")
	if travellers == null:
		return false
	_check(travellers.call("start_next"), "one sets off")
	var walker := travellers.get_child(travellers.get_child_count() - 1) as Node2D
	var last := walker.position.x
	var direction := 0.0
	var turned := false
	for i in 120:
		await _frames(1)
		var step := walker.position.x - last
		if step != 0.0:
			turned = turned or (direction != 0.0 and signf(step) != direction)
			direction = signf(step)
		last = walker.position.x
	_check(direction != 0.0 and not turned, "walking one way, never back and forth")
	var started := 1
	while travellers.call("start_next") and started < 20:
		started += 1
	_check(started >= 3 and started < 20, "a few of them, each only once (%d)" % started)
	return true


func _text_in(node: Node) -> String:
	var text := ""
	for label: Label in node.find_children("*", "Label", true, false):
		text += label.text + " "
	return text


func test_travellers_wait_for_the_opening() -> bool:
	await _open_game()
	var travellers: Node
	Engine.time_scale = 8.0
	# Well into Raka's lines on the platform.
	for i in 2000:
		await _frames(1)
		travellers = _node("Area/Travellers")
		if (_node("InteractionUI/MessagePanel") as Control).visible:
			break
	_check(travellers != null and not travellers.can_process(), "nobody walks by while Raka has his say")
	Engine.time_scale = 1.0
	await _tap("cancel")
	await _frames(30)
	_check(travellers.can_process(), "and they set off afterwards")
	return true


func test_fidget_is_smooth() -> bool:
	var player := await _open_ready()
	var sprite := player.get_node("AnimatedSprite2D") as AnimatedSprite2D
	var frames := sprite.sprite_frames
	var idle := frames.get_frame_count(&"idle")
	var count := frames.get_frame_count(&"fidget")
	_check(count % idle == 0, "it lasts whole idle loops, so the wind never jumps (%d)" % count)
	_check(is_equal_approx(frames.get_animation_speed(&"fidget"), frames.get_animation_speed(&"idle")), "at the same pace")
	var image := func(animation: StringName, index: int) -> PackedByteArray:
		return frames.get_frame_texture(animation, index).get_image().get_data()
	_check(image.call(&"fidget", 0) == image.call(&"idle", 0), "it starts exactly as idle does")
	_check(image.call(&"fidget", count - 1) == image.call(&"idle", idle - 1), "and ends where idle wraps")
	# The hand that hung at his side must be gone while the other holds the phone.
	var held := frames.get_frame_texture(&"fidget", count / 2).get_image()
	var doubled := 0
	for x in range(17, 23):
		for y in range(45, 51):
			doubled += int(held.get_pixel(x, y).to_html(false) == "f4dfc6")
	_check(doubled == 0, "one near arm, not two (%d old hand pixels)" % doubled)
	var last := 0
	var switched_from := -1
	for i in 700:
		await _frames(1)
		if sprite.animation == &"fidget":
			switched_from = last
			break
		last = sprite.frame
	_check(switched_from == idle - 1, "it takes over at the end of a loop (after frame %d)" % switched_from)
	return true


func test_using_items() -> bool:
	await _open_ready()
	var panel := _node("Inventory/Panel") as Control
	var phone := _node("Inventory/Phone") as Control
	_check(phone != null and not phone.visible, "the phone starts put away")
	if phone == null:
		return false
	var say := _node("Inventory/Say") as Control
	await _tap("inventory")
	await _tap("interact")
	_check(panel.visible and _text_in(panel).contains("jalan"), "no laptop on the move")
	await _tap("move_right")
	await _tap("interact")
	_check(phone.visible and not panel.visible, "E takes the phone out")
	_check(_text_in(phone).contains("WA"), "with WA on it")
	_check(Rect2(0, 0, 426, 240).encloses(phone.get_global_rect()), "the phone fits the screen")
	await _tap("interact")
	var list := _text_in(phone)
	for wanted: String in ["Ibu", "Adik", "Kelompok", "Matkul", "Grup"]:
		_check(wanted in list, "WA lists %s" % wanted)
	_check(say.visible and _text_in(say).contains("cewe"), "Raka grumbles the first time")
	_check(not say.get_global_rect().intersects(phone.get_global_rect()), "without covering the phone")
	await _tap("interact")
	_check(not say.visible, "E moves on")
	await _tap("menu_down")
	await _tap("interact")
	var chat := _text_in(phone)
	_check(chat != list and "Adik" in chat and not "Matkul" in chat, "a chat opens")
	await _tap("cancel")
	_check(_text_in(phone) == list, "Esc goes back to the list")
	await _tap("cancel")
	await _tap("interact")
	_check(not say.visible, "he only grumbles once")
	await _tap("cancel")
	await _tap("cancel")
	_check(panel.visible and not phone.visible, "Esc puts the phone back in the bag")
	await _tap("interact")
	await _tap("inventory")
	_check(not panel.visible and not phone.visible, "I shuts everything")
	return true


func test_wind_in_the_trees() -> bool:
	await _open_ready()
	for tree: Sprite2D in _node("Area/Effects/Trees").get_children():
		var material := tree.material as ShaderMaterial
		_check(material != null and material.shader.resource_path.ends_with("foliage_wind.gdshader"), "%s moves in the wind" % tree.name)
		if material:
			_check(float(material.get_shader_parameter("bend")) >= 5.0, "%s: far enough to see" % tree.name)
			_check(not material.shader.code.contains("floor("), "%s: glides instead of hopping pixel by pixel" % tree.name)
	return true


func test_cast_shadows() -> bool:
	var player := await _open_ready()
	var shadows := _node("Area/Shadows")
	var buildings := shadows.get_node_or_null("Buildings") as Node2D if shadows else null
	var figures := shadows.get_node_or_null("Figures") as Node2D if shadows else null
	_check(buildings != null and figures != null and figures.modulate.a > buildings.modulate.a + 0.1,
		"people's shadows read on top of the buildings'")
	if shadows == null or figures == null:
		return false
	var casters: Array = _node("Area/Effects/Trees").get_children()
	casters += [_node("Area/Scenery/MegonoStall"), _node("Area/Scenery/ticket_booth"), _node("Area/Scenery/lamp"), player]
	casters += _node("Area/NPCs").get_children()
	for caster: Node2D in casters:
		var shadow := shadows.call("shadow_of", caster) as Sprite2D
		_check(shadow != null, "%s throws a shadow of its own shape" % caster.name)
		if shadow == null:
			continue
		_check(shadow.transform.y.y < 0.0 and shadow.transform.y.x != 0.0, "%s: laid down and slanted" % caster.name)
		var low := (shadow.transform * shadow.get_rect()).end.y
		_check(low <= 210.0, "%s: stays on the platform (%.0f)" % [caster.name, low])
	var mine_layer := shadows.call("shadow_of", player) as Sprite2D
	_check(mine_layer != null and mine_layer.get_parent() == figures, "Raka's is among the figures")
	var tree := _node("Area/Effects/Trees/Tree1") as Sprite2D
	var cast := shadows.call("shadow_of", tree) as Sprite2D
	if cast:
		_check(cast.texture == tree.texture and cast.region_rect == tree.region_rect, "the same outline as the tree")
		_check((cast.material as ShaderMaterial).shader == (tree.material as ShaderMaterial).shader, "moving with it")
	var sprite := player.get_node("AnimatedSprite2D") as AnimatedSprite2D
	Input.action_press("move_right")
	await _frames(30)
	var mine := shadows.call("shadow_of", player) as Sprite2D
	if mine:
		var now := sprite.sprite_frames.get_frame_texture(sprite.animation, sprite.frame)
		_check(mine.texture == now and absf(mine.position.x - player.global_position.x) < 2.0, "Raka's follows him, step for step")
	Input.action_release("move_right")
	return true


func test_buying_bread() -> bool:
	var player := await _open_ready()
	var seller := _node("Area/NPCs/Vendor") as Node2D
	var bag := _node("Inventory")
	player.position.x = seller.position.x - 2.0
	await _frames(10)
	_check((_node("InteractionUI/Prompt") as Label).text.contains("Beli roti"), "bread is for sale")
	await _tap("interact")
	await _frames(5)
	_check(bag.get("money") == 500000, "asking costs nothing")
	await _tap("interact")
	await _frames(5)
	_check(bag.get("money") == 495000, "one loaf is Rp5.000 (left %d)" % bag.get("money"))
	_check("Roti A" in bag.call("item_names"), "Roti A, not the old name")
	var text := ""
	for path: String in ["Area/Interactables", "Area/NPCs"]:
		for point: Node in _node(path).find_children("*", "Area2D", true, false):
			text += str(point.get("message")) + str(point.get("extra_lines"))
	_check("Roti A" in text and not "Senja" in text, "nobody calls it by the old name")
	# The painted sign is redrawn too: the old words were 39 pixels wide, the new ones 23.
	var sheet := (load("res://assets/environments/station_arunika/exports/station_buildings.png") as Texture2D).get_image()
	var stall := _node("Area/Scenery/bread_stall") as Sprite2D
	var at := Vector2i(stall.region_rect.position) + Vector2i(10, 2)
	var left := 999
	var right := 0
	for y in range(at.y + 3, at.y + 12):
		for x in range(at.x + 3, at.x + 65):
			if sheet.get_pixel(x, y).to_html(false) == "2a2433":
				left = mini(left, x)
				right = maxi(right, x)
	_check(right > left and right - left < 30, "the stall sign reads ROTI A (%d px)" % (right - left + 1))
	return true


func test_phone_wallpaper() -> bool:
	await _open_ready()
	await _tap("inventory")
	await _tap("move_right")
	await _tap("interact")
	var phone := _node("Inventory/Phone") as Control
	var walls := phone.find_children("*", "TextureRect", true, false).filter(func(n: Node) -> bool:
		return (n as TextureRect).texture.resource_path.ends_with("wallpaper.png"))
	_check(walls.size() == 1, "the home screen has a wallpaper")
	if walls.is_empty():
		return false
	var image := (walls[0] as TextureRect).texture.get_image()
	var colours := {}
	for y in range(0, image.get_height(), 2):
		for x in range(0, image.get_width(), 2):
			colours[image.get_pixel(x, y).to_html()] = true
	_check(image.get_size() == Vector2i(142, 204) and colours.size() >= 20, "a painted picture filling the screen (%d colours)" % colours.size())
	return true
