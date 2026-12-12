extends SceneTree
## Headless behaviour tests for the prototype.
## Run through tests/run_tests.ps1, which also fails the run on script errors.

const MAIN_SCENE := "res://scenes/main/main.tscn"
const SETTLE_FRAMES := 60

var _passed := 0
var _failed := 0
var _main: Node


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	var tests: Array[String] = [
		"test_display_settings",
		"test_input_actions",
		"test_main_scene_is_configured",
		"test_player_structure",
		"test_gravity_and_ground_collision",
		"test_idle_stays_still",
		"test_move_right_and_left",
		"test_opposite_inputs_cancel",
		"test_jump_and_land",
		"test_no_jump_in_mid_air",
		"test_wall_stops_player",
		"test_camera_follows_player",
		"test_camera_stops_at_room_edge",
		"test_interaction_prompt_follows_range",
		"test_interaction_opens_and_closes_message",
		"test_interaction_closes_when_walking_away",
		"test_interaction_without_target_does_nothing",
		"test_interaction_picks_nearest",
		"test_interaction_target_removed",
		"test_raka_sprite_frames",
		"test_raka_has_no_glasses",
		"test_raka_idle_wind",
		"test_raka_movement_cloth",
		"test_dust_on_jump_and_landing",
		"test_dust_while_running_only",
		"test_raka_art_is_clean",
		"test_raka_fits_the_player",
		"test_raka_interact_animation",
		"test_walk_and_run_speeds",
		"test_run_needs_direction",
		"test_running_jump",
		"test_raka_animation_exports",
		"test_raka_frames_keep_their_uid",
	]
	for test_name in tests:
		var finished: bool = await call(test_name)
		if not finished:
			_check(false, "%s did not finish" % test_name)
		_release_all()
		await _unload_main()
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


func _release_all() -> void:
	for action in ["move_left", "move_right", "jump", "run", "interact", "cancel"]:
		Input.action_release(action)


func _unload_main() -> void:
	if is_instance_valid(_main):
		_main.queue_free()
		await process_frame
	_main = null


## Loads the main scene and waits for the player to settle. Null if it cannot load.
func _spawn() -> CharacterBody2D:
	if not ResourceLoader.exists(MAIN_SCENE):
		_check(false, "main scene exists")
		return null
	_main = (load(MAIN_SCENE) as PackedScene).instantiate()
	root.add_child(_main)
	await _frames(SETTLE_FRAMES)
	return _main.get_node_or_null("Player") as CharacterBody2D


func test_display_settings() -> bool:
	_check(ProjectSettings.get_setting("display/window/size/viewport_width") == 426, "viewport width 426")
	_check(ProjectSettings.get_setting("display/window/size/viewport_height") == 240, "viewport height 240")
	_check(ProjectSettings.get_setting("display/window/stretch/mode") == "canvas_items", "stretch mode canvas_items")
	_check(ProjectSettings.get_setting("display/window/stretch/aspect") == "keep", "stretch aspect keep")
	_check(ProjectSettings.get_setting("rendering/textures/canvas_textures/default_texture_filter") == 0, "nearest texture filter")
	return true


func test_input_actions() -> bool:
	var expected := {
		"move_left": [KEY_A, KEY_LEFT],
		"move_right": [KEY_D, KEY_RIGHT],
		"jump": [KEY_SPACE],
		"interact": [KEY_E],
		"run": [KEY_SHIFT],
		"cancel": [KEY_ESCAPE],
		"dialogue_advance": [KEY_SPACE, KEY_ENTER, KEY_E],
	}
	for action: String in expected:
		var keys: Array = []
		if InputMap.has_action(action):
			for event in InputMap.action_get_events(action):
				var key_event := event as InputEventKey
				# Modifier keys bound in the editor carry only `keycode`.
				keys.append(key_event.physical_keycode if key_event.physical_keycode else key_event.keycode)
		var all_present: bool = (expected[action] as Array).all(func(key: int) -> bool: return key in keys)
		_check(all_present, "input action %s has its default keys" % action)
	return true


func test_main_scene_is_configured() -> bool:
	_check(ProjectSettings.get_setting("application/run/main_scene", "") != "", "a main scene is set in project")
	var player := await _spawn()
	_check(player != null, "main scene contains Player")
	return true


func test_player_structure() -> bool:
	var player := await _spawn()
	if player == null:
		return false
	for path in ["AnimatedSprite2D", "CollisionShape2D", "Camera2D", "InteractionArea/CollisionShape2D"]:
		_check(player.has_node(path), "player has %s" % path)
	var sprite := player.get_node("AnimatedSprite2D") as AnimatedSprite2D
	for animation in ["idle", "walk", "run", "jump", "fall", "interact"]:
		_check(sprite.sprite_frames.has_animation(animation), "animation %s exists" % animation)
	return true


func test_gravity_and_ground_collision() -> bool:
	var player := await _spawn()
	if player == null:
		return false
	var floor_y := player.position.y
	player.position.y -= 60.0
	player.velocity = Vector2.ZERO
	await _frames(5)
	_check(player.velocity.y > 0.0, "gravity pulls an airborne player down")
	_check(player.get_node("AnimatedSprite2D").animation == &"fall", "fall animation while falling")
	await _frames(SETTLE_FRAMES)
	_check(player.is_on_floor(), "player lands on the ground")
	_check(absf(player.position.y - floor_y) < 1.0, "player does not sink through the ground")
	return true


func test_idle_stays_still() -> bool:
	var player := await _spawn()
	if player == null:
		return false
	var start := player.position
	await _frames(30)
	_check(player.position.distance_to(start) < 0.5, "no drift without input")
	_check(player.get_node("AnimatedSprite2D").animation == &"idle", "idle animation when still")
	return true


func test_move_right_and_left() -> bool:
	var player := await _spawn()
	if player == null:
		return false
	var sprite := player.get_node("AnimatedSprite2D") as AnimatedSprite2D
	var start_x := player.position.x
	Input.action_press("move_right")
	await _frames(30)
	_check(player.position.x > start_x + 20.0, "move_right moves right")
	_check(sprite.animation == &"walk", "walk animation while moving")
	_check(not sprite.flip_h, "faces right")
	Input.action_release("move_right")
	await _frames(20)
	_check(is_zero_approx(player.velocity.x), "stops after release")
	var turn_x := player.position.x
	Input.action_press("move_left")
	await _frames(30)
	_check(player.position.x < turn_x - 20.0, "move_left moves left")
	_check(sprite.flip_h, "faces left")
	return true


func test_opposite_inputs_cancel() -> bool:
	var player := await _spawn()
	if player == null:
		return false
	var start_x := player.position.x
	Input.action_press("move_left")
	Input.action_press("move_right")
	await _frames(30)
	_check(absf(player.position.x - start_x) < 0.5, "left plus right stays put")
	return true


func test_jump_and_land() -> bool:
	var player := await _spawn()
	if player == null:
		return false
	var floor_y := player.position.y
	Input.action_press("jump")
	await _frames(3)
	_check(player.velocity.y < 0.0, "jump moves the player up")
	_check(player.get_node("AnimatedSprite2D").animation == &"jump", "jump animation while rising")
	var highest := floor_y
	for i in 90:
		await physics_frame
		highest = minf(highest, player.position.y)
	var height := floor_y - highest
	_check(height > 32.0 and height < 56.0, "jump height clears two tiles (got %.1f px)" % height)
	_check(player.is_on_floor(), "lands again")
	return true


func test_no_jump_in_mid_air() -> bool:
	var player := await _spawn()
	if player == null:
		return false
	Input.action_press("jump")
	await _frames(3)
	Input.action_release("jump")
	await _frames(25)
	var falling_speed := player.velocity.y
	Input.action_press("jump")
	await _frames(2)
	_check(not player.is_on_floor() and player.velocity.y >= falling_speed, "no second jump in the air")
	return true


func test_wall_stops_player() -> bool:
	var player := await _spawn()
	if player == null:
		return false
	Input.action_press("move_left")
	await _frames(240)
	_check(player.position.x > 0.0, "left wall keeps the player inside the room")
	_check(player.is_on_floor(), "still grounded against the wall")
	return true


func test_camera_follows_player() -> bool:
	var player := await _spawn()
	if player == null:
		return false
	var camera := player.get_node("Camera2D") as Camera2D
	_check(camera.is_current(), "player camera is current")
	player.position.x = 480.0
	camera.reset_smoothing()
	await _frames(10)
	_check(absf(camera.get_screen_center_position().x - 480.0) < 2.0, "camera centres on the player")
	return true


func test_camera_stops_at_room_edge() -> bool:
	var player := await _spawn()
	if player == null:
		return false
	var camera := player.get_node("Camera2D") as Camera2D
	camera.reset_smoothing()
	await _frames(10)
	_check(absf(camera.get_screen_center_position().x - 213.0) < 2.0, "camera does not show past the left edge")
	return true


## Presses an action for two frames, then releases it for two.
func _tap(action: String) -> void:
	Input.action_press(action)
	await _frames(2)
	Input.action_release(action)
	await _frames(2)


func _move_player(player: CharacterBody2D, x: float) -> void:
	player.position.x = x
	await _frames(5)


func _prompt() -> Label:
	return _main.get_node_or_null("InteractionUI/Prompt") as Label


func _panel() -> Control:
	return _main.get_node_or_null("InteractionUI/MessagePanel") as Control


## The player standing beside the test room's examine point. Null if anything is missing.
func _spawn_beside_point() -> CharacterBody2D:
	var player := await _spawn()
	if player == null:
		return null
	var point := _main.get_node_or_null("Room/ExaminePoint") as Node2D
	if point == null or _prompt() == null or _panel() == null:
		_check(false, "examine point and interaction UI exist")
		return null
	await _move_player(player, point.position.x)
	return player


func test_interaction_prompt_follows_range() -> bool:
	var player := await _spawn_beside_point()
	if player == null:
		return false
	var point := _main.get_node("Room/ExaminePoint") as Node2D
	_check(_prompt().visible, "prompt shows in range")
	_check(_prompt().text == "E - %s" % point.get("prompt_text"), "prompt names the key and action")
	_check(not _panel().visible, "message hidden before pressing interact")
	await _move_player(player, point.position.x - 80.0)
	_check(not _prompt().visible, "prompt hides out of range")
	return true


func test_interaction_opens_and_closes_message() -> bool:
	var player := await _spawn_beside_point()
	if player == null:
		return false
	var text := _panel().get_node("Text") as Label
	await _tap("interact")
	_check(_panel().visible, "interact opens the message")
	_check(text.text == _main.get_node("Room/ExaminePoint").get("message"), "message shows the point's text")
	_check(not _prompt().visible, "prompt hides while reading")
	var screen := Rect2(0, 0, 426, 240)
	_check(screen.encloses(_panel().get_global_rect()), "message panel fits the base resolution")
	await _tap("interact")
	_check(not _panel().visible, "interact closes the message")
	_check(_prompt().visible, "prompt returns after closing")
	await _tap("interact")
	await _tap("cancel")
	_check(not _panel().visible, "cancel closes the message")
	return true


func test_interaction_closes_when_walking_away() -> bool:
	var player := await _spawn_beside_point()
	if player == null:
		return false
	await _tap("interact")
	await _move_player(player, player.position.x - 80.0)
	_check(not _panel().visible, "walking away closes the message")
	_check(not _prompt().visible, "no prompt after walking away")
	return true


func test_interaction_without_target_does_nothing() -> bool:
	var player := await _spawn()
	if player == null or _panel() == null:
		return false
	await _tap("interact")
	_check(not _panel().visible, "interact with nothing nearby opens nothing")
	return true


func test_interaction_picks_nearest() -> bool:
	var player := await _spawn_beside_point()
	if player == null:
		return false
	var point := _main.get_node("Room/ExaminePoint") as Node2D
	var other := (load("res://scenes/objects/examine_point.tscn") as PackedScene).instantiate() as Node2D
	other.set("prompt_text", "Other")
	other.position = point.position + Vector2(20, 0)
	_main.get_node("Room").add_child(other)
	await _move_player(player, point.position.x + 18.0)
	_check(_prompt().text == "E - Other", "nearest point wins")
	await _move_player(player, point.position.x + 2.0)
	_check(_prompt().text == "E - %s" % point.get("prompt_text"), "target updates while both overlap")
	return true


func test_interaction_target_removed() -> bool:
	var player := await _spawn_beside_point()
	if player == null:
		return false
	await _tap("interact")
	_main.get_node("Room/ExaminePoint").queue_free()
	await _frames(5)
	_check(not _panel().visible, "message closes when its object is removed")
	_check(not _prompt().visible, "prompt clears when its object is removed")
	return true


func _raka_frames(player: CharacterBody2D) -> SpriteFrames:
	return (player.get_node("AnimatedSprite2D") as AnimatedSprite2D).sprite_frames


func _frame_image(frames: SpriteFrames, animation: String, index: int) -> Image:
	return frames.get_frame_texture(animation, index).get_image()


func test_raka_sprite_frames() -> bool:
	var player := await _spawn()
	if player == null:
		return false
	var frames := _raka_frames(player)
	var expected := {"idle": 8, "walk": 8, "run": 6, "jump": 3, "fall": 2, "interact": 2}
	for animation: String in expected:
		var found := frames.has_animation(animation)
		var count := frames.get_frame_count(animation) if found else 0
		_check(count == expected[animation], "%s has %d frames (got %d)" % [animation, expected[animation], count])
		if count == 0:
			continue
		var sized := true
		var distinct := true
		for i in count:
			var image := _frame_image(frames, animation, i)
			sized = sized and image.get_size() == Vector2i(48, 64)
			if count > 1:
				distinct = distinct and image.get_data() != _frame_image(frames, animation, (i + 1) % count).get_data()
		_check(sized, "%s frames are 48x64" % animation)
		_check(distinct, "%s never repeats a frame back to back" % animation)
	for looping: String in ["idle", "walk", "run", "fall"]:
		_check(frames.get_animation_loop(looping), "%s loops" % looping)
	_check(not frames.get_animation_loop("jump"), "jump plays once")
	_check(not frames.get_animation_loop("interact"), "interact plays once")
	return true


func test_raka_art_is_clean() -> bool:
	var player := await _spawn()
	if player == null:
		return false
	var frames := _raka_frames(player)
	var colours := {}
	var soft_pixels := 0
	for animation in frames.get_animation_names():
		for i in frames.get_frame_count(animation):
			var image := _frame_image(frames, animation, i)
			for y in image.get_height():
				for x in image.get_width():
					var pixel := image.get_pixel(x, y)
					if pixel.a > 0.0 and pixel.a < 1.0:
						soft_pixels += 1
					elif pixel.a == 1.0:
						colours[pixel.to_rgba32()] = true
	_check(soft_pixels == 0, "no half-transparent (anti-aliased) pixels")
	_check(colours.size() <= 40, "limited shared palette (got %d colours)" % colours.size())
	_check(_frame_image(frames, "idle", 0).get_pixel(0, 0).a == 0.0, "transparent background")
	return true


func test_raka_fits_the_player() -> bool:
	var player := await _spawn()
	if player == null:
		return false
	var sprite := player.get_node("AnimatedSprite2D") as AnimatedSprite2D
	var used := _frame_image(sprite.sprite_frames, "idle", 0).get_used_rect()
	var shape := player.get_node("CollisionShape2D") as CollisionShape2D
	var size := (shape.shape as RectangleShape2D).size
	_check(used.end.y == 64, "feet touch the bottom of the canvas")
	_check(sprite.position == Vector2(0, -32), "canvas bottom sits on the player origin")
	_check(is_equal_approx(shape.position.y + size.y / 2.0, 0.0), "collision ends at the feet")
	_check(size.y >= used.size.y * 0.8 and size.y <= used.size.y, "collision height matches the body (%d of %d px)" % [int(size.y), used.size.y])
	_check(size.x >= 10.0 and size.x < used.size.x, "collision is narrower than the artwork")
	return true


func test_raka_interact_animation() -> bool:
	var player := await _spawn_beside_point()
	if player == null:
		return false
	var sprite := player.get_node("AnimatedSprite2D") as AnimatedSprite2D
	await _tap("interact")
	_check(sprite.animation == &"interact", "interact animation while reading")
	await _tap("interact")
	_check(sprite.animation == &"idle", "back to idle after closing")
	await _tap("interact")
	Input.action_press("move_left")
	await _frames(5)
	_check(sprite.animation == &"walk", "moving overrides the interact animation")
	return true


## Horizontal pixels per second while the given actions are held.
func _speed_holding(player: CharacterBody2D, actions: Array[String]) -> float:
	for action in actions:
		Input.action_press(action)
	await _frames(10)
	var start := player.position.x
	await _frames(60)
	return absf(player.position.x - start)


func test_walk_and_run_speeds() -> bool:
	var player := await _spawn()
	if player == null:
		return false
	var sprite := player.get_node("AnimatedSprite2D") as AnimatedSprite2D
	# A clear stretch of floor: nothing to bump into before x = 640.
	await _move_player(player, 400.0)
	var walking := await _speed_holding(player, ["move_right"])
	_check(absf(walking - 45.0) < 3.0, "walks at 45 px/s (got %.1f)" % walking)
	_check(sprite.animation == &"walk", "walk animation without run held")
	var running := await _speed_holding(player, ["run"])
	_check(absf(running - 100.0) < 4.0, "runs at 100 px/s (got %.1f)" % running)
	_check(sprite.animation == &"run", "run animation with run held")
	Input.action_release("run")
	await _frames(5)
	_check(sprite.animation == &"walk", "releasing run returns to walk")
	return true


func test_run_needs_direction() -> bool:
	var player := await _spawn()
	if player == null:
		return false
	var sprite := player.get_node("AnimatedSprite2D") as AnimatedSprite2D
	var start := player.position.x
	Input.action_press("run")
	await _frames(20)
	_check(absf(player.position.x - start) < 0.5, "run alone does not move")
	_check(sprite.animation == &"idle", "run alone stays idle")
	return true


func test_running_jump() -> bool:
	var player := await _spawn()
	if player == null:
		return false
	await _move_player(player, 500.0)
	Input.action_press("move_right")
	Input.action_press("run")
	await _frames(10)
	Input.action_press("jump")
	var start := player.position.x
	await _frames(20)
	_check(not player.is_on_floor(), "running jump leaves the ground")
	_check(player.position.x - start > 28.0, "running speed carries into the jump")
	return true


## Godot recolours fully transparent pixels on import, so blank them before comparing.
func _visible_pixels(image: Image) -> PackedByteArray:
	for y in image.get_height():
		for x in image.get_width():
			if image.get_pixel(x, y).a == 0.0:
				image.set_pixel(x, y, Color(0, 0, 0, 0))
	return image.get_data()


## Re-exporting must keep the id that player.tscn refers to.
func test_raka_frames_keep_their_uid() -> bool:
	var id := ResourceLoader.get_resource_uid("res://resources/characters/raka_frames.tres")
	_check(id != ResourceUID.INVALID_ID, "raka_frames.tres has a uid")
	var scene := FileAccess.get_file_as_string("res://scenes/player/player.tscn")
	_check(id != ResourceUID.INVALID_ID and scene.contains(ResourceUID.id_to_text(id)), "player.tscn refers to that uid")
	return true


## Each animation has its own strip, identical to the frames the game plays.
func test_raka_animation_exports() -> bool:
	var frames := load("res://resources/characters/raka_frames.tres") as SpriteFrames
	for animation in frames.get_animation_names():
		var path := "res://assets/characters/raka/exports/raka_%s.png" % animation
		if not FileAccess.file_exists(path):
			_check(false, "%s strip exists" % animation)
			continue
		var strip := Image.load_from_file(ProjectSettings.globalize_path(path))
		var count := frames.get_frame_count(animation)
		var matches := strip.get_size() == Vector2i(48 * count, 64)
		if matches:
			strip.convert(Image.FORMAT_RGBA8)
			for i in count:
				var played := frames.get_frame_texture(animation, i).get_image()
				played.convert(Image.FORMAT_RGBA8)
				if _visible_pixels(strip.get_region(Rect2i(48 * i, 0, 48, 64))) != _visible_pixels(played):
					matches = false
		_check(matches, "%s strip matches the %d frames in game" % [animation, count])
	return true


func test_raka_has_no_glasses() -> bool:
	var frames := load("res://resources/characters/raka_frames.tres") as SpriteFrames
	var frame_colour := Color("3a3244")
	var found := 0
	for animation in frames.get_animation_names():
		for i in frames.get_frame_count(animation):
			var image := frames.get_frame_texture(animation, i).get_image()
			for y in image.get_height():
				for x in image.get_width():
					var pixel := image.get_pixel(x, y)
					if pixel.a > 0.0 and pixel.is_equal_approx(frame_colour):
						found += 1
	_check(found == 0, "no glasses frame pixels (got %d)" % found)
	return true


## Hair and jacket move in the wind while the feet stay planted.
func test_raka_idle_wind() -> bool:
	var frames := load("res://resources/characters/raka_frames.tres") as SpriteFrames
	var hair := {}
	var jacket := {}
	var feet := {}
	for i in frames.get_frame_count(&"idle"):
		var image := frames.get_frame_texture(&"idle", i).get_image()
		hair[_visible_pixels(image.get_region(Rect2i(0, 0, 48, 25)))] = true
		jacket[_visible_pixels(image.get_region(Rect2i(0, 36, 22, 14)))] = true
		feet[_visible_pixels(image.get_region(Rect2i(0, 56, 48, 8)))] = true
	_check(hair.size() >= 4, "hair moves through at least 4 shapes (got %d)" % hair.size())
	_check(jacket.size() >= 4, "jacket tail moves through at least 4 shapes (got %d)" % jacket.size())
	_check(feet.size() == 1, "feet stay still (got %d shapes)" % feet.size())
	return true


## Leftmost yellow pixel (the jacket tail, when facing right) of one frame.
func _jacket_reach(image: Image) -> int:
	var yellows: Array[Color] = [Color("efbf47"), Color("cb9c3f"), Color("ffdc7a")]
	for x in image.get_width():
		for y in image.get_height():
			var pixel := image.get_pixel(x, y)
			if pixel.a > 0.0 and yellows.any(func(c: Color) -> bool: return pixel.is_equal_approx(c)):
				return x
	return image.get_width()


func test_raka_movement_cloth() -> bool:
	var frames := load("res://resources/characters/raka_frames.tres") as SpriteFrames
	var limits := {"walk": 17, "run": 12, "jump": 14, "fall": 12}
	for animation: String in limits:
		var reaches: Array[int] = []
		for i in frames.get_frame_count(animation):
			reaches.append(_jacket_reach(frames.get_frame_texture(animation, i).get_image()))
		_check(reaches.max() <= limits[animation], "%s jacket trails behind (leftmost x %s, limit %d)" % [animation, reaches, limits[animation]])
	return true


func _dust_count(player: CharacterBody2D) -> int:
	var dust := player.get_node_or_null("Dust")
	return dust.get_child_count() if dust else -1


func test_dust_on_jump_and_landing() -> bool:
	var player := await _spawn()
	if player == null:
		return false
	_check(_dust_count(player) == 0, "no dust while standing (got %d)" % _dust_count(player))
	Input.action_press("jump")
	await _frames(3)
	Input.action_release("jump")
	_check(_dust_count(player) == 1, "take-off puff (got %d)" % _dust_count(player))
	await _frames(32)
	_check(not player.is_on_floor(), "still airborne")
	_check(_dust_count(player) == 0, "take-off puff cleans itself up (got %d)" % _dust_count(player))
	var landed := false
	for i in 60:
		await _frames(1)
		if player.is_on_floor():
			landed = true
			break
	await _frames(2)
	_check(landed and _dust_count(player) == 1, "landing puff (got %d)" % _dust_count(player))
	return true


func test_dust_while_running_only() -> bool:
	var player := await _spawn()
	if player == null:
		return false
	await _move_player(player, 400.0)
	Input.action_press("move_right")
	var walked := 0
	for i in 60:
		await _frames(1)
		walked = maxi(walked, _dust_count(player))
	_check(walked == 0, "walking raises no dust (got %d)" % walked)
	Input.action_press("run")
	var ran := 0
	for i in 60:
		await _frames(1)
		ran = maxi(ran, _dust_count(player))
	_check(ran >= 1, "running raises dust (got %d)" % ran)
	return true
