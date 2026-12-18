extends SceneTree
## The way from the forest into the castle, the meeting in the courtyard, and back to normal.

const GAME := "res://scenes/world/game.tscn"
const FOREST := "res://scenes/areas/fantasi/hutan_fantasi.tscn"

var _passed := 0
var _failed := 0


func _init() -> void:
	_run.call_deferred()


func _run() -> void:
	var game := (load(GAME) as PackedScene).instantiate()
	game.set("play_intro", false)
	root.add_child(game)
	current_scene = game
	await _frames(10)
	game.call("set_flag", &"fantasi_tiba")
	await game.call("change_area", FOREST, &"Datang")
	await _frames(10)
	var player := get_first_node_in_group(&"player") as Player
	var sprite := player.get_node("AnimatedSprite2D") as AnimatedSprite2D
	var camera := player.get_node("Camera2D") as Camera2D
	var own := sprite.sprite_frames
	var speeds := [player.walk_speed, player.run_speed, player.acceleration]

	player.global_position.x = 1470.0
	Input.action_press(&"move_right")
	await _until(func() -> bool: return game.get("area").name == &"Area" and game.get("area").has_node("Pertemuan"), 600)
	Input.action_release(&"move_right")
	var area: Node = game.get("area")
	_check(area.has_node("Pertemuan"), "walking out of the forest reaches the castle")
	var meeting := area.get_node("Pertemuan")
	await _talk_until(func() -> bool: return not bool(meeting.get("running")) and bool(meeting.get("_started")), 900)
	_check(sprite.sprite_frames == own and not bool(meeting.get("active")), "he arrives at ease")
	_check(meeting.get("fillya") != null, "Fillya lies in the cage")
	_check(meeting.get("murkala") == null, "Murkala has not shown himself")

	player.position.x = 376.0
	await _talk_until(func() -> bool: return bool(meeting.get("active")) and not bool(meeting.get("running")), 3000)
	_check(bool(meeting.get("active")), "the meeting begins")
	_check(meeting.get("murkala") != null and (meeting.get("murkala") as CanvasItem).visible, "Murkala stands there")
	_check(sprite.sprite_frames != own and sprite.sprite_frames.has_animation(&"start"), "Raka is on his guard")
	_check(player.run_speed > float(speeds[1]) and player.acceleration > 0.0, "quicker, with a little weight")
	var fps := sprite.sprite_frames.get_animation_speed(&"run") / player.run_speed
	_check(is_equal_approx(fps, own.get_animation_speed(&"run") / float(speeds[1])), "his feet keep pace with the ground")
	var boss := area.get_node("Puncak")
	await _until(func() -> bool: return player.is_physics_processing(), 900)
	# Held still here: this file is about how he carries himself; test_boss.gd has the fight.
	boss.set("quiet", true)
	_check(player.is_physics_processing(), "the player has him back")

	var seen := {}
	Input.action_press(&"run")
	Input.action_press(&"move_right")
	for i in 40:
		await physics_frame
		seen[sprite.animation] = true
	Input.action_release(&"move_right")
	Input.action_press(&"move_left")
	for i in 40:
		await physics_frame
		seen[sprite.animation] = true
	Input.action_release(&"move_left")
	Input.action_release(&"run")
	for i in 40:
		await physics_frame
		seen[sprite.animation] = true
	for name: StringName in [&"start", &"run", &"turn", &"stop", &"idle"]:
		_check(seen.has(name), "plays %s" % name)
	player.position.x = 800.0
	Input.action_press(&"run")
	Input.action_press(&"move_right")
	await _frames(60)
	Input.action_release(&"move_right")
	Input.action_release(&"run")
	_check(player.position.x < 822.0, "the far wall holds (%.0f)" % player.position.x)

	meeting.call("end_encounter")
	await _frames(90)
	_check(sprite.sprite_frames == own, "his own frames come back")
	_check([player.walk_speed, player.run_speed, player.acceleration] == speeds, "and his own speeds")
	_check(is_zero_approx(camera.offset.x), "the camera returns")
	_check((meeting.get("barriers") as Array).is_empty(), "the walls fall")
	meeting.call("activate")
	await _frames(5)
	await game.call("change_area", FOREST, &"Datang")
	await _frames(10)
	_check(sprite.sprite_frames == own and player.run_speed == float(speeds[1]), "leaving gives him back as he was")

	# Thunder still ringing at the way out is reported as a resource left in use.
	for ringing: Node in root.find_children("*", "AudioStreamPlayer", true, false):
		(ringing as AudioStreamPlayer).stop()
	await _frames(20)
	print("kastil: %d passed, %d failed" % [_passed, _failed])
	quit(1 if _failed else 0)


func _check(good: bool, what: String) -> void:
	if good:
		_passed += 1
	else:
		_failed += 1
		print("FAIL: ", what)


func _frames(count: int) -> void:
	for i in count:
		await process_frame


func _until(done: Callable, limit: int) -> void:
	for i in limit:
		if done.call():
			return
		await process_frame


func _talk_until(done: Callable, limit: int) -> void:
	for i in limit:
		if done.call():
			return
		Input.action_press(&"dialogue_advance")
		await process_frame
		Input.action_release(&"dialogue_advance")
		await process_frame
