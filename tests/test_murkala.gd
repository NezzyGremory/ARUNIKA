extends SceneTree
## Behaviour tests for the blessed water and the tale of Murkala. Run through tests/run_tests.ps1.

const GAME := "res://scenes/world/game.tscn"
const VILLAGE := "res://scenes/areas/desa_pendek/desa_pendek.tscn"
const GUNUNG := "res://scenes/areas/gunung/jalur_gunung.tscn"
const CITY := "res://scenes/areas/kota/pusat_kota.tscn"
const ROOM := "res://scenes/areas/raka_house/upper_floor.tscn"

var _passed := 0
var _failed := 0
var _game: Node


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


## Presses on through dialogue until `done` says so, or time runs out.
func _play_until(done: Callable, frames: int = 60000) -> bool:
	for f in frames:
		if done.call():
			Input.action_release("dialogue_advance")
			return true
		if f % 24 < 3:
			Input.action_press("dialogue_advance")
		else:
			Input.action_release("dialogue_advance")
		await physics_frame
	return false


## As _play_until, pressing E: for doors and things to use.
func _use_until(done: Callable, frames: int = 2400) -> bool:
	for f in frames:
		if done.call():
			Input.action_release("interact")
			Input.action_release("dialogue_advance")
			return true
		if f % 30 == 20:
			Input.action_press("interact")
			Input.action_press("dialogue_advance")
		elif f % 30 == 23:
			Input.action_release("interact")
			Input.action_release("dialogue_advance")
		await physics_frame
	return false


func _run() -> void:
	_game = (load(GAME) as PackedScene).instantiate()
	_game.set("play_intro", false)
	root.add_child(_game)
	await _frames(5)
	_game.call("set_flag", &"station_arunika_done")
	await _game.call("change_area", VILLAGE, &"Start")
	await _frames(30)
	var area := _game.get_node("Area")
	_check(not (area.get_node("MataAir") as CanvasItem).visible, "no burst main before the square is done")
	_check((area.get_node("NPCs") as CanvasItem).visible, "the village is its usual self")

	_game.call("set_flag", &"alun_done")
	await _game.call("change_area", ROOM, &"Start")
	await _frames(30)
	_check(not bool(_game.get_node("Area/Murkala").get("running")), "no talk in the room before the blessed water")
	await _game.call("change_area", VILLAGE, &"FromSquare")
	await _frames(40)
	area = _game.get_node("Area")
	var scene := area.get_node("MataAir")
	_check((scene as CanvasItem).visible, "the burst main is there after the square")
	_check(scene.get_node_or_null("Warga/Ibu") != null, "Ibu is in the crowd")
	_check(scene.get_node("Warga").get_child_count() >= 12, "a crowd has gathered")
	_check(scene.get_node("Genangan").get_child_count() >= 6, "there are puddles about")
	_check(_game.get_node("Weather").get("state") == &"heavy_rain", "it is raining hard")
	_check(not (area.get_node("NPCs") as CanvasItem).visible, "the night's people are put away")
	_check(bool(scene.get_node("Cerita").get("running")), "the scene at the hill runs")
	_check(scene.get_node("Cerita/Musik").get("tune") == &"badai", "with the storm's music")
	await _frames(150)
	_check(int(scene.get_node("Badai").get("strikes")) >= 1, "and lightning strikes")

	var reached := await _play_until(func() -> bool:
		var now := _game.get_node_or_null("Area")
		return now != null and now.scene_file_path == ROOM and not bool(_game.get("is_transitioning")))
	_check(reached and _game.call("has_flag", &"spring_done"), "it ends by taking him to his room")
	await _frames(40)
	var talk := _game.get_node("Area/Murkala")
	_check(bool(talk.get("running")), "the talk in the room starts")
	_check(talk.get_node("Musik").get("tune") == &"gelisah", "over uneasy music")
	_check((talk.get_node("Duduk") as CanvasItem).visible, "Raka is sitting at his desk")
	_check(not (_game.get_node("Player") as CanvasItem).visible, "and is not also standing there")
	var fillya := talk.get_node("Fillya") as Node2D
	var from := fillya.position.x
	await _frames(120)
	_check(absf(fillya.position.x - from) > 20.0, "Fillya paces up and down")
	_check(fillya.position.x < 200.0, "she paces inside his room, away from the stairs")

	reached = await _play_until(func() -> bool: return talk.get("book") != null)
	_check(reached, "the book of tales opens")
	_check(talk.get_node("Musik").get("tune") == &"dongeng", "the book has its own music")
	if reached:
		var book: Node = talk.get("book")
		_check(int(book.get("spread")) == 0, "it opens at the first spread")
		for expected in [1, 2]:
			await book.call("advance")
			_check(int(book.get("spread")) == expected, "the page turns to spread %d" % expected)
		book.call("advance")
	reached = await _play_until(func() -> bool: return talk.get("monitor") != null)
	_check(reached, "he looks it up on his computer")
	reached = await _play_until(func() -> bool: return int(_game.get_node("WorldTime").call("hour")) >= 12)
	_check(reached, "two hours pass at the computer")
	_check(talk.get_node("Musik").get("tune") == &"harapan", "and the music lifts when they find the name")
	reached = await _play_until(func() -> bool: return _game.call("has_flag", &"murkala_done"))
	_check(reached, "the scene finishes")
	reached = await _play_until(func() -> bool:
		var now := _game.get_node_or_null("Area")
		return now != null and now.scene_file_path == CITY and not bool(_game.get("is_transitioning")))
	_check(reached, "it goes on to the walk through the city")
	await _frames(40)
	var walk := _game.get_node("Area/Cerita")
	_check(bool(walk.get("running")), "he is seeing her home")
	_check(_game.get_node("Area/Gedung").get_child_count() >= 8, "the street is built up")
	_check(_game.get_node("Area/Walkers").get_child_count() >= 5, "people pass by")
	_check(walk.get_node("Musik").get("tune") == &"kota", "to the city's music")
	_check(walk.get_node_or_null("Dalam") == null, "there is no stop at the minimarket")
	_check(walk.get_node_or_null("Peluk") == null, "and no embrace")
	reached = await _play_until(func() -> bool: return bool(walk.get("confronting")))
	_check(reached, "she stops him under the lamp")
	_check(walk.get_node("Musik").get("tune") == &"gelisah", "the music tightens first")
	_check((_game.get_node("Player") as CanvasItem).visible and (walk.get_node("Fillya") as CanvasItem).visible, "they say it face to face")
	reached = await _play_until(func() -> bool: return walk.get_node("Musik").get("tune") == &"nangis")
	_check(reached, "and turns with her when he will not leave")
	reached = await _play_until(func() -> bool:
		return _game.call("has_flag", &"antar_done") and not bool(walk.get("running")))
	_check(reached, "he has seen her to her door")
	await _frames(40)
	var raka := _game.get_node("Player") as Player
	_check(_game.get_node("Area").scene_file_path == CITY, "and is still in the city afterwards")
	_check(raka.is_physics_processing(), "with the player walking him home")
	_check(walk.get_node_or_null("Fillya") == null, "alone")
	var home := walk.get_node_or_null("Pulang") as Interactable
	_check(home != null and home.enabled, "there is a way home at the end of the street")
	# The people in the way are tested elsewhere.
	_game.get_node("Area/Keramaian").process_mode = Node.PROCESS_MODE_DISABLED
	raka.position = Vector2(36, 192)
	reached = await _use_until(func() -> bool:
		var now := _game.get_node_or_null("Area")
		return now != null and now.scene_file_path == GUNUNG and not bool(_game.get("is_transitioning")))
	_check(reached, "E takes him to the next morning on the mountain path")
	await _frames(60)
	var hour := int(_game.get_node("WorldTime").call("hour"))
	_check(hour >= 6 and hour < 12, "it is morning")
	var path := _game.get_node("Area")
	var follower := path.get_node_or_null("Cerita/Fillya") as Node2D
	_check(follower != null, "Fillya is with him")
	_check(raka.is_physics_processing(), "nobody walks him up but the player")
	_check(path.get_node("Monyet").get_child_count() >= 3, "there are monkeys in the trees")
	_check(path.get_node("Kelinci").get_child_count() >= 3, "and rabbits")
	var life := path.get_node("Hidup")
	var began := raka.position.x
	var most := 0.0
	Input.action_press("move_right")
	for i in 240:
		await process_frame
		for tuft: Node2D in path.get_node("Rumput").get_children():
			if absf(tuft.position.x - raka.position.x) < 25.0:
				most = maxf(most, absf(float(life.call("bend_of", tuft))))
	Input.action_release("move_right")
	_check(raka.position.x > began + 120.0, "he walks up the path")
	_check(most > 0.05, "the grass bends as they push through it")
	await _frames(150)
	if follower:
		_check(follower.position.x > began + 60.0 and absf(follower.position.x - raka.position.x) < 60.0, "she has followed him")
	var rabbit := path.get_node("Kelinci").get_child(0) as Node2D
	var sat := rabbit.position.x
	raka.position.x = sat - 40.0
	await _frames(150)
	_check(absf(rabbit.position.x - sat) > 60.0, "a rabbit bolts when they come near")
	raka.position = Vector2(3160, 192)
	reached = await _use_until(func() -> bool: return _game.call("has_flag", &"gunung_done"))
	_check(reached, "it ends with a knock at Mbah Surya's door")
	_check(_game.get_node("Area").scene_file_path == GUNUNG, "and goes no further yet")

	print("RESULT: %d passed, %d failed" % [_passed, _failed])
	for i in 5:
		OS.delay_msec(60)
		await process_frame
	quit(1 if _failed > 0 else 0)
