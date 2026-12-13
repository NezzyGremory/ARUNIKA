extends SceneTree
## Behaviour tests for the morning: its sounds, the ride to school, SDN 1 Arunika and the
## meal truck. Run through tests/run_tests.ps1.

const GAME := "res://scenes/world/game.tscn"
const VILLAGE := "res://scenes/areas/desa_pendek/desa_pendek.tscn"
const GROUND := "res://scenes/areas/raka_house/ground_floor.tscn"
const SCHOOL := "res://scenes/areas/sekolah/sekolah.tscn"

var _passed := 0
var _failed := 0
var _game: Node


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	for test_name: String in [
		"test_morning_sounds",
		"test_night_sounds",
		"test_walkers_keep_to_the_road",
		"test_way_to_school",
		"test_school_is_busy",
		"test_ride_to_school",
		"test_meal_truck",
		"test_school_bell",
		"test_on_the_ground",
		"test_street_details",
	]:
		var finished: bool = await call(test_name)
		if not finished:
			_check(false, "%s did not finish" % test_name)
		Input.action_release("interact")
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


func _start(area: String, hour: int) -> Node2D:
	_game = (load(GAME) as PackedScene).instantiate()
	_game.set("play_intro", false)
	root.add_child(_game)
	await _frames(5)
	_game.call("set_flag", &"station_arunika_done")
	# As after a first evening: the village does not move the clock on again.
	_game.call("set_flag", StringName("told_" + VILLAGE))
	_node("WorldTime").call("set_time", hour, 0)
	await _game.call("change_area", area, &"Start")
	await _frames(30)
	return _node("Player") as Node2D


func _node(path: String) -> Node:
	return _game.get_node_or_null(path)


func _sound_name(path: String) -> String:
	var player := _node(path) as AudioStreamPlayer
	return "" if player == null or not player.playing else str(player.get_meta(&"tune", ""))


## Waits until something is true, at most so many seconds of game time.
func _until(condition: Callable, seconds: float) -> bool:
	for i in int(seconds * 60.0):
		if condition.call():
			return true
		await physics_frame
	return false


func test_morning_sounds() -> bool:
	for area: String in [VILLAGE, GROUND]:
		await _start(area, 6)
		var file := area.get_file()
		_check(_sound_name("Area/Sound/Ambience") == "morning", "%s: birds, not crickets, at six" % file)
		_check(_node("Area/Sound/Rooster") == null, "%s: no rooster" % file)
		_game.queue_free()
		await process_frame
	await _start(VILLAGE, 20)
	_node("WorldTime").call("set_time", 6, 0)
	await _frames(90)
	_check(_sound_name("Area/Sound/Ambience") == "morning", "waking changes the sound where Raka already is")
	return true


func test_night_sounds() -> bool:
	await _start(VILLAGE, 21)
	_check(_sound_name("Area/Sound/Ambience") == "night", "crickets at nine in the evening")
	return true


## Anyone on foot or on wheels passes in front of what stands by the road, not through it.
func test_walkers_keep_to_the_road() -> bool:
	await _start(VILLAGE, 20)
	var lowest := 0.0
	for thing in _node("Area/Scenery").get_children() + _node("Area/Litter").get_children():
		lowest = maxf(lowest, (thing as Node2D).position.y)
	for who in _node("Area/Walkers").get_children() + _node("Area/Dogs").get_children():
		_check((who as Node2D).position.y > lowest, "%s keeps clear of the roadside (%d > %d)" % [who.name, (who as Node2D).position.y, lowest])
	return true


func test_way_to_school() -> bool:
	var player := await _start(VILLAGE, 8)
	var door := _node("Area/Interactables/Ujung") as Interactable
	_check(door != null and door.get("target_scene") == SCHOOL, "the dead end leads to the school")
	player.position.x = door.position.x
	await _frames(10)
	door.opened.emit(player)
	_check(await _until(func() -> bool: return _node("Area").name == "Area" and _node("Area").scene_file_path == SCHOOL, 4.0),
			"and Raka can walk there")
	await _frames(60)
	_check(_node("Area/Interactables/KeDesa") != null, "and back again")
	return true


func test_school_is_busy() -> bool:
	await _start(SCHOOL, 7)
	for path: String in ["Area/Scenery/sdn", "Area/Scenery/gerbang", "Area/Scenery/kafe", "Area/Scenery/gerobak_mainan", "Area/Scenery/gerobak_teci"]:
		_check(_node(path) != null, "%s stands there" % path.get_file())
	var pupils := 0
	for who in _node("Area/NPCs").get_children() + _node("Area/Walkers").get_children():
		if who.name.begins_with("Murid"):
			pupils += 1
	_check(pupils >= 24, "the street is full of pupils (%d)" % pupils)
	_check(_node("Area/Traffic") == null, "and nothing else drives through it")
	var walker := _node("Area/Walkers").get_child(0) as Node2D
	var was := walker.position.x
	await _frames(30)
	_check(walker.position.x != was, "they walk to and fro")
	var trees := 0
	for tree in _node("Area/Effects/Trees").get_children():
		trees += 1
	_check(trees >= 3, "shady trees (%d)" % trees)
	_check((_node("Area/Wind/Leaves1") as CPUParticles2D).emitting, "dropping leaves")
	_check(_node("Area/Sound/Anak") == null, "no crowd noise")
	_check(_sound_name("Area/Sound/Ambience") == "ambient_sekolah" and _sound_name("Area/Sound/Music") == "music_sekolah", "music and wind instead")
	return true


func test_ride_to_school() -> bool:
	var player := await _start(VILLAGE, 6)
	var bike := _node("Area/Interactables/Sepeda") as Interactable
	_check(bike != null and bike.enabled, "in the morning the bicycle waits")
	Engine.time_scale = 6.0
	bike.opened.emit(player)
	_check(await _until(func() -> bool: return _node("Area/Ride") != null and (_node("Area/Ride") as Node2D).visible, 6.0),
			"they get on")
	_check(not player.visible, "Raka is drawn on the bicycle instead")
	var rider := _node("Area/Ride").get_child(0) as AnimatedSprite2D
	var frame := rider.sprite_frames.get_frame_texture(rider.animation, 0) as AtlasTexture
	_check(frame.atlas.resource_path.ends_with("bonceng.png"), "cut from his own sprite")
	_check(int(_node("WorldTime").call("hour")) == 7, "and they leave at seven")
	_check(await _until(func() -> bool: return _node("Area").scene_file_path == SCHOOL, 60.0), "they ride into the school street")
	_check(await _until(func() -> bool: return bool(_game.call("has_flag", &"took_sister")), 90.0), "she is dropped at the gate")
	_check(await _until(func() -> bool: return player.visible and player.process_mode != Node.PROCESS_MODE_DISABLED, 20.0),
			"and Raka is free again")
	await _game.call("change_area", GROUND, &"Start")
	await _frames(30)
	var sister := _node("Area/Walkers/Adik") as CanvasItem
	_check(not sister.visible, "she is not at home during school")
	return true


func test_meal_truck() -> bool:
	await _start(SCHOOL, 7)
	(_node("Player") as Node2D).position.x = 820.0
	var truck := _node("Area/Mbg/Truck") as Node2D
	_check(truck != null, "there is a meal truck")
	Engine.time_scale = 6.0
	_check(await _until(func() -> bool: return truck.visible and _node("Area/Mbg/Officer").visible, 40.0), "an officer hands out the meals")
	var wheel := truck.get_node("WheelRear") as Node2D
	_check(absf(wheel.rotation) > 1.0, "its wheels turned on the way in")
	_check(await _until(func() -> bool: return truck.rotation < -0.08, 60.0), "it rears up as it leaves")
	_check((_node("Area/Mbg/Dust") as CPUParticles2D).emitting, "throwing dust")
	_check(await _until(func() -> bool: return bool(_node("Area/Mbg").get("startled")), 20.0), "and someone shouts after it")
	_check(await _until(func() -> bool: return not truck.visible, 20.0), "and it is gone")
	return true


func _pupils() -> Array:
	var found := []
	for who in _node("Area/NPCs").get_children() + _node("Area/Walkers").get_children():
		if who.name.begins_with("Murid"):
			found.append(who)
	return found


func test_school_bell() -> bool:
	await _start(SCHOOL, 7)
	_check(_pupils().all(func(who: Node2D) -> bool: return who.visible), "before the bell the pupils are outside")
	Engine.time_scale = 6.0
	_check(await _until(func() -> bool: return bool(_game.call("has_flag", &"bell_rung")), 90.0), "the bell rings")
	_check(bool(_game.call("has_flag", &"mbg_done")), "after the meals have arrived")
	_check(await _until(func() -> bool: return _pupils().all(func(who: Node2D) -> bool: return not who.visible), 60.0),
			"and every pupil goes inside")
	await _game.call("change_area", SCHOOL, &"Start")
	await _frames(30)
	_check(_pupils().all(func(who: Node2D) -> bool: return not who.visible), "they stay in class when Raka returns")
	return true


## Nothing floats: the truck and the bicycle carry their own contact shadows.
func test_on_the_ground() -> bool:
	await _start(SCHOOL, 7)
	var shadow := _node("Area/Mbg/Shadow") as Node2D
	var truck := _node("Area/Mbg/Truck") as Node2D
	_check(shadow != null, "the truck has a shadow")
	Engine.time_scale = 6.0
	_check(await _until(func() -> bool: return truck.visible and truck.position.x > 200.0, 30.0), "the truck arrives")
	await _frames(3)
	_check(shadow.visible and absf(shadow.position.x - truck.position.x) < 1.0, "which follows it")
	var bike := (load("res://assets/environments/desa_pendek/exports/bonceng.png") as Texture2D).get_image()
	var shade := 0
	for x in 80:
		var alpha := bike.get_pixel(x, bike.get_height() / 4 - 1).a
		if alpha > 0.1 and alpha < 0.95:
			shade += 1
	_check(shade > 20, "the bicycle has a soft shadow under it (%d pixels)" % shade)
	return true


func test_street_details() -> bool:
	await _start(SCHOOL, 7)
	for thing: String in ["Scenery/rambu_hati", "Scenery/banner_bully", "Scenery/bangku", "Scenery/tong_sampah", "Decals/zebra", "Decals/genangan1", "Decals/rumput1"]:
		_check(_node("Area/" + thing) != null, "there is a %s" % thing.get_file())
	_check(_node("Area/Cats") != null and _node("Area/Cats").get_child_count() >= 3, "cats about")
	_check(_node("Area/Interactables/PetCat") != null, "one can be stroked")
	var chatter := _node("Area/Chatter")
	_check((chatter.get("pairs") as Array).size() >= 8, "plenty of small talk")
	_node("Player").set("position", Vector2(820, 192))
	await _frames(20)
	chatter.call("start_random")
	_check(bool(chatter.call("is_talking")), "people by the gate chat")
	return true
