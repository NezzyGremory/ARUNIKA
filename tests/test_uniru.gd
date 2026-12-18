extends SceneTree
## Universitas Arunika and GARKA: the street stands by itself, can be walked from end to end,
## keeps its signs readable and, on the day Fillya shows him round, plays her tour.
## Run through tests/run_tests.ps1.

const DIR := "res://scenes/areas/uniru/"
const AREA := DIR + "university_arunika.tscn"
const PREVIEW := "res://scenes/dev/uniru_preview.tscn"
const PARTS := ["campus_gate", "campus_building", "garka_cafe", "campus_vegetation"]
const ACTIONS := ["move_left", "move_right", "jump", "run"]
## What has to stay readable. Nothing that stands still may cover more than a little of it.
const SIGNS := ["Gate/Gapura", "Cafe/PapanMenu", "Cafe/PapanGantung", "Props/papan_info", "Props/papan_arah",
	"Props/rambu_parkir", "Props/rambu_jalan"]

var _passed := 0
var _failed := 0
var _game: Node


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	for test_name: String in [
		"test_parts_open_by_themselves",
		"test_left_alone_it_is_only_a_street",
		"test_street_is_tiled_and_solid",
		"test_people_stand_apart",
		"test_signs_are_clear",
		"test_walk_from_end_to_end",
		"test_walkers_keep_to_the_pavement",
		"test_lights_at_night",
		"test_the_tour",
		"test_she_is_not_a_cutscene",
		"test_she_calls_when_he_lags",
		"test_no_tour_without_her",
	]:
		var finished: bool = await call(test_name)
		if not finished:
			_check(false, "%s did not finish" % test_name)
		for action: String in ACTIONS:
			Input.action_release(action)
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


func _open_game() -> void:
	_game = (load(PREVIEW) as PackedScene).instantiate()
	root.add_child(_game)
	for i in 30:
		await physics_frame


func _open_area() -> Node2D:
	_game = (load(AREA) as PackedScene).instantiate()
	root.add_child(_game)
	for i in 3:
		await process_frame
	return _game as Node2D


func test_parts_open_by_themselves() -> bool:
	for part: String in PARTS:
		var scene := (load(DIR + part + ".tscn") as PackedScene).instantiate()
		root.add_child(scene)
		await process_frame
		_check(not scene.find_children("*", "Sprite2D", true, false).is_empty(), "%s opens by itself" % part)
		scene.free()
	var area := await _open_area()
	_check(area is Area and (area as Area).bounds == Rect2(0, 0, 2112, 240), "the area has its bounds")
	return true


func test_left_alone_it_is_only_a_street() -> bool:
	var area := await _open_area()
	_check(area.find_children("*", "Interactable", true, false).all(func(point: Node) -> bool: return point.name == &"KeJalanSawah"), "nothing to talk to or examine, only the way on to the road")
	_check(area.get_node_or_null("Chatter") == null and area.get_node_or_null("Events") == null, "no talk, no events")
	_check((area as Area).mission.is_empty(), "no mission")
	return true


func test_street_is_tiled_and_solid() -> bool:
	var area := await _open_area()
	var tiles := area.get_node("Ground/Tiles") as TileMapLayer
	_check(tiles.get_used_rect() == Rect2i(0, 0, 132, 3), "three rows of tiles from end to end")
	_check(tiles.get_used_cells().size() == 132 * 3, "no tile is missing")
	var holes := 0
	var space := area.get_world_2d().direct_space_state
	await physics_frame
	for x in range(8, 2112, 16):
		var hit := space.intersect_ray(PhysicsRayQueryParameters2D.create(Vector2(x, 150), Vector2(x, 230), 1))
		if hit.is_empty() or absf(hit.position.y - 192.0) > 0.5:
			holes += 1
	_check(holes == 0, "the pavement is solid and level everywhere")
	return true


func test_people_stand_apart() -> bool:
	var area := await _open_area()
	var people: Array[Node2D] = []
	for group: String in ["NPCs", "Cafe/Teras", "Cafe/Pengunjung"]:
		for person in area.get_node(group).get_children():
			if person.get("kind") != null:
				people.append(person)
	_check(people.size() == 16, "sixteen people who stay where they are: %d" % people.size())
	var close := PackedStringArray()
	for i in people.size():
		for j in range(i + 1, people.size()):
			if people[i].global_position.distance_to(people[j].global_position) < 22.0:
				close.append("%s-%s" % [people[i].name, people[j].name])
	_check(close.is_empty(), "nobody stands in anybody %s" % close)
	return true


func _box(sprite: Sprite2D) -> Rect2:
	return sprite.get_global_transform() * sprite.get_rect()


## Share of a sign's painted pixels that fall on painted pixels of another thing.
func _hidden(board: Sprite2D, thing: Sprite2D) -> float:
	var shared := _box(board).intersection(_box(thing))
	if shared.size.x < 1.0 or shared.size.y < 1.0:
		return 0.0
	var painted := 0
	var covered := 0
	var to_board := board.get_global_transform().affine_inverse()
	var to_thing := thing.get_global_transform().affine_inverse()
	var whole := _box(board)
	for y in range(int(whole.position.y), int(whole.end.y)):
		for x in range(int(whole.position.x), int(whole.end.x)):
			var at := Vector2(x + 0.5, y + 0.5)
			if board.is_pixel_opaque(to_board * at):
				painted += 1
				if shared.has_point(at) and thing.is_pixel_opaque(to_thing * at):
					covered += 1
	return float(covered) / maxf(painted, 1.0)


func test_signs_are_clear() -> bool:
	var area := await _open_area()
	var signs: Array[Sprite2D] = []
	for path: String in SIGNS:
		var parent := area.get_node(path.get_base_dir())
		for child in parent.get_children():
			if String(child.name).begins_with(path.get_file()):
				signs.append(child)
	_check(signs.size() == SIGNS.size(), "every sign is there: %d" % signs.size())
	var things: Array[Sprite2D] = []
	for path: String in ["Gate", "Cafe", "Cafe/Teras", "Props", "Vegetation/Jalan"]:
		for child in area.get_node(path).get_children():
			if child is Sprite2D and not String(child.name) in ["RuangDalam", "Muka", "Gapura", "Hangat"] \
					and not String(child.name).begins_with("Rumpun"):
				things.append(child)
	for sign_board in signs:
		var over := ""
		for thing in things:
			if thing != sign_board and _hidden(sign_board, thing) > 0.06:
				over = thing.name
		_check(over == "", "%s is in the clear %s" % [sign_board.name, over])
	return true


func test_walk_from_end_to_end() -> bool:
	await _open_game()
	var player := _game.get_node("Player") as CharacterBody2D
	var camera := player.get_node("Camera2D") as Camera2D
	_check(_game.get_node("Area").name == &"Area" or _game.get_node("Area") is Area, "the campus opens on its own")
	_check(camera.limit_left == 0 and camera.limit_right == 2112, "the camera stops at both ends")
	player.position.x = 40.0
	Input.action_press("move_right")
	Input.action_press("run")
	var worst := 0.0
	var still := 0
	var before := player.position.x
	for i in 2400:
		await physics_frame
		worst = maxf(worst, absf(player.position.y - 192.0))
		still = still + 1 if absf(player.position.x - before) < 0.01 else 0
		before = player.position.x
		if still > 30:
			break
	_check(player.position.x > 2090.0, "Raka runs the whole street: %.0f" % player.position.x)
	_check(worst < 1.0, "without falling or climbing: %.2f" % worst)
	Input.action_release("move_right")
	Input.action_press("move_left")
	still = 0
	for i in 2400:
		await physics_frame
		still = still + 1 if absf(player.position.x - before) < 0.01 else 0
		before = player.position.x
		if still > 30:
			break
	_check(player.position.x < 20.0, "and back: %.0f" % player.position.x)
	return true


func test_walkers_keep_to_the_pavement() -> bool:
	var area := await _open_area()
	Engine.time_scale = 4.0
	var walkers := area.get_node("Walkers").get_children()
	var from: Array[float] = []
	for walker: Node2D in walkers:
		from.append(walker.position.x)
	var off := 0.0
	for i in 600:
		await physics_frame
		for walker: Node2D in walkers:
			off = maxf(off, maxf(192.0 - walker.position.y, walker.position.y - 208.0))
	Engine.time_scale = 1.0
	var moved := 0
	for i in walkers.size():
		if absf((walkers[i] as Node2D).position.x - from[i]) > 30.0:
			moved += 1
	_check(walkers.size() == 4 and moved == 4, "all four walkers get along: %d" % moved)
	_check(off <= 0.0, "none steps into the wall or the road")
	return true


func test_lights_at_night() -> bool:
	await _open_game()
	var area := _game.get_node("Area")
	var lamps: Array[Node] = []
	for node in get_nodes_in_group(&"night_light"):
		if area.is_ancestor_of(node):
			lamps.append(node)
	_check(lamps.size() >= 10, "lamps take part in the night: %d" % lamps.size())
	var time := _game.get_node("WorldTime")
	var front := area.get_node("Cafe/Muka") as Sprite2D
	var levels: Array[float] = []
	for hour in [12, 21]:
		time.call("set_time", hour, 0)
		for i in 120:
			await process_frame
		levels.append(float((front.material as ShaderMaterial).get_shader_parameter("level")))
	_check(levels[0] < 0.1 and levels[1] > 0.8, "GARKA shines at night and not at noon %s" % [levels])
	return true


const LANE := "res://scenes/areas/gang/gang.tscn"
const SCHOOL := "res://scenes/areas/sekolah/sekolah.tscn"


func _flag(flag: String) -> bool:
	return bool(_game.call("has_flag", StringName(flag)))


func _press(action: String) -> void:
	Input.action_press(action)
	for i in 3:
		await physics_frame
	Input.action_release(action)
	for i in 3:
		await physics_frame


## Presses through whatever is being said until `done`, for at most so many seconds.
func _read_until(done: Callable, seconds: float) -> bool:
	for i in int(seconds * 10.0):
		if done.call():
			return true
		await _press("interact")
	return done.call()


func _where() -> String:
	return (_game.get_node("Area") as Node).scene_file_path


func _in_lane(flags: Array) -> void:
	_game = (load("res://scenes/world/game.tscn") as PackedScene).instantiate()
	_game.set("play_intro", false)
	root.add_child(_game)
	for i in 20:
		await physics_frame
	for flag: String in flags:
		_game.call("set_flag", StringName(flag))
	_game.get_node("WorldTime").call("set_time", 7, 0)
	await _game.call("change_area", LANE, &"Start")
	for i in 40:
		await physics_frame


## Raka follows her at his own pace: walks while she is ahead, stops when she is near.
func _follow(fillya: Node2D, player: Node2D) -> void:
	if player.position.x < fillya.position.x - 38.0:
		Input.action_press("move_right")
	else:
		Input.action_release("move_right")


## Follows and answers every line until `done`, for at most so many seconds of play.
func _walk_with_her(done: Callable, seconds: float) -> bool:
	var fillya := _game.get_node("Area/Tour/Fillya") as Node2D
	var player := _game.get_node("Player") as Node2D
	for i in int(seconds * 20.0):
		if done.call():
			Input.action_release("move_right")
			return true
		_follow(fillya, player)
		if i % 4 == 0:
			Input.action_press("interact")
		for k in 3:
			await physics_frame
		Input.action_release("interact")
	Input.action_release("move_right")
	return done.call()


func _to_the_tour() -> Node:
	await _in_lane(["station_arunika_done", "took_sister", "met_fillya", "fillya_number"])
	var player := _game.get_node("Player") as Player
	var fillya := _game.get_node("Area/NPCs/Fillya") as Node2D
	player.position.x = fillya.position.x - 24.0
	for i in 40:
		await physics_frame
	await _read_until(func() -> bool: return _where() == AREA, 30.0)
	var tour := _game.get_node_or_null("Area/Tour")
	for i in 90:
		await physics_frame
	return tour


func test_the_tour() -> bool:
	var tour := await _to_the_tour()
	_check(tour != null, "talking to her at the stall takes them to campus")
	if tour == null:
		return false
	var player := _game.get_node("Player") as Player
	_check(bool(tour.get("running")), "her tour begins by itself")
	_check(await _walk_with_her(func() -> bool: return bool(tour.get("ringing")), 400.0), "he follows her round until his phone rings")
	var time := _game.get_node("WorldTime")
	_check(int(time.call("hour")) == 10 and int(time.call("minute")) == 0, "at ten exactly (%d:%02d)" % [time.call("hour"), time.call("minute")])
	_check(player.position.x > 1250.0 and player.position.x < 1450.0, "in front of GARKA (%.0f)" % player.position.x)
	_check(tour.get_node("Alarm").is_playing(), "the alarm sounds")
	var told: PackedStringArray = tour.get("told")
	_check(told == PackedStringArray(["datang", "gedung", "gerbang", "peta", "garka"]), "she told him of each place in turn %s" % [told])
	var gaps: Array = tour.get("told_from")
	_check(gaps.all(func(gap: float) -> bool: return gap <= 70.0), "and only once he was beside her %s" % [gaps])
	_check(await _read_until(func() -> bool: return bool(tour.get("card_up")), 60.0), "he says sorry and goes")
	_check(await _read_until(func() -> bool: return _where() == SCHOOL and not bool(_game.get("is_transitioning")), 30.0), "and is on the way to the school")
	for i in 30:
		await physics_frame
	_check(_flag("toured_uniru") and not _flag("touring_uniru"), "the tour is over for good")
	_check(bool(time.get("running")), "the clock runs again, and the pickup at the school has taken over")
	_check((_game.get_node("HUD") as CanvasLayer).visible, "with the screen as usual")
	# The school's pickup blinks first; wait it out before going on to the lane.
	for i in 600:
		if not bool(_game.get("is_transitioning")):
			break
		await physics_frame
	await _game.call("change_area", LANE, &"Start")
	for i in 30:
		await physics_frame
	_check(not (_game.get_node("Area/NPCs/Fillya") as Node2D).visible, "she is no longer waiting at the stall")
	return true


func test_she_is_not_a_cutscene() -> bool:
	var tour := await _to_the_tour()
	if tour == null:
		_check(false, "the tour starts")
		return false
	var player := _game.get_node("Player") as Player
	_check(await _walk_with_her(func() -> bool: return (tour.get("told") as PackedStringArray).size() == 1 and not (_game.get_node("InteractionUI/MessagePanel") as Control).visible, 60.0),
			"she tells him of the first place")
	for i in 30:
		await physics_frame
	_check(player.is_physics_processing() and bool(player.is_on_floor()), "and then he is free to go where he likes")
	_check(not bool(_game.get_node("HUD").get("visible") == false), "with the screen as usual")
	return true


func test_she_calls_when_he_lags() -> bool:
	var tour := await _to_the_tour()
	if tour == null:
		_check(false, "the tour starts")
		return false
	var fillya := _game.get_node("Area/Tour/Fillya") as Node2D
	var player := _game.get_node("Player") as Player
	_check(await _walk_with_her(func() -> bool: return (tour.get("told") as PackedStringArray).size() == 1 and not (_game.get_node("InteractionUI/MessagePanel") as Control).visible, 60.0),
			"the first place is told")
	for i in 20:
		await physics_frame
	# Now he stays where he is.
	var stayed := player.position.x
	Engine.time_scale = 4.0
	var shown := false
	for i in 60 * 4 * 22:
		await physics_frame
		shown = shown or get_nodes_in_group(&"call_out").size() >= 1
		if int(tour.get("calls")) >= 3:
			break
	Engine.time_scale = 1.0
	_check(int(tour.get("calls")) >= 3, "left behind, she calls him more than once (%d times)" % int(tour.get("calls")))
	_check(fillya.position.x - stayed <= 125.0, "and does not walk on without him (%.0f ahead; he %.0f, she %.0f, calls %d, tour running %s)" % [fillya.position.x - stayed, stayed, fillya.position.x, int(tour.get("calls")), tour.get("running")])
	_check(fillya.position.x - stayed >= 20.0, "she waits where she has got to")
	_check(shown, "her words are shown above her")
	var before := int(tour.get("calls"))
	_check(await _walk_with_her(func() -> bool: return (tour.get("told") as PackedStringArray).size() >= 2, 200.0), "when he does come she goes on")
	_check(int(tour.get("calls")) == before or int(tour.get("calls")) == before + 1, "and stops calling")
	return true


func test_no_tour_without_her() -> bool:
	await _open_game()
	var tour := _game.get_node_or_null("Area/Tour")
	_check(tour != null and not bool(tour.get("running")) and tour.find_children("*", "Interactable", true, false).is_empty(),
			"walking there alone, nothing happens")
	return true
