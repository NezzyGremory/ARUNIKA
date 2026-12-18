extends SceneTree
## Lereng Kabut, the slope above Mbah Surya's: an overcast, misty, muddy daytime place built to
## be walked across, and the ways in and out of it. Run through tests/run_tests.ps1.

const GAME := "res://scenes/world/game.tscn"
const SLOPE := "res://scenes/areas/gunung/lereng_kabut.tscn"
const PATH := "res://scenes/areas/gunung/jalur_gunung.tscn"
const HOUSE := "res://scenes/areas/gunung/rumah_mbah.tscn"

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


func _frames(count: int) -> void:
	for i in count:
		await physics_frame


func _run() -> void:
	if not ResourceLoader.exists(SLOPE):
		_check(false, "the slope scene exists")
		print("RESULT: 0 passed, 1 failed")
		quit(1)
		return
	var packed := load(SLOPE) as PackedScene
	var area := packed.instantiate() as Area
	_check(area != null, "it is an Area")
	_check(area.bounds.size.x >= 2800.0, "it is long enough to climb across")
	_check(area.find_children("*", "Parallax2D", true, false).size() >= 5, "its sky and hills are layers that move apart")
	_check(area.find_children("Kabut*", "ColorRect", true, false).size() >= 4, "mist lies at several depths")
	_check(area.find_children("Genangan*", "", true, false).size() >= 5, "there are puddles in the mud")
	_check(area.find_children("Batu*", "Sprite2D", true, false).size() >= 6, "there are mossy rocks")
	_check(area.find_children("Pohon*", "Sprite2D", true, false).size() >= 6, "there are trees, living and dead")
	_check(area.find_children("*", "CPUParticles2D", true, false).size() >= 2, "it drips and drifts")
	_check(area.find_child("Ground", true, false) is StaticBody2D, "the ground holds")
	for spawn in ["Start", "FromAbove"]:
		_check(area.get_node("SpawnPoints").has_node(spawn), "you can arrive at %s" % spawn)
	_check(area.find_child("KeBawah", true, false) != null, "there is a way back down")
	var profile := area.profile
	_check(profile != null and &"cloudy" in profile.get("weathers") and not &"clear" in profile.get("weathers"), "the sky stays overcast")
	area.free()

	var game := (load(GAME) as PackedScene).instantiate()
	game.set("play_intro", false)
	root.add_child(game)
	await _frames(5)
	for flag in [&"station_arunika_done", &"morning_call_done", &"alun_done", &"spring_done", &"murkala_done", &"antar_done", &"gunung_done"]:
		game.call("set_flag", flag)

	# The path leads up only once Mbah has been visited.
	await game.call("change_area", PATH, &"Start")
	await _frames(20)
	var up := game.get_node("Area").find_child("KeAtas", true, false)
	_check(up != null, "the path has a way up")
	if up:
		_check(not bool(up.call("is_open")), "it is shut before the visit")
		game.call("set_flag", &"mbah_done")
		# The story that plays up here has its own test.
		game.call("set_flag", &"kabut_done")
		await _frames(40)
		_check(bool(up.call("is_open")), "and opens after it")
		_check(String(up.get("target_scene")) == SLOPE, "and goes to the slope")

	# Mbah's house has a door out, to the hut.
	await game.call("change_area", HOUSE, &"Start")
	await _frames(20)
	var out := game.get_node("Area").find_child("Keluar", true, false)
	_check(out != null and String(out.get("target_scene")) == PATH, "Mbah's house has a door out to the path")


	# Walk the whole slope.
	await game.call("change_area", SLOPE, &"Start")
	await _frames(40)
	var player := game.get_node("Player") as Player
	var width: float = (game.get_node("Area") as Area).bounds.size.x
	_check(player.position.x < 200.0, "Raka arrives at the low end")
	Engine.time_scale = 4.0
	Input.action_press("move_right")
	var lowest := 0.0
	for i in 2400:
		await physics_frame
		lowest = maxf(lowest, player.position.y)
		if player.position.x > width - 120.0:
			break
	Input.action_release("move_right")
	Engine.time_scale = 1.0
	_check(player.position.x > width - 160.0, "he can walk all the way up")
	_check(lowest < 215.0, "and never falls through")
	var end := game.get_node("Area").find_child("Ujung", true, false)
	_check(end != null, "the far end tells him how the way goes on")

	# The slope lives: crows on the rocks, eyes in the dark.
	var life := game.get_node("Area").find_child("Hidup", true, false)
	_check(life != null, "something lives on the slope")
	if life:
		_check((life.get("eye_spots") as PackedVector2Array).size() >= 5, "eyes shine in the bushes")
		var seat: Vector2 = (life.get("rocks") as PackedVector2Array)[0]
		player.position = seat + Vector2(-40, 0)
		await _frames(30)
		var lifted := 0
		for bird: Dictionary in life.get("_crows"):
			if bird[&"state"] != &"sit":
				lifted += 1
		_check((life.get("_crows") as Array).size() >= 5 and lifted >= 1, "crows take off when he comes near")
		var spot: Vector2 = (life.get("eye_spots") as PackedVector2Array)[1]
		player.position = Vector2(spot.x - 200.0, 192.0)
		await _frames(150)
		_check(float((life.get("_eye_alpha") as PackedFloat32Array)[1]) > 0.1, "the eyes show up as he nears")
	player.position.x = 100.0

	# And back down.
	player.position.x = 100.0
	await _frames(10)
	Input.action_press("move_left")
	var arrived := false
	for i in 600:
		await physics_frame
		var current := game.get_node_or_null("Area") as Node
		if current and current.scene_file_path == PATH:
			arrived = true
			break
	Input.action_release("move_left")
	_check(arrived, "walking off the low end goes back to the path")
	print("RESULT: %d passed, %d failed" % [_passed, _failed])
	for i in 5:
		OS.delay_msec(60)
		await process_frame
	quit(1 if _failed > 0 else 0)
