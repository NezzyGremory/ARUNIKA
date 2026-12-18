extends SceneTree
## From Mbah Surya's door to the end of the visit: the salam, the talk inside, and the keris
## going into Raka's bag. Run through tests/run_tests.ps1.

const GAME := "res://scenes/world/game.tscn"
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


func _run() -> void:
	var game := (load(GAME) as PackedScene).instantiate()
	game.set("play_intro", false)
	root.add_child(game)
	for i in 5:
		await physics_frame
	for flag in [&"station_arunika_done", &"morning_call_done", &"alun_done", &"spring_done", &"murkala_done", &"antar_done"]:
		game.call("set_flag", flag)
	await game.call("change_area", PATH, &"Start")
	for i in 30:
		await physics_frame
	var door := game.get_node("Area").find_child("Pintu", true, false) as Interactable
	(game.get_node("Player") as Player).position.x = door.position.x
	door.opened.emit(game.get_node("Player"))
	Engine.time_scale = 4.0
	var inside := false
	var waiting := false
	var close := false
	var card := false
	for frame in 40000:
		await physics_frame
		if frame % 40 < 4:
			Input.action_press("dialogue_advance")
		else:
			Input.action_release("dialogue_advance")
		var area := game.get_node_or_null("Area") as Node
		if area and area.scene_file_path == HOUSE:
			inside = true
			close = close or (game.get_node("Player/Camera2D") as Camera2D).zoom.x > 1.25
			waiting = waiting or area.find_child("Mbah", true, false) != null
			card = card or area.find_child("KartuKeris", true, false) != null
			if bool(game.call("has_flag", &"mbah_done")) and (game.get_node("Player") as Player).is_physics_processing():
				break
	Input.action_release("dialogue_advance")
	Engine.time_scale = 1.0
	_check(bool(game.call("has_flag", &"gunung_done")), "the salam at the door is answered")
	_check(inside, "it takes them inside the house")
	_check(waiting, "Mbah Surya is in there")
	_check(close, "the camera comes in closer indoors")
	_check(card, "the keris is shown when he gives it")
	var owned: Array = game.get_node("Inventory").call("item_names")
	_check(owned.count("Keris Urtaman Ketip") == 1, "the keris is in the bag, once")
	_check(bool(game.call("has_flag", &"mbah_done")), "the visit ends")
	_check((game.get_node("Player") as Player).is_physics_processing(), "Raka is free again")
	print("RESULT: %d passed, %d failed" % [_passed, _failed])
	for i in 5:
		OS.delay_msec(60)
		await process_frame
	quit(1 if _failed > 0 else 0)
