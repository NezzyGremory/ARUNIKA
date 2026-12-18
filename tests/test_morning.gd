extends SceneTree
## The end of the market evening: Adik asks to go home, the screen goes black and it is five in the
## morning in Raka's room, where Fillya calls, and the call takes him on to the alun-alun.
## Run through tests/run_tests.ps1.

const GAME := "res://scenes/world/game.tscn"
const PASAR := "res://scenes/areas/pasar/pasar_arunika.tscn"
const UPPER := "res://scenes/areas/raka_house/upper_floor.tscn"
const ALUN := "res://scenes/areas/alun_alun/aloen_aloen_arunika.tscn"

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


func _run() -> void:
	var game := (load(GAME) as PackedScene).instantiate()
	game.set("play_intro", false)
	root.add_child(game)
	for i in 5:
		await physics_frame
	for flag in [&"station_arunika_done", &"market_reached", StringName("told_res://scenes/areas/desa_pendek/desa_pendek.tscn")]:
		game.call("set_flag", flag)
	game.get_node("WorldTime").call("set_time", 16, 50)
	await game.call("change_area", PASAR, &"Start")
	for i in 30:
		await physics_frame
	var player := game.get_node("Player") as Player
	var walk := game.get_node("Area/Walk")
	_check(bool(walk.get("running")), "the stroll runs in the market")
	Engine.time_scale = 4.0
	player.position.x = float(walk.get("end_x")) + 4.0
	var seen_call := false
	var in_room := false
	for frame in 20000:
		await physics_frame
		if frame % 40 < 4:
			Input.action_press("dialogue_advance")
		else:
			Input.action_release("dialogue_advance")
		seen_call = seen_call or game.has_node("MorningCall")
		in_room = in_room or (game.get_node("Area") as Node).scene_file_path == UPPER
		if seen_call and not game.has_node("MorningCall"):
			break
	Input.action_release("dialogue_advance")
	Engine.time_scale = 1.0
	_check(seen_call, "the morning scene starts after the market")
	_check(in_room, "he wakes in his own room")
	_check((game.get_node("Area") as Node).scene_file_path == ALUN, "and the call takes him on to the alun-alun")
	_check(int(game.get_node("WorldTime").call("hour")) == 6, "it is six by the time he is at the square")
	_check(bool(game.call("has_flag", &"morning_call_done")), "the call has been made")
	_check(bool(game.call("has_flag", &"market_toured")), "the market is done")
	_check(not game.has_node("MorningCall"), "the scene cleans itself up")
	for i in 120:
		await physics_frame
	var square := game.get_node_or_null("Area/Cerita")
	if square == null:
		for node in game.get_node("Area").find_children("*", "Node2D", true, false):
			if node.get_script() and str(node.get_script().resource_path).ends_with("alun_story.gd"):
				square = node
	_check(square != null and bool(square.get("running")), "Fillya's morning at the square begins")
	_check(square != null and square.get_node_or_null("Fillya") != null, "she is there waiting")
	print("RESULT: %d passed, %d failed" % [_passed, _failed])
	for i in 5:
		OS.delay_msec(60)
		await process_frame
	quit(1 if _failed > 0 else 0)
