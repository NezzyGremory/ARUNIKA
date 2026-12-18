extends SceneTree
## Behaviour tests for the afternoon after the campus tour: the pickup at school, the ride and
## lunch at home, the computer scene, and the walk to the market. Run through tests/run_tests.ps1.

const GAME := "res://scenes/world/game.tscn"
const VILLAGE := "res://scenes/areas/desa_pendek/desa_pendek.tscn"
const SCHOOL := "res://scenes/areas/sekolah/sekolah.tscn"
const GROUND := "res://scenes/areas/raka_house/ground_floor.tscn"
const UPPER := "res://scenes/areas/raka_house/upper_floor.tscn"
const ROAD := "res://scenes/areas/jalan_sawah/jalan_sawah.tscn"
const PASAR := "res://scenes/areas/pasar/pasar_arunika.tscn"
const CAMPUS := "res://scenes/areas/uniru/university_arunika.tscn"
const STEP := 4.0

var _passed := 0
var _failed := 0
var _game: Node
var _heard: Array = []


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	for test_name: String in ["test_pickup_and_ride_home", "test_lunch", "test_computer", "test_invitation", "test_road_to_market", "test_campus_has_the_way"]:
		var finished: bool = await call(test_name)
		if not finished:
			_check(false, "%s did not finish" % test_name)
		for action: String in ["interact", "move_right", "move_left", "run", "dialogue_advance"]:
			Input.action_release(action)
		Engine.time_scale = 1.0
		if is_instance_valid(_game):
			_game.queue_free()
			await process_frame
		_game = null
	print("RESULT: %d passed, %d failed" % [_passed, _failed])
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


func _start(area: String, hour: int, flags: Array[StringName] = []) -> Player:
	_game = (load(GAME) as PackedScene).instantiate()
	_game.set("play_intro", false)
	root.add_child(_game)
	await _frames(5)
	_game.call("set_flag", &"station_arunika_done")
	_game.call("set_flag", StringName("told_" + VILLAGE))
	for flag in flags:
		_game.call("set_flag", flag)
	_node("WorldTime").call("set_time", hour, 0)
	await _game.call("change_area", area, &"Start")
	await _frames(30)
	return _node("Player") as Player


func _node(path: String) -> Node:
	return _game.get_node_or_null(path)


func _flag(flag: StringName) -> bool:
	return bool(_game.call("has_flag", flag))


func _tap(action: String) -> void:
	Input.action_press(action)
	await _frames(2)
	Input.action_release(action)
	await _frames(2)


func _until(condition: Callable, seconds: float) -> bool:
	for i in int(seconds * 60.0):
		if condition.call():
			return true
		await physics_frame
		await _loaded()
	return false


func _free(player: Player) -> bool:
	return player.visible and player.process_mode != Node.PROCESS_MODE_DISABLED and player.is_physics_processing()


## Taps through whatever is being said until something is true, noting every line.
func _read_until(condition: Callable, seconds: float) -> bool:
	var panel := _node("InteractionUI/MessagePanel") as CanvasItem
	var text := _node("InteractionUI/MessagePanel/Text") as Label
	for i in int(seconds * 60.0 / 4.0):
		if condition.call():
			return true
		if panel.visible:
			var plate := panel.find_child("Name", true, false) as Label
			var line := [plate.text, text.text]
			if _heard.is_empty() or _heard.back() != line:
				_heard.append(line)
		await _tap("dialogue_advance")
	return false



func _where() -> String:
	return (_game.get_node("Area") as Node).scene_file_path


func test_pickup_and_ride_home() -> bool:
	var player := await _start(SCHOOL, 9, [&"toured_uniru", &"took_sister"])
	Engine.time_scale = 4.0
	var pickup := _node("Area/Pickup")
	_check(await _until(func() -> bool: return bool(pickup.get("running")), 20.0), "the pickup begins once the tour is over")
	var sister := _node("Area/Pickup/Adik") as Node2D
	_check(await _until(func() -> bool: return sister.visible, 10.0), "his sister is there, waiting")
	_check(pickup.get("_sweet") != null, "she has her lollipop")
	_check(await _read_until(func() -> bool: return _flag(&"riding_home"), 90.0), "he talks to her, takes the bicycle and they set off")
	_check(not (_node("Area/Scenery/Sepeda") as CanvasItem).visible, "the bicycle is gone from where it leaned")
	_check(await _until(func() -> bool: return _where() == VILLAGE, 40.0), "they ride out of the school street into the village")
	_check(await _until(func() -> bool: return _where() == GROUND, 60.0), "they ride up to the house and go in")
	_check(_flag(&"home_for_lunch"), "it is time for lunch")
	return true


func test_lunch() -> bool:
	var player := await _start(GROUND, 11, [&"home_for_lunch", &"took_sister", &"pickup_done"])
	Engine.time_scale = 4.0
	var lunch := _node("Area/LunchScene")
	_check(await _until(func() -> bool: return bool(lunch.get("running")), 10.0), "lunch begins when they get home")
	_check(int(_node("WorldTime").call("hour")) == 12, "it is noon")
	_check((_node("Area/Lunch") as CanvasItem).visible, "the table is laid")
	_check(await _read_until(func() -> bool: return bool(lunch.get("finished")), 240.0), "they eat, and talk, and it is over")
	_check((lunch.get("told") as PackedStringArray).size() == 3, "all the talk was heard")
	_check(not (_node("Area/Lunch") as CanvasItem).visible and (_node("Area/Counters/Table") as CanvasItem).visible, "Ibu clears the table")
	_check(_flag(&"lunch_done") and _free(player), "Raka is free again")
	var adik := _node("Area/Walkers/Adik") as Node2D
	_check(absf(adik.position.x - 360.0) < 1.0 and adik.visible, "his sister is back at her stool")
	return true


func test_computer() -> bool:
	var player := await _start(UPPER, 13, [&"lunch_done", &"took_sister", &"pickup_done"])
	var desk := _node("Area/Interactables/Desk") as Interactable
	_check(desk != null and desk.has_method("_available") and desk.call("_available"), "the computer is ready to use")
	Engine.time_scale = 6.0
	desk.opened.emit(player)
	var screen: Node = null
	for i in 900:
		screen = _game.get_children().filter(func(c: Node) -> bool: return c is CanvasLayer and c.get("stage") != null).front() if _game.get_children().any(func(c: Node) -> bool: return c is CanvasLayer and c.get("stage") != null) else null
		if screen:
			break
		await _tap("dialogue_advance")
	_check(screen != null, "the screen comes up")
	if screen == null:
		return true
	_check(await _until(func() -> bool: return screen.get("stage") == &"typing", 60.0), "he opens the editor")
	Input.action_press("interact")
	_check(await _until(func() -> bool: return screen.get("stage") == &"run", 120.0), "he types the whole script")
	Input.action_release("interact")
	var script := load("res://scripts/ui/pc_ui.gd")
	var total := 0
	for line: String in script.get("CODE"):
		total += line.length()
	_check(int(screen.get("typed_chars")) == total, "every letter was typed: %d" % total)
	_check(await _until(func() -> bool: return screen.get("stage") == &"chart", 60.0), "the output scrolls and the chart opens")
	_check(await _until(func() -> bool: return screen.get("stage") == &"done", 60.0), "the chart draws every point")
	_check(int(screen.get("chart_points")) == 46, "46 points on the chart")
	await _frames(240)
	await _tap("interact")
	_check(await _read_until(func() -> bool: return _flag(&"pc_done"), 60.0), "he closes it and it is afternoon")
	_check(int(_node("WorldTime").call("hour")) == 16, "it is four o'clock")
	return true


func test_invitation() -> bool:
	var player := await _start(UPPER, 16, [&"pc_done", &"took_sister", &"lunch_done"])
	Engine.time_scale = 4.0
	_check(await _read_until(func() -> bool: return _where() == ROAD, 120.0), "his sister asks and they leave for the road")
	_check(_flag(&"to_market") and _flag(&"market_invited"), "the walk to the market has begun")
	Engine.time_scale = 1.0
	_check(await _until(func() -> bool: return not bool(_game.get("is_transitioning")), 10.0), "the road has faded in")
	var from := player.position.x
	Input.action_press("move_right")
	await _frames(30)
	Input.action_release("move_right")
	_check(player.position.x > from + 10.0, "arriving from the house, he can walk: %d to %d" % [int(from), int(player.position.x)])
	return true


func test_road_to_market() -> bool:
	var player := await _start(ROAD, 17, [&"to_market"])
	Engine.time_scale = 4.0
	var walk := _node("Area/Walk")
	_check(await _until(func() -> bool: return bool(walk.get("running")), 10.0), "the walk begins")
	var sister := _node("Area/Walk/Adik") as Node2D
	_check(sister.visible, "his sister is beside him")
	_check(int(_node("WorldTime").call("hour")) == 16 and int(_node("WorldTime").call("minute")) == 50, "it is just before sunset")
	var frozen := int(_node("WorldTime").call("minute"))
	for beat in ["mulai", "lubang", "sungai", "orang_orangan"]:
		var x := float(walk.get("BEATS")[(walk.get("told") as PackedStringArray).size()][0]) + 4.0
		player.position.x = x
		_check(await _read_until(func() -> bool: return (walk.get("told") as PackedStringArray).has(beat), 60.0), "he hears the %s talk at %d" % [beat, int(x)])
	_check(int(_node("WorldTime").call("minute")) == frozen, "the sun stays where it is")
	_check(absf(sister.position.x - player.position.x) < 60.0, "she keeps up with him")
	player.position.x = float(walk.get("END_X")) + 4.0
	_check(await _read_until(func() -> bool: return _where() == PASAR, 90.0), "the road ends at the market")
	_check(_flag(&"market_reached") and not _flag(&"to_market"), "the market is reached and the walk is over")
	return true


func test_campus_has_the_way() -> bool:
	await _start(CAMPUS, 9)
	var door := _node("Area/Doors/KeJalanSawah") as Interactable
	_check(door != null and door.get("target_scene") == ROAD and door.get("target_spawn") == &"FromCampus", "the campus has a way out to the road")
	return true
